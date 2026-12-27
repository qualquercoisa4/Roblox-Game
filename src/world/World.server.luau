local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local TeleportService=game:GetService("TeleportService")
local RunService=game:GetService("RunService")
local Http=game:GetService("HttpService")
local Chunk=require(script.Parent:WaitForChild("Chunks"))
local Edits=require(script.Parent:WaitForChild("Edits"))
local Store=require(script.Parent:WaitForChild("WorldStore"))
local Scale=require(RS:WaitForChild("WorldScale"))
local Visibility=require(RS:WaitForChild("VisibilityRules"))
local Cycle=require(RS:WaitForChild("WorldCycle"))
local Water=require(RS:WaitForChild("WaterSurface"))
local Layout=require(script.Parent:WaitForChild("WorldLayout"))
local Catalog=require(script.Parent:WaitForChild("BiomeCatalog"))
local Survival=require(script.Parent:WaitForChild("Survival"))
local Achievements=require(script.Parent:WaitForChild("Achievements"))
local Cartography=require(script.Parent:WaitForChild("Cartography"))
local History=require(script.Parent:WaitForChild("GenerationHistory"))
local Desert=require(script.Parent:WaitForChild("DesertStructures"))
local SnowRuins=require(script.Parent:WaitForChild("SnowRuins"))
local Expeditions=require(script.Parent.Expeditions)
local Camps=require(script.Parent:WaitForChild("Camps"))
local FreeMode=require(script.Parent:WaitForChild("FreeMode"))
local CommandRules=require(RS:WaitForChild("CommandRules"))
local Caves=require(script.Parent:WaitForChild("Caves"))
local Deep=require(script.Parent:WaitForChild("DeepCaves"))
local Layers=require(RS:WaitForChild("LayerRules"))
local function chunksFor(which) return if which=="deep" then Deep elseif which=="cave" then Caves else Chunk end
local Directory=require(script.Parent:WaitForChild("WorldDirectory"))
local LOBBY=106517157314333
local CHUNK=Scale.ChunkStuds
local GENERATE_RADIUS,RETAIN_RADIUS,INITIAL_RADIUS=5,7,4
Players.CharacterAutoLoads=false
-- Rojo sets this in the place itself; apply it at runtime as well where supported.
-- A default -500 plane otherwise destroys the entire character in the deep layer.
pcall(function() workspace.FallenPartsDestroyHeight=Layers.VoidY end)
assert(workspace.FallenPartsDestroyHeight<=Layers.VoidY,"Deep cave destruction plane must be below -800")
workspace:SetAttribute("WorldReady",false)
workspace:SetAttribute("GenerationStatus","Carregando dados...")
workspace:SetAttribute("GenerationProgress",0)
workspace:SetAttribute("SaveStatus","Preparando...")
local event=Instance.new("RemoteEvent"); event.Name="WorldEvent"; event.Parent=RS
local config,spawn,ownerId,worldId,token,leaseUntil
local acquired,starting,closing,saving,released=false,false,false,false,false
local lastPos,lastSave,sessionStart,baseTime=nil,0,0,0
local AUTOSAVE_SECONDS=Random.new():NextInteger(255,300)
local lastSaveAttempt=-math.huge
local lastNativeSave={}
local readyPlayers,busy,joining={},{},{}
local members,positions,healths,respawns,travelTimes={},{},{},{},{}
local reservedCode,privateId
local function publish()
 if acquired and not released and not closing and config and reservedCode and workspace:GetAttribute("WorldReady")==true then
  local n=0; for _ in pairs(readyPlayers) do n+=1 end
  Directory.publish(ownerId,worldId,{owner=ownerId,id=worldId,name=config.name,settings=Directory.settings(config.settings),count=n,code=reservedCode,private=privateId,job=game.JobId})
 end
end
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
	return config and typeof(v)=="Vector3" and math.abs(v.X)<Layout.OceanLimit*CHUNK-4 and math.abs(v.Z)<Layout.OceanLimit*CHUNK-4 and (Layers.validY(Layers.fromY(v.Y),v.Y) or Desert.contains(v)~=nil)
end
local function capture(player)
	if transitioning or not player:GetAttribute("WildsSpawnReady") then return end
	local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local hum=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if root and hum and hum.Health>0 and safePosition(root.Position) then
		local p=root.Position
  local crypt=Desert.contains(p)
		local which=player:GetAttribute("WildsLayer") or "surface"
  if which=="deep" then Achievements.record(player,"deep_enter"); if Deep.nearCrystal(p) then Achievements.record(player,"deep_crystal") end elseif which=="cave" then Achievements.record(player,"cave") else Achievements.visit(player,math.floor(p.X/CHUNK),math.floor(p.Z/CHUNK)) end
  healths[tostring(player.UserId)]=hum.Health
  if config.layout then History.note(config.layout,which,math.floor(p.X/CHUNK),math.floor(p.Z/CHUNK),1) end
		local sea,depth
		if which=="surface" then
   local cx,cz=math.floor(p.X/CHUNK),math.floor(p.Z/CHUNK)
   local biome=Chunk.biome(p.X,p.Z)
   if biome=="jungle" then Achievements.record(player,"jungle_visit") elseif biome=="desert" then Achievements.record(player,"desert_visit") elseif biome=="snow" then Achievements.record(player,"snow_visit"); local ice=Water.iceAt(p); if ice and math.abs(p.Y-ice)<6 then Achievements.record(player,"ice_walk") end end
   if SnowRuins.contains(p.X,p.Z) then
    local site=SnowRuins.nearest(p.X,p.Z); if site and p.Y>=site.y-.5 and p.Y<=site.y+12 then Achievements.record(player,"snow_ruin") end
   end
   sea,depth=Water.sample(p)
   if sea and depth>=2 and p.Y<=sea+2 then Achievements.record(player,if Chunk.land(cx,cz) then "river_swim" else "ocean") end
  end
		if math.abs(root.AssemblyLinearVelocity.Y)<1 or player:GetAttribute("WildsFlying") or hum.FloorMaterial~=Enum.Material.Air or (sea and depth>=2 and p.Y<=sea+2) then
			local saveAt=if crypt then Desert.entry(crypt) else p
   positions[tostring(player.UserId)]={saveAt.X,saveAt.Y,saveAt.Z}
   if player.UserId==ownerId then lastPos=positions[tostring(player.UserId)]; layer=which end
		end
	end
end
local function notify(player,msg)
	if player and player.Parent then event:FireClient(player,msg) end
end
local initialized=false
local function performSave(release)
 if released then return true end
	saving=true
	local success,result=xpcall(function()
	if release and not initialized then
		released=Store.unlock(ownerId,worldId,token)
		return released
	end
	lastSaveAttempt=os.clock()
	workspace:SetAttribute("SaveStatus","Salvando...")
	local revision=survivalRevision
	local inventories,drops=Survival.snapshot()
 for uid,inv in pairs(inventories) do members[uid]=members[uid] or {}; members[uid].inventory=inv end
 for uid,p in pairs(positions) do members[uid]=members[uid] or {}; members[uid].position=p; members[uid].layer=Layers.fromY(p[2]) end
 for uid,h in pairs(healths) do members[uid]=members[uid] or {}; members[uid].health=h end
 for uid,h in pairs(Survival.hungerSnapshot()) do members[uid]=members[uid] or {}; members[uid].hunger=h end
 for uid,state in pairs(Achievements.snapshot()) do members[uid]=members[uid] or {}; members[uid].achievements=state end
 local own=members[tostring(ownerId)] or {}
	for p in pairs(readyPlayers) do local uid=tostring(p.UserId); members[uid]=members[uid] or {}; members[uid].flying=p:GetAttribute("WildsFlying")==true; members[uid].gameMode=p:GetAttribute("WildsGameMode") end
 local snapshot={gameMode=workspace:GetAttribute("WildsGameMode"),edits=copy(Edits.data() or config.edits or {}),position=copy(lastPos),playTime=baseTime+math.max(0,os.time()-sessionStart),layout=copy(config.layout),forestKing=copy(config.forestKing),inventory=copy(own.inventory or config.inventory),members=copy(Cartography.membersForSave(members)),sharedMap=copy(config.sharedMap),health=own.health or config.health,drops=copy(drops),treeTiles=copy(Edits.tiles() or config.treeTiles),clearedStumps=copy(Edits.cleared() or config.clearedStumps),plantedTrees=copy(Edits.plants() or config.plantedTrees),worldTime=workspace:GetAttribute("WildsElapsed") or config.worldTime or 0,cavePlan=copy(config.cavePlan),layer=layer,minedOres=copy(config.minedOres),benches=copy(config.benches),buildings=copy(config.buildings)}
	local callOK,ok,expiry=pcall(Store.save,ownerId,worldId,token,snapshot,release)
	if not callOK then warn("World save error",ok) end
 ok=callOK and ok
 for metric,value in pairs(Store.metrics) do
  workspace:SetAttribute("WorldStore_"..metric,value)
 end
	if ok then
		lastSave=os.clock()
		savedSurvivalRevision=revision
		if release then released=true; task.spawn(Directory.remove,ownerId,worldId,game.JobId) else leaseUntil=expiry end
		workspace:SetAttribute("SaveStatus","Salvo")
	else
		workspace:SetAttribute("SaveStatus","Falha ao salvar — tentando novamente")
	end
	return ok==true
	end,debug.traceback)
	saving=false
	if not success then warn("Snapshot failed",result); workspace:SetAttribute("SaveStatus","Falha ao salvar"); return false end
	return result
end
-- Requests waiting for the same snapshot share its result. Final release wins.
local requests={}
local function save(release,priority)
 if not acquired or released then return released end
 local request={priority=release and 4 or (priority or 2)}
 table.insert(requests,request)
 local deadline=os.clock()+(release and 24 or 18)
 while not request.done do
  local best=1
  for i,q in ipairs(requests) do
   if q.priority>requests[best].priority then best=i end
  end
  if not saving and requests[best]==request then
   local batch=requests
   requests={}
   local result=performSave(release)
   for _,q in ipairs(batch) do q.result=result; q.done=true end
  elseif os.clock()>=deadline then
   for i,q in ipairs(requests) do if q==request then table.remove(requests,i); break end end
   return false
  else task.wait(.05) end
 end
 return request.result
end
local function returnLobby(player)
	if transitioning then notify(player,"Aguarde a passagem terminar."); return end
	if busy[player] then return end
	busy[player]=true
	if acquired and not released and readyPlayers[player] then
		capture(player)
		if not save(false,3) then
			busy[player]=nil
			notify(player,"Não foi possível salvar. Tente voltar novamente.")
			return
		end
	end
	local ok=pcall(function() TeleportService:TeleportAsync(LOBBY,{player}) end)
	if not ok then busy[player]=nil; notify(player,"Não foi possível retornar.") end
	task.delay(15,function()
		if player.Parent and busy[player] then busy[player]=nil; notify(player,"Tente retornar novamente.") end
	end)
end
TeleportService.TeleportInitFailed:Connect(function(player)
	busy[player]=nil; notify(player,"Não foi possível retornar.")
end)
local terrainParams=RaycastParams.new()
terrainParams.FilterType=Enum.RaycastFilterType.Include
terrainParams.FilterDescendantsInstances={workspace.Terrain}
local function ground(x,z)
	local hit=workspace:Raycast(Vector3.new(x,120,z),Vector3.new(0,-150,0),terrainParams)
	local floor=if hit then hit.Position.Y else Chunk.height(x,z)
 return math.max(floor,Water.iceAt(Vector3.new(x,floor,z)) or floor)
end
local passageReady={}
event.OnServerEvent:Connect(function(player,action,nonce)
 if action=="passageCovered" then
  local request=passageReady[player]; if request and nonce==request.nonce and os.clock()-request.start>=.25 then request.covered=true end
  return
 end
	if action=="return" then returnLobby(player)
	elseif (action=="save" or action=="nativeSave") and readyPlayers[player] and acquired and not released and not closing and not transitioning and not busy[player] and workspace:GetAttribute("WorldReady")==true then
		local now=os.clock()
		if action=="nativeSave" then
			-- Debounce only rapid repeated native menu openings; do not delay manual saves.
			if now-(lastNativeSave[player] or -100)<15 or saving then return end
   lastNativeSave[player]=now
		end
		busy[player]=true; capture(player)
		local ok=save(false); busy[player]=nil
		if action=="save" or not ok then notify(player,if ok then "Mundo salvo." else "Não foi possível salvar. Tente novamente.") end
	end
end)
local function layerGround(x,z,which)
 if Layers.underground(which) then
  local floor,clearance=chunksFor(which).height(x,z)
  local hit=workspace:Raycast(Vector3.new(x,floor+math.min(7,clearance*.5),z),Vector3.new(0,-16,0),terrainParams)
  if which=="cave" then
   local ice=Water.iceAt(Vector3.new(x,floor,z))
   if ice then return ice end
  end
  return if hit then hit.Position.Y else floor
 end
 return ground(x,z)
end
-- Use the generated voxel collision surface rather than a guessed height at deep landings.
local function deepLanding(x,z)
 local floor,h=Deep.height(x,z)
 if h<16 then return nil end
 local hit=workspace:Raycast(Vector3.new(x,floor+math.min(h*.5,20),z),Vector3.new(0,-(math.min(h*.5,20)+12),0),terrainParams)
 if not hit or hit.Normal.Y<.45 or hit.Position.Y< -632 or hit.Position.Y> -450 then return nil end
 local ceiling=workspace:Raycast(hit.Position+Vector3.new(0,.15,0),Vector3.new(0,9,0),terrainParams)
 if ceiling then return nil end
 return hit.Position.Y
end
local function prewarm(cx,cz,which,radius)
 for dz=-radius,radius do for dx=-radius,radius do
  local x,z=cx+dx,cz+dz
  local generator=chunksFor(which); if generator.valid(x,z) then
   local wasLoaded=generator.has(x,z); generator.generate(x,z)
   if not wasLoaded and which=="surface" then task.wait() end
  end
 end end
end
local function travel(player,cx,cz,below,source,deepGate)
 if Survival.sleeping(player) then return end
 if transitioning or closing or released or not readyPlayers[player] or os.clock()-(travelTimes[player] or -10)<1.5 then return end
 local current=player:GetAttribute("WildsLayer")
 if deepGate then
  if current~=(if below then "deep" else "cave") or not Deep.isOpen(cx,cz) then return end
 elseif current~=(if below then "cave" else "surface") then return end
 local character=player.Character
 local root=character and character:FindFirstChild("HumanoidRootPart")
 local hum=character and character:FindFirstChildOfClass("Humanoid")
 if not root or not hum or hum.Health<=0 or (root.Position-source).Magnitude>18 then return end
 local nextLayer=if deepGate then (if below then "cave" else "deep") else (if below then "surface" else "cave")
 local x,z
 if deepGate then x,z=if below then deepGate.rx else deepGate.dx,if below then deepGate.rz else deepGate.dz else x,z=Caves.destination(cx,cz,below) end
 if not x then return end
 transitioning=true
 local nonce=tostring(os.clock())..":"..tostring(player.UserId)
 local cover={nonce=nonce,start=os.clock(),covered=false}; passageReady[player]=cover
 player:SetAttribute("WildsPassageNonce",nonce)
 player:SetAttribute("WildsTransition",true)
 local anchored=root.Anchored; root.Anchored=true
 local ok,err=xpcall(function()
  -- Abort rather than expose a teleport if the cover has not appeared.
  while not cover.covered and player.Parent and os.clock()-cover.start<8 do task.wait(.05) end
  if not cover.covered or not player.Parent or character~=player.Character then error("Passage cover not acknowledged") end
  prewarm(math.floor(x/64),math.floor(z/64),nextLayer,3)
  if not player.Parent or character~=player.Character then return end
  local y=layerGround(x,z,nextLayer)
  if nextLayer=="deep" then
   y=deepLanding(x,z)
   if not y then
    local ox,oz=x,z
    for _,offset in ipairs({{8,0},{-8,0},{0,8},{0,-8},{12,8},{-12,8}}) do
     local nx,nz=ox+offset[1],oz+offset[2]; local candidate=deepLanding(nx,nz)
     if candidate then x,z,y=nx,nz,candidate; break end
    end
   end
   assert(y and y>Layers.VoidY+20,"No safe deep landing")
  end
  local stand=Vector3.new(x,y+math.max(3,hum.HipHeight+root.Size.Y/2+.5),z)
  pcall(function() player:RequestStreamAroundAsync(stand,8) end)
  if not player.Parent or character~=player.Character then return end
  character:PivotTo(CFrame.new(stand))
  root.AssemblyLinearVelocity=Vector3.zero
  root.AssemblyAngularVelocity=Vector3.zero
  travelTimes[player]=os.clock()
  player:SetAttribute("WildsLayer",nextLayer)
  if nextLayer=="deep" then Achievements.record(player,"deep_enter") elseif nextLayer=="cave" then Achievements.record(player,"cave") end
  respawns[player]=Vector3.new(x,y+.5,z)
  positions[tostring(player.UserId)]={stand.X,stand.Y,stand.Z}
  if player.UserId==ownerId then layer=nextLayer; lastPos=positions[tostring(player.UserId)] end
  survivalRevision+=1
  pcall(function() player:RequestStreamAroundAsync(stand,5) end)
  task.wait(1.0)
 end,debug.traceback)
 if root.Parent then root.Anchored=anchored end
 passageReady[player]=nil; transitioning=false
 if player.Parent then player:SetAttribute("WildsTransition",false) end
 if not ok then warn("Cave passage failed:",err); notify(player,"Não foi possível usar a passagem.") end
end
local function commandTeleport(p,x,y,z,which,spawnCommand)
 if transitioning or closing or released or not readyPlayers[p] then return "Aguarde a passagem atual." end
 local cx,cz=math.floor(x/64),math.floor(z/64)
 if not chunksFor(which).valid(cx,cz) then return "Destino fora do continente." end
 Survival.wake(p)
 local char=p.Character; local root=char and char:FindFirstChild("HumanoidRootPart"); local hum=char and char:FindFirstChildOfClass("Humanoid")
 if not root or not hum then return "Personagem indisponível." end
 transitioning=true
 local nonce=tostring(os.clock())..":"..p.UserId
 local cover={nonce=nonce,start=os.clock(),covered=false}; passageReady[p]=cover
 p:SetAttribute("WildsPassageNonce",nonce); p:SetAttribute("WildsTransition",true)
 root.Anchored=true
 local ok,err=pcall(function()
  while not cover.covered and p.Parent and os.clock()-cover.start<8 do task.wait(.05) end
  assert(cover.covered and p.Parent and char==p.Character,"cover")
  prewarm(cx,cz,which,2)
  local floor=layerGround(x,z,which); local built=Survival.prepareBuildings(Vector3.new(x,floor,z),which); if built and built>floor then floor=built end; local standY=floor+math.max(3,hum.HipHeight+root.Size.Y/2+.5)
  if Layers.underground(which) then local caveFloor,clearance=chunksFor(which).height(x,z); assert(clearance>8,"solid cave"); standY=math.clamp(y,standY,math.max(standY,caveFloor+clearance-3)) else
   if not spawnCommand then standY=math.clamp(y,standY,170) end
  end
  local stand=Vector3.new(x,standY,z)
  local q=OverlapParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={char}; q.RespectCanCollide=true
  for _,part in ipairs(workspace:GetPartBoundsInBox(CFrame.new(stand),Vector3.new(2,4,2),q)) do if part.CanCollide then error("blocked") end end
  pcall(function() p:RequestStreamAroundAsync(stand,5) end)
  assert(p.Parent and char==p.Character,"character changed")
  char:PivotTo(CFrame.new(stand)); root.AssemblyLinearVelocity=Vector3.zero; root.AssemblyAngularVelocity=Vector3.zero
  p:SetAttribute("WildsLayer",which); respawns[p]=Vector3.new(x,floor+.5,z)
  positions[tostring(p.UserId)]={stand.X,stand.Y,stand.Z}
  if p.UserId==ownerId then layer=which; lastPos=positions[tostring(p.UserId)] end
  survivalRevision+=1
 end)
 if root.Parent then root.Anchored=false end
 passageReady[p]=nil; transitioning=false; if p.Parent then p:SetAttribute("WildsTransition",false) end
 return if ok then "Teleport complete." else "Destination unavailable or blocked."
end
require(script.Parent.Relics).home=function(p)
 local bed,layerName=Survival.bedSpawn(p)
 local dest=bed or spawn.Position
 return commandTeleport(p,dest.X,dest.Y+3,dest.Z,layerName or "surface",false)=="Teleport complete."
end
local function updateVisibility(p,position,which)
 local valid=chunksFor(which).valid
 local has=chunksFor(which).has
 local clearance=Visibility.clearance(position.X,position.Z,CHUNK,has,valid)
 local frozen=which=="cave" and Caves.frozen(position.X,position.Z)
 local tropical=which=="cave" and Caves.tropical(position.X,position.Z)
 if p:GetAttribute("TropicalCave")~=tropical then p:SetAttribute("TropicalCave",tropical) end
 local sandstone=which=="cave" and Caves.sandstone(position.X,position.Z)
 if p:GetAttribute("SandstoneCave")~=sandstone then p:SetAttribute("SandstoneCave",sandstone) end
 if p:GetAttribute("FrozenCave")~=frozen then p:SetAttribute("FrozenCave",frozen) end
 local last=p:GetAttribute("WildsFogSample")
 if not last or last.Y~=clearance or math.abs(last.X-position.X)+math.abs(last.Z-position.Z)>6 then
  p:SetAttribute("WildsFogSample",Vector3.new(position.X,clearance,position.Z))
 end
end
local function loadPlayer(player)
 if not player.Parent or readyPlayers[player] or closing then return end
 player:SetAttribute("WildsSpawnReady",false)
 local uid=tostring(player.UserId)
 local saved=members[uid] or (if player.UserId==ownerId then {inventory=config.inventory,position=config.position,health=config.health,layer=layer} else {})
 local position=spawn.Position; local which="surface"
 if player.UserId==ownerId and not saved.position then saved.position=lastPos end
 if type(saved.position)=="table" then
  local p=Vector3.new(table.unpack(saved.position)); if safePosition(p) then position=p; which=Layers.fromY(p.Y) end
 end
 if Layers.underground(which) then
  local gen=chunksFor(which); local cx,cz=math.floor(position.X/64),math.floor(position.Z/64)
  if not gen.valid(cx,cz) then cx,cz=0,0 end
  local _,h=gen.height(position.X,position.Z)
  if not gen.valid(math.floor(position.X/64),math.floor(position.Z/64)) or h<12 then local x,y,z=gen.safeCenter(cx,cz); position=Vector3.new(x,y+3,z) end
 end
 prewarm(math.floor(position.X/64),math.floor(position.Z/64),which,1)
 local groundY=layerGround(position.X,position.Z,which)
 if which=="deep" then
  local safe=deepLanding(position.X,position.Z)
  if not safe then
   local cx,cz=math.floor(position.X/64),math.floor(position.Z/64)
   local x,y,z=Deep.safeCenter(cx,cz); prewarm(math.floor(x/64),math.floor(z/64),which,1)
   position=Vector3.new(x,y+3,z); safe=deepLanding(x,z)
  end
  if not safe then
   -- Recovery for old invalid saves: preserve inventory and return to safe normal cave.
   which="cave"; local cx,cz=math.floor(position.X/64),math.floor(position.Z/64)
   local x,y,z=Caves.safeCenter(cx,cz); prewarm(cx,cz,which,1); position=Vector3.new(x,y+3,z); safe=layerGround(x,z,which)
  end
  groundY=safe
 end
 local buildY=Survival.prepareBuildings(position,which)
 if buildY and buildY>groundY then groundY=buildY end
 local sea,depth; if which=="surface" or which=="cave" then sea,depth=Water.sample(position) end
 local y=if sea and depth>=3 then math.max(sea-.5,position.Y-2) else groundY+1
 if not player.Parent then return end
 local joinPosition=Vector3.new(position.X,y,position.Z)
 respawns[player]=joinPosition
 player:SetAttribute("WildsLayer",which)
 player:SetAttribute("WildsGameMode",CommandRules.memberMode(config.freeWorld==true,saved.gameMode,config.gameMode))
 saved.gameMode=player:GetAttribute("WildsGameMode")
 readyPlayers[player]=true
 Survival.add(player,saved.inventory,saved.hunger)
 members[uid]=saved; saved.achievements=Achievements.add(player,saved.achievements,saved.inventory,saved.cartography or Cartography.personal(saved))
 Cartography.add(player,saved)
 player.RespawnLocation=spawn
 local first=true
 local loading=false
 local function respawn()
  if not player.Parent or not readyPlayers[player] then return end
  loading=true
  local ok,err=pcall(function() player:LoadCharacterAsync() end)
  loading=false
  if not ok then warn("Character load failed",err) end
 end
 player.CharacterAdded:Connect(function(character)
  local hum=character:WaitForChild("Humanoid",10)
  local root=character:WaitForChild("HumanoidRootPart",10)
  -- CharacterAdded fires before Roblox finishes placing the avatar at SpawnLocation.
  while loading and player.Parent and character==player.Character do task.wait() end
  if not hum or not root or not readyPlayers[player] or player.Character~=character then return end
  hum.MaxHealth=Survival.maxHP(player); hum.Health=if first and type(saved.health)=="number" and saved.health>0 then math.clamp(saved.health,1,hum.MaxHealth) else hum.MaxHealth
  local initial=first; first=false
  root.Anchored=true
  if not initial then
   Survival.resetHunger(player)
   local bed,where=Survival.bedSpawn(player)
   if bed then
    prewarm(math.floor(bed.X/64),math.floor(bed.Z/64),where,1)
    Survival.prepareBuildings(bed,where)
    local query=OverlapParams.new(); query.RespectCanCollide=true; query.FilterDescendantsInstances={character}
    if not Survival.bedSpawn(player) or #workspace:GetPartBoundsInBox(CFrame.new(bed+Vector3.new(0,3,0)),Vector3.new(2,5.4,2),query)>0 then bed=nil end
   end
   if not bed then
    prewarm(0,0,"surface",1)
    Survival.prepareBuildings(spawn.Position,"surface")
   end
   player:SetAttribute("WildsLayer",if bed then where else "surface")
   respawns[player]=bed or spawn.Position
  end
  local base=if initial then joinPosition else respawns[player] or spawn.Position
  local stand=base+Vector3.new(0,math.max(3,hum.HipHeight+root.Size.Y*.5),0)
  if initial and saved.flying and config.freeWorld and position.Y>stand.Y then stand=position end
  character:PivotTo(CFrame.new(stand))
  root.AssemblyLinearVelocity=Vector3.zero
  root.AssemblyAngularVelocity=Vector3.zero
  pcall(function() player:RequestStreamAroundAsync(stand,5) end)
  if character~=player.Character or not root.Parent then return end
  updateVisibility(player,root.Position,player:GetAttribute("WildsLayer") or "surface")
  root.Anchored=false; player:SetAttribute("WildsSpawnReady",true)
  local ff=character:FindFirstChildOfClass("ForceField"); if ff then ff:Destroy() end
  if player:GetAttribute("WildsGameMode")=="free" then local shield=Instance.new("ForceField"); shield.Name="FreeProtection"; shield.Visible=false; shield.Parent=character; hum.Health=hum.MaxHealth end
  if saved.flying then FreeMode.restore(player,true); saved.flying=false end
  healths[uid]=hum.Health
  hum.HealthChanged:Connect(function(h) if player.Character==character then healths[uid]=if h>0 then h else hum.MaxHealth end end)
  hum.Died:Connect(function()
   if player.Character~=character or not readyPlayers[player] or not player.Parent or closing then return end
   player:SetAttribute("WildsSpawnReady",false)
   local deathAt=root.Position
   local which=player:GetAttribute("WildsLayer") or "surface"
   if not safePosition(deathAt) or (Layers.fromY(deathAt.Y)~=which and not Desert.contains(deathAt)) then
    deathAt=if positions[uid] then Vector3.new(table.unpack(positions[uid])) else spawn.Position
    which=Layers.fromY(deathAt.Y)
   end
   Survival.death(player,character,deathAt,which)
   Survival.resetHunger(player)
   Survival.wake(player)
   local bed,where=Survival.bedSpawn(player)
   respawns[player]=bed or spawn.Position
   local at=respawns[player]+Vector3.new(0,3,0)
   positions[uid]={at.X,at.Y,at.Z}; healths[uid]=hum.MaxHealth; saved.flying=false
   if player.UserId==ownerId then lastPos=positions[uid]; layer=where or "surface" end
   survivalRevision+=1
   task.delay(3,function() if player.Character==character then respawn() end end)
  end)
 end)
 task.spawn(respawn)
end
local function start(player,record)
	config=record
	workspace:SetAttribute("WildsElapsed",math.max(0,record.worldTime or 0))
	workspace:SetAttribute("WildsNight",Cycle.night(record.worldTime or 0))
	lastPos=copy(record.position)
	baseTime=record.playTime or 0
	sessionStart=os.time()
	Edits.init(record.edits,Store.MaxEdits,record.treeTiles,record.clearedStumps,record.plantedTrees)
	members=record.members or {}; record.members=members
 workspace:SetAttribute("WorldMode",Directory.settings(record.settings).mode)
 workspace:SetAttribute("WildsDifficulty",Directory.settings(record.settings).difficulty)
 workspace:SetAttribute("WildsWorldOwner",ownerId)
 workspace:SetAttribute("WildsFreeWorld",record.freeWorld==true)
 workspace:SetAttribute("WildsGameMode",if record.freeWorld and record.gameMode=="free" then "free" else "survival")
 local historyChanged=History.prepare(record)
 Survival.init(record,player,function(who)
  return acquired and not released and not closing and not busy[who] and not who:GetAttribute("WildsTransition") and os.time()<leaseUntil-5 and workspace:GetAttribute("WorldReady")==true and readyPlayers[who]==true and who:GetAttribute("WildsSpawnReady")==true
	end,function() survivalRevision+=1 end)
	workspace:SetAttribute("WorldStore_recoveries",Store.metrics.recoveries)
 workspace:SetAttribute("WorldName",record.name)
	workspace:SetAttribute("WorldSize",record.size)
	workspace:SetAttribute("WorldSeed",record.seed)
	workspace:SetAttribute("WorldId",worldId)
 local layout,changed=Layout.enableNatural(record)
	record.layout=layout
 changed=Layout.enableSnow(record) or changed or historyChanged
 local priorGeometry=record.cavePlan and (record.cavePlan.geometry or 1) or 2
 local priorDeep=record.cavePlan and record.cavePlan.deep and priorGeometry or 2
	local upgradeCave=not record.cavePlan or record.cavePlan.networkVersion~=2
	local cavePlan,caveChanged=Caves.plan(record)
	record.cavePlan=cavePlan
 -- Keep the global flag as the historical baseline; select geometry per chunk instead.
 cavePlan.geometry=priorGeometry
 changed=History.surface(layout) or changed
 changed=History.upgrade(layout,"cave",priorGeometry,History.Current.cave) or changed
 changed=History.upgrade(layout,"deep",priorDeep,History.Current.deep) or changed
	layer=if lastPos and type(lastPos[2])=="number" then Layers.fromY(lastPos[2]) else (record.layer or "surface")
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
 local ruinsChanged=SnowRuins.init(record); Chunk.setRuins(SnowRuins.sites())
 local campsChanged=Camps.init(record,function() survivalRevision+=1 end); Chunk.setCamps(Camps.sites())
 local desertChanged=Desert.init(record,function() survivalRevision+=1 end)
 if ruinsChanged then lastPos=copy(record.position) end
	Caves.init(record,travel,Chunk.generate,Chunk.biome)
 local deepChanged=Deep.init(record,Caves,function(who,g,below,source) travel(who,g.cx,g.cz,below,source,g) end,function() survivalRevision+=1 end)
 changed=require(script.Parent.Mines).init(record,Caves,Deep) or changed
 changed=Expeditions.init(record,Caves,Deep,function() survivalRevision+=1 end,Survival.merchantReward) or changed
 changed=require(script.Parent.Frontier).init(record,Caves,Deep,Camps.sites()) or changed
 Caves.setDeepDecorator(Deep.decorateNormal)
 Cartography.init(record,ownerId,function(p) return readyPlayers[p]==true and p:GetAttribute("WildsSpawnReady")==true end)
 FreeMode.init({ready=function(p) return readyPlayers[p] and p:GetAttribute("WildsSpawnReady") and not transitioning and not closing and not released and not busy[p] and not saving end,owner=function(p) return p.UserId==ownerId end,dirty=function() survivalRevision+=1 end,setMode=function(p,value) local uid=tostring(p.UserId); members[uid]=members[uid] or {}; members[uid].gameMode=value; members[uid].flying=false end,reveal=Cartography.reveal,give=Survival.give,teleport=commandTeleport,loaded=function(p,pos) local x,z=math.floor(pos.X/64),math.floor(pos.Z/64); return chunksFor(p:GetAttribute("WildsLayer")).has(x,z) end})
	if upgradeCave then
		-- Old cave geometry may have been isolated; relocate old subterranean drops to a safe junction.
		for _,drop in pairs(record.drops or {}) do
			local p=drop.p
			if type(p)=="table" and type(p[2])=="number" and p[2]< -184 and p[2]> -400 then
				local cx,cz=math.floor(p[1]/64),math.floor(p[3]/64)
				if not Caves.valid(cx,cz) then cx,cz=0,0 end
				local x,y,z=Caves.safeCenter(cx,cz); drop.p={x,y+1,z}
			end
		end
	end
	local lighting=game:GetService("Lighting")
	-- Each client creates its own atmosphere; underground and surface can coexist.
	for _,effect in ipairs(lighting:GetChildren()) do if effect:IsA("Atmosphere") then effect:Destroy() end end
	local pos=Vector3.zero
	if type(lastPos)=="table" and type(lastPos[1])=="number" and type(lastPos[2])=="number" and type(lastPos[3])=="number" then
		local candidate=Vector3.new(lastPos[1],lastPos[2],lastPos[3])
		if safePosition(candidate) then pos=candidate end
	end
	if Layers.underground(layer) then
  local gen=chunksFor(layer)
		local _,clearance=gen.height(pos.X,pos.Z)
		local cx,cz=math.floor(pos.X/64),math.floor(pos.Z/64)
		if not gen.valid(cx,cz) then cx,cz=0,0 end
		if (layer=="cave" and upgradeCave) or clearance<16 or not Layers.validY(layer,pos.Y) then
			local x,y,z=gen.safeCenter(cx,cz)
			pos=Vector3.new(x,y+5,z)
			lastPos={pos.X,pos.Y,pos.Z}
		end
	end
	local sx,sz=math.floor(pos.X/CHUNK),math.floor(pos.Z/CHUNK)
	local jobs={}
	local included={}
	local function addRegion(cx,cz,radius)
		for dx=-radius,radius do for dz=-radius,radius do
			local x,z=cx+dx,cz+dz
			local key=x..":"..z
			if chunksFor(layer).valid(x,z) and not included[key] then included[key]=true; table.insert(jobs,{x,z}) end
		end end
	end
	addRegion(sx,sz,if Layers.underground(layer) then 2 else INITIAL_RADIUS)
	if layer=="surface" then
		addRegion(0,0,1)
		local starter=record.cavePlan.starter
		if starter then addRegion(starter.cx,starter.cz,0) end
	end
	table.sort(jobs,function(a,b) local da=(a[1]-sx)^2+(a[2]-sz)^2; local db=(b[1]-sx)^2+(b[2]-sz)^2; if da~=db then return da<db end; if a[1]~=b[1] then return a[1]<b[1] end; return a[2]<b[2] end)
	for i,job in ipairs(jobs) do
		if released or not player.Parent then return end
		workspace:SetAttribute("GenerationStatus",string.format("Gerando chunk %d de %d...",i,#jobs))
		chunksFor(layer).generate(job[1],job[2])
		workspace:SetAttribute("GenerationProgress",i/#jobs)
		task.wait()
	end
	workspace:SetAttribute("GenerationStatus","Preparando nascimento...")
	spawn=Instance.new("SpawnLocation"); spawn.Name="WorldSpawn"; spawn.Size=Vector3.new(6,1,6)
	prewarm(0,0,"surface",1)
	local floorY=layerGround(0,0,"surface")
	local buildY=Survival.prepareBuildings(Vector3.new(0,floorY,0),"surface")
	if buildY and buildY>floorY then floorY=buildY end
	spawn.Position=Vector3.new(0,floorY+1,0)
	spawn.Anchored=true; spawn.Neutral=true; spawn.Duration=0; spawn.Transparency=1; spawn.CanCollide=false; spawn.Parent=workspace
	assert(not closing and not released and os.time()<leaseUntil-5,"World session unavailable")
	if (changed or caveChanged or deepChanged or ruinsChanged or campsChanged or desertChanged) and not save(false) then error("Não foi possível confirmar a atualização do mundo no salvamento") end
	initialized=true
	workspace:SetAttribute("WorldReady",true)
	workspace:SetAttribute("SaveStatus","Salvo")
 local lastGrowth=0
 task.spawn(function()
  local prev=os.clock(); local elapsed=workspace:GetAttribute("WildsElapsed") or 0
  while not released do
   task.wait(.5); local now=os.clock()
   if not closing then
    local rate=Cycle.rate(readyPlayers,Survival.sleeping)
    if workspace:GetAttribute("WildsTimeRate")~=rate then workspace:SetAttribute("WildsTimeRate",rate) end
    elapsed=(workspace:GetAttribute("WildsElapsed") or elapsed)+math.max(0,now-prev)*rate; workspace:SetAttribute("WildsElapsed",elapsed); workspace:SetAttribute("WildsNight",Cycle.night(elapsed))
    if now-lastGrowth>=5 then lastGrowth=now; Edits.grow(Chunk.entries()) end
   end
   prev=now
  end
 end)
	Survival.start()
	loadPlayer(player)
 task.spawn(function() while not released do if not closing then local ok,err=pcall(Cartography.tick); if not ok then warn("Cartography:",err) end end; task.wait(.55) end end)
	lastSave=os.clock()
	task.spawn(function()
  while not released do
   if transitioning or closing then task.wait(.1); continue end
   Achievements.coop(readyPlayers)
   local desertOK,desertError=pcall(Desert.tick,readyPlayers); if not desertOK then warn("Desert streaming:",desertError) end
   local okMerchant,errMerchant=pcall(Expeditions.tick,readyPlayers); if not okMerchant then warn("Merchant",errMerchant) end
   local campsOK,campsError=pcall(Camps.tick,readyPlayers); if not campsOK then warn("Camp streaming:",campsError) end
   local wanted,retain={surface={},cave={},deep={}},{surface={},cave={},deep={}}
   for p in pairs(readyPlayers) do
    local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    local which=p:GetAttribute("WildsLayer") or "surface"
    if root and p:GetAttribute("WildsSpawnReady") then
     local v=root.Position; local cx,cz=math.floor(v.X/CHUNK),math.floor(v.Z/CHUNK)
     local limit=Layout.OceanLimit*CHUNK
     local inCrypt=which=="surface" and Desert.contains(v)~=nil
     if p:GetAttribute("WildsCatacomb")~=inCrypt then p:SetAttribute("WildsCatacomb",inCrypt) end
     local invalid=if Layers.underground(which) then not Layers.validY(which,v.Y) or not chunksFor(which).valid(cx,cz) else (v.Y< -25 and not Desert.contains(v)) or math.abs(v.X)>limit-3 or math.abs(v.Z)>limit-3
     if invalid then local at=respawns[p] or spawn.Position; p.Character:PivotTo(CFrame.new(at+Vector3.new(0,5,0))); root.AssemblyLinearVelocity=Vector3.zero; root.AssemblyAngularVelocity=Vector3.zero; cx,cz=math.floor(at.X/CHUNK),math.floor(at.Z/CHUNK)
     else
      if which=="surface" and not inCrypt then local gx,gz,g=Caves.autoGate(v); if g and os.clock()-(travelTimes[p] or -10)>=1.5 then task.spawn(travel,p,gx,gz,false,Vector3.new(g.x,g.y,g.z)) end
      elseif which=="cave" and os.clock()-(travelTimes[p] or -10)>=1.5 then local g,source=Deep.autoGate(v); if g then task.spawn(travel,p,g.cx,g.cz,false,source,g) end end
      capture(p)
     end
     updateVisibility(p,root.Position,which)
     local biome=if which=="surface" then (if Chunk.land(cx,cz) then Chunk.biome(root.Position.X,root.Position.Z) else "beach") else which
     Achievements.explore(p,biome,workspace:GetAttribute("WildsNight"))
     if p:GetAttribute("WildsAudioBiome")~=biome then p:SetAttribute("WildsAudioBiome",biome) end
     local multiplayer=workspace:GetAttribute("WorldMode")~="N/"
     local radius=if Layers.underground(which) then 3 elseif multiplayer then 4 else GENERATE_RADIUS
     local keepRadius=if Layers.underground(which) then 5 elseif multiplayer then 6 else RETAIN_RADIUS
     local valid=chunksFor(which).valid
     local has=chunksFor(which).has
     for dx=-keepRadius,keepRadius do for dz=-keepRadius,keepRadius do
      local x,z=cx+dx,cz+dz
      if valid(x,z) then
       local k=x..":"..z; retain[which][k]=true; local d=math.max(math.abs(dx),math.abs(dz))
       local priority=(x*CHUNK+CHUNK*.5-v.X)^2+(z*CHUNK+CHUNK*.5-v.Z)^2
       if d<=radius and not has(x,z) and (not wanted[which][k] or priority<wanted[which][k].dist) then wanted[which][k]={x=x,z=z,dist=priority,layer=which} end
      end
     end end
    end
    local at=respawns[p]; if at then local recoveryLayer=Layers.fromY(at.Y); for dx=-1,1 do for dz=-1,1 do retain[recoveryLayer][(math.floor(at.X/64)+dx)..":"..(math.floor(at.Z/64)+dz)]=true end end end
   end
   local queue={}; for _,set in pairs(wanted) do for _,q in pairs(set) do table.insert(queue,q) end end
   table.sort(queue,function(a,b) return a.dist<b.dist end)
   workspace:SetAttribute("PerfChunkQueue",#queue)
   for i=1,math.min(3,#queue) do
    if transitioning or closing then break end
    local q=queue[i]
    local started=os.clock()
    local ok,err=pcall(chunksFor(q.layer).generate,q.x,q.z)
    if not ok then warn("Chunk generation:",err) end
    -- Give physics another frame after an expensive synchronous generation.
    local expensive=os.clock()-started>.012
    task.wait()
    if expensive then task.wait() end
   end
   local budget=3
   for _,set in ipairs({{entries=Chunk.entries,remove=Chunk.remove,layer="surface"},{entries=Caves.entries,remove=Caves.remove,layer="cave"},{entries=Deep.entries,remove=Deep.remove,layer="deep"}}) do
    for k,v in pairs(set.entries()) do
     if budget<=0 or transitioning or closing then break end
     if not retain[set.layer][k] then set.remove(v.x,v.z); budget-=1; task.wait() end
    end
   end
   task.wait(.18)
  end
	end)
	task.spawn(function()
		while not released do
			task.wait(2)
			if not released and not closing and not saving and os.time()>=leaseUntil then
    closing=true
    released=true
    workspace:SetAttribute("WorldReady",false)
    task.spawn(Directory.remove,ownerId,worldId,game.JobId)
    for _,p in ipairs(Players:GetPlayers()) do p:Kick("A sessão de salvamento expirou. Entre novamente pelo lobby.") end
    break
   end
   if not released and not closing and not saving and (not transitioning or os.time()>=leaseUntil-90) and (os.clock()-lastSave>=AUTOSAVE_SECONDS or os.time()>=leaseUntil-120) and os.clock()-lastSaveAttempt>=15 then for p in pairs(readyPlayers) do capture(p) end; save(false,1) end
		end
	end)
 task.spawn(function() while not released do publish(); task.wait(12) end end)
end
local function deny(p,reason) notify(p,reason); task.delay(1,function() if p.Parent then returnLobby(p) end end) end
local function added(player)
 local join=player:GetJoinData(); local d=join.TeleportData; local studio=RunService:IsStudio()
 if not studio and (join.SourcePlaceId~=LOBBY or type(d)~="table" or d.version~=3 or type(d.owner)~="number" or type(d.worldId)~="string" or #d.worldId>40 or d.private~=game.PrivateServerId) then deny(player,"Entre pelo lobby."); return end
 if starting or acquired then
  if not studio and (d.owner~=ownerId or d.worldId~=worldId) then deny(player,"Mundo inválido."); return end
  local n=0; for p in pairs(readyPlayers) do n+=1 end; for p in pairs(joining) do if not readyPlayers[p] then n+=1 end end
  if n>=5 or closing or released then deny(player,"Mundo cheio ou encerrando."); return end
  joining[player]=true
  local deadline=os.clock()+90
  while starting and os.clock()<deadline and player.Parent and not released do task.wait(.25) end
  if starting or not config or not workspace:GetAttribute("WorldReady") or closing or released or not Directory.allowed(player,ownerId,config.settings) then joining[player]=nil; deny(player,"Você não tem acesso a este mundo."); if acquired and not released and not starting and next(readyPlayers)==nil and next(joining)==nil then closing=true; save(true) end; return end
  if player.Parent then
   local ok,err=pcall(loadPlayer,player); if not ok then readyPlayers[player]=nil; Survival.remove(player); warn("Member spawn:",err); deny(player,"Falha ao carregar jogador.") end
  end
  joining[player]=nil; if next(readyPlayers)==nil and next(joining)==nil then closing=true; save(true) else task.spawn(publish) end; return
 end
 if not studio and d.owner~=player.UserId then deny(player,"O proprietário precisa abrir o mundo primeiro."); return end
 starting=true; joining[player]=true
 ownerId=player.UserId; token=Http:GenerateGUID(false)
 if studio then worldId=Store.create(ownerId,"Mundo de teste","Small",12345,Scale.WidthStuds.Small,{mode="PvP",access="Public"})
 else
  worldId=d.worldId; privateId=d.private
  local reservation=Directory.reservation(privateId)
  if not reservation or reservation.owner~=ownerId or reservation.id~=worldId then starting=false; joining[player]=nil; deny(player,"Reserva inválida."); return end
  reservedCode=reservation.code
 end
 if not worldId then starting=false; joining[player]=nil; deny(player,"Mundo inválido."); return end
	local record,err=Store.acquire(ownerId,worldId,token)
	if not record then
		deny(player,err or "Mundo indisponível.")
		workspace:SetAttribute("GenerationStatus",err or "Mundo indisponível.")
		starting=false; joining[player]=nil
		return
	end
	acquired=true; leaseUntil=record.lease.expires
	config=record; members=record.members or {}; lastPos=copy(record.position); layer=record.layer or "surface"; baseTime=record.playTime or 0; sessionStart=os.time()
	Edits.init(record.edits,Store.MaxEdits,record.treeTiles,record.clearedStumps,record.plantedTrees)
	if not player.Parent then starting=false; joining[player]=nil; closing=true; save(true); return end
	local ok,failure=xpcall(function() start(player,record) end,debug.traceback)
 starting=false; joining[player]=nil
 if ok and not workspace:GetAttribute("WorldReady") then closing=true; save(true); return end
	if not ok then
		closing=true; initialized=false
		warn("World generation failed:",failure)
		workspace:SetAttribute("GenerationStatus","Falha ao gerar terreno. Volte ao lobby.")
		workspace:SetAttribute("GenerationError",string.sub(tostring(failure),1,350))
		save(true)
	end
end
Players.PlayerAdded:Connect(added)
Players.PlayerRemoving:Connect(function(p)
 Cartography.remove(p)
	if readyPlayers[p] then
  capture(p); local uidFlight=tostring(p.UserId); members[uidFlight]=members[uidFlight] or {}; members[uidFlight].flying=p:GetAttribute("WildsFlying")==true; members[uidFlight].gameMode=p:GetAttribute("WildsGameMode"); local hunger=Survival.hunger(p); local inv=Survival.remove(p); local uid=tostring(p.UserId); members[uid]=members[uid] or {}; if inv then members[uid].inventory=inv end; if hunger~=nil then members[uid].hunger=hunger end
  if positions[uid] then members[uid].position=positions[uid]; members[uid].layer=Layers.fromY(positions[uid][2]) end
  if healths[uid] then members[uid].health=healths[uid] end
 end
 FreeMode.remove(p)
 local achievementState=Achievements.remove(p)
 if achievementState then local uid=tostring(p.UserId); members[uid]=members[uid] or {}; members[uid].achievements=achievementState end
 readyPlayers[p]=nil; busy[p]=nil; joining[p]=nil; respawns[p]=nil; travelTimes[p]=nil; lastNativeSave[p]=nil
 if acquired and not released and not starting then
  if next(readyPlayers)==nil and next(joining)==nil then closing=true; save(true) else task.spawn(publish); if achievementState then save(false) end end
 end
end)
game:BindToClose(function()
	closing=true
	if acquired and not released then
		for p in pairs(readyPlayers) do capture(p) end
		save(true)
	end
end)
for _,p in ipairs(Players:GetPlayers()) do task.spawn(added,p) end
