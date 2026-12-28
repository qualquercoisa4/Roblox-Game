local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local UI=require(RS:WaitForChild("WildsUI"))
local Art=require(RS:WaitForChild("ShortcutArt"))
local UIS=game:GetService("UserInputService")
local StarterGui=game:GetService("StarterGui")
local Tween=game:GetService("TweenService")
local Run=game:GetService("RunService")
local player=Players.LocalPlayer
local remote=RS:WaitForChild("SurvivalEvent")
local SFX=require(RS:WaitForChild("WildsSFX"))
local Motion=require(RS:WaitForChild("InterfaceMotion"))
local Items=require(RS:WaitForChild("Items"))
local Inv=require(RS:WaitForChild("Inventory"))
local Models=require(RS:WaitForChild("ItemModels"))
local Recipes=require(RS:WaitForChild("Recipes"))
local Kit=require(RS:WaitForChild("ConstructionCatalog"))
local function unlocked(recipe) return not recipe.unlock or Kit.ownsToken(game:GetService("Players").LocalPlayer:GetAttribute("WildsBuildKits"),recipe.unlock) end
local Placement=require(RS:WaitForChild("Placement"))
local Ore=require(RS:WaitForChild("OreRules"))
local Furnace=require(RS:WaitForChild("FurnaceRules"))
local BuildModels=require(RS:WaitForChild("BuildModels"))
local BuildRules=require(RS:WaitForChild("BuildRules"))
local ChestRules=require(RS:WaitForChild("ChestRules"))
local Language=require(RS:WaitForChild("Language"))
local hotbarSize=9
local backpackSize=math.max(0,Items.ExpandedSlots-hotbarSize)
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
local storage={nearby={}}
local pot={}
local merchant={index=1,rows={}}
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
local C={base=UI.ink,slot=UI.tile,edge=UI.edge,gold=UI.brass,text=UI.cream,muted=UI.muted}
local function corner(o,r)
 UI.square(o)
end
local function label(parent,txt,pos,size,font,color)
 local o=Instance.new("TextLabel"); o.BackgroundTransparency=1; o.Text=txt; o.Position=pos; o.Size=size
 o.TextColor3=color or C.text; o.Font=UI.body; o.TextSize=font or 13; o.TextWrapped=true; o.Parent=parent
 return o
end
local function button(parent,txt,pos,size,color)
 local b=Instance.new("TextButton"); b.Text=txt; b.Position=pos; b.Size=size
 b.Font=UI.action; b.TextSize=13; b.TextColor3=C.text; b.BackgroundColor3=color or C.slot
 b.AutoButtonColor=true; b.BorderSizePixel=0; b.Parent=parent; corner(b,2); return b
end
local HUD=require(RS:WaitForChild("HUDLayout"))
local root=Instance.new("Frame")
root.AnchorPoint=Vector2.new(.5,1); root.Position=UDim2.new(.5,0,1,-12); root.Size=UDim2.new(if UIS.TouchEnabled then .67 else .83,0,0,56)
root.BackgroundTransparency=1; root.Parent=gui
local sizeLimit=Instance.new("UISizeConstraint"); sizeLimit.MaxSize=Vector2.new(504,60); sizeLimit.Parent=root
local bar=Instance.new("Frame"); bar.Size=UDim2.fromScale(1,1); bar.BackgroundTransparency=1; bar.Parent=root; corner(bar,5)
-- Full modal, styled after the original Blank Pixel inventory. Fixed logical coordinates;
-- UIScale fits the entire panel to safe screen space without reflowing touch targets.
local shade=Instance.new("Frame"); shade.Name="InventoryShade"; shade.Size=UDim2.fromScale(1,1); shade.BackgroundColor3=Color3.fromRGB(16,17,13); shade.BackgroundTransparency=.35; shade.BorderSizePixel=0; shade.Active=true; shade.Visible=false; shade.Parent=gui
local bag=Instance.new("Frame"); bag.Name="InventoryPanel"; bag.AnchorPoint=Vector2.new(.5,.5); bag.Position=UDim2.new(.5,0,.5,22); bag.Size=UDim2.fromOffset(900,panelHeight); bag.BackgroundTransparency=1; bag.Parent=shade; bag.Visible=false
local modalScale=Instance.new("UIScale"); modalScale.Parent=bag
local function resizeModal()
 local size=shade.AbsoluteSize
 modalScale.Scale=math.max(.25,math.min(1.12,(size.X-32)/924,(size.Y-76)/(panelHeight+20)))
end
shade:GetPropertyChangedSignal("AbsoluteSize"):Connect(resizeModal); resizeModal()
-- One canvas, not nested cards. The inset margins are part of the logical scale.
do
 local backing=Instance.new("Frame"); backing.Name="Canvas"
 backing.Position=UDim2.fromOffset(-18,-14); backing.Size=UDim2.new(1,36,1,28)
 backing.BackgroundColor3=UI.paper; backing.BorderSizePixel=0; backing.Parent=bag
end
local heading=label(bag,"Inventário",UDim2.fromOffset(0,0),UDim2.fromOffset(198,34),27); heading.Font=UI.title; heading.TextColor3=C.text; heading.TextXAlignment=Enum.TextXAlignment.Left
local tabs=Instance.new("Frame"); tabs.Size=UDim2.fromOffset(650,34); tabs.Position=UDim2.fromOffset(200,0); tabs.BackgroundTransparency=1; tabs.Parent=bag
local bagTab=button(tabs,"Equipamento",UDim2.fromScale(0,0),UDim2.new(.2,-4,1,0))
local craftTab=button(tabs,"Fabricação",UDim2.fromScale(.2,0),UDim2.new(.2,-4,1,0))
local furnaceTab=button(tabs,"Fornalha",UDim2.fromScale(.6,0),UDim2.new(.2,-4,1,0))
local freeTab=button(tabs,"Livre",UDim2.fromScale(.8,0),UDim2.new(.2,-4,1,0)); freeTab.Visible=false
local chestTab=button(tabs,"Baú",UDim2.fromScale(.8,0),UDim2.new(.2,-4,1,0)); chestTab.Visible=false
furnaceTab.Visible=false
local quickTitle=label(bag,"Barra rápida",UDim2.fromOffset(0,83),UDim2.fromOffset(220,20),14,C.muted); quickTitle.TextXAlignment=Enum.TextXAlignment.Left
local title=label(bag,"Mochila",UDim2.fromOffset(0,158),UDim2.fromOffset(200,20),14,C.muted); title.TextXAlignment=Enum.TextXAlignment.Left
local count=label(bag,"0 / 9 espaços",UDim2.fromOffset(265,158),UDim2.fromOffset(176,20),12,C.muted); count.TextXAlignment=Enum.TextXAlignment.Right
local close=button(bag,"×",UDim2.fromOffset(858,0),UDim2.fromOffset(42,34)); close.TextSize=22
local bagRow=Instance.new("Frame"); bagRow.Size=UDim2.fromOffset(441,backpackRows*rowHeight); bagRow.Position=UDim2.fromOffset(0,180); bagRow.BackgroundTransparency=1; bagRow.Parent=bag
local gearState={head=false,chest=false,legs=false,accessory1=false,accessory2=false,accessory3=false}
local gearCells={}
local gear=Instance.new("Frame"); gear.Name="Equipment"; gear.Position=UDim2.fromOffset(465,83); gear.Size=UDim2.fromOffset(435,250); gear.BackgroundTransparency=1; gear.Parent=bag
local gearTitle=label(gear,"Equipamentos",UDim2.fromOffset(0,0),UDim2.fromOffset(430,22),15,C.gold); gearTitle.TextXAlignment=Enum.TextXAlignment.Left
for i,name in ipairs({"Cabeça","Peito","Pernas","Acessório 1","Acessório 2","Acessório 3","Acessório 4"}) do
 local col=if i<=3 then 0 else 1; local row=if i<=3 then i-1 else i-4
 local x=if col==0 then 0 else 291; local y=29+row*54
 local caption=label(gear,name,UDim2.fromOffset(if col==0 then 0 else x+54,y),UDim2.fromOffset(86,47),14,C.muted)
 caption.TextXAlignment=if col==0 then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
 local cell=Instance.new("TextButton"); cell.Text=""; cell.AutoButtonColor=false; cell.Size=UDim2.fromOffset(47,47); cell.Position=UDim2.fromOffset(if col==0 then 94 else x,y); cell.BackgroundColor3=C.slot; cell.BackgroundTransparency=.25; cell.BorderSizePixel=0; cell.Parent=gear
 local mark=UI.sprite(cell,({"helmet","chest","legs"})[i] or "charm")
 mark.Size=UDim2.fromOffset(21,21); mark.Position=UDim2.fromScale(.5,.5)
 local lock
 if i==7 then
  lock=UI.sprite(cell,"lock"); lock.Size=mark.Size; lock.Position=mark.Position
 end
 do
  local view=Instance.new("ViewportFrame"); view.Size=UDim2.new(1,-4,1,-4); view.Position=UDim2.fromOffset(2,2); view.BackgroundTransparency=1; view.Active=false; view.Ambient=Color3.fromRGB(207,211,205); view.LightColor=Color3.fromRGB(248,245,230); view.Parent=cell
  gearCells[Items.GearSlots[i]]={cell=cell,mark=mark,view=view,lock=lock}
 end
end
local gearHint=label(gear,"Selecione ou arraste um equipamento.",UDim2.fromOffset(0,194),UDim2.fromOffset(283,56),14,C.muted); gearHint.TextXAlignment=Enum.TextXAlignment.Right; gearHint.TextYAlignment=Enum.TextYAlignment.Top; gearHint.TextWrapped=true
-- Snapshot only while the equipment page is open.
do
 local view=Instance.new("ViewportFrame")
 view.Name="Portrait"; view.BackgroundTransparency=1
 view.Size=UDim2.fromOffset(140,166); view.Position=UDim2.fromOffset(146,24)
 view.Ambient=Color3.fromRGB(172,177,213); view.LightColor=Color3.fromRGB(255,229,187)
 view.LightDirection=Vector3.new(1,-1,-1); view.Parent=gear
 local camera=Instance.new("Camera"); camera.FieldOfView=32; camera.Parent=view; view.CurrentCamera=camera
 local scene=Instance.new("WorldModel"); scene.Parent=view
 local ticket=0
 local function update()
  ticket+=1
  local current=ticket
  if not bag.Visible or not gear.Visible then scene:ClearAllChildren(); return end
  task.delay(.15,function()
   if ticket~=current or not view.Parent then return end
   local character=player.Character
   if not character then return end
   local old=character.Archivable
   character.Archivable=true
   local ok,copy=pcall(character.Clone,character)
   character.Archivable=old
   if not ok or not copy then return end
   local root=copy:FindFirstChild("HumanoidRootPart")
   if not root then copy:Destroy(); return end
   for _,obj in ipairs(copy:GetDescendants()) do
    if obj:IsA("LuaSourceContainer") or obj:IsA("Tool") or obj:IsA("LayerCollector")
      or obj:IsA("ParticleEmitter") or obj:IsA("Sound") or obj.Name=="WildsHeld" then
     obj:Destroy()
    elseif obj:IsA("BasePart") then
     obj.Anchored=true; obj.CanCollide=false; obj.LocalTransparencyModifier=0
    elseif obj:IsA("Humanoid") then
     obj.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
    end
   end
   local center=root.Position-Vector3.new(0,.2,0)
   camera.CFrame=CFrame.lookAt(center+root.CFrame.LookVector*12+root.CFrame.RightVector*3+Vector3.yAxis,center)
   scene:ClearAllChildren(); copy.Parent=scene
  end)
 end
 bag:GetPropertyChangedSignal("Visible"):Connect(update)
 gear:GetPropertyChangedSignal("Visible"):Connect(update)
 player.CharacterAppearanceLoaded:Connect(update)
 player:GetPropertyChangedSignal("Character"):Connect(update)
 gear:GetAttributeChangedSignal("Outfit"):Connect(update)
end
local hint=label(bag,"Selecione um espaço e toque em outro, ou arraste.",UDim2.fromOffset(0,344),UDim2.fromOffset(900,23),13,C.muted); hint.TextXAlignment=Enum.TextXAlignment.Left
local divide=button(bag,"Dividir pilha",UDim2.fromOffset(0,374),UDim2.fromOffset(215,34))
local discard=button(bag,"Descartar seleção",UDim2.fromOffset(225,374),UDim2.fromOffset(215,34),UI.danger)
local transferButton=button(bag,"Transferir",UDim2.fromOffset(450,374),UDim2.fromOffset(215,34))
local closeFooter=button(bag,"Fechar",UDim2.fromOffset(675,374),UDim2.fromOffset(225,34))
local bagButton=button(root,"Mochila [E]",UDim2.new(1,-78,0,-68),UDim2.fromOffset(78,66)); Art.attach(bagButton,"bag","tile",16,14)
local itemName=label(root,"",UDim2.new(0,0,0,-30),UDim2.new(1,-88,0,25),13)
itemName.TextXAlignment=Enum.TextXAlignment.Center
itemName.Font=UI.title; itemName.TextSize=17; itemName.Position=UDim2.new(0,78,0,-31); itemName.Size=UDim2.new(1,-156,0,25)
local notice=label(gui,"",UDim2.new(.15,0,.20,0),UDim2.new(.7,0,0,30),15,C.gold)
notice.TextStrokeTransparency=.45
local noticeSerial=0
local function showNotice(t,id,rich)
 notice.RichText=rich==true
 notice.TextColor3=if id then Items.color(id) else C.gold
 if type(t)=="string" and (t:find("insuficiente") or t:find("inválid") or t:find("incompatível") or t:find("cheio") or t:find("Aproxime%-se") or t:find("^Sem ")) then SFX.play("invalid") end
 noticeSerial+=1; local n=noticeSerial; notice.Text=t; Motion.enter(notice)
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
 local rotation=if Items.Definitions[id].mountedFish then CFrame.Angles(-.1,.16,0) elseif Items.Definitions[id].kind=="armor" then CFrame.Angles(math.rad(-8),math.rad(165),0) elseif kind=="anvil" then CFrame.Angles(math.rad(-15),math.rad(155),0) elseif kind=="wood" then CFrame.Angles(math.rad(-12),math.rad(12),math.rad(31)) else CFrame.Angles(math.rad(-8),math.rad(18),math.rad(-34))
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
   local fallback=label(view,Items.Definitions[id] and Items.Definitions[id].name or tostring(id),UDim2.fromScale(0,0),UDim2.fromScale(1,1),9,Items.color(id))
   fallback.TextScaled=true
  end
 end
end
for i=1,Items.ExpandedSlots do
 local parent=if i<=9 then bar else bagRow
 local j=(i-1)%hotbarSize
 local row=if i<=hotbarSize then 0 else math.floor((i-hotbarSize-1)/hotbarSize)
 local cell=Instance.new("TextButton"); cell.Name="Slot"..i; cell.Text=""; cell.AutoButtonColor=false
 if i<=hotbarSize then
  cell.Position=UDim2.new(j/hotbarSize,2,0,2); cell.Size=UDim2.new(1/hotbarSize,-4,1,-4)
 else
  local rowCount=math.min(hotbarSize,backpackSize-row*hotbarSize)
  local left=(hotbarSize-rowCount)*.5
  cell.Position=UDim2.new((left+j)/hotbarSize,3,0,row*rowHeight+3); cell.Size=UDim2.new(1/hotbarSize,-6,0,rowHeight-6)
 end
 cell.BackgroundColor3=UI.tile; cell.BackgroundTransparency=.09
 cell.Parent=parent; corner(cell,3)
 local view=Instance.new("ViewportFrame"); view.Size=UDim2.new(1,-4,1,-5); view.Position=UDim2.fromOffset(2,2)
 view.BackgroundTransparency=1; view.Active=false; view.Ambient=Color3.fromRGB(213,211,198); view.LightColor=Color3.fromRGB(255,244,215); view.LightDirection=Vector3.new(-1,-1,-1)
 view.Parent=cell
 view:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() fitIcon(view) end)
 local keyLabel=label(cell,if i<=9 and not UIS.TouchEnabled then tostring(i) else "",UDim2.fromOffset(3,1),UDim2.fromOffset(15,12),12,C.muted); keyLabel.TextXAlignment=Enum.TextXAlignment.Left; keyLabel.Active=false
 local qty=label(cell,"",UDim2.new(0,1,1,-17),UDim2.new(1,-4,0,16),14); qty.TextXAlignment=Enum.TextXAlignment.Right; qty.TextStrokeTransparency=.2; qty.Active=false
 local star=label(cell,"★",UDim2.new(1,-17,0,0),UDim2.fromOffset(16,16),15,C.gold)
 star.Visible=false; star.TextStrokeTransparency=.35
 cells[i]={cell=cell,key=keyLabel,view=view,qty=qty,id=nil,star=star}
end
local function releaseChest()
 if chestId then remote:FireServer("chestClose") end
 chestId=nil; chestSlots=nil; chestSource=nil
end
local function layoutInventory()
 local groupHeight=97+math.max(1,math.ceil((#slots-hotbarSize)/hotbarSize))*rowHeight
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
 if value and not open then Motion.enter(bag) end
 if open~=value then SFX.play(if value then (if chestId then "chestOpen" else "bagOpen") else (if chestId then "chestClose" else "bagClose")) end
 open=value; bag.Visible=open; shade.Visible=open
 if not open then pot.id=nil; merchant.id=nil; tab="bag"; releaseChest(); if furnaceId then remote:FireServer("furnaceClose",furnaceId) end; furnaceId=nil; furnaceState=nil; predictedFurnace=nil end
 if open then
  bar.Parent=bag; bar.Size=UDim2.fromOffset(441,47); bar.BackgroundTransparency=1; layoutInventory()
 else
  bar.Parent=root; bar.Position=UDim2.fromScale(0,0); bar.Size=UDim2.fromScale(1,1); bar.BackgroundTransparency=1
 end
 root.Visible=not open; gui.DisplayOrder=if open then 30 else 12
 player:SetAttribute("WildsInventoryOpen",open)
 if open then remote:FireServer("cancelFood") end
 source=false; furnaceSource=nil; split=false; pointer=nil; bagButton.Text=if UIS.TouchEnabled then (if open then "Fechar" else "Mochila") else (if open then "Fechar [E]" else "Mochila [E]")
end
local function refresh()
 for key,g in pairs(gearCells) do
  local id=gearState[key] or nil
  if g.id~=id then renderModel(g.view,id); g.id=id end
  g.mark.Visible=not id; g.cell.BackgroundTransparency=if id then 0 else .25
  if key=="accessory4" then
   g.cell.Active=gearState.accessory4~=nil
   g.lock.Visible=not g.cell.Active; g.mark.Visible=g.cell.Active and not id
  end
 end
 gear:SetAttribute("Outfit",table.concat({tostring(gearState.head),tostring(gearState.chest),tostring(gearState.legs)},"/"))
 local stats=Items.gearStats(gearState)
 local best,n=nil,0; for _,key in ipairs(Items.ArmorOrder) do local count=Items.setCount(gearState,key); if count>n then best,n=key,count end end
 gearHint.Text=tostring(stats.defense).." DEF"
 if best then local set=Items.ArmorSets[best]; gearHint.Text..="\n"..set.name.." "..n.."/3\n"..(if stats.set then set.bonus else "Bônus inativo") end
 gearHint.TextColor3=if stats.set then Color3.fromRGB(168,222,141) else C.muted
 local used=0
 for i,c in ipairs(cells) do
  local s=slots[i]
  c.star.Visible=s and (s.favorite==true or s.temporary==true) or false
  c.star.Text=if s and s.temporary then "⌛" else "★"
  c.cell.Visible=i<=#slots
  if i>9 and s then used+=1 end
  local id=s and s.id or nil
  if id~=c.id then renderModel(c.view,id); c.id=id end
  c.qty.Text=if s and Items.Definitions[s.id].max>1 then tostring(s.n) else ""
  local active=selected==i
  local moving=source==i
  if active~=c.active or moving~=c.moving then
   c.active=active; c.moving=moving
   c.key.TextColor3=if active or moving then UI.cream else UI.muted
   c.key.Font=if active then UI.title else UI.body
   local lift=if moving or active then 2 else 0
   Motion.tween(c.view,.1,{Position=UDim2.fromOffset(2,2-lift)})
   if i<=hotbarSize then
    Motion.tween(c.cell,.1,{Position=UDim2.new((i-1)/hotbarSize,2,0,if active then -3 else 2)})
   end
   Motion.tween(c.cell,.1,{BackgroundColor3=if moving then UI.moss elseif active then Color3.fromRGB(152,90,45) else UI.tile})
  end
 end
 count.Text=used.." / "..(#slots-hotbarSize).." espaços"
 if open then layoutInventory() end
 local s=slots[source or selected]
 itemName.TextColor3=if s then Items.color(s.id) else C.text
 itemName.Text=if s then Items.Definitions[s.id].name else ""
 itemName.Visible=not open
 if itemName.Text~="" then itemName.TextStrokeTransparency=.18 end
 hint.TextColor3=if source and slots[source] then Items.color(slots[source].id) else C.muted
 hint.Text=if source and slots[source] then Items.Definitions[slots[source].id].name.."  ×"..slots[source].n.."  ·  "..(if split then "Escolha o destino de meia pilha" else "Escolha o destino") else "Selecione ou arraste um item para organizar."
 divide.BackgroundColor3=if split then Color3.fromRGB(110,105,65) else C.slot
 if refreshCraft and open then refreshCraft() end
end
local function ready() return workspace:GetAttribute("WorldReady")==true and player:GetAttribute("WildsSpawnReady")==true and not player:GetAttribute("WildsMenuOpen") and not player:GetAttribute("WildsAchievementsOpen") and not player:GetAttribute("WildsMapOpen") and not player:GetAttribute("WildsTerminalOpen") and not player:GetAttribute("WildsRecipeGuideOpen") and not player:GetAttribute("WildsTransition") end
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
 local loan=slots[a]
 if (loan and loan.temporary and (action=="discard" or action=="move" or action=="split" or action=="favorite"))
  or (action=="chest" and type(b)=="table" and b.deposit and slots[b.from] and slots[b.from].temporary) then
  showNotice("Equipamento provisório. Recupere um item da lápide para devolvê-lo.")
  return
 end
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
do
 local function tool(text,x,width,action)
  local b=button(bag,text,UDim2.fromOffset(x,43),UDim2.fromOffset(width,31))
  b.BackgroundTransparency=1; b.TextSize=15; b.TextColor3=UI.muted
  b.Activated:Connect(function()
   if pending then return end
   if action=="favorite" and not slots[source or selected] then showNotice("Selecione um item."); return end
   request(action,if action=="favorite" then source or selected elseif action=="sortChest" then chestId else false,false)
   source=false; split=false; chestSource=nil; refresh()
  end)
  return b
 end
 storage.star=tool("★ Favoritar",0,124,"favorite")
 tool("Organizar mochila",128,150,"sortBag")
 tool("Guardar nos baús",282,159,"quickStack")
 storage.sort=tool("Organizar baú",738,162,"sortChest")
 storage.sort.Visible=false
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
 local function addUnlockedRows()
 for index,recipe in ipairs(Recipes) do
  if recipeRows[recipe.id] or not unlocked(recipe) then continue end
  local row=Instance.new("Frame"); row.Name=recipe.id; row.LayoutOrder=index; row.Size=UDim2.new(1,-7,0,76); row.BackgroundTransparency=1; row.Visible=false; row.Parent=scroll; corner(row,5)
  local view=Instance.new("ViewportFrame"); view.Size=UDim2.fromOffset(56,56); view.Position=UDim2.fromOffset(3,10); view.BackgroundTransparency=1; view.Parent=row
  view:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() fitIcon(view) end)
  local name=label(row,Items.Definitions[recipe.output].name..(if (recipe.count or 1)>1 then " ×"..recipe.count else ""),UDim2.fromOffset(63,3),UDim2.new(1,-166,0,20),15); name.Font=UI.action; name.TextXAlignment=Enum.TextXAlignment.Left
  name.TextColor3=Items.color(recipe.output)
  local station=label(row,({hand="À mão",bench="Bancada",anvil="Bigorna",loom="Tear"})[recipe.station] or recipe.station,UDim2.fromOffset(63,24),UDim2.new(1,-166,0,15),12,C.muted); station.TextXAlignment=Enum.TextXAlignment.Left
  local cost=label(row,"",UDim2.fromOffset(63,40),UDim2.new(1,-166,0,33),12); cost.TextXAlignment=Enum.TextXAlignment.Left
  cost.RichText=true; cost.AutoLocalize=false; cost:SetAttribute("WildsNoTranslate",true)
  local make=button(row,"Fabricar",UDim2.new(1,-99,0,16),UDim2.fromOffset(94,44)); make.TextSize=14; make.TextWrapped=true
  local scale=Instance.new("UIScale"); scale.Scale=1; scale.Parent=make
  local hovered=false
  local function animate(v) Tween:Create(scale,TweenInfo.new(.11,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Scale=v}):Play() end
  make.MouseEnter:Connect(function() hovered=true; animate(1.035) end)
  make.MouseLeave:Connect(function() hovered=false; animate(1) end)
  make.Activated:Connect(function() animate(.95); task.delay(.11,function() if make.Parent then animate(if hovered then 1.035 else 1) end end) end)
  make.Activated:Connect(function()
   if not open or tab~="craft" or pending or not unlocked(recipe) then return end
   local bagState={slots=slots,nearby=storage.nearby}
   if not Inv.canCraft(Items,bagState,recipe) then showNotice("Materiais insuficientes ou inventário cheio."); return end
   if recipe.station=="bench" and player:GetAttribute("NearWorkbench")~=true then showNotice("Aproxime-se de uma bancada."); return end
   if recipe.station=="anvil" and player:GetAttribute("NearAnvil")~=true then showNotice("Aproxime-se de uma bigorna."); return end
    if recipe.station=="loom" and player:GetAttribute("NearLoom")~=true then showNotice("Aproxime-se de um tear."); return end
   for id,n in pairs(recipe.cost) do if Inv.recipeAmount(bagState,id)<n then showNotice("Materiais insuficientes."); return end end
   request("craft",recipe.id,false)
  end)
  recipeRows[recipe.id]={row=row,cost=cost,button=make,station=station,recipe=recipe,view=view,category=Items.recipeCategory(recipe.output),index=index}
 end
 end
 addUnlockedRows()
 player:GetAttributeChangedSignal("WildsBuildKits"):Connect(function() addUnlockedRows(); refresh() end)
end
local furnacePanel=Instance.new("Frame")
furnacePanel.Name="FurnacePanel"; furnacePanel.Position=UDim2.fromOffset(465,112); furnacePanel.Size=UDim2.fromOffset(435,190)
furnacePanel.BackgroundColor3=C.base; furnacePanel.Parent=bag; furnacePanel.Visible=false
corner(furnacePanel,5)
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
local search=Instance.new("TextBox"); search.Font=UI.body; search.Size=UDim2.fromOffset(435,32); search.Position=UDim2.fromOffset(0,30); search.PlaceholderText="Pesquisar nome ou ID"; search.Text=""; search.ClearTextOnFocus=false; search.TextColor3=C.text; search.BackgroundColor3=C.slot; search.TextSize=14; search.Parent=freePanel; corner(search,4)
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
 local name=label(row,def.name.." · "..id,UDim2.fromOffset(45,0),UDim2.new(1,-143,1,0),13,Items.color(id)); name.TextXAlignment=Enum.TextXAlignment.Left
 local add=button(row,"Adicionar",UDim2.new(1,-94,0,4),UDim2.fromOffset(91,35))
 add.Activated:Connect(function() if open and tab=="free" and player:GetAttribute("WildsGameMode")=="free" then remote:FireServer("freeGive",id) end end)
 rows[id]=row
end
end
search:GetPropertyChangedSignal("Text"):Connect(function()
 local q=CommandRules.plain(search.Text)
 for id,row in pairs(rows) do row.Visible=q=="" or CommandRules.plain(Items.Definitions[id].name):find(q,1,true)~=nil or id:find(q,1,true)~=nil or CommandRules.Legacy[tonumber(q) or -1]==id end
end)
-- The merchant occupies the right side of the existing responsive backpack.
do
 local px=UDim2.fromOffset
 merchant.tab=button(tabs,"Trocas",px(0,0),px(0,0))
 merchant.tab.Visible=false
 local panel=Instance.new("Frame")
 panel.Name="Merchant"; panel.Size=px(435,299); panel.Position=px(465,54)
 panel.BackgroundColor3=UI.recess; panel.BorderSizePixel=0; panel.Visible=false; panel.Parent=bag
 merchant.panel=panel
 local name=label(panel,"Mercador",px(13,1),px(220,30),24,C.gold)
 name.Font=UI.title; name.TextXAlignment=Enum.TextXAlignment.Left
 local function icon(parent,id,x,y,size)
  local v=Instance.new("ViewportFrame"); v.Position=px(x,y); v.Size=px(size,size); v.BackgroundTransparency=1
  v:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() fitIcon(v) end)
  v.Ambient=Color3.fromRGB(222,213,183); v.LightColor=C.text; v.Active=false; v.Parent=parent
  renderModel(v,id)
 end
 icon(panel,"gold_coin",392,1,30)
 merchant.balance=label(panel,"",px(246,1),px(141,28),17,C.gold)
 merchant.balance.TextXAlignment=Enum.TextXAlignment.Right
 label(panel,"VOCÊ ENTREGA",px(10,30),px(179,17),12,C.muted)
 label(panel,"VOCÊ RECEBE",px(239,30),px(179,17),12,C.muted)
 for i,o in ipairs(Items.MerchantOffers) do
  local row=button(panel,"",px(9,51+(i-1)*49),px(417,44))
  icon(row,o[1],4,2,40); icon(row,o[3],227,2,40)
  local cost=label(row,Items.Definitions[o[1]].name,px(47,2),px(137,19),14)
  cost.TextXAlignment=Enum.TextXAlignment.Left; cost.TextColor3=Items.color(o[1])
  local amount=label(row,"",px(47,21),px(128,19),14,C.muted)
  amount.TextXAlignment=Enum.TextXAlignment.Left
  local arrow=label(row,"→",px(188,0),px(38,44),23,C.gold)
  local item=label(row,Items.Definitions[o[3]].name,px(272,2),px(139,19),14)
  item.TextXAlignment=Enum.TextXAlignment.Left; item.TextColor3=Items.color(o[3])
  local qty=label(row,"× "..o[4],px(272,21),px(130,19),15,C.gold)
  qty.TextXAlignment=Enum.TextXAlignment.Left
  merchant.rows[i]={row=row,arrow=arrow,amount=amount}
  row.Activated:Connect(function() merchant.index=i; SFX.play("select"); refresh() end)
 end
 merchant.confirm=button(panel,"Confirmar troca",px(9,253),px(417,37),UI.moss)
 merchant.confirm.TextSize=16
 merchant.confirm.Activated:Connect(function()
  if merchant.id and tab=="merchant" and not pending and merchant.confirm.Active then request("barter",merchant.id,merchant.index) end
 end)
 function merchant.draw()
  merchant.tab.Visible=merchant.id~=nil
  local show=tab=="merchant" and merchant.id~=nil
  panel.Visible=show
  merchant.tab.BackgroundColor3=if show then UI.moss else C.slot
  merchant.tab.TextColor3=if show then C.gold else C.text
  if not show then return end
  local inv={slots=slots}
  merchant.balance.Text=tostring(Inv.amount(inv,"gold_coin"))
  for i,r in ipairs(merchant.rows) do
   local o=Items.MerchantOffers[i]
   local owned=Inv.amount(inv,o[1])
   r.amount.Text=owned.." / "..o[2]
   r.amount.TextColor3=if owned>=o[2] then Color3.fromRGB(184,224,145) else Color3.fromRGB(255,161,122)
   r.row.BackgroundColor3=if merchant.index==i then UI.moss else UI.paper
   r.arrow.TextSize=if merchant.index==i then 26 else 17
  end
  local ok,err=Inv.barter(Items,{slots=slots,revision=revision},Items.MerchantOffers[merchant.index])
  merchant.confirm.Active=ok
  merchant.confirm.Text=if ok then "Confirmar troca" else err
  merchant.confirm.BackgroundColor3=if ok then UI.moss else UI.tile
 end
end
do
 local Food=require(RS:WaitForChild("FoodRules"))
 local px=UDim2.fromOffset
 pot.tab=button(tabs,"Panela",px(0,0),px(0,0)); pot.tab.Visible=false
 local panel=Instance.new("Frame"); panel.Name="CookingPot"; panel.BackgroundTransparency=1
 panel.Position=px(465,83); panel.Size=px(435,250); panel.Visible=false; panel.Parent=bag
 local list=Instance.new("ScrollingFrame"); list.Size=UDim2.fromScale(1,1); list.BackgroundTransparency=1
 list.BorderSizePixel=0; list.CanvasSize=px(0,#Food.dishes*67); list.ScrollBarThickness=5; list.ScrollBarImageColor3=C.gold; list.Parent=panel
 local function icon(parent,x,y,size)
  local v=Instance.new("ViewportFrame"); v.BackgroundTransparency=1; v.Size=px(size,size); v.Position=px(x,y)
  v.Ambient=Color3.fromRGB(230,220,194); v.Parent=parent
  v:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() fitIcon(v) end)
  return v
 end
 local showAll=false
 local filter=button(panel,"Mostrar indisponíveis",px(0,0),px(425,28))
 local empty=label(panel,"Sem receitas disponíveis.",px(0,75),px(425,65),16)
 list.Position=px(0,33); list.Size=px(435,217)
 filter.Activated:Connect(function()
  showAll=not showAll
  list.CanvasPosition=Vector2.zero
  pot.draw()
 end)
 local rows={}
 for i,dish in ipairs(Food.dishes) do
  local row=Instance.new("Frame"); row.BackgroundTransparency=1; row.BorderSizePixel=0
  row.Position=px(0,(i-1)*67); row.Size=px(425,62); row.Parent=list
  local view=icon(row,3,3,54)
  local title=label(row,"",px(61,3),px(250,22),16,C.gold); title.TextXAlignment=Enum.TextXAlignment.Left
  local cost=label(row,"",px(61,25),px(252,36),12); cost.TextXAlignment=Enum.TextXAlignment.Left
  cost.RichText=true; cost:SetAttribute("WildsNoTranslate",true)
  local cook=button(row,"Cozinhar",px(320,11),px(96,40),UI.moss)
  cook.Activated:Connect(function()
   if pot.id and not pending and not pot.job then request("pot",pot.id,i) end
  end)
  for _,v in ipairs({title,cost,cook}) do
   v.TextScaled=true
   local limit=Instance.new("UITextSizeConstraint"); limit.MaxTextSize=if v==cost then 12 else 15; limit.Parent=v
  end
  rows[i]={frame=row,title=title,cost=cost,cook=cook,view=view}
 end
 -- Keep offscreen pot recipes out of the mobile viewport budget.
 local function visibleRecipes()
  local first=math.floor(list.CanvasPosition.Y/67)
  for i,row in ipairs(rows) do
   local visible=panel.Visible and list.Visible and row.index~=nil and row.frame.Visible and row.index>=first and row.index<=first+5
   if visible and not row.loaded then renderModel(row.view,Food.dishes[i].output)
   elseif not visible and row.loaded then row.view:ClearAllChildren() end
   row.loaded=visible
  end
 end
 list:GetPropertyChangedSignal("CanvasPosition"):Connect(visibleRecipes)
 panel:GetPropertyChangedSignal("Visible"):Connect(visibleRecipes)
 list:GetPropertyChangedSignal("Visible"):Connect(visibleRecipes)
 local progress=Instance.new("Frame"); progress.BackgroundColor3=UI.recess; progress.Size=UDim2.fromScale(1,1)
 progress.BorderSizePixel=0; progress.Parent=panel
 local status=label(progress,"Cozinhando...",px(0,8),px(435,32),25,C.gold); status.Font=UI.title
 renderModel(icon(progress,58,47,109),"cooking_pot")
 local clock=label(progress,"",px(161,79),px(110,37),20,C.gold)
 local slot=button(progress,"",px(275,55),px(90,90))
 local output=icon(slot,5,5,80)
 local track=Instance.new("Frame"); track.Position=px(32,165); track.Size=px(371,7); track.BackgroundColor3=C.slot; track.BorderSizePixel=0; track.Parent=progress
 local bar=Instance.new("Frame"); bar.BackgroundColor3=C.gold; bar.BorderSizePixel=0; bar.Parent=track
 local collect=button(progress,"Recolher",px(32,190),px(371,43),UI.moss)
 local function take()
  if pot.id and pot.job and not pending and workspace:GetServerTimeNow()>=pot.job.finish then request("pot",pot.id,"collect") end
 end
 slot.Activated:Connect(take); collect.Activated:Connect(take)
 local function update()
  if not panel.Visible or not pot.job then return end
  local left=math.max(0,pot.job.finish-workspace:GetServerTimeNow())
  local done=left<=0
  bar.Size=UDim2.fromScale(math.clamp(1-left/pot.job.seconds,0,1),1)
  clock.Text=if done then "→" else math.ceil(left).." s"
  if pot.done==done then return end
  pot.done=done; collect.Active=done; collect.BackgroundColor3=if done then UI.moss else C.slot
  local quantity=if (pot.job.count or 1)>1 then " ×"..pot.job.count else ""
  collect.TextColor3=if done then C.text else Items.color(pot.job.output)
  collect.Text=(if done then Language.text("Recolher") else Language.text(Items.Definitions[pot.job.output].name))..quantity
  status.Text=if done then "Pronto!" else "Cozinhando..."
  renderModel(output,if done then pot.job.output else pot.job.output:match("^(fish_%a+_%d)_cooked$"))
 end
 function pot.draw()
  pot.tab.Visible=pot.id~=nil
  panel.Visible=tab=="pot" and pot.id~=nil
  pot.tab.BackgroundColor3=if panel.Visible then UI.moss else C.slot
  if not panel.Visible then return end
  list.Visible=not pot.job; progress.Visible=not list.Visible
  filter.Visible=list.Visible; empty.Visible=false
  filter.Text=if showAll then "Ocultar indisponíveis" else "Mostrar indisponíveis"
  local shown=0
  if pot.job then update(); return end
  local bagState={slots=slots,nearby=storage.nearby}
  for i,dish in ipairs(Food.dishes) do
   local r=rows[i]; local parts={}
   local cost,count=Food.ingredients(Inv,bagState,storage.nearby,dish)
   local meal=Food.meals[dish.output]
   r.title.TextColor3=Items.color(dish.output)
   r.title.Text=Language.text(Items.Definitions[dish.output].name).."  ·  "..dish.seconds.." s"..(if meal then "  +"..meal.percent.."%" else "")
   local enough=cost~=nil
   for id,n in pairs(dish.cost) do
    if dish.batch then n=count end
    local have=Inv.recipeAmount(bagState,id)
    if have<n then enough=false end
    table.insert(parts,Items.coloredName(id,Language.text(Items.Definitions[id].name)).." "..have.."/"..n)
   end
   if dish.meat then table.insert(parts,Language.text("Carnes assadas").." "..(Inv.recipeAmount(bagState,"hare_cooked")+Inv.recipeAmount(bagState,"penguin_cooked")+Inv.recipeAmount(bagState,"boar_cooked")).."/"..dish.meat) end
   table.sort(parts)
   r.cost.Text=table.concat(parts,"  •  ")
   r.frame.Visible=enough or showAll
   r.cook.Interactable=enough
   if r.frame.Visible then
    r.frame.Position=px(0,shown*67)
    shown+=1; r.index=shown
   end
   r.cook.BackgroundColor3=if enough then UI.moss else UI.recess
   r.cook.Text=if enough then Language.text("Cozinhar")..(if dish.batch then " ×"..count else "") else "Faltam itens"
  end
  empty.Visible=shown==0
  list.CanvasSize=px(0,shown*67)
  visibleRecipes()
 end
 task.spawn(function()
  local nextRead=0
  while gui.Parent do
   task.wait(.15)
   if open and tab=="pot" and pot.id then
    update()
    if os.clock()>=nextRead and not pending then
     nextRead=os.clock()+2
     remote:FireServer("potRead",pot.id)
    end
   end
  end
 end)
end
refreshCraft=function()
 local near=player:GetAttribute("NearWorkbench")==true
 local nearAnvil=player:GetAttribute("NearAnvil")==true
 local stations={bench=near,anvil=nearAnvil,loom=player:GetAttribute("NearLoom")==true}
 if tab=="furnace" and not furnaceId then tab="bag"; furnaceSource=nil; source=false end
 furnaceTab.Visible=furnaceId~=nil; chestTab.Visible=chestId~=nil
 local free=player:GetAttribute("WildsGameMode")=="free"; freeTab.Visible=free
 if not free and tab=="free" then tab="bag" end
 pot.draw(); merchant.draw()
 local shown={bagTab,craftTab}; if pot.id then table.insert(shown,pot.tab) end; if merchant.id then table.insert(shown,merchant.tab) end; if furnaceId then table.insert(shown,furnaceTab) end; if chestTab.Visible then table.insert(shown,chestTab) end; if free then table.insert(shown,freeTab) end
 local current=({bag=bagTab,craft=craftTab,pot=pot.tab,merchant=merchant.tab,chest=chestTab,furnace=furnaceTab,free=freeTab})[tab]
 local width=math.min(152,650/#shown)
 for i,b in ipairs(shown) do
  local active=b==current
  b.Position=UDim2.fromOffset((i-1)*width,0); b.Size=UDim2.fromOffset(width-4,34)
  b.BackgroundTransparency=if active then 0 else 1
  b.BackgroundColor3=UI.tile; b.TextColor3=if active then UI.cream else UI.muted
  b.Font=if active then UI.title else UI.body
  b.TextSize=if active then 17 else 16
 end
 local machine=tab=="furnace"; local chestMode=tab=="chest"; local crafting=tab=="craft"
 bagRow.Visible=true; title.Visible=true; count.Visible=true; hint.Visible=true; divide.Visible=true; discard.Visible=not machine and not chestMode; transferButton.Visible=machine or chestMode
 gear.Visible=tab=="bag"; craft.Visible=crafting; furnacePanel.Visible=machine; freePanel.Visible=tab=="free"; if freePanel.Visible then buildFreeCatalog() end
 storage.sort.Visible=chestMode
 local focus=slots[source or selected]
 storage.star.Text=if focus and focus.favorite then "★ Desfavoritar" else "☆ Favoritar"
 storage.star.TextColor3=if focus and focus.favorite then C.gold else C.text
 if crafting and not source then hint.Text="Materiais da mochila e dos baús a até 2 chunks." end
 if refreshChest then refreshChest(chestMode) end
 if chestMode then hint.Text="Arraste ou toque para transferir." end
 if machine then
  hint.TextColor3=C.muted
  hint.Text=if source then "Escolha ingrediente ou combustível." elseif furnaceSource then "Escolha um espaço ou toque novamente para retirar." else "Toque ou arraste os itens para a fornalha."
  drawFurnace()
 end
 if crafting then
  local chosen=UI.moss
  local category=craft:GetAttribute("Category") or "all"
  for _,b in ipairs(craft.Filters:GetChildren()) do if b:IsA("TextButton") then b.BackgroundColor3=if b:GetAttribute("Category")==category then chosen else C.slot end end
  local bagState={slots=slots,nearby=storage.nearby}; local visible=0
  local showUnavailable=craft:GetAttribute("ShowUnavailable")==true
  unavailable.Text=if showUnavailable then "Ocultar indisponíveis" else "Mostrar indisponíveis"
  unavailable.BackgroundColor3=if showUnavailable then chosen else C.slot
  for _,entry in pairs(recipeRows) do
   local recipe=entry.recipe
   local show,craftable=Inv.recipeStatus(Items,bagState,recipe,stations,showUnavailable)
   show=show and unlocked(recipe) and (category=="all" or category==entry.category)
   entry.row.LayoutOrder=entry.index+(if craftable then 0 else 1000)
   entry.row.Visible=show
   if show then
    visible+=1
    if not entry.loaded then renderModel(entry.view,recipe.output); entry.loaded=true end
    local costs={}; local enough=true

    for id,n in pairs(recipe.cost) do
     local have=Inv.recipeAmount(bagState,id); local met=have>=n
     if not met then enough=false end
     local name=if id=="coal" or id=="charcoal" then Language.text("Carvão ou carvão vegetal") else Language.text(Items.Definitions[id].name)
     table.insert(costs,{name=name,text=Items.coloredName(id,name)..' <font color="'..(if met then "#F9F6EA" else "#F0A28D")..'">'..have.."/"..n..'</font>'})
    end
    table.sort(costs,function(a,b) return a.name<b.name end)
    local parts={}; for _,cost in ipairs(costs) do parts[#parts+1]=cost.text end
    entry.cost.Text=table.concat(parts,"  •  ")
    local ok=craftable
    entry.station.TextColor3=C.muted
    entry.cost.TextColor3=C.muted
    entry.button.BackgroundColor3=if ok then UI.moss else UI.recess
    entry.button.Text=if ok then "Fabricar" elseif enough then "Inventário cheio." else "Faltam itens"
   end
  end
  craft.RecipeList.Empty.Visible=visible==0
  local total=0; for _,r in ipairs(Recipes) do if unlocked(r) then total+=1 end end
  craft.RecipeCount.Text=tostring(visible).." / "..total
 end
end
local chestPanel=Instance.new("Frame"); chestPanel.Size=UDim2.fromOffset(435,174); chestPanel.Position=UDim2.fromOffset(465,108); chestPanel.BackgroundTransparency=1; chestPanel.Visible=false; chestPanel.Parent=bag
local chestTitle=label(chestPanel,"Baú selecionado",UDim2.fromOffset(0,-25),UDim2.fromOffset(435,22),14,C.gold); chestTitle.TextXAlignment=Enum.TextXAlignment.Left
local chestCells={}
function storage.transfer(from,to,mode)
 if pending or not chestId or not chestSlots then return end
 local selectedSource=if mode=="deposit" then source else chestSource
 local opt=ChestRules.request(chestSlots,from,to,mode,split and selectedSource==from)
 source=false; chestSource=nil; split=false
 request("chest",chestId,opt)
 refresh()
end
for i=1,27 do
 local col,row=(i-1)%9,math.floor((i-1)/9)
 local b=button(chestPanel,"",UDim2.new(col/9,2,0,row*49),UDim2.new(1/9,-4,0,45))
 local view=Instance.new("ViewportFrame"); view.Size=UDim2.new(1,-3,1,-4); view.BackgroundTransparency=1; view.Parent=b
 local qty=label(b,"",UDim2.new(0,2,1,-15),UDim2.new(1,-4,0,14),11); qty.TextXAlignment=Enum.TextXAlignment.Right
 chestCells[i]={button=b,view=view,qty=qty}
 b.Activated:Connect(function()
  if pending or not chestId or tab~="chest" or os.clock()<suppressUntil then return end
  if source then storage.transfer(source,i,"deposit")
  elseif chestSource and chestSource~=i then storage.transfer(chestSource,i,"internal")
  elseif chestSlots and chestSlots[i] then
   if chestSource==i or UIS:IsKeyDown(Enum.KeyCode.LeftShift) then storage.transfer(i,nil,"withdraw") else chestSource=i; refresh() end
  end
 end)
end
refreshChest=function(visible)
 chestPanel.Visible=visible
 if not visible then return end
 for i,c in ipairs(chestCells) do
  local s=chestSlots and chestSlots[i]; local id=s and s.id or nil
  if id~=c.id then renderModel(c.view,id); c.id=id end
  c.qty.Text=if s then tostring(s.n) else ""; c.button.BackgroundColor3=if chestSource==i then Color3.fromRGB(104,85,48) else UI.recess
 end
end
local function switchTab(t)
 tab=t; source=false; furnaceSource=nil; chestSource=nil; split=false; pointer=nil; refresh()
end
pot.tab.Activated:Connect(function() if pot.id then switchTab("pot") end end)
merchant.tab.Activated:Connect(function() if merchant.id then switchTab("merchant") end end)
bagTab.Activated:Connect(function() switchTab("bag") end)
freeTab.Activated:Connect(function() if player:GetAttribute("WildsGameMode")=="free" then switchTab("free") end end)
player:GetAttributeChangedSignal("WildsGameMode"):Connect(refresh)
task.spawn(function()
 while gui.Parent do
  task.wait(2)
  if open and tab=="craft" then remote:FireServer("supplies") end
 end
end)
craftTab.Activated:Connect(function() storage.nearby={}; remote:FireServer("supplies"); switchTab("craft"); craft.RecipeList.CanvasPosition=Vector2.zero end)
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
   local free=false; for i=1,#slots do if not slots[i] then free=true; break end end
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
  if slots[source] and slots[source].favorite then showNotice("Remova dos favoritos antes de descartar."); return end
  request("discard",source,false)
  source=false; split=false; refresh()
 end
end)
transferButton.Activated:Connect(function()
 if tab=="chest" and chestId and not pending then
  if chestSource then storage.transfer(chestSource,nil,"withdraw") elseif source then storage.transfer(source,nil,"deposit") end
 elseif tab=="furnace" and furnaceSource then transfer(furnaceSource,false,false) end
end)
local function point(input)
 if input.UserInputType==Enum.UserInputType.MouseButton1 then return UIS:GetMouseLocation() end
 return Vector2.new(input.Position.X,input.Position.Y)
end
local function inCell(pos)
 for i,c in ipairs(cells) do
  if i<=#slots and (i<=9 or open) then
   local a,b=c.cell.AbsolutePosition,c.cell.AbsoluteSize
   if pos.X>=a.X and pos.X<=a.X+b.X and pos.Y>=a.Y and pos.Y<=a.Y+b.Y then return i end
  end
 end
end
local ghost=label(gui,"",UDim2.fromOffset(0,0),UDim2.fromOffset(125,31),12)
ghost.BackgroundTransparency=.15; ghost.BackgroundColor3=C.base; ghost.Visible=false; ghost.ZIndex=25; corner(ghost,6)
local function activate(i)
 if os.clock()<suppressUntil or not ready() or revision<0 or i>#slots then return end
 if not open then
  if i<=9 then request("select",i,false) end
 elseif tab=="furnace" and furnaceSource then transfer(furnaceSource,i,false)
 elseif tab=="chest" then
  if pending then return end
  if chestSource then storage.transfer(chestSource,i,"withdraw")
  elseif source and source~=i then move(source,i)
  elseif source==i or (slots[i] and UIS:IsKeyDown(Enum.KeyCode.LeftShift)) then storage.transfer(i,nil,"deposit")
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
  ghost.TextColor3=Items.color(pointer.item or slots[pointer.index].id)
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
  for i,c in ipairs(chestCells) do local a,b=c.button.AbsolutePosition,c.button.AbsoluteSize; if pos.X>=a.X and pos.X<=a.X+b.X and pos.Y>=a.Y and pos.Y<=a.Y+b.Y then storage.transfer(p.chestIndex,i,"internal"); return end end
  local dest=inCell(pos); if dest then storage.transfer(p.chestIndex,dest,"withdraw") end; return
 end
 if p.role then
  local dest=inCell(pos)
  if dest then transfer(p.role,dest,false) end
  return
 end
 if tab=="chest" and chestId then
  for i,c in ipairs(chestCells) do local a,b=c.button.AbsolutePosition,c.button.AbsoluteSize; if pos.X>=a.X and pos.X<=a.X+b.X and pos.Y>=a.Y and pos.Y<=a.Y+b.Y then storage.transfer(p.index,i,"deposit"); return end end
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
Run.RenderStepped:Connect(function() local s=slots[selected]; ammoButton.Visible=ready() and not open and s and Items.Definitions[s.id] and Items.Definitions[s.id].ranged or false; if ammoButton.Visible then if s.id=="tree_launcher" then ammoButton.TextColor3=Items.color("wood"); ammoButton.Text="Madeira ×"..ammoCount("wood"); return end; local ch=player.Character; local readyAt=ch and ch:GetAttribute("WildsCrossbowReadyAt"); local cross=s.id=="wood_crossbow"; local id=if cross and readyAt then ch:GetAttribute("WildsBowAmmo") else chosenAmmo(); ammoButton.TextColor3=Items.color(id); local prefix=if cross then (if not readyAt then "Carregar · " elseif workspace:GetServerTimeNow()<readyAt then "Carregando... · " else "Disparar · ") else ""; ammoButton.Text=prefix..(if id and Items.Definitions[id] then Items.Definitions[id].name.." ×"..ammoCount(id)..(if UIS.TouchEnabled or readyAt then "" else " [Q]") else "Sem flechas") end end)
local function attack(target,screen)
 if slots[selected] and slots[selected].id=="iron_flail" then return end
 if not ready() or open then return end
 if not slots[selected] then return end
 local d=Items.Definitions[slots[selected].id]
 if player.Character and player.Character:GetAttribute("WildsEatingAt") then return end
 if d.grapple then
  local ch=player.Character
  if ch and ch:GetAttribute("WildsGrappled") then
   local serial=ch:GetAttribute("WildsHookSerial")
   if type(serial)=="number" and ch:GetAttribute("LocalHookReleased")~=serial then
    ch:SetAttribute("LocalHookReleased",serial); remote:FireServer("grappleRelease",serial)
   end
   return
  end
 end
 if d.ranged or d.magic or d.summon or d.grapple then
  local factor=player:GetAttribute("WildsAttackFactor") or 1
  local launcher=slots[selected].id=="tree_launcher"
  local ammo=if launcher then (if ammoCount("wood")>0 then "wood" else nil) elseif d.ranged then chosenAmmo() else nil
  if d.ranged and not ammo then showNotice(if launcher then "Sem madeira." else "Sem flechas."); return end
  if d.ranged and not launcher and player.Character then factor*=player.Character:GetAttribute("WildsBowRate") or 1 end
  local cooldown=if d.grapple then .18 else d.interval or (if d.summon then Items.Bee.Interval elseif d.magic then Items.Magic.Interval else Items.bowConfig(ammo,slots[selected].id).Cooldown)
  if os.clock()-lastSwing<(if d.magic and slots[selected].id=="frost_staff" then cooldown/(player.Character and player.Character:GetAttribute("WildsUseFactor") or 1)-.015 else cooldown/factor) then return end
  if d.crossbow and player.Character then local at=player.Character:GetAttribute("WildsCrossbowReadyAt"); if type(at)=="number" and workspace:GetServerTimeNow()<at then return end end
  local cam=workspace.CurrentCamera; if not cam then return end
  local ray=if screen then cam:ViewportPointToRay(screen.X,screen.Y) else nil
  local dir=if ray then ray.Direction else cam.CFrame.LookVector
  local hr=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  if ray and hr then
   local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={player.Character}; q.IgnoreWater=true
   local hit=workspace:Raycast(ray.Origin,ray.Direction*180,q); local at=if hit then hit.Position else ray.Origin+ray.Direction*180
   local delta=at-(hr.Position+Vector3.new(0,if d.grapple then 0 else 1.1,0)); if delta.Magnitude>.1 then dir=delta.Unit end
  end
  lastSwing=os.clock(); local ch=player.Character; if ch then ch:SetAttribute("LocalSwordStart",nil) end
  remote:FireServer("attack",target,dir,ammo); return
 end
 if d.slam then
  local fists=slots[selected].id=="ancestral_fists"
  local cooldown=if fists then (d.interval or 1.75) else Items.Maul.Cooldown
  if os.clock()-lastSwing<cooldown/(player:GetAttribute("WildsAttackFactor") or 1) then return end
  if fists then
   local hr=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
   if not hr then return end
   lastSwing=os.clock(); remote:FireServer("attack",target,hr.CFrame.LookVector)
  else
   lastSwing=os.clock(); remote:FireServer("attack",target)
  end
  return
 end
 local factor=if d.kind~="weapon" and player.Character and player.Character:GetAttribute("WildsExcavationGloves") then Items.Accessory.ToolMultiplier else 1
 if os.clock()-lastSwing<(if d.kind=="weapon" then Items.meleeInterval(d) else .75)/(player:GetAttribute("WildsAttackFactor") or 1)/factor/(if slots[selected].id=="ruby_daggers" and player.Character and (player.Character:GetAttribute("WildsRubyUntil") or 0)>workspace:GetServerTimeNow() then Items.rubyFactor(player.Character:GetAttribute("WildsRubyStacks")) else 1) then return end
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
local preview,placementPoint,pillar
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
local function pitch(screen)
 local ray=workspace.CurrentCamera:ViewportPointToRay(screen.X,screen.Y)
 return math.asin(math.clamp(ray.Direction.Y,-1,1))
end
local function pillarSize(screen)
 if not pillar then return BuildRules.minPillar end
 local h=pillar.initial+(pitch(screen)-pillar.pitch)*28
 return math.clamp(math.round(h*10)/10,BuildRules.minPillar,BuildRules.maxPillar)
end
local lastPreview=0
Run.RenderStepped:Connect(function()
 if not placing() then
  if preview then preview:Destroy(); preview=nil end
  rotateButton.Visible=false; invertButton.Visible=false; placementPoint=nil; pillar=nil; return
 end
 rotateButton.Visible=true
 if os.clock()-lastPreview<.08 then return end
 lastPreview=os.clock()
 local kind=slots[selected].id
 local variant=Kit.items[kind]; local base=variant and variant.base or kind
 invertButton.Visible=BuildModels.canonical(kind)=="wood_triangle"
 if preview and preview:GetAttribute("PreviewKind")~=kind then preview:Destroy(); preview=nil end
 if not preview then
  preview=Models.make(kind,true); preview.Name="StationPreview"; preview:SetAttribute("PreviewKind",kind)
  for _,p in ipairs(preview:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.Transparency=.5; p.Material=Enum.Material.SmoothPlastic end end
  preview.Parent=workspace
 end
 if pillar and pillar.kind~=kind then pillar=nil end
 local screen=aimedScreen()
 local hit=if pillar then pillar.hit else getPoint(screen)
 local height=pillarSize(screen)
 local c=hit and BuildRules.candidate(player.Character,base,hit,rotation,inverted,player:GetAttribute("WildsLayer") or "surface",height)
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
  if BuildModels.canonical(base)=="wood_pillar" then
   local h=if c then c.height else height
   if preview:GetAttribute("PillarHeight")~=h then
    preview:Destroy()
    preview=BuildModels.make(kind,true,nil,h)
    preview.Name="StationPreview"
    preview:SetAttribute("PreviewKind",kind)
    preview:SetAttribute("InvertedPreview",false)
    preview:SetAttribute("PillarHeight",h)
    preview.Parent=workspace
   end
  end
  preview:PivotTo(if c then BuildRules.frame(c) else CFrame.new(hit.Position)*CFrame.Angles(0,rotation*math.pi/12,0))
  if BuildModels.isFence(base) then
   local signature=if c then tostring(c.p)..":"..tostring(c.angle) else ""
   if preview:GetAttribute("FencePreview")~=signature then BuildRules.fencePreview(preview,c,base); preview:SetAttribute("FencePreview",signature) end
  end
  if BuildModels.canonical(kind)=="wood_foundation" then
   local signature=if c then tostring(c.p)..":"..tostring(c.angle)..":"..tostring(c.support) else ""
   if c and not c.support then
    if preview:GetAttribute("SupportPreview")~=signature then BuildRules.extendFoundation(preview,c,player:GetAttribute("WildsLayer") or "surface"); preview:SetAttribute("SupportPreview",signature) end
   else preview:SetAttribute("SupportPreview",nil); for _,p in ipairs(preview:GetChildren()) do if p.Name=="FoundationExtension" then p:Destroy() end end end
  end
  for _,p in ipairs(preview:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.Transparency=.47; if variant or Items.Definitions[kind].mountedFish then local original=p:GetAttribute("PreviewFinish"); if not original then original=p.Color; p:SetAttribute("PreviewFinish",original) end; p.Color=if c then original else Color3.fromRGB(216,84,73) else p.Color=if c then Color3.fromRGB(85,202,114) else Color3.fromRGB(216,84,73) end end end
 end
end)
local foodButton=button(gui,"Usar [F]",UDim2.new(1,-116,1,-152),UDim2.fromOffset(104,38)); foodButton.Visible=false
local function actionLayout()
 if UIS.TouchEnabled then
  local sz=gui.AbsoluteSize; local v=HUD.mobile(sz.X,sz.Y)
  root.Size=UDim2.fromOffset(v.hotbarWidth,v.hotbarHeight); root.Position=UDim2.new(.5,0,1,-8)
  bagButton.Size=UDim2.fromOffset(58,54); bagButton.Position=UDim2.new(1,-58,0,-56); bagButton.Text=if open then "Fechar" else "Mochila"
  itemName.Size=UDim2.new(1,-65,0,23); itemName.Position=UDim2.fromOffset(0,-26); itemName.TextSize=11; itemName.TextWrapped=false; itemName.TextTruncate=Enum.TextTruncate.AtEnd
  notice.TextSize=11; notice.Position=UDim2.new(.23,0,.13,0); notice.Size=UDim2.new(.54,0,0,29)
  ammoButton.TextSize=10; ammoButton.Size=UDim2.fromOffset(142,25); ammoButton.Position=UDim2.new(.5,-71,1,-(v.hotbarHeight+(if v.hotbarWidth<320 then 82 else 38)))
  foodButton.TextSize=11; foodButton.Size=UDim2.fromOffset(70,32); foodButton.Position=UDim2.new(1,-147,1,-HUD.controlBottom(sz.Y)-40)
 end
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(actionLayout); actionLayout()
local cookLabel=label(gui,"",UDim2.new(.5,-112,1,-126),UDim2.fromOffset(224,24),12,C.gold); cookLabel.Visible=false
local heldUse=false; local useInput; local cookStart=nil; local cookedReady=false; local useSerial=0
local endUse
local function beginUse(input)
 if heldUse then endUse(); return end
 if not ready() or open or pending then return end
 local slot=slots[selected]; if not slot then return end
 if Items.Definitions[slot.id].kind=="usable" then remote:FireServer("useItem"); return end
 if Items.Definitions[slot.id].kind~="food" then return end
 if Items.Definitions[slot.id].hunger then remote:FireServer("useFood"); return end
 heldUse=true; useInput=input; useSerial+=1; local serial=useSerial; remote:FireServer("useFood")
 task.delay(2,function() if heldUse and useSerial==serial and not cookStart then endUse() end end)
end
endUse=function()
 if heldUse then remote:FireServer("cookStop") end
 heldUse=false; useInput=nil; useSerial+=1; cookStart=nil; cookLabel.Visible=false
end
-- The visible button toggles cooking; F keeps its hold-to-cook behavior.
-- Releasing a touch on the button must not immediately stop the new session.
foodButton.Activated:Connect(function(input) if input and (input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch or input.KeyCode==Enum.KeyCode.ButtonA) then beginUse(nil) end end)
UIS.InputEnded:Connect(function(input) if useInput and (input==useInput or (useInput.KeyCode==Enum.KeyCode.F and input.KeyCode==Enum.KeyCode.F)) then endUse() end end)
UIS.WindowFocusReleased:Connect(function() if heldUse then endUse() end end)
Run.RenderStepped:Connect(function()
 local slot=slots[selected]; local food=slot and Items.Definitions[slot.id].kind=="food"
 foodButton.Visible=ready() and not open and (food or heldUse or (slot and Items.Definitions[slot.id].kind=="usable")) == true
 local eatingAt=player.Character and player.Character:GetAttribute("WildsEatingAt")
 local drinking=slot and Items.Definitions[slot.id].potion
 foodButton.Text=if drinking then (if eatingAt then "Bebendo..." elseif UIS.TouchEnabled then "Beber" else "Beber [F]") elseif eatingAt then "Comendo..." elseif heldUse and cookStart then "Soltar" elseif heldUse then "Cancelar" elseif slot and Items.Definitions[slot.id].hunger then (if UIS.TouchEnabled then "Comer" else "Comer [F]") else (if UIS.TouchEnabled then "Usar" else "Usar [F]")
 foodButton.Active=not eatingAt
 if heldUse and (not ready() or open or (not food and not cookStart)) then endUse() end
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
local dialog=Instance.new("Frame"); dialog.AnchorPoint=Vector2.new(.5,.5); dialog.Position=UDim2.fromScale(.5,.5); dialog.Size=UDim2.new(.83,0,0,170); dialog.BackgroundColor3=C.base; dialog.BorderSizePixel=0; dialog.Parent=dim; corner(dialog,6)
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
 if placing() and BuildModels.canonical(slots[selected].id)=="wood_pillar" then
  local kind=slots[selected].id
  if pillar and pillar.kind~=kind then pillar=nil end
  local point=if UIS.TouchEnabled then aimedScreen() else screen
  local hit=if pillar then pillar.hit else getPoint(point)
  local c=hit and BuildRules.candidate(player.Character,kind,hit,rotation,false,player:GetAttribute("WildsLayer") or "surface",pillarSize(point))
  if not c then showNotice("Encaixe inválido.");return end
  if not pillar then
   local start=BuildRules.candidate(player.Character,kind,hit,rotation,false,player:GetAttribute("WildsLayer") or "surface",11.2)
   pillar={kind=kind,hit=hit,pitch=pitch(point),initial=if start then start.height else c.height}
   showNotice("Base fixa. Mire para ajustar a altura e confirme. Troque de item para cancelar.")
  else
   request("place",hit.Position,{step=rotation,height=c.height})
   pillar=nil;rotation=0
  end
  return
 end
 local clicked=getPoint(screen)
 local held=slots[selected]
 if held and Items.Definitions[held.id].rod then
  local ray=workspace.CurrentCamera:ViewportPointToRay(screen.X,screen.Y)
  local target=require(RS.WaterSurface).aim(ray,if clicked then clicked.Distance else 180)
  remote:FireServer("castRod",target or (clicked and clicked.Position))
  return
 end
 local target=targetAt(screen); local slot=slots[selected]; local def=slot and Items.Definitions[slot.id]
 if clicked and not (slot and BuildModels.isHammer(slot.id)) then
  local node=clicked.Instance
  while node and node~=workspace do
   if node:IsA("Model") and node:GetAttribute("BuildKind")=="crusher" and slot and slot.id=="fossil" then request("crushFossil",clicked.Position,node); return end
   if node:IsA("Model") and node:GetAttribute("BuildKind")=="bed" then remote:FireServer("sleep",clicked.Position); return end
   if node:IsA("Model") and node:GetAttribute("BuildKind")=="cooking_pot" then remote:FireServer("potOpen",clicked.Position); return end
   if node:IsA("Model") and node:GetAttribute("WildsFurnaceId") then remote:FireServer("furnaceOpen",clicked.Position,node); return end
   node=node.Parent
  end
 end
 if target and target:GetAttribute("SacredTree") then remote:FireServer("sacred",target); return end
 if def and (def.ranged or def.slam or def.magic or def.summon or def.grapple) then attack(target,screen); return end
 if target and (target:GetAttribute("BerryBush") or target:GetAttribute("BeeHive")) and def and (def.kind=="tool" or def.kind=="weapon") then attack(target,screen); return end
 if slots[selected] and slots[selected].id=="glass" then
  if clicked then local m=BuildRules.owner(clicked.Instance); if m and m:GetAttribute("BuildKind")=="wood_window" then request("glaze",clicked.Position,m) else showNotice("Selecione uma parede com janela.") end end
  return
 end
 if clicked then
  local node=clicked.Instance
  while node and node~=workspace do
   if node:IsA("Model") and node:GetAttribute("BuildKind")=="chest" then
    if not (slots[selected] and BuildModels.isHammer(slots[selected].id)) then remote:FireServer("chestOpen",clicked.Position,node); return end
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
-- The dedicated mobile attack button owns only its own touch. Camera movement
-- and the thumbstick are never interpreted as attacks.
local flailInput,flailStarted,flailCharacter,flailMobile
local flailPendingUntil=0
local frostInput,frostNext
local function frostSelected() return slots[selected] and slots[selected].id=="frost_staff" end
local function startFrost(input) if not ready() or open or confirmToken or frostInput then return end; frostInput=input; frostNext=0 end
local function flailSelected() return slots[selected] and slots[selected].id=="iron_flail" end
local function flailDirection(mobile)
 local cam=workspace.CurrentCamera; local hr=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 if not cam or not hr then return Vector3.new(0,0,-1) end
 local screen=if mobile then cam.ViewportSize*.5 else UIS:GetMouseLocation()
 local ray=cam:ViewportPointToRay(screen.X,screen.Y)
 local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={player.Character}; q.IgnoreWater=true
 local hit=workspace:Raycast(ray.Origin,ray.Direction*150,q)
 local at=if hit then hit.Position else ray.Origin+ray.Direction*150
 local d=at-(hr.Position+Vector3.new(0,-.35,0))
 local flat=Vector3.new(d.X,0,d.Z)
 if flat.Magnitude<.2 then flat=Vector3.new(hr.CFrame.LookVector.X,0,hr.CFrame.LookVector.Z) end
 if flat.Magnitude<.01 then flat=Vector3.new(0,0,-1) end
 return (flat.Unit+Vector3.yAxis*math.clamp(d.Y/math.max(flat.Magnitude,1),0,.65)).Unit
end
local flailButton=button(gui,"ATACAR",UDim2.new(1,-94,1,-205),UDim2.fromOffset(66,66))
flailButton.Name="FlailAttack"; flailButton.Visible=false; flailButton.Active=true; flailButton.AutoButtonColor=false
flailButton.ZIndex=16; corner(flailButton,33); flailButton:SetAttribute("WildsSpecialSFX",true)
local function canFlail()
 local ch=player.Character
 return ready() and not open and not confirmToken and flailSelected() and ch and not ch:GetAttribute("WildsEatingAt") and not ch:GetAttribute("WildsFlailPhase") and os.clock()>=flailPendingUntil
end
local function beginFlail(input,mobile)
 if flailInput or not canFlail() then return end
 flailInput=input; flailStarted=os.clock(); flailCharacter=player.Character; flailMobile=mobile
 flailPendingUntil=os.clock()+.30
 remote:FireServer("flailStart")
end
local function endFlail(cancel)
 if not flailInput then return end
 local elapsed=os.clock()-flailStarted; local mobile=flailMobile
 cancel=cancel or elapsed<Items.Flail.MinHold/(flailCharacter and flailCharacter:GetAttribute("WildsUseFactor") or 1) or player.Character~=flailCharacter
 flailInput=nil; flailStarted=nil; flailCharacter=nil; flailMobile=nil
 if cancel then
  flailPendingUntil=os.clock()+.10; remote:FireServer("flailCancel")
 else
  flailPendingUntil=os.clock()+.5
  remote:FireServer("flailRelease",flailDirection(mobile))
 end
end
flailButton.InputBegan:Connect(function(input)
 if input.UserInputType==Enum.UserInputType.Touch then if frostSelected() then startFrost(input) else beginFlail(input,true) end end
end)
UIS.InputEnded:Connect(function(input)
 if frostInput and (input==frostInput or input.UserInputType==Enum.UserInputType.MouseButton1 and frostInput.UserInputType==input.UserInputType) then frostInput=nil end
 if flailInput and (input==flailInput or (input.UserInputType==Enum.UserInputType.MouseButton1 and flailInput.UserInputType==input.UserInputType)) then
  endFlail(not ready() or open or not flailSelected() or input.UserInputState==Enum.UserInputState.Cancel)
 end
end)
UIS.WindowFocusReleased:Connect(function() frostInput=nil; endFlail(true) end)
player.CharacterRemoving:Connect(function() frostInput=nil; endFlail(true) end)
Run.RenderStepped:Connect(function()
 if flailInput and (not ready() or open or not flailSelected() or player.Character~=flailCharacter) then endFlail(true) end
 if frostInput then
  if not ready() or open or not frostSelected() or confirmToken then frostInput=nil elseif os.clock()>=(frostNext or 0) then frostNext=os.clock()+1/6/(player.Character and player.Character:GetAttribute("WildsUseFactor") or 1); attack(nil,aimedScreen()) end
 end
 flailButton.Visible=UIS.TouchEnabled and ready() and not open and (flailSelected() or frostSelected()) or false
 if flailButton.Visible then
  local ch=player.Character; local phase=ch and ch:GetAttribute("WildsFlailPhase")
  flailButton.BackgroundColor3=if phase=="charge" or flailInput then Color3.fromRGB(79,110,73) elseif phase or os.clock()<flailPendingUntil then Color3.fromRGB(48,51,48) else C.slot
 end
end)
UIS.TouchTapInWorld:Connect(function(pos,processed)
 if flailSelected() or frostSelected() then return end
 if not processed and not open and not inCell(pos) then useWorld(pos) end
end)
local keyMap={[Enum.KeyCode.One]=1,[Enum.KeyCode.Two]=2,[Enum.KeyCode.Three]=3,[Enum.KeyCode.Four]=4,[Enum.KeyCode.Five]=5,[Enum.KeyCode.Six]=6,[Enum.KeyCode.Seven]=7,[Enum.KeyCode.Eight]=8,[Enum.KeyCode.Nine]=9}
UIS.InputBegan:Connect(function(input,processed)
 if confirmToken then if input.KeyCode==Enum.KeyCode.Escape then dismissDemolition(true) end; return end
 if processed or UIS:GetFocusedTextBox() or not ready() then return end
 if input.KeyCode==Enum.KeyCode.E then endUse(); toggle(); return end
 if input.KeyCode==Enum.KeyCode.Q and not open and slots[selected] and Items.Definitions[slots[selected].id] and Items.Definitions[slots[selected].id].ranged then cycleAmmo(); return end
 if not open and input.KeyCode==Enum.KeyCode.F then beginUse(input); return end
 if input.KeyCode==Enum.KeyCode.R and placing() then
  local step=if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then 6 else 1
  rotation=(rotation+(if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then -step else step))%24; return
 end
 if input.KeyCode==Enum.KeyCode.X and placing() then inverted=not inverted; return end
 local slot=keyMap[input.KeyCode]
 if slot and not open then request("select",slot,false); return end
 if frostSelected() and not open then
  if input.UserInputType==Enum.UserInputType.MouseButton1 and not inCell(point(input)) then startFrost(input) end; return
 end
 if flailSelected() and not open then
  if input.UserInputType==Enum.UserInputType.MouseButton1 and not inCell(point(input)) then beginFlail(input,false) end
  return
 end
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
   confirmToken=a; confirmKind.TextColor3=Items.color(b); confirmKind.Text=Items.Definitions[b] and Items.Definitions[b].name or tostring(b); highlight.Adornee=c; highlight.Enabled=true; confirmationGui.Enabled=true
   task.delay(20,function() if confirmToken==a then dismissDemolition(true) end end)
  else remote:FireServer("demolishCancel") end
 elseif kind=="supplies" then
  local changed=false
  for id,n in pairs(a) do if storage.nearby[id]~=n then changed=true; break end end
  if not changed then for id in pairs(storage.nearby) do if not a[id] then changed=true; break end end end
  storage.nearby=a
  if changed and open and (tab=="craft" or tab=="pot") then refresh() end
 elseif kind=="potOpen" and ready() then
  releaseChest()
  if furnaceId then remote:FireServer("furnaceClose",furnaceId) end
  furnaceId=nil; furnaceState=nil; predictedFurnace=nil; merchant.id=nil
  pot.id=a; pot.job=b; pot.done=nil; tab="pot"; storage.nearby={}
  setOpen(true); gui.Enabled=true; refresh(); remote:FireServer("supplies")
 elseif kind=="potState" and pot.id==a then
  if not b or not pot.job or b.finish~=pot.job.finish then pot.done=nil end
  pot.job=b; refresh()
 elseif kind=="potClose" and pot.id==a then
  setOpen(false); showNotice("Aproxime-se da panela.")
 elseif kind=="merchantOpen" then
  if ready() then
   releaseChest()
   if furnaceId then remote:FireServer("furnaceClose",furnaceId) end
   furnaceId=nil; furnaceState=nil; predictedFurnace=nil
   merchant.id=a; merchant.index=1; tab="merchant"
   setOpen(true); gui.Enabled=true; refresh()
  end
 elseif kind=="merchantClose" and merchant.id then
  setOpen(false); showNotice("Mercador fora de alcance.")
 elseif kind=="chestOpen" then
  if ready() and type(a)=="string" and type(b)=="table" then
   local ok,err=pcall(function()
    if furnaceId then remote:FireServer("furnaceClose",furnaceId) end; furnaceId=nil; furnaceState=nil; predictedFurnace=nil
     chestId=a; chestSlots=ChestRules.copy(b); chestSource=nil; tab="chest"
    setOpen(true); gui.Enabled=true; refresh()
   end)
   if not ok then
    warn("Chest UI:",err)
    setOpen(false); gui.Enabled=ready(); showNotice("Não foi possível abrir o baú. Tente novamente.")
   end
  else remote:FireServer("chestClose") end
 elseif kind=="chestSpent" then
  if a==chestId then setOpen(false); refresh() end
 elseif kind=="chestState" then
  if a==chestId then
   -- A second viewer can move or sort the selected stack during a drag.
   local i=pointer and pointer.chestIndex or chestSource
   if i then
    local old=chestSlots and chestSlots[i]
    local new=type(b)=="table" and b[i]
    if not old or not new or old.id~=new.id or old.n~=new.n then
     chestSource=nil; split=false; pointer=nil; ghost.Visible=false
    end
   end
   chestSlots=if type(b)=="table" then ChestRules.copy(b) else nil
   if not chestSlots then setOpen(false); showNotice("Baú fora de alcance.") end
   refresh()
  end

 elseif kind=="furnaceOpen" then
  if ready() and type(a)=="string" and type(b)=="table" then
   releaseChest(); furnaceId=a; furnaceState=b; predictedFurnace=nil; furnaceSource=nil; source=false; tab="furnace"
   setOpen(true); gui.Enabled=true; refresh()
  else remote:FireServer("furnaceClose",a) end
 elseif kind=="furnace" then
  if a==furnaceId and furnaceId then
   if type(b)~="table" then setOpen(false); showNotice("Fornalha fora de alcance."); refresh()
   else
    if not predictedFurnace then furnaceState=b end
    if open and tab=="furnace" then drawFurnace() end
   end
  end
 elseif kind=="cookStart" then if heldUse then cookStart=os.clock(); cookedReady=false else remote:FireServer("cookStop") end
 elseif kind=="cookReady" then cookedReady=true; SFX.play("craftReady")
 elseif kind=="cookEnd" then heldUse=false; useInput=nil; useSerial+=1; cookStart=nil; cookLabel.Visible=false
 elseif kind=="pickupNames" then
  local parts={}
  for id,n in pairs(a) do
   table.insert(parts,"+"..n.." "..Items.coloredName(id,Language.text(Items.Definitions[id].name)))
  end
  table.sort(parts); showNotice(table.concat(parts," · "),nil,true)
 elseif kind=="notice" then showNotice(a,b)
 elseif kind=="hit" and typeof(a)=="Instance" and a.Parent then
  local trunk=a:FindFirstChild("Trunk") or a.PrimaryPart
  if not trunk then return end
  local old=trunk:FindFirstChild("HitFeedback"); if old then old:Destroy() end
  local billboard=Instance.new("BillboardGui"); billboard.Name="HitFeedback"; billboard.Adornee=trunk
  billboard.Size=UDim2.fromOffset(110,26); billboard.StudsOffset=Vector3.new(0,1,0); billboard.AlwaysOnTop=true; billboard.Parent=trunk
  local l=label(billboard,if b>0 then tostring(b).."/"..tostring((Ore.Defs[a:GetAttribute("OreKind") or ""] or {hp=a:GetAttribute("TreeHealth") or (if a:GetAttribute("BeeHive") then 6 else 10)}).hp) else "QUEBRADO",UDim2.fromScale(0,0),UDim2.fromScale(1,1),16,C.gold)
  l.TextStrokeTransparency=.12
  Motion.tween(billboard,.42,{StudsOffset=Vector3.new(0,1.65,0)})
  task.delay(.62,function()
   if billboard.Parent then Motion.tween(l,.24,{TextTransparency=1,TextStrokeTransparency=1}) end
  end)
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
workspace:GetAttributeChangedSignal("WorldReady"):Connect(function() if not workspace:GetAttribute("WorldReady") then dismissDemolition(true); setOpen(false); ghost.Visible=false end; syncReady() end)
player.CharacterRemoving:Connect(function() dismissDemolition(true); if open then setOpen(false); ghost.Visible=false end end)
player:GetAttributeChangedSignal("WildsTransition"):Connect(function()
 if player:GetAttribute("WildsTransition") then
  dismissDemolition(true)
  if open then setOpen(false) end
  pointer=nil
  ghost.Visible=false
 end
 -- The terminal can close during travel without another spawn-ready change.
 syncReady()
end)
local function onMenu() if player:GetAttribute("WildsMenuOpen") or player:GetAttribute("WildsAchievementsOpen") or player:GetAttribute("WildsMapOpen") or player:GetAttribute("WildsTerminalOpen") then remote:FireServer("cancelFood"); dismissDemolition(true); setOpen(false); pointer=nil; ghost.Visible=false end; syncReady() end
player:GetAttributeChangedSignal("WildsMenuOpen"):Connect(onMenu)
player:GetAttributeChangedSignal("WildsAchievementsOpen"):Connect(onMenu)
player:GetAttributeChangedSignal("WildsMapOpen"):Connect(onMenu)
player:GetAttributeChangedSignal("WildsTerminalOpen"):Connect(onMenu)
player:GetAttributeChangedSignal("WildsSpawnReady"):Connect(syncReady)
player:GetAttributeChangedSignal("WildsRecipeGuideOpen"):Connect(syncReady)
syncReady()
task.spawn(function()
 while revision<0 do
  if ready() then remote:FireServer("sync") end
  task.wait(1)
 end
end)

-- Item information on mouse hover and stationary touch. Independent of drag and transfer UI.
local tooltip=Instance.new("Frame"); tooltip.Name="ItemTooltip"; tooltip.BackgroundColor3=C.base; tooltip.BackgroundTransparency=.03; tooltip.Size=UDim2.fromOffset(260,120); tooltip.Visible=false; tooltip.ZIndex=70; tooltip.Parent=gui; corner(tooltip,7)
local tipText=label(tooltip,"",UDim2.fromOffset(9,6),UDim2.new(1,-18,1,-12),13,C.text); tipText.TextXAlignment=Enum.TextXAlignment.Left; tipText.TextYAlignment=Enum.TextYAlignment.Top; tipText.ZIndex=71; tipText.RichText=true; tipText.AutoLocalize=false; tipText:SetAttribute("WildsNoTranslate",true)
local tipAccent=Instance.new("Frame")
tipAccent.Position=UDim2.fromOffset(0,8); tipAccent.Size=UDim2.new(0,3,1,-16)
tipAccent.BorderSizePixel=0; tipAccent.ZIndex=71; tipAccent.Parent=tooltip
local tipOwner,tipTouch,tipStart
local tipSerial=0
local function hideTip() tipSerial+=1; tooltip.Visible=false; tipOwner=nil; tipTouch=nil end
local function showTip(owner,id,pos)
 if not open or not bag.Visible or not gui.Enabled then hideTip(); return end
 local info=Items.info(id)
 if not info then hideTip(); return end
 local lines={}; for _,v in ipairs(info.lines) do table.insert(lines,Language.text(v)) end
 tipAccent.BackgroundColor3=Items.color(id)
 tipText.Text='<font size="15"><b>'..Items.coloredName(id,Language.text(info.name))..'</b></font>\n'..Items.coloredName(id,"◆  "..Language.text(Items.Ranks[info.rarity]))..'\n' ..table.concat(lines,"\n").."\n"..Language.text(info.description)
 local h=math.clamp(67+#lines*17+math.ceil(#info.description/32)*16,115,265)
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


