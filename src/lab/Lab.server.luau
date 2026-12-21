-- Dedicated, ephemeral combat sandbox. Never connects to world saves or teleport destinations.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local V=Vector3.new
workspace:SetAttribute("WeaponsLab",true)
workspace:SetAttribute("WorldReady",false)
workspace:SetAttribute("LabMeshReady",false)
workspace:SetAttribute("WorldName","Weapons Lab")
workspace:SetAttribute("WorldMode","PvE")
workspace:SetAttribute("WildsDifficulty","Survivor")
workspace:SetAttribute("WildsGameMode","survival")
workspace:SetAttribute("WildsFreeWorld",true)
workspace:SetAttribute("WildsElapsed",0)
workspace:SetAttribute("WildsNight",false)
workspace:SetAttribute("GenerationProgress",1)
workspace:SetAttribute("SaveStatus","Laboratório — sem salvamento")
Players.CharacterAutoLoads=false
local function event(name)
 local e=Instance.new("RemoteEvent"); e.Name=name; e.Parent=RS; return e
end
local remote=event("WeaponsLabEvent")
event("FreeModeEvent")
local worldEvent=event("WorldEvent")
local mapEvent=event("CartographyEvent")
local Crypt=require(script.Parent.Crypt)
local CryptRules=require(script.Parent.CryptRules)
local Layout=require(script.Parent.LabLayout)
local Rules=require(RS.MapRules)
local Chunk=require(script.Parent.Chunks)
local Forest=require(script.Parent.ForestV1)
local Edits=require(script.Parent.Edits)
local Survival=require(script.Parent.Survival)
local Creatures=require(script.Parent.Creatures)
local King=require(script.Parent.ForestKing)
local Bees=require(script.Parent.Bees)
local Dead=require(script.Parent.Necromancy)
local ArmorGallery=require(script.Parent.ArmorGallery)
local Desert=require(script.Parent.DesertPreview)
local Difficulty=require(RS.DifficultyRules)
workspace:SetAttribute("WildsDifficulty",Difficulty.Default)
local terrain=workspace.Terrain
terrain:Clear()
for _,r in ipairs(Layout.Regions) do
 terrain:FillBlock(CFrame.new((r.minX+r.maxX)/2,-4,(r.minZ+r.maxZ)/2),V(r.maxX-r.minX,8,r.maxZ-r.minZ),Enum.Material[r.material])
end
local terrainRay=RaycastParams.new()
terrainRay.FilterType=Enum.RaycastFilterType.Include
terrainRay.FilterDescendantsInstances={terrain}; terrainRay.IgnoreWater=true
local function groundAt(x,z)
 local hit=workspace:Raycast(V(x,80,z),V(0,-120,0),terrainRay)
 return if hit then hit.Position.Y else 0
end
local decor=Instance.new("Folder"); decor.Name="ArenaObstacles"; decor.Parent=workspace
local function block(name,pos,size,mat,col)
 local x=Instance.new("Part"); x.Name=name; x.Anchored=true; x.Size=size; x.Position=pos; x.Material=mat; x.Color=col; x.Parent=decor; return x
end
local function tree(at,scale)
 local m=Forest.decorative(1,at,scale or 1,0,false); m.Parent=decor; return m
end
for _,pos in ipairs({V(-105,0,-80),V(-80,0,-105),V(-45,0,-70),V(-95,0,-35),V(-35,0,-105),V(-70,0,-35)}) do tree(pos,1) end
for _,pos in ipairs({V(96,4,-35),V(46,3,65),V(99,4,96),V(-83,3,72),V(-39,3,95)}) do block("Boulder",pos,V(9,6,8),Enum.Material.Rock,Color3.fromRGB(107,103,97)) end
block("Wall",V(82,5,40),V(3,10,28),Enum.Material.Slate,Color3.fromRGB(102,104,104))
block("Wall",V(43,5,102),V(28,10,3),Enum.Material.Slate,Color3.fromRGB(102,104,104))
Desert.build(decor,groundAt)
Crypt.build(decor,Desert.BaseY)
ArmorGallery.build(decor)
local entries={}
local Minerals=require(script.Parent.Minerals)
local function specimen(x,z,site)
 local cx,cz=math.floor(x/64),math.floor(z/64); local k=cx..":"..cz
 local e=entries[k]; if not e then local folder=Instance.new("Folder"); folder.Name="LabResources_"..k; folder.Parent=decor; e={folder=folder,x=cx,z=cz}; entries[k]=e end
 local ore=Minerals.manekita(e.folder,V(x,.08,z),cx,cz,site,"surface"); ore:SetAttribute("LabManekita",true)
end
specimen(19,22,1); specimen(24,22,2)
local inBounds=Layout.insideChunk
Chunk.land=inBounds; Chunk.valid=inBounds; Chunk.has=inBounds
Chunk.height=groundAt
Chunk.biome=function(x,z) local r=Layout.regionAt(x,z); return r and r.biome or "forest" end
Chunk.entry=function(x,z) return entries[x..":"..z] end
Chunk.entries=function() return entries end
Edits.init({},10000,{},{},{})
local record={seed=12345,drops={},benches={},buildings=Desert.chests(),edits={},forestKing={}}
local ready,last={},{}
local mapLast,mapSynced={},{}
local mapTiles=Layout.tiles(Rules,4)
local function allowed(p) return ready[p]==true and p:GetAttribute("WildsSpawnReady")==true end
Survival.init(record,nil,allowed,function() end)
Survival.start()
Crypt.start()
workspace:SetAttribute("WorldReady",true)
local spawn=V(0,groundAt(0,0)+4,0)
local function mapTreasure(p,focus)
 local at=p:GetAttribute("LabTreasurePosition")
 local marks={}
 if typeof(at)=="Vector3" then marks.cache={at.X,at.Z} end
 mapEvent:FireClient(p,"treasures",marks,if focus and marks.cache then marks.cache else nil)
end
mapEvent.OnServerEvent:Connect(function(p,action)
 if action~="sync" or not allowed(p) or os.clock()-(mapLast[p] or -10)<2 then return end
 mapLast[p]=os.clock(); mapSynced[p]=true
 mapEvent:FireClient(p,"init",4,Layout.Bounds)
 mapEvent:FireClient(p,"tiles","surface",mapTiles)
 mapTreasure(p,false)
end)
local function add(p)
 if ready[p] then return end
 ready[p]=true
 p:GetAttributeChangedSignal("LabTreasurePosition"):Connect(function() if mapSynced[p] then mapTreasure(p,true) end end)
 p:SetAttribute("WildsLayer","surface"); p:SetAttribute("WildsGameMode","survival")
 p:SetAttribute("WildsSpawnReady",false)
 Survival.add(p,nil)
 p.CharacterAdded:Connect(function(c)
  local h=c:WaitForChild("Humanoid",10); local root=c:WaitForChild("HumanoidRootPart",10)
  if not h or not root then return end
  h.MaxHealth=50; h.Health=50; c:PivotTo(CFrame.new(spawn)); p:SetAttribute("WildsSpawnReady",true)
  local ff=c:FindFirstChildOfClass("ForceField"); if ff then ff:Destroy() end
  h.Died:Connect(function() p:SetAttribute("WildsSpawnReady",false); task.delay(2,function() if p.Parent and p.Character==c then p:LoadCharacter() end end) end)
 end)
 p:LoadCharacter()
end
Players.PlayerAdded:Connect(add)
Players.PlayerRemoving:Connect(function(p) ready[p]=nil; last[p]=nil; mapLast[p]=nil; mapSynced[p]=nil; Survival.remove(p) end)
for _,p in ipairs(Players:GetPlayers()) do task.spawn(add,p) end
worldEvent.OnServerEvent:Connect(function(p,action) if action=="save" or action=="nativeSave" or action=="return" then worldEvent:FireClient(p,"Laboratório: nenhum mundo é salvo.") end end)
local hostTrees={}
local function clear()
 King.labClear(); Creatures.labClear(); Bees.labClear(); Dead.clearArena(); Survival.labClearPrototypes()
 for _,m in ipairs(hostTrees) do m:Destroy() end; table.clear(hostTrees)
end
local function respond(p,msg) remote:FireClient(p,msg) end
local function spawnAt(p,kind)
 local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart"); if not root then return nil end
 local offset=Vector3.new(root.CFrame.LookVector.X,0,root.CFrame.LookVector.Z)
 offset=if offset.Magnitude>.01 then offset.Unit else V(0,0,-1)
 local d=if kind=="forest_king" then 38 elseif kind=="abyss_slime" then 22 else 16
 local at=root.Position+offset*d
 local x,z=Layout.safePosition(at.X,at.Z,12); return V(x,groundAt(x,z),z)
end
remote.OnServerEvent:Connect(function(p,action,id)
 if not allowed(p) or type(action)~="string" or os.clock()-(last[p] or -10)<.22 then return end
 last[p]=os.clock()
 if action=="weapon" and type(id)=="string" then
  respond(p,if Survival.labEquip(p,id) then "Equipado." else "Não foi possível equipar.")
 elseif action=="armor" and type(id)=="string" then
  respond(p,if Survival.labArmor(p,id) then "Conjunto equipado." else "Conjunto indisponível.")
 elseif action=="meshGallery" and p.Character then
  if not workspace:GetAttribute("LabMeshReady") then respond(p,"Galeria de malhas ainda indisponível. O restante do LAB está funcionando."); return end
  p.Character:PivotTo(CFrame.lookAt(V(-81,groundAt(-81,-11)+4,-11),V(-81,4,19)))
  local r=p.Character:FindFirstChild("HumanoidRootPart"); if r then r.AssemblyLinearVelocity=Vector3.zero end
  respond(p,"Comparação de malhas: javali e árvore.")
 elseif action=="desert" and p.Character then
  p.Character:PivotTo(CFrame.new(Desert.Arrival,Vector3.new(66,groundAt(66,-88)+4,-88)))
  local r=p.Character:FindFirstChild("HumanoidRootPart"); if r then r.AssemblyLinearVelocity=Vector3.zero end
  respond(p,"Ruínas de Arenito.")
 elseif action=="desertEast" and p.Character then
  p.Character:PivotTo(CFrame.lookAt(V(246,groundAt(246,-64)+4,-64),V(200,4,-64)))
  local r=p.Character:FindFirstChild("HumanoidRootPart"); if r then r.AssemblyLinearVelocity=Vector3.zero end
  respond(p,"Entrada da Catacumba Perdida.")
 elseif action=="bracelet" then
  respond(p,if Survival.give(p,"bronze_bracelet",1,true)==1 then "Pulseira adicionada à mochila." else "Mochila cheia.")
 elseif action=="spawn" and type(id)=="string" then
  local count=0; for _ in pairs(Creatures.targets()) do count+=1 end
  if count>=40 then respond(p,"Limite de 40 criaturas atingido."); return end
  local at=spawnAt(p,id); if not at then return end
  local ok=false
  if id=="forest_king" then ok=King.labSpawn(at)
  elseif id=="bee" then
   if #workspace.WildsBees:GetChildren()>=20 then respond(p,"Limite de enxames atingido."); return end
   ok=Bees.swarm(p,at+V(0,4,0))
  elseif id=="carnivore" then
   local m=tree(at,1.7); m.Name="LabCarnivore_"..tostring(os.clock()); m:SetAttribute("CarnivoreAnchor",at+V(3,19,0)); table.insert(hostTrees,m); ok=Creatures.labSpawn(id,at,m)
  else ok=Creatures.labSpawn(id,at) end
  respond(p,if ok then "Invocado." else "Invocação indisponível.")
 elseif action=="clear" then clear(); respond(p,"Arena limpa.")
 elseif action=="heal" then local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid"); if h then h.Health=h.MaxHealth end; Survival.resetHunger(p); Survival.labRefill(p); respond(p,"Vida, fome, mana e munição restauradas.")
 elseif action=="immortal" then
  local mode=if p:GetAttribute("WildsGameMode")=="free" then "survival" else "free"; p:SetAttribute("WildsGameMode",mode)
  respond(p,if mode=="free" then "Invulnerabilidade ativada." else "Invulnerabilidade desativada.")
 elseif action=="home" and p.Character then p.Character:PivotTo(CFrame.new(spawn))
 end
end)
-- Optional art is never allowed to block player registration or character spawn.
-- Even a require/build error must leave the combat sandbox accessible.
task.defer(function()
 local ok,err=pcall(function() require(script.Parent.MeshGalleryServer).build(decor,Forest,groundAt) end)
 workspace:SetAttribute("LabMeshReady",ok)
 if not ok then warn("Weapons LAB mesh gallery failed to initialize:",err) end
end)
task.spawn(function()
 while true do
  for p in pairs(ready) do
   local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
   if root and ((root.Position.Y< -12 and not CryptRules.underground(root.Position.X,root.Position.Y,root.Position.Z)) or not Layout.within(root.Position.X,root.Position.Z,2)) then p.Character:PivotTo(CFrame.new(spawn)); root.AssemblyLinearVelocity=Vector3.zero end
  end
  local markers={}
  for p in pairs(mapSynced) do
   local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
   if root and allowed(p) then local at,look=root.Position,root.CFrame.LookVector; table.insert(markers,{id=p.UserId,name=p.DisplayName,x=at.X,z=at.Z,layer="surface",dx=look.X,dz=look.Z}) end
  end
  for p in pairs(mapSynced) do if p.Parent then mapEvent:FireClient(p,"players",markers) end end
  task.wait(.5)
 end
end)


