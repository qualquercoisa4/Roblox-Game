local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local Config = require(RS:WaitForChild("WildsConfig"))
local event = Instance.new("RemoteEvent")
event.Name = "LobbyEvent"
event.Parent = RS

local map = Instance.new("Folder")
map.Name = "Lobby"
map.Parent = workspace
local function part(name, size, pos, color, material, parent)
	local p=Instance.new("Part")
	p.Name=name
	p.Size=size
	p.Position=pos
	p.Anchored=true
	p.Color=color
	p.Material=material or Enum.Material.SmoothPlastic
	p.TopSurface=Enum.SurfaceType.Smooth
	p.BottomSurface=Enum.SurfaceType.Smooth
	p.Parent=parent or map
	return p
end
local grass=Color3.fromRGB(76,109,61)
local stone=Color3.fromRGB(105,103,92)
local wood=Color3.fromRGB(94,64,43)
local sand=Color3.fromRGB(144,120,84)
part("Ground",Vector3.new(190,8,150),Vector3.new(0,-4,0),grass,Enum.Material.Grass)
workspace.Terrain:SetMaterialColor(Enum.Material.Grass,grass)
workspace.Terrain:SetMaterialColor(Enum.Material.Rock,stone)
part("Path",Vector3.new(16,.2,95),Vector3.new(0,.1,5),sand,Enum.Material.Ground)
part("Cross path",Vector3.new(116,.2,15),Vector3.new(0,.12,-22),sand,Enum.Material.Ground)
local plaza=part("Plaza",Vector3.new(2,39,39),Vector3.new(0,.3,4),stone,Enum.Material.Slate)
plaza.Shape=Enum.PartType.Cylinder
plaza.CFrame=CFrame.new(0,.2,4)*CFrame.Angles(0,0,math.pi/2)
plaza.Size=Vector3.new(.4,39,39)
local spawn=Instance.new("SpawnLocation")
spawn.Name="LobbySpawn"
spawn.Size=Vector3.new(10,1,10)
spawn.CFrame=CFrame.new(0,.5,34)
spawn.Anchored=true
spawn.Neutral=true
spawn.Duration=0
spawn.Transparency=1
spawn.CanCollide=false
spawn.Parent=map

local function sign(p,text,size)
	local sg=Instance.new("SurfaceGui")
	sg.Face=Enum.NormalId.Back
	sg.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud=35
	sg.Parent=p
	local label=Instance.new("TextLabel")
	label.Size=UDim2.fromScale(1,1)
	label.BackgroundTransparency=1
	label.Font=Enum.Font.GothamBold
	label.TextColor3=Color3.fromRGB(245,236,211)
	label.TextScaled=true
	label.Text=text
	label.Parent=sg
end
local title=part("Title",Vector3.new(49,6,1),Vector3.new(0,15,-41),wood,Enum.Material.WoodPlanks)
sign(title,"BLANK WILDS")
for _,dx in ipairs({-23,23}) do part("TitleSupport",Vector3.new(1.4,14,1.4),Vector3.new(dx,7,-41),wood,Enum.Material.Wood) end
local function lantern(parent,x,y,z)
 local base=part("Lantern",Vector3.new(.7,1.1,.7),Vector3.new(x,y,z),Color3.fromRGB(233,172,78),Enum.Material.Neon,parent); base.CanCollide=false
 local cap=part("LanternCap",Vector3.new(.93,.18,.93),Vector3.new(x,y+.65,z),Color3.fromRGB(60,54,44),Enum.Material.Metal,parent); cap.CanCollide=false
 local light=Instance.new("PointLight"); light.Color=Color3.fromRGB(255,187,93); light.Range=21; light.Brightness=2.1; light.Shadows=false; light.Parent=base
end
local function portal(x,label,action,color)
 local z=-28
 local f=Instance.new("Folder"); f.Name=action; f.Parent=map
 part("Foundation",Vector3.new(23,1,18),Vector3.new(x,.5,z),stone,Enum.Material.Slate,f)
 local roof=Color3.fromRGB(69,57,42)
 for _,dx in ipairs({-9,9}) do
  for _,dz in ipairs({-5,5}) do
   part("Post",Vector3.new(1.7,10,1.7),Vector3.new(x+dx,6,z+dz),wood,Enum.Material.Wood,f)
   part("Foot",Vector3.new(2.3,1.35,2.3),Vector3.new(x+dx,1.55,z+dz),stone,Enum.Material.Rock,f)
  end
  part("SideWall",Vector3.new(1.05,5.5,10),Vector3.new(x+dx,3.75,z),wood,Enum.Material.WoodPlanks,f)
 end
 part("RearWall",Vector3.new(19,6.2,1.1),Vector3.new(x,4.1,z-5.2),wood,Enum.Material.WoodPlanks,f)
 for _,side in ipairs({-1,1}) do
  local r=part("Roof",Vector3.new(23,.75,7.5),Vector3.new(x,12.4,z+side*3.3),roof,Enum.Material.WoodPlanks,f)
  r.CFrame=CFrame.new(r.Position)*CFrame.Angles(side*math.rad(24),0,0)
 end
 part("Ridge",Vector3.new(23,1,1.1),Vector3.new(x,14,z),wood,Enum.Material.Wood,f)
 local board=part("Sign",Vector3.new(18.5,2.5,.45),Vector3.new(x,9.15,z+5.95),Color3.fromRGB(64,52,36),Enum.Material.WoodPlanks,f)
 sign(board,label)
 for _,dx in ipairs({-7.5,7.5}) do lantern(f,x+dx,7,z+6.1) end
 local rug=part("TrailRug",Vector3.new(12,.14,5.5),Vector3.new(x,1.08,z+2),color,Enum.Material.Fabric,f); rug.CanCollide=false
 local trigger=part("Interaction",Vector3.new(8,4,3),Vector3.new(x,3,z+3),wood,Enum.Material.Wood,f); trigger.Transparency=1; trigger.CanCollide=false; trigger.CanQuery=false; trigger.CanTouch=false
 local prompt=Instance.new("ProximityPrompt"); prompt.ActionText=label; prompt.ObjectText="Blank Wilds"; prompt.HoldDuration=0
 prompt.MaxActivationDistance=14; prompt.RequiresLineOfSight=false; prompt.Parent=trigger
 prompt.Triggered:Connect(function(player) event:FireClient(player,"open",action) end)
end
portal(-35,"CRIAR MUNDO","create",Color3.fromRGB(97,122,69))
portal(0,"MEUS MUNDOS","saved",Color3.fromRGB(90,117,125))
portal(35,"ENTRAR EM MUNDO","join",Color3.fromRGB(143,104,58))

-- Timber seating and supplies around the camp.
for i=0,3 do
 local a=i*math.pi/2+math.pi/4
 local cf=CFrame.new(math.cos(a)*12,0,4+math.sin(a)*12)*CFrame.Angles(0,-a-math.pi/2,0)
 local p=part("BenchSeat",Vector3.new(7,.65,2.3),(cf*CFrame.new(0,2,0)).Position,wood,Enum.Material.WoodPlanks); p.CFrame=cf*CFrame.new(0,2,0)
 for _,dx in ipairs({-2.6,2.6}) do
  local q=part("BenchLeg",Vector3.new(.6,1.7,.75),(cf*CFrame.new(dx,.95,0)).Position,wood,Enum.Material.Wood); q.CFrame=cf*CFrame.new(dx,.95,0)
 end
end
for _,x in ipairs({-52,52}) do
 local f=Instance.new("Folder"); f.Name="Supplies"; f.Parent=map
 for i=0,2 do
  local q=part("Crate",Vector3.new(3.5,3.3,3.4),Vector3.new(x+(i%2)*3.6,1.65+math.floor(i/2)*3.3,12),wood,Enum.Material.WoodPlanks,f)
  q.CFrame=CFrame.new(q.Position)*CFrame.Angles(0,i*.12,0)
 end
 local pole=part("TorchPost",Vector3.new(.6,6,.6),Vector3.new(x,3,18),wood,Enum.Material.Wood,f)
 lantern(f,x,6,18)
end
local fireBase=part("Fire base",Vector3.new(1,9,9),Vector3.new(0,.7,4),stone,Enum.Material.Cobblestone)
fireBase.Shape=Enum.PartType.Cylinder
fireBase.CFrame=CFrame.new(0,.7,4)*CFrame.Angles(0,0,math.pi/2)
for i=1,3 do
	local log=part("Firewood",Vector3.new(6,.7,1.1),Vector3.new(0,1.5,4),wood,Enum.Material.Wood)
	log.CFrame=CFrame.new(log.Position)*CFrame.Angles(0,i*math.pi/3,0)
end
local ember=part("Campfire",Vector3.new(1,1,1),Vector3.new(0,2,4),Color3.fromRGB(255,130,52),Enum.Material.Neon)
ember.Transparency=1
ember.CanCollide=false
local fire=Instance.new("Fire")
fire.Size=6
fire.Heat=7
fire.Color=Color3.fromRGB(255,166,72)
fire.SecondaryColor=Color3.fromRGB(255,80,30)
fire.Parent=ember
local light=Instance.new("PointLight")
light.Color=Color3.fromRGB(255,174,85)
light.Range=34
light.Brightness=3.3
light.Shadows=false
light.Parent=ember
local rng=Random.new(732)
local function tree(x,z)
 local h=rng:NextNumber(13,20)
 local bark=part("Trunk",Vector3.new(h,1.9,1.9),Vector3.new(x,h*.5,z),wood,Enum.Material.Wood); bark.Shape=Enum.PartType.Cylinder; bark.CFrame=CFrame.new(bark.Position)*CFrame.Angles(0,0,math.pi/2)
 local palette={Color3.fromRGB(55,84,44),Color3.fromRGB(69,104,52),Color3.fromRGB(82,117,60)}
 for tier=1,3 do
  local width=(4-tier)*3.4
  local center=Vector3.new(x,h*.61+tier*3,z)
  -- Faceted silhouettes rather than disconnected green balls.
  local core=part("Crown",Vector3.new(width*1.35,3.6,width*1.35),center,palette[tier],Enum.Material.LeafyGrass); core.CanCollide=false; core.CanQuery=false; core.CanTouch=false
  for q=0,3 do
   local angle=q*math.pi/2
   local leaf=Instance.new("WedgePart"); leaf.Name="CanopySlope"; leaf.Size=Vector3.new(width,3.8,width*.5); leaf.Anchored=true; leaf.CanCollide=false; leaf.CanTouch=false; leaf.CanQuery=false
   leaf.CFrame=CFrame.new(center+Vector3.new(math.sin(angle)*width*.49,0,math.cos(angle)*width*.49))*CFrame.Angles(0,angle,0)
   leaf.Color=palette[tier]; leaf.Material=Enum.Material.LeafyGrass; leaf.Parent=map
  end
 end
end
for i=1,32 do
 local x,z
 if i<=18 then x=(if i%2==0 then 1 else -1)*rng:NextNumber(71,88); z=rng:NextNumber(-62,63)
 else x=rng:NextNumber(-82,82); z=(if i%2==0 then 1 else -1)*rng:NextNumber(57,69) end
 tree(x,z)
end
-- Art review only: place the two reusable models off the walking paths.
-- Keep the camp, portals, world creation and gameplay untouched.
do
 local Art=require(RS:WaitForChild("ForestKingArt"))
 local display=Instance.new("Folder"); display.Name="ForestKingExhibit"; display.Parent=map
 local treeAt=Vector3.new(-36,0,31)
 local kingAt=Vector3.new(36,.28,31)
 local tree=Art.ancestralTree(CFrame.new(treeAt)); tree.Parent=display
 local king=Art.forestKing(CFrame.lookAt(kingAt,Vector3.new(0,kingAt.Y,34)))
 king.ModelStreamingMode=Enum.ModelStreamingMode.Persistent; king.Parent=display
 -- Clickable world-space animation panel. Server validates proximity, clip and rate.
 local Motion=require(RS:WaitForChild("ForestKingMotion"))
 local previewEvent=Instance.new("RemoteEvent"); previewEvent.Name="ForestKingPreview"; previewEvent.Parent=RS
 king:SetAttribute("PreviewToken","idle:0")
 local panelAt=Vector3.new(25,5.4,48)
 local panel=part("AnimationBoard",Vector3.new(17.4,11.6,.8),panelAt,wood,Enum.Material.WoodPlanks,display)
 panel.CFrame=CFrame.lookAt(panelAt,Vector3.new(9,panelAt.Y,35))
 panel.CanCollide=false; panel.CanTouch=false
 for _,side in ipairs({-1,1}) do
  local leg=part("PanelPost",Vector3.new(.7,3,.7),panel.CFrame:PointToWorldSpace(Vector3.new(side*7,-5.1,0)),wood,Enum.Material.Wood,display)
  leg.CanCollide=false; leg.CanTouch=false
 end
 local lastPreview=0
 previewEvent.OnServerEvent:Connect(function(p,id)
  if type(id)~="string" or not Motion.ById[id] then return end
  local ch=p.Character; local hr=ch and ch:FindFirstChild("HumanoidRootPart")
  if not hr or (hr.Position-panelAt).Magnitude>48 then return end
  local now=workspace:GetServerTimeNow()
  if now-lastPreview<.24 then return end
  lastPreview=now
  king:SetAttribute("PreviewToken",id..":"..string.format("%.4f",now))
 end)

 local base=part("KingDisplayGround",Vector3.new(.28,33,29),Vector3.new(36,.14,31),Color3.fromRGB(77,83,65),Enum.Material.Slate,display)
 base.Shape=Enum.PartType.Cylinder; base.CFrame=CFrame.new(base.Position)*CFrame.Angles(0,0,math.pi/2)
 -- Warm, low-impact fill so bark and sculpted shape can be judged in the night lobby.
 for _,spec in ipairs({{Vector3.new(26,4,41),20,2.2},{Vector3.new(35,8,18),24,1.8},{Vector3.new(-27,5,42),28,2.1},{Vector3.new(-36,24,30),30,1.4}}) do
  local p=part("ExhibitFill",Vector3.one,spec[1],wood,Enum.Material.SmoothPlastic,display)
  p.Transparency=1; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.CastShadow=false
  local fill=Instance.new("PointLight"); fill.Color=Color3.fromRGB(255,216,157); fill.Range=spec[2]; fill.Brightness=spec[3]; fill.Shadows=false; fill.Parent=p
 end
 for _,spec in ipairs({{Vector3.new(-18,1.8,38),"ÁRVORE ANCESTRAL"},{Vector3.new(18,1.8,38),"FOREST KING"}}) do
  local board=part("ExhibitSign",Vector3.new(12,2.1,.45),spec[1],wood,Enum.Material.WoodPlanks,display)
  sign(board,spec[2])
 end
end
-- Layered natural ridge behind the camp and invisible perimeter collision.
for i=0,13 do
 local x=-94+i*14.5
 local h=rng:NextNumber(12,22)
 workspace.Terrain:FillBall(Vector3.new(x,-2,-79),h,Enum.Material.Rock)
 workspace.Terrain:FillBall(Vector3.new(x,h*.33,-79),h*.76,Enum.Material.Grass)
end
for _,x in ipairs({-95,95}) do
 local p=part("Boundary",Vector3.new(3,20,152),Vector3.new(x,10,0),stone,Enum.Material.Rock); p.Transparency=1
 for i=0,5 do workspace.Terrain:FillBall(Vector3.new(x,-4,-65+i*26),rng:NextNumber(12,19),Enum.Material.Rock) end
end
for _,z in ipairs({-75,75}) do
 local p=part("Boundary",Vector3.new(190,20,3),Vector3.new(0,10,z),stone,Enum.Material.Rock); p.Transparency=1
end
-- A continuous valley floor and layered wooded hills hide the old platform edge.
local backdrop=Instance.new("Folder"); backdrop.Name="CampSurroundings"; backdrop.Parent=map
local floor=part("ValleyFloor",Vector3.new(1500,16,1500),Vector3.new(0,-8.35,0),Color3.fromRGB(55,78,49),Enum.Material.Grass,backdrop)
floor.CastShadow=false
local landscape=Random.new(9139)
-- Low hills cover all four sides, with a second distant ridge behind.
for ring=1,2 do
 local count=if ring==1 then 30 else 34
 for i=0,count-1 do
  local angle=i*2*math.pi/count
  local radius=if ring==1 then 132 else 285
  local x=math.cos(angle)*(radius+landscape:NextNumber(-9,9))
  local z=math.sin(angle)*(radius*.88+landscape:NextNumber(-9,9))
  local h=if ring==1 then landscape:NextNumber(25,42) else landscape:NextNumber(48,83)
  local mound=part("WoodedRidge",Vector3.new(h*2.6,h*1.8,h*2.5),Vector3.new(x,-h*.35,z),if ring==1 then Color3.fromRGB(47,65,49) else Color3.fromRGB(39,52,54),Enum.Material.Grass,backdrop)
  mound.Shape=Enum.PartType.Ball; mound.CanCollide=false; mound.CanTouch=false; mound.CanQuery=false; mound.CastShadow=false
 end
end
-- Simple distant conifer silhouettes; no physics, no shadows, no scripts.
for i=0,95 do
 local angle=i*2*math.pi/96+landscape:NextNumber(-.025,.025)
 local radius=landscape:NextNumber(100,135)
 local x,z=math.cos(angle)*radius,math.sin(angle)*radius*.85
 local h=landscape:NextNumber(13,24)
 local trunk=part("DistantTrunk",Vector3.new(1.1,h,1.1),Vector3.new(x,h*.5+7,z),wood,Enum.Material.Wood,backdrop)
 trunk.CanCollide=false; trunk.CanQuery=false; trunk.CanTouch=false; trunk.CastShadow=false
 for tier=1,2 do
  local w=h*(if tier==1 then .52 else .36)
  local crown=part("DistantPine",Vector3.new(w,h*.65,w),Vector3.new(x,7+h*(.55+tier*.22),z),Color3.fromRGB(35,54,40),Enum.Material.SmoothPlastic,backdrop)
  crown.Shape=Enum.PartType.Ball; crown.CanCollide=false; crown.CanQuery=false; crown.CanTouch=false; crown.CastShadow=false
 end
end
-- Lobby-only night: no time-of-day loop and no survival lighting changes.
Lighting.ClockTime=0.25
Lighting.Brightness=1.35
Lighting.ExposureCompensation=-0.12
Lighting.OutdoorAmbient=Color3.fromRGB(70,85,116)
Lighting.Ambient=Color3.fromRGB(53,61,83)
Lighting.EnvironmentDiffuseScale=0.25
Lighting.EnvironmentSpecularScale=0.12
local a=Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
a.Density=.17
a.Offset=.05
a.Haze=.65
a.Glare=0
a.Color=Color3.fromRGB(104,128,173)
a.Decay=Color3.fromRGB(39,48,78)
a.Parent=Lighting
local sky=Lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky")
sky.StarCount=2400
sky.CelestialBodiesShown=true
sky.MoonAngularSize=8
sky.Parent=Lighting

-- Prefer a Creator Store skybox. Never parent the imported model or execute its scripts.
-- Public model access can be disabled by the experience's security settings.
-- Direct public aurora texture is the independent fallback, with no segmented Beams.
local fallback=Instance.new("Folder"); fallback.Name="TexturedAurora"; fallback.Parent=map
for i=0,3 do
 local angle=i*math.pi/2+.35
 local p=part("AuroraCurtain",Vector3.one,Vector3.new(math.cos(angle)*345,150,math.sin(angle)*345),Color3.new(),Enum.Material.SmoothPlastic,fallback)
 p.Transparency=1; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.CastShadow=false
 local billboard=Instance.new("BillboardGui"); billboard.Name="AuroraTexture"; billboard.Adornee=p
 billboard.Size=UDim2.fromScale(300,115); billboard.LightInfluence=0; billboard.AlwaysOnTop=false; billboard.MaxDistance=1000; billboard.Parent=p
 local image=Instance.new("ImageLabel"); image.BackgroundTransparency=1; image.Size=UDim2.fromScale(1,1)
 image.Image="rbxassetid://110170832236629"; image.ImageColor3=Color3.fromRGB(101,229,182); image.ImageTransparency=.17; image.Parent=billboard
end
task.spawn(function()
 local assets=game:GetService("AssetService")
 local insert=game:GetService("InsertService")
 for _,id in ipairs({3740611261,340909375,16951612844}) do
  local ok,model=pcall(function() return assets:LoadAssetAsync(id) end)
  if not ok then ok,model=pcall(function() return insert:LoadAsset(id) end) end
  if ok and typeof(model)=="Instance" then
   local source=if model:IsA("Sky") then model else model:FindFirstChildWhichIsA("Sky",true)
   if source then
    local candidate=Instance.new("Sky")
    local faces={"SkyboxBk","SkyboxDn","SkyboxFt","SkyboxLf","SkyboxRt","SkyboxUp"}
    local valid=true
    for _,face in ipairs(faces) do
     local value=source[face]
     if value=="" or value:find("rbxasset://textures/sky/",1,true) then valid=false end
     candidate[face]=value
    end
    if valid then
     candidate.Name="CreatorStoreAurora"; candidate.CelestialBodiesShown=false
     sky:Destroy(); candidate.Parent=Lighting
     fallback:Destroy(); map:SetAttribute("AuroraAsset",id)
     model:Destroy(); return
    end
    candidate:Destroy()
   end
   model:Destroy()
  end
 end
 map:SetAttribute("AuroraAsset",110170832236629)
 warn("Creator Store skybox unavailable; using public aurora texture")
end)
local TextService=game:GetService("TextService")
local HttpService=game:GetService("HttpService")
local Store=require(script.Parent:WaitForChild("WorldStore"))
local Scale=require(RS:WaitForChild("WorldScale"))
local pending,lastRequest={},{}
local Directory=require(script.Parent:WaitForChild("WorldDirectory"))
local Entitlements=require(script.Parent:WaitForChild("FreeEntitlements"))
local passRequests={}
local passPending={}
local function sendPass(player)
 if passPending[player] or os.clock()-(passRequests[player] or -100)<1 then return end
 passRequests[player]=os.clock(); passPending[player]=true
 local owned=Entitlements.owns(player.UserId)
 passPending[player]=nil
 if player.Parent then event:FireClient(player,"freeAccess",owned) end
end
local function fail(player,message)
	pending[player]=nil
	if player.Parent then event:FireClient(player,"status",message) end
end
local function list(player)
	local worlds,err=Store.list(player.UserId)
	if player.Parent then
		event:FireClient(player,"worlds",worlds or {},err)
	end
end
local function prepare(player,entry,id,name,owner,session)
 if not player.Parent or pending[player]~=entry then return end
 local code,private
 if session then code,private=session.code,session.private else
  local ok,x,y=pcall(function() return TeleportService:ReserveServer(Config.WorldPlaceId) end)
  if not ok then fail(player,"Não foi possível reservar servidor."); return end
  code,private=x,y
 end
 if not player.Parent or pending[player]~=entry then return end
 if not session and not Directory.reserve(private,{code=code,owner=owner or player.UserId,id=id}) then fail(player,"Não foi possível registrar servidor."); return end
 entry.code=code; entry.data={worldId=id,owner=owner or player.UserId,version=3,private=private}
 event:FireClient(player,"prepare",name,entry.token)
end
local function parse(raw)
 if type(raw)~="table" then return Directory.settings(nil) end
 local s=Directory.settings({mode=raw.mode,access=raw.access,difficulty=raw.difficulty})
 if type(raw.names)=="string" and #raw.names<=500 then
  for name in raw.names:gmatch("[^,%s]+") do
   if #s.invites>=20 then break end
   if #name>20 or not name:match("^[%w_]+$") then return nil,"Usuário inválido." end
   local ok,id=pcall(function() return Players:GetUserIdFromNameAsync(name) end)
   if not ok then return nil,"Usuário não encontrado." end
   if not table.find(s.invites,id) then table.insert(s.invites,id) end
  end
 end
 return s
end
event.OnServerEvent:Connect(function(player,action,arg1,arg2,arg3)
 if action=="freeAccess" then sendPass(player); return end
	if action=="ready" then
		local entry=pending[player]
		if not entry or not entry.data or entry.token~=arg1 or entry.started then return end
		entry.started=true
		local options=Instance.new("TeleportOptions")
		options.ReservedServerAccessCode=entry.code; options:SetTeleportData(entry.data)
		local ok=pcall(function() TeleportService:TeleportAsync(Config.WorldPlaceId,{player},options) end)
		if not ok then fail(player,"Não foi possível entrar. O mundo continua salvo.") end
		return
	end
	if pending[player] or not table.find({"launch","load","list","delete","configure","discover","join"},action) then return end
	local now=os.clock()
	if action~="load" and action~="launch" and now-(lastRequest[player] or -100)<1.5 then
		event:FireClient(player,"status","Aguarde um instante e tente novamente.")
		return
	end
	lastRequest[player]=now
	if action=="list" then list(player); return end
 if action=="discover" then local rows=Directory.list(player); event:FireClient(player,"discover",rows or {},if rows then nil else "Lista indisponível."); return end
 if action=="configure" then
  if type(arg1)~="string" or #arg1>40 then return end
  pending[player]={}
  local settings,err=parse(arg2); if not settings then fail(player,err); return end
  local ok=Store.configure(player.UserId,arg1,settings,type(arg2)=="table" and arg2.keep==true)
  pending[player]=nil; list(player); if not ok then event:FireClient(player,"status","Feche o mundo antes de alterar as configurações.") end; return
 end
	if action=="delete" then
		if type(arg1)~="string" or #arg1>40 then return end
		local ok,err=Store.delete(player.UserId,arg1)
		list(player)
		if not ok then event:FireClient(player,"status",err) end
		return
	end
	if Config.WorldPlaceId<=0 then fail(player,"O lugar de sobrevivência não está conectado."); return end
	local entry={token=HttpService:GenerateGUID(false)}
	pending[player]=entry
	event:FireClient(player,"busy","Preparando mundo...")
	task.delay(60,function() if pending[player]==entry then fail(player,"A conexão expirou. Confira Meus mundos.") end end)
	if action=="join" then
  if type(arg1)~="string" or #arg1>40 or type(arg2)~="number" then fail(player,"Mundo inválido."); return end
  local session=Directory.get(arg2,arg1)
  if not session or session.count>=5 or not Directory.allowed(player,arg2,session.settings) then fail(player,"Mundo indisponível ou cheio."); return end
  prepare(player,entry,arg1,session.name,arg2,session); return
 end
 if action=="load" then
  if type(arg1)~="string" or #arg1>40 then fail(player,"Mundo inválido."); return end
		local worlds,err=Store.list(player.UserId)
		if not worlds then fail(player,err); return end
		for _,w in ipairs(worlds) do
			if w.id==arg1 then
				local session=Directory.get(player.UserId,w.id)
    if session and session.count>=5 then fail(player,"Mundo cheio."); return end
    if w.active and not session then fail(player,"Mundo ainda aberto."); return end
    prepare(player,entry,w.id,w.name,player.UserId,session); return
			end
		end
		fail(player,"Mundo não encontrado."); return
	end
	if type(arg1)~="string" or #arg1>120 or type(arg2)~="string" or not Scale.WidthStuds[arg2] then
		fail(player,"Nome ou tamanho inválido."); return
	end
	local name=arg1:match("^%s*(.-)%s*$")
	local len=utf8.len(name)
	if not len or len<1 or len>30 or name:find("%c") then fail(player,"Escolha um nome de 1 a 30 caracteres."); return end
	local ok,filtered=pcall(function() return TextService:FilterStringAsync(name,player.UserId):GetNonChatStringForBroadcastAsync() end)
	if not player.Parent or pending[player]~=entry then return end
	if not ok or type(filtered)~="string" or not filtered:find("[^#%s]") then fail(player,"Escolha outro nome."); return end
	local settings,why=parse(arg3); if not settings then fail(player,why); return end
 local free=type(arg3)=="table" and arg3.gameMode=="free"
 if free and not Entitlements.owns(player.UserId) then fail(player,"Modo Livre requer o passe."); return end
 local id,err=Store.create(player.UserId,filtered,arg2,Random.new():NextInteger(1,1000000000),Scale.WidthStuds[arg2],settings,free)
	if not id then fail(player,err); return end
	prepare(player,entry,id,filtered)
end)
TeleportService.TeleportInitFailed:Connect(function(player) fail(player,"Falha na transferência. Confira Meus mundos.") end)
Players.PlayerRemoving:Connect(function(player) pending[player]=nil; lastRequest[player]=nil; passRequests[player]=nil; passPending[player]=nil end)
