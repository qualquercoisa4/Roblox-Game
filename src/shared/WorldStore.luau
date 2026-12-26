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
Store.metrics={requests=0,retries=0,budgetWaits=0,bytes=0,pages=0,changed=0,recoveries=0}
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
  Store.metrics.budgetWaits=Store.metrics.budgetWaits+1
  task.wait(.2)
 end
 -- Roblox may replenish the budget while the request is queued.
end
local function retry(kind,fn)
 local err
 for i=1,3 do
  local ok,result=pcall(function()
   if not RunService:IsStudio() then budget(kind) end
   Store.metrics.requests=Store.metrics.requests+1
   return fn()
  end)
  if ok then return true,result end
  err=result
  if i<3 then
   Store.metrics.retries=Store.metrics.retries+1
   task.wait(.5*2^(i-1)+math.random()*.35)
  end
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
-- Format 3. Blocks are independently placed, with stable slots across saves.
-- Measure the actual escaped representation, including each block's envelope.
local LIMIT=4194304
local BLOCK=32768
local CAP=LIMIT-1024
local order={"structures","terrain","map","entities","players","world"}
local function guid() return Http:GenerateGUID(false) end
local function validKey(k) return type(k)=="string" and k:match("^s_[%x%-]+$") end
local function descriptor(index)
 if index.format==3 then
  return {format=3,pages=index.pages,revision=index.revision,worldGenerator=index.worldGenerator}
 elseif index.format==2 then
  return {format=2,parts=index.parts,revision=index.revision,worldGenerator=index.worldGenerator}
 elseif index.snapshotKey then
  return {snapshotKey=index.snapshotKey,sourceGenerator=index.sourceGenerator}
 end
 -- Inline saves retain their original payload until the next successful save.
 local original=clone(index)
 original.lease=nil
 return {inline=original}
end
local function keysOf(entry,out)
 if not entry then return end
 if entry.snapshotKey then out[entry.snapshotKey]=true end
 for _,k in pairs(entry.parts or {}) do out[k]=true end
 for _,page in ipairs(entry.pages or {}) do out[page.key]=true end
end
local function retire(doc,entry,keep)
 local old,live={},{}
 keysOf(entry,old)
 keysOf(keep,live)
 if keep then keysOf(keep.previous,live) end
 doc.garbage=doc.garbage or {}
 for k in pairs(old) do
  if not live[k] and validKey(k) then doc.garbage[k]=os.time() end
 end
end
-- Reservations are removed in the SAME transaction that publishes the page list.
-- Expired reservations cannot publish, even if their server resumes later.
local function expire(doc)
 for revision,job in pairs(doc.pending or {}) do
  if job.expires<=os.time() then
   doc.garbage=doc.garbage or {}
   for _,k in ipairs(job.keys) do doc.garbage[k]=os.time() end
   doc.pending[revision]=nil
  end
 end
end
local collecting={}
local function collect(owner,doc)
 if collecting[owner] or not doc then return end
 local due=false
 for _,job in pairs(doc.pending or {}) do if job.expires<=os.time() then due=true end end
 if not due and not next(doc.garbage or {}) then return end
 collecting[owner]=true
 task.spawn(function()
  local ok,err=pcall(function()
   local batch={}
   local success=update(owner,function(latest)
    batch={}
    expire(latest)
    local live={}
    for _,entry in pairs(latest.worlds) do
     keysOf(entry,live); keysOf(entry.previous,live)
    end
    for _,job in pairs(latest.pending or {}) do
     for _,k in ipairs(job.keys) do live[k]=true end
    end
    for k in pairs(latest.garbage or {}) do
     if validKey(k) and not live[k] then table.insert(batch,k) end
     if #batch>=24 then break end
    end
    if due then return latest end
    return nil
   end)
   if not success then return end
   local removed={}
   for _,k in ipairs(batch) do
    local done=retry({Enum.DataStoreRequestType.StandardRemove},function()
     if RunService:IsStudio() then studio[k]=nil else db:RemoveAsync(k) end
    end)
    if done then table.insert(removed,k) end
   end
   if #removed>0 then
    update(owner,function(latest)
     if not latest.garbage then return nil end
     for _,k in ipairs(removed) do latest.garbage[k]=nil end
     return latest
    end)
   end
  end)
  collecting[owner]=nil
  if not ok then warn("World cleanup deferred",err) end
 end)
end
local function blocksFor(w,session)
 local parts=split(w)
 local prior=session and session.cache and split(session.data)
 local blocks={}
 for _,name in ipairs(order) do
  local cached=prior and session.cache[name]
  if cached and equal(parts[name],prior[name]) then
   blocks[name]=cached
  else
   local raw=Http:JSONEncode(parts[name])
   local list={}
   local first=1
   while first<=#raw do
    local last=math.min(first+BLOCK-1,#raw)
    while last<#raw and raw:byte(last+1)>=128 and raw:byte(last+1)<192 do last=last-1 end
    assert(last>=first,"Invalid UTF-8 block")
    local item={name=name,n=#list+1,text=raw:sub(first,last)}
    table.insert(list,{item=item,size=#Http:JSONEncode(item)+1})
    first=last+1
   end
   blocks[name]=list
  end
 end
 return blocks
end
local function pack(w,session)
 local blocks=blocksFor(w,session)
 local pages,waiting,slots={},{},{}
 local function put(page,b)
  if page.used+b.size>CAP then return false end
  page.used=page.used+b.size
  table.insert(page.items,b.item)
  return true
 end
 for _,old in ipairs(session and session.pages or {}) do
  local page={used=0,items={},old=old}
  table.insert(pages,page)
  for _,item in ipairs(old.items) do
   local b=blocks[item.name][item.n]
   if b and b.item.text==item.text then assert(put(page,b))
   elseif b then slots[b]=page end
  end
 end
 for _,name in ipairs(order) do
  for _,b in ipairs(blocks[name]) do
   if not session or not session.cache or not session.cache[name][b.item.n]
    or session.cache[name][b.item.n].item.text~=b.item.text then
    if not slots[b] or not put(slots[b],b) then table.insert(waiting,b) end
   end
  end
 end
 for _,b in ipairs(waiting) do
  local placed=false
  for _,page in ipairs(pages) do if put(page,b) then placed=true; break end end
  if not placed then
   assert(#pages<6,"World exceeds six-page capacity")
   local page={used=0,items={}}
   assert(put(page,b)); table.insert(pages,page)
  end
 end
 local refs,active,writes,total={},{},{},0
 for _,page in ipairs(pages) do
  if #page.items>0 then
   local data=page.old
   if not data or not equal(page.items,data.items) then
    data={schema=3,owner=w.owner,worldId=w.worldId,key="s_"..guid(),items=page.items}
    table.insert(writes,data)
   end
   local bytes=#Http:JSONEncode(data)
   assert(bytes<=LIMIT,"World page oversized")
   total=total+bytes
   table.insert(refs,{key=data.key,bytes=bytes,count=#data.items})
   table.insert(active,data)
  end
 end
 return {pages=active,cache=blocks,refs=refs,writes=writes,bytes=total}
end
local function stage(w,session,revision)
 local ok,plan=pcall(pack,w,session)
 if not ok then warn("World packing failed",plan); return nil end
 Store.metrics.bytes=plan.bytes
 Store.metrics.pages=#plan.refs
 Store.metrics.changed=#plan.writes
 if plan.bytes>CAP*5 then warn("World nearing capacity",w.worldId,plan.bytes) end
 if #plan.writes==0 then return plan end
 local keys={}
 for _,data in ipairs(plan.writes) do table.insert(keys,data.key) end
 local reserved=false
 local success=update(w.owner,function(doc)
  reserved=false
  expire(doc)
  local entry=doc.worlds[w.worldId]
  if session then
   if not entry or not entry.lease or entry.lease.token~=session.token or entry.lease.expires<=os.time()
    or entry.revision~=session.revision then return nil end
  else
   local count=0
   for _ in pairs(doc.worlds) do count=count+1 end
   if count>=Store.MaxWorlds then return nil end
  end
  doc.pending=doc.pending or {}
  doc.pending[revision]={keys=keys,expires=os.time()+600}
  reserved=true
  return doc
 end)
 if not success or not reserved then return nil end
 for _,data in ipairs(plan.writes) do
  local written=retry({Enum.DataStoreRequestType.StandardWrite},function()
   if RunService:IsStudio() then studio[data.key]=clone(data) else db:SetAsync(data.key,data) end
  end)
  if not written then return nil end
 end
 return plan
end
local function consume(doc,plan,revision)
 if #plan.writes==0 then return true end
 local job=doc.pending and doc.pending[revision]
 if not job or job.expires<=os.time() then return false end
 doc.pending[revision]=nil
 return true
end
local function manifest(w,plan,revision)
 return {owner=w.owner,name=w.name,size=w.size,created=w.created,lastPlayed=w.lastPlayed,
  playTime=w.playTime,settings=w.settings,freeWorld=w.freeWorld,generator=0,
  format=3,worldGenerator=w.generator,pages=plan.refs,revision=revision}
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
local function readPages(index,owner,id)
 local refs=index.pages
 assert(type(refs)=="table" and #refs>=1 and #refs<=6 and type(index.revision)=="string")
 local pages,cache={},{}
 for _,name in ipairs(names) do cache[name]={} end
 -- Join each pair before launching more requests, including failed ones.
 for start=1,#refs,2 do
  local remaining=math.min(2,#refs-start+1)
  local failed=false
  for i=start,math.min(start+1,#refs) do
   local slot=i
   task.spawn(function()
    local ok,result=pcall(function()
     local ref=refs[slot]
     assert(validKey(ref.key))
     local loaded,p=read(ref.key)
     if not loaded then failed=true; return end
     pages[slot]=p
    end)
    if not ok then failed=true; warn("World read failed",result) end
    remaining=remaining-1
   end)
  end
  while remaining>0 do task.wait() end
  if failed then return nil,"transient" end
 end
 for i,ref in ipairs(refs) do
  local p=pages[i]
  assert(type(p)=="table" and p.owner==owner and p.worldId==id and p.schema==3
   and p.key==ref.key and type(p.items)=="table" and #p.items==ref.count)
  for _,item in ipairs(p.items) do
   local group=cache[item.name]
   assert(group and type(item.n)=="number" and item.n>=1 and item.n<=2048 and item.n%1==0
    and not group[item.n] and type(item.text)=="string")
   group[item.n]={item=item,size=#Http:JSONEncode(item)+1}
  end
 end
 local w,chests={}
 for _,name in ipairs(names) do
  local fragments={}
  local count=0
  for i,b in pairs(cache[name]) do fragments[i]=b.item.text; count=count+1 end
  assert(count>0 and #fragments==count)
  local part=Http:JSONDecode(table.concat(fragments))
  assert(type(part)=="table")
  for field,v in pairs(part) do
   if name=="entities" and field=="chests" then chests=v
   else
    assert((route[field] or "world")==name and field~="lease")
    w[field]=v
   end
  end
 end
 for k,e in pairs(chests or {}) do
  assert(e.kind=="chest" and not w.buildings[k])
  w.buildings[k]=e
 end
 assert(w.owner==owner and w.worldId==id and w.generator==index.worldGenerator
  and type(w.edits)=="table" and type(w.layout)=="table")
 return w,nil,pages,cache
end
local function restore(index,owner,id)
 if index.format==3 then return readPages(index,owner,id) end
 if index.format==2 then return assemble(index,owner,id) end
 if index.snapshotKey then
  local loaded,old=read(index.snapshotKey)
  if not loaded then return nil,"transient" end
  if type(old)=="table" and old.owner==owner and old.worldId==id and old.generator==index.sourceGenerator
   and type(old.edits)=="table" and type(old.layout)=="table" then return old end
 elseif not index.format then
  local old=index.inline or index
  if old.owner==owner and type(old.edits)=="table" and type(old.layout)=="table" then return clone(old) end
 end
 return nil
end
function Store.list(owner)
 local ok,doc=read(key(owner))
 if not ok or not pcall(normalize,doc) then return nil,"Falha ao carregar mundos." end
 collect(owner,doc)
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
 local revision=guid()
 local plan=stage(w,nil,revision)
 if not plan then return nil,"Verifique o limite de 6 mundos ou tente novamente." end
 local accepted=false
 local ok,doc=update(owner,function(latest)
  accepted=false
  if latest.worlds[id] then accepted=latest.worlds[id].revision==revision; return nil end
  local count=0
  for _ in pairs(latest.worlds) do count=count+1 end
  if count>=Store.MaxWorlds or not consume(latest,plan,revision) then return nil end
  latest.worlds[id]=manifest(w,plan,revision)
  accepted=true
  return latest
 end)
 if not ok then
  local loaded,current=read(key(owner))
  accepted=loaded and current and current.worlds and current.worlds[id] and current.worlds[id].revision==revision
 end
 if not accepted then return nil,"Falha ao salvar o novo mundo." end
 collect(owner,doc)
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
 local reason
 local ok,doc=update(owner,function(latest)
  reason=nil
  local w=latest.worlds[id]
  if not w then return nil end
  if w.owner~=owner or (w.lease and w.lease.expires>os.time()) then reason="Mundo indisponível."; return nil end
  retire(latest,w)
  retire(latest,w.previous)
  latest.worlds[id]=nil
  return latest
 end)
 if ok then collect(owner,doc) end
 return ok and not reason,reason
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
 local valid,data,status,pages,cache=pcall(restore,index,owner,id)
 local recovered=false
 if (not valid or not data) and status~="transient" and index.format==3 and index.previous then
  valid,data,status,pages,cache=pcall(restore,index.previous,owner,id)
  recovered=valid and data~=nil
 end
 if not valid or not data then
  Store.unlock(owner,id,token)
  return nil,"Dados do mundo indisponíveis. Tente novamente."
 end
 if recovered then
  warn("Recovered previous complete world revision",id)
  Store.metrics.recoveries=Store.metrics.recoveries+1
 end
 if pages then
  Store.metrics.pages=#pages
  Store.metrics.bytes=0
  local source=recovered and index.previous or index
  for _,ref in ipairs(source.pages) do Store.metrics.bytes=Store.metrics.bytes+(tonumber(ref.bytes) or 0) end
 end
 data.settings=index.settings
 data.lease=index.lease
 data.lastPlayed=index.lastPlayed
 data.worldId=id
 sessions[token]={data=clone(data),token=token,pages=pages,cache=cache,revision=index.revision,recovered=recovered}
 return data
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
 local revision=guid()
 local plan=stage(w,session,revision)
 if not plan then return false end
 local accepted,expiry
 local ok,doc=update(owner,function(latest)
  accepted=false
  local current=latest.worlds[id]
  if not current or current.owner~=owner then return nil end
  if current.revision==revision then
   accepted=release or (current.lease and current.lease.token==token)
   expiry=current.lease and current.lease.expires
   return nil
  end
  if current.revision~=session.revision or not current.lease or current.lease.token~=token
   or current.lease.expires<=os.time() or not consume(latest,plan,revision) then return nil end
  expiry=os.time()+Store.LeaseSeconds
  local index=manifest(w,plan,revision)
  index.settings=current.settings
  if not session.recovered and #plan.writes==0 then
   index.previous=current.previous
  elseif session.recovered then
   index.previous=current.previous
   retire(latest,current,index)
  else
   index.previous=descriptor(current)
   retire(latest,current.previous,index)
  end
  if not release then index.lease={token=token,expires=expiry} end
  latest.worlds[id]=index
  accepted=true
  return latest
 end)
 if not ok then
  local loaded,latest=read(key(owner))
  local current=loaded and latest and latest.worlds and latest.worlds[id]
  if not current or current.revision~=revision then return false end
  if not release and (not current.lease or current.lease.token~=token) then return false end
  expiry=current.lease and current.lease.expires
  accepted=true
  doc=latest
 end
 if not accepted then return false end
 if release then sessions[token]=nil
 else sessions[token]={data=w,token=token,pages=plan.pages,cache=plan.cache,revision=revision} end
 collect(owner,doc)
 return true,expiry
end
return Store
