local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local UIS=game:GetService("UserInputService")
local StarterGui=game:GetService("StarterGui")
local Tween=game:GetService("TweenService")
local Run=game:GetService("RunService")
local player=Players.LocalPlayer
local remote=RS:WaitForChild("SurvivalEvent")
local SFX=require(RS:WaitForChild("WildsSFX"))
local Gait=require(RS:WaitForChild("CharacterGait"))
local Items=require(RS:WaitForChild("Items"))
local Inv=require(RS:WaitForChild("Inventory"))
local Models=require(RS:WaitForChild("ItemModels"))
local Recipes=require(RS:WaitForChild("Recipes"))
local Placement=require(RS:WaitForChild("Placement"))
local Ore=require(RS:WaitForChild("OreRules"))
local Furnace=require(RS:WaitForChild("FurnaceRules"))
local BuildModels=require(RS:WaitForChild("BuildModels"))
local BuildRules=require(RS:WaitForChild("BuildRules"))
local ChestRules=require(RS:WaitForChild("ChestRules"))
local Language=require(RS:WaitForChild("Language"))
local hotbarSize=9
local backpackSize=math.max(0,Items.Slots-hotbarSize)
local rowHeight=47
local backpackRows=math.max(1,math.ceil(backpackSize/hotbarSize))
local contentHeight=math.max(250,144+backpackRows*rowHeight)
local panelHeight=160+contentHeight
local slots=table.create(Items.Slots,false)
local selected,revision=1,-1
local open=false
local tab="bag"
local recipeRows={}
local refreshCraft
local furnaceId,furnaceState
local chestId,chestSlots,chestSource
local refreshChest
local furnaceCells={}
local furnaceSource
local source,split=false,false
local pending=false
local requestId=0
local queuedSelection
local predictedFurnace
local pointer
local suppressUntil=0
local gui=Instance.new("ScreenGui"); gui.Name="SurvivalHUD"; gui.ResetOnSpawn=false; gui.IgnoreGuiInset=true; gui.DisplayOrder=12; gui.Parent=player:WaitForChild("PlayerGui")
local C={base=Color3.fromRGB(20,40,35),slot=Color3.fromRGB(35,65,56),edge=Color3.fromRGB(89,120,105),gold=Color3.fromRGB(229,194,113),text=Color3.fromRGB(247,236,209),muted=Color3.fromRGB(177,194,181)}
local function corner(o,r)
 local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r); c.Parent=o
end
local function stroke(o,col,t)
 local s=Instance.new("UIStroke"); s.Color=col; s.Thickness=t or 1; s.Parent=o; return s
end
local function label(parent,txt,pos,size,font,color)
 local o=Instance.new("TextLabel"); o.BackgroundTransparency=1; o.Text=txt; o.Position=pos; o.Size=size
 o.TextColor3=color or C.text; o.Font=Enum.Font.GothamMedium; o.TextSize=font or 13; o.TextWrapped=true; o.Parent=parent
 return o
end
local function button(parent,txt,pos,size,color)
 local b=Instance.new("TextButton"); b.Text=txt; b.Position=pos; b.Size=size
 b.Font=Enum.Font.GothamBold; b.TextSize=13; b.TextColor3=C.text; b.BackgroundColor3=color or C.slot
 b.AutoButtonColor=true; b.BorderSizePixel=0; b.Parent=parent; corner(b,2); stroke(b,C.edge,1); return b
end
local HUD=require(RS:WaitForChild("HUDLayout"))
local root=Instance.new("Frame")
root.AnchorPoint=Vector2.new(.5,1); root.Position=UDim2.new(.5,0,1,-12); root.Size=UDim2.new(if UIS.TouchEnabled then .67 else .83,0,0,54)
root.BackgroundTransparency=1; root.Parent=gui
local sizeLimit=Instance.new("UISizeConstraint"); sizeLimit.MaxSize=Vector2.new(640,60); sizeLimit.Parent=root
local bar=Instance.new("Frame"); bar.Size=UDim2.fromScale(1,1); bar.BackgroundColor3=C.base; bar.Parent=root; corner(bar,5); stroke(bar,C.edge,2)
-- Full modal, styled after the original Blank Pixel inventory. Fixed logical coordinates;
-- UIScale fits the entire panel to safe screen space without reflowing touch targets.
local shade=Instance.new("Frame"); shade.Name="InventoryShade"; shade.Size=UDim2.fromScale(1,1); shade.BackgroundColor3=Color3.fromRGB(11,30,25); shade.BackgroundTransparency=.12; shade.BorderSizePixel=0; shade.Active=true; shade.Visible=false; shade.Parent=gui
local bag=Instance.new("Frame"); bag.Name="InventoryPanel"; bag.AnchorPoint=Vector2.new(.5,.5); bag.Position=UDim2.new(.5,0,.5,22); bag.Size=UDim2.fromOffset(900,panelHeight); bag.BackgroundTransparency=1; bag.Parent=shade; bag.Visible=false
local modalScale=Instance.new("UIScale"); modalScale.Parent=bag
local function resizeModal()
 local size=shade.AbsoluteSize
 modalScale.Scale=math.max(.25,math.min(1.12,(size.X-24)/900,(size.Y-76)/panelHeight))
end
shade:GetPropertyChangedSignal("AbsoluteSize"):Connect(resizeModal); resizeModal()
local heading=label(bag,"MOCHILA",UDim2.fromOffset(0,0),UDim2.fromOffset(320,34),27); heading.Font=Enum.Font.GothamBold; heading.TextXAlignment=Enum.TextXAlignment.Left
local tabs=Instance.new("Frame"); tabs.Size=UDim2.fromOffset(900,34); tabs.Position=UDim2.fromOffset(0,40); tabs.BackgroundTransparency=1; tabs.Parent=bag
local bagTab=button(tabs,"Inventário",UDim2.fromScale(0,0),UDim2.new(.2,-4,1,0))
local craftTab=button(tabs,"Fabricação",UDim2.fromScale(.2,0),UDim2.new(.2,-4,1,0))
local furnaceTab=button(tabs,"Fornalha",UDim2.fromScale(.6,0),UDim2.new(.2,-4,1,0))
local freeTab=button(tabs,"Livre",UDim2.fromScale(.8,0),UDim2.new(.2,-4,1,0)); freeTab.Visible=false
local chestTab=button(tabs,"Baú",UDim2.fromScale(.8,0),UDim2.new(.2,-4,1,0)); chestTab.Visible=false
furnaceTab.Visible=false
local quickTitle=label(bag,"Barra rápida",UDim2.fromOffset(0,83),UDim2.fromOffset(220,20),14,C.gold); quickTitle.TextXAlignment=Enum.TextXAlignment.Left
local title=label(bag,"Mochila",UDim2.fromOffset(0,158),UDim2.fromOffset(200,20),14,C.gold); title.TextXAlignment=Enum.TextXAlignment.Left
local count=label(bag,"0 / 9 espaços",UDim2.fromOffset(265,158),UDim2.fromOffset(176,20),12,C.muted); count.TextXAlignment=Enum.TextXAlignment.Right
local close=button(bag,"×",UDim2.fromOffset(858,0),UDim2.fromOffset(42,34)); close.TextSize=22
local bagRow=Instance.new("Frame"); bagRow.Size=UDim2.fromOffset(441,backpackRows*rowHeight); bagRow.Position=UDim2.fromOffset(0,180); bagRow.BackgroundTransparency=1; bagRow.Parent=bag
local gearState={head=false,chest=false,legs=false,accessory1=false,accessory2=false,accessory3=false}
local gearCells={}
local gear=Instance.new("Frame"); gear.Name="Equipment"; gear.Position=UDim2.fromOffset(465,83); gear.Size=UDim2.fromOffset(435,250); gear.BackgroundTransparency=1; gear.Parent=bag
local gearTitle=label(gear,"Equipamentos",UDim2.fromOffset(0,0),UDim2.fromOffset(430,22),15,C.gold); gearTitle.TextXAlignment=Enum.TextXAlignment.Left
for i,name in ipairs({"Cabeça","Peito","Pernas","Acessório 1","Acessório 2","Acessório 3","Acessório 4"}) do
 local col=if i<=3 then 0 else 1; local row=if i<=3 then i-1 else i-4
 local x=col*220; local y=31+row*52
 local caption=label(gear,name,UDim2.fromOffset(x,y),UDim2.fromOffset(146,50),14); caption.TextXAlignment=Enum.TextXAlignment.Left
 local cell=Instance.new("TextButton"); cell.Text=""; cell.AutoButtonColor=false; cell.Size=UDim2.fromOffset(47,47); cell.Position=UDim2.fromOffset(x+150,y); cell.BackgroundColor3=C.slot; cell.BackgroundTransparency=.25; cell.BorderSizePixel=0; cell.Parent=gear; stroke(cell,C.edge,1)
 local mark=label(cell,"—",UDim2.fromScale(0,0),UDim2.fromScale(1,1),15,C.muted); mark.TextTransparency=.4
 do
  local view=Instance.new("ViewportFrame"); view.Size=UDim2.new(1,-4,1,-4); view.Position=UDim2.fromOffset(2,2); view.BackgroundTransparency=1; view.Active=false; view.Ambient=Color3.fromRGB(207,211,205); view.LightColor=Color3.fromRGB(248,245,230); view.Parent=cell
  gearCells[Items.GearSlots[i]]={cell=cell,mark=mark,view=view}
 end
end
local gearHint=label(gear,"Selecione ou arraste um equipamento.",UDim2.fromOffset(0,224),UDim2.fromOffset(210,20),12,C.muted); gearHint.TextXAlignment=Enum.TextXAlignment.Left
local hint=label(bag,"Selecione um espaço e toque em outro, ou arraste.",UDim2.fromOffset(0,344),UDim2.fromOffset(900,23),13,C.muted); hint.TextXAlignment=Enum.TextXAlignment.Left
local divide=button(bag,"Dividir pilha",UDim2.fromOffset(0,374),UDim2.fromOffset(215,34))
local discard=button(bag,"Descartar seleção",UDim2.fromOffset(225,374),UDim2.fromOffset(215,34))
local transferButton=button(bag,"Transferir",UDim2.fromOffset(450,374),UDim2.fromOffset(215,34))
local closeFooter=button(bag,"Fechar",UDim2.fromOffset(675,374),UDim2.fromOffset(225,34))
local bagButton=button(root,"MOCHILA  [E]",UDim2.new(1,-118,0,-31),UDim2.fromOffset(118,26))
local itemName=label(root,"",UDim2.new(0,0,0,-30),UDim2.new(1,-126,0,25),13)
itemName.TextXAlignment=Enum.TextXAlignment.Left
local notice=label(gui,"",UDim2.new(.15,0,.20,0),UDim2.new(.7,0,0,30),15,C.gold)
notice.TextStrokeTransparency=.45
local noticeSerial=0
local function showNotice(t)
 if type(t)=="string" and (t:find("insuficiente") or t:find("inválid") or t:find("incompatível") or t:find("cheio") or t:find("Aproxime%-se") or t:find("^Sem ")) then SFX.play("invalid") end
 noticeSerial+=1; local n=noticeSerial; notice.Text=t
 task.delay(2.5,function() if noticeSerial==n then notice.Text="" end end)
end
local cells={}
local function fitIcon(view)
 local m=view:FindFirstChild("IconModel")
 local cam=view.CurrentCamera
 if not m or not cam then return end
 local lo=Vector3.new(math.huge,math.huge,math.huge)
 local hi=-lo
 for _,part in ipairs(m:GetDescendants()) do
  if part:IsA("BasePart") then
   local s=part.Size*.5
   for _,x in ipairs({-1,1}) do for _,y in ipairs({-1,1}) do for _,z in ipairs({-1,1}) do
    local p=part.CFrame:PointToWorldSpace(Vector3.new(x*s.X,y*s.Y,z*s.Z))
    lo=Vector3.new(math.min(lo.X,p.X),math.min(lo.Y,p.Y),math.min(lo.Z,p.Z))
    hi=Vector3.new(math.max(hi.X,p.X),math.max(hi.Y,p.Y),math.max(hi.Z,p.Z))
   end end end
  end
 end
 if lo.X==math.huge then return end
 local center=(lo+hi)*.5
 local size=hi-lo
 local aspect=math.clamp(view.AbsoluteSize.X/math.max(1,view.AbsoluteSize.Y),.35,3)
 local extent=math.max(size.Y,size.X/aspect)
 local d=extent/(2*math.tan(math.rad(cam.FieldOfView*.5)))*1.16+size.Z*.5
 cam.CFrame=CFrame.lookAt(center+Vector3.new(0,0,d),center)
end
local function renderModelUnsafe(view,id)
 view:ClearAllChildren()
 if not id then return end
 local kind=Items.Definitions[id].model
 local m=Models.make(kind,true)
 m.Name="IconModel"
 -- Wide face toward the viewer, small yaw reveals thickness, diagonal silhouette.
 local rotation=if Items.Definitions[id].kind=="armor" then CFrame.Angles(math.rad(-8),math.rad(165),0) elseif kind=="anvil" then CFrame.Angles(math.rad(-15),math.rad(155),0) elseif kind=="wood" then CFrame.Angles(math.rad(-12),math.rad(12),math.rad(31)) else CFrame.Angles(math.rad(-8),math.rad(18),math.rad(-34))
 m:PivotTo(rotation)
 m.Parent=view
 local cam=Instance.new("Camera"); cam.FieldOfView=34; cam.Parent=view; view.CurrentCamera=cam
 fitIcon(view)
end
local function renderModel(view,id)
 local ok,err=pcall(renderModelUnsafe,view,id)
 if not ok then
  warn("Inventory icon:",id,err)
  view:ClearAllChildren()
  if id then
   local fallback=label(view,Items.Definitions[id] and Items.Definitions[id].name or tostring(id),UDim2.fromScale(0,0),UDim2.fromScale(1,1),9,C.text)
   fallback.TextScaled=true
  end
 end
end
for i=1,Items.Slots do
 local parent=if i<=9 then bar else bagRow
 local j=(i-1)%hotbarSize
 local row=if i<=hotbarSize then 0 else math.floor((i-hotbarSize-1)/hotbarSize)
 local cell=Instance.new("TextButton"); cell.Name="Slot"..i; cell.Text=""; cell.AutoButtonColor=false
 if i<=hotbarSize then
  cell.Position=UDim2.new(j/hotbarSize,3,0,3); cell.Size=UDim2.new(1/hotbarSize,-6,1,-6)
 else
  local rowCount=math.min(hotbarSize,backpackSize-row*hotbarSize)
  local left=(hotbarSize-rowCount)*.5
  cell.Position=UDim2.new((left+j)/hotbarSize,3,0,row*rowHeight+3); cell.Size=UDim2.new(1/hotbarSize,-6,0,rowHeight-6)
 end
 cell.BackgroundColor3=C.slot
 cell.Parent=parent; corner(cell,3)
 local outline=stroke(cell,C.edge,1.4)
 local view=Instance.new("ViewportFrame"); view.Size=UDim2.new(1,-4,1,-5); view.Position=UDim2.fromOffset(2,2)
 view.BackgroundTransparency=1; view.Active=false; view.Ambient=Color3.fromRGB(213,211,198); view.LightColor=Color3.fromRGB(255,244,215); view.LightDirection=Vector3.new(-1,-1,-1)
 view.Parent=cell
 view:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() fitIcon(view) end)
 local keyLabel=label(cell,if i<=9 and not UIS.TouchEnabled then tostring(i) else "",UDim2.fromOffset(3,1),UDim2.fromOffset(15,12),10,C.muted); keyLabel.TextXAlignment=Enum.TextXAlignment.Left; keyLabel.Active=false
 local qty=label(cell,"",UDim2.new(0,1,1,-17),UDim2.new(1,-4,0,16),11); qty.TextXAlignment=Enum.TextXAlignment.Right; qty.TextStrokeTransparency=.2; qty.Active=false
 cells[i]={cell=cell,outline=outline,view=view,qty=qty,id=nil}
end
local function releaseChest()
 if chestId then remote:FireServer("chestClose") end
 chestId=nil; chestSlots=nil; chestSource=nil
end
local function layoutInventory()
 local groupHeight=97+backpackRows*rowHeight
 local y=83+math.max(0,math.floor((contentHeight-groupHeight)/2))
 quickTitle.Position=UDim2.fromOffset(0,y)
 bar.Position=UDim2.fromOffset(0,y+22)
 title.Position=UDim2.fromOffset(0,y+75); count.Position=UDim2.fromOffset(265,y+75)
 bagRow.Position=UDim2.fromOffset(0,y+97)
 gear.Position=UDim2.fromOffset(465,83+math.max(0,math.floor((contentHeight-250)/2)))
 local footerY=83+contentHeight+11
 hint.Position=UDim2.fromOffset(0,footerY)
 for _,v in ipairs({divide,discard,transferButton,closeFooter}) do v.Position=UDim2.new(v.Position.X.Scale,v.Position.X.Offset,0,footerY+30) end
end
local function setOpen(value)
 if open~=value then SFX.play(if value then (if chestId then "chestOpen" else "bagOpen") else (if chestId then "chestClose" else "bagClose")) end
 open=value; bag.Visible=open; shade.Visible=open
 if not open then tab="bag"; releaseChest() end
 if open then
  bar.Parent=bag; bar.Size=UDim2.fromOffset(441,47); bar.BackgroundTransparency=1; layoutInventory()
 else
  bar.Parent=root; bar.Position=UDim2.fromScale(0,0); bar.Size=UDim2.fromScale(1,1); bar.BackgroundTransparency=0
 end
 root.Visible=not open; gui.DisplayOrder=if open then 30 else 12
 player:SetAttribute("WildsInventoryOpen",open)
 if open then remote:FireServer("cancelFood") end
 source=false; furnaceSource=nil; split=false; pointer=nil; bagButton.Text=if UIS.TouchEnabled then (if open then "Fechar" else "Mochila") else (if open then "FECHAR  [E]" else "MOCHILA  [E]")
end
local function refresh()
 for key,g in pairs(gearCells) do
  local id=gearState[key] or nil
  if g.id~=id then renderModel(g.view,id); g.id=id end
  g.mark.Visible=not id; g.cell.BackgroundTransparency=if id then 0 else .25
  if key=="accessory4" then
   g.cell.Active=gearState.accessory4~=nil
   g.mark.Text=if gearState.accessory4==nil then "Bloq." else "—"
  end
 end
 local defense=0; for _,id in pairs(gearState) do if id and Items.Definitions[id] then defense+=Items.Definitions[id].defense or 0 end end
 gearHint.Text=string.format("Defesa: %d%%",math.floor(defense*100+.5))
 local used=0
 for i,c in ipairs(cells) do
  local s=slots[i]
  if i>9 and s then used+=1 end
  local id=s and s.id or nil
  if id~=c.id then renderModel(c.view,id); c.id=id end
  c.qty.Text=if s and Items.Definitions[s.id].max>1 then tostring(s.n) else ""
  c.outline.Color=if source==i then Color3.fromRGB(139,235,158) elseif selected==i then Color3.fromRGB(102,204,137) else C.edge
  c.outline.Thickness=if source==i or selected==i then 2.4 else 1
  c.cell.BackgroundColor3=if selected==i then Color3.fromRGB(59,93,76) else C.slot
 end
 count.Text=used.." / "..backpackSize.." espaços"
 local s=slots[source or selected]
 itemName.Text=if s then Items.Definitions[s.id].name else ""
 itemName.Visible=not open
 if itemName.Text~="" then itemName.TextStrokeTransparency=.6 end
 hint.Text=if source and slots[source] then Items.Definitions[slots[source].id].name.."  ×"..slots[source].n.."  ·  "..(if split then "Escolha o destino de meia pilha" else "Escolha o destino") else "Selecione ou arraste um item para organizar."
 divide.BackgroundColor3=if split then Color3.fromRGB(110,105,65) else C.slot
 if refreshCraft and open then refreshCraft() end
end
local function ready() return workspace:GetAttribute("WorldReady")==true and player:GetAttribute("WildsSpawnReady")==true and not player:GetAttribute("WildsMenuOpen") and not player:GetAttribute("WildsAchievementsOpen") and not player:GetAttribute("WildsMapOpen") and not player:GetAttribute("WildsTerminalOpen") and not player:GetAttribute("WildsTransition") end
local function syncReady()
 gui.Enabled=ready()
 if gui.Enabled and revision<0 then remote:FireServer("sync") end
 refresh()
end
local function toggle() if ready() then setOpen(not open); refresh() end end
bagButton:SetAttribute("WildsSpecialSFX",true); close:SetAttribute("WildsSpecialSFX",true); closeFooter:SetAttribute("WildsSpecialSFX",true)
bagButton.Activated:Connect(toggle); close.Activated:Connect(toggle); closeFooter.Activated:Connect(toggle)
local function request(action,a,b)
 if revision<0 then return end
 if pending then
  if action=="select" then queuedSelection=a end
  return
 end
 requestId+=1; local id=requestId
 pending=true
 local draft=Inv.new(Items,{slots=slots,selected=selected,gear=gearState})
 local changed=false
 if action=="select" then changed=Inv.select(draft,a)
 elseif action=="move" or action=="split" then changed=Inv.move(Items,draft,a,b,action=="split")
 elseif action=="equipArmor" then changed=Inv.equip(Items,draft,a,b)
 elseif action=="unequipArmor" then changed=Inv.unequip(Items,draft,a,b)
 elseif action=="discard" then changed=Inv.take(Items,draft,a)~=nil
 elseif action=="craft" then
  for _,r in ipairs(Recipes) do if r.id==a then changed=Inv.craft(Items,draft,r); break end end
 elseif action=="chest" and chestSlots and a==chestId then
  local draftChest=ChestRules.copy(chestSlots); changed=ChestRules.transfer(Items,draft,draftChest,b)
  if changed then chestSlots=draftChest end
 elseif action=="furnace" and furnaceState then
  local state=table.clone(furnaceState)
  changed=Furnace.transfer(Items,draft,state,b.role,b.index,b.deposit,b.half,Inv.add)>0
  if changed then predictedFurnace=state; furnaceState=state end
 end
 if changed then
  if action=="select" then SFX.play("select") elseif action=="move" or action=="split" then SFX.play("move") elseif action=="equipArmor" or action=="unequipArmor" then SFX.play("equip") end
  slots,selected,gearState=draft.slots,draft.selected,draft.gear; refresh()
 end
 remote:FireServer(action,a,b,revision,id)
 task.spawn(function()
  for _=1,3 do
   task.wait(1.5)
   if not pending or id~=requestId then return end
   remote:FireServer("sync",id)
  end
  task.wait(1.5)
  if pending and id==requestId then pending=false; predictedFurnace=nil; queuedSelection=nil; remote:FireServer("sync"); showNotice("Tente novamente.") end
 end)
end
local craft=Instance.new("Frame")
craft.Name="CraftRecipes"; craft.Size=UDim2.fromOffset(435,250); craft.Position=UDim2.fromOffset(465,83)
craft.BackgroundTransparency=1; craft.Visible=false; craft.Parent=bag; craft:SetAttribute("Category","all"); craft:SetAttribute("ShowUnavailable",false)
local unavailable=button(craft,"Mostrar indisponíveis",UDim2.fromOffset(0,57),UDim2.new(1,-7,0,25)); unavailable.Name="Unavailable"; unavailable.TextSize=12
unavailable.Activated:Connect(function() craft:SetAttribute("ShowUnavailable",not craft:GetAttribute("ShowUnavailable")); craft.RecipeList.CanvasPosition=Vector2.zero; refresh() end)
do
 local filters=Instance.new("Frame"); filters.Name="Filters"; filters.Size=UDim2.new(1,0,0,54); filters.BackgroundTransparency=1; filters.Parent=craft
 local grid=Instance.new("UIGridLayout"); grid.CellSize=UDim2.new(.25,-4,0,24); grid.CellPadding=UDim2.fromOffset(4,4); grid.SortOrder=Enum.SortOrder.LayoutOrder; grid.Parent=filters
 for index,v in ipairs({{"all","Todas"},{"tools","Ferramentas"},{"weapons","Armas"},{"armor","Armaduras"},{"construction","Construções"},{"utility","Utilidades"},{"accessories","Acessórios"},{"materials","Materiais"}}) do
  local b=button(filters,v[2],UDim2.new(),UDim2.new()); b.TextSize=12; b.LayoutOrder=index; b:SetAttribute("Category",v[1])
  b.Activated:Connect(function()
   if not open or tab~="craft" then return end
   craft:SetAttribute("Category",v[1]); craft.RecipeList.CanvasPosition=Vector2.zero; refresh()
  end)
 end
 local scroll=Instance.new("ScrollingFrame"); scroll.Name="RecipeList"; scroll.Position=UDim2.fromOffset(0,86); scroll.Size=UDim2.new(1,0,1,-106)
 scroll.BackgroundTransparency=1; scroll.ScrollBarThickness=4; scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y; scroll.CanvasSize=UDim2.new(); scroll.ScrollingDirection=Enum.ScrollingDirection.Y; scroll.Parent=craft
 local list=Instance.new("UIListLayout"); list.Padding=UDim.new(0,5); list.SortOrder=Enum.SortOrder.LayoutOrder; list.Parent=scroll
 local empty=label(scroll,"Nenhuma receita disponível. Aproxime-se de uma estação ou obtenha materiais.",UDim2.new(),UDim2.new(1,-12,0,64),13,C.muted); empty.Name="Empty"; empty.LayoutOrder=100000; empty.Visible=false
 local counter=label(craft,"",UDim2.new(0,0,1,-19),UDim2.new(1,-5,0,19),11,C.muted); counter.Name="RecipeCount"; counter.TextXAlignment=Enum.TextXAlignment.Left
 for index,recipe in ipairs(Recipes) do
  local row=Instance.new("Frame"); row.Name=recipe.id; row.LayoutOrder=index; row.Size=UDim2.new(1,-7,0,76); row.BackgroundColor3=C.slot; row.Visible=false; row.Parent=scroll; corner(row,5); stroke(row,C.edge)
  local view=Instance.new("ViewportFrame"); view.Size=UDim2.fromOffset(56,56); view.Position=UDim2.fromOffset(3,10); view.BackgroundTransparency=1; view.Parent=row
  view:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() fitIcon(view) end)
  local name=label(row,Items.Definitions[recipe.output].name..(if (recipe.count or 1)>1 then " ×"..recipe.count else ""),UDim2.fromOffset(63,3),UDim2.new(1,-166,0,20),13); name.TextXAlignment=Enum.TextXAlignment.Left
  local station=label(row,({hand="À mão",bench="Bancada",anvil="Bigorna",loom="Tear"})[recipe.station] or recipe.station,UDim2.fromOffset(63,24),UDim2.new(1,-166,0,15),11,C.gold); station.TextXAlignment=Enum.TextXAlignment.Left
  local cost=label(row,"",UDim2.fromOffset(63,40),UDim2.new(1,-166,0,33),11); cost.TextXAlignment=Enum.TextXAlignment.Left
  cost.RichText=true; cost.AutoLocalize=false; cost:SetAttribute("WildsNoTranslate",true)
  local make=button(row,"Fabricar",UDim2.new(1,-99,0,16),UDim2.fromOffset(94,44)); make.TextSize=12; make.TextWrapped=true
  local scale=Instance.new("UIScale"); scale.Scale=1; scale.Parent=make
  local hovered=false
  local function animate(v) Tween:Create(scale,TweenInfo.new(.11,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Scale=v}):Play() end
  make.MouseEnter:Connect(function() hovered=true; animate(1.035) end)
  make.MouseLeave:Connect(function() hovered=false; animate(1) end)
  make.Activated:Connect(function() animate(.95); task.delay(.11,function() if make.Parent then animate(if hovered then 1.035 else 1) end end) end)
  make.Activated:Connect(function()
   if not open or tab~="craft" or pending then return end
   local bagState={slots=slots}
   if not Inv.canCraft(Items,bagState,recipe) then showNotice("Materiais insuficientes ou inventário cheio."); return end
   if recipe.station=="bench" and player:GetAttribute("NearWorkbench")~=true then showNotice("Aproxime-se de uma bancada."); return end
   if recipe.station=="anvil" and player:GetAttribute("NearAnvil")~=true then showNotice("Aproxime-se de uma bigorna."); return end
    if recipe.station=="loom" and player:GetAttribute("NearLoom")~=true then showNotice("Aproxime-se de um tear."); return end
   for id,n in pairs(recipe.cost) do if Inv.amount(bagState,id)<n then showNotice("Materiais insuficientes."); return end end
   request("craft",recipe.id,false)
  end)
  recipeRows[recipe.id]={row=row,cost=cost,button=make,station=station,recipe=recipe,view=view,category=Items.recipeCategory(recipe.output),index=index}
 end
end
local furnacePanel=Instance.new("Frame")
furnacePanel.Name="FurnacePanel"; furnacePanel.Position=UDim2.fromOffset(465,112); furnacePanel.Size=UDim2.fromOffset(435,190)
furnacePanel.BackgroundColor3=C.base; furnacePanel.Parent=bag; furnacePanel.Visible=false
corner(furnacePanel,5); stroke(furnacePanel,C.edge,1)
local roles={{role="ore",title="Ingrediente",x=18,y=26},{role="fuel",title="Combustível",x=18,y=106},{role="output",title="Resultado",x=325,y=66}}
local function transfer(role,index,deposit)
 if pending or not furnaceId or not furnaceState or tab~="furnace" then return end
 request("furnace",furnaceId,{role=role,index=index,deposit=deposit,half=split})
 source=false; furnaceSource=nil; split=false; refresh()
end
for _,v in ipairs(roles) do
 local box=button(furnacePanel,"",UDim2.fromOffset(v.x,v.y),UDim2.fromOffset(92,49))
 local icon=Instance.new("ViewportFrame"); icon.Size=UDim2.new(.62,0,1,-4); icon.Position=UDim2.fromOffset(2,2); icon.BackgroundTransparency=1; icon.Parent=box; icon.Active=false
 icon.Ambient=Color3.fromRGB(200,200,184); icon.LightColor=Color3.fromRGB(255,241,213)
 icon:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() fitIcon(icon) end)
 local qty=label(box,"0",UDim2.new(.55,0,.52,0),UDim2.new(.43,0,.45,0),12,C.text)
 local caption=label(furnacePanel,v.title,UDim2.fromOffset(v.x-6,v.y-20),UDim2.fromOffset(104,18),11,C.muted)
 furnaceCells[v.role]={button=box,icon=icon,qty=qty,id=nil}
 box.Activated:Connect(function()
  if os.clock()<suppressUntil or (pointer and pointer.drag) or pending or not open or tab~="furnace" then return end
  if source then transfer(v.role,source,true)
  elseif furnaceSource==v.role then transfer(v.role,false,false)
  elseif furnaceState then
   local _,n=Furnace.item(furnaceState,v.role)
   if n and n>0 then
    furnaceSource=v.role; refresh()
   end
  end
 end)
end
local arrow=label(furnacePanel,"→",UDim2.fromOffset(148,26),UDim2.fromOffset(140,27),24,C.gold)
label(furnacePanel,"Progresso",UDim2.fromOffset(148,58),UDim2.fromOffset(140,16),11,C.muted)
label(furnacePanel,"Combustível",UDim2.fromOffset(148,99),UDim2.fromOffset(140,16),11,C.muted)
local track=Instance.new("Frame"); track.Size=UDim2.fromOffset(140,9); track.Position=UDim2.fromOffset(148,78); track.BackgroundColor3=C.slot; track.Parent=furnacePanel; corner(track,3)
local progress=Instance.new("Frame"); progress.Size=UDim2.fromScale(0,1); progress.BackgroundColor3=C.gold; progress.Parent=track; corner(progress,3)
local fuelTrack=Instance.new("Frame"); fuelTrack.Size=UDim2.fromOffset(140,7); fuelTrack.Position=UDim2.fromOffset(148,120); fuelTrack.BackgroundColor3=C.slot; fuelTrack.Parent=furnacePanel; corner(fuelTrack,2)
local burn=Instance.new("Frame"); burn.Size=UDim2.fromScale(0,1); burn.BackgroundColor3=Color3.fromRGB(242,132,49); burn.Parent=fuelTrack; corner(burn,2)
local furnaceStatus=label(furnacePanel,"",UDim2.fromOffset(12,158),UDim2.new(1,-24,0,24),11,C.muted)
local function drawFurnace()
 if not furnaceState then return end
 for role,cell in pairs(furnaceCells) do
  local id,n=Furnace.item(furnaceState,role)
  local visibleId=if n>0 then id else nil
  if visibleId~=cell.id then renderModel(cell.icon,visibleId); cell.id=visibleId end
  cell.qty.Text=if n>0 then tostring(n) else "—"
  cell.button.BackgroundColor3=if furnaceSource==role then Color3.fromRGB(104,85,48) else C.slot
 end
 local remaining=furnaceState.remaining
 progress.Size=UDim2.fromScale(if remaining>0 then math.clamp(1-remaining/6,0,1) else 0,1)
 burn.Size=UDim2.fromScale(math.clamp((remaining/6+furnaceState.energy)/2,0,1),1)
 furnaceStatus.Text=if remaining>0 then string.format("%s · %.1f s",if Furnace.input(furnaceState)=="wood" then "Carvão vegetal" elseif Furnace.input(furnaceState)=="abissalite" then "Produzindo vidro" else "Fundindo ferro",remaining) elseif furnaceState.output>=99 then "Saída cheia" elseif furnaceState.ore==0 then "Adicione madeira, minério ou Abissalite" else "Adicione combustível"
end
local freePanel=Instance.new("Frame"); freePanel.Size=UDim2.fromOffset(435,contentHeight-20); freePanel.Position=UDim2.fromOffset(465,83); freePanel.BackgroundTransparency=1; freePanel.Visible=false; freePanel.Parent=bag
label(freePanel,"CATÁLOGO LIVRE · Itens sem custo",UDim2.fromOffset(0,0),UDim2.fromOffset(435,25),16,C.gold)
local search=Instance.new("TextBox"); search.Size=UDim2.fromOffset(435,32); search.Position=UDim2.fromOffset(0,30); search.PlaceholderText="Pesquisar nome ou ID"; search.Text=""; search.ClearTextOnFocus=false; search.TextColor3=C.text; search.BackgroundColor3=C.slot; search.TextSize=14; search.Parent=freePanel; corner(search,4)
local catalog=Instance.new("ScrollingFrame"); catalog.Position=UDim2.fromOffset(0,70); catalog.Size=UDim2.new(1,0,1,-72); catalog.BackgroundTransparency=1; catalog.ScrollBarThickness=5; catalog.AutomaticCanvasSize=Enum.AutomaticSize.Y; catalog.CanvasSize=UDim2.new(); catalog.Parent=freePanel
local list=Instance.new("UIListLayout"); list.Padding=UDim.new(0,4); list.Parent=catalog
local CommandRules=require(RS:WaitForChild("CommandRules"))
local rows={}; local catalogBuilt=false
local function buildFreeCatalog()
 if catalogBuilt then return end; catalogBuilt=true
 local ids={}; for id in pairs(Items.Definitions) do table.insert(ids,id) end
table.sort(ids,function(a,b) return Items.Definitions[a].name<Items.Definitions[b].name end)
for _,id in ipairs(ids) do
 local def=Items.Definitions[id]
 local row=Instance.new("Frame"); row.Size=UDim2.new(1,-7,0,43); row.BackgroundColor3=C.base; row.Parent=catalog
 local view=Instance.new("ViewportFrame"); view.Size=UDim2.fromOffset(42,42); view.BackgroundTransparency=1; view.Parent=row
 renderModel(view,id)
 local name=label(row,def.name.." · "..id,UDim2.fromOffset(45,0),UDim2.new(1,-143,1,0),13); name.TextXAlignment=Enum.TextXAlignment.Left
 local add=button(row,"Adicionar",UDim2.new(1,-94,0,4),UDim2.fromOffset(91,35))
 add.Activated:Connect(function() if open and tab=="free" and player:GetAttribute("WildsGameMode")=="free" then remote:FireServer("freeGive",id) end end)
 rows[id]=row
end
end
search:GetPropertyChangedSignal("Text"):Connect(function()
 local q=CommandRules.plain(search.Text)
 for id,row in pairs(rows) do row.Visible=q=="" or CommandRules.plain(Items.Definitions[id].name):find(q,1,true)~=nil or id:find(q,1,true)~=nil or CommandRules.Legacy[tonumber(q) or -1]==id end
end)
refreshCraft=function()
 local near=player:GetAttribute("NearWorkbench")==true
 local nearAnvil=player:GetAttribute("NearAnvil")==true
 local stations={bench=near,anvil=nearAnvil,loom=player:GetAttribute("NearLoom")==true}
 if tab=="furnace" and not furnaceId then tab="bag"; furnaceSource=nil; source=false end
 furnaceTab.Visible=furnaceId~=nil; chestTab.Visible=chestId~=nil
 local free=player:GetAttribute("WildsGameMode")=="free"; freeTab.Visible=free
 if not free and tab=="free" then tab="bag" end
 local shown={bagTab,craftTab}; if furnaceId then table.insert(shown,furnaceTab) end; if chestTab.Visible then table.insert(shown,chestTab) end; if free then table.insert(shown,freeTab) end
 for i,b in ipairs(shown) do b.Position=UDim2.fromScale((i-1)/#shown,0); b.Size=UDim2.new(1/#shown,-4,1,0) end
 local chosen=Color3.fromRGB(65,96,77)
 bagTab.BackgroundColor3=if tab=="bag" then chosen else C.slot
 craftTab.BackgroundColor3=if tab=="craft" then chosen else C.slot
 furnaceTab.BackgroundColor3=if tab=="furnace" then chosen else C.slot
 chestTab.BackgroundColor3=if tab=="chest" then chosen else C.slot
 local machine=tab=="furnace"; local chestMode=tab=="chest"; local crafting=tab=="craft"
 bagRow.Visible=true; title.Visible=true; count.Visible=true; hint.Visible=true; divide.Visible=true; discard.Visible=not machine and not chestMode; transferButton.Visible=machine or chestMode
 gear.Visible=tab=="bag"; craft.Visible=crafting; furnacePanel.Visible=machine; freePanel.Visible=tab=="free"; if freePanel.Visible then buildFreeCatalog() end; freeTab.BackgroundColor3=if tab=="free" then chosen else C.slot
 if refreshChest then refreshChest(chestMode) end
 if chestMode then hint.Text="Arraste ou toque para transferir." end
 if machine then
  hint.Text=if source then "Escolha ingrediente ou combustível." elseif furnaceSource then "Escolha um espaço ou toque novamente para retirar." else "Toque ou arraste os itens para a fornalha."
  drawFurnace()
 end
 if crafting then
  local category=craft:GetAttribute("Category") or "all"
  for _,b in ipairs(craft.Filters:GetChildren()) do if b:IsA("TextButton") then b.BackgroundColor3=if b:GetAttribute("Category")==category then chosen else C.slot end end
  local bagState={slots=slots}; local visible=0
  local showUnavailable=craft:GetAttribute("ShowUnavailable")==true
  unavailable.Text=if showUnavailable then "Ocultar indisponíveis" else "Mostrar indisponíveis"
  unavailable.BackgroundColor3=if showUnavailable then chosen else C.slot
  for _,entry in pairs(recipeRows) do
   local recipe=entry.recipe
   local show,craftable=Inv.recipeStatus(Items,bagState,recipe,stations,showUnavailable)
   show=show and (category=="all" or category==entry.category)
   entry.row.LayoutOrder=entry.index+(if craftable then 0 else 1000)
   entry.row.Visible=show
   if show then
    visible+=1
    if not entry.loaded then renderModel(entry.view,recipe.output); entry.loaded=true end
    local costs={}; local enough=true

    for id,n in pairs(recipe.cost) do
     local have=Inv.amount(bagState,id); local met=have>=n
     if not met then enough=false end
     local name=Language.text(Items.Definitions[id].name)
     name=name:gsub("&","&amp;"):gsub("<","&lt;"):gsub(">","&gt;")
     table.insert(costs,{name=name,text='<font color="'..(if met then "#A9DC91" else "#F0A28D")..'">'..name.." "..have.."/"..n..'</font>'})
    end
    table.sort(costs,function(a,b) return a.name<b.name end)
    local parts={}; for _,cost in ipairs(costs) do parts[#parts+1]=cost.text end
    entry.cost.Text=table.concat(parts,"  •  ")
    local stationReady=true
    local ok=craftable
    entry.station.TextColor3=if stationReady then C.gold else Color3.fromRGB(232,160,139)
    entry.cost.TextColor3=C.muted
    entry.button.BackgroundColor3=if ok then Color3.fromRGB(79,105,58) else C.base
    entry.button.Text=if ok then "Fabricar" elseif enough then "Inventário cheio." else "Faltam itens"
   end
  end
  craft.RecipeList.Empty.Visible=visible==0
  craft.RecipeCount.Text=tostring(visible).." / "..#Recipes
 end
end
local chestPanel=Instance.new("Frame"); chestPanel.Size=UDim2.fromOffset(435,174); chestPanel.Position=UDim2.fromOffset(465,108); chestPanel.BackgroundTransparency=1; chestPanel.Visible=false; chestPanel.Parent=bag
local chestTitle=label(chestPanel,"Baú selecionado",UDim2.fromOffset(0,-25),UDim2.fromOffset(435,22),14,C.gold); chestTitle.TextXAlignment=Enum.TextXAlignment.Left
local chestCells={}
for i=1,27 do
 local col,row=(i-1)%9,math.floor((i-1)/9)
 local b=button(chestPanel,"",UDim2.new(col/9,2,0,row*49),UDim2.new(1/9,-4,0,45))
 local view=Instance.new("ViewportFrame"); view.Size=UDim2.new(1,-3,1,-4); view.BackgroundTransparency=1; view.Parent=b
 local qty=label(b,"",UDim2.new(0,2,1,-15),UDim2.new(1,-4,0,14),11); qty.TextXAlignment=Enum.TextXAlignment.Right
 chestCells[i]={button=b,view=view,qty=qty}
 b.Activated:Connect(function()
  if pending or not chestId or tab~="chest" or os.clock()<suppressUntil then return end
  if source then request("chest",chestId,{from=source,to=i,deposit=true,half=split}); source=false; chestSource=nil; split=false; refresh()
  elseif chestSource and chestSource~=i then request("chest",chestId,{from=chestSource,to=i,internal=true,half=split}); chestSource=nil; split=false; refresh()
  elseif chestSlots and chestSlots[i] then
   if chestSource==i or UIS:IsKeyDown(Enum.KeyCode.LeftShift) then request("chest",chestId,{from=i,deposit=false,half=split}); chestSource=nil; split=false else chestSource=i end; refresh()
  end
 end)
end
refreshChest=function(visible)
 chestPanel.Visible=visible
 if not visible then return end
 for i,c in ipairs(chestCells) do
  local s=chestSlots and chestSlots[i]; local id=s and s.id or nil
  if id~=c.id then renderModel(c.view,id); c.id=id end
  c.qty.Text=if s then tostring(s.n) else ""; c.button.BackgroundColor3=if chestSource==i then Color3.fromRGB(104,85,48) else C.slot
 end
end
local function switchTab(t)
 tab=t; source=false; furnaceSource=nil; chestSource=nil; split=false; pointer=nil; refresh()
end
bagTab.Activated:Connect(function() switchTab("bag") end)
freeTab.Activated:Connect(function() if player:GetAttribute("WildsGameMode")=="free" then switchTab("free") end end)
player:GetAttributeChangedSignal("WildsGameMode"):Connect(refresh)
craftTab.Activated:Connect(function() switchTab("craft"); craft.RecipeList.CanvasPosition=Vector2.zero end)
furnaceTab.Activated:Connect(function() if furnaceId then switchTab("furnace") end end)
chestTab.Activated:Connect(function() if chestId then switchTab("chest"); remote:FireServer("chestRead",chestId) end end)
player:GetAttributeChangedSignal("NearWorkbench"):Connect(refresh)
player:GetAttributeChangedSignal("NearAnvil"):Connect(refresh)
player:GetAttributeChangedSignal("NearLoom"):Connect(refresh)
for key,g in pairs(gearCells) do
 g.cell.Activated:Connect(function()
  if not open or tab~="bag" or pending or os.clock()<suppressUntil then return end
  if source and slots[source] then
   local d=Items.Definitions[slots[source].id]
   if not Items.canEquip(slots[source].id,key) then showNotice("Equipamento incompatível."); return end
   request("equipArmor",source,key); source=false; split=false; refresh()
  elseif gearState[key] then
   local free=false; for i=1,Items.Slots do if not slots[i] then free=true; break end end
   if free then request("unequipArmor",key,false) else showNotice("Inventário cheio.") end
  end
 end)
end
local function move(a,b)
 if pending then return end
 if a~=b then request(if split then "split" else "move",a,b) end
 source=false; split=false; refresh()
end
divide.Activated:Connect(function()
 if (source and slots[source] and slots[source].n>1) or furnaceSource or (chestSource and chestSlots and chestSlots[chestSource] and chestSlots[chestSource].n>1) then split=not split; refresh() else showNotice("Selecione uma pilha com pelo menos 2 itens.") end
end)
discard.Activated:Connect(function()
 if source and not pending then
  request("discard",source,false)
  source=false; split=false; refresh()
 end
end)
transferButton.Activated:Connect(function()
 if tab=="chest" and chestId and not pending then
  if chestSource then request("chest",chestId,{from=chestSource,deposit=false,half=split}) elseif source then request("chest",chestId,{from=source,deposit=true,half=split}) end
  source=false; chestSource=nil; split=false; refresh()
 elseif tab=="furnace" and furnaceSource then transfer(furnaceSource,false,false) end
end)
local function point(input)
 if input.UserInputType==Enum.UserInputType.MouseButton1 then return UIS:GetMouseLocation() end
 return Vector2.new(input.Position.X,input.Position.Y)
end
local function inCell(pos)
 for i,c in ipairs(cells) do
  if i<=9 or open then
   local a,b=c.cell.AbsolutePosition,c.cell.AbsoluteSize
   if pos.X>=a.X and pos.X<=a.X+b.X and pos.Y>=a.Y and pos.Y<=a.Y+b.Y then return i end
  end
 end
end
local ghost=label(gui,"",UDim2.fromOffset(0,0),UDim2.fromOffset(125,31),12)
ghost.BackgroundTransparency=.15; ghost.BackgroundColor3=C.base; ghost.Visible=false; ghost.ZIndex=25; corner(ghost,6)
local function activate(i)
 if os.clock()<suppressUntil or not ready() or revision<0 then return end
 if not open then
  if i<=9 then request("select",i,false) end
 elseif tab=="furnace" and furnaceSource then transfer(furnaceSource,i,false)
 elseif tab=="chest" then
  if pending then return end
  if chestSource then request("chest",chestId,{from=chestSource,to=i,deposit=false}); chestSource=nil
  elseif source and source~=i then move(source,i)
  elseif source==i or (slots[i] and UIS:IsKeyDown(Enum.KeyCode.LeftShift)) then request("chest",chestId,{from=i,deposit=true}); source=false
  elseif slots[i] then source=i end; refresh()
 elseif source then
  if source==i then source=false; split=false; refresh() else move(source,i) end
 elseif slots[i] then source=i; SFX.play("select"); refresh() end
end
for i,c in ipairs(cells) do
 c.cell:SetAttribute("WildsSpecialSFX",true)
 c.cell.Activated:Connect(function() task.defer(activate,i) end)
 c.cell.InputBegan:Connect(function(input)
  if not open or not slots[i] or not ready() then return end
  if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
  if pointer then return end
  pointer={input=input,index=i,initial=point(input)}
 end)
end
for i,cell in ipairs(chestCells) do
 cell.button.InputBegan:Connect(function(input)
  if not open or tab~="chest" or pending or pointer or not chestSlots or not chestSlots[i] then return end
  if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
  pointer={input=input,chestIndex=i,initial=point(input),item=chestSlots[i].id}
 end)
end
for role,cell in pairs(furnaceCells) do
 cell.button.InputBegan:Connect(function(input)
  if not open or tab~="furnace" or not furnaceState or pending or pointer then return end
  if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
  local id,n=Furnace.item(furnaceState,role)
  if id and n>0 then pointer={input=input,role=role,initial=point(input),item=id} end
 end)
end
UIS.InputChanged:Connect(function(input)
 if not pointer or not open or (not pointer.role and not pointer.chestIndex and not slots[pointer.index]) then return end
 if input~=pointer.input and not (pointer.input.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement) then return end
 local p=if input.UserInputType==Enum.UserInputType.MouseMovement then UIS:GetMouseLocation() else point(input)
 if (p-pointer.initial).Magnitude>9 then
  pointer.drag=true
  suppressUntil=os.clock()+.20
  ghost.Text=Items.Definitions[pointer.item or slots[pointer.index].id].name
  ghost.Position=UDim2.fromOffset(p.X+8,p.Y+8); ghost.Visible=true
 end
end)
UIS.InputEnded:Connect(function(input)
 if not pointer then return end
 local mouse=pointer.input.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseButton1
 if input~=pointer.input and not mouse then return end
 local p=pointer; pointer=nil; ghost.Visible=false
 if not p.drag then return end
 suppressUntil=os.clock()+.20
 local pos=point(input)
 if p.chestIndex and chestId and tab=="chest" then
  for i,c in ipairs(chestCells) do local a,b=c.button.AbsolutePosition,c.button.AbsoluteSize; if pos.X>=a.X and pos.X<=a.X+b.X and pos.Y>=a.Y and pos.Y<=a.Y+b.Y then request("chest",chestId,{from=p.chestIndex,to=i,internal=true}); chestSource=nil; return end end
  local dest=inCell(pos); if dest then request("chest",chestId,{from=p.chestIndex,to=dest,deposit=false}); chestSource=nil end; return
 end
 if p.role then
  local dest=inCell(pos)
  if dest then transfer(p.role,dest,false) end
  return
 end
 if tab=="chest" and chestId then
  for i,c in ipairs(chestCells) do local a,b=c.button.AbsolutePosition,c.button.AbsoluteSize; if pos.X>=a.X and pos.X<=a.X+b.X and pos.Y>=a.Y and pos.Y<=a.Y+b.Y then request("chest",chestId,{from=p.index,to=i,deposit=true}); return end end
 end
 if tab=="furnace" then
  for role,cell in pairs(furnaceCells) do
   local a,b=cell.button.AbsolutePosition,cell.button.AbsoluteSize
   if pos.X>=a.X and pos.X<=a.X+b.X and pos.Y>=a.Y and pos.Y<=a.Y+b.Y then transfer(role,p.index,true); return end
  end
 end
 if tab=="bag" and slots[p.index] then
  for key,g in pairs(gearCells) do local a,b=g.cell.AbsolutePosition,g.cell.AbsoluteSize
   if pos.X>=a.X and pos.X<=a.X+b.X and pos.Y>=a.Y and pos.Y<=a.Y+b.Y then
    if Items.canEquip(slots[p.index].id,key) then request("equipArmor",p.index,key); source=false; split=false; refresh() else showNotice("Equipamento incompatível.") end; return
   end
  end
 end
 local dest=inCell(pos)
 if dest and dest~=p.index and slots[p.index] then move(p.index,dest) end
end)
local function targetAt(screen)
 local cam=workspace.CurrentCamera
 if not cam then return nil end
 local ray=cam:ViewportPointToRay(screen.X,screen.Y)
 local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Exclude; params.FilterDescendantsInstances=player.Character and {player.Character} or {}
 local hit=workspace:Raycast(ray.Origin,ray.Direction*90,params)
 local node=hit and hit.Instance
 while node and node~=workspace do
  if node:IsA("Model") and (node.Name:sub(1,5)=="Tree_" or node:GetAttribute("SacredTree") or node:GetAttribute("BerryBush") or node:GetAttribute("BeeHive") or node:GetAttribute("OreKind") or node:GetAttribute("CreatureKind") or (Players:GetPlayerFromCharacter(node) and node~=player.Character)) then return node end
  node=node.Parent
 end
end
local Combat=require(RS:WaitForChild("CombatRules"))
local lastSwing=-10
local ammoPreference=nil
local ammoRevision=-math.huge; local ammoTotals={}
local function ammoCount(id)
 if ammoRevision~=revision then ammoRevision=revision; table.clear(ammoTotals); for _,s in ipairs(slots) do if s then ammoTotals[s.id]=(ammoTotals[s.id] or 0)+s.n end end end
 return ammoTotals[id] or 0
end
local function chosenAmmo()
 if ammoPreference and ammoCount(ammoPreference)>0 then return ammoPreference end
 for _,id in ipairs(Items.Arrows) do if ammoCount(id)>0 then return id end end
end
local ammoButton=button(gui,"",UDim2.new(.5,-100,1,-108),UDim2.fromOffset(200,30)); ammoButton.Visible=false
local function cycleAmmo()
 if player.Character and player.Character:GetAttribute("WildsCrossbowReadyAt") and slots[selected] and slots[selected].id=="wood_crossbow" then return end
 local current=chosenAmmo(); local i=table.find(Items.Arrows,current) or 0
 for n=1,#Items.Arrows do local id=Items.Arrows[(i+n-1)%#Items.Arrows+1]; if ammoCount(id)>0 then ammoPreference=id; break end end
end
ammoButton.Activated:Connect(cycleAmmo)
Run.RenderStepped:Connect(function() local s=slots[selected]; ammoButton.Visible=ready() and not open and s and Items.Definitions[s.id] and Items.Definitions[s.id].ranged or false; if ammoButton.Visible then if s.id=="tree_launcher" then ammoButton.Text="Madeira ×"..ammoCount("wood"); return end; local ch=player.Character; local readyAt=ch and ch:GetAttribute("WildsCrossbowReadyAt"); local cross=s.id=="wood_crossbow"; local id=if cross and readyAt then ch:GetAttribute("WildsBowAmmo") else chosenAmmo(); local prefix=if cross then (if not readyAt then "Carregar · " elseif workspace:GetServerTimeNow()<readyAt then "Carregando... · " else "Disparar · ") else ""; ammoButton.Text=prefix..(if id and Items.Definitions[id] then Items.Definitions[id].name.." ×"..ammoCount(id)..(if UIS.TouchEnabled or readyAt then "" else " [Q]") else "Sem flechas") end end)
local function attack(target,screen)
 if not ready() or open then return end
 if not slots[selected] then return end
 local d=Items.Definitions[slots[selected].id]
 if player.Character and player.Character:GetAttribute("WildsEatingAt") then return end
 if d.ranged or d.magic or d.summon then
  local factor=player:GetAttribute("WildsAttackFactor") or 1
  local launcher=slots[selected].id=="tree_launcher"
  local ammo=if launcher then (if ammoCount("wood")>0 then "wood" else nil) elseif d.ranged then chosenAmmo() else nil
  if d.ranged and not ammo then showNotice(if launcher then "Sem madeira." else "Sem flechas."); return end
  local cooldown=d.interval or (if d.summon then Items.Bee.Interval elseif d.magic then Items.Magic.Interval else Items.bowConfig(ammo,slots[selected].id).Cooldown)
  if os.clock()-lastSwing<cooldown/factor then return end
  if d.crossbow and player.Character then local at=player.Character:GetAttribute("WildsCrossbowReadyAt"); if type(at)=="number" and workspace:GetServerTimeNow()<at then return end end
  local cam=workspace.CurrentCamera; if not cam then return end
  local ray=if screen then cam:ViewportPointToRay(screen.X,screen.Y) else nil
  local dir=if ray then ray.Direction else cam.CFrame.LookVector
  local hr=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  if ray and hr then
   local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={player.Character}; q.IgnoreWater=true
   local hit=workspace:Raycast(ray.Origin,ray.Direction*180,q); local at=if hit then hit.Position else ray.Origin+ray.Direction*180
   local delta=at-(hr.Position+Vector3.new(0,1.1,0)); if delta.Magnitude>.1 then dir=delta.Unit end
  end
  lastSwing=os.clock(); local ch=player.Character; if ch then ch:SetAttribute("LocalSwordStart",nil) end
  remote:FireServer("attack",target,dir,ammo); return
 end
 if d.slam then
  if os.clock()-lastSwing<Items.Maul.Cooldown/(player:GetAttribute("WildsAttackFactor") or 1) then return end
  local cam=workspace.CurrentCamera; if not cam then return end
  local dir=if screen then cam:ViewportPointToRay(screen.X,screen.Y).Direction else cam.CFrame.LookVector
  lastSwing=os.clock(); remote:FireServer("attack",target,dir); return
 end
 local factor=if d.kind~="weapon" and player.Character and player.Character:GetAttribute("WildsExcavationGloves") then Items.Accessory.ToolMultiplier else 1
 if os.clock()-lastSwing<(if d.kind=="weapon" then Items.meleeInterval(d) else .75)/(player:GetAttribute("WildsAttackFactor") or 1)/factor then return end
 if not d.tier and d.model~="axe" and d.model~="stone_axe" and d.model~="iron_axe" and d.kind~="weapon" and not (target and (target:GetAttribute("BerryBush") or target:GetAttribute("BeeHive")) and d.kind=="tool") then return end
 lastSwing=os.clock()
 local cam=workspace.CurrentCamera
 local dir=cam and (if screen then cam:ViewportPointToRay(screen.X,screen.Y).Direction else cam.CFrame.LookVector)
 if d.kind=="weapon" then
  local hr=player.Character and player.Character:FindFirstChild("HumanoidRootPart"); if hr then dir=hr.CFrame.LookVector end
 end
 if d.kind=="weapon" then
  local ch=player.Character; if ch then ch:SetAttribute("LocalSwordItem",slots[selected].id); ch:SetAttribute("LocalSwordStart",workspace:GetServerTimeNow()); ch:SetAttribute("LocalSwordAim",dir); ch:SetAttribute("LocalSwordSide",if ch:GetAttribute("LocalSwordSide")==1 then -1 else 1) end
 else
  local ch=player.Character; if ch then ch:SetAttribute("LocalSwordStart",nil) end
 end
 remote:FireServer("attack",target,dir)
end
local rotation=0
local inverted=false
RS:WaitForChild("FreeModeEvent").OnClientEvent:Connect(function(action) if action=="invert" then inverted=not inverted end end)
local preview,placementPoint
local rotateButton=button(gui,"Girar 15° [R]",UDim2.new(.5,-65,1,-120),UDim2.fromOffset(130,32))
local invertButton=button(gui,"Inverter [X]",UDim2.new(.5,70,1,-120),UDim2.fromOffset(105,32)); invertButton.Visible=false
invertButton.Activated:Connect(function() inverted=not inverted end)
rotateButton.Visible=false
rotateButton.Activated:Connect(function() rotation=(rotation+1)%24 end)
local function placing() return ready() and not open and slots[selected] and BuildModels.sizes[slots[selected].id]~=nil end
local function getPoint(screen)
 local cam=workspace.CurrentCamera
 if not cam then return nil end
 local ray=cam:ViewportPointToRay(screen.X,screen.Y)
 local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Exclude; params.FilterDescendantsInstances=player.Character and {player.Character} or {}
 local hit=workspace:Raycast(ray.Origin,ray.Direction*90,params)
 return hit
end
local function aimedScreen()
 local cam=workspace.CurrentCamera
 return if UIS.TouchEnabled and cam then cam.ViewportSize*.5 else UIS:GetMouseLocation()
end
local lastPreview=0
Run.RenderStepped:Connect(function()
 if not placing() then
  if preview then preview:Destroy(); preview=nil end
  rotateButton.Visible=false; invertButton.Visible=false; placementPoint=nil; return
 end
 rotateButton.Visible=true
 if os.clock()-lastPreview<.08 then return end
 lastPreview=os.clock()
 local kind=slots[selected].id
 invertButton.Visible=BuildModels.canonical(kind)=="wood_triangle"
 if preview and preview:GetAttribute("PreviewKind")~=kind then preview:Destroy(); preview=nil end
 if not preview then
  preview=Models.make(kind,true); preview.Name="StationPreview"; preview:SetAttribute("PreviewKind",kind)
  for _,p in ipairs(preview:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.Transparency=.5; p.Material=Enum.Material.SmoothPlastic end end
  preview.Parent=workspace
 end
 local hit=getPoint(aimedScreen())
 local c=hit and BuildRules.candidate(player.Character,kind,hit,rotation,inverted,player:GetAttribute("WildsLayer") or "surface")
 placementPoint=c and hit.Position or nil
 if not hit then
  for _,p in ipairs(preview:GetDescendants()) do if p:IsA("BasePart") then p.Transparency=1 end end
 else
  -- Recreate only if inversion changes: avoid repeatedly rolling the same model.
  if preview:GetAttribute("InvertedPreview")~=(inverted and BuildModels.canonical(kind)=="wood_triangle") then
   preview:Destroy(); preview=Models.make(kind,true); preview.Name="StationPreview"; preview:SetAttribute("PreviewKind",kind); preview:SetAttribute("InvertedPreview",inverted and BuildModels.canonical(kind)=="wood_triangle")
   if inverted and BuildModels.canonical(kind)=="wood_triangle" then BuildRules.apply(preview,{p=Vector3.zero,angle=0,inverted=true}) end
   preview.Parent=workspace
  end
  preview:PivotTo(if c then BuildRules.frame(c) else CFrame.new(hit.Position)*CFrame.Angles(0,rotation*math.pi/12,0))
  if BuildModels.isFence(kind) then
   local signature=if c then tostring(c.p)..":"..tostring(c.angle) else ""
   if preview:GetAttribute("FencePreview")~=signature then BuildRules.fencePreview(preview,c,kind); preview:SetAttribute("FencePreview",signature) end
  end
  if BuildModels.canonical(kind)=="wood_foundation" then
   local signature=if c then tostring(c.p)..":"..tostring(c.angle)..":"..tostring(c.support) else ""
   if c and not c.support then
    if preview:GetAttribute("SupportPreview")~=signature then BuildRules.extendFoundation(preview,c,player:GetAttribute("WildsLayer") or "surface"); preview:SetAttribute("SupportPreview",signature) end
   else preview:SetAttribute("SupportPreview",nil); for _,p in ipairs(preview:GetChildren()) do if p.Name=="FoundationExtension" then p:Destroy() end end end
  end
  for _,p in ipairs(preview:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.Transparency=.47; p.Color=if c then Color3.fromRGB(85,202,114) else Color3.fromRGB(216,84,73) end end
 end
end)
local foodButton=button(gui,"Usar [F]",UDim2.new(1,-116,1,-152),UDim2.fromOffset(104,38)); foodButton.Visible=false
local function actionLayout()
 if UIS.TouchEnabled then
  local sz=gui.AbsoluteSize; local v=HUD.mobile(sz.X,sz.Y)
  root.Size=UDim2.fromOffset(v.hotbarWidth,v.hotbarHeight); root.Position=UDim2.new(.5,0,1,-8)
  bagButton.Size=UDim2.fromOffset(76,26); bagButton.Position=UDim2.new(1,-76,0,-28); bagButton.TextSize=11; bagButton.Text=if open then "Fechar" else "Mochila"
  itemName.Size=UDim2.new(1,-83,0,23); itemName.Position=UDim2.fromOffset(0,-26); itemName.TextSize=11; itemName.TextWrapped=false; itemName.TextTruncate=Enum.TextTruncate.AtEnd
  notice.TextSize=11; notice.Position=UDim2.new(.23,0,.13,0); notice.Size=UDim2.new(.54,0,0,29)
  ammoButton.TextSize=10; ammoButton.Size=UDim2.fromOffset(142,25); ammoButton.Position=UDim2.new(.5,-71,1,-(v.hotbarHeight+38))
  foodButton.TextSize=11; foodButton.Size=UDim2.fromOffset(70,32); foodButton.Position=UDim2.new(1,-147,1,-HUD.controlBottom(sz.Y)-40)
 end
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(actionLayout); actionLayout()
local cookLabel=label(gui,"",UDim2.new(.5,-112,1,-126),UDim2.fromOffset(224,24),12,C.gold); cookLabel.Visible=false
local heldUse=false; local useInput; local cookStart=nil; local cookedReady=false
local endUse
local function beginUse(input)
 if heldUse then if cookStart then endUse() end; return end
 if not ready() or open or pending then return end
 local slot=slots[selected]; if not slot or Items.Definitions[slot.id].kind~="food" then return end
 if Items.Definitions[slot.id].hunger then remote:FireServer("useFood"); return end
 heldUse=true; useInput=input; remote:FireServer("useFood")
 task.delay(1,function() if heldUse and useInput==input and not cookStart then endUse() end end)
end
endUse=function()
 if heldUse then remote:FireServer("cookStop") end
 heldUse=false; useInput=nil; cookStart=nil; cookLabel.Visible=false
end
foodButton.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then beginUse(input) end end)
UIS.InputEnded:Connect(function(input) if input==useInput or input.KeyCode==Enum.KeyCode.F or input.UserInputType==Enum.UserInputType.MouseButton2 then endUse() end end)
local keep=0
Run.RenderStepped:Connect(function()
 local slot=slots[selected]; local food=slot and Items.Definitions[slot.id].kind=="food"
 foodButton.Visible=ready() and not open and (food or heldUse)
 local eatingAt=player.Character and player.Character:GetAttribute("WildsEatingAt")
 foodButton.Text=if eatingAt then "Comendo..." elseif heldUse and cookStart then "Soltar" elseif heldUse then "Aguardando..." elseif slot and Items.Definitions[slot.id].hunger then (if UIS.TouchEnabled then "Comer" else "Comer [F]") else (if UIS.TouchEnabled then "Usar" else "Usar [F]")
 foodButton.Active=not eatingAt
 if heldUse and (not ready() or open or (not food and not cookStart)) then endUse() end
 if heldUse and os.clock()-keep>.25 then keep=os.clock(); remote:FireServer("cookKeep") end
 if cookStart then
  local elapsed=os.clock()-cookStart
  cookLabel.Visible=ready() and not open
  cookLabel.Text=if cookedReady then string.format("Solte! %.1f s para queimar",math.max(0,8-elapsed)) else string.format("Cozinhando... %.1f / 5 s",math.min(5,elapsed))
 elseif type(eatingAt)=="number" then
  cookLabel.Visible=ready() and not open
  cookLabel.Text="Comendo..."
 else cookLabel.Visible=false end
end)
local confirmationGui=Instance.new("ScreenGui"); confirmationGui.Name="DemolitionConfirmation"; confirmationGui.ResetOnSpawn=false; confirmationGui.IgnoreGuiInset=true; confirmationGui.DisplayOrder=60; confirmationGui.Enabled=false; confirmationGui.Parent=player:WaitForChild("PlayerGui")
local dim=Instance.new("TextButton"); dim.Text=""; dim.AutoButtonColor=false; dim.Size=UDim2.fromScale(1,1); dim.BackgroundColor3=Color3.fromRGB(8,18,14); dim.BackgroundTransparency=.36; dim.BorderSizePixel=0; dim.Modal=true; dim.Parent=confirmationGui
local dialog=Instance.new("Frame"); dialog.AnchorPoint=Vector2.new(.5,.5); dialog.Position=UDim2.fromScale(.5,.5); dialog.Size=UDim2.new(.83,0,0,170); dialog.BackgroundColor3=C.base; dialog.BorderSizePixel=0; dialog.Parent=dim; corner(dialog,6); stroke(dialog,C.edge,1)
local max=Instance.new("UISizeConstraint"); max.MaxSize=Vector2.new(420,170); max.Parent=dialog
local confirmHeading=label(dialog,"Desmontar construção?",UDim2.fromOffset(12,8),UDim2.new(1,-24,0,28),18,C.gold)
local confirmKind=label(dialog,"",UDim2.fromOffset(12,39),UDim2.new(1,-24,0,22),15,C.text)
local confirmText=label(dialog,"A construção e os itens armazenados cairão no chão.",UDim2.fromOffset(12,64),UDim2.new(1,-24,0,42),12,C.muted)
local cancelDemolish=button(dialog,"Cancelar",UDim2.new(0,12,1,-51),UDim2.new(.5,-18,0,38))
local acceptDemolish=button(dialog,"Desmontar",UDim2.new(.5,6,1,-51),UDim2.new(.5,-18,0,38),Color3.fromRGB(125,63,48))
local highlight=Instance.new("Highlight"); highlight.Name="DemolitionTarget"; highlight.DepthMode=Enum.HighlightDepthMode.Occluded; highlight.FillColor=Color3.fromRGB(220,92,70); highlight.FillTransparency=.75; highlight.OutlineColor=Color3.fromRGB(255,168,132); highlight.Enabled=false; highlight.Parent=workspace
local confirmToken
local function dismissDemolition(cancel)
 local token=confirmToken; confirmToken=nil; confirmationGui.Enabled=false; highlight.Enabled=false; highlight.Adornee=nil
 if cancel and token then remote:FireServer("demolishCancel") end
end
cancelDemolish.Activated:Connect(function() dismissDemolition(true) end)
acceptDemolish.Activated:Connect(function()
 if pending or not confirmToken then return end
 local token=confirmToken; dismissDemolition(false); request("demolishConfirm",token,false)
end)
local function useWorld(screen)
 if confirmToken or not ready() or open then return end
 local clicked=getPoint(screen)
 local target=targetAt(screen); local slot=slots[selected]; local def=slot and Items.Definitions[slot.id]
 if target and target:GetAttribute("SacredTree") then remote:FireServer("sacred",target); return end
 if def and (def.ranged or def.slam or def.magic or def.summon) then attack(target,screen); return end
 if target and (target:GetAttribute("BerryBush") or target:GetAttribute("BeeHive")) and def and (def.kind=="tool" or def.kind=="weapon") then attack(target,screen); return end
 if slots[selected] and slots[selected].id=="glass" then
  if clicked then local m=BuildRules.owner(clicked.Instance); if m and m:GetAttribute("BuildKind")=="wood_window" then request("glaze",clicked.Position,m) else showNotice("Selecione uma parede com janela.") end end
  return
 end
 if clicked then
  local node=clicked.Instance
  while node and node~=workspace do
   if node:IsA("Model") and node:GetAttribute("BuildKind")=="chest" then
    if not (slots[selected] and BuildModels.isHammer(slots[selected].id)) then remote:FireServer("chestOpen",clicked.Position); return end
    break
   end
   node=node.Parent
  end
 end
 if slots[selected] and (slots[selected].id=="tree_seed" or slots[selected].id=="strange_miniature") then
  if clicked then request("plantSeed",clicked.Position,false) end
  return
 end
 if placing() then
  local hit=getPoint(if UIS.TouchEnabled then aimedScreen() else screen)
  if hit and BuildRules.candidate(player.Character,slots[selected].id,hit,rotation,inverted,player:GetAttribute("WildsLayer") or "surface") then request("place",hit.Position,{step=rotation,inverted=inverted}); rotation=0
  else showNotice("Encaixe inválido.") end
 elseif slots[selected] and BuildModels.isHammer(slots[selected].id) then
  if not clicked then return end
  if clicked.Instance:GetAttribute("WildsStumpId") then request("clearStump",clicked.Position,clicked.Instance); return end
  local model=BuildRules.owner(clicked.Instance)
  if not model then
   local folder=workspace:FindFirstChild("PlacedBenches"); local node=clicked.Instance
   while folder and node and node~=folder do if node:IsA("Model") and node.Parent==folder then model=node; break end; node=node.Parent end
  end
  if model then request("demolish",clicked.Position,model) end
 else attack(targetAt(screen),screen) end
end
UIS.TouchTapInWorld:Connect(function(pos,processed)
 if not processed and not open and not inCell(pos) then useWorld(pos) end
end)
local keyMap={[Enum.KeyCode.One]=1,[Enum.KeyCode.Two]=2,[Enum.KeyCode.Three]=3,[Enum.KeyCode.Four]=4,[Enum.KeyCode.Five]=5,[Enum.KeyCode.Six]=6,[Enum.KeyCode.Seven]=7,[Enum.KeyCode.Eight]=8,[Enum.KeyCode.Nine]=9}
UIS.InputBegan:Connect(function(input,processed)
 if confirmToken then if input.KeyCode==Enum.KeyCode.Escape then dismissDemolition(true) end; return end
 if processed or UIS:GetFocusedTextBox() or not ready() then return end
 if input.KeyCode==Enum.KeyCode.E then endUse(); toggle(); return end
 if input.KeyCode==Enum.KeyCode.Q and not open and slots[selected] and Items.Definitions[slots[selected].id] and Items.Definitions[slots[selected].id].ranged then cycleAmmo(); return end
 if not open and (input.KeyCode==Enum.KeyCode.F or input.UserInputType==Enum.UserInputType.MouseButton2) then beginUse(input); return end
 if input.KeyCode==Enum.KeyCode.R and placing() then
  local step=if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then 6 else 1
  rotation=(rotation+(if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then -step else step))%24; return
 end
 if input.KeyCode==Enum.KeyCode.X and placing() then inverted=not inverted; return end
 local slot=keyMap[input.KeyCode]
 if slot and not open then request("select",slot,false); return end
 if input.UserInputType==Enum.UserInputType.MouseButton1 and not open and not inCell(point(input)) then useWorld(UIS:GetMouseLocation()) end
end)
remote.OnClientEvent:Connect(function(kind,a,b,c,ack,gearData)
 if kind=="state" then
  if c>=revision and (not pending or ack==requestId) then
   slots,selected,revision=a,b,c; if type(gearData)=="table" then gearState=gearData end; pending=false; predictedFurnace=nil; refresh()
   if queuedSelection then local nextSlot=queuedSelection; queuedSelection=nil; if nextSlot~=selected then request("select",nextSlot,false) end end
  end
 elseif kind=="demolishConfirm" then
  if ready() and not open and slots[selected] and BuildModels.isHammer(slots[selected].id) and typeof(c)=="Instance" and c.Parent then
   confirmToken=a; confirmKind.Text=Items.Definitions[b] and Items.Definitions[b].name or tostring(b); highlight.Adornee=c; highlight.Enabled=true; confirmationGui.Enabled=true
   task.delay(20,function() if confirmToken==a then dismissDemolition(true) end end)
  else remote:FireServer("demolishCancel") end
 elseif kind=="chestOpen" then
  if ready() and type(a)=="string" and type(b)=="table" then
   local ok,err=pcall(function()
    chestId=a; chestSlots=ChestRules.copy(b); chestSource=nil; tab="chest"
    setOpen(true); gui.Enabled=true; refresh()
   end)
   if not ok then
    warn("Chest UI:",err)
    setOpen(false); gui.Enabled=ready(); showNotice("Não foi possível abrir o baú. Tente novamente.")
   end
  else remote:FireServer("chestClose") end
 elseif kind=="chestState" then
  if a==chestId then
   chestSlots=if type(b)=="table" then ChestRules.copy(b) else nil
   if not chestSlots then setOpen(false); showNotice("Baú fora de alcance.") end
   refresh()
  end
 elseif kind=="furnace" then
  local changed=a~=furnaceId
  if changed then furnaceSource=nil; source=false; predictedFurnace=nil end
  furnaceId=a
  if not predictedFurnace or changed then furnaceState=b end
  if open then
   if changed then refresh() elseif tab=="furnace" then drawFurnace() end
  end
 elseif kind=="cookStart" then if heldUse then cookStart=os.clock(); cookedReady=false else remote:FireServer("cookStop") end
 elseif kind=="cookReady" then cookedReady=true; SFX.play("craftReady")
 elseif kind=="cookEnd" then heldUse=false; useInput=nil; cookStart=nil; cookLabel.Visible=false
 elseif kind=="crafted" then
  local flash=Instance.new("UIStroke"); flash.Color=Color3.fromRGB(149,230,171); flash.Thickness=2; flash.Parent=craft
  Tween:Create(flash,TweenInfo.new(.35),{Transparency=1}):Play(); task.delay(.4,function() flash:Destroy() end)
 elseif kind=="notice" then showNotice(a)
 elseif kind=="hit" and typeof(a)=="Instance" and a.Parent then
  local trunk=a:FindFirstChild("Trunk") or a.PrimaryPart
  if not trunk then return end
  local old=trunk:FindFirstChild("HitFeedback"); if old then old:Destroy() end
  local billboard=Instance.new("BillboardGui"); billboard.Name="HitFeedback"; billboard.Adornee=trunk
  billboard.Size=UDim2.fromOffset(110,26); billboard.StudsOffset=Vector3.new(0,1,0); billboard.AlwaysOnTop=true; billboard.Parent=trunk
  local l=label(billboard,if b>0 then tostring(b).."/"..tostring((Ore.Defs[a:GetAttribute("OreKind") or ""] or {hp=a:GetAttribute("TreeHealth") or (if a:GetAttribute("BeeHive") then 6 else 10)}).hp) else "QUEBRADO",UDim2.fromScale(0,0),UDim2.fromScale(1,1),16,C.gold)
  l.TextStrokeTransparency=.12
  local particles=Instance.new("ParticleEmitter")
  particles.Rate=0; particles.Lifetime=NumberRange.new(.2,.45); particles.Speed=NumberRange.new(4,9)
  particles.Color=if a:GetAttribute("OreKind") then ColorSequence.new(Color3.fromRGB(104,109,105),Color3.fromRGB(185,190,179)) else ColorSequence.new(Color3.fromRGB(158,111,60),Color3.fromRGB(211,177,114))
  particles.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.22),NumberSequenceKeypoint.new(1,0)})
  particles.SpreadAngle=Vector2.new(140,140); particles.Acceleration=Vector3.new(0,-18,0)
  particles.Parent=trunk; particles:Emit(12)
  task.delay(.6,function() if particles.Parent then particles:Destroy() end end)
  task.delay(.9,function() if billboard.Parent then billboard:Destroy() end end)
 end
end)
-- Core scripts can re-enable Backpack after a character or appearance reload.
local function hideNative()
 pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack,false) end)
end
hideNative()
player.CharacterAdded:Connect(function() hideNative(); task.delay(.2,hideNative); task.delay(1,hideNative) end)
task.spawn(function()
 while gui.Parent do
  hideNative()
  task.wait(.5)
 end
end)
task.spawn(function()
 local assets=RS:WaitForChild("WildsAssetModels",10)
 if not assets then return end
 local function redraw()
  for _,c in ipairs(cells) do c.id=nil end
  refresh()
 end
 assets.ChildAdded:Connect(function() task.defer(redraw) end)
 redraw()
end)
-- Overlay a authored chopping motion after the Animator writes its pose.
-- Supports legacy Motor6D and Avatar Joint Upgrade AnimationConstraint.
local previous={}
local gripPrevious={}
local function restore()
 for joint,pose in pairs(previous) do if joint.Parent then joint.Transform=pose end end
 table.clear(previous)
 for weld,original in pairs(gripPrevious) do if weld.Parent then weld.C0=original end end
 table.clear(gripPrevious)
end
Run.PreAnimation:Connect(restore)
local function jointAt(c,names,childName)
 for _,name in ipairs(names) do
  local j=c:FindFirstChild(name,true)
  if j and (j:IsA("Motor6D") or j:IsA("AnimationConstraint")) then return j end
 end
 -- Upgraded avatar joints may not use the classic Motor6D names. Match the
 -- downstream limb as well, so knee bends are not silently omitted.
 for _,j in ipairs(c:GetDescendants()) do
  if j:IsA("Motor6D") or j:IsA("AnimationConstraint") then
   if table.find(names,j.Name) then return j end
   if childName then
    local part=if j:IsA("Motor6D") then j.Part1 else j.Attachment1 and j.Attachment1.Parent
    if part and part.Name==childName then return j end
   end
  end
 end
end
local jointCache={}
local function biteCrumbs(c)
 local head=c:FindFirstChild("Head")
 if not head then return end
 local at=head.CFrame:PointToWorldSpace(Vector3.new(.15,-head.Size.Y*.18,-head.Size.Z*.52))
 for i=1,4 do
  local crumb=Instance.new("Part"); crumb.Name="LocalFoodCrumb"
  local size=.07+math.random()*.07
  crumb.Size=Vector3.new(size,size,size); crumb.CFrame=CFrame.new(at); crumb.Anchored=true
  crumb.CanCollide=false; crumb.CanTouch=false; crumb.CanQuery=false; crumb.CastShadow=false
  crumb.Material=Enum.Material.SmoothPlastic; crumb.Color=Color3.fromRGB(151+math.random(0,35),89+math.random(0,25),45)
  crumb.Parent=workspace
  local endAt=at+Vector3.new((math.random()-.5)*.8,-.45-math.random()*.45,(math.random()-.5)*.8)
  Tween:Create(crumb,TweenInfo.new(.35,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=endAt,Transparency=1,Size=Vector3.new(.025,.025,.025)}):Play()
  game:GetService("Debris"):AddItem(crumb,.4)
 end
end
-- A crouch is an authored lower-body pose, not an additive tilt on top of
-- the standard walking animation. Work in each joint's attachment basis.
local function jointBasis(j)
 if j:IsA("Motor6D") then return j.C0 end
 return if j.Attachment0 then j.Attachment0.CFrame else CFrame.identity
end
local function crouchPose(j,angle,drop,weight)
 if not j or not j.Parent or weight<=0 then return end
 local old=j.Transform
 if previous[j]==nil then previous[j]=old end
 local basis=jointBasis(j)
 local target=CFrame.new(basis:VectorToObjectSpace(Vector3.new(0,-drop,0)))*CFrame.fromAxisAngle(basis:VectorToObjectSpace(Vector3.xAxis),math.rad(angle))
 j.Transform=old:Lerp(target,weight)
end
-- Combat rotations are defined in the parent body's anatomical axes rather
-- than the avatar-specific attachment axes. Blend toward a pose instead of
-- multiplying large angles on top of walking arm swings.
local function poseJoint(j,pitch,yaw,roll,weight)
 if not j or not j.Parent or weight<=0 then return end
 local old=j.Transform
 if previous[j]==nil then previous[j]=old end
 local b=jointBasis(j).Rotation
 local target=b:Inverse()*CFrame.Angles(math.rad(pitch),math.rad(yaw),math.rad(roll))*b
 j.Transform=old:Lerp(target,math.clamp(weight,0,1))
end
local function ease(x) x=math.clamp(x,0,1); return x*x*(3-2*x) end
local function aimPitch(aim)
 return if typeof(aim)=="Vector3" then math.clamp(math.deg(math.asin(math.clamp(aim.Y,-1,1))),-32,32) else 0
end
local function supportIK(c,joints,key,side,target,weight)
 local ik=joints[key]
 if ik and (not ik.Parent or ik.Target~=target or not target or not target.Parent) then ik:Destroy(); joints[key]=nil; ik=nil end
 if not target or weight<=.01 then if ik then ik.Enabled=false end; return false end
 if not ik then
  local hum=c:FindFirstChildOfClass("Humanoid"); local upper=c:FindFirstChild(side.."UpperArm"); local hand=c:FindFirstChild(side.."Hand")
  if not hum or not upper or not hand then return false end
  ik=Instance.new("IKControl"); ik.Name="LocalCombat"..key; ik.Type=Enum.IKControlType.Position; ik.ChainRoot=upper; ik.EndEffector=hand; ik.Target=target; ik.SmoothTime=.035; ik.Weight=0; ik.Parent=hum; joints[key]=ik
 end
 ik.Enabled=true; ik.Weight=math.clamp(weight,0,1); return true
end
local function clearSupport(joints,key)
 local ik=joints[key]; if ik then ik:Destroy(); joints[key]=nil end
end
local function frames(j)
 if not j then return end
 if j:IsA("Motor6D") then return j.Part0,j.Part1,j.C0,j.C1 end
 local a,b=j.Attachment0,j.Attachment1
 if a and b and a.Parent:IsA("BasePart") and b.Parent:IsA("BasePart") then return a.Parent,b.Parent,a.CFrame,b.CFrame end
end
local function childFrame(j,parent)
 local p0,p1,a,b=frames(j)
 if not p0 or not p1 then return nil end
 return (parent or p0.CFrame)*a*j.Transform*b:Inverse()
end
local function setJointFrame(j,parent,child,weight)
 local p0,p1,a,b=frames(j)
 if not p0 or not p1 then return end
 local old=j.Transform
 if previous[j]==nil then previous[j]=old end
 j.Transform=old:Lerp(a:Inverse()*parent:Inverse()*child*b,math.clamp(weight,0,1))
end
local function ortho(direction,hint)
 if direction.Magnitude<.001 then return nil end
 local y=direction.Unit
 local x=hint-y*hint:Dot(y)
 if x.Magnitude<.001 then x=Vector3.zAxis-y*Vector3.zAxis:Dot(y) end
 if x.Magnitude<.001 then x=Vector3.xAxis-y*Vector3.xAxis:Dot(y) end
 x=x.Unit
 return CFrame.fromMatrix(Vector3.zero,x,y,x:Cross(y).Unit)
end
local function segmentFrame(localA,localB,worldA,worldB,normal)
 local localAxis=localB-localA; local worldAxis=worldB-worldA
 local source=ortho(localAxis,Vector3.xAxis); local target=ortho(worldAxis,normal)
 if not source or not target then return nil end
 local rot=target*source:Inverse()
 return CFrame.new(worldA-rot:VectorToWorldSpace(localA))*rot
end
local function torsoFrame(c,joints)
 local hr=c:FindFirstChild("HumanoidRootPart"); if not hr then return end
 local lower=childFrame(joints.root,hr.CFrame)
 return childFrame(joints.waist,lower) or (c:FindFirstChild("UpperTorso") and c.UpperTorso.CFrame)
end
local function armSolve(c,joints,right,target,handRot,weight)
 local sh=if right then joints.arm else joints.ls
 local el=if right then joints.elbow else joints.le
 local wr=if right then joints.rw else joints.lw
 local torso=torsoFrame(c,joints); if not torso then return nil end
 local _,upper,s0,s1=frames(sh); local _,lower,e0,e1=frames(el); local _,hand,w0,w1=frames(wr)
 if not upper or not lower or not hand or not s0 or not e0 or not w0 then return nil end
 -- Convert the desired palm frame into a wrist joint center before solving the elbow.
 local desiredHand=CFrame.new(target)*handRot
 local wanted=(desiredHand*w1).Position
 local shoulder=(torso*s0).Position
 local upperLen=(e0.Position-s1.Position).Magnitude
 local lowerLen=(w0.Position-e1.Position).Magnitude
 if upperLen<.05 or lowerLen<.05 then return nil end
 local delta=wanted-shoulder; if delta.Magnitude<.001 then return nil end
 local dir=delta.Unit; local distance=math.clamp(delta.Magnitude,math.abs(upperLen-lowerLen)+.035,upperLen+lowerLen-.035)
 local wrist=shoulder+dir*distance
 local root=c.HumanoidRootPart.CFrame
 -- Outward elbow bias prevents forearms crossing the chest or clipping the head.
 local pole=root:VectorToWorldSpace(Vector3.new(if right then 1 else -1,-.65,.32))
 local bend=pole-dir*pole:Dot(dir)
 if bend.Magnitude<.01 then bend=root.RightVector-dir*root.RightVector:Dot(dir) end
 if bend.Magnitude<.01 then bend=root.UpVector-dir*root.UpVector:Dot(dir) end
 bend=bend.Unit
 local along=(upperLen^2-lowerLen^2+distance^2)/(2*distance)
 local elbow=shoulder+dir*along+bend*math.sqrt(math.max(0,upperLen^2-along^2))
 local normal=(elbow-shoulder):Cross(wrist-elbow)
 if normal.Magnitude<.001 then normal=dir:Cross(bend) end
 normal=normal.Unit
 if normal:Dot(root.RightVector)<0 then normal=-normal end
 local upFrame=segmentFrame(s1.Position,e0.Position,shoulder,elbow,normal)
 local lowFrame=segmentFrame(e1.Position,w0.Position,elbow,wrist,normal)
 if not upFrame or not lowFrame then return nil end
 local handFrame=CFrame.new(wrist-handRot:VectorToWorldSpace(w1.Position))*handRot
 setJointFrame(sh,torso,upFrame,weight)
 local actualUpper=childFrame(sh,torso) or upFrame
 setJointFrame(el,actualUpper,lowFrame,weight)
 local actualLower=childFrame(el,actualUpper) or lowFrame
 setJointFrame(wr,actualLower,handFrame,weight)
 return childFrame(wr,actualLower)
end
local gripCache=setmetatable({}, {__mode="k"})
local function gripGeometry(held)
 local cached=gripCache[held]
 if cached then return cached end
 local primary=held.PrimaryPart; if not primary then return end
 local primaryWeld=primary:FindFirstChildWhichIsA("Weld")
 if not primaryWeld or not primaryWeld.Part0 then return end
 local handToPivot=primaryWeld.C0*primaryWeld.C1:Inverse()*primary.PivotOffset
 local data={parts={},basis=CFrame.identity}
 for _,part in ipairs(held:GetDescendants()) do
  if part:IsA("BasePart") then
   local weld=part:FindFirstChildWhichIsA("Weld")
   if weld and weld.Part0==primaryWeld.Part0 then
    table.insert(data.parts,{weld=weld,relative=handToPivot:Inverse()*weld.C0})
   end
  end
 end
 -- Imported starter assets keep their original geometry. Infer their long shaft
 -- and cross-head axis in grip space; authored models have +Y shaft/+X cutting face.
 if held:GetAttribute("Official") then
  local grip=primary.PivotOffset
  local axes={Vector3.xAxis,Vector3.yAxis,Vector3.zAxis}
  local size=primary.Size
  local lengths={size.X,size.Y,size.Z}
  local order={1,2,3}; table.sort(order,function(a,b) return lengths[a]>lengths[b] end)
  local shaft=axes[order[1]]
  local center=-grip.Position
  if center:Dot(shaft)<0 then shaft=-shaft end
  local face=axes[order[2]]
  local off=center-shaft*center:Dot(shaft)
  if off:Dot(face)<0 then face=-face end
  data.basis=ortho(grip:VectorToObjectSpace(shaft),grip:VectorToObjectSpace(face)) or CFrame.identity
 end
 gripCache[held]=data
 return data
end
local function twoHand(c,joints,held,center,shaft,face,spacing,weight)
 if not held or not joints.rw or not joints.lw then return false end
 local data=gripGeometry(held); if not data then return false end
 local hr=c:FindFirstChild("HumanoidRootPart"); if not hr then return false end
 local root=hr.CFrame
 local axis=shaft.Unit; local across=face-axis*face:Dot(axis)
 if across.Magnitude<.01 then return false end
 across=across.Unit
 local toolBasis=CFrame.fromMatrix(Vector3.zero,across,axis,across:Cross(axis))
 local canonical=root*CFrame.new(center)*toolBasis
 local gripRight=canonical:PointToWorldSpace(Vector3.new(0,spacing*.5,0))
 local gripLeft=canonical:PointToWorldSpace(Vector3.new(0,-spacing*.5,0))
 -- Palm axes wrap around the same shaft. Both hands remain on the same grip
 -- and the striking face is fixed to the authored trajectory, not wrist roll.
 local palmY=root:VectorToWorldSpace(-across)
 local palmX=root:VectorToWorldSpace(axis)
 local rightRot=ortho(palmY,palmX)
 local leftRot=ortho(palmY,-palmX)
 if not rightRot or not leftRot then return false end
 local handFrame=armSolve(c,joints,true,gripRight,rightRot,weight)
 if not handFrame then return false end
 local leftFrame=armSolve(c,joints,false,gripLeft+(handFrame.Position-gripRight),leftRot,weight)
 if not leftFrame then return false end
 local pivot=canonical*data.basis:Inverse()
 -- Anchor the pivot to the solved right hand. The small correction compensates
 -- for different avatar arm lengths without visually stretching the joints.
 pivot=CFrame.new(handFrame.Position-gripRight)*pivot
 for _,entry in ipairs(data.parts) do
  local weld=entry.weld
  if weld.Parent then
   if gripPrevious[weld]==nil then gripPrevious[weld]=weld.C0 end
   weld.C0=gripPrevious[weld]:Lerp(handFrame:Inverse()*pivot*entry.relative,weight)
  end
 end
 return true
end
local function arcAxes(yaw,elevation)
 local a,b=math.rad(yaw),math.rad(elevation)
 local shaft=Vector3.new(math.sin(a)*math.cos(b),math.sin(b),-math.cos(a)*math.cos(b))
 local down=Vector3.new(math.sin(a)*math.sin(b),-math.cos(b),-math.cos(a)*math.sin(b))
 return shaft,down
end
-- The base Animator continues to drive special states. Ground cycles and
-- ready stances are authored separately; no imported Action clip fights the arms.
local function normalTool(kind)
 if not kind then return false end
 return kind=="sword" or kind=="stone_sword" or kind=="iron_sword" or kind=="ancestral_sword" or kind=="abissalite_sword"
  or kind=="axe" or kind=="stone_axe" or kind=="iron_axe" or kind=="pickaxe" or kind=="stone_pickaxe" or kind=="iron_pickaxe"
  or kind=="wood_hammer" or kind=="stone_hammer" or kind=="iron_hammer" or kind=="iron_daggers" or kind=="wooden_stakes"
end
local function carrySupport(c,joints,held,kind,enable)
 if not enable or not held then clearSupport(joints,"carryIK"); return end
 if kind=="iron_daggers" or kind=="wooden_stakes" then
  clearSupport(joints,"carryIK"); poseJoint(joints.arm,10,0,-7,.84); poseJoint(joints.ls,10,0,7,.84); poseJoint(joints.elbow,28,0,0,.86); poseJoint(joints.le,28,0,0,.86); return
 end
 -- Quiet relaxed ready stance: upper arm near torso, forearm forward.
 local heavy=kind=="abissalite_maul"
 poseJoint(joints.arm,if heavy then 16 else 23,-5,-12,.92)
 poseJoint(joints.elbow,if heavy then 49 else 56,0,0,.95)
 poseJoint(joints.rw,0,0,0,.68)
 local primary=held.PrimaryPart; local upper=c:FindFirstChild("LeftUpperArm"); local hand=c:FindFirstChild("LeftHand")
 if not primary or not upper or not hand then clearSupport(joints,"carryIK"); return end
 local target=primary:FindFirstChild("WildsCarryGrip")
 if not target then
  target=Instance.new("Attachment"); target.Name="WildsCarryGrip"
  if kind=="abissalite_maul" then
   local a=primary:FindFirstChild("MaulSupportGrip"); target.CFrame=if a and a:IsA("Attachment") then a.CFrame else CFrame.new(0,.48,0)
  else
   -- The original grip is authoritative; use a short support point rather
   -- than moving the weapon or twisting wrists to an inferred mesh axis.
   local data=gripGeometry(held)
   local blade=kind=="sword" or kind:find("sword",1,true)~=nil
   local short=kind:find("hammer",1,true)~=nil
   local distance=if blade then -.23 elseif short then .12 else .31
   local axis=if data then data.basis.UpVector else Vector3.yAxis
   target.CFrame=primary.PivotOffset*CFrame.new(axis*distance)
  end
  target.Parent=primary
 end
 local lower=c:FindFirstChild("LeftLowerArm")
 local reach=upper.Size.Y+(lower and lower.Size.Y or 1)+hand.Size.Y*.55
 local shoulder=upper:FindFirstChild("LeftShoulderRigAttachment")
 local at=if shoulder and shoulder:IsA("Attachment") then shoulder.WorldPosition else upper.Position
 local distance=(target.WorldPosition-at).Magnitude
 -- Never stretch the left arm across the body if a model/pose is out of reach.
 local weight=math.clamp((reach-distance)/.30,0,1)*.94
 if weight>.10 and supportIK(c,joints,"carryIK","Left",target,weight) then
  local torso=c:FindFirstChild("UpperTorso"); local ik=joints.carryIK
  if torso and ik then
   local pole=torso:FindFirstChild("WildsCarryElbowPole")
   if not pole then pole=Instance.new("Attachment"); pole.Name="WildsCarryElbowPole"; pole.Position=Vector3.new(-torso.Size.X*.85,-torso.Size.Y*.55,.28); pole.Parent=torso end
   ik.Pole=pole; ik.SmoothTime=.09
   local grip=hand:FindFirstChild("LeftGripAttachment")
   if grip and grip:IsA("Attachment") then ik.EndEffectorOffset=CFrame.new(grip.Position) end
  end
 else
  clearSupport(joints,"carryIK")
  poseJoint(joints.ls,12,0,9,.73); poseJoint(joints.le,22,0,0,.75)
 end
end
local function animateCharacter(c,dt)
 local joints=jointCache[c]
 if not joints or not joints.arm or not joints.arm.Parent then
  joints={arm=jointAt(c,{"RightShoulder","Right Shoulder"},"RightUpperArm"),elbow=jointAt(c,{"RightElbow"},"RightLowerArm"),waist=jointAt(c,{"Waist"},"UpperTorso"),
   lh=jointAt(c,{"LeftHip","Left Hip"},"LeftUpperLeg"),rh=jointAt(c,{"RightHip","Right Hip"},"RightUpperLeg"),
   lk=jointAt(c,{"LeftKnee"},"LeftLowerLeg"),rk=jointAt(c,{"RightKnee"},"RightLowerLeg"),
   la=jointAt(c,{"LeftAnkle"},"LeftFoot"),ra=jointAt(c,{"RightAnkle"},"RightFoot"),
   root=jointAt(c,{"Root","RootJoint"},"LowerTorso"),ls=jointAt(c,{"LeftShoulder","Left Shoulder"},"LeftUpperArm"),le=jointAt(c,{"LeftElbow"},"LeftLowerArm"),
   neck=jointAt(c,{"Neck"},"Head"),rw=jointAt(c,{"RightWrist"},"RightHand"),lw=jointAt(c,{"LeftWrist"},"LeftHand"),
   crouch=0,phase=0,gait=0,run=0,gaitSpeed=0,gaitForward=1,gaitSide=0,idlePhase=0}; jointCache[c]=joints
 end
 -- Ground locomotion is a layer below all combat and interaction poses.
 -- Native Roblox animation remains the fallback for swimming, jumping, climbing, sitting, and R6.
 local hr=c:FindFirstChild("HumanoidRootPart")
 local h=c:FindFirstChildOfClass("Humanoid")
 if not hr or not h or h.Health<=0 then return end
 local owner=Players:GetPlayerFromCharacter(c)
 local state=h:GetState()
 local ground=h.FloorMaterial~=Enum.Material.Air and h.FloorMaterial~=Enum.Material.Water
 local locomotion=ground and (state==Enum.HumanoidStateType.Running or state==Enum.HumanoidStateType.Landed or state==Enum.HumanoidStateType.RunningNoPhysics)
  and not (owner and (owner:GetAttribute("WildsFlying") or owner:GetAttribute("WildsTransition")))
 local worldVel=hr.AssemblyLinearVelocity
 local vel=hr.CFrame:VectorToObjectSpace(Vector3.new(worldVel.X,0,worldVel.Z))
 local speed=vel.Magnitude
 local crouching=c:GetAttribute("WildsCrouching")==true
 local wanted=if locomotion and crouching then 1 else 0
 joints.crouch+=(wanted-joints.crouch)*(1-math.exp(-dt*13))
 local weight=joints.crouch
 local moveTarget=if locomotion and speed>1.0 and not crouching and joints.lk and joints.rk then 1 else 0
 joints.gait+=(moveTarget-joints.gait)*(1-math.exp(-dt*11))
 joints.gaitSpeed+=(math.min(speed,34)-joints.gaitSpeed)*(1-math.exp(-dt*10))
 local runTarget=if h.WalkSpeed>17 and speed>12 then math.clamp((speed-11)/10,0,1) else 0
 joints.run+=(runTarget-joints.run)*(1-math.exp(-dt*10))
 if speed>1.0 then
  joints.gaitForward+=(-vel.Z/speed-joints.gaitForward)*(1-math.exp(-dt*10))
  joints.gaitSide+=(vel.X/speed-joints.gaitSide)*(1-math.exp(-dt*10))
 end
 joints.idlePhase=(joints.idlePhase+dt*2.25)%(math.pi*2)
 if joints.gait>.012 then
  local run=joints.run; local g=joints.gait*(1-weight)
  -- One full cycle moves roughly one stride pair; faster boots do not make legs flicker.
  local hz=math.clamp(joints.gaitSpeed/(7.8+run*2.5),.65,2.8)
  joints.phase=(joints.phase+dt*hz*math.pi*2)%(math.pi*2)
  local phase=joints.phase; local wave=math.sin(phase)
  local f=joints.gaitForward; local side=joints.gaitSide
  local stride=27+run*17
  local left=wave*stride*f; local right=-left
  local sideStep=wave*side*(17+run*8)
  local leftKnee=8+math.max(0,-math.cos(phase))*(24+run*31)
  local rightKnee=8+math.max(0,math.cos(phase))*(24+run*31)
  poseJoint(joints.lh,left,0,-sideStep,g*.90)
  poseJoint(joints.rh,right,0,-sideStep,g*.90)
  poseJoint(joints.lk,-leftKnee,0,0,g*.92); poseJoint(joints.rk,-rightKnee,0,0,g*.92)
  poseJoint(joints.la,math.clamp(leftKnee*.48-left*.22,-15,27),0,sideStep*.18,g*.75)
  poseJoint(joints.ra,math.clamp(rightKnee*.48-right*.22,-15,27),0,sideStep*.18,g*.75)
  -- Positive elbow pitch flexes the forearm toward the front (-Z).
  -- A moderate upper-arm swing and forward elbow bend avoid hyperextension.
  local rightPitch,leftPitch,rightElbow,leftElbow=Gait.arms(phase,run,f)
  poseJoint(joints.arm,rightPitch,0,-7-run*2,g*.93)
  poseJoint(joints.elbow,rightElbow,0,0,g*.94)
  if not (joints.carryIK and joints.carryIK.Enabled and run<.35) then
   poseJoint(joints.ls,leftPitch,0,7+run*2,g*.93)
   poseJoint(joints.le,leftElbow,0,0,g*.94)
  end
  poseJoint(joints.rw,0,0,0,g*.50)
  if not (joints.carryIK and joints.carryIK.Enabled and run<.35) then poseJoint(joints.lw,0,0,0,g*.50) end
  local bob=(1-math.cos(phase*2))*.043*(1+run*.55)
  crouchPose(joints.root,0,.025+bob,g*.65)
  poseJoint(joints.waist,-(2+run*8)*math.max(.35,math.abs(f)),wave*(3+run*2),-side*(3+run*4)+wave*1.7,g*.8)
  poseJoint(joints.neck,run*3,-wave*2,side*2-wave,g*.52)
 elseif locomotion and weight<.05 then
  -- Subtle breathing over the idle, without replacing native stance.
  poseJoint(joints.waist,math.sin(joints.idlePhase)*1.8,0,math.sin(joints.idlePhase*.5)*.7,.24)
  poseJoint(joints.neck,math.sin(joints.idlePhase)*-.7,0,0,.20)
 end
 if weight>.01 then
  local phase=joints.phase
  if crouching then joints.phase=(phase+dt*math.clamp(speed*1.12,0,8))%(math.pi*2) end
  local swing=math.sin(joints.phase)*math.clamp(speed/5,0,1)*13
  if joints.lk and joints.rk then
   local upper=c:FindFirstChild("LeftUpperLeg"); local lower=c:FindFirstChild("LeftLowerLeg")
   local len=(upper and upper.Size.Y or 1)+(lower and lower.Size.Y or 1)
   local flex=43
   local drop=len*(1-math.cos(math.rad(flex)))
   crouchPose(joints.root,0,drop,weight)
   crouchPose(joints.lh,flex+swing,0,weight); crouchPose(joints.rh,flex-swing,0,weight)
   crouchPose(joints.lk,-flex*2,0,weight); crouchPose(joints.rk,-flex*2,0,weight)
   crouchPose(joints.la,flex-swing,0,weight); crouchPose(joints.ra,flex+swing,0,weight)
   crouchPose(joints.waist,-13,0,weight)
  else
   crouchPose(joints.root,-8,.23,weight); crouchPose(joints.lh,22+swing,0,weight); crouchPose(joints.rh,-16-swing,0,weight)
  end
  poseJoint(joints.arm,18-swing*.55,0,-7,weight); poseJoint(joints.ls,18+swing*.55,0,7,weight)
  poseJoint(joints.elbow,-32,0,0,weight); poseJoint(joints.le,-32,0,0,weight)
  poseJoint(joints.neck,6,0,0,weight*.5)
 end
 local maul=c:FindFirstChild("WildsHeld")
 local heldKind=maul and maul:GetAttribute("Kind")
 local own=c==player.Character
 local now=workspace:GetServerTimeNow()
 local heavyAt=c:GetAttribute("WildsMaulAt") or -100
 local heavyDuration=c:GetAttribute("WildsMaulDuration") or Items.Maul.Windup
 local heavyActive=heldKind=="abissalite_maul" and now-heavyAt<heavyDuration+.55
 local running=locomotion and (h.WalkSpeed>17 and speed>10)
 local carrying=(normalTool(heldKind) or heldKind=="abissalite_maul") and not heavyActive and locomotion and not running and not crouching
 if not carrying then clearSupport(joints,"carryIK") end
 if heldKind=="abissalite_maul" and carrying then carrySupport(c,joints,maul,heldKind,true) end
 if heldKind~="wood_bow" then clearSupport(joints,"bowIK") end
 if heldKind~="wood_crossbow" then clearSupport(joints,"crossIK") end
 if heldKind=="ancestral_fists" then
  local stamp=c:GetAttribute("WildsMaulAt"); local now=workspace:GetServerTimeNow()
  local t=if type(stamp)=="number" then now-stamp else 10
  local landed=c:GetAttribute("WildsFistsImpactAt")
  local after=if type(landed)=="number" and type(stamp)=="number" and landed>=stamp then now-landed else nil
  local active=t>=0 and t<1.8 and (not after or after<.48)
  if active then
   local lift=ease(t/.17)
   local vertical=hr.AssemblyLinearVelocity.Y
   local slam=if after then 1 elseif vertical>3 then 0 else ease((t-.19)/.24)
   local recovery=if after then ease(after/.48) else 0
   local w=1-recovery
   local high=Vector3.new(.63,2.03,.48)
   local low=Vector3.new(.65,-.70,-1.32)
   local rest=Vector3.new(.75,.25,-.58)
   local at=rest:Lerp(high,lift):Lerp(low,slam):Lerp(rest,recovery)
   local tilt=-14*lift*(1-slam)+32*slam
   poseJoint(joints.waist,-tilt,0,0,w*.92)
   poseJoint(joints.neck,8*lift-16*slam,0,0,w*.65)
   if after then
    local knee=38*(1-recovery)
    crouchPose(joints.root,0,.35*(1-recovery),w); crouchPose(joints.lh,knee,0,w); crouchPose(joints.rh,knee,0,w)
    crouchPose(joints.lk,-knee*2,0,w); crouchPose(joints.rk,-knee*2,0,w); crouchPose(joints.la,knee,0,w); crouchPose(joints.ra,knee,0,w)
   end
   local handRot=hr.CFrame.Rotation*CFrame.Angles(math.rad(-25+slam*65),0,0)
   if not armSolve(c,joints,true,hr.CFrame:PointToWorldSpace(at),handRot,w) then
    poseJoint(joints.arm,30+lift*145-slam*130,0,-16,w); poseJoint(joints.elbow,-25-lift*35+slam*38,0,0,w)
   end
   local leftAt=Vector3.new(-at.X,at.Y,at.Z)
   if not armSolve(c,joints,false,hr.CFrame:PointToWorldSpace(leftAt),handRot,w) then
    poseJoint(joints.ls,30+lift*145-slam*130,0,16,w); poseJoint(joints.le,-25-lift*35+slam*38,0,0,w)
   end
  end
  return
 end
 if heldKind=="abissalite_maul" then
  local stamp=c:GetAttribute("WildsMaulAt"); local duration=c:GetAttribute("WildsMaulDuration") or Items.Maul.Windup
  local t=if type(stamp)=="number" then workspace:GetServerTimeNow()-stamp else 100
  local active=t>=0 and t<duration+.55
  if active then
   local phase=t/math.max(.1,duration)
   local lift=ease(phase/.68)
   local strike=ease((phase-.68)/.32)
   local recover=ease((t-duration)/.55)
   local blend=ease(t/.09)*(1-recover)
   local center=Vector3.new(.18,.18,-.85):Lerp(Vector3.new(.06,2.02,.65),lift):Lerp(Vector3.new(0,-.58,-1.55),strike):Lerp(Vector3.new(.18,.18,-.85),recover)
   -- Shaft sweeps from over and BEHIND the head through the forward arc.
   -- At contact the +X metal face points downward along the swing plane.
   local elevation=26+128*lift-181*strike+53*recover
   local shaft,face=arcAxes(0,elevation)
   poseJoint(joints.waist,15*lift-44*strike,0,0,blend*.93)
   poseJoint(joints.neck,-5*lift+13*strike,0,0,blend*.55)
   local knee=10+strike*29
   crouchPose(joints.root,0,.09+strike*.37,blend); crouchPose(joints.lh,knee*.5,0,blend*.78); crouchPose(joints.rh,knee*.5,0,blend*.78)
   crouchPose(joints.lk,-knee,0,blend*.78); crouchPose(joints.rk,-knee,0,blend*.78)
   crouchPose(joints.la,knee*.5,0,blend*.78); crouchPose(joints.ra,knee*.5,0,blend*.78)
   if not twoHand(c,joints,maul,center,shaft,face,.64,blend) then
    poseJoint(joints.arm,35+lift*142-strike*140,0,-12,blend); poseJoint(joints.ls,35+lift*142-strike*140,0,12,blend)
    poseJoint(joints.elbow,-22-lift*40+strike*42,0,0,blend); poseJoint(joints.le,-22-lift*40+strike*42,0,0,blend)
   end
  end
  return
 end
 if joints.maulIK then joints.maulIK:Destroy(); joints.maulIK=nil end
 local bow=c:FindFirstChild("WildsHeld")
 if bow and (heldKind=="bee_scroll" or heldKind=="autoseeder") then
  local at=c:GetAttribute("WildsBeeCastAt"); local t=if type(at)=="number" then workspace:GetServerTimeNow()-at else 10
  local charge=if t>=0 and t<.55 then ease(t/.11)*(1-ease((t-.22)/.33)) else 0
  local send=if t>=0 and t<.55 then ease((t-.10)/.10)*(1-ease((t-.27)/.28)) else 0
  poseJoint(joints.arm,36+charge*21,-8-send*8,-14,.77); poseJoint(joints.elbow,-57+send*18,0,0,.87)
  poseJoint(joints.ls,13+send*53,8,18+charge*9,.48+.47*charge); poseJoint(joints.le,-34-send*14,0,0,.6+.25*charge)
  poseJoint(joints.waist,2*charge,-9*charge+8*send,0,.55*charge); poseJoint(joints.neck,-4*charge,5*charge,0,.5*charge)
  return
 end
 if bow and (heldKind=="ruby_staff" or heldKind=="rooter") then
  local at=c:GetAttribute("WildsMagicAt"); local t=if type(at)=="number" then workspace:GetServerTimeNow()-at else 10
  local prep=if t>=0 and t<.5 then ease(t/.09)*(1-ease((t-.12)/.10)) else 0
  local push=if t>=0 and t<.5 then ease(t/.10)*(1-ease((t-.18)/.32)) else 0
  local pitch=aimPitch(c:GetAttribute("WildsMagicAim"))
  poseJoint(joints.arm,18+prep*23+push*50+pitch*push,-9*prep+6*push,-12,.5+.47*push)
  poseJoint(joints.elbow,-26-prep*38+push*23,0,0,.6+.34*push)
  poseJoint(joints.ls,14+25*prep,-8,14+push*13,.40+.38*push)
  poseJoint(joints.le,-30-prep*21,0,0,.50)
  poseJoint(joints.waist,-5*prep+4*push,-12*prep+13*push,0,.65*math.max(prep,push))
  poseJoint(joints.neck,-3*push,0,0,.45*push)
  return
 end
 if bow and heldKind=="tree_launcher" then
  local stamp=c:GetAttribute("WildsCrossbowFireAt")
  local kick=if type(stamp)=="number" then math.clamp(1-(workspace:GetServerTimeNow()-stamp)/.22,0,1) else 0
  poseJoint(joints.arm,65+kick*15+aimPitch(c:GetAttribute("WildsCrossbowAim"))*.40,0,-8,.85)
  poseJoint(joints.elbow,-35-kick*10,0,0,.85)
  poseJoint(joints.ls,58,8,22,.72); poseJoint(joints.le,-44,0,0,.72); return
 end
 if bow and bow:GetAttribute("Kind")=="wood_crossbow" then
  local stamp=c:GetAttribute("WildsCrossbowLoadAt"); local readyAt=c:GetAttribute("WildsCrossbowReadyAt"); local now=workspace:GetServerTimeNow()
  local load=if type(stamp)=="number" and type(readyAt)=="number" then math.clamp((now-stamp)/math.max(.05,readyAt-stamp),0,1) else 0
  local loaded=type(readyAt)=="number" and now>=readyAt
  local fire=c:GetAttribute("WildsCrossbowFireAt"); local kick=if type(fire)=="number" then math.clamp(1-(now-fire)/.18,0,1) else 0
  for _,a in ipairs(bow:GetDescendants()) do
   if a:IsA("Attachment") and a.Name=="CrossbowStringPoint" then a.Position=Vector3.new(0,.52,-1.39+load*1.32)
   elseif a:IsA("BasePart") and (a.Name=="LoadedBolt" or a.Name=="LoadedTip") then a.Transparency=if loaded then (if c:GetAttribute("WildsStealth") then .7 else 0) else 1 end
  end
  local lift=if type(readyAt)=="number" then .75 else .48; lift=math.max(lift,kick)
  poseJoint(joints.arm,55+22*load+kick*9+aimPitch(c:GetAttribute("WildsCrossbowAim"))*.35,0,-8,lift)
  poseJoint(joints.elbow,-25-kick*15,0,0,lift)
  local support=bow:FindFirstChild("CrossbowSupport",true)
  local stringPoint=bow:FindFirstChild("CrossbowStringPoint",true)
  local target=if type(readyAt)=="number" and not loaded then stringPoint else support
  if not supportIK(c,joints,"crossIK","Left",target,lift) then poseJoint(joints.ls,58+math.sin(load*math.pi)*10,8,22,lift); poseJoint(joints.le,-44,0,0,lift) end
  poseJoint(joints.waist,0,-7,0,lift*.6)
  return
 end
 if bow and bow:GetAttribute("Kind")=="wood_bow" then
  local stamp=c:GetAttribute("WildsBowAt"); local duration=c:GetAttribute("WildsBowDuration") or .72
  local t=if type(stamp)=="number" then workspace:GetServerTimeNow()-stamp else 100
  local drawing=t>=0 and t<duration; local release=t>=duration and t<duration+.22
  local pull=if drawing then math.clamp(t/duration,0,1) else 0
  pull=pull*pull*(3-2*pull)
  local grip=bow:FindFirstChild("BowGrip"); local draw=grip and grip:FindFirstChild("DrawPoint")
  if draw then draw.Position=Vector3.new(0,0,.27+pull*.85) end
  local ammo=c:GetAttribute("WildsBowAmmo"); local tipColor=if ammo=="arrow_abissalite" then Color3.fromRGB(87,222,255) elseif ammo=="arrow_iron" then Color3.fromRGB(180,195,200) elseif ammo=="arrow_tusk" then Color3.fromRGB(226,211,168) else Color3.fromRGB(154,160,151)
  for _,name in ipairs({"NockedShaft","NockedTip","NockedFeather"}) do
   local part=bow:FindFirstChild(name); if part then part.Transparency=if drawing then (if c:GetAttribute("WildsStealth") then .7 else 0) else 1; if name=="NockedTip" then part.Color=tipColor; part.Material=if ammo=="arrow_abissalite" then Enum.Material.Neon else Enum.Material.Slate end
    local w=part:FindFirstChildWhichIsA("Weld"); if w then local original=w:GetAttribute("BowRest"); if not original then original=w.C0; w:SetAttribute("BowRest",original) end; w.C0=original*CFrame.new(0,0,pull*.85) end
   end
  end
  -- Left arm presents the bow, right hand pulls the string toward the cheek; release follows through.
  local pose=if drawing then .35+.65*ease(t/.10) elseif release then .35+.65*(1-ease((t-duration)/.22)) else .35
  local aim=aimPitch(c:GetAttribute("WildsBowAim"))
  poseJoint(joints.ls,76+aim*.65,0,12,pose); poseJoint(joints.le,-12,0,0,pose)
  poseJoint(joints.waist,0,-13*pull,0,pose)
  if not supportIK(c,joints,"bowIK","Right",draw,if drawing then pose else 0) then
   poseJoint(joints.arm,if release then 78 else 22,if release then -25 else 0,-12,pose); poseJoint(joints.elbow,if release then -60 else -28,0,0,pose)
  end
  return
 end
 local eat=c:GetAttribute("WildsEatingAt")
 if type(eat)=="number" then
  local t=workspace:GetServerTimeNow()-eat
  local duration=(c:GetAttribute("WildsEatDuration") or 1.65)+.15; local interval=(duration-.15)/4
  if t>=0 and t<duration then
   if joints.eatStamp~=eat then joints.eatStamp=eat; joints.eatBites=0 end
   local bite=math.min(3,math.floor(t/interval))
   if bite>(joints.eatBites or 0) then joints.eatBites=bite; biteCrumbs(c) end
   local lift=math.sin((t%interval)/interval*math.pi)*.20+.80
   local blend=math.clamp(math.min(t/.13,(duration-t)/.15),0,1)
   poseJoint(joints.arm,62+15*lift,-12,-17,blend)
   poseJoint(joints.elbow,-68-19*lift,0,0,blend)
   poseJoint(joints.waist,3,-5,0,blend*.5); poseJoint(joints.neck,7+4*lift,3,0,blend*.65)
   return
  end
 end
 if c:GetAttribute("WildsCooking") then
  local t=workspace:GetServerTimeNow()-(c:GetAttribute("WildsCookingAt") or workspace:GetServerTimeNow()); local w=ease(t/.15)
  poseJoint(joints.arm,56+math.sin(t*2)*2,0,-9,w*.94); poseJoint(joints.elbow,-18,0,0,w*.93)
  poseJoint(joints.waist,6,0,0,w*.55); poseJoint(joints.neck,7,0,0,w*.55); return
 end
 if not normalTool(heldKind) then return end
 local start=c:GetAttribute("WildsSwingAt")
 local kind=c:GetAttribute("WildsSwingKind")
 local item=c:GetAttribute("WildsSwingItem")
 local predicted=false
 if own then
  local localStart=c:GetAttribute("LocalSwordStart")
  if type(localStart)=="number" and (not start or localStart>=start-.30) then
   start=localStart; kind="sword"; item=c:GetAttribute("LocalSwordItem"); predicted=true
  elseif kind=="sword" then start=nil end
 end
 local held=maul
 local weapon=item and Items.Definitions[item]
 local elapsed=if type(start)=="number" then now-start else math.huge
 local validSword=kind=="sword" and weapon and weapon.kind=="weapon" and not weapon.ranged and not weapon.magic and not weapon.summon and not weapon.slam and weapon.model==heldKind
 local toolFactor=c:GetAttribute("WildsToolFactor") or 1
 local validTool=kind=="tool" and not (heldKind=="sword" or heldKind:find("sword",1,true) or heldKind=="iron_daggers" or heldKind=="wooden_stakes")
 local duration=if validSword then math.max((weapon.impact or .12)+.06,(weapon.interval or .58)*.92) else .68/toolFactor
 local attacking=(validSword or validTool) and elapsed>=0 and elapsed<duration
 if not attacking then
  if carrying then carrySupport(c,joints,held,heldKind,true) else clearSupport(joints,"carryIK") end
  return
 end
 -- Do not solve the supporting hand twice during the authored full swing.
 clearSupport(joints,"carryIK")
 if kind=="sword" then
  local side=(if predicted then c:GetAttribute("LocalSwordSide") else c:GetAttribute("WildsSwingSide")) or 1
  local impact=weapon.impact or .12
  local duration=math.max(impact+.06,(weapon.interval or .58)*.92)
  if elapsed>duration then return end
  local prep=ease(elapsed/math.max(.02,impact*.52))
  local swing=if elapsed<=impact then .63*ease((elapsed-impact*.48)/math.max(.02,impact*.52)) else .63+.37*ease((elapsed-impact)/math.max(.04,duration*.19))
  local recoverStart=math.min(duration-.035,impact+duration*.17)
  local recover=ease((elapsed-recoverStart)/math.max(.035,duration-recoverStart))
  local w=(1-recover)*ease(elapsed/.025)
  if weapon.dual then
   -- Alternating compact dagger strikes: free arm guards, shoulders stay relaxed.
   local right=side==1
   local shoulder=if right then joints.arm else joints.ls
   local elbow=if right then joints.elbow else joints.le
   local wrist=if right then joints.rw else joints.lw
   local off=if right then joints.ls else joints.arm
   local offElbow=if right then joints.le else joints.elbow
   local sign=if right then 1 else -1
   local roll=-sign*(13+prep*9-swing*15)
   poseJoint(shoulder,24+prep*34+swing*21,sign*(-21*prep+29*swing),roll,w)
   poseJoint(elbow,29+prep*46-swing*53,0,0,w)
   poseJoint(wrist,0,sign*(prep*8-swing*12),0,w*.55)
   poseJoint(off,22,0,sign*13,w*.72); poseJoint(offElbow,48,0,0,w*.76)
   poseJoint(joints.waist,3*swing,sign*(-11*prep+21*swing),-sign*3*swing,w*.86)
   poseJoint(joints.neck,-2*swing,sign*(5*prep-7*swing),0,w*.5)
  else
   local back=Vector3.new(side*.62,.70,-.12)
   local forward=Vector3.new(-side*.62,.42,-.86)
   local rest=Vector3.new(.10,.18,-.92)
   local center=rest:Lerp(back,prep):Lerp(forward,swing):Lerp(rest,recover)
   local yaw=side*(24+88*prep-176*swing)
   local elev=37+15*prep-21*swing
   local shaft=arcAxes(yaw,elev)
   local angle=math.rad(yaw)
   local edge=Vector3.new(-side*math.cos(angle),-.13,-side*math.sin(angle))
   poseJoint(joints.waist,-5*prep-6*swing,side*(-24*prep+49*swing),-side*4*swing,w*.93)
   poseJoint(joints.neck,2*prep-3*swing,side*(13*prep-23*swing),0,w*.55)
   if not twoHand(c,joints,held,center,shaft,edge,.42,w) then
    poseJoint(joints.arm,50+prep*28-swing*20,side*(-46*prep+82*swing),-12,w); poseJoint(joints.ls,50+prep*28-swing*20,side*(-46*prep+82*swing),12,w)
    poseJoint(joints.elbow,48-25*swing,0,0,w); poseJoint(joints.le,48-25*swing,0,0,w)
   end
  end
 else
  local t=elapsed*(c:GetAttribute("WildsToolFactor") or 1)
  if t>.68 or not held then return end
  local prep=ease(t/.19); local strike=ease((t-.19)/.11)
  local settle=ease((t-.30)/.38); local w=ease(t/.055)*(1-settle)
  local tool=held:GetAttribute("Kind") or (weapon and weapon.model) or ""
  local rest=Vector3.new(.13,.10,-.82)
  local isPick=tool:find("pickaxe",1,true)~=nil
  local isAxe=not isPick and tool:find("axe",1,true)~=nil
  local isHammer=not isPick and not isAxe
  local raised=if isAxe then Vector3.new(.85,1.58,.36) elseif isPick then Vector3.new(.15,1.92,.58) else Vector3.new(.42,1.18,.12)
  local contact=if isAxe then Vector3.new(.07,.06,-1.42) elseif isPick then Vector3.new(.06,-.25,-1.42) else Vector3.new(.12,.05,-1.20)
  local center=rest:Lerp(raised,prep):Lerp(contact,strike):Lerp(rest,settle)
  local elev=if isAxe then 48+95*prep-106*strike elseif isPick then 38+111*prep-166*strike else 43+71*prep-92*strike
  local yaw=if isAxe then 10+40*prep-50*strike else 5*prep-5*strike
  local shaft,face=arcAxes(yaw,elev)
  if isAxe then
   -- A wood axe cuts with its actual +X blade, aimed into the tree, rather
   -- than the broad side. Cross-head tools use the rotating downstroke face.
   face=Vector3.new(-.10*prep,-.20,-1)
  end
  poseJoint(joints.waist,9*prep-23*strike,if isAxe then -21*prep+30*strike else -7*prep+11*strike,0,w*.88)
  poseJoint(joints.neck,-3*prep+8*strike,0,0,w*.55)
  if not twoHand(c,joints,held,center,shaft,face,if isHammer then .26 else .60,w) then
   poseJoint(joints.arm,28+prep*105-strike*92,-17*prep+22*strike,-12,w); poseJoint(joints.ls,28+prep*105-strike*92,-17*prep+22*strike,12,w)
   poseJoint(joints.elbow,-32-prep*27+strike*35,0,0,w); poseJoint(joints.le,-32-prep*27+strike*35,0,0,w)
  end
 end
end
Run.PreSimulation:Connect(function(dt)
 local camera=workspace.CurrentCamera
 for _,p in ipairs(Players:GetPlayers()) do
  local ch=p.Character; local hr=ch and ch:FindFirstChild("HumanoidRootPart")
  if ch and hr and (p==player or not camera or (hr.Position-camera.CFrame.Position).Magnitude<100) then animateCharacter(ch,math.clamp(dt,0,.1)) end
 end
 for ch in pairs(jointCache) do if not ch.Parent then jointCache[ch]=nil end end
end)
workspace:GetAttributeChangedSignal("WorldReady"):Connect(function() if not workspace:GetAttribute("WorldReady") then dismissDemolition(true); setOpen(false); ghost.Visible=false end; syncReady() end)
player.CharacterRemoving:Connect(function() dismissDemolition(true); if open then setOpen(false); ghost.Visible=false end end)
player:GetAttributeChangedSignal("WildsTransition"):Connect(function() if player:GetAttribute("WildsTransition") then dismissDemolition(true); if open then setOpen(false); ghost.Visible=false end end end)
local function onMenu() if player:GetAttribute("WildsMenuOpen") or player:GetAttribute("WildsAchievementsOpen") or player:GetAttribute("WildsMapOpen") or player:GetAttribute("WildsTerminalOpen") then remote:FireServer("cancelFood"); dismissDemolition(true); setOpen(false); pointer=nil; ghost.Visible=false end; syncReady() end
player:GetAttributeChangedSignal("WildsMenuOpen"):Connect(onMenu)
player:GetAttributeChangedSignal("WildsAchievementsOpen"):Connect(onMenu)
player:GetAttributeChangedSignal("WildsMapOpen"):Connect(onMenu)
player:GetAttributeChangedSignal("WildsTerminalOpen"):Connect(onMenu)
player:GetAttributeChangedSignal("WildsSpawnReady"):Connect(syncReady)
syncReady()
task.spawn(function()
 while revision<0 do
  if ready() then remote:FireServer("sync") end
  task.wait(1)
 end
end)

-- Item information on mouse hover and stationary touch. Independent of drag and transfer UI.
local tooltip=Instance.new("Frame"); tooltip.Name="ItemTooltip"; tooltip.BackgroundColor3=C.base; tooltip.BackgroundTransparency=.03; tooltip.Size=UDim2.fromOffset(260,120); tooltip.Visible=false; tooltip.ZIndex=70; tooltip.Parent=gui; corner(tooltip,7); stroke(tooltip,C.edge,1)
local tipText=label(tooltip,"",UDim2.fromOffset(9,6),UDim2.new(1,-18,1,-12),13,C.text); tipText.TextXAlignment=Enum.TextXAlignment.Left; tipText.TextYAlignment=Enum.TextYAlignment.Top; tipText.ZIndex=71; tipText.RichText=true; tipText.AutoLocalize=false; tipText:SetAttribute("WildsNoTranslate",true)
local tipOwner,tipTouch,tipStart
local tipSerial=0
local function hideTip() tipSerial+=1; tooltip.Visible=false; tipOwner=nil; tipTouch=nil end
local function showTip(owner,id,pos)
 if not open or not bag.Visible or not gui.Enabled then hideTip(); return end
 local info=Items.info(id)
 if not info then hideTip(); return end
 local lines={}; for _,v in ipairs(info.lines) do table.insert(lines,Language.text(v)) end
 tipText.Text='<font color="#e5c271"><b>'..Language.text(info.name)..'</b></font>\n'..table.concat(lines,"\n").."\n"..Language.text(info.description)
 local h=math.clamp(45+#lines*17+math.ceil(#info.description/32)*16,100,220)
 local width=math.min(270,gui.AbsoluteSize.X-12)
 tooltip.Size=UDim2.fromOffset(width,h)
 tooltip.Position=UDim2.fromOffset(math.clamp(pos.X+12,6,math.max(6,gui.AbsoluteSize.X-width-6)),math.clamp(pos.Y-h-10,6,math.max(6,gui.AbsoluteSize.Y-h-6)))
 tipOwner=owner; tooltip.Visible=true
end
local function bindTip(btn,get)
 btn.MouseEnter:Connect(function() if open and (not UIS.TouchEnabled or UIS.MouseEnabled) then showTip(btn,get(),UIS:GetMouseLocation()) end end)
 btn.MouseLeave:Connect(function() if tipOwner==btn and not tipTouch then hideTip() end end)
 btn.InputBegan:Connect(function(input)
  if not open or not bag.Visible or input.UserInputType~=Enum.UserInputType.Touch then return end
  local pos=Vector2.new(input.Position.X,input.Position.Y)
  tipSerial+=1; tipTouch=input; tipStart=pos; showTip(btn,get(),pos); if tooltip.Visible then tipTouch=input end
 end)
end
for i,v in ipairs(cells) do bindTip(v.cell,function() return slots[i] and slots[i].id end) end
for key,v in pairs(gearCells) do bindTip(v.cell,function() return gearState[key] end) end
for i,v in ipairs(chestCells) do bindTip(v.button,function() return chestSlots and chestSlots[i] and chestSlots[i].id end) end
for role,v in pairs(furnaceCells) do bindTip(v.button,function() return furnaceState and Furnace.item(furnaceState,role) end) end
for _,v in pairs(recipeRows) do bindTip(v.row,function() return v.recipe.output end) end
UIS.InputChanged:Connect(function(input)
 if not open or not bag.Visible then if tooltip.Visible or tipOwner or tipTouch then hideTip() end; return end
 if tipTouch and input==tipTouch and (Vector2.new(input.Position.X,input.Position.Y)-tipStart).Magnitude>9 then hideTip()
 elseif tooltip.Visible and not tipTouch and input.UserInputType==Enum.UserInputType.MouseMovement and tipOwner then
  local pos=UIS:GetMouseLocation(); local s=tooltip.AbsoluteSize; tooltip.Position=UDim2.fromOffset(math.clamp(pos.X+12,6,math.max(6,gui.AbsoluteSize.X-s.X-6)),math.clamp(pos.Y-s.Y-10,6,math.max(6,gui.AbsoluteSize.Y-s.Y-6)))
 end
end)
UIS.InputEnded:Connect(function(input) if input==tipTouch then
 tipTouch=nil; tipSerial+=1; local serial=tipSerial
 task.delay(2.5,function() if serial==tipSerial then hideTip() end end)
 end end)
player:GetAttributeChangedSignal("WildsInventoryOpen"):Connect(hideTip)
bag:GetPropertyChangedSignal("Visible"):Connect(hideTip)
gui:GetPropertyChangedSignal("Enabled"):Connect(hideTip)
Language.bind(gui)
Language.bind(confirmationGui)
player:GetAttributeChangedSignal("WildsLanguageRevision"):Connect(function() if open then refresh() end end)
player:GetPropertyChangedSignal("LocaleId"):Connect(function() if open and Language.choice()=="auto" then refresh() end end)
-- Localize streamed cave prompts too; no translation of player-created names.
game:GetService("ProximityPromptService").PromptShown:Connect(function(prompt) Language.bindPrompt(prompt) end)
