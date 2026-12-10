-- Mountain Drive 0.1: scenery and garage only. No vehicles or gameplay systems.
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local terrain = Workspace.Terrain
local rng = Random.new(42812)
local world = Instance.new("Folder")
world.Name = "MountainDrive"
world.Parent = Workspace

local function folder(name)
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = world
	return f
end
local garage = folder("Garage")
local road = folder("Road")
local scenery = folder("Scenery")
local function part(parent, name, size, cf, color, material)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end
local function box(parent,name,x,y,z,sx,sy,sz,color,mat)
	return part(parent,name,Vector3.new(sx,sy,sz),CFrame.new(x,y,z),color,mat)
end
local asphalt = Color3.fromRGB(49,53,57)
local concrete = Color3.fromRGB(155,159,163)
local steel = Color3.fromRGB(53,64,75)
local white = Color3.fromRGB(238,239,233)
local yellow = Color3.fromRGB(246,188,55)
local TOP, BOTTOM, START, LENGTH = 620, 40, 55, 1840
local END = START + LENGTH
local function path(t)
	t = math.clamp(t,0,1)
	-- Smooth curves taper to straight approaches at the garage and finish.
	local envelope = math.sin(math.pi*t)^0.8
	local x = 122 * envelope * math.sin(2*math.pi*3.15*t)
	local fall = t - 0.42*math.sin(2*math.pi*t)/(2*math.pi)
	return Vector3.new(x, TOP-(TOP-BOTTOM)*fall, START+LENGTH*t)
end

-- Build a safe, open-front garage before doing terrain work.
box(garage,"Summit apron",0,TOP-2,-5,140,4,120,asphalt,Enum.Material.Asphalt)
box(garage,"Garage floor",0,TOP-.1,-18,118,.2,74,concrete,Enum.Material.Concrete)
box(garage,"Rear wall",0,TOP+10,-54,118,20,2,steel,Enum.Material.Metal)
for _,x in ipairs({-59,59}) do
	box(garage,"Side wall",x,TOP+10,-18,2,20,74,steel,Enum.Material.Metal)
end
box(garage,"Roof",0,TOP+21,-18,124,2,80,steel,Enum.Material.Metal)
box(garage,"Front fascia",0,TOP+18.5,22,124,5,2,steel,Enum.Material.Metal)
box(garage,"Accent stripe",0,TOP+16,23.1,124,.7,.2,yellow)
local function sign(parent, name, text, cf, size)
	local p=part(parent,name,size,cf,steel,Enum.Material.Metal)
	p.CanCollide=false
	local gui=Instance.new("SurfaceGui")
	gui.Face=Enum.NormalId.Back
	gui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud=32
	gui.Parent=p
	local label=Instance.new("TextLabel")
	label.Size=UDim2.fromScale(1,1)
	label.BackgroundTransparency=1
	label.Font=Enum.Font.GothamBold
	label.TextColor3=white
	label.TextScaled=true
	label.Text=text
	label.Parent=gui
end
sign(garage,"Garage sign","GARAGEM  •  MOUNTAIN DRIVE",CFrame.new(0,TOP+18.5,23.2),Vector3.new(80,3.5,.2))
for i=0,5 do
	local x=-55+i*22
	box(garage,"Bay pillar",x,TOP+8,20,1.5,16,2,steel,Enum.Material.Metal)
	box(garage,"Parking line",x,TOP+.05,-21,.45,.1,47,yellow)
end
for i=1,5 do
	local x=-44+(i-1)*22
	box(garage,"Parking stop",x,TOP+.55,-44,12,1.1,2,yellow,Enum.Material.Concrete)
	sign(garage,"Bay number",string.format("%02d",i),CFrame.new(x,TOP+13.5,-52.8),Vector3.new(8,3,.2))
	local fixture=box(garage,"Ceiling light",x,TOP+19.7,-16,12,.3,1.1,white,Enum.Material.Neon)
	local light=Instance.new("SurfaceLight")
	light.Face=Enum.NormalId.Bottom
	light.Range=28
	light.Brightness=1.1
	light.Angle=110
	light.Parent=fixture
end
for _,x in ipairs({-67,67}) do
	box(garage,"Apron curb",x,TOP+.6,-6,2,1.2,118,concrete,Enum.Material.Concrete)
end
local spawn=Instance.new("SpawnLocation")
spawn.Name="SummitSpawn"
spawn.Size=Vector3.new(8,1,8)
spawn.CFrame=CFrame.new(-49,TOP+.5,37)*CFrame.Angles(0,math.pi,0)
spawn.Anchored=true
spawn.Neutral=true
spawn.Duration=0
spawn.Transparency=1
spawn.CanCollide=false
spawn.Parent=garage

-- A continuously descending road with two lanes and generous driving width.
local sections=110
for i=1,sections do
	local a,b=path((i-1)/sections),path(i/sections)
	local delta=b-a
	local length=delta.Magnitude
	local center=(a+b)/2
	local cf=CFrame.lookAt(center,b)
	part(road,"Road foundation",Vector3.new(48,10,length+3),cf*CFrame.new(0,-6,0),Color3.fromRGB(101,103,105),Enum.Material.Rock)
	part(road,"Asphalt",Vector3.new(42,2,length+3),cf*CFrame.new(0,-1,0),asphalt,Enum.Material.Asphalt)
	for _,side in ipairs({-1,1}) do
		local edge=part(road,"Edge line",Vector3.new(.32,.055,length+2),cf*CFrame.new(side*19,.04,0),white)
		edge.CanCollide=false
	end
	local stripe=part(road,"Center line",Vector3.new(.45,.055,length*.56),cf*CFrame.new(0,.045,0),yellow)
	stripe.CanCollide=false
	-- Low guardrails on selected stretches, leaving open views and space for future obstacles.
	if i%22<15 and i>3 and i<sections-3 then
		for _,side in ipairs({-1,1}) do
			part(road,"Guardrail",Vector3.new(.7,1.7,length+2),cf*CFrame.new(side*21.8,1.25,0),Color3.fromRGB(177,185,191),Enum.Material.Metal)
			part(road,"Guardrail post",Vector3.new(.9,3,.9),cf*CFrame.new(side*21.8,.5,0),steel,Enum.Material.Metal)
		end
	end
end
box(road,"Valley turnaround",0,BOTTOM-2,END+42,100,4,84,asphalt,Enum.Material.Asphalt)
for _,x in ipairs({-48,48}) do
	box(road,"Valley curb",x,BOTTOM+.6,END+42,2,1.2,84,concrete,Enum.Material.Concrete)
end

-- Solid mountain terrain: cross-sections get wider down the slope.
-- Carve a wide corridor below the road to keep voxel terrain out of the asphalt.
local function surface(x,z)
	local t=math.clamp((z-START)/LENGTH,0,1)
	local p=path(t)
	local width=155+245*t
	local dx=math.abs(x-p.X)
	local ridge=p.Y-11
	if z<START then
		ridge=TOP-12-math.max(0,-72-z)*1.15
	elseif z>END then
		ridge=BOTTOM-10-(z-END)*.55
	end
	local h=12+(ridge-12)*math.max(0,1-(dx/width)^1.6)
	if dx>65 then
		h+=math.noise(x/90,z/110,12)*28*math.min(1,(dx-65)/85)
	end
	if dx<58 and z>=START-20 and z<=END+20 then
		h=math.min(h,p.Y-15)
	end
	if math.abs(x)<96 and z<76 and z>-98 then h=math.min(h,TOP-7) end
	if z>END-20 and math.abs(x)<80 then h=math.min(h,BOTTOM-7) end
	return math.max(4,h)
end
terrain:FillBlock(CFrame.new(0,-8,950),Vector3.new(1120,24,2420),Enum.Material.Grass)
local grid=24
local count=0
for z=-144,END+144,grid do
	for x=-504,504,grid do
		local h=surface(x,z)
		if h>7 then
			local material=Enum.Material.Grass
			if h>490 and math.abs(x-path((z-START)/LENGTH).X)>100 then material=Enum.Material.Rock end
			terrain:FillBlock(CFrame.new(x,(h-4)/2,z),Vector3.new(grid,h+4,grid),material)
		end
		count+=1
		if count%220==0 then task.wait() end
	end
end

-- Pine trees and rocks outside the driving corridor. Seeded, identical every server.
local function pine(x,y,z)
	local h=rng:NextNumber(10,18)
	box(scenery,"Pine trunk",x,y+h*.32,z,1.6,h*.64,1.6,Color3.fromRGB(100,70,48),Enum.Material.Wood)
	for i=1,3 do
		local radius=h*(.32-i*.055)
		local leaf=part(scenery,"Pine canopy",Vector3.new(radius*2,h*.36,radius*2),CFrame.new(x,y+h*(.42+i*.18),z),Color3.fromRGB(42+i*7,91+i*8,56+i*5),Enum.Material.Grass)
		-- Spherical low-detail foliage, no collision with players.
		leaf.Shape=Enum.PartType.Ball
		leaf.CanCollide=false
		leaf.CanTouch=false
	end
end
for i=1,205 do
	local t=rng:NextNumber(.025,.97)
	local p=path(t)
	local side=if rng:NextInteger(0,1)==0 then -1 else 1
	local x=p.X+side*rng:NextNumber(84,145+150*t)
	local z=p.Z+rng:NextNumber(-8,8)
	local h=surface(math.floor(x/grid+.5)*grid, math.floor(z/grid+.5)*grid)
	if h>24 and h<510 then pine(x,h-1,z) end
end
for i=1,65 do
	local t=rng:NextNumber(.02,.98)
	local p=path(t)
	local x=p.X+(if rng:NextInteger(0,1)==0 then -1 else 1)*rng:NextNumber(75,170)
	local z=p.Z
	local h=surface(math.floor(x/grid+.5)*grid,math.floor(z/grid+.5)*grid)
	local s=rng:NextNumber(5,12)
	local rock=part(scenery,"Rock",Vector3.new(s,s*.7,s*.8),CFrame.new(x,h,z)*CFrame.Angles(.2,rng:NextNumber(0,6.28),.25),Color3.fromRGB(116,119,116),Enum.Material.Rock)
	rock.Shape=Enum.PartType.Ball
end
local atmosphere=Instance.new("Atmosphere")
atmosphere.Density=.25
atmosphere.Haze=1.1
atmosphere.Color=Color3.fromRGB(209,225,245)
atmosphere.Decay=Color3.fromRGB(134,149,172)
atmosphere.Parent=Lighting
local clouds=Instance.new("Clouds")
clouds.Cover=.3
clouds.Density=.45
clouds.Parent=terrain
print("Mountain Drive 0.1: garage, mountain and road generated.")
