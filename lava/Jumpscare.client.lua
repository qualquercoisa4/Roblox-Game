local RS=game:GetService("ReplicatedStorage")
local Players=game:GetService("Players")
local Market=game:GetService("MarketplaceService")
local SoundService=game:GetService("SoundService")
local Tween=game:GetService("TweenService")
local player=Players.LocalPlayer
local config=RS:WaitForChild("JumpscareConfig")
local event=RS:WaitForChild("JumpscareEffect")
local gui=script.Parent
local function make(class,props,parent)
 local obj=Instance.new(class)
 for k,v in pairs(props) do obj[k]=v end
 obj.Parent=parent
 return obj
end
local button=make("TextButton",{Name="JumpscareBuy",Position=UDim2.new(0,9,.35,0),Size=UDim2.fromOffset(120,48),Text="Jumpscare All!\n3 Robux",TextWrapped=true,Font=Enum.Font.ArialBold,TextSize=14,TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(157,41,28),BorderSizePixel=0},gui)
make("UICorner",{CornerRadius=UDim.new(0,5)},button)
local opt=make("TextButton",{Position=UDim2.new(0,9,.35,52),Size=UDim2.fromOffset(120,22),Text="Scares: ON",Font=Enum.Font.Arial,TextSize=12,TextColor3=Color3.fromRGB(50,50,50),BackgroundColor3=Color3.fromRGB(235,235,235),BorderSizePixel=0},gui)
local enabled=true
opt.Activated:Connect(function() enabled=not enabled;opt.Text=enabled and "Scares: ON" or "Scares: OFF" end)
local function update()
 local ready=config:GetAttribute("Ready")==true
 button.Active=ready
 button.AutoButtonColor=ready
 button.BackgroundColor3=ready and Color3.fromRGB(157,41,28) or Color3.fromRGB(95,95,95)
 button.Text=ready and "Jumpscare All!\n3 Robux" or "Jumpscare All!\nUnavailable"
end
config.AttributeChanged:Connect(update)
update()
local last=-100
button.Activated:Connect(function()
 if not config:GetAttribute("Ready") or os.clock()-last<2 then return end
 local id=config:GetAttribute("ProductId")
 if type(id)~="number" or id<=0 then return end
 last=os.clock()
 local ok,info=pcall(function() return Market:GetProductInfoAsync(id,Enum.InfoType.Product) end)
 if ok and info.IsForSale and info.PriceInRobux==3 then
  pcall(function() Market:PromptProductPurchase(player,id) end)
 end
end)
local sound=make("Sound",{Name="ScareSound",SoundId="rbxasset://sounds/uuhhh.mp3",Volume=.8,PlaybackSpeed=.85},SoundService)
local current=nil
event.OnClientEvent:Connect(function(buyer)
 if type(buyer)~="string" then return end
 if current then current:Destroy() end
 if not enabled then
  current=make("TextLabel",{Size=UDim2.fromOffset(280,30),AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,48),Text=buyer.." jumpscared everyone!",TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(52,52,52),TextSize=14,Font=Enum.Font.ArialBold,ZIndex=100},gui)
  local n=current;task.delay(2,function() if n.Parent then n:Destroy() end end)
  return
 end
 local overlay=make("Frame",{Name="JumpscareOverlay",Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.fromRGB(28,13,13),BackgroundTransparency=.12,BorderSizePixel=0,ZIndex=100,Active=false},gui)
 current=overlay
 local face=make("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.47),Size=UDim2.fromScale(.2,.2),BackgroundColor3=Color3.fromRGB(212,165,38),BorderSizePixel=0,ZIndex=101},overlay)
 make("UIAspectRatioConstraint",{AspectRatio=1},face)
 make("UICorner",{CornerRadius=UDim.new(.16,0)},face)
 make("UIStroke",{Thickness=5,Color=Color3.fromRGB(95,42,17)},face)
 for _,x in ipairs({.13,.57}) do
  local eye=make("Frame",{Position=UDim2.fromScale(x,.2),Size=UDim2.fromScale(.30,.30),BackgroundColor3=Color3.fromRGB(25,19,20),BorderSizePixel=0,ZIndex=102},face)
  make("UICorner",{CornerRadius=UDim.new(.45,0)},eye)
  local pupil=make("Frame",{Position=UDim2.fromScale(.36,.2),Size=UDim2.fromScale(.25,.42),BackgroundColor3=Color3.fromRGB(240,74,34),BorderSizePixel=0,ZIndex=103},eye)
  make("UICorner",{CornerRadius=UDim.new(.4,0)},pupil)
 end
 local mouth=make("Frame",{Position=UDim2.fromScale(.17,.61),Size=UDim2.fromScale(.66,.27),BackgroundColor3=Color3.fromRGB(22,12,13),BorderSizePixel=0,ZIndex=102},face)
 make("UICorner",{CornerRadius=UDim.new(.2,0)},mouth)
 for i=0,4 do
  make("Frame",{Position=UDim2.fromScale(.05+i*.19,0),Size=UDim2.fromScale(.13,.38),BackgroundColor3=Color3.fromRGB(245,238,218),BorderSizePixel=0,ZIndex=103},mouth)
 end
 make("TextLabel",{AnchorPoint=Vector2.new(.5,1),Position=UDim2.fromScale(.5,.96),Size=UDim2.fromScale(.9,.12),Text=buyer.." jumpscared everyone!",TextColor3=Color3.new(1,1,1),BackgroundTransparency=1,TextScaled=true,Font=Enum.Font.ArialBold,ZIndex=104},overlay)
 Tween:Create(face,TweenInfo.new(.15,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Size=UDim2.fromScale(.78,.78)}):Play()
 sound:Stop();sound:Play()
 task.delay(1.45,function() if overlay.Parent then overlay:Destroy() end end)
end)
