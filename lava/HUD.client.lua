local RS=game:GetService("ReplicatedStorage")
local Players=game:GetService("Players")
local state=RS:WaitForChild("RoundState")
local remote=RS:WaitForChild("VoteMap")
local gui=script.Parent
local player=Players.LocalPlayer
local panel=gui:WaitForChild("Panel")
local vote=gui:WaitForChild("VotePanel")
local names={"Cidade","Baía dos Piratas","Laboratório Vulcânico"}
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
local toggle=new("TextButton",{Name="VoteToggle",AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,45),Size=UDim2.fromOffset(142,25),Text="Abrir votação",TextSize=13,Font=Enum.Font.ArialBold,TextColor3=Color3.fromRGB(32,32,32),BackgroundColor3=Color3.fromRGB(239,239,239),BorderColor3=Color3.fromRGB(80,80,80),Visible=false},gui)
local coins=new("TextLabel",{Name="CoinBalance",AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-8,0,4),Size=UDim2.fromOffset(105,24),BackgroundColor3=Color3.fromRGB(249,222,111),BorderColor3=Color3.fromRGB(108,85,36),TextColor3=Color3.fromRGB(45,35,20),TextSize=13,Font=Enum.Font.ArialBold,Text="Moedas: 0"},gui)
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
 toggle.Text=expanded and "Fechar votação" or "Abrir votação"
end)
local reward=RS:WaitForChild("RewardEffect")
local TweenService=game:GetService("TweenService")
local victoryOverlay=nil
local function celebrate(amount,wins,height,seconds,balance,map,winnerCount,crownBonus)
 if victoryOverlay then victoryOverlay:Destroy() end
 amount=tonumber(amount) or 0;wins=tonumber(wins) or 0;height=tonumber(height) or 0;seconds=tonumber(seconds) or 60;balance=tonumber(balance) or amount
 local overlay=new("Frame",{Name="VictoryCelebration",Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.fromRGB(12,18,33),BackgroundTransparency=1,Active=false,ZIndex=70},gui)
 victoryOverlay=overlay
 TweenService:Create(overlay,TweenInfo.new(.22),{BackgroundTransparency=.43}):Play()
 local card=new("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.48),Size=UDim2.fromScale(.88,.84),BackgroundColor3=Color3.fromRGB(25,36,59),ZIndex=73},overlay)
 new("UISizeConstraint",{MaxSize=Vector2.new(470,330)},card)
 polish(card,20,Color3.fromRGB(255,218,94))
 new("UIGradient",{Color=ColorSequence.new(Color3.fromRGB(57,77,111),Color3.fromRGB(17,26,46)),Rotation=90},card)
 local scale=new("UIScale",{Scale=.72},card)
 TweenService:Create(scale,TweenInfo.new(.45,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
 local function txt(str,pos,sz,col,font)
  local l=new("TextLabel",{Text=str,Position=pos,Size=sz,BackgroundTransparency=1,TextColor3=col,TextScaled=true,TextWrapped=true,Font=font or Enum.Font.GothamBold,ZIndex=75},card)
  new("UIStroke",{Color=Color3.fromRGB(19,25,40),Thickness=2},l)
  return l
 end
 local trophy=txt("★  VITÓRIA  ★",UDim2.fromScale(.06,.04),UDim2.fromScale(.88,.21),Color3.fromRGB(255,219,83),Enum.Font.GothamBlack)
 txt((crownBonus or 0)>0 and "COROA DOURADA • +50 MOEDAS" or winnerCount and string.format("100 MOEDAS • %d SOBREVIVENTES",winnerCount) or "VOCÊ SOBREVIVEU!",UDim2.fromScale(.08,.25),UDim2.fromScale(.84,.12),white)
 local coin=new("ImageLabel",{Image="rbxthumb://type=Asset&id=1053639089&w=150&h=150",BackgroundTransparency=1,Position=UDim2.fromScale(.20,.40),Size=UDim2.fromScale(.16,.18),ScaleType=Enum.ScaleType.Fit,ZIndex=75},card)
 local counter=txt("+0 MOEDAS",UDim2.fromScale(.36,.39),UDim2.fromScale(.46,.20),Color3.fromRGB(255,225,104),Enum.Font.GothamBlack)
 local sound=new("Sound",{SoundId="rbxasset://sounds/victory.mp3",Volume=.5},overlay)
 sound:Play()
 local n=Instance.new("NumberValue");n.Parent=overlay;n.Value=0
 n.Changed:Connect(function(v) if counter.Parent then counter.Text="+"..math.floor(v+.5).." MOEDAS" end end)
 TweenService:Create(n,TweenInfo.new(.85,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Value=amount}):Play()
 local stats=txt(string.format("%d VITÓRIAS   •   %d STUDS   •   %ds",wins,height,seconds),UDim2.fromScale(.06,.63),UDim2.fromScale(.88,.11),white)
 local goal=150
 for _,g in ipairs({150,250,500,750}) do if balance<g then goal=g;break else goal=g end end
 local caption=balance<750 and string.format("%d / %d moedas • próxima meta",balance,goal) or string.format("%d moedas • todas as metas alcançadas",balance)
 txt(caption,UDim2.fromScale(.06,.77),UDim2.fromScale(.88,.08),Color3.fromRGB(215,229,250),Enum.Font.GothamMedium)
 local bar=new("Frame",{Position=UDim2.fromScale(.09,.89),Size=UDim2.fromScale(.82,.055),BackgroundColor3=Color3.fromRGB(13,20,36),ZIndex=74},card);polish(bar,9,Color3.fromRGB(92,116,149));bar.ClipsDescendants=true
 local fill=new("Frame",{Size=UDim2.fromScale(math.clamp((balance-amount)/goal,0,1),1),BackgroundColor3=Color3.fromRGB(255,200,58),BorderSizePixel=0,ZIndex=75},bar)
 new("UICorner",{CornerRadius=UDim.new(1,0)},fill)
 TweenService:Create(fill,TweenInfo.new(1.1,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Size=UDim2.fromScale(math.clamp(balance/goal,0,1),1)}):Play()
 local colors={Color3.fromRGB(255,210,65),Color3.fromRGB(255,92,76),Color3.fromRGB(83,193,255),Color3.fromRGB(89,241,137),Color3.fromRGB(194,123,255)}
 for i=1,72 do
  local x=math.random()
  local bit=new("Frame",{Size=UDim2.fromOffset(math.random(6,12),math.random(8,17)),Position=UDim2.fromScale(x,-.08-math.random()*.45),BackgroundColor3=colors[math.random(1,#colors)],BorderSizePixel=0,Rotation=math.random(0,360),ZIndex=72,Active=false},overlay)
  TweenService:Create(bit,TweenInfo.new(2.0+math.random()*1.6,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=UDim2.fromScale(math.clamp(x+(math.random()-.5)*.5,-.1,1.1),1.18),Rotation=bit.Rotation+math.random(-540,540)}):Play()
 end
 task.delay(4.5,function()
  if not overlay.Parent then return end
  TweenService:Create(scale,TweenInfo.new(.25,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Scale=.85}):Play()
  TweenService:Create(overlay,TweenInfo.new(.25),{BackgroundTransparency=1}):Play()
  task.wait(.28)
  if overlay.Parent then overlay:Destroy() end
  if victoryOverlay==overlay then victoryOverlay=nil end
 end)
end
reward.OnClientEvent:Connect(celebrate)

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
 local count=new("TextLabel",{BackgroundTransparency=1,Size=UDim2.new(1,-6,0,14),Position=UDim2.new(0,3,1,-16),Text="0 votos",Font=Enum.Font.Arial,TextSize=11,TextColor3=Color3.fromRGB(70,70,70),Active=false},card)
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
 local detail=state:GetAttribute("Detail") or "Conectando..."
 local timer=string.format("%d:%02d",math.floor(t/60),t%60)
 local phaseNames={Waiting="Aguardando",Intermission="Intervalo",Voting="Votação",["Get ready"]="Prepare-se",["SURVIVE!"]="SOBREVIVA!",["Round over"]="Fim da rodada",Loading="Carregando"}
 panel.Status.Text=(phaseNames[phase] or phase).."  •  "..timer
 panel.Detail.Text=detail
 panel.Detail.TextSize=10
 if phase~=previousPhase then
  expanded=phase=="Voting"
  previousPhase=phase
 end
 toggle.Visible=phase=="Voting"
 toggle.Text=expanded and "Fechar votação" or "Abrir votação"
 vote.Visible=phase=="Voting" and expanded
 local stats=player:FindFirstChild("leaderstats")
 local balance=stats and stats:FindFirstChild("Moedas")
 coins.Text=tostring(balance and balance.Value or 0)
 local chosen=player:GetAttribute("MapVote")
 for i=1,3 do
  local c=cards[i]
  c.count.Text=tostring(state:GetAttribute("Votes"..i) or 0).." votos"..(chosen==i and " | Escolhido" or "")
  c.button.BackgroundColor3=chosen==i and Color3.fromRGB(165,224,125) or Color3.fromRGB(239,239,239)
  c.button.BorderColor3=chosen==i and accents[i] or Color3.fromRGB(80,80,80)
 end
end
state.AttributeChanged:Connect(update)
player:GetAttributeChangedSignal("MapVote"):Connect(update)
-- Shop uses original Steal Egg Kit visual templates, with the existing LavaShop backend.
local market=game:GetService("MarketplaceService")
local UIS=game:GetService("UserInputService")
local RunService=game:GetService("RunService")
local shopRemote=RS:WaitForChild("LavaShop")
local config=RS:WaitForChild("JumpscareConfig")
local gold=Color3.fromRGB(255,204,72)
local green=Color3.fromRGB(49,201,126)
local muted=Color3.fromRGB(167,181,205)
local cardColor=Color3.fromRGB(37,72,110)
local templates=RS:FindFirstChild("ShopTemplates")
local function cloneTemplate(name,parent)
 local src=templates and templates:FindFirstChild(name)
 if not src then return nil end
 local copy=src:Clone()
 copy.Visible=true
 copy.Parent=parent
 return copy
end
local function layer(obj,z)
 if obj:IsA("GuiObject") then obj.ZIndex=z end
 for _,child in ipairs(obj:GetDescendants()) do
  if child:IsA("GuiObject") then child.ZIndex=z+1 end
 end
end
local function outlineText(obj)
 obj.TextColor3=Color3.new(1,1,1)
 local stroke=obj:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke",obj)
 stroke.Color=Color3.fromRGB(27,34,57);stroke.Thickness=2
end
local function label(parent,txt,size,pos,sz,color,font)
 return new("TextLabel",{Text=txt,TextSize=size,Position=pos,Size=sz,TextColor3=color or white,Font=font or Enum.Font.Gotham,BackgroundTransparency=1,TextWrapped=true},parent)
end
local openShop=new("TextButton",{Text="LOJA",Font=Enum.Font.GothamBlack,TextSize=19,TextColor3=white,BackgroundColor3=Color3.fromRGB(35,174,81),Size=UDim2.fromOffset(112,42),Position=UDim2.new(1,-120,0,44)},gui)
polish(openShop,12,Color3.fromRGB(24,82,44));outlineText(openShop)
new("UIGradient",{Color=ColorSequence.new(Color3.fromRGB(132,255,148),Color3.fromRGB(15,164,72)),Rotation=90},openShop)
local shade=new("TextButton",{Name="ShopOverlay",Text="",AutoButtonColor=false,Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.fromRGB(10,13,22),BackgroundTransparency=.23,Visible=false,ZIndex=30},gui)
-- Inventory-style storefront: clear catalog tiles, dedicated item detail, explicit purchase.
local window=new("Frame",{Name="ShopWindow",BackgroundColor3=Color3.fromRGB(22,26,34),AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(.96,.94),ZIndex=31,Active=true,ClipsDescendants=true},shade)
polish(window,10,Color3.fromRGB(110,120,140))
new("UISizeConstraint",{MaxSize=Vector2.new(1100,750)},window)
local head=label(window,"LOJA",25,UDim2.fromOffset(15,8),UDim2.new(1,-70,0,32),white,Enum.Font.GothamBlack);head.TextXAlignment=Enum.TextXAlignment.Left;head.ZIndex=33
local close=new("TextButton",{Text="×",Font=Enum.Font.GothamBold,TextSize=25,TextColor3=white,BackgroundColor3=Color3.fromRGB(130,49,48),Position=UDim2.new(1,-44,0,7),Size=UDim2.fromOffset(37,35),ZIndex=40},window);polish(close,6,dark)
local balance=label(window,"",14,UDim2.new(1,-223,0,10),UDim2.fromOffset(170,30),gold,Enum.Font.GothamBold);balance.TextXAlignment=Enum.TextXAlignment.Right;balance.ZIndex=35
local function fitShopHeader()
 local w=window.AbsoluteSize.X
 head.Size=UDim2.new(.53,-15,0,32);head.TextScaled=true
 balance.Position=UDim2.new(.53,0,0,10);balance.Size=UDim2.new(.47,-49,0,30);balance.TextScaled=true
end
new("UITextSizeConstraint",{MinTextSize=11,MaxTextSize=25},head)
new("UITextSizeConstraint",{MinTextSize=10,MaxTextSize=14},balance)
window:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitShopHeader)
fitShopHeader()
local tabs={}
for i,name in ipairs({"MOEDAS","ROBUX","EFEITOS"}) do
 local b=new("TextButton",{Text=name,Font=Enum.Font.GothamBold,TextScaled=true,TextColor3=white,BackgroundColor3=Color3.fromRGB(55,61,72),Position=UDim2.new((i-1)/3,12,0,50),Size=UDim2.new(1/3,-24,0,34),ZIndex=33},window)
 polish(b,5,Color3.fromRGB(72,78,90));new("UITextSizeConstraint",{MinTextSize=10,MaxTextSize=16},b);tabs[i]=b
end
local list=new("ScrollingFrame",{Name="Catalog",Position=UDim2.fromOffset(12,94),Size=UDim2.new(1,-24,1,-125),BackgroundColor3=Color3.fromRGB(15,18,25),BorderSizePixel=0,ScrollBarThickness=5,ScrollBarImageColor3=muted,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ZIndex=32},window)
new("UIPadding",{PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8),PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,8)},list)
local grid=new("UIGridLayout",{CellPadding=UDim2.fromOffset(10,10),CellSize=UDim2.fromOffset(140,170),SortOrder=Enum.SortOrder.LayoutOrder},list)
local function resizeCards()
 local w=list.AbsoluteSize.X-22
 local columns=math.clamp(math.floor((w+10)/154),2,5)
 local width=math.max(90,math.floor((w-(columns-1)*10)/columns))
 grid.CellSize=UDim2.fromOffset(width,math.floor(width*1.14))
end
list:GetPropertyChangedSignal("AbsoluteSize"):Connect(resizeCards)
resizeCards()
local notice=label(window,"",12,UDim2.new(0,12,1,-28),UDim2.new(1,-24,0,25),muted,Enum.Font.GothamMedium);notice.ZIndex=49
local catalog={
 {"Red","Rastro vermelho",150,Color3.fromRGB(255,69,76)},
 {"Blue","Rastro azul",150,Color3.fromRGB(60,151,255)},
 {"Green","Rastro verde",150,Color3.fromRGB(62,223,119)},
 {"Yellow","Rastro amarelo",150,Color3.fromRGB(255,214,65)},
 {"Purple","Rastro roxo",250,Color3.fromRGB(182,94,255)},
 {"Rainbow","Rastro arco-íris",500,Color3.fromRGB(255,123,176)},
 {"Slapper","Mão de tapa",750,Color3.fromRGB(255,184,91),"rbxthumb://type=Asset&id=130073515387561&w=150&h=150"},
 {"Jetpack","Mochila a jato",5,Color3.fromRGB(90,174,255),"rbxthumb://type=Asset&id=3127909729&w=150&h=150","Rental"},
 {"Jetpack","Mochila a jato",80,Color3.fromRGB(90,174,255),"rbxthumb://type=Asset&id=3127909729&w=150&h=150","Pass"},
 {"Carpet","Tapete mágico",10,Color3.fromRGB(187,103,255),"rbxthumb://type=Asset&id=6830417572&w=150&h=150","Rental"},
 {"Carpet","Tapete mágico",110,Color3.fromRGB(187,103,255),"rbxthumb://type=Asset&id=6830417572&w=150&h=150","Pass"}
}
local jumpEffects={
 {id="Confetti",name="Confete",rarity="Comum",odds="30%",color=Color3.fromRGB(255,211,65),glyph="✦"},
 {id="Smoke",name="Fumaça",rarity="Comum",odds="25%",color=Color3.fromRGB(190,205,225),glyph="☁"},
 {id="Sparks",name="Faíscas",rarity="Incomum",odds="18%",color=Color3.fromRGB(255,153,45),glyph="✧"},
 {id="Explosion",name="Explosão",rarity="Raro",odds="12%",color=Color3.fromRGB(255,90,35),glyph="✹"},
 {id="Laser",name="Laser",rarity="Raro",odds="8%",color=Color3.fromRGB(40,220,255),glyph="≋"},
 {id="Lightning",name="Relâmpago",rarity="Épico",odds="5%",color=Color3.fromRGB(150,120,255),glyph="ϟ"},
 {id="Galaxy",name="Galáxia",rarity="Lendário",odds="1.5%",color=Color3.fromRGB(190,65,255),glyph="✺"},
 {id="Solar",name="Solar",rarity="Mítico",odds="0.5%",color=Color3.fromRGB(255,220,90),glyph="☀"},
 {id="Champion",name="Campeão",rarity="Exclusivo",odds="Parkour do lobby",color=Color3.fromRGB(255,218,65),glyph="★"}
}
local jumpById={}
for _,item in ipairs(jumpEffects) do jumpById[item.id]=item end
local boxBusy=false
local boxRequest=0
local jumpButtons={}
local boxButton=nil
local boxPrice=nil
local function currentCoins()
 local stats=player:FindFirstChild("leaderstats");local v=stats and stats:FindFirstChild("Moedas");return v and v.Value or 0
end
local function styleFXLabel(parent,txt,size,pos,sz,col,z)
 local obj=label(parent,txt,size,pos,sz,col,Enum.Font.GothamBlack);obj.ZIndex=z or 35;outlineText(obj);obj.TextColor3=col or white;return obj
end
local function fxButton(card,name)
 local b=cloneTemplate("CoinButton",card)
 local text
 if b then
  b.AnchorPoint=Vector2.zero;b.Position=UDim2.new(0,16,1,-56);b.Size=UDim2.new(1,-32,0,42);layer(b,36)
  for _,child in ipairs(b:GetChildren()) do if child:IsA("UIAspectRatioConstraint") or child:IsA("UISizeConstraint") then child:Destroy() end end
  text=b:FindFirstChild("Price")
  if text then text.AnchorPoint=Vector2.zero;text.Position=UDim2.fromOffset(4,0);text.Size=UDim2.new(1,-8,1,0);text.TextScaled=true end
 end
 if not b or not text then
  if b then b:Destroy() end
  b=new("TextButton",{Text=name,Font=Enum.Font.GothamBlack,TextSize=16,TextColor3=white,BackgroundColor3=green,Position=UDim2.new(0,16,1,-56),Size=UDim2.new(1,-32,0,42),ZIndex=36},card);polish(b,10,dark);outlineText(b);text=b
 end
 text.Text=name
 return b,text
end
local function fxCard(order,color)
 local card=cloneTemplate("Gear",list)
 if not card then card=new("Frame",{BackgroundColor3=cardColor},list);polish(card,12,color) end
 card.LayoutOrder=order;card.AnchorPoint=Vector2.zero;card.AutomaticSize=Enum.AutomaticSize.None;card.Active=false;layer(card,33)
 for _,child in ipairs(card:GetChildren()) do if child:IsA("GuiObject") or child:IsA("UIAspectRatioConstraint") or child:IsA("UISizeConstraint") then child:Destroy() end end
 new("UIStroke",{Color=color,Thickness=2.5},card)
 return card
end
local function buildJumpTab()
 local c=fxCard(0,Color3.fromRGB(255,203,70))
 styleFXLabel(c,"◆",62,UDim2.fromOffset(14,9),UDim2.fromOffset(96,103),gold)
 local t=styleFXLabel(c,"CAIXA DE EFEITOS DE PULO",22,UDim2.fromOffset(115,10),UDim2.new(1,-128,0,36),white);t.TextScaled=true
 local d=styleFXLabel(c,"8 efeitos cosméticos\nDuplicatas guardadas • Chances abaixo",13,UDim2.fromOffset(115,47),UDim2.new(1,-128,0,68),white);d.TextScaled=true
 boxButton,boxPrice=fxButton(c,"ABRIR • 500 MOEDAS")
 boxButton.Activated:Connect(function()
  if boxBusy or currentCoins()<500 then return end
  boxBusy=true;boxRequest+=1;local id=boxRequest
  boxPrice.Text="ABRINDO..."
  shopRemote:FireServer("openJumpBox")
  task.delay(20,function() if boxRequest==id and boxBusy then boxBusy=false;if boxPrice and boxPrice.Parent then boxPrice.Text="VER INVENTÁRIO" end end end)
 end)
 for i,item in ipairs(jumpEffects) do
  local card=fxCard(i,item.color)
  styleFXLabel(card,item.glyph,54,UDim2.fromOffset(14,12),UDim2.fromOffset(96,100),item.color)
  local title=styleFXLabel(card,item.name,24,UDim2.fromOffset(115,8),UDim2.new(1,-130,0,38),white);title.TextScaled=true
  local desc=styleFXLabel(card,item.rarity.." • "..item.odds,15,UDim2.fromOffset(115,49),UDim2.new(1,-130,0,32),item.color);desc.TextScaled=true
  local count=styleFXLabel(card,"Quantidade: 0",14,UDim2.fromOffset(115,82),UDim2.new(1,-130,0,29),white)
  local b,t=fxButton(card,"BLOQUEADO")
  jumpButtons[item.id]={button=b,text=t,count=count}
  b.Activated:Connect(function() if (player:GetAttribute("JumpCount_"..item.id) or 0)>0 then shopRemote:FireServer("equipJump",item.id) end end)
 end
end
local function refreshJumpTab()
 if boxPrice and boxPrice.Parent then boxPrice.Text=boxBusy and "ABRINDO..." or currentCoins()>=500 and "ABRIR • 500 MOEDAS" or "500 MOEDAS • SALDO INSUFICIENTE" end
 if boxButton and boxButton.Parent then boxButton.Active=not boxBusy and currentCoins()>=500 end
 for id,v in pairs(jumpButtons) do
  if v.button.Parent then
   local count=player:GetAttribute("JumpCount_"..id) or 0
   v.count.Text="Quantidade: "..count
   v.text.Text=count>0 and (player:GetAttribute("EquippedJump")==id and "DESEQUIPAR" or "EQUIPAR") or id=="Champion" and "COMPLETE O PARKOUR" or "BLOQUEADO"
   v.button.Active=count>0
   if v.button:IsA("ImageButton") then v.button.ImageTransparency=count>0 and 0 or .4 end
  end
 end
end
local reveal=nil
local function revealBox(id)
 local item=jumpById[id];if not item then boxBusy=false;return end
 if reveal then reveal:Destroy() end
 local overlay=new("Frame",{Name="JumpBoxReveal",BackgroundColor3=Color3.fromRGB(12,16,32),BackgroundTransparency=.12,Size=UDim2.fromScale(1,1),ZIndex=80,Active=true},gui)
 reveal=overlay
 local panel=new("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromScale(.9,.82),BackgroundColor3=Color3.fromRGB(36,48,77),ZIndex=81},overlay)
 new("UISizeConstraint",{MaxSize=Vector2.new(510,360)},panel);polish(panel,18,gold)
 local title=styleFXLabel(panel,"CAIXA DE EFEITOS DE PULO",24,UDim2.fromScale(.05,.03),UDim2.fromScale(.9,.13),gold,82);title.TextScaled=true
 local status=styleFXLabel(panel,"Abrindo...",15,UDim2.fromScale(.06,.18),UDim2.fromScale(.88,.10),white,82)
 local wheel=new("Frame",{Position=UDim2.fromScale(.08,.32),Size=UDim2.fromScale(.84,.30),BackgroundColor3=Color3.fromRGB(19,25,44),ClipsDescendants=true,ZIndex=82},panel);polish(wheel,10,gold)
 local strip=new("Frame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,ZIndex=83},wheel)
 local tiles={}
 -- Display a catalog carousel, then land on the actual server-selected item.
 -- No additional random rolls, no simulated near-miss prizes.
 for i=1,8 do
  local e=jumpEffects[i]
  local tile=styleFXLabel(strip,e.glyph.."  "..e.name,21,UDim2.fromScale(i-1,0),UDim2.fromScale(1,1),e.color,84);tile.TextScaled=true;tiles[i]=tile
 end
 local idx=table.find(jumpEffects,item)
 TweenService:Create(strip,TweenInfo.new(1.0,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=UDim2.fromScale(-(idx-1),0)}):Play()
 task.delay(1.05,function()
  if not overlay.Parent then return end
  status.Text="DESBLOQUEADO • "..string.upper(item.rarity);status.TextColor3=item.color
  title.Text=item.name.."!"
  local d=styleFXLabel(panel,"Adicionado ao inventário • "..item.odds.." de chance",15,UDim2.fromScale(.06,.65),UDim2.fromScale(.88,.11),white,82);d.TextScaled=true
  local done=new("TextButton",{Text="CONTINUAR",Font=Enum.Font.GothamBlack,TextColor3=white,TextScaled=true,BackgroundColor3=green,Position=UDim2.fromScale(.17,.79),Size=UDim2.fromScale(.66,.15),ZIndex=84},panel);polish(done,10,dark);outlineText(done)
  done.Activated:Connect(function() overlay:Destroy();reveal=nil;boxBusy=false;refreshJumpTab() end)
 end)
end
local function powerToast(key)
 local info={Speed="SPEED BOOST • 9s",Jump="SUPER JUMP • 9s",Shockwave="SHOCKWAVE • PUSH!"}
 local toast=new("TextLabel",{Text=info[key] or key,Font=Enum.Font.GothamBlack,TextScaled=true,TextColor3=white,BackgroundColor3=Color3.fromRGB(37,64,95),AnchorPoint=Vector2.new(.5,0),Position=UDim2.fromScale(.5,.18),Size=UDim2.fromScale(.48,.07),ZIndex=45},gui)
 new("UISizeConstraint",{MaxSize=Vector2.new(340,44)},toast);polish(toast,10,gold);outlineText(toast)
 task.delay(2.5,function() if toast.Parent then toast:Destroy() end end)
end

local tab=1
local selected=nil
local tiles={}
local detail=new("Frame",{Name="ItemDetail",BackgroundColor3=Color3.fromRGB(24,28,38),Position=UDim2.fromOffset(10,92),Size=UDim2.new(1,-20,1,-121),ZIndex=43,Visible=false,Active=true,ClipsDescendants=true},window)
polish(detail,8,Color3.fromRGB(100,112,133))
local back=new("TextButton",{Text="‹ VOLTAR",Font=Enum.Font.GothamBold,TextSize=14,TextColor3=white,BackgroundColor3=Color3.fromRGB(53,60,74),Size=UDim2.fromOffset(104,32),Position=UDim2.fromOffset(9,8),ZIndex=48},detail);polish(back,6,dark)
local preview=new("Frame",{Name="LargePreview",BackgroundColor3=Color3.fromRGB(14,18,26),Position=UDim2.fromOffset(12,48),Size=UDim2.new(.49,-20,1,-60),ZIndex=44,ClipsDescendants=true},detail);polish(preview,8,muted)
local infoPanel=new("Frame",{BackgroundTransparency=1,Position=UDim2.new(.49,0,0,49),Size=UDim2.new(.51,-12,1,-60),ZIndex=45},detail)
local title=label(infoPanel,"",23,UDim2.fromScale(0,0),UDim2.fromScale(1,.20),white,Enum.Font.GothamBlack);title.TextScaled=true;title.ZIndex=46;new("UITextSizeConstraint",{MinTextSize=13,MaxTextSize=28},title)
local desc=label(infoPanel,"",15,UDim2.fromScale(.03,.22),UDim2.fromScale(.94,.36),muted,Enum.Font.Gotham);desc.TextScaled=true;desc.ZIndex=46;new("UITextSizeConstraint",{MinTextSize=11,MaxTextSize=19},desc)
local statusText=label(infoPanel,"",14,UDim2.fromScale(.03,.60),UDim2.fromScale(.94,.15),gold,Enum.Font.GothamBold);statusText.TextScaled=true;statusText.ZIndex=46;new("UITextSizeConstraint",{MinTextSize=10,MaxTextSize=18},statusText)
local purchase=new("TextButton",{Text="",Font=Enum.Font.GothamBlack,TextScaled=true,TextWrapped=true,TextColor3=white,BackgroundColor3=green,Position=UDim2.fromScale(.05,.78),Size=UDim2.fromScale(.90,.20),ZIndex=47},infoPanel);polish(purchase,7,dark);new("UITextSizeConstraint",{MinTextSize=11,MaxTextSize=23},purchase)
local function resizeDetail()
 local portrait=detail.AbsoluteSize.X<460 and detail.AbsoluteSize.Y>340
 if portrait then
  preview.Position=UDim2.new(.08,0,0,47);preview.Size=UDim2.new(.84,0,.45,-42)
  infoPanel.Position=UDim2.fromScale(.05,.46);infoPanel.Size=UDim2.fromScale(.90,.52)
 else
  preview.Position=UDim2.fromOffset(12,48);preview.Size=UDim2.new(.49,-20,1,-60)
  infoPanel.Position=UDim2.new(.49,0,0,48);infoPanel.Size=UDim2.new(.51,-12,1,-60)
 end
end
detail:GetPropertyChangedSignal("AbsoluteSize"):Connect(resizeDetail)
local function clearPreview(parent)
 for _,o in ipairs(parent:GetChildren()) do if o:IsA("GuiObject") then o:Destroy() end end
end
local function visual(parent,item,z)
 local accent=item.color
 if item.image then
  new("ImageLabel",{Image=item.image,Size=UDim2.fromScale(.90,.90),Position=UDim2.fromScale(.05,.05),ScaleType=Enum.ScaleType.Fit,BackgroundTransparency=1,ZIndex=z},parent)
 elseif item.type=="gear" then
  -- Preserve the actual trail icon from the imported Creator Store-style template.
  local temp=cloneTemplate(item.key,parent)
  local icon=temp and temp:FindFirstChild("Icon",true)
  if icon and icon:IsA("ImageLabel") then
   icon.Parent=parent;icon.AnchorPoint=Vector2.zero;icon.Position=UDim2.fromScale(.05,.05);icon.Size=UDim2.fromScale(.9,.9);icon.ScaleType=Enum.ScaleType.Fit;icon.BackgroundTransparency=1;layer(icon,z)
  else
   for i=1,6 do
    local stripe=new("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.46+i*.035,.25+i*.08),Size=UDim2.fromScale(.58,.085),Rotation=-28,BackgroundColor3=item.key=="Rainbow" and Color3.fromHSV(i/6,.8,1) or accent,BackgroundTransparency=(i-1)*.09,BorderSizePixel=0,ZIndex=z},parent);new("UICorner",{CornerRadius=UDim.new(1,0)},stripe)
   end
  end
  if temp then temp:Destroy() end
 else
  for i=1,5 do
   local a=i*math.pi*2/5
   local dot=new("Frame",{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5+math.cos(a)*.32,.5+math.sin(a)*.32),Size=UDim2.fromScale(.08,.08),BackgroundColor3=accent,BorderSizePixel=0,ZIndex=z},parent);new("UICorner",{CornerRadius=UDim.new(1,0)},dot)
  end
  local glyph=label(parent,item.glyph or "◆",50,UDim2.fromScale(.12,.1),UDim2.fromScale(.76,.80),accent,Enum.Font.GothamBlack);glyph.TextColor3=accent;glyph.TextScaled=true;glyph.ZIndex=z+1
 end
end
local function gearEntry(raw)
 local key,name,price,accent,image,kind=table.unpack(raw)
 local description=key=="Slapper" and "Empurre adversários próximos. Recarga de 3 segundos." or key=="Jetpack" and "Voe usando os controles de subir e descer." or key=="Carpet" and "Atravesse o cenário voando em um tapete mágico." or "Deixe um rastro colorido enquanto se move. Apenas visual."
 if kind then description=description.." "..(kind=="Rental" and "Válido por uma rodada." or "Desbloqueio permanente.") end
 return {type="gear",key=key,name=name,price=price,color=accent,image=image,kind=kind,description=description}
end
local function itemState(item)
 if item.type=="box" then return boxBusy and "ABRINDO..." or "ABRIR • 500 MOEDAS",not boxBusy and currentCoins()>=500,"8 efeitos • chances exibidas na categoria" end
 if item.type=="fx" then
  local n=player:GetAttribute("JumpCount_"..item.key) or 0
  return n>0 and (player:GetAttribute("EquippedJump")==item.key and "DESEQUIPAR" or "EQUIPAR") or "BLOQUEADO",n>0,"Quantidade: "..n.." • "..item.rarity
 end
 local key=item.key
 if item.kind=="Rental" then local ready=config:GetAttribute("RentalReady_"..key)==true;return ready and ("ALUGAR • "..item.price.." ROBUX") or "INDISPONÍVEL",ready,"Uma rodada" end
 if item.kind=="Pass" then local owned=player:GetAttribute("Pass_"..key)==true;local ready=shopRemote:GetAttribute("PassReady_"..key)==true;return owned and "ADQUIRIDO" or ready and ("COMPRAR • "..item.price.." ROBUX") or "INDISPONÍVEL",not owned and ready,"Permanente" end
 local owned=player:GetAttribute("Own_"..key)
 if owned then return key=="Slapper" and "ADQUIRIDO" or player:GetAttribute("EquippedTrail")==key and "DESEQUIPAR" or "EQUIPAR",key~="Slapper","No inventário" end
 return "COMPRAR • "..item.price.." MOEDAS",currentCoins()>=item.price,"Preço: "..item.price.." moedas"
end
local function tileCaption(item)
 if item.type=="box" then return "500 moedas" end
 if item.type=="fx" then return item.rarity.." • "..item.odds end
 if item.kind=="Pass" and player:GetAttribute("Pass_"..item.key) then return "Adquirido" end
 if not item.kind and player:GetAttribute("Own_"..item.key) then return "Adquirido" end
 return tostring(item.price)..(item.kind and " Robux" or " moedas")..(item.kind=="Rental" and " / rodada" or item.kind=="Pass" and " • fixo" or "")
end
local function refreshShop()
 balance.Text=tostring(currentCoins()).." MOEDAS"
 for _,tile in ipairs(tiles) do if tile.caption.Parent then tile.caption.Text=tileCaption(tile.item) end end
 if selected and detail.Visible then
  local text,enabled,extra=itemState(selected)
  purchase.Text=text;purchase.Active=enabled;purchase.AutoButtonColor=enabled;purchase.BackgroundColor3=enabled and green or Color3.fromRGB(71,77,88);statusText.Text=extra
 end
end
local function choose(item)
 selected=item;detail.Visible=true;list.Visible=false
 clearPreview(preview);visual(preview,item,46)
 title.Text=item.name;desc.Text=item.description
 refreshShop();resizeDetail()
end
local function closeDetail()
 selected=nil;detail.Visible=false;list.Visible=true;clearPreview(preview)
end
back.Activated:Connect(closeDetail)
purchase.Activated:Connect(function()
 if not selected then return end
 local item=selected;local _,enabled=itemState(item);if not enabled then return end
 if item.type=="box" then
  boxBusy=true;boxRequest+=1;local id=boxRequest
  shopRemote:FireServer("openJumpBox");refreshShop()
  task.delay(20,function() if boxBusy and boxRequest==id then boxBusy=false;refreshShop() end end)
 elseif item.type=="fx" then shopRemote:FireServer("equipJump",item.key)
 elseif item.kind=="Rental" then local id=config:GetAttribute("RentalId_"..item.key);if id and id>0 then market:PromptProductPurchase(player,id) end
 elseif item.kind=="Pass" then local id=shopRemote:GetAttribute("PassId_"..item.key);if id and id>0 then market:PromptGamePassPurchase(player,id) end
 else shopRemote:FireServer(player:GetAttribute("Own_"..item.key) and "equip" or "buy",item.key) end
end)
local function addTile(item,i)
 local tile=new("TextButton",{Name="CatalogItem",Text="",LayoutOrder=i,AutoButtonColor=true,BackgroundColor3=Color3.fromRGB(35,40,51),ZIndex=34,ClipsDescendants=true},list);polish(tile,6,item.color)
 local art=new("Frame",{BackgroundColor3=Color3.fromRGB(18,22,30),Position=UDim2.fromScale(.045,.045),Size=UDim2.fromScale(.91,.68),ZIndex=35,ClipsDescendants=true},tile);polish(art,4,item.color);visual(art,item,36)
 local name=label(tile,item.name,14,UDim2.fromScale(.04,.73),UDim2.fromScale(.92,.13),white,Enum.Font.GothamBold);name.TextScaled=true;name.ZIndex=37;new("UITextSizeConstraint",{MinTextSize=10,MaxTextSize=16},name)
 local price=label(tile,tileCaption(item),12,UDim2.fromScale(.04,.87),UDim2.fromScale(.92,.10),item.color,Enum.Font.GothamBold);price.TextScaled=true;price.TextColor3=item.color;price.ZIndex=37;new("UITextSizeConstraint",{MinTextSize=10,MaxTextSize=15},price)
 tile.Activated:Connect(function() choose(item) end)
 table.insert(tiles,{item=item,caption=price})
end
local function showTab(which)
 tab=which;closeDetail()
 head.Text=which==1 and "LOJA • MOEDAS" or which==2 and "LOJA • ROBUX" or "LOJA • EFEITOS"
 for i,b in ipairs(tabs) do b.BackgroundColor3=i==which and Color3.fromRGB(75,113,159) or Color3.fromRGB(55,61,72) end
 for _,child in ipairs(list:GetChildren()) do if child:IsA("GuiObject") then child:Destroy() end end
 tiles={}
 if which==3 then
  addTile({type="box",name="Caixa de efeitos",glyph="◆",color=gold,description="Abra uma caixa por 500 moedas. Receba um dos oito efeitos de pulo. As chances individuais estão nos cartões abaixo; duplicatas ficam no inventário."},0)
  for i,e in ipairs(jumpEffects) do addTile({type="fx",key=e.id,name=e.name,glyph=e.glyph,color=e.color,rarity=e.rarity,odds=e.odds,description=e.id=="Champion" and "Complete o parkour do lobby para desbloquear este efeito exclusivo." or "Efeito visual ao pular. Raridade: "..e.rarity..". Chance na caixa: "..e.odds.."."},i) end
 else
  for i,raw in ipairs(catalog) do if (which==1 and not raw[6]) or (which==2 and raw[6]) then addTile(gearEntry(raw),i) end end
 end
 list.CanvasPosition=Vector2.zero;refreshShop();resizeCards()
end
for i,b in ipairs(tabs) do b.Activated:Connect(function() showTab(i) end) end
openShop.Activated:Connect(function() shade.Visible=not shade.Visible;if not shade.Visible then closeDetail() end;refreshShop() end)
close.Activated:Connect(function() shade.Visible=false;closeDetail() end)

-- Fixed-pixel, short range world labels; never show billboard text through geometry.
local function limitWorldLabel(obj)
 if obj:IsA("BillboardGui") then
  local w=math.clamp(obj.Size.X.Offset>0 and obj.Size.X.Offset or 120,60,180)
  local h=math.clamp(obj.Size.Y.Offset>0 and obj.Size.Y.Offset or 30,20,48)
  obj.Size=UDim2.fromOffset(w,h)
  obj.MaxDistance=math.min(obj.MaxDistance>0 and obj.MaxDistance or 26,26)
  obj.AlwaysOnTop=false
  for _,label in ipairs(obj:GetDescendants()) do if label:IsA("TextLabel") then label.TextScaled=false;label.TextSize=math.min(label.TextSize,14) end end
 end
end
for _,obj in ipairs(workspace:GetDescendants()) do if obj:IsA("BillboardGui") then limitWorldLabel(obj) end end
workspace.DescendantAdded:Connect(function(obj) if obj:IsA("BillboardGui") then task.defer(limitWorldLabel,obj) elseif obj:IsA("TextLabel") and obj.Parent and obj.Parent:IsA("BillboardGui") then task.defer(limitWorldLabel,obj.Parent) end end)
local powerInfo={Speed={name="VELOCIDADE",color=Color3.fromRGB(85,245,108)},Jump={name="SUPERPULO",color=Color3.fromRGB(65,185,255)},Shockwave={name="ONDA DE CHOQUE",color=Color3.fromRGB(255,155,45)}}
local powerButton=new("TextButton",{Name="HeldPower",Text="",Font=Enum.Font.GothamBlack,TextScaled=true,TextWrapped=true,TextColor3=white,BackgroundColor3=dark,AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,1,-104),Size=UDim2.fromOffset(154,48),Visible=false,ZIndex=21},gui)
polish(powerButton,10,gold);outlineText(powerButton);new("UITextSizeConstraint",{MinTextSize=10,MaxTextSize=15},powerButton)
local crownBadge=new("TextLabel",{Name="CrownHolder",Text="COROA • +50",TextSize=12,Font=Enum.Font.GothamBold,TextColor3=gold,BackgroundColor3=dark,AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,-8,0,92),Size=UDim2.fromOffset(111,25),Visible=false,ZIndex=20},gui)
polish(crownBadge,8,gold)
local function refreshPower()
 local info=powerInfo[player:GetAttribute("HeldPower")]
 local active=player:GetAttribute("RoundActive")==true
 powerButton.Visible=active and info~=nil and not shade.Visible
 if info then powerButton.Text=info.name.."\nUSAR (Q)";powerButton.BackgroundColor3=info.color:Lerp(dark,.65) end
 crownBadge.Visible=active and player:GetAttribute("HasCrown")==true and not shade.Visible
end
local function activatePower()
 if powerButton.Visible and player:GetAttribute("HeldPower")~="" then shopRemote:FireServer("usePower") end
end
powerButton.Activated:Connect(activatePower)
UIS.InputBegan:Connect(function(input,processed) if not processed and input.KeyCode==Enum.KeyCode.Q then activatePower() end end)
player:GetAttributeChangedSignal("HeldPower"):Connect(refreshPower)
player:GetAttributeChangedSignal("RoundActive"):Connect(refreshPower)
player:GetAttributeChangedSignal("HasCrown"):Connect(refreshPower)
local displayMessages={["Not enough coins"]="Moedas insuficientes",["Progress not loaded"]="Progresso ainda não carregado",["Try again"]="Tente novamente",["Save failed; try again"]="Falha ao salvar; tente novamente",["Please try again in a moment"]="Tente novamente em instantes",["Effect not owned"]="Você não possui esse efeito",["Jump effect updated"]="Efeito de pulo atualizado",["Buy this item first"]="Compre este item primeiro",["Owned - available next round"]="Adquirido — disponível na próxima rodada",["Trail updated"]="Rastro atualizado",["Champion unlocked!"]="Campeão desbloqueado!",["Challenge complete!"]="Desafio concluído!",["Rental added for next round"]="Aluguel adicionado para a próxima rodada",["Done"]="Concluído",["No rental"]="Sem aluguel",["Punch block"]="Bloco de soco",["Moving weight"]="Peso móvel",["Moving block"]="Bloco móvel",["Slapper"]="Mão de tapa",["Shockwave"]="Onda de choque"}
local function translateMessage(value)
 local str=tostring(value or "")
 return displayMessages[str] or (str:sub(1,6)=="Shop: " and ("Loja: "..(displayMessages[str:sub(7)] or str:sub(7)))) or str
end
local matchToast=nil
local function matchNotice(title,detail,color,duration)
 if matchToast then matchToast:Destroy() end
 local frame=new("Frame",{Name="MatchFeedback",AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,53),Size=UDim2.new(.78,0,0,57),BackgroundColor3=Color3.fromRGB(27,34,49),ZIndex=26},gui)
 matchToast=frame
 new("UISizeConstraint",{MaxSize=Vector2.new(355,57)},frame);polish(frame,10,color)
 local t=label(frame,title,15,UDim2.fromOffset(6,3),UDim2.new(1,-12,0,23),color,Enum.Font.GothamBlack);t.TextColor3=color;t.ZIndex=27
 local d=label(frame,detail,12,UDim2.fromOffset(6,25),UDim2.new(1,-12,0,28),white,Enum.Font.GothamMedium);d.ZIndex=27
 task.delay(duration,function() if frame.Parent then frame:Destroy() end;if matchToast==frame then matchToast=nil end end)
end
shopRemote.OnClientEvent:Connect(function(msg,value,seconds,impact)
 if msg=="Eliminated" then
  local reasons={["Touched the lava"]="Tocou na lava",["Fell outside the arena"]="Caiu fora da arena",["Character lost"]="Personagem eliminado"}
  local details=reasons[value] or tostring(value)
  if impact and value~="Character lost" then details=details.." • Impacto recente: "..translateMessage(impact) end
  matchNotice("ELIMINADO • "..tostring(seconds or 0).."s sobrevividos",details,Color3.fromRGB(255,151,127),4)
 elseif msg=="ObstacleHit" then
  matchNotice("CUIDADO!",translateMessage(value).." atingiu você",Color3.fromRGB(255,207,103),1.5)
 elseif msg=="JumpBoxResult" then boxRequest+=1;revealBox(value)
 elseif msg=="PowerCollected" then
  local info=powerInfo[value];if info then matchNotice(info.name,"Guardado • toque em USAR ou pressione Q",info.color,1.8) end
 elseif msg=="PowerUsed" then
  local info=powerInfo[value]
  if info then matchNotice(info.name,value=="Shockwave" and (tostring(seconds or 0).." jogadores atingidos") or "Ativo por 9 segundos",info.color,1.8) end
 elseif msg=="CrownTaken" then matchNotice("COROA CONQUISTADA","Sobreviva com ela: +50 moedas",gold,2.2)
 elseif msg=="CrownLost" then matchNotice("COROA PERDIDA","Recupere a coroa antes do fim!",gold,1.8)
 elseif msg=="PowerUp" then powerToast(value)
 elseif msg=="JumpBoxError" then boxBusy=false;notice.Text=translateMessage(value)
 else notice.Text=translateMessage(msg) end
 refreshShop()
end)
player.AttributeChanged:Connect(refreshShop)
config.AttributeChanged:Connect(refreshShop)
shopRemote.AttributeChanged:Connect(refreshShop)
showTab(1)
-- Optional things to do immediately after elimination. Never change a live player's camera.
local lobbyAction=RS:WaitForChild("LavaLobbyAction")
local spectating=nil
local activitiesOpen=false
local activityToggle=new("TextButton",{Name="ActivitiesToggle",Text="ATIVIDADES",AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,1,-65),Size=UDim2.fromOffset(112,30),BackgroundColor3=Color3.fromRGB(29,42,62),TextColor3=white,Font=Enum.Font.GothamBold,TextSize=12,ZIndex=25,Visible=false},gui)
polish(activityToggle,8,Color3.fromRGB(91,119,153))
local lobbyPanel=new("Frame",{Name="LobbyActivities",AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,1,-101),Size=UDim2.new(.76,0,0,86),BackgroundColor3=Color3.fromRGB(29,42,62),ZIndex=22,Visible=false},gui)
new("UISizeConstraint",{MaxSize=Vector2.new(420,86)},lobbyPanel);polish(lobbyPanel,14,Color3.fromRGB(105,150,204))
local lobbyTitle=label(lobbyPanel,"PRÓXIMA RODADA EM BREVE",15,UDim2.new(0,8,0,4),UDim2.new(1,-16,0,28),white,Enum.Font.GothamBold);lobbyTitle.ZIndex=23
local function activityButton(text,x,color)
 local b=new("TextButton",{Text=text,Font=Enum.Font.GothamBold,TextScaled=true,TextColor3=white,BackgroundColor3=color,Position=UDim2.new(x,6,0,36),Size=UDim2.new(.5,-12,0,42),ZIndex=24},lobbyPanel)
 polish(b,9,dark);outlineText(b);new("UITextSizeConstraint",{MinTextSize=10,MaxTextSize=16},b);return b
end
local practice=activityButton("TREINAR PARKOUR",0,Color3.fromRGB(37,163,92))
local spectate=activityButton("ASSISTIR JOGADORES",.5,Color3.fromRGB(62,103,179))
local function ownCamera()
 spectating=nil
 local cam=workspace.CurrentCamera
 local hum=player.Character and player.Character:FindFirstChildOfClass("Humanoid")
 if cam and hum then cam.CameraType=Enum.CameraType.Custom;cam.CameraSubject=hum end
end
local function watchNext()
 local targets={}
 for _,p in ipairs(Players:GetPlayers()) do
  local hum=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
  if p~=player and p:GetAttribute("RoundActive")==true and hum and hum.Health>0 then table.insert(targets,p) end
 end
 table.sort(targets,function(a,b) return a.UserId<b.UserId end)
 if #targets==0 then ownCamera();return end
 local n=table.find(targets,spectating) or 0
 spectating=targets[n%#targets+1]
 local cam=workspace.CurrentCamera
 if cam then cam.CameraType=Enum.CameraType.Custom;cam.CameraSubject=spectating.Character:FindFirstChildOfClass("Humanoid") end
end
activityToggle.Activated:Connect(function() activitiesOpen=not activitiesOpen end)
practice.Activated:Connect(function()
 if player:GetAttribute("RoundActive") then return end
 activitiesOpen=false
 ownCamera()
 lobbyAction:FireServer(player:GetAttribute("InLobbyObby") and "join" or "practice")
end)
spectate.Activated:Connect(function()
 if player:GetAttribute("RoundActive") then return end
 if spectating then ownCamera() else watchNext() end
 activitiesOpen=false
end)
local function refreshLobbyActivities()
 local active=player:GetAttribute("RoundActive")==true
 local inObby=player:GetAttribute("InLobbyObby")==true
 local phase=state:GetAttribute("Phase")
 local fighting=phase=="SURVIVE!" or phase=="Get ready"
 if active or not fighting then if spectating then ownCamera() end end
 if spectating then
  local h=spectating.Character and spectating.Character:FindFirstChildOfClass("Humanoid")
  if not spectating.Parent or not spectating:GetAttribute("RoundActive") or not h or h.Health<=0 then watchNext() end
 end
 local available=false
 for _,p in ipairs(Players:GetPlayers()) do if p~=player and p:GetAttribute("RoundActive")==true then available=true;break end end
 if active then activitiesOpen=false end
 local show=not active and not shade.Visible and phase~="Voting" and not (victoryOverlay and victoryOverlay.Parent) and not (matchToast and matchToast.Parent)
 activityToggle.Visible=show
 activityToggle.Text=activitiesOpen and "FECHAR  ×" or spectating and "ASSISTINDO  ▾" or inObby and "TREINO  ▾" or "ATIVIDADES  ▾"
 lobbyPanel.Visible=show and activitiesOpen
 practice.Text=inObby and "ENTRAR NA PRÓXIMA" or "TREINAR PARKOUR"
 spectate.Text=spectating and "VOLTAR AO LOBBY" or "ASSISTIR JOGADORES"
 spectate.Visible=fighting and available
 practice.Size=spectate.Visible and UDim2.new(.5,-12,0,42) or UDim2.new(1,-12,0,42)
 lobbyTitle.Text=spectating and ("ASSISTINDO "..spectating.DisplayName) or inObby and "TREINO • PROGRESSO SALVO" or fighting and ("PRÓXIMA RODADA • "..tostring(state:GetAttribute("Seconds") or 0).."s RESTANTES") or "TREINE OU ENTRE NA PRÓXIMA RODADA"
end
player:GetAttributeChangedSignal("RoundActive"):Connect(refreshLobbyActivities)
player:GetAttributeChangedSignal("InLobbyObby"):Connect(refreshLobbyActivities)
player.CharacterAdded:Connect(function() spectating=nil;activitiesOpen=false end)

-- Flight controls appear only while a purchased flying tool is equipped.
local vertical=0
local up=new("TextButton",{Text="▲ SUBIR",TextColor3=white,Font=Enum.Font.GothamBold,TextSize=14,BackgroundColor3=cardColor,Size=UDim2.fromOffset(82,42),Position=UDim2.new(1,-92,.5,-45),Visible=false},gui);polish(up,10,muted)
local down=new("TextButton",{Text="▼ DESCER",TextColor3=white,Font=Enum.Font.GothamBold,TextSize=14,BackgroundColor3=cardColor,Size=UDim2.fromOffset(82,42),Position=UDim2.new(1,-92,.5,2),Visible=false},gui);polish(down,10,muted)
local function control(b,d)
 b.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then vertical=d end end)
 b.InputEnded:Connect(function(input) if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then vertical=0 end end)
end
control(up,1);control(down,-1)
local acc=0
RunService.Heartbeat:Connect(function(dt)
 acc+=dt;if acc<.1 then return end;acc=0
 local c=player.Character;local t=c and c:FindFirstChildOfClass("Tool");local h=c and c:FindFirstChildOfClass("Humanoid")
 local gear=t and t:GetAttribute("LavaGear");local flying=h and (gear=="Jetpack" or gear=="Carpet")
 up.Visible=flying==true;down.Visible=flying==true
 if flying then
  local y=vertical
  if UIS:IsKeyDown(Enum.KeyCode.Space) then y=1 elseif UIS:IsKeyDown(Enum.KeyCode.LeftControl) then y=-1 end
  shopRemote:FireServer("fly",h.MoveDirection,y)
 else vertical=0 end
end)

while gui.Parent do layout();update();refreshLobbyActivities();refreshPower();if shade.Visible then refreshShop() end;task.wait(.25) end
