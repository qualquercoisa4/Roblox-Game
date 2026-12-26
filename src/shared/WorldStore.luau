-- Owner index holds leases and lobby metadata. Only publish fully written snapshots.
-- Legacy inline records migrate on their first successful save.
local DSS=game:GetService("DataStoreService")
local RunService=game:GetService("RunService")
local Http=game:GetService("HttpService")
local Versions=require(script.Parent:WaitForChild("GeneratorVersions"))
local Layout=require(script.Parent:WaitForChild("WorldLayout"))
local Store={}
local Directory=require(script.Parent:WaitForChild("WorldDirectory"))
local db=DSS:GetDataStore("BlankWilds_Worlds_v1")
-- Longer than the five-minute autosave interval, with time for transient write failures.
Store.LeaseSeconds=420
Store.MaxWorlds=6
Store.MaxEdits=2500
Store.GeneratorVersion=Versions.Current
local studio={}
local function key(owner) return "u_"..tostring(owner) end
local function normalize(doc)
	if doc==nil then doc={schema=1,worlds={}} end
	if type(doc)~="table" or doc.schema~=1 or type(doc.worlds)~="table" then error("Unsupported save schema") end
	return doc
end
local function clone(v)
 if type(v)~="table" then return v end
 local out={}
 for k,value in pairs(v) do out[k]=clone(value) end
 return out
end
local function checkSize(value)
 local bytes=#Http:JSONEncode(value)
 if bytes>4194304 then error("World storage limit: "..bytes) end
 if bytes>3500000 then warn("World storage near limit",bytes) end
 return value
end
local function budget(kinds)
 local deadline=os.clock()+2
 while os.clock()<deadline do
  local available=true
  for _,kind in ipairs(kinds) do
   if DSS:GetRequestBudgetForRequestType(kind)<1 then available=false; break end
  end
  if available then return end
  task.wait(.2)
 end
 -- Roblox may replenish the budget while the request is queued.
end
local function retry(kind,fn)
 local err
 for i=1,3 do
  local ok,result=pcall(function()
   if not RunService:IsStudio() then budget(kind) end
   return fn()
  end)
  if ok then return true,result end
  err=result
  if i<3 then task.wait(i) end
 end
 warn("World storage request failed",err)
 return false
end
local function read(k)
 return retry({Enum.DataStoreRequestType.StandardRead},function()
  if RunService:IsStudio() then return clone(studio[k]) end
  local options=Instance.new("DataStoreGetOptions")
  options.UseCache=false
  return db:GetAsync(k,options)
 end)
end
local function discard(k)
 if not k or not k:match("^s_[%x%-]+$") then return end
 if RunService:IsStudio() then studio[k]=nil; return end
 task.spawn(function()
  retry({Enum.DataStoreRequestType.StandardRemove},function() db:RemoveAsync(k) end)
 end)
end
local function update(owner,callback)
 return retry({Enum.DataStoreRequestType.StandardRead,Enum.DataStoreRequestType.StandardWrite},function()
  local function transform(doc)
   local result=callback(normalize(doc))
   if result then return checkSize(result) end
   return nil
  end
  if RunService:IsStudio() then
   local result=transform(clone(studio[key(owner)]))
   if result then studio[key(owner)]=clone(result) end
   return result
  end
  return db:UpdateAsync(key(owner),transform)
 end)
end
-- Immutable parts are published together by a single owner-index update.
-- A changed category gets a new key. Other keys can span several revisions.
local names={"world","terrain","structures","players","map","entities"}
local route={
 edits="terrain",treeTiles="terrain",clearedStumps="terrain",plantedTrees="terrain",
 minedOres="terrain",layout="terrain",cavePlan="terrain",
 buildings="structures",benches="structures",
 members="players",inventory="players",position="players",health="players",layer="players",
 sharedMap="map",drops="entities",forestKing="entities",
}
local function split(w)
 local parts={}
 for _,name in ipairs(names) do parts[name]={} end
 for field,v in pairs(w) do
  if field=="buildings" then
   local buildings,chests={},{}
   for id,e in pairs(v) do
    if e.kind=="chest" then chests[id]=e else buildings[id]=e end
   end
   parts.structures.buildings=buildings
   parts.entities.chests=chests
  elseif field~="lease" then
   parts[route[field] or "world"][field]=v
  end
 end
 return parts
end
local function equal(a,b)
 if a==b then return true end
 if type(a)~="table" or type(b)~="table" then return false end
 for k,v in pairs(a) do if not equal(v,b[k]) then return false end end
 for k in pairs(b) do if a[k]==nil then return false end end
 return true
end
local function cleanup(keys)
 for _,k in pairs(keys) do discard(k) end
end
local function retire(old,keep)
 if not old then return end
 if old.snapshotKey then discard(old.snapshotKey) end
 if old.parts then
  for _,name in ipairs(names) do
   local k=old.parts[name]
   if k and (not keep or keep[name]~=k) then discard(k) end
  end
 end
end
local function stage(w,previous)
 local parts=split(w)
 local prior=previous and previous.refs and split(previous.data)
 local refs,newKeys,pending={},{},{}
 for _,name in ipairs(names) do
  if prior and equal(parts[name],prior[name]) then
   refs[name]=previous.refs[name]
  else
   local k="s_"..Http:GenerateGUID(false)
   local part={schema=2,owner=w.owner,worldId=w.worldId,category=name,key=k,data=parts[name]}
   local valid,err=pcall(checkSize,part)
   if not valid then warn("Invalid world part",name,err); return nil end
   refs[name]=k
   table.insert(pending,part)
  end
 end
 for _,part in ipairs(pending) do
  local k=part.key
  table.insert(newKeys,k)
  local written=retry({Enum.DataStoreRequestType.StandardWrite},function()
   if RunService:IsStudio() then studio[k]=clone(part) else db:SetAsync(k,part) end
  end)
  if not written then cleanup(newKeys); return nil end
 end
 return refs,newKeys
end
local function manifest(w,refs,revision)
 -- Both legacy readers must refuse to treat this manifest as an inline world.
 return {owner=w.owner,name=w.name,size=w.size,created=w.created,lastPlayed=w.lastPlayed,
  playTime=w.playTime,settings=w.settings,freeWorld=w.freeWorld,generator=0,
  format=2,worldGenerator=w.generator,parts=refs,revision=revision}
end
local function assemble(index,owner,id)
 if index.format~=2 or type(index.parts)~="table" or type(index.revision)~="string" then return nil end
 local w,chests={}
 for _,name in ipairs(names) do
  local k=index.parts[name]
  if type(k)~="string" or not k:match("^s_[%x%-]+$") then return nil end
  local ok,p=read(k)
  if not ok or type(p)~="table" or p.schema~=2 or p.owner~=owner or p.worldId~=id
   or p.key~=k or p.category~=name or type(p.data)~="table" then return nil end
  for field,v in pairs(p.data) do
   if name=="entities" and field=="chests" then chests=v
   elseif (route[field] or "world")~=name or field=="lease" then return nil
   else w[field]=v end
  end
 end
 if chests then
  if type(chests)~="table" or type(w.buildings)~="table" then return nil end
  for key,e in pairs(chests) do
   if w.buildings[key] or type(e)~="table" or e.kind~="chest" then return nil end
   w.buildings[key]=e
  end
 end
 if w.owner~=owner or w.worldId~=id or w.generator~=index.worldGenerator
  or type(w.edits)~="table" or type(w.layout)~="table" then return nil end
 return w
end
function Store.list(owner)
 local ok,doc=read(key(owner))
 if not ok or not pcall(normalize,doc) then return nil,"Falha ao carregar mundos." end
	local result={}
	for id,w in pairs(normalize(doc).worlds) do
		table.insert(result,{id=id,name=w.name,size=w.size,created=w.created,lastPlayed=w.lastPlayed,playTime=w.playTime or 0,settings=Directory.settings(w.settings),freeWorld=w.freeWorld==true,active=type(w.lease)=="table" and w.lease.expires>os.time()})
	end
	table.sort(result,function(a,b) return a.lastPlayed>b.lastPlayed end)
	return result
end
function Store.create(owner,name,size,seed,width,settings,free)
 local id=Http:GenerateGUID(false)
 local now=os.time()
 local layout=Layout.new(width,false)
 layout.biomeRevision=8
 local w={worldId=id,name=name,size=size,seed=seed,width=width,owner=owner,
  created=now,lastPlayed=now,playTime=0,generator=Store.GeneratorVersion,edits={},
  layout=layout,settings=Directory.settings(settings),freeWorld=free==true,
  gameMode=if free then "free" else "survival"}
 local refs,newKeys=stage(w)
 if not refs then return nil,"Falha ao salvar o novo mundo." end
 local revision=Http:GenerateGUID(false)
 local reason,attempted
 local ok=update(owner,function(doc)
  reason=nil
  if doc.worlds[id] then return nil end
  local count=0
  for _ in pairs(doc.worlds) do count+=1 end
  if count>=Store.MaxWorlds then reason="Limite de 6 mundos atingido."; return nil end
  attempted=true
  doc.worlds[id]=manifest(w,refs,revision)
  return doc
 end)
 if not ok then
  local loaded,doc=read(key(owner))
  local saved=loaded and type(doc)=="table" and type(doc.worlds)=="table" and doc.worlds[id]
  if not saved then
   if not attempted then cleanup(newKeys) end
   return nil,"Falha ao salvar o novo mundo."
  end
 end
 if reason then cleanup(newKeys); return nil,reason end
 return id
end
function Store.configure(owner,id,settings,keep)
 local accepted=false
 local ok=update(owner,function(doc)
  accepted=false; local w=doc.worlds[id]
  if not w or w.owner~=owner or (w.lease and w.lease.expires>os.time()) then return nil end
  local nextSettings=Directory.settings(settings)
  -- Difficulty is immutable for the life of the world (future account rewards).
  nextSettings.difficulty=Directory.settings(w.settings).difficulty
  if keep then for _,uid in ipairs(Directory.settings(w.settings).invites) do if #nextSettings.invites<20 and not table.find(nextSettings.invites,uid) then table.insert(nextSettings.invites,uid) end end end
  w.settings=nextSettings; accepted=true; return doc
 end)
 return ok and accepted
end
function Store.delete(owner,id)
 local obsolete
	local reason
	local ok=update(owner,function(doc)
		reason=nil
		local w=doc.worlds[id]
		if not w then return nil end
		if w.lease and w.lease.expires>os.time() then reason="O mundo está aberto em outro servidor."; return nil end
		obsolete=w
		doc.worlds[id]=nil
		return doc
	end)
	if ok and not reason then retire(obsolete) end
	return ok and not reason,reason or (not ok and "Falha ao excluir mundo." or nil)
end
local sessions={}
function Store.unlock(owner,id,token)
 local accepted,attempted=false,false
 local ok=update(owner,function(doc)
  accepted=false
  local w=doc.worlds[id]
  if not w or w.owner~=owner or not w.lease or w.lease.token~=token then return nil end
  attempted=true
  w.lease=nil
  accepted=true
  return doc
 end)
 if attempted and (not ok or not accepted) then
  local loaded,doc=read(key(owner))
  local w=loaded and type(doc)=="table" and type(doc.worlds)=="table" and doc.worlds[id]
  if w and w.owner==owner and (not w.lease or w.lease.token~=token) then
   sessions[token]=nil
   return true
  end
 end
 if ok and accepted then sessions[token]=nil end
 return ok and accepted
end
function Store.acquire(owner,id,token)
	local record,reason
	local ok=update(owner,function(doc)
		record=nil; reason=nil
		local w=doc.worlds[id]
		if not w or w.owner~=owner then reason="Mundo não encontrado."; return nil end
		local now=os.time()
		if w.lease and w.lease.token~=token and w.lease.expires>now then reason="Mundo aberto em outro servidor. Tente novamente."; return nil end
		if not Versions.supports(w.worldGenerator or w.sourceGenerator or w.generator) then reason="Versão do gerador incompatível."; return nil end
		w.lease={token=token,expires=now+Store.LeaseSeconds}
		w.lastPlayed=now
		record=w
		return doc
	end)
	if not ok then return nil,"Falha ao carregar os dados." end
 if not record then return nil,reason end
 local index=record
 if index.format or index.parts or index.snapshotKey then
  local data
  if index.format or index.parts then
   data=assemble(index,owner,id)
  else
   local loaded,old=read(index.snapshotKey)
   if loaded and type(old)=="table" and old.owner==owner and old.worldId==id
    and old.generator==index.sourceGenerator and type(old.edits)=="table" and type(old.layout)=="table" then
    data=old
   end
  end
  if not data then
   Store.unlock(owner,id,token)
   return nil,"Dados do mundo indisponíveis. Tente novamente."
  end
  data.settings=index.settings
  data.lease=index.lease
  data.lastPlayed=index.lastPlayed
  record=data
 end
 record.worldId=id
 sessions[token]={data=clone(record),refs=index.parts,revision=index.revision}
 return record
end
function Store.save(owner,id,token,snapshot,release)
 local session=sessions[token]
 local base=session and session.data
 if not base or base.owner~=owner or base.worldId~=id then return false end
 if type(snapshot)~="table" or type(snapshot.edits)~="table" or type(snapshot.layout)~="table" then
  warn("World snapshot missing required data")
  return false
 end
 local w={}
 for field,value in pairs(base) do w[field]=value end
 local now=os.time()
 w.worldId=id
 if snapshot.sharedMap then w.sharedMap=snapshot.sharedMap end
 w.lease=nil
		w.edits=snapshot.edits; w.position=snapshot.position
		if snapshot.layout then w.layout=snapshot.layout end
  if snapshot.forestKing then w.forestKing=snapshot.forestKing end
		if snapshot.inventory then w.inventory=snapshot.inventory end
		if snapshot.drops then w.drops=snapshot.drops end
		if snapshot.treeTiles then w.treeTiles=snapshot.treeTiles end
  if snapshot.clearedStumps then w.clearedStumps=snapshot.clearedStumps end
  if snapshot.plantedTrees then w.plantedTrees=snapshot.plantedTrees end
  if snapshot.worldTime then w.worldTime=if w.freeWorld then snapshot.worldTime else math.max(w.worldTime or 0,snapshot.worldTime) end
  if w.freeWorld then w.gameMode=if snapshot.gameMode=="free" then "free" else "survival" end
		if snapshot.cavePlan then w.cavePlan=snapshot.cavePlan end
		if snapshot.layer then w.layer=snapshot.layer end
		if snapshot.minedOres then
   local nextOres=snapshot.minedOres
   for key,old in pairs(w.minedOres or {}) do
    local bits=nextOres[key] or {0,0}; nextOres[key]=bits
    for i,value in pairs(old) do if type(value)=="number" then bits[i]=bit32.bor(bits[i] or 0,value) end end
   end
   w.minedOres=nextOres
  end
		if snapshot.benches then w.benches=snapshot.benches end
		if snapshot.buildings then
   -- Compact only fields that older and current readers already default.
   for _,e in pairs(snapshot.buildings) do
    if e.inverted==false then e.inverted=nil end
    if e.open==false then e.open=nil end
    if e.moduleAngle==e.angle then e.moduleAngle=nil end
    if type(e.center)=="table" and type(e.p)=="table" and e.center[1]==e.p[1] and e.center[2]==e.p[2] and e.center[3]==e.p[3] then e.center=nil end
   end
   w.buildings=snapshot.buildings
  end
  if snapshot.members then
   -- Member records may be absent in an older/in-flight snapshot. Never erase another player's data.
   local previous=w.members or {}; local incoming=snapshot.members
   for uid,old in pairs(previous) do
    if not incoming[uid] then incoming[uid]=old
    elseif type(old.achievements)=="table" then
     local current=incoming[uid]; local prior=old.achievements
     if type(current.achievements)~="table" then current.achievements=prior
     else
      local nextState=current.achievements
      nextState.earned=nextState.earned or {}; nextState.progress=nextState.progress or {}
      for _,ledger in ipairs({prior.earned or {},prior.legacy or {}}) do for achievement,value in pairs(ledger) do if value==true then nextState.earned[achievement]=true end end end
      for achievement,value in pairs(prior.progress or {}) do if type(value)=="number" and value>(nextState.progress[achievement] or 0) then nextState.progress[achievement]=value end end
     end
    end
   end
   w.members=incoming
  end
  if snapshot.health then w.health=snapshot.health end
		w.playTime=snapshot.playTime; w.lastPlayed=now
 -- Freeze caller-owned tables before the first yielding write.
 w=clone(w)
 local refs,newKeys=stage(w,session)
 if not refs then return false end
 local revision=Http:GenerateGUID(false)
 local accepted,obsolete,expiry,published
 local ok=update(owner,function(doc)
  accepted=false
  local current=doc.worlds[id]
  if not current or current.owner~=owner then return nil end
  if current.revision==revision then
   published=true
   accepted=release or (current.lease and current.lease.token==token)
   expiry=current.lease and current.lease.expires
   return nil
  end
  if current.revision~=session.revision or not current.lease
   or current.lease.token~=token or current.lease.expires<=os.time() then return nil end
  obsolete=current
  expiry=os.time()+Store.LeaseSeconds
  local index=manifest(w,refs,revision)
  index.settings=current.settings
  if not release then index.lease={token=token,expires=expiry} end
  doc.worlds[id]=index
  accepted=true
  return doc
 end)
 if not ok then
  -- On an ambiguous timeout, keep all keys unless publication is confirmed.
  local loaded,doc=read(key(owner))
  local current=loaded and type(doc)=="table" and type(doc.worlds)=="table" and doc.worlds[id]
  if not current or current.revision~=revision then
   if not obsolete then cleanup(newKeys) end
   return false
  end
  if not release and (not current.lease or current.lease.token~=token) then return false end
  expiry=current.lease and current.lease.expires
  accepted=true
 end
 if not accepted then
  -- A later writer may already reuse these keys after a lost response.
  if not published and not obsolete then cleanup(newKeys) end
  return false
 end
 if release then sessions[token]=nil
 else sessions[token]={data=w,refs=refs,revision=revision} end
 retire(obsolete,refs)
 return true,expiry
end
return Store
