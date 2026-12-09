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
local expanded=false
local previousPhase=nil
local toggle=new("TextButton",{Name="VoteToggle",AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,45),Size=UDim2.fromOffset(126,25),Text="Open voting",TextSize=13,Font=Enum.Font.ArialBold,TextColor3=Color3.fromRGB(32,32,32),BackgroundColor3=Color3.fromRGB(239,239,239),BorderColor3=Color3.fromRGB(80,80,80),Visible=false},gui)
local coins=new("TextLabel",{Name="CoinBalance",AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-8,0,4),Size=UDim2.fromOffset(105,24),BackgroundColor3=Color3.fromRGB(249,222,111),BorderColor3=Color3.fromRGB(108,85,36),TextColor3=Color3.fromRGB(45,35,20),TextSize=13,Font=Enum.Font.ArialBold,Text="Coins: 0"},gui)
local function polish(obj,radius,color)
 obj.BorderSizePixel=0
 new("UICorner",{CornerRadius=UDim.new(0,radius)},obj)
 new("UIStroke",{Color=color,Thickness=1.5,Transparency=.2},obj)
end
local dark=Color3.fromRGB(25,31,45)
local white=Color3.fromRGB(245,248,255)
panel.BackgroundColor3=dark
polish(panel,10,Color3.fromRGB(255,130,65))
panel.Status.Font=Enum.Font.GothamBold
panel.Status.TextColor3=white
panel.Detail.TextColor3=Color3.fromRGB(200,210,224)
coins.BackgroundColor3=dark
coins.TextColor3=Color3.fromRGB(255,220,109)
coins.Font=Enum.Font.GothamBold
coins.TextXAlignment=Enum.TextXAlignment.Right
coins.Size=UDim2.fromOffset(111,34)
polish(coins,12,Color3.fromRGB(255,201,65))
new("UIPadding",{PaddingRight=UDim.new(0,10)},coins)
new("ImageLabel",{Image="rbxthumb://type=Asset&id=1053639089&w=150&h=150",BackgroundTransparency=1,Size=UDim2.fromOffset(29,29),Position=UDim2.fromOffset(4,2),ScaleType=Enum.ScaleType.Fit},coins)
polish(toggle,9,Color3.fromRGB(130,150,180))
toggle.Activated:Connect(function()
 expanded=not expanded
 vote.Visible=expanded and state:GetAttribute("Phase")=="Voting"
 toggle.Text=expanded and "Close voting" or "Open voting"
end)
local reward=RS:WaitForChild("RewardEffect")
local TweenService=game:GetService("TweenService")
reward.OnClientEvent:Connect(function(amount)
 local overlay=new("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Active=false,ZIndex=10},gui)
 local notice=new("TextLabel",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.38),Size=UDim2.fromOffset(240,70),BackgroundColor3=Color3.fromRGB(239,239,239),BorderColor3=Color3.fromRGB(60,60,60),TextColor3=Color3.fromRGB(31,105,45),Text="YOU SURVIVED!\n+"..amount.." COINS",TextSize=23,Font=Enum.Font.ArialBold,TextWrapped=true,ZIndex=12},overlay)
 local colors={Color3.fromRGB(245,205,48),Color3.fromRGB(196,40,28),Color3.fromRGB(13,105,172),Color3.fromRGB(75,151,75)}
 for i=1,45 do
  local x=math.random()
  local bit=new("Frame",{Size=UDim2.fromOffset(math.random(5,10),math.random(8,14)),Position=UDim2.fromScale(x,-.08-math.random()*.35),BackgroundColor3=colors[math.random(1,#colors)],BorderSizePixel=0,Rotation=math.random(0,360),ZIndex=11,Active=false},overlay)
  TweenService:Create(bit,TweenInfo.new(1.6+math.random()*1.2,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=UDim2.fromScale(math.clamp(x+(math.random()-.5)*.4,-.1,1.1),1.15),Rotation=bit.Rotation+math.random(-540,540)}):Play()
 end
 task.delay(3.2,function() overlay:Destroy() end)
end)
for i=1,3 do
 local idx=i
 local card=vote["Map"..i]
 polish(card,9,accents[i])
 local picture=new("ViewportFrame",{Name="MapPreview",Position=UDim2.fromOffset(3,3),Size=UDim2.new(1,-6,1,-35),BackgroundColor3=Color3.fromRGB(133,190,237),BorderSizePixel=0,Ambient=Color3.fromRGB(180,180,180),LightColor=Color3.new(1,1,1),LightDirection=Vector3.new(-1,-2,-1),Active=false},card)
 local model=new("WorldModel",{},picture)
 local arena=workspace:WaitForChild("Arenas"):WaitForChild(ids[i])
 local origin=arena:WaitForChild("Lava").Position
 local height=arena:WaitForChild("Finish").Position.Y
 local span=math.max(arena.Lava.Size.X,arena.Lava.Size.Z)
 local candidates={}
 local hazardFolder=arena:FindFirstChild("MovingHazards")
 for _,p in ipairs(arena:GetDescendants()) do
  if p:IsA("BasePart") and p.Transparency<.8 and (not hazardFolder or not p:IsDescendantOf(hazardFolder)) and (p.Size.Magnitude>6 or p:IsA("TrussPart")) then
   table.insert(candidates,p)
  end
 end
 table.sort(candidates,function(a,b) return a.Size.Magnitude>b.Size.Magnitude end)
 -- Preserve the silhouette while avoiding hundreds of duplicated objects per preview.
 for j=1,math.min(96,#candidates) do
  local p=candidates[j]
  local q=Instance.new("Part")
  q.Anchored=true
  q.CanCollide=false
  q.CanQuery=false
  q.CanTouch=false
  q.Size=p.Size
  q.Color=p.Color
  q.Material=Enum.Material.SmoothPlastic
  q.Transparency=p.Transparency
  q.CFrame=p.CFrame-origin
  q.Parent=model
 end
 local target=Vector3.new(0,height*.48,0)
 local camera=new("Camera",{FieldOfView=48,CFrame=CFrame.lookAt(target+Vector3.new(span*1.3,span*.92,span*1.35),target)},picture)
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
 vote.Size=UDim2.fromOffset(width,math.min(138,math.max(85,h*.30)))
 vote.Position=UDim2.new(.5,0,0,74)
 coins.Position=UDim2.new(1,-8,0,4)
end
local function update()
 local phase=state:GetAttribute("Phase") or "Loading"
 local t=state:GetAttribute("Seconds") or 0
 local detail=state:GetAttribute("Detail") or "Connecting..."
 local timer=string.format("%d:%02d",math.floor(t/60),t%60)
 panel.Status.Text=phase.."  •  "..timer
 panel.Detail.Text=detail
 panel.Detail.TextSize=10
 if phase~=previousPhase then
  expanded=phase=="Voting"
  previousPhase=phase
 end
 toggle.Visible=phase=="Voting"
 toggle.Text=expanded and "Close voting" or "Open voting"
 vote.Visible=phase=="Voting" and expanded
 local stats=player:FindFirstChild("leaderstats")
 local balance=stats and stats:FindFirstChild("Coins")
 coins.Text=tostring(balance and balance.Value or 0)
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
