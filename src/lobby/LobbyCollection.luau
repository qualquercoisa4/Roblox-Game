local RS=game:GetService("ReplicatedStorage")
local Players=game:GetService("Players")
local me=Players.LocalPlayer
local Rules=require(RS:WaitForChild("AchievementRules"))
local L=require(RS:WaitForChild("Language"))
local Motion=require(RS:WaitForChild("InterfaceMotion"))
local M={}
local A=require(RS:WaitForChild("Atelier"))
local C=Color3.fromRGB
local palette={C(215,221,220),C(129,235,151),C(118,195,255),C(211,156,255),C(255,208,110),C(255,122,144)}
local category,tier,waiting,result=1,1,false,nil
local data,render
local ink=Color3.fromRGB(19,38,36)
local tile=Color3.fromRGB(37,65,57)
local gold=Color3.fromRGB(248,202,115)
local mint=Color3.fromRGB(136,239,190)
local cream=Color3.fromRGB(245,241,221)
local function outline(obj,color)
 local edge=Instance.new("UIStroke")
 edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 edge.Color=color; edge.Transparency=.32; edge.Parent=obj
end
local function watch(p)
 local current
 local function update()
  local head=p.Character and p.Character:FindFirstChild("Head")
  local total=p:GetAttribute("WildsUnique")
  if not head or not total then return end
  if not current or current.Parent~=head then
   current=Instance.new("BillboardGui")
   current.Name="WildsHonors"; current.MaxDistance=55
   current.Size=UDim2.fromOffset(218,50)
   current.StudsOffsetWorldSpace=Vector3.new(0,3.55,0)
   current.LightInfluence=0; current.Parent=head
   local label=Instance.new("TextLabel"); label.Name="Honor"
   label.Size=UDim2.fromScale(1,1); label.BackgroundTransparency=1
   label.Font=Enum.Font.GothamBold; label.TextSize=14
   label.TextStrokeTransparency=.18; label.TextColor3=gold; label.TextWrapped=true; label.Parent=current
  end
  local node=Rules.byId[p:GetAttribute("WildsFeatured") or ""]
  current.Honor.Text="★ "..total.." "..L.text("conquistas")..(if node then "\n"..L.text(node.name) else "")
 end
 local function attached(char)
  char:WaitForChild("Head",10)
  if char==p.Character then update() end
 end
 p.CharacterAdded:Connect(attached)
 p:GetAttributeChangedSignal("WildsUnique"):Connect(update)
 p:GetAttributeChangedSignal("WildsFeatured"):Connect(update)
 if p.Character then task.spawn(attached,p.Character) end
end
Players.PlayerAdded:Connect(watch)
for _,p in ipairs(Players:GetPlayers()) do watch(p) end
function M.update(view,kind,receipt)
 if kind=="box" then
  waiting=false; result=receipt
  require(RS.WildsSFX).play(if receipt.id then "discover" else "invalid")
 end
 data=view
 if render then render() end
end
function M.mount(gui,text,round,worlds,home,toggle,collapse)
 local remote=RS:WaitForChild("WildsAccount")
 local dock=Instance.new("Frame"); dock.Name="CollectionDock"; dock.BackgroundTransparency=1
 dock.Position=UDim2.fromOffset(14,60); dock.Size=UDim2.fromOffset(134,94); dock.Parent=gui
 local function shortcut(label,y,color)
  local b=text(dock,label,UDim2.fromOffset(134,39),UDim2.fromOffset(0,y),13,true)
  b.BackgroundColor3=ink; b.TextColor3=color; outline(b,color)
  return b
 end
 local trophies=shortcut("Conquistas",0,gold)
 local items=shortcut("Cosméticos",47,mint)
 local storeButton=shortcut("Ateliê",94,gold)
 local modal=Instance.new("TextButton"); modal.Name="Collection"; modal.Text=""
 modal.AutoButtonColor=false; modal.Size=UDim2.fromScale(1,1); modal.BackgroundColor3=Color3.fromRGB(6,15,19)
 modal.BackgroundTransparency=.32; modal.Visible=false; modal.Parent=gui
 local box=Instance.new("Frame"); box.Active=true; box.AnchorPoint=Vector2.new(.5,.5); box.Position=UDim2.fromScale(.5,.5)
 box.Size=UDim2.fromScale(.92,.88); box.BackgroundColor3=ink; box.Parent=modal; round(box,15); outline(box,gold)
 local cap=Instance.new("UISizeConstraint"); cap.MaxSize=Vector2.new(530,468); cap.Parent=box
 local title=text(box,"",UDim2.new(1,-78,0,36),UDim2.fromOffset(18,6),19,false)
 title.TextColor3=gold; title.TextXAlignment=Enum.TextXAlignment.Left
 local close=text(box,"×",UDim2.fromOffset(36,34),UDim2.new(1,-46,0,8),22,true)
 close.BackgroundColor3=tile
 local hint=text(box,"",UDim2.new(1,-34,0,32),UDim2.fromOffset(18,41),13,false)
 hint.TextXAlignment=Enum.TextXAlignment.Left; hint.TextColor3=mint
 local list=Instance.new("ScrollingFrame"); list.BackgroundTransparency=1; list.BorderSizePixel=0
 list.ScrollBarThickness=4; list.ScrollBarImageColor3=mint
 list.Position=UDim2.fromOffset(14,79); list.Size=UDim2.new(1,-28,1,-91)
 list.CanvasSize=UDim2.new(); list.AutomaticCanvasSize=Enum.AutomaticSize.Y; list.Parent=box
 local layout=Instance.new("UIListLayout"); layout.Padding=UDim.new(0,6); layout.SortOrder=Enum.SortOrder.LayoutOrder; layout.Parent=list
 local tab="achievements"
 local last=-1
 local function row(name,action,selected,index)
  local r=Instance.new("Frame"); r.LayoutOrder=index; r.Size=UDim2.new(1,-8,0,51)
  r.BackgroundColor3=if selected then Color3.fromRGB(76,74,46) else tile
  r.Parent=list; round(r,8)
  local label=text(r,name,UDim2.new(1,-128,1,0),UDim2.fromOffset(12,0),14,false)
  label.TextXAlignment=Enum.TextXAlignment.Left; label.TextColor3=if selected then gold else cream
  local b=text(r,action,UDim2.fromOffset(101,35),UDim2.new(1,-109,.5,-17),12,true)
  b.BackgroundColor3=if selected then gold else mint; b.TextColor3=ink
  return b
 end
 local function preview(parent,item)
  local view=Instance.new("ViewportFrame")
  view.BackgroundTransparency=1; view.Size=UDim2.fromOffset(38,32); view.Parent=parent
  local camera=Instance.new("Camera"); camera.CFrame=CFrame.lookAt(Vector3.new(3,2,6),Vector3.zero)
  camera.FieldOfView=34; camera.Parent=view; view.CurrentCamera=camera
  view.Ambient=Color3.fromRGB(192,192,194)
  local function piece(x,y,z,w,h,d,color,a)
   local p=Instance.new("Part"); p.Anchored=true; p.Color=color
   p.Size=Vector3.new(w,h,d); p.CFrame=CFrame.new(x,y,z)*CFrame.Angles(0,0,a or 0); p.Parent=view
  end
  local tint=palette[item.rank]
  local base=Color3.fromHSV((item.category*.14+item.rank*.08+item.tier*.26)%1,.58,.64)
  local c=item.category
  if item.id=="atelier1_1_1" then
   for i=1,12 do piece(math.sin(i*math.pi/6),math.cos(i*math.pi/6),0,.65,.65,.5,if i%3==0 then gold else C(47,143,76),i) end
  elseif c==1 then
   if item.name=="Conjunto de abissalita" then base=C(34,62,120); tint=C(255,93,202) end
   if item.name=="Conjunto de ferro" then base=C(111,131,144) end
   for i=-1,1 do piece(0,i*.91,0,3,.85,.4,base); piece(i*.94,0,.25,.14,2.8,.16,tint) end
  elseif c==2 then
   piece(0,0,0,2,2.6,1,base)
   for i=-1,1,2 do piece(i*1.18,.78,0,1,.84,1.3,tint,i*-.24) end
   piece(0,.28,.57,.7,.7,.2,gold,.785)
  elseif c==3 then
   piece(0,-.35,0,.22,2.8,.22,base); piece(0,.64,0,.55,2,.31,tint)
   piece(0,-.48,0,1.62,.24,.38,gold)
   if item.name:find("Machado") or item.name:find("Marreta") then piece(0,.94,0,2,.98,.7,tint) end
   if item.name:find("Arco") then for i=-1,1,2 do piece(.58,i*.86,0,.24,1.65,.2,base,i*.72) end end
  elseif c==4 then
   piece(0,0,0,2.6,2,2,base)
   for i=-1,1,2 do piece(i*.65,0,1,.4,.55,.22,tint); piece(i*.88,1.14,0,.38,.84,.4,tint,-i*.4) end
  else
   for i=1,10 do piece(math.sin(i*2)*1.2,i*.31-1.65,math.cos(i),.43,.43,.43,if i%2==0 then base else tint,.8) end
  end
 end
 local function page()
  local function strip(count,labels,selected,choose,colors)
   local f=Instance.new("Frame")
   f.Size=UDim2.new(1,-7,0,43); f.BackgroundTransparency=1; f.Parent=list
   for i=1,count do
    local b=text(f,labels[i],UDim2.new(1/count,-4,1,0),UDim2.fromScale((i-1)/count,0),13,true)
    b.TextScaled=true
    local limit=Instance.new("UITextSizeConstraint"); limit.MaxTextSize=14; limit.Parent=b
    b.BackgroundColor3=if selected==i then (colors and colors[i] or mint) else tile
    b.TextColor3=if selected==i then ink else cream
    b.Activated:Connect(function() if not waiting then result=nil; choose(i); render() end end)
   end
  end
  local function line(str,color,n)
   local l=text(list,str,UDim2.new(1,-8,0,32),UDim2.new(),13,false)
   l.TextScaled=true; local size=Instance.new("UITextSizeConstraint"); size.MaxTextSize=13; size.Parent=l
   l.LayoutOrder=n or 0; l.TextColor3=color
   return l
  end
  if tab=="cosmetics" then
   hint.Text="Inventário da conta"
   local total=0
   for id,n in pairs(data.cosmetics) do
    local item=A.items[id]
    if item then
     total+=1
     local ownedRow=line(A.categories[item.category].."   •   "..item.name.."   ×"..n.."   ·   "..A.ranks[item.rank],palette[item.rank],item.category*10+item.rank)
     preview(ownedRow,item)
    end
   end
   if total==0 then line("Nenhum cosmético ainda.",mint) end
   return
  end
  title.Text="Ateliê   ·   ♦ "..data.balance
  hint.Text=if category==1 then "Projetos para fabricação. Materiais necessários no mundo." else "Coleção de teste • modelos provisórios"
  strip(5,A.categories,category,function(i) category=i end)
  local labels={}
  for i,t in ipairs(A.tiers) do labels[i]=t.."\n♦ "..A.prices[i] end
  strip(3,labels,tier,function(i) tier=i end,{C(215,158,103),C(180,202,215),gold})
  local index=(category-1)*3+tier
  local crate=A.boxes[index]
  if result then
   local item=A.items[result.id]
   local reward=line(if item then "★  "..item.name.."   ·   "..A.ranks[item.rank] else "Compra indisponível. Tente novamente.",if item then palette[item.rank] else cream,1)
   reward.BackgroundColor3=tile; reward.BackgroundTransparency=0; round(reward,7)
   if item then preview(reward,item) end
   Motion.enter(reward)
  end
  local enough=data.balance>=crate.cost
  local buy=text(list,if waiting then "Abrindo…" elseif enough then "Abrir caixa  •  ♦ "..crate.cost else "Gemas insuficientes",UDim2.new(1,-8,0,40),UDim2.new(),15,true)
  if waiting then
   local pulse=Instance.new("UIScale"); pulse.Parent=buy
   game:GetService("TweenService"):Create(pulse,TweenInfo.new(.25,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Scale=.94}):Play()
  end
  buy.LayoutOrder=2; buy.BackgroundColor3=if enough then gold else tile
  buy.TextColor3=if enough then ink else cream
  buy.Activated:Connect(function()
   if waiting or not enough then return end
   waiting=true; result=nil; list.CanvasPosition=Vector2.zero
   render(); remote:FireServer("box",index)
  end)
  for i,item in ipairs(crate.drops) do
   local l=line(A.ranks[i].."   ·   "..item.name.."    "..(item.weight/10).."%",palette[i],i+2)
   preview(l,item)
   l.BackgroundColor3=tile; l.BackgroundTransparency=.48; round(l,6)
  end
 end
 render=function()
  if data then trophies.Text="★  "..L.text("Conquistas").."  "..#data.ids end
  if not modal.Visible then return end
  for _,r in ipairs(list:GetChildren()) do if r:IsA("GuiObject") then r:Destroy() end end
  local achievements=tab=="achievements"
  title.Text=if achievements then "Conquistas" else "Cosméticos"
  if not data then hint.Text="Carregando..."; return end
  if achievements then
   title.Text=L.text("Conquistas").."   "..#data.ids.." / "..#Rules.nodes
   hint.Text="Escolha uma conquista para exibir acima do seu nome."
   local owned={}
   for _,id in ipairs(data.ids) do owned[id]=true end
   if #data.ids==0 then hint.Text="Entre em um mundo para desbloquear conquistas." end
   for i,n in ipairs(Rules.nodes) do
    if owned[n.id] then
     local active=data.featured==n.id
     local b=row(n.name,if active then "Remover" else "Exibir",active,i)
     b.Activated:Connect(function()
      if os.clock()-last<.85 then return end
      last=os.clock()
      remote:FireServer("feature",if active then "" else n.id)
     end)
    end
   end
  else
   page()
  end
 end
 local function sync()
  if worlds.Visible or home.Visible then modal.Visible=false end
  dock.Visible=not (modal.Visible or worlds.Visible or home.Visible)
  toggle.Visible=not (modal.Visible or worlds.Visible)
  me:SetAttribute("WildsLobbyModal",modal.Visible or worlds.Visible)
 end
 local function show(key)
  collapse()
  tab=key; modal.Visible=true; list.CanvasPosition=Vector2.zero
  sync(); render(); Motion.enter(box)
 end
 local function openStore()
  if not worlds.Visible then show("store") end
 end
 storeButton.Activated:Connect(openStore)
 game:GetService("ProximityPromptService").PromptTriggered:Connect(function(prompt)
  if prompt.Name=="AtelierPrompt" then openStore() end
 end)
 trophies.Activated:Connect(function() show("achievements") end)
 items.Activated:Connect(function() show("cosmetics") end)
 close.Activated:Connect(function() modal.Visible=false; sync() end)
 worlds:GetPropertyChangedSignal("Visible"):Connect(sync)
 home:GetPropertyChangedSignal("Visible"):Connect(sync)
 sync(); render()
end
return M
