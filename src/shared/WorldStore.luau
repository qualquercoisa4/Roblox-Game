-- One bounded document per owner; all mutations are atomic UpdateAsync operations.
-- World data and the session lease live together, preventing stale writers.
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
	if type(doc)~="table" then doc={schema=1,worlds={}} end
	if doc.schema~=1 or type(doc.worlds)~="table" then error("Unsupported save schema") end
	return doc
end
local function update(owner,callback)
	if RunService:IsStudio() then
		local doc=normalize(studio[owner])
		local result=callback(doc)
		if result then studio[owner]=result end
		return true
	end
	local err
	for i=1,3 do
		local ok,result=pcall(function()
			return db:UpdateAsync(key(owner),function(doc) return callback(normalize(doc)) end)
		end)
		if ok then return true end
		err=result
		if i<3 then task.wait(i) end
	end
	warn("World store update failed",err)
	return false
end
function Store.list(owner)
	local ok,doc
	if RunService:IsStudio() then ok,doc=true,studio[owner]
	else ok,doc=pcall(function()
		local options=Instance.new("DataStoreGetOptions"); options.UseCache=false
		return db:GetAsync(key(owner),options)
	end) end
	if not ok then return nil,"Falha ao carregar mundos." end
	local result={}
	for id,w in pairs(normalize(doc).worlds) do
		table.insert(result,{id=id,name=w.name,size=w.size,created=w.created,lastPlayed=w.lastPlayed,playTime=w.playTime or 0,settings=Directory.settings(w.settings),freeWorld=w.freeWorld==true,active=type(w.lease)=="table" and w.lease.expires>os.time()})
	end
	table.sort(result,function(a,b) return a.lastPlayed>b.lastPlayed end)
	return result
end
function Store.create(owner,name,size,seed,width,settings,free)
	local id=Http:GenerateGUID(false)
	local reason
	local ok=update(owner,function(doc)
		reason=nil
		if doc.worlds[id] then return doc end
		local count=0
		for _ in pairs(doc.worlds) do count+=1 end
		if count>=Store.MaxWorlds then reason="Limite de 6 mundos atingido."; return nil end
		local now=os.time()
		local layout=Layout.new(width,false)
		layout.biomeRevision=8
		doc.worlds[id]={name=name,size=size,seed=seed,width=width,owner=owner,created=now,lastPlayed=now,playTime=0,generator=Store.GeneratorVersion,position=nil,edits={},layout=layout,settings=Directory.settings(settings),freeWorld=free==true,gameMode=if free then "free" else "survival"}
		return doc
	end)
	if not ok then return nil,"Falha ao salvar o novo mundo." end
	if reason then return nil,reason end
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
	local ok=update(owner,function(doc)
		reason=nil
		local w=doc.worlds[id]
		if not w then return nil end
		if w.lease and w.lease.expires>os.time() then reason="O mundo está aberto em outro servidor."; return nil end
		doc.worlds[id]=nil
		return doc
	end)
	return ok and not reason,reason or (not ok and "Falha ao excluir mundo." or nil)
end
function Store.acquire(owner,id,token)
	local record,reason
	local ok=update(owner,function(doc)
		record=nil; reason=nil
		local w=doc.worlds[id]
		if not w or w.owner~=owner then reason="Mundo não encontrado."; return nil end
		local now=os.time()
		if w.lease and w.lease.token~=token and w.lease.expires>now then reason="Mundo aberto em outro servidor. Tente novamente."; return nil end
		if not Versions.supports(w.generator) then reason="Versão do gerador incompatível."; return nil end
		w.lease={token=token,expires=now+Store.LeaseSeconds}
		w.lastPlayed=now
		record=w
		return doc
	end)
	if not ok then return nil,"Falha ao carregar os dados." end
	return record,reason
end
function Store.save(owner,id,token,snapshot,release)
	local accepted=false
	local ok=update(owner,function(doc)
		accepted=false
		local w=doc.worlds[id]
		if not w or not w.lease or w.lease.token~=token then return nil end
		local now=os.time()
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
		w.lease=if release then nil else {token=token,expires=now+Store.LeaseSeconds}
		accepted=true
		return doc
	end)
	return ok and accepted
end
return Store
