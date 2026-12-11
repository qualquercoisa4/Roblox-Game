local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local TeleportService=game:GetService("TeleportService")
local RunService=game:GetService("RunService")
local Http=game:GetService("HttpService")
local Chunk=require(script.Parent:WaitForChild("Chunks"))
local Edits=require(script.Parent:WaitForChild("Edits"))
local Store=require(script.Parent:WaitForChild("WorldStore"))
local Scale=require(RS:WaitForChild("WorldScale"))
local Water=require(RS:WaitForChild("WaterSurface"))
local Layout=require(script.Parent:WaitForChild("WorldLayout"))
local Catalog=require(script.Parent:WaitForChild("BiomeCatalog"))
local Survival=require(script.Parent:WaitForChild("Survival"))
local LOBBY=106517157314333
local CHUNK=Scale.ChunkStuds
local GENERATE_RADIUS,RETAIN_RADIUS,INITIAL_RADIUS=6,9,3
Players.CharacterAutoLoads=false
workspace:SetAttribute("WorldReady",false)
workspace:SetAttribute("GenerationStatus","Carregando dados...")
workspace:SetAttribute("GenerationProgress",0)
workspace:SetAttribute("SaveStatus","Preparando...")
local event=Instance.new("RemoteEvent"); event.Name="WorldEvent"; event.Parent=RS
local config,spawn,ownerId,worldId,token,leaseUntil
local acquired,starting,closing,saving,released=false,false,false,false,false
local lastPos,lastSave,sessionStart,baseTime=nil,0,0,0
local readyPlayers,busy={},{}
local survivalRevision,savedSurvivalRevision=0,0
local function copy(v)
	if type(v)~="table" then return v end
	local out={}
	for k,x in pairs(v) do out[k]=copy(x) end
	return out
end
local function safePosition(v)
	return config and typeof(v)=="Vector3" and math.abs(v.X)<Layout.OceanLimit*CHUNK-4 and math.abs(v.Z)<Layout.OceanLimit*CHUNK-4 and v.Y>-22 and v.Y<180
end
local function capture(player)
	local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local hum=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if root and hum and hum.Health>0 and safePosition(root.Position) then
		local p=root.Position
		if config.layout then
			local cx,cz=math.floor(p.X/CHUNK),math.floor(p.Z/CHUNK)
			for dx=-1,1 do for dz=-1,1 do Layout.mark(config.layout,cx+dx,cz+dz) end end
		end
		local sea,depth=Water.sample(p)
		if hum.FloorMaterial~=Enum.Material.Air or (sea and depth>=2 and p.Y<=sea+2) then
			lastPos={p.X,p.Y,p.Z}
		end
	end
end
local function notify(player,msg)
	if player and player.Parent then event:FireClient(player,msg) end
end
local function save(release)
	if not acquired or released then return released end
	local deadline=os.clock()+18
	while saving and os.clock()<deadline do task.wait(.1) end
	if saving then return false end
	if released then return true end
	saving=true
	workspace:SetAttribute("SaveStatus","Salvando...")
	local revision=survivalRevision
	local inventory,drops=Survival.snapshot()
	local snapshot={edits=copy(Edits.data() or config.edits or {}),position=copy(lastPos),playTime=baseTime+math.max(0,os.time()-sessionStart),layout=copy(config.layout),inventory=copy(inventory),drops=copy(drops),treeTiles=copy(Edits.tiles() or config.treeTiles)}
	local callOK,ok=pcall(Store.save,ownerId,worldId,token,snapshot,release)
	ok=callOK and ok
	if ok then
		lastSave=os.clock()
		savedSurvivalRevision=revision
		if release then released=true else leaseUntil=os.time()+Store.LeaseSeconds end
		workspace:SetAttribute("SaveStatus","Salvo")
	else
		workspace:SetAttribute("SaveStatus","Falha ao salvar — tentando novamente")
	end
	saving=false
	return ok==true
end
local function returnLobby(player)
	if busy[player] then return end
	busy[player]=true
	if acquired and not released and player.UserId==ownerId then
		closing=true
		capture(player)
		if not save(false) then
			closing=false; busy[player]=nil
			notify(player,"Não foi possível salvar. Tente voltar novamente.")
			return
		end
	end
	local ok=pcall(function() TeleportService:TeleportAsync(LOBBY,{player}) end)
	if not ok then if player.UserId==ownerId then closing=false end; busy[player]=nil; notify(player,"Não foi possível retornar.") end
	task.delay(15,function()
		if player.Parent and busy[player] then if player.UserId==ownerId then closing=false end; busy[player]=nil; notify(player,"Tente retornar novamente.") end
	end)
end
TeleportService.TeleportInitFailed:Connect(function(player)
	if player.UserId==ownerId then closing=false end; busy[player]=nil; notify(player,"Não foi possível retornar.")
end)
local terrainParams=RaycastParams.new()
terrainParams.FilterType=Enum.RaycastFilterType.Include
terrainParams.FilterDescendantsInstances={workspace.Terrain}
local function ground(x,z)
	local hit=workspace:Raycast(Vector3.new(x,120,z),Vector3.new(0,-150,0),terrainParams)
	return if hit then hit.Position.Y else Chunk.height(x,z)
end
event.OnServerEvent:Connect(function(player,action)
	if action=="return" then returnLobby(player) end
end)
local function loadPlayer(player)
	if not player.Parent or readyPlayers[player] then return end
	readyPlayers[player]=true
	player.RespawnLocation=spawn
	local function respawn()
		if player.Parent and readyPlayers[player] then player:LoadCharacter() end
	end
	player.CharacterAdded:Connect(function(character)
		local hum=character:WaitForChild("Humanoid",10)
		if hum then hum.Died:Connect(function() task.delay(3,respawn) end) end
	end)
	respawn()
end
local function start(player,record)
	config=record
	lastPos=copy(record.position)
	baseTime=record.playTime or 0
	sessionStart=os.time()
	Edits.init(record.edits,Store.MaxEdits,record.treeTiles)
	Survival.init(record,player,function()
		return acquired and not released and not closing and os.time()<leaseUntil-5 and workspace:GetAttribute("WorldReady")==true and readyPlayers[player]==true
	end,function() survivalRevision+=1 end)
	workspace:SetAttribute("WorldName",record.name)
	workspace:SetAttribute("WorldSize",record.size)
	workspace:SetAttribute("WorldSeed",record.seed)
	workspace:SetAttribute("WorldId",worldId)
	local layout,changed=Layout.plan(record,Catalog.Definitions)
	record.layout=layout
	if changed and not save(false) then error("Não foi possível confirmar a atualização do mundo no salvamento") end
	local size=record.width
	assert(type(size)=="number" and size>0 and size%(CHUNK*2)==0,"Invalid saved world width")
	workspace:SetAttribute("GeneratorVersion",record.generator)
	local bounds=layout.bounds
	workspace:SetAttribute("WorldWidthStuds",(bounds.maxX-bounds.minX+1)*CHUNK)
	workspace:SetAttribute("WorldWidthChunks",bounds.maxX-bounds.minX+1)
	workspace:SetAttribute("WorldDepthStuds",(bounds.maxZ-bounds.minZ+1)*CHUNK)
	workspace:SetAttribute("WorldDepthChunks",bounds.maxZ-bounds.minZ+1)
	workspace:SetAttribute("ChunkSizeStuds",CHUNK)
	Chunk.init(record.seed,size,record.generator,record)
	local lighting=game:GetService("Lighting")
	local atmosphere=Instance.new("Atmosphere")
	atmosphere.Name="ForestAtmosphere"; atmosphere.Density=.22; atmosphere.Offset=.1; atmosphere.Haze=1.15; atmosphere.Glare=0
	atmosphere.Color=Color3.fromRGB(224,231,219); atmosphere.Decay=Color3.fromRGB(133,151,129); atmosphere.Parent=lighting
	local pos=Vector3.zero
	if type(lastPos)=="table" and type(lastPos[1])=="number" and type(lastPos[2])=="number" and type(lastPos[3])=="number" then
		local candidate=Vector3.new(lastPos[1],lastPos[2],lastPos[3])
		if safePosition(candidate) then pos=candidate end
	end
	local sx,sz=math.floor(pos.X/CHUNK),math.floor(pos.Z/CHUNK)
	local jobs={}
	local included={}
	local function addRegion(cx,cz,radius)
		for dx=-radius,radius do for dz=-radius,radius do
			local x,z=cx+dx,cz+dz
			local key=x..":"..z
			if Chunk.valid(x,z) and not included[key] then included[key]=true; table.insert(jobs,{x,z}) end
		end end
	end
	addRegion(sx,sz,INITIAL_RADIUS)
	addRegion(0,0,1)
	for i,job in ipairs(jobs) do
		if released or not player.Parent then return end
		workspace:SetAttribute("GenerationStatus",string.format("Gerando chunk %d de %d...",i,#jobs))
		Chunk.generate(job[1],job[2])
		workspace:SetAttribute("GenerationProgress",i/#jobs)
		task.wait()
	end
	workspace:SetAttribute("GenerationStatus","Preparando nascimento...")
	spawn=Instance.new("SpawnLocation"); spawn.Name="WorldSpawn"; spawn.Size=Vector3.new(6,1,6)
	local sea,depth=Water.sample(pos)
	local floorY=ground(pos.X,pos.Z)
	local y=if sea and depth>=3 then math.max(sea-.5,pos.Y-2) else math.max(floorY+1,pos.Y-2)
	spawn.Position=Vector3.new(pos.X,y,pos.Z)
	spawn.Anchored=true; spawn.Neutral=true; spawn.Duration=0; spawn.Transparency=1; spawn.CanCollide=false; spawn.Parent=workspace
	workspace:SetAttribute("WorldReady",true)
	workspace:SetAttribute("SaveStatus","Salvo")
	Survival.start()
	task.spawn(loadPlayer,player)
	lastSave=os.clock()
	task.spawn(function()
		while not released do
			local wanted,retain={},{}
			for _,p in ipairs(Players:GetPlayers()) do
				local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if root and readyPlayers[p] then
					local v=root.Position
					local cx,cz=math.floor(v.X/CHUNK),math.floor(v.Z/CHUNK)
					local limit=Layout.OceanLimit*CHUNK
					if math.abs(v.X)>limit-3 or math.abs(v.Z)>limit-3 or v.Y<-25 then
						p.Character:PivotTo(spawn.CFrame+Vector3.new(0,5,0))
						cx,cz=sx,sz
					else capture(p) end
					for dx=-RETAIN_RADIUS,RETAIN_RADIUS do for dz=-RETAIN_RADIUS,RETAIN_RADIUS do
						local x,z=cx+dx,cz+dz
						if Chunk.valid(x,z) then
							local k=x..":"..z; retain[k]=true
							local dist=math.max(math.abs(dx),math.abs(dz))
							if dist<=GENERATE_RADIUS and not Chunk.has(x,z) then
								wanted[k]={x=x,z=z,dist=dist}
							end
						end
					end end
				end
			end
			local queue={}
			for _,v in pairs(wanted) do table.insert(queue,v) end
			table.sort(queue,function(a,b) return a.dist<b.dist end)
			for i=1,math.min(8,#queue) do
				local q=queue[i]
				local ok,err=pcall(Chunk.generate,q.x,q.z)
				if not ok then warn("Chunk generation:",q.x,q.z,err); task.wait(1) end
				task.wait()
			end
			-- Edits remain in the authoritative delta table when visual chunks are evicted.
			local evict={}
			for k,v in pairs(Chunk.entries()) do
				if not retain[k] and (math.abs(v.x-sx)>1 or math.abs(v.z-sz)>1) and (math.abs(v.x)>1 or math.abs(v.z)>1) then table.insert(evict,v) end
			end
			for i=1,math.min(8,#evict) do local v=evict[i]; Chunk.remove(v.x,v.z); task.wait() end
			task.wait(.18)
		end
	end)
	task.spawn(function()
		while not released and player.Parent do
			task.wait(2)
			if not closing and not saving and (os.clock()-lastSave>=30 or (survivalRevision~=savedSurvivalRevision and os.clock()-lastSave>=5)) then save(false) end
		end
	end)
end
local function added(player)
	if starting or acquired then
		notify(player,"Este mundo está reservado ao proprietário.")
		task.delay(1,function() if player.Parent then returnLobby(player) end end)
		return
	end
	local join=player:GetJoinData()
	local d=join.TeleportData
	local studio=RunService:IsStudio()
	if not studio and (join.SourcePlaceId~=LOBBY or type(d)~="table" or d.version~=2 or d.owner~=player.UserId or type(d.worldId)~="string" or #d.worldId>40) then
		workspace:SetAttribute("GenerationStatus","Entre pelo lobby para abrir um mundo salvo.")
		return
	end
	starting=true
	ownerId=player.UserId; token=Http:GenerateGUID(false)
	if studio then
		worldId=Store.create(ownerId,"Mundo de teste","Small",12345,Scale.WidthStuds.Small)
	else worldId=d.worldId end
	if not worldId then workspace:SetAttribute("GenerationStatus","Falha ao criar mundo de teste."); starting=false; return end
	local record,err=Store.acquire(ownerId,worldId,token)
	if not record then
		workspace:SetAttribute("GenerationStatus",err or "Mundo indisponível.")
		starting=false
		return
	end
	acquired=true; leaseUntil=os.time()+Store.LeaseSeconds
	config=record; lastPos=copy(record.position); baseTime=record.playTime or 0; sessionStart=os.time()
	Edits.init(record.edits,Store.MaxEdits,record.treeTiles)
	if not player.Parent then save(true); return end
	local ok,failure=xpcall(function() start(player,record) end,debug.traceback)
	if not ok then
		warn("World generation failed:",failure)
		workspace:SetAttribute("GenerationStatus","Falha ao gerar terreno. Volte ao lobby.")
		workspace:SetAttribute("GenerationError",string.sub(tostring(failure),1,350))
		save(true)
	end
end
Players.PlayerAdded:Connect(added)
Players.PlayerRemoving:Connect(function(p)
	if p.UserId==ownerId then closing=true; capture(p); if acquired then save(true) end end
	readyPlayers[p]=nil; busy[p]=nil
end)
game:BindToClose(function()
	closing=true
	if acquired and not released then
		for _,p in ipairs(Players:GetPlayers()) do if p.UserId==ownerId then capture(p) end end
		save(true)
	end
end)
for _,p in ipairs(Players:GetPlayers()) do task.spawn(added,p) end
