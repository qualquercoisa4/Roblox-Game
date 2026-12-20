local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local UIS=game:GetService("UserInputService")
local player=Players.LocalPlayer
local remote=RS:WaitForChild("WeaponsLabEvent")
local Items=require(RS:WaitForChild("Items"))
local gui=Instance.new("ScreenGui"); gui.Name="WeaponsLab"; gui.ResetOnSpawn=false; gui.DisplayOrder=35; gui.Parent=player:WaitForChild("PlayerGui")
local function round(o,r) local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r or 8); c.Parent=o end
local function btn(parent,txt)
 local x=Instance.new("TextButton"); x.Text=txt; x.Font=Enum.Font.GothamMedium; x.TextSize=14; x.TextColor3=Color3.fromRGB(240,245,236); x.BackgroundColor3=Color3.fromRGB(48,66,56); x.AutoButtonColor=true; x.BorderSizePixel=0; x.Size=UDim2.new(1,0,0,36); x.Parent=parent; round(x); return x
end
local toggle=btn(gui,"LAB"); toggle.Size=UDim2.fromOffset(76,40); toggle.Position=UDim2.new(1,-88,0,12)
local panel=Instance.new("Frame"); panel.AnchorPoint=Vector2.new(1,0); panel.Position=UDim2.new(1,-12,0,60); panel.Size=UDim2.new(.9,0,.72,0); panel.BackgroundColor3=Color3.fromRGB(24,34,29); panel.BorderSizePixel=0; panel.Visible=false; panel.Parent=gui; round(panel,12)
local cap=Instance.new("UISizeConstraint"); cap.MaxSize=Vector2.new(350,530); cap.Parent=panel
local title=Instance.new("TextLabel"); title.Size=UDim2.new(1,-20,0,42); title.Position=UDim2.fromOffset(10,0); title.BackgroundTransparency=1; title.Text="WEAPONS LAB"; title.Font=Enum.Font.GothamBold; title.TextSize=20; title.TextColor3=Color3.fromRGB(239,244,231); title.TextXAlignment=Enum.TextXAlignment.Left; title.Parent=panel
local tabs=Instance.new("Frame"); tabs.BackgroundTransparency=1; tabs.Position=UDim2.fromOffset(10,46); tabs.Size=UDim2.new(1,-20,0,34); tabs.Parent=panel
local tabsLayout=Instance.new("UIListLayout"); tabsLayout.FillDirection=Enum.FillDirection.Horizontal; tabsLayout.Padding=UDim.new(0,4); tabsLayout.Parent=tabs
local search=Instance.new("TextBox"); search.Position=UDim2.fromOffset(10,86); search.Size=UDim2.new(1,-20,0,34); search.PlaceholderText="Pesquisar..."; search.Text=""; search.ClearTextOnFocus=false; search.Font=Enum.Font.Gotham; search.TextSize=14; search.TextColor3=Color3.new(1,1,1); search.BackgroundColor3=Color3.fromRGB(39,48,42); search.Parent=panel; round(search)
local scroll=Instance.new("ScrollingFrame"); scroll.Position=UDim2.fromOffset(10,128); scroll.Size=UDim2.new(1,-20,1,-170); scroll.BackgroundTransparency=1; scroll.BorderSizePixel=0; scroll.ScrollBarThickness=5; scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y; scroll.CanvasSize=UDim2.new(); scroll.Parent=panel
local list=Instance.new("UIListLayout"); list.Padding=UDim.new(0,5); list.Parent=scroll
local status=Instance.new("TextLabel"); status.Position=UDim2.new(0,10,1,-38); status.Size=UDim2.new(1,-20,0,32); status.BackgroundTransparency=1; status.TextColor3=Color3.fromRGB(180,210,168); status.TextSize=12; status.Font=Enum.Font.Gotham; status.TextWrapped=true; status.Text="Selecione uma opção."; status.Parent=panel
local groups={Armas={},Armaduras={},Mobs={{"Slime","slime"},{"Slime da caverna","cave_slime"},{"Esqueleto","skeleton"},{"Esqueleto congelado","frozen_skeleton"},{"Lebre","hare"},{"Pinguim","penguin"},{"Javali","boar"},{"Abelhas selvagens","bee"},{"Planta carnívora","carnivore"}},Bosses={{"Forest King","forest_king"},{"Slime Abissal (mini-boss)","abyss_slime"}},Ajustes={{"Limpar criaturas","clear"},{"Restaurar vida e munição","heal"},{"Alternar invulnerabilidade","immortal"},{"Visitar ruínas de arenito","desert"},{"Receber pulseira de bronze","bracelet"},{"Voltar ao centro","home"}}}
for id,d in pairs(Items.Definitions) do if d.kind=="weapon" or d.kind=="tool" or d.kind=="ammo" then table.insert(groups.Armas,{d.name,id}) end end
table.sort(groups.Armas,function(a,b) return a[1]<b[1] end)
for _,key in ipairs(Items.ArmorOrder) do local set=Items.ArmorSets[key]; table.insert(groups.Armaduras,{set.name.." (3/3)",key}) end
table.insert(groups.Armaduras,{"Remover armadura","none"})
local current="Armas"; local tabButtons={}
local function render()
 for _,child in ipairs(scroll:GetChildren()) do if child:IsA("TextButton") then child:Destroy() end end
 for name,x in pairs(tabButtons) do x.BackgroundColor3=if name==current then Color3.fromRGB(79,111,75) else Color3.fromRGB(48,66,56) end
 local term=string.lower(search.Text)
 for _,entry in ipairs(groups[current]) do
  if term~="" and not string.find(string.lower(entry[1]),term,1,true) then continue end
  local x=btn(scroll,entry[1]); x.Size=UDim2.new(1,-6,0,38)
  x.Activated:Connect(function()
   if current=="Armas" then remote:FireServer("weapon",entry[2]) elseif current=="Armaduras" then remote:FireServer("armor",entry[2]) elseif current=="Ajustes" then remote:FireServer(entry[2]) else remote:FireServer("spawn",entry[2]) end
  end)
 end
 scroll.CanvasPosition=Vector2.zero
end
for _,name in ipairs({"Armas","Armaduras","Mobs","Bosses","Ajustes"}) do local x=btn(tabs,name); x.Size=UDim2.new(.2,-4,1,0); x.TextSize=11; tabButtons[name]=x; x.Activated:Connect(function() current=name; search.Text=""; render() end) end
local function show()
 panel.Visible=not panel.Visible; player:SetAttribute("WildsLabOpen",panel.Visible)
end
toggle.Activated:Connect(show)
UIS.InputBegan:Connect(function(input,processed) if not processed and input.KeyCode==Enum.KeyCode.F6 then show() end end)
search:GetPropertyChangedSignal("Text"):Connect(render)
remote.OnClientEvent:Connect(function(msg) status.Text=tostring(msg) end)
render()

-- The lab has no persisted world cartography; show the preview treasure X only
-- for the player who used a map, using a client-only noninteractive marker.
local marker
local function treasureMarker()
 local at=player:GetAttribute("LabTreasurePosition")
 if typeof(at)~="Vector3" then if marker then marker:Destroy(); marker=nil end; return end
 if marker then return end
 marker=Instance.new("Part"); marker.Name="LabTreasureX"; marker.Size=Vector3.one; marker.Anchored=true; marker.Transparency=1; marker.CanCollide=false; marker.CanTouch=false; marker.CanQuery=false; marker.Position=at+Vector3.new(0,5,0); marker.Parent=workspace
 local b=Instance.new("BillboardGui"); b.Size=UDim2.fromOffset(48,48); b.AlwaysOnTop=true; b.MaxDistance=220; b.Parent=marker
 local x=Instance.new("TextLabel"); x.Size=UDim2.fromScale(1,1); x.BackgroundTransparency=1; x.Text="X"; x.TextColor3=Color3.fromRGB(225,53,42); x.TextStrokeTransparency=.1; x.Font=Enum.Font.GothamBlack; x.TextScaled=true; x.Parent=b
end
player:GetAttributeChangedSignal("LabTreasurePosition"):Connect(treasureMarker); treasureMarker()
