-- One bounded document per owner; all mutations are atomic UpdateAsync operations.
-- World data and the session lease live together, preventing stale writers.
local DSS=game:GetService("DataStoreService")
local RunService=game:GetService("RunService")
local Http=game:GetService("HttpService")
local Versions=require(script.Parent:WaitForChild("GeneratorVersions"))
local Layout=require(script.Parent:WaitForChild("WorldLayout"))
local Store={}
-- Session-local only: this recreation never accesses live or persistent saves.
Store.LeaseSeconds=150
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
 local doc=normalize(studio[owner])
 local result=callback(doc)
 if result then studio[owner]=result end
 return true
end
function Store.list(owner)
	local doc=studio[owner]
	local result={}
	for id,w in pairs(normalize(doc).worlds) do
		table.insert(result,{id=id,name=w.name,size=w.size,created=w.created,lastPlayed=w.lastPlayed,playTime=w.playTime or 0,active=type(w.lease)=="table" and w.lease.expires>os.time()})
	end
	table.sort(result,function(a,b) return a.lastPlayed>b.lastPlayed end)
	return result
end
function Store.create(owner,name,size,seed,width)
	local id=Http:GenerateGUID(false)
	local reason
	local ok=update(owner,function(doc)
		reason=nil
		if doc.worlds[id] then return doc end
		local count=0
		for _ in pairs(doc.worlds) do count+=1 end
		if count>=Store.MaxWorlds then reason="Limite de 6 mundos atingido."; return nil end
		local now=os.time()
		doc.worlds[id]={name=name,size=size,seed=seed,width=width,owner=owner,created=now,lastPlayed=now,playTime=0,generator=Store.GeneratorVersion,position=nil,edits={},layout=Layout.new(width,false)}
		return doc
	end)
	if not ok then return nil,"Falha ao salvar o novo mundo." end
	if reason then return nil,reason end
	return id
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
		if snapshot.inventory then w.inventory=snapshot.inventory end
		if snapshot.drops then w.drops=snapshot.drops end
		w.playTime=snapshot.playTime; w.lastPlayed=now
		w.lease=if release then nil else {token=token,expires=now+Store.LeaseSeconds}
		accepted=true
		return doc
	end)
	return ok and accepted
end
return Store
