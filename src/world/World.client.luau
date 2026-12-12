local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local event=RS:WaitForChild("WorldEvent")
local gui=Instance.new("ScreenGui")
gui.Name="WorldHUD"; gui.ResetOnSpawn=false; gui.Parent=player:WaitForChild("PlayerGui")
local overlay=Instance.new("Frame")
overlay.Size=UDim2.fromScale(1,1); overlay.BackgroundColor3=Color3.fromRGB(23,36,28); overlay.Parent=gui
local function label(parent,txt,size,pos,font)
	local l=Instance.new("TextLabel"); l.BackgroundTransparency=1; l.TextColor3=Color3.fromRGB(248,241,219)
	l.Text=txt; l.TextSize=font; l.Font=Enum.Font.GothamBold; l.TextWrapped=true; l.Size=size; l.Position=pos; l.Parent=parent; return l
end
local loading=label(overlay,"Gerando terreno...",UDim2.fromScale(.9,.3),UDim2.fromScale(.05,.35),26)
local header=label(gui,"",UDim2.new(.52,0,0,52),UDim2.new(.24,0,0,8),18)
header.TextStrokeTransparency=.4
local healthBox=Instance.new("Frame"); healthBox.Size=UDim2.fromOffset(146,24); healthBox.Position=UDim2.fromOffset(12,52); healthBox.BackgroundColor3=Color3.fromRGB(42,29,29); healthBox.Parent=gui
local healthFill=Instance.new("Frame"); healthFill.Size=UDim2.fromScale(1,1); healthFill.BackgroundColor3=Color3.fromRGB(174,55,53); healthFill.BorderSizePixel=0; healthFill.Parent=healthBox
local healthText=label(healthBox,"50 / 50",UDim2.fromScale(1,1),UDim2.fromScale(0,0),14); healthText.ZIndex=2
local function health(c)
 local h=c:WaitForChild("Humanoid",10); if not h then return end
 local function draw() healthFill.Size=UDim2.fromScale(math.clamp(h.Health/math.max(h.MaxHealth,1),0,1),1); healthText.Text=math.ceil(h.Health).." / "..math.ceil(h.MaxHealth) end
 h.HealthChanged:Connect(draw); h:GetPropertyChangedSignal("MaxHealth"):Connect(draw); draw()
end
player.CharacterAdded:Connect(health); if player.Character then task.spawn(health,player.Character) end
local UIS=game:GetService("UserInputService")
local GuiService=game:GetService("GuiService")
local Language=require(RS:WaitForChild("Language"))
local Teleport=game:GetService("TeleportService")
local menuOpen,settingsOpen,waiting=false,false,false
local showTitle=true
pcall(function() if Teleport:GetTeleportSetting("WildsShowTitle")==false then showTitle=false end end)
gui.DisplayOrder=24
local function round(o,r)
 local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r); c.Parent=o
end
local function button(parent,txt,size,pos,color)
 local b=Instance.new("TextButton"); b.Size=size; b.Position=pos
 b.Text=txt; b.TextColor3=Color3.fromRGB(245,234,211); b.TextSize=15; b.Font=Enum.Font.GothamBold
 b.BackgroundColor3=color or Color3.fromRGB(65,65,48); b.TextWrapped=true; b.Parent=parent
 round(b,7); return b
end
local pause=button(gui,"Ⅱ",UDim2.fromOffset(42,38),UDim2.new(1,-55,0,13),Color3.fromRGB(40,48,37))
pause.TextSize=23; pause.ZIndex=12
local shade=Instance.new("Frame"); shade.Name="PauseOverlay"; shade.Size=UDim2.fromScale(1,1); shade.BackgroundColor3=Color3.fromRGB(10,13,11)
shade.BackgroundTransparency=.3; shade.Active=true; shade.Visible=false; shade.ZIndex=20; shade.Parent=gui
local panel=Instance.new("Frame"); panel.AnchorPoint=Vector2.new(.5,.5); panel.Position=UDim2.fromScale(.5,.5)
panel.Size=UDim2.fromScale(.78,.88); panel.BackgroundColor3=Color3.fromRGB(36,35,29); panel.ZIndex=21; panel.Parent=shade; round(panel,10)
local limit=Instance.new("UISizeConstraint"); limit.MaxSize=Vector2.new(390,354); limit.Parent=panel
local outline=Instance.new("UIStroke"); outline.Color=Color3.fromRGB(135,119,82); outline.Thickness=1.7; outline.Parent=panel
local heading=label(panel,"Pausa",UDim2.new(1,-22,.15,0),UDim2.fromOffset(11,3),25); heading.ZIndex=22
local sub=label(panel,"O mundo continua ativo enquanto este menu está aberto.",UDim2.new(1,-24,.12,0),UDim2.new(0,12,.14,0),11); sub.ZIndex=22
local actions=Instance.new("Frame"); actions.Size=UDim2.new(1,-28,.63,0); actions.Position=UDim2.new(0,14,.27,0); actions.BackgroundTransparency=1; actions.ZIndex=22; actions.Parent=panel
local resume=button(actions,"Continuar",UDim2.new(1,0,.22,0),UDim2.fromScale(0,0),Color3.fromRGB(80,105,62))
local saveButton=button(actions,"Salvar",UDim2.new(1,0,.22,0),UDim2.fromScale(0,.25))
local settingsButton=button(actions,"Configurações",UDim2.new(1,0,.22,0),UDim2.fromScale(0,.5))
local exitButton=button(actions,"Salvar e sair",UDim2.new(1,0,.22,0),UDim2.fromScale(0,.75),Color3.fromRGB(106,65,47))
for _,v in ipairs({resume,saveButton,settingsButton,exitButton}) do v.ZIndex=23 end
local settings=Instance.new("Frame"); settings.Size=actions.Size; settings.Position=actions.Position; settings.BackgroundTransparency=1; settings.Visible=false; settings.ZIndex=22; settings.Parent=panel
local languageLabel=label(settings,"Idioma",UDim2.new(.34,0,.25,0),UDim2.fromScale(0,0),14); languageLabel.ZIndex=23
local languageButton=button(settings,"",UDim2.new(.66,0,.25,0),UDim2.fromScale(.34,0)); languageButton.ZIndex=23
local titleLabel=label(settings,"Mostrar nome do mundo",UDim2.new(.64,0,.25,0),UDim2.fromScale(0,.34),13); titleLabel.ZIndex=23
local titleButton=button(settings,"Sim",UDim2.new(.34,0,.25,0),UDim2.fromScale(.66,.34)); titleButton.ZIndex=23
local backSettings=button(settings,"Voltar",UDim2.new(1,0,.24,0),UDim2.fromScale(0,.72)); backSettings.ZIndex=23
local menuStatus=label(panel,"",UDim2.new(1,-24,.1,0),UDim2.new(0,12,.90,0),11); menuStatus.ZIndex=22
local controls
task.spawn(function()
 local ok,result=pcall(function() return require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls() end)
 if ok then controls=result; if menuOpen or player:GetAttribute("WildsAchievementsOpen") or player:GetAttribute("WildsInventoryOpen") then controls:Disable() end end
end)
local function updateSettings()
 local labels={auto="Automático",pt="Português",en="English",es="Español"}
 languageButton.Text=labels[Language.choice()] or "Automático"
 titleButton.Text=if showTitle then "Sim" else "Não"
end
local function setMenu(value)
 if player:GetAttribute("WildsAchievementsOpen") or player:GetAttribute("WildsInventoryOpen") then return end
 if waiting and not value then return end
 menuOpen=value; shade.Visible=value; settingsOpen=false
 actions.Visible=true; settings.Visible=false; heading.Text="Pausa"
 player:SetAttribute("WildsMenuOpen",value)
 if controls then if value then controls:Disable() else controls:Enable() end end
end
player:GetAttributeChangedSignal("WildsAchievementsOpen"):Connect(function()
 if controls then if menuOpen or player:GetAttribute("WildsAchievementsOpen") or player:GetAttribute("WildsInventoryOpen") then controls:Disable() else controls:Enable() end end
end)
pause.Activated:Connect(function() setMenu(not menuOpen) end)
resume.Activated:Connect(function() setMenu(false) end)
settingsButton.Activated:Connect(function()
 if waiting then return end
 settingsOpen=true; heading.Text="Configurações"; actions.Visible=false; settings.Visible=true; updateSettings()
end)
backSettings.Activated:Connect(function() settingsOpen=false; heading.Text="Pausa"; actions.Visible=true; settings.Visible=false end)
languageButton.Activated:Connect(function()
 local order={"auto","pt","en","es"}; local i=table.find(order,Language.choice()) or 1
 Language.set(order[i%#order+1]); updateSettings()
end)
titleButton.Activated:Connect(function()
 showTitle=not showTitle; pcall(function() Teleport:SetTeleportSetting("WildsShowTitle",showTitle) end)
 header.Visible=showTitle and workspace:GetAttribute("WorldReady")==true; updateSettings()
end)
local serialRequest=0
local function saveAction(exit)
 if waiting then return end
 if not exit and not workspace:GetAttribute("WorldReady") then return end
 waiting=true; serialRequest+=1; local id=serialRequest
 menuStatus.Text=if exit then "Salvando e saindo..." else "Salvando..."
 event:FireServer(if exit then "return" else "save")
 task.delay(25,function() if waiting and id==serialRequest then waiting=false; menuStatus.Text="Tente novamente." end end)
end
saveButton.Activated:Connect(function() saveAction(false) end)
exitButton.Activated:Connect(function() saveAction(true) end)
GuiService.MenuOpened:Connect(function()
 if workspace:GetAttribute("WorldReady")==true and not waiting then event:FireServer("nativeSave") end
end)
UIS.InputBegan:Connect(function(input,processed)
 if processed or UIS:GetFocusedTextBox() then return end
 if input.KeyCode==Enum.KeyCode.P then setMenu(not menuOpen) end
end)
local notice=label(gui,"",UDim2.new(.65,0,0,30),UDim2.new(.175,0,0,64),13)
notice.TextStrokeTransparency=.35
local saveStatus=label(gui,"",UDim2.fromOffset(160,25),UDim2.new(.5,-80,0,52),12)
saveStatus.TextStrokeTransparency=.35
local serial=0
event.OnClientEvent:Connect(function(msg)
	waiting=false; menuStatus.Text=tostring(msg)
	notice.Text=tostring(msg); serial+=1
	local id=serial
	task.delay(4,function() if serial==id then notice.Text="" end end)
end)
local names={Small="Pequeno",Medium="Médio",Large="Grande"}
local function refresh()
	local n=workspace:GetAttribute("WorldName") or "Blank Wilds"
	local s=names[workspace:GetAttribute("WorldSize")] or ""
	header.Text=n.."\n"..(if player:GetAttribute("WildsLayer")=="cave" then "Cavernas" else s)
	loading.Text=n.."\n"..(workspace:GetAttribute("GenerationStatus") or "Gerando terreno...")
	local err=workspace:GetAttribute("GenerationError")
	if err then loading.Text ..= "\n\n"..err; loading.TextSize=15 else loading.TextSize=26 end
	overlay.Visible=not workspace:GetAttribute("WorldReady")
	local blocked=player:GetAttribute("WildsAchievementsOpen") or player:GetAttribute("WildsInventoryOpen")
 header.Visible=showTitle and not overlay.Visible and not blocked and not menuOpen
 healthBox.Visible=not overlay.Visible and not menuOpen and not blocked
 pause.Visible=not overlay.Visible and not blocked
 notice.Visible=not blocked and not menuOpen
 saveStatus.Text=workspace:GetAttribute("SaveStatus") or ""; saveStatus.Visible=not overlay.Visible and not menuOpen and not blocked and saveStatus.Text~="Salvo"
end
for _,a in ipairs({"WorldName","WorldSize","WorldReady","GenerationStatus","GenerationError","GenerationProgress","SaveStatus"}) do workspace:GetAttributeChangedSignal(a):Connect(refresh) end
player:GetAttributeChangedSignal("WildsAchievementsOpen"):Connect(refresh)
player:GetAttributeChangedSignal("WildsInventoryOpen"):Connect(function()
 if controls then if menuOpen or player:GetAttribute("WildsInventoryOpen") or player:GetAttribute("WildsAchievementsOpen") then controls:Disable() else controls:Enable() end end
 refresh()
end)
player:GetAttributeChangedSignal("WildsMenuOpen"):Connect(refresh)
refresh()

local Lighting=game:GetService("Lighting")
local normal={Ambient=Lighting.Ambient,OutdoorAmbient=Lighting.OutdoorAmbient,Brightness=Lighting.Brightness,ExposureCompensation=Lighting.ExposureCompensation}
local veil=Instance.new("Frame"); veil.Name="PassageVeil"; veil.Size=UDim2.fromScale(1,1); veil.BackgroundColor3=Color3.fromRGB(10,12,13); veil.BackgroundTransparency=0; veil.ZIndex=10; veil.Visible=false; veil.Parent=gui
local travelLabel=label(veil,"Entrando na passagem...",UDim2.fromScale(.9,.25),UDim2.fromScale(.05,.38),22); travelLabel.ZIndex=11
local lamp
local function caveLight()
 local below=player:GetAttribute("WildsLayer")=="cave"
 if below then
  Lighting.Ambient=Color3.fromRGB(28,30,34); Lighting.OutdoorAmbient=Color3.fromRGB(19,23,27)
  Lighting.Brightness=.75; Lighting.ExposureCompensation=-.35
 else
  for k,v in pairs(normal) do Lighting[k]=v end
 end
 if lamp then lamp:Destroy(); lamp=nil end
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 if below and root then
  lamp=Instance.new("PointLight"); lamp.Name="CaveVision"; lamp.Color=Color3.fromRGB(187,199,205); lamp.Brightness=1.25; lamp.Range=40; lamp.Shadows=false; lamp.Parent=root
 end
 refresh()
end
player:GetAttributeChangedSignal("WildsLayer"):Connect(caveLight)
player:GetAttributeChangedSignal("WildsTransition"):Connect(function() veil.Visible=player:GetAttribute("WildsTransition")==true end)
player.CharacterAdded:Connect(function(c) task.spawn(function() c:WaitForChild("HumanoidRootPart",10); caveLight() end) end)
caveLight()

Language.bind(gui)
-- The main world name is preserved; only its second-line label is localized.
