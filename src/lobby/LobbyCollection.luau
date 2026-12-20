local RS=game:GetService("ReplicatedStorage")
local UI=require(RS:WaitForChild("WildsUI"))
local Art=require(RS:WaitForChild("ShortcutArt"))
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
   label.Font=UI.action; label.TextSize=14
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
 box.Size=UDim2.fromScale(.92,.88); box.BackgroundColor3=ink; box.Parent=modal; round(box,15); UI.rule(box,UDim2.fromOffset(0,0),UDim2.new(1,0,0,3),gold)
 local cap=Instance.new("UISizeConstraint"); cap.MaxSize=Vector2.new(530,468); cap.Parent=box
 local title=text(box,"",UDim2.new(1,-78,0,36),UDim2.fromOffset(18,6),19,false)
 title.TextColor3=gold; title.Font=UI.title; title.TextXAlignment=Enum.TextXAlignment.Left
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
 render=function()
  if data then trophies.Text=L.text("Conquistas").." "..#data.ids end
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
