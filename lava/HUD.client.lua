local RS=game:GetService("ReplicatedStorage")
local Players=game:GetService("Players")
local state=RS:WaitForChild("RoundState")
local remote=RS:WaitForChild("VoteMap")
local gui=script.Parent
local player=Players.LocalPlayer
local panel=gui:WaitForChild("Panel")
local vote=gui:WaitForChild("VotePanel")
local names={"Skyline City","Pirate Cove","Volcano Lab"}
local ids={"City","Pirates","Lab"}
local accents={Color3.fromRGB(56,114,195),Color3.fromRGB(103,157,70),Color3.fromRGB(180,71,43)}
local function new(class,props,parent)
 local a=Instance.new(class)
 for k,v in pairs(props) do a[k]=v end
 a.Parent=parent
 return a
end
local cards={}
for i=1,3 do
 local idx=i
 local card=vote["Map"..i]
 local picture=new("ViewportFrame",{Name="MapPreview",Position=UDim2.fromOffset(3,3),Size=UDim2.new(1,-6,1,-35),BackgroundColor3=Color3.fromRGB(133,190,237),BorderSizePixel=0,Ambient=Color3.fromRGB(180,180,180),LightColor=Color3.new(1,1,1),LightDirection=Vector3.new(-1,-2,-1),Active=false},card)
 local model=new("WorldModel",{},picture)
 local arena=workspace:WaitForChild("Arenas"):WaitForChild(ids[i])
 local origin=arena:WaitForChild("Start").Position
 for _,p in ipairs(arena:GetDescendants()) do
  if p:IsA("BasePart") then
   local q=p:Clone()
   q:ClearAllChildren()
   q.CFrame=p.CFrame-CFrame.new(origin).Position
   q.Parent=model
  end
 end
 local camera=new("Camera",{FieldOfView=45,CFrame=CFrame.lookAt(Vector3.new(112,96,112),Vector3.new(0,20,0))},picture)
 picture.CurrentCamera=camera
 local title=new("TextLabel",{BackgroundTransparency=1,Size=UDim2.new(1,-6,0,16),Position=UDim2.new(0,3,1,-32),Text=names[i],Font=Enum.Font.ArialBold,TextSize=12,TextColor3=Color3.fromRGB(32,32,32),Active=false},card)
 local count=new("TextLabel",{BackgroundTransparency=1,Size=UDim2.new(1,-6,0,14),Position=UDim2.new(0,3,1,-16),Text="0 votes",Font=Enum.Font.Arial,TextSize=11,TextColor3=Color3.fromRGB(70,70,70),Active=false},card)
 cards[i]={button=card,count=count,title=title}
 card.Activated:Connect(function()
  if state:GetAttribute("Phase")=="Voting" then remote:FireServer(idx) end
 end)
end
local function layout()
 local camera=workspace.CurrentCamera
 if not camera then return end
 local w=camera.ViewportSize.X
 local h=camera.ViewportSize.Y
 local width=math.min(420,math.max(220,w-36))
 panel.Size=UDim2.fromOffset(math.min(280,width),38)
 vote.Size=UDim2.fromOffset(width,math.min(118,math.max(83,h*.27)))
end
local function update()
 local phase=state:GetAttribute("Phase") or "Loading"
 local t=state:GetAttribute("Seconds") or 0
 local detail=state:GetAttribute("Detail") or "Connecting..."
 panel.Status.Text=phase.."  •  "..t.."s"
 panel.Detail.Text=detail
 vote.Visible=phase=="Voting"
 local chosen=player:GetAttribute("MapVote")
 for i=1,3 do
  local c=cards[i]
  c.count.Text=tostring(state:GetAttribute("Votes"..i) or 0).." votes"..(chosen==i and " | Selected" or "")
  c.button.BackgroundColor3=chosen==i and Color3.fromRGB(165,224,125) or Color3.fromRGB(239,239,239)
  c.button.BorderColor3=chosen==i and accents[i] or Color3.fromRGB(80,80,80)
 end
end
state.AttributeChanged:Connect(update)
player:GetAttributeChangedSignal("MapVote"):Connect(update)
while gui.Parent do layout();update();task.wait(.25) end
