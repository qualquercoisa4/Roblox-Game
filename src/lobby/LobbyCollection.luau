local RS=game:GetService("ReplicatedStorage")
local UI=require(RS:WaitForChild("WildsUI"))
local Art=require(RS:WaitForChild("ShortcutArt"))
local Honors=require(RS:WaitForChild("AchievementArt"))
local Players=game:GetService("Players")
local me=Players.LocalPlayer
local Rules=require(RS:WaitForChild("AchievementRules"))
local L=require(RS:WaitForChild("Language"))
local Motion=require(RS:WaitForChild("InterfaceMotion"))
local M={}
local data,render
local Shop=require(RS:WaitForChild("AtelierUI"))
local ink=UI.ink
local tile=UI.tile
local gold=UI.brass
local mint=Color3.fromRGB(166,203,162)
local cream=UI.cream
local function outline(obj,color)
 local edge=Instance.new("UIStroke")
 edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
 edge.Color=color; edge.Transparency=.32; edge.Parent=obj
end
local function watch(p)
 local current,featuredId
 local function update()
  local head=p.Character and p.Character:FindFirstChild("Head")
  local total=p:GetAttribute("WildsUnique")
  if not head or not total then return end
  if not current or current.Parent~=head then
   current=Instance.new("BillboardGui")
   current.Name="WildsHonors"; current.MaxDistance=55
   current.Size=UDim2.fromOffset(220,56)
   current.StudsOffsetWorldSpace=Vector3.new(0,3.55,0)
   current.LightInfluence=0; current.Parent=head
   local label=Instance.new("TextLabel"); label.Name="Honor"
   label.Size=UDim2.fromScale(1,1); label.BackgroundTransparency=1
   label.Font=UI.action; label.TextSize=14
   label.TextStrokeTransparency=.05; label.TextColor3=Color3.new(1,1,1); label.TextWrapped=true; label.Parent=current
   local holder=Instance.new("Frame"); holder.Name="Badge"; holder.Size=UDim2.fromOffset(48,48); holder.Position=UDim2.fromOffset(4,4); holder.BackgroundTransparency=1; holder.Parent=current
   featuredId=nil
  end
  local node=Rules.byId[p:GetAttribute("WildsFeatured") or ""]
  local id=node and node.id or ""
  if featuredId~=id then
   current.Badge:ClearAllChildren()
   if node then Honors.mount(current.Badge,node,2) end
   featuredId=id
  end
  current.Badge.Visible=node~=nil
  current.Honor.Position=UDim2.fromOffset(if node then 53 else 0,0)
  current.Honor.Size=UDim2.new(1,if node then -53 else 0,1,0)
  current.Honor.Text=tostring(total).." "..L.text("conquistas")..(if node then "\n"..L.text(node.name) else "")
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
 Shop.update(view,kind,receipt)
 data=view
 if render then render() end
end
function M.mount(gui,text,round,worlds,home,toggle,collapse)
 local remote=RS:WaitForChild("WildsAccount")
 local dock=Instance.new("Frame"); dock.Name="CollectionDock"; dock.BackgroundTransparency=1
 dock.Position=UDim2.fromOffset(6,58); dock.Size=UDim2.fromOffset(92,240); dock.Parent=gui
 local function shortcut(label,kind)
  local b=text(dock,label,UDim2.fromOffset(92,78),UDim2.fromOffset(0,0),15,true,true)
  b.Name="Shortcut_"..kind
  return Art.attach(b,kind,"tile",18,16)
 end
 local trophies=shortcut("Conquistas","medal")
 local items=shortcut("Cosméticos","hat")
 local storeButton=shortcut("Ateliê","chest")
 local function layoutDock()
  local h=gui.AbsoluteSize.Y
  local compact=h<315
  local w=if compact then 72 else 96
  local row=if h>=480 then 94 elseif compact then 64 else 74
  -- On very short landscape screens keep the joystick below the dock.
  for i,b in ipairs({trophies,items,storeButton}) do
   b.Size=UDim2.fromOffset(w,row)
   b.Position=if compact then UDim2.fromOffset((i-1)*(w+4),0) else UDim2.fromOffset(0,(i-1)*(row+3))
  end
  dock.Size=if compact then UDim2.fromOffset(w*3+8,row) else UDim2.fromOffset(w,row*3+6)
 end
 gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutDock); layoutDock()
 local modal=Instance.new("TextButton"); modal.Name="Collection"; modal.Text=""
 modal.AutoButtonColor=false; modal.Size=UDim2.fromScale(1,1); modal.BackgroundColor3=UI.ink
 modal.BackgroundTransparency=.32; modal.Visible=false; modal.Parent=gui
 local box=Instance.new("Frame"); box.Active=true; box.AnchorPoint=Vector2.new(.5,.5); box.Position=UDim2.fromScale(.5,.5)
 box.Size=UDim2.fromScale(.94,.91); box.BackgroundColor3=Color3.fromRGB(26,29,32); box.Parent=modal; round(box,15)
 local cap=Instance.new("UISizeConstraint"); cap.MaxSize=Vector2.new(720,560); cap.Parent=box
 local title=text(box,"Conquistas",UDim2.new(1,-78,0,34),UDim2.fromOffset(15,5),23,false)
 title.TextColor3=Color3.new(1,1,1); title.Font=Enum.Font.SourceSansBold; title.TextXAlignment=Enum.TextXAlignment.Left
 local close=text(box,"×",UDim2.fromOffset(38,35),UDim2.new(1,-46,0,5),25,true)
 close.BackgroundColor3=Color3.fromRGB(170,47,47); close.TextColor3=Color3.new(1,1,1)
 local feature=Instance.new("Frame"); feature.BackgroundColor3=Color3.fromRGB(42,49,54); feature.BorderSizePixel=0; feature.Position=UDim2.fromOffset(12,43); feature.Size=UDim2.new(1,-24,0,55); feature.Parent=box
 local badge=Instance.new("Frame"); badge.BackgroundTransparency=1; badge.Size=UDim2.fromOffset(49,49); badge.Position=UDim2.fromOffset(4,3); badge.Parent=feature
 local hint=text(feature,"",UDim2.new(1,-67,1,0),UDim2.fromOffset(61,0),15,false)
 hint.TextXAlignment=Enum.TextXAlignment.Left; hint.Font=UI.action; hint.TextColor3=Color3.new(1,1,1)
 local filters={}
 local filter="owned"
 local labels={{"Concluídas","owned"},{"Disponíveis","available"},{"Todas","all"}}
 for i,entry in ipairs(labels) do
  local b=text(box,entry[1],UDim2.new(1/3,-10,0,29),UDim2.new((i-1)/3,12,0,104),14,true)
  filters[entry[2]]=b
  b.Activated:Connect(function() filter=entry[2]; render() end)
 end
 local list=Instance.new("ScrollingFrame"); list.BackgroundTransparency=1; list.BorderSizePixel=0
 list.ScrollBarThickness=5; list.ScrollBarImageColor3=mint
 list.Position=UDim2.fromOffset(12,140); list.Size=UDim2.new(1,-24,1,-150)
 list.CanvasSize=UDim2.new(); list.AutomaticCanvasSize=Enum.AutomaticSize.Y; list.Parent=box
 local layout=Instance.new("UIGridLayout"); layout.CellPadding=UDim2.fromOffset(6,6); layout.SortOrder=Enum.SortOrder.LayoutOrder; layout.Parent=list
 local function layoutCards()
  local wide=list.AbsoluteSize.X>=560
  layout.CellSize=UDim2.new(if wide then .5 else 1,if wide then -7 else -7,0,65)
 end
 list:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutCards); layoutCards()
 local last=-1
 local tab="achievements"
 render=function()
  if data then trophies.Text=L.text("Conquistas").." "..#data.ids end
  if not modal.Visible then return end
  for _,r in ipairs(list:GetChildren()) do if r:IsA("GuiObject") then r:Destroy() end end
  for k,b in pairs(filters) do b.BackgroundColor3=if k==filter then Color3.fromRGB(66,119,81) else Color3.fromRGB(56,60,65) end
  badge:ClearAllChildren()
  if not data then hint.Text="Carregando..."; return end
  title.Text=L.text("Conquistas").."   "..#data.ids.." / "..#Rules.nodes
  local marked=Rules.byId[data.featured or ""]
  if marked then
   Honors.mount(badge,marked,2); hint.Text=L.text("Em destaque").."\n"..L.text(marked.name)
  else
   local icon=Art.icon(badge,"medal",2); icon.Size=UDim2.fromScale(1,1)
   hint.Text="Escolha uma conquista para exibir acima do seu nome."
  end
  local owned={}
  for _,id in ipairs(data.ids) do owned[id]=true end
  local visible=0
  for i,n in ipairs(Rules.nodes) do
   local earned=owned[n.id]==true
   local revealed=Rules.revealed(n,owned)
   if (filter=="owned" and not earned) or (filter=="available" and (earned or not revealed)) then continue end
   visible+=1
   local active=data.featured==n.id
   local r=Instance.new("Frame"); r.LayoutOrder=i; r.BackgroundColor3=if active then Color3.fromRGB(49,79,61) else Color3.fromRGB(42,46,51); r.BorderSizePixel=0; r.Parent=list
   local iconHolder=Instance.new("Frame"); iconHolder.BackgroundTransparency=1; iconHolder.Size=UDim2.fromOffset(53,53); iconHolder.Position=UDim2.fromOffset(5,6); iconHolder.Parent=r
   if revealed then Honors.mount(iconHolder,n,2) else
    local lock=text(iconHolder,"?",UDim2.fromScale(1,1),UDim2.fromScale(0,0),29,false); lock.TextColor3=Color3.fromRGB(115,125,137)
   end
   local name=text(r,if revealed then n.name else "Conquista oculta",UDim2.new(1,if earned then -143 else -67,0,26),UDim2.fromOffset(63,3),15,false)
   name.Font=Enum.Font.SourceSansBold; name.TextColor3=Color3.new(1,1,1); name.TextXAlignment=Enum.TextXAlignment.Left
   local goal=text(r,if revealed then n.goal else "Bloqueada",UDim2.new(1,if earned then -143 else -67,0,32),UDim2.fromOffset(63,29),12,false)
   goal.TextXAlignment=Enum.TextXAlignment.Left; goal.TextColor3=if earned then mint else Color3.fromRGB(189,197,205)
   if earned then
    local b=text(r,if active then "Remover" else "Exibir",UDim2.fromOffset(72,34),UDim2.new(1,-77,.5,-17),13,true)
    b.BackgroundColor3=if active then Color3.fromRGB(83,91,101) else Color3.fromRGB(67,123,84); b.TextColor3=Color3.new(1,1,1)
    b.Activated:Connect(function()
     if os.clock()-last<.85 then return end
     last=os.clock(); remote:FireServer("feature",if active then "" else n.id)
    end)
   end
  end
  if visible==0 then
   local empty=text(list,if filter=="owned" then "Entre em um mundo para desbloquear conquistas." else "Nenhuma conquista disponível.",UDim2.fromScale(1,1),UDim2.fromOffset(0,0),15,false)
   empty.TextColor3=Color3.fromRGB(190,200,205)
  end
 end
 local storeOpen=false
 local function sync()
  if worlds.Visible or home.Visible then modal.Visible=false end
  dock.Visible=not (storeOpen or modal.Visible or worlds.Visible or home.Visible)
  toggle.Visible=not (storeOpen or modal.Visible or worlds.Visible)
  me:SetAttribute("WildsLobbyModal",storeOpen or modal.Visible or worlds.Visible)
 end
 local function show(key)
  if storeOpen then return end
  collapse()
  if key~="achievements" then
   modal.Visible=false; storeOpen=true; sync()
   Shop.show(key=="cosmetics",function() storeOpen=false; sync() end)
   return
  end
  tab=key; filter="owned"; modal.Visible=true; list.CanvasPosition=Vector2.zero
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
