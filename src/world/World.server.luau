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
local Caves=require(script.Parent:WaitForChild("Caves"))
local LOBBY=106517157314333
local CHUNK=Scale.ChunkStuds
local GENERATE_RADIUS,RETAIN_RADIUS,INITIAL_RADIUS=5,7,3
Players.CharacterAutoLoads=false
workspace:SetAttribute("WorldReady",false)
workspace:SetAttribute("GenerationStatus","Carregando dados...")
workspace:SetAttribute("GenerationProgress",0)
workspace:SetAttribute("SaveStatus","Preparando...")
local event=Instance.new("RemoteEvent"); event.Name="WorldEvent"; event.Parent=RS
local config,spawn,ownerId,worldId,token,leaseUntil
local acquired,starting,closing,saving,released=false,false,false,false,false
local lastPos,lastSave,sessionStart,baseTime=nil,0,0,0
local AUTOSAVE_SECONDS=300
local lastSaveAttempt=-math.huge
local lastNativeSave=-math.huge
local readyPlayers,busy={},{}
local survivalRevision,savedSurvivalRevision=0,0
local layer="surface"
local transitioning=false
local lastTravel=-10
local function copy(v)
	if type(v)~="table" then return v end
	local out={}
	for k,x in pairs(v) do out[k]=copy(x) end
	return out
end
local function safePosition(v)
	return config and typeof(v)=="Vector3" and math.abs(v.X)<Layout.OceanLimit*CHUNK-4 and math.abs(v.Z)<Layout.OceanLimit*CHUNK-4 and ((v.Y>-22 and v.Y<180) or (v.Y>-310 and v.Y< -184))
end
local function capture(player)
	if transitioning then return end
	local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local hum=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if root and hum and hum.Health>0 and safePosition(root.Position) then
		local p=root.Position
		if config.layout and layer=="surface" then
			local cx,cz=math.floor(p.X/CHUNK),math.floor(p.Z/CHUNK)
			for dx=-1,1 do for dz=-1,1 do Layout.mark(config.layout,cx+dx,cz+dz) end end
		end
		local sea,depth
		if layer=="surface" then sea,depth=Water.sample(p) end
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
	lastSaveAttempt=os.clock()
	workspace:SetAttribute("SaveStatus","Salvando...")
	local revision=survivalRevision
	local inventory,drops=Survival.snapshot()
	local snapshot={edits=copy(Edits.data() or config.edits or {}),position=copy(lastPos),playTime=baseTime+math.max(0,os.time()-sessionStart),layout=copy(config.layout),inventory=copy(inventory),drops=copy(drops),treeTiles=copy(Edits.tiles() or config.treeTiles),cavePlan=copy(config.cavePlan),layer=layer,minedOres=copy(config.minedOres),benches=copy(config.benches),buildings=copy(config.buildings)}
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
	if transitioning then notify(player,"Aguarde a passagem terminar."); return end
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
	if action=="return" then returnLobby(player)
	elseif (action=="save" or action=="nativeSave") and player.UserId==ownerId and acquired and not released and not closing and not transitioning and not busy[player] and workspace:GetAttribute("WorldReady")==true then
		local now=os.clock()
		if action=="nativeSave" then
			-- Debounce only rapid repeated native menu openings; do not delay manual saves.
			if now-lastNativeSave<15 or saving then return end
			lastNativeSave=now
		end
		busy[player]=true; capture(player)
		local ok=save(false); busy[player]=nil
		if action=="save" or not ok then notify(player,if ok then "Mundo salvo." else "Não foi possível salvar. Tente novamente.") end
	end
end)
local function layerGround(x,z,which)
 if which=="cave" then
  local floor,clearance=Caves.height(x,z)
  local hit=workspace:Raycast(Vector3.new(x,floor+math.min(7,clearance*.5),z),Vector3.new(0,-16,0),terrainParams)
  return if hit then hit.Position.Y else floor
 end
 return ground(x,z)
end
local function prewarm(cx,cz,which,radius)
 for dz=-radius,radius do for dx=-radius,radius do
  local x,z=cx+dx,cz+dz
  if which=="cave" then
   if Caves.valid(x,z) then Caves.generate(x,z) end
  elseif Chunk.valid(x,z) then Chunk.generate(x,z) end
 end end
end
local function travel(player,cx,cz,below,source)
 if transitioning or closing or released or not readyPlayers[player] or player.UserId~=ownerId or os.clock()-lastTravel<1.5 then return end
 if below~=(layer=="cave") then return end
 local character=player.Character
 local root=character and character:FindFirstChild("HumanoidRootPart")
 local hum=character and character:FindFirstChildOfClass("Humanoid")
 if not root or not hum or hum.Health<=0 or (root.Position-source).Magnitude>18 then return end
 local nextLayer=if below then "surface" else "cave"
 local x,z=Caves.destination(cx,cz,below)
 if not x then return end
 transitioning=true
 player:SetAttribute("WildsTransition",true)
 local anchored=root.Anchored; root.Anchored=true
 local ok,err=xpcall(function()
  prewarm(math.floor(x/64),math.floor(z/64),nextLayer,if nextLayer=="cave" then 2 else 1)
  if not player.Parent or character~=player.Character then return end
  local y=layerGround(x,z,nextLayer)
  local stand=Vector3.new(x,y+math.max(3,hum.HipHeight+root.Size.Y/2+.5),z)
  pcall(function() player:RequestStreamAroundAsync(stand,3) end)
  if not player.Parent or character~=player.Character then return end
  character:PivotTo(CFrame.new(stand))
  root.AssemblyLinearVelocity=Vector3.zero
  root.AssemblyAngularVelocity=Vector3.zero
  layer=nextLayer; lastTravel=os.clock()
  player:SetAttribute("WildsLayer",layer)
  spawn.Position=Vector3.new(x,y+.5,z)
  lastPos={stand.X,stand.Y,stand.Z}
  survivalRevision+=1
 end,debug.traceback)
 if root.Parent then root.Anchored=anchored end
 transitioning=false
 if player.Parent then player:SetAttribute("WildsTransition",false) end
 if not ok then warn("Cave passage failed:",err); notify(player,"Não foi possível usar a passagem.") end
end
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
		return acquired and not released and not closing and not transitioning and os.time()<leaseUntil-5 and workspace:GetAttribute("WorldReady")==true and readyPlayers[player]==true
	end,function() survivalRevision+=1 end)
	workspace:SetAttribute("WorldName",record.name)
	workspace:SetAttribute("WorldSize",record.size)
	workspace:SetAttribute("WorldSeed",record.seed)
	workspace:SetAttribute("WorldId",worldId)
	local layout,changed=Layout.plan(record,Catalog.Definitions)
	record.layout=layout
	local upgradeCave=not record.cavePlan or record.cavePlan.networkVersion~=2
	local cavePlan,caveChanged=Caves.plan(record)
	record.cavePlan=cavePlan
	layer=if record.layer=="cave" or (lastPos and type(lastPos[2])=="number" and lastPos[2]< -184) then "cave" else "surface"
	player:SetAttribute("WildsLayer",layer)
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
	Caves.init(record,travel,Chunk.generate)
	if upgradeCave then
		-- Old cave geometry may have been isolated; relocate old subterranean drops to a safe junction.
		for _,drop in pairs(record.drops or {}) do
			local p=drop.p
			if type(p)=="table" and type(p[2])=="number" and p[2]< -184 then
				local cx,cz=math.floor(p[1]/64),math.floor(p[3]/64)
				if not Caves.valid(cx,cz) then cx,cz=0,0 end
				local x,y,z=Caves.safeCenter(cx,cz); drop.p={x,y+1,z}
			end
		end
	end
	local lighting=game:GetService("Lighting")
	local atmosphere=Instance.new("Atmosphere")
	atmosphere.Name="ForestAtmosphere"; atmosphere.Density=.22; atmosphere.Offset=.1; atmosphere.Haze=1.15; atmosphere.Glare=0
	atmosphere.Color=Color3.fromRGB(224,231,219); atmosphere.Decay=Color3.fromRGB(133,151,129); atmosphere.Parent=lighting
	local pos=Vector3.zero
	if type(lastPos)=="table" and type(lastPos[1])=="number" and type(lastPos[2])=="number" and type(lastPos[3])=="number" then
		local candidate=Vector3.new(lastPos[1],lastPos[2],lastPos[3])
		if safePosition(candidate) then pos=candidate end
	end
	if layer=="cave" then
		local _,clearance=Caves.height(pos.X,pos.Z)
		local cx,cz=math.floor(pos.X/64),math.floor(pos.Z/64)
		if not Caves.valid(cx,cz) then cx,cz=0,0 end
		if upgradeCave or clearance<16 or pos.Y>=-184 then
			local x,y,z=Caves.safeCenter(cx,cz)
			pos=Vector3.new(x,y+5,z)
			lastPos={pos.X,pos.Y,pos.Z}
		end
	end
	if (changed or caveChanged) and not save(false) then error("Não foi possível confirmar a atualização do mundo no salvamento") end
	local sx,sz=math.floor(pos.X/CHUNK),math.floor(pos.Z/CHUNK)
	local jobs={}
	local included={}
	local function addRegion(cx,cz,radius)
		for dx=-radius,radius do for dz=-radius,radius do
			local x,z=cx+dx,cz+dz
			local key=x..":"..z
			if ((layer=="cave" and Caves.valid(x,z)) or (layer=="surface" and Chunk.valid(x,z))) and not included[key] then included[key]=true; table.insert(jobs,{x,z}) end
		end end
	end
	addRegion(sx,sz,if layer=="cave" then 2 else INITIAL_RADIUS)
	if layer=="surface" then
		addRegion(0,0,1)
		local starter=record.cavePlan.starter
		if starter then addRegion(starter.cx,starter.cz,0) end
	end
	for i,job in ipairs(jobs) do
		if released or not player.Parent then return end
		workspace:SetAttribute("GenerationStatus",string.format("Gerando chunk %d de %d...",i,#jobs))
		if layer=="cave" then Caves.generate(job[1],job[2]) else Chunk.generate(job[1],job[2]) end
		workspace:SetAttribute("GenerationProgress",i/#jobs)
		task.wait()
	end
	workspace:SetAttribute("GenerationStatus","Preparando nascimento...")
	spawn=Instance.new("SpawnLocation"); spawn.Name="WorldSpawn"; spawn.Size=Vector3.new(6,1,6)
	local sea,depth
	if layer=="surface" then sea,depth=Water.sample(pos) end
	local floorY=layerGround(pos.X,pos.Z,layer)
	local buildY=Survival.prepareBuildings(pos,layer)
	if buildY and buildY>floorY then floorY=buildY end
	local y=if sea and depth>=3 then math.max(sea-.5,pos.Y-2) else floorY+1
	spawn.Position=Vector3.new(pos.X,y,pos.Z)
	spawn.Anchored=true; spawn.Neutral=true; spawn.Duration=0; spawn.Transparency=1; spawn.CanCollide=false; spawn.Parent=workspace
	workspace:SetAttribute("WorldReady",true)
	workspace:SetAttribute("SaveStatus","Salvo")
	Survival.start()
	task.spawn(loadPlayer,player)
	lastSave=os.clock()
	task.spawn(function()
		while not released do
			if transitioning then task.wait(.1); continue end
			local which=layer
			local wanted,retain={},{}
			local radius=if which=="cave" then 3 else GENERATE_RADIUS
			local retainRadius=if which=="cave" then 5 else RETAIN_RADIUS
			local valid=if which=="cave" then Caves.valid else Chunk.valid
			local has=if which=="cave" then Caves.has else Chunk.has
			local generate=if which=="cave" then Caves.generate else Chunk.generate
			local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if root and readyPlayers[player] then
				local v=root.Position
				local cx,cz=math.floor(v.X/CHUNK),math.floor(v.Z/CHUNK)
				local limit=Layout.OceanLimit*CHUNK
				local invalid=if which=="cave" then v.Y< -310 or v.Y> -184 or not Caves.valid(cx,cz) else v.Y< -25 or math.abs(v.X)>limit-3 or math.abs(v.Z)>limit-3
				if invalid then
					player.Character:PivotTo(spawn.CFrame+Vector3.new(0,5,0))
					cx,cz=math.floor(spawn.Position.X/CHUNK),math.floor(spawn.Position.Z/CHUNK)
				else
					if which=="surface" then
						local gx,gz,g=Caves.autoGate(v)
						if g and os.clock()-lastTravel>=1.5 then
							task.spawn(travel,player,gx,gz,false,Vector3.new(g.x,g.y,g.z))
						end
					end
					capture(player)
				end
				for dx=-retainRadius,retainRadius do for dz=-retainRadius,retainRadius do
					local x,z=cx+dx,cz+dz
					if valid(x,z) then
						local k=x..":"..z; retain[k]=true
						local dist=math.max(math.abs(dx),math.abs(dz))
						if dist<=radius and not has(x,z) then wanted[k]={x=x,z=z,dist=dist} end
					end
				end end
			end
			local queue={}
			for _,v in pairs(wanted) do table.insert(queue,v) end
			table.sort(queue,function(a,b) return a.dist<b.dist end)
			for i=1,math.min(if which=="cave" then 2 else 3,#queue) do
				if transitioning or layer~=which then break end
				local q=queue[i]
				local ok,err=pcall(generate,q.x,q.z)
				if not ok then warn("Chunk generation:",q.x,q.z,err); task.wait(.5) end
				task.wait()
			end
			if transitioning or layer~=which then continue end
			-- Only the active layer is kept around the player. Geometry of the other layer is released.
			local budget=3
			for _,set in ipairs({{entries=Chunk.entries,remove=Chunk.remove,layer="surface"},{entries=Caves.entries,remove=Caves.remove,layer="cave"}}) do
				for k,v in pairs(set.entries()) do
					if budget<=0 or transitioning or layer~=which then break end
					if set.layer~=which or not retain[k] then
						-- Keep the current respawn chunk and its immediate neighbors in the active layer.
						local px,pz=math.floor(spawn.Position.X/64),math.floor(spawn.Position.Z/64)
						if set.layer~=which or math.abs(v.x-px)>1 or math.abs(v.z-pz)>1 then
							set.remove(v.x,v.z); budget-=1; task.wait()
						end
					end
				end
			end
			task.wait(.18)
		end
	end)
	task.spawn(function()
		while not released and player.Parent do
			task.wait(2)
			if not closing and not saving and not transitioning and os.clock()-lastSave>=AUTOSAVE_SECONDS and os.clock()-lastSaveAttempt>=15 then capture(player); save(false) end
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
