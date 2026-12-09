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
local TROLL="rbxthumb://type=Asset&id=7120897394&w=420&h=420"
local button=make("TextButton",{Name="JumpscareBuy",Position=UDim2.new(0,9,.35,0),Size=UDim2.fromOffset(138,48),Text=" ",TextWrapped=true,Font=Enum.Font.ArialBold,TextSize=14,TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(157,41,28),BorderSizePixel=0},gui)
make("UICorner",{CornerRadius=UDim.new(0,12)},button)
make("UIStroke",{Color=Color3.fromRGB(255,122,85),Thickness=2},button)
make("ImageLabel",{Image=TROLL,BackgroundTransparency=1,Position=UDim2.fromOffset(6,5),Size=UDim2.fromOffset(38,38),ScaleType=Enum.ScaleType.Fit},button)
local title=make("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(47,0),Size=UDim2.new(1,-49,1,0),Text="Assuste todos!\n3 Robux",TextColor3=Color3.new(1,1,1),Font=Enum.Font.GothamBold,TextSize=12,TextWrapped=true},button)
local opt=make("TextButton",{Position=UDim2.new(0,9,.35,52),Size=UDim2.fromOffset(120,22),Text="Sustos: SIM",Font=Enum.Font.Arial,TextSize=12,TextColor3=Color3.fromRGB(50,50,50),BackgroundColor3=Color3.fromRGB(235,235,235),BorderSizePixel=0},gui)
local enabled=true
opt.Activated:Connect(function() enabled=not enabled;opt.Text=enabled and "Sustos: SIM" or "Sustos: NÃO" end)
local function update()
 local ready=config:GetAttribute("Ready")==true
 button.Active=ready
 button.AutoButtonColor=ready
 button.BackgroundColor3=ready and Color3.fromRGB(157,41,28) or Color3.fromRGB(95,95,95)
 title.Text=ready and "Assuste todos!\n3 Robux" or "Assuste todos!\nIndisponível"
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
local sound=make("Sound",{Name="ScareSound",SoundId="rbxasset://sounds/uuhhh.mp3",Volume=.65,PlaybackSpeed=.85},SoundService)
local current=nil
event.OnClientEvent:Connect(function(buyer)
 if type(buyer)~="string" then return end
 if current then current:Destroy() end
 if not enabled then
  current=make("TextLabel",{Size=UDim2.fromOffset(280,30),AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,48),Text=buyer.." assustou todo mundo!",TextColor3=Color3.new(1,1,1),BackgroundColor3=Color3.fromRGB(52,52,52),TextSize=14,Font=Enum.Font.ArialBold,ZIndex=100},gui)
  local n=current;task.delay(2,function() if n.Parent then n:Destroy() end end)
  return
 end
 local overlay=make("Frame",{Name="JumpscareOverlay",Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.fromRGB(28,13,13),BackgroundTransparency=.12,BorderSizePixel=0,ZIndex=100,Active=false},gui)
 current=overlay
 local face=make("ImageLabel",{Image=TROLL,BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.47),Size=UDim2.fromScale(.2,.2),ScaleType=Enum.ScaleType.Fit,ZIndex=101},overlay)
 make("TextLabel",{AnchorPoint=Vector2.new(.5,1),Position=UDim2.fromScale(.5,.96),Size=UDim2.fromScale(.9,.12),Text=buyer.." assustou todo mundo!",TextColor3=Color3.new(1,1,1),BackgroundTransparency=1,TextScaled=true,Font=Enum.Font.ArialBold,ZIndex=104},overlay)
 Tween:Create(face,TweenInfo.new(.15,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Size=UDim2.fromScale(.78,.78)}):Play()
 sound:Stop();sound:Play()
 task.delay(1.45,function() if overlay.Parent then overlay:Destroy() end end)
end)
