local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
Lighting.ClockTime = 14
Lighting.Brightness = 2
Lighting.Ambient = Color3.fromRGB(110, 120, 145)
workspace.FallenPartsDestroyHeight = -50
local course = Instance.new("Folder")
course.Name = "ObbyCourse"
course.Parent = workspace
local pads = {}
local movers = {}
local function part(name, pos, size, color, material)
 local p = Instance.new("Part")
 p.Name = name
 p.Anchored = true
 p.Size = size
 p.Position = pos
 p.Color = color
 p.Material = material or Enum.Material.SmoothPlastic
 p.TopSurface = Enum.SurfaceType.Smooth
 p.BottomSurface = Enum.SurfaceType.Smooth
 p.Parent = course
 return p
end
local function kill(p)
 p.Touched:Connect(function(hit)
  local model = hit:FindFirstAncestorOfClass("Model")
  local hum = model and model:FindFirstChildOfClass("Humanoid")
  if hum then hum.Health = 0 end
 end)
end
local function sign(p, text)
 local gui = Instance.new("BillboardGui")
 gui.Size = UDim2.fromOffset(180,48)
 gui.StudsOffset = Vector3.new(0,4,0)
 gui.MaxDistance = 65
 gui.AlwaysOnTop = true
 gui.Parent = p
 local label = Instance.new("TextLabel")
 label.Size = UDim2.fromScale(1,1)
 label.BackgroundTransparency = 1
 label.Text = text
 label.TextColor3 = Color3.new(1,1,1)
 label.TextStrokeTransparency = 0.15
 label.TextScaled = true
 label.Font = Enum.Font.GothamBold
 label.Parent = gui
end
local palette = {Color3.fromRGB(77,151,255),Color3.fromRGB(159,101,242),Color3.fromRGB(255,174,69),Color3.fromRGB(60,199,203)}
local start = workspace:WaitForChild("StartSpawn")
start.Color = Color3.fromRGB(50,200,130)
pads[1] = start
sign(start,"START")
for i=1,12 do
 local z = (i-1)*48
 local color = palette[(i-1)%#palette+1]
 for j=1,4 do
  local x = i<4 and 0 or ((j%2==0 and 1 or -1)*math.min(3,math.floor(i/3)))
  local y = 15 + ((i>=9 and j%2==1) and 1.2 or 0)
  local width = i<4 and 10 or (i<9 and 8 or 7)
  part("Platform",Vector3.new(x,y,z+j*9.6),Vector3.new(width,1,7),color)
 end
 local pad = part("Checkpoint_"..i,Vector3.new(0,15,z+48),Vector3.new(14,1,14),i==12 and Color3.fromRGB(255,205,60) or Color3.fromRGB(45,208,125),Enum.Material.Neon)
 pads[i+1]=pad
 sign(pad,i==12 and "FINISH!" or ("CHECKPOINT "..i))
 if i>=5 then
  kill(part("Lava",Vector3.new(0,9,z+24),Vector3.new(28,1,34),Color3.fromRGB(255,60,35),Enum.Material.Neon))
 end
 if i>=8 then
  local beam = part("Laser",Vector3.new(0,16.6,z+19.2),Vector3.new(8,0.45,0.5),Color3.fromRGB(255,40,65),Enum.Material.Neon)
  beam.CanCollide=false
  kill(beam)
  table.insert(movers,{part=beam,center=beam.Position,phase=i})
 end
end
kill(part("LavaFloor",Vector3.new(0,0,288),Vector3.new(100,1,650),Color3.fromRGB(255,65,35),Enum.Material.Neon))
RunService.Heartbeat:Connect(function()
 local t=workspace:GetServerTimeNow()
 for _,m in ipairs(movers) do
  m.part.Position=m.center+Vector3.new(math.sin(t*1.3+m.phase)*5,0,0)
 end
end)
local function setup(player)
 if player:FindFirstChild("leaderstats") then return end
 local stats=Instance.new("Folder")
 stats.Name="leaderstats"
 local stage=Instance.new("IntValue")
 stage.Name="Stage"
 stage.Value=1
 stage.Parent=stats
 local wins=Instance.new("IntValue")
 wins.Name="Wins"
 wins.Parent=stats
 stats.Parent=player
 local function spawnAt(character)
  local root=character:WaitForChild("HumanoidRootPart",10)
  local pad=pads[stage.Value] or start
  if root and character.Parent then character:PivotTo(CFrame.new(pad.Position+Vector3.new(0,4,0))) end
 end
 player.CharacterAdded:Connect(spawnAt)
 if player.Character then task.spawn(spawnAt,player.Character) end
end
for n,pad in ipairs(pads) do
 pad.Touched:Connect(function(hit)
  local model=hit:FindFirstAncestorOfClass("Model")
  local player=model and Players:GetPlayerFromCharacter(model)
  local stats=player and player:FindFirstChild("leaderstats")
  local stage=stats and stats:FindFirstChild("Stage")
  if stage and n==stage.Value+1 then
   stage.Value=n
   if n==#pads then stats.Wins.Value+=1 end
  end
 end)
end
Players.PlayerAdded:Connect(setup)
for _,p in ipairs(Players:GetPlayers()) do setup(p) end
