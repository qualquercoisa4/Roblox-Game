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
local grass=Color3.fromRGB(80,112,70)
local stone=Color3.fromRGB(105,103,92)
local wood=Color3.fromRGB(94,64,43)
local sand=Color3.fromRGB(177,159,122)
part("Ground",Vector3.new(190,8,150),Vector3.new(0,-4,0),grass,Enum.Material.Grass)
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
local title=part("Title",Vector3.new(49,6,1),Vector3.new(0,14,-40),wood,Enum.Material.WoodPlanks)
sign(title,"BLANK WILDS")
local function portal(x, label, action, color)
	local z=-28
	local f=Instance.new("Folder")
	f.Name=action
	f.Parent=map
	part("Base",Vector3.new(23,1,17),Vector3.new(x,.5,z),stone,Enum.Material.Slate,f)
	for _,dx in ipairs({-8,8}) do
		part("Post",Vector3.new(2.7,12,3),Vector3.new(x+dx,7,z),wood,Enum.Material.Wood,f)
	end
	part("Lintel",Vector3.new(19,2.6,3),Vector3.new(x,13,z),wood,Enum.Material.Wood,f)
	local board=part("Sign",Vector3.new(19,3,1),Vector3.new(x,10.4,z+1.6),wood,Enum.Material.WoodPlanks,f)
	sign(board,label)
	local glow=part("Portal",Vector3.new(13,8,1),Vector3.new(x,5,z),color,Enum.Material.Neon,f)
	glow.Transparency=.45
	glow.CanCollide=false
	local prompt=Instance.new("ProximityPrompt")
	prompt.ActionText=label
	prompt.ObjectText="Blank Wilds"
	prompt.HoldDuration=0
	prompt.MaxActivationDistance=12
	prompt.RequiresLineOfSight=false
	prompt.Parent=glow
	prompt.Triggered:Connect(function(player)
		event:FireClient(player,"open",action)
	end)
end
portal(-35,"CRIAR MUNDO","create",Color3.fromRGB(100,184,113))
portal(0,"MEUS MUNDOS","saved",Color3.fromRGB(100,158,205))
portal(35,"ENTRAR EM MUNDO","join",Color3.fromRGB(204,164,84))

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
fire.Size=5
fire.Heat=6
fire.Parent=ember
local light=Instance.new("PointLight")
light.Color=Color3.fromRGB(255,174,85)
light.Range=24
light.Brightness=1.7
light.Parent=ember
local rng=Random.new(732)
for i=1,38 do
	local x,z
	if i<=20 then
		x=(if i%2==0 then 1 else -1)*rng:NextNumber(66,88)
		z=rng:NextNumber(-65,65)
	else
		x=rng:NextNumber(-85,85)
		z=(if i%2==0 then 1 else -1)*rng:NextNumber(55,70)
	end
	local h=rng:NextNumber(8,13)
	part("Trunk",Vector3.new(2,h,2),Vector3.new(x,h/2,z),wood,Enum.Material.Wood)
	for tier=1,3 do
		local s=(4-tier)*2.7
		local p=part("Foliage",Vector3.new(s*2,s*1.4,s*2),Vector3.new(x,h*.68+tier*2.5,z),Color3.fromRGB(39+tier*8,80+tier*10,48+tier*5),Enum.Material.Grass)
		p.Shape=Enum.PartType.Ball
		p.CanCollide=false
	end
end
-- A low stone perimeter keeps the simple lobby walkable.
for _,x in ipairs({-94,94}) do
	part("Boundary",Vector3.new(2,3,150),Vector3.new(x,1.5,0),stone,Enum.Material.Rock)
end
for _,z in ipairs({-74,74}) do
	part("Boundary",Vector3.new(190,3,2),Vector3.new(0,1.5,z),stone,Enum.Material.Rock)
end
local a=Instance.new("Atmosphere")
a.Density=.23
a.Haze=1
a.Color=Color3.fromRGB(224,219,198)
a.Parent=Lighting
local pending={}
event.OnServerEvent:Connect(function(player, action)
	if action~="launch" or pending[player] then return end
	if Config.WorldPlaceId<=0 then
		event:FireClient(player,"status","O segundo lugar ainda não está conectado.")
		return
	end
	pending[player]=true
	event:FireClient(player,"status","Abrindo servidor de teste...")
	local options=Instance.new("TeleportOptions")
	options.ShouldReserveServer=true
	local ok=pcall(function()
		TeleportService:TeleportAsync(Config.WorldPlaceId,{player},options)
	end)
	if not ok then
		pending[player]=nil
		event:FireClient(player,"status","Não foi possível entrar. Tente novamente.")
	else
		task.delay(25,function() pending[player]=nil end)
	end
end)
TeleportService.TeleportInitFailed:Connect(function(player)
	pending[player]=nil
	event:FireClient(player,"status","Falha na transferência. Tente novamente.")
end)
Players.PlayerRemoving:Connect(function(player) pending[player]=nil end)
