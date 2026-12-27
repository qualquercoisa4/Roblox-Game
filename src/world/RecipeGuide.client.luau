local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local UI=require(RS:WaitForChild("WildsUI"))
local UIS=game:GetService("UserInputService")
local player=Players.LocalPlayer
local remote=RS:WaitForChild("SurvivalEvent")
local Items=require(RS:WaitForChild("Items"))
local Recipes=require(RS:WaitForChild("Recipes"))
local Kit=require(RS:WaitForChild("ConstructionCatalog"))
local function unlockedRecipes()
 local token=game:GetService("Players").LocalPlayer:GetAttribute("WildsBuildKits")
 local out={}; for _,r in ipairs(Recipes) do if not r.unlock or Kit.ownsToken(token,r.unlock) then table.insert(out,r) end end
 for _,dish in ipairs(require(RS:WaitForChild("FoodRules")).dishes) do
  if Items.Definitions[dish.output].potion then
   table.insert(out,{id="pot:"..dish.output,station="pot",output=dish.output,cost=dish.cost})
  end
 end
 return out
end
local Rules=require(RS:WaitForChild("RecipeGuideRules"))
local Models=require(RS:WaitForChild("ItemModels"))
local Lang=require(RS:WaitForChild("Language"))
local SFX=require(RS:WaitForChild("WildsSFX"))
local C={shade=UI.ink,base=UI.paper,panel=UI.recess,edge=UI.edge,gold=UI.brass,text=UI.cream,muted=UI.muted,green=Color3.fromRGB(172,216,132)}
local gui=Instance.new("ScreenGui"); gui.Name="RecipeBook"; gui.ResetOnSpawn=false; gui.DisplayOrder=55; gui.IgnoreGuiInset=false; gui.Enabled=false; gui.Parent=player:WaitForChild("PlayerGui")
local function round(o)
 UI.square(o)
end
local function frame(parent,name,pos,size,color)
 local v=Instance.new("Frame"); v.Name=name; v.Position=pos; v.Size=size; v.BorderSizePixel=0; v.BackgroundColor3=color; v.Parent=parent; round(v); return v
end
local function label(parent,text,pos,size,font,col)
 local o=Instance.new("TextLabel"); o.Text=text; o.Position=pos; o.Size=size; o.BackgroundTransparency=1; o.TextSize=font; o.TextColor3=col or C.text; o.Font=UI.body; o.TextXAlignment=Enum.TextXAlignment.Left; o.TextTruncate=Enum.TextTruncate.AtEnd; o.Parent=parent; return o
end
local function button(parent,text,pos,size)
 local b=Instance.new("TextButton"); b.Text=text; b.Position=pos; b.Size=size; b.BackgroundColor3=C.panel; b.BorderSizePixel=0; b.TextColor3=C.text; b.TextSize=14; b.Font=UI.action; b.Parent=parent; round(b); return b
end
local dim=Instance.new("TextButton"); dim.Name="Shade"; dim.Text=""; dim.AutoButtonColor=false; dim.BackgroundColor3=C.shade; dim.BackgroundTransparency=.17; dim.Size=UDim2.fromScale(1,1); dim.Modal=true; dim.Parent=gui
local panel=frame(dim,"Book",UDim2.fromScale(.5,.5),UDim2.new(.92,0,.90,0),C.base); panel.AnchorPoint=Vector2.new(.5,.5)
local limit=Instance.new("UISizeConstraint"); limit.MaxSize=Vector2.new(1020,640); limit.Parent=panel
local title=label(panel,Lang.text("Livro de Receitas"),UDim2.fromOffset(15,5),UDim2.new(1,-74,0,32),23,C.gold); title.Font=UI.title
local close=button(panel,"×",UDim2.new(1,-43,0,7),UDim2.fromOffset(34,30)); close.TextSize=22
local left=frame(panel,"Materials",UDim2.fromOffset(12,45),UDim2.new(.34,-14,1,-57),C.panel)
local right=frame(panel,"Recipes",UDim2.new(.34,5,0,45),UDim2.new(.66,-17,1,-57),C.panel)
label(left,Lang.text("Seus itens"),UDim2.fromOffset(9,4),UDim2.new(1,-18,0,24),14,C.gold)
local heading=label(right,Lang.text("Selecione um material"),UDim2.fromOffset(10,4),UDim2.new(1,-20,0,25),15,C.gold)
local function scrolling(parent,name,pos,size)
 local o=Instance.new("ScrollingFrame"); o.Name=name; o.Position=pos; o.Size=size; o.BackgroundTransparency=1; o.BorderSizePixel=0; o.ScrollBarThickness=5; o.ScrollBarImageColor3=C.edge; o.CanvasSize=UDim2.fromOffset(0,0); o.AutomaticCanvasSize=Enum.AutomaticSize.Y; o.ScrollingDirection=Enum.ScrollingDirection.Y; o.Parent=parent
 local l=Instance.new("UIListLayout"); l.Padding=UDim.new(0,4); l.SortOrder=Enum.SortOrder.LayoutOrder; l.Parent=o
 return o
end
local materials=scrolling(left,"OwnedItems",UDim2.fromOffset(7,31),UDim2.new(1,-14,1,-38))
local results=scrolling(right,"RecipeResults",UDim2.fromOffset(7,32),UDim2.new(1,-14,.54,-34))
local detail=frame(right,"RecipeDetail",UDim2.new(0,7,.54,2),UDim2.new(1,-14,.46,-9),C.base)
local detailHead=label(detail,Lang.text("Selecione uma receita"),UDim2.fromOffset(9,3),UDim2.new(1,-18,0,22),14,C.gold)
local station=label(detail,"",UDim2.fromOffset(9,26),UDim2.new(1,-18,0,17),11,C.muted)
local ingredients=scrolling(detail,"Ingredients",UDim2.fromOffset(7,45),UDim2.new(1,-14,1,-51))
local slots,totals={},{}
local chosen,selectedRecipe
local materialButtons,resultButtons={},{}
local function clear(list)
 for _,c in ipairs(list:GetChildren()) do if not c:IsA("UIListLayout") then c:Destroy() end end
 list.CanvasPosition=Vector2.zero
end
local function icon(parent,id,size)
 local v=Instance.new("ViewportFrame"); v.Size=UDim2.fromOffset(size,size); v.Position=UDim2.fromOffset(3,2); v.BackgroundTransparency=1; v.Ambient=Color3.fromRGB(200,204,191); v.LightColor=Color3.fromRGB(250,240,216); v.Active=false; v.Parent=parent
 local d=Items.Definitions[id]; if not d then return end
 local ok,m=pcall(Models.make,d.model,true)
 if not ok or not m then return end
 m:PivotTo(CFrame.Angles(math.rad(-8),math.rad(25),math.rad(-18))); m.Parent=v
 local cf,bounds=m:GetBoundingBox()
 local cam=Instance.new("Camera"); cam.FieldOfView=35; cam.CFrame=CFrame.lookAt(cf.Position+Vector3.new(0,0,math.max(bounds.X,bounds.Y,bounds.Z)*2.35+.3),cf.Position); cam.Parent=v; v.CurrentCamera=cam
end
local stationNames={pot="Panela",hand="À mão",bench="Bancada",anvil="Bigorna",loom="Tear",furnace="Fornalha",campfire="Fogueira"}
local function itemName(id) return Lang.text(Items.Definitions[id].name) end
local function showDetails(recipe)
 selectedRecipe=recipe
 clear(ingredients)
 for r,b in pairs(resultButtons) do b.BackgroundColor3=if r==recipe.id then UI.moss else C.base end
 detailHead.TextColor3=Items.color(recipe.output)
 detailHead.Text=itemName(recipe.output).."  ×"..(recipe.count or 1)
 station.Text=Lang.text("Estação necessária")..": "..Lang.text(stationNames[recipe.station] or recipe.station)
 local keys={}
 for id in pairs(recipe.cost) do keys[#keys+1]=id end
 table.sort(keys,function(a,b) return itemName(a)<itemName(b) end)
 for i,id in ipairs(keys) do
  local need=recipe.cost[id]; local fuel=id=="coal" or id=="charcoal"; local have=if fuel then (totals.coal or 0)+(totals.charcoal or 0) else (totals[id] or 0)
  local row=frame(ingredients,"Ingredient",UDim2.fromOffset(0,0),UDim2.new(1,-7,0,26),C.panel); row.LayoutOrder=i
  icon(row,id,22)
  label(row,if fuel then Lang.text("Carvão ou carvão vegetal") else itemName(id),UDim2.fromOffset(30,0),UDim2.new(1,-104,1,0),12,Items.color(id))
  local q=label(row,tostring(have).." / "..tostring(need),UDim2.new(1,-70,0,0),UDim2.fromOffset(62,26),12,if have>=need then C.green else Color3.fromRGB(237,154,130)); q.TextXAlignment=Enum.TextXAlignment.Right
 end
 if recipe.fuel then
  local row=label(ingredients,Lang.text("Combustível")..": "..itemName("wood").." / "..itemName("coal").." / "..itemName("charcoal"),UDim2.fromOffset(0,0),UDim2.new(1,-7,0,26),11,C.muted); row.LayoutOrder=100
 end
end
local function choose(id)
 chosen=id; selectedRecipe=nil; resultButtons={}
 for key,b in pairs(materialButtons) do b.BackgroundColor3=if key==id then UI.moss else C.base end
 clear(results); clear(ingredients)
 heading.TextColor3=Items.color(id)
 heading.Text=itemName(id).."  ·  "..Lang.text("Receitas")
 detailHead.TextColor3=C.text; detailHead.Text=Lang.text("Selecione uma receita"); station.Text=""
 local list=Rules.forMaterial(unlockedRecipes(),Items,id)
 if #list==0 then
  local empty=label(results,Lang.text("Nenhuma receita usa este item."),UDim2.fromOffset(0,0),UDim2.new(1,-8,0,50),13,C.muted); empty.TextWrapped=true; return
 end
 for i,r in ipairs(list) do
  local row=button(results,"",UDim2.fromOffset(0,0),UDim2.new(1,-7,0,42)); row.LayoutOrder=i; row.BackgroundColor3=C.base
  icon(row,r.output,36)
  label(row,itemName(r.output).."  ×"..(r.count or 1),UDim2.fromOffset(44,2),UDim2.new(1,-50,0,22),13,Items.color(r.output))
  label(row,Lang.text(stationNames[r.station] or r.station),UDim2.fromOffset(44,23),UDim2.new(1,-50,0,16),11,C.muted)
  resultButtons[r.id]=row; row.Activated:Connect(function() SFX.play("select"); showDetails(r) end)
 end
 showDetails(list[1])
end
local function redraw()
 totals=Rules.materials(slots,Items)
 local previous=chosen; local previousRecipe=selectedRecipe and selectedRecipe.id
 clear(materials); clear(results); clear(ingredients); materialButtons={}; resultButtons={}; chosen=nil; selectedRecipe=nil
 heading.Text=Lang.text("Selecione um material"); detailHead.TextColor3=C.text; detailHead.Text=Lang.text("Selecione uma receita"); station.Text=""
 local keys={}
 for id in pairs(totals) do keys[#keys+1]=id end
 table.sort(keys,function(a,b) return itemName(a)<itemName(b) end)
 for i,id in ipairs(keys) do
  local row=button(materials,"",UDim2.fromOffset(0,0),UDim2.new(1,-7,0,42)); row.LayoutOrder=i; row.BackgroundColor3=C.base
  icon(row,id,36)
  label(row,itemName(id),UDim2.fromOffset(44,2),UDim2.new(1,-50,0,22),12,Items.color(id))
  label(row,"×"..totals[id],UDim2.fromOffset(44,23),UDim2.new(1,-50,0,16),11,C.muted)
  materialButtons[id]=row; row.Activated:Connect(function() SFX.play("select"); choose(id) end)
 end
 if previous and totals[previous] then
  choose(previous)
  if previousRecipe then for _,r in ipairs(Rules.forMaterial(unlockedRecipes(),Items,previous)) do if r.id==previousRecipe then showDetails(r); break end end end
 end
end
local function allowed()
 return workspace:GetAttribute("WorldReady") and player:GetAttribute("WildsSpawnReady") and not player:GetAttribute("WildsTransition") and not player:GetAttribute("WildsMenuOpen") and not player:GetAttribute("WildsMapOpen") and not player:GetAttribute("WildsAchievementsOpen") and not player:GetAttribute("WildsTerminalOpen")
end
local function shut()
 if not gui.Enabled then return end
 gui.Enabled=false; player:SetAttribute("WildsRecipeGuideOpen",false); player:SetAttribute("WildsInventoryOpen",false); SFX.play("bagClose")
 clear(materials); clear(results); clear(ingredients); materialButtons={}; resultButtons={}; chosen=nil; selectedRecipe=nil
end
close.Activated:Connect(shut)
UIS.InputBegan:Connect(function(input,processed)
 if gui.Enabled and not UIS:GetFocusedTextBox() and (input.KeyCode==Enum.KeyCode.Escape or input.KeyCode==Enum.KeyCode.E) then shut() end
end)
for _,name in ipairs({"WildsSpawnReady","WildsTransition","WildsMenuOpen","WildsMapOpen","WildsAchievementsOpen","WildsTerminalOpen"}) do player:GetAttributeChangedSignal(name):Connect(function() if gui.Enabled and not allowed() then shut() end end) end
workspace:GetAttributeChangedSignal("WorldReady"):Connect(function() if not allowed() then shut() end end)
player.CharacterRemoving:Connect(shut)
remote.OnClientEvent:Connect(function(kind,a)
 if kind=="recipeGuide" and type(a)=="table" and allowed() and not player:GetAttribute("WildsInventoryOpen") then
  slots=a; player:SetAttribute("WildsRecipeGuideOpen",true); player:SetAttribute("WildsInventoryOpen",true); gui.Enabled=true; SFX.play("bagOpen"); redraw()
 elseif kind=="state" and gui.Enabled and type(a)=="table" then
  local nextTotals=Rules.materials(a,Items); local changed=false
  for id,n in pairs(nextTotals) do if totals[id]~=n then changed=true; break end end
  if not changed then for id in pairs(totals) do if nextTotals[id]==nil then changed=true; break end end end
  slots=a; if changed then redraw() end
 end
end)
