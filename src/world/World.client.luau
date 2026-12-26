local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local UI=require(RS:WaitForChild("WildsUI"))
local Art=require(RS:WaitForChild("ShortcutArt"))
local GuiService=game:GetService("GuiService")
local Motion=require(RS:WaitForChild("InterfaceMotion"))
local player=Players.LocalPlayer
local event=RS:WaitForChild("WorldEvent")
local gui=Instance.new("ScreenGui")
gui.Name="WorldHUD"; gui.ResetOnSpawn=false; gui.Parent=player:WaitForChild("PlayerGui")
local overlay=Instance.new("Frame")
overlay.Size=UDim2.fromScale(1,1); overlay.BackgroundColor3=UI.ink; overlay.Parent=gui
local function label(parent,txt,size,pos,font)
	local l=Instance.new("TextLabel"); l.BackgroundTransparency=1; l.TextColor3=UI.cream
	l.Text=txt; l.TextSize=font; l.Font=UI.action; l.TextWrapped=true; l.Size=size; l.Position=pos; l.Parent=parent; return l
end
local loading=label(overlay,"Gerando terreno...",UDim2.fromScale(.9,.3),UDim2.fromScale(.05,.35),26)
local header=label(gui,"",UDim2.new(.52,0,0,52),UDim2.new(.24,0,0,8),18)
header.TextStrokeTransparency=.4
local healthBox=Instance.new("Frame"); healthBox.Size=UDim2.fromOffset(146,24); healthBox.Position=UDim2.fromOffset(12,52); healthBox.BackgroundColor3=Color3.fromRGB(42,29,29); healthBox.Parent=gui
local healthFill=Instance.new("Frame"); healthFill.Size=UDim2.fromScale(1,1); healthFill.BackgroundColor3=Color3.fromRGB(162,65,49); healthFill.BorderSizePixel=0; healthFill.Parent=healthBox
local healthText=label(healthBox,"50 / 50",UDim2.fromScale(1,1),UDim2.fromScale(0,0),14); healthText.ZIndex=2; healthText.AutoLocalize=false
local hungerBox=Instance.new("Frame"); hungerBox.Size=healthBox.Size; hungerBox.Position=UDim2.fromOffset(12,80); hungerBox.BackgroundColor3=Color3.fromRGB(53,38,23); hungerBox.Parent=gui
local hungerFill=Instance.new("Frame"); hungerFill.BorderSizePixel=0; hungerFill.BackgroundColor3=Color3.fromRGB(173,118,51); hungerFill.Parent=hungerBox
local hungerText=label(hungerBox,"20 / 20",UDim2.fromScale(1,1),UDim2.fromScale(0,0),14); hungerText.ZIndex=2; hungerText.AutoLocalize=false
local manaBox=Instance.new("Frame"); manaBox.Size=healthBox.Size; manaBox.Position=UDim2.fromOffset(12,108); manaBox.BackgroundColor3=Color3.fromRGB(24,38,65); manaBox.Visible=false; manaBox.Parent=gui
local manaFill=Instance.new("Frame"); manaFill.BorderSizePixel=0; manaFill.BackgroundColor3=Color3.fromRGB(68,126,155); manaFill.Parent=manaBox
local manaText=label(manaBox,"50 / 50",UDim2.fromScale(1,1),UDim2.fromScale(0,0),14); manaText.ZIndex=2

for _,spec in ipairs({{healthBox,healthText,"heart"},{hungerBox,hungerText,"food"},{manaBox,manaText,"mana"}}) do
 local box,text=spec[1],spec[2]
 box.BorderSizePixel=0
 text.Position=UDim2.fromOffset(18,0); text.Size=UDim2.new(1,-20,1,0)
 UI.vitalIcon(box,spec[3])
 local outline=Instance.new("UIStroke"); outline.Color=UI.ink; outline.Thickness=2; outline.Parent=box
 text.TextStrokeColor3=UI.ink; text.TextStrokeTransparency=.28
 for i=1,9 do UI.rule(box,UDim2.new(i/10,0,1,-4),UDim2.fromOffset(1,4),UI.ink,3) end
end

-- The numbers update immediately. A light strip marks the amount just lost
-- or gained. Reuse the same strip and let small passive ticks pass quietly.
local function meter(fill,text,loss,gain)
 local strip=Instance.new("Frame")
 strip.Name="Change"; strip.BackgroundColor3=loss; strip.BorderSizePixel=0
 strip.Size=UDim2.fromScale(0,1); strip.ZIndex=1; strip.Parent=fill.Parent
 fill.ZIndex=2; text.ZIndex=3; text.TextStrokeTransparency=.63
 UI.rule(fill,UDim2.new(0,0,1,-2),UDim2.new(1,0,0,2),UI.ink,2).BackgroundTransparency=.55
 local last,animation
 return function(fraction,reset)
  if last==fraction and not reset then return end
  local delta=fraction-(last or fraction)
  last=fraction
  local size=UDim2.fromScale(fraction,1)
  if animation then animation:Cancel(); animation=nil end
  if reset or math.abs(delta)<.015 or not fill.Parent.Visible or GuiService.ReducedMotionEnabled then
   fill.Size=size; strip.Size=size
  elseif delta<0 then
   strip.BackgroundColor3=loss
   fill.Size=size
   animation=Motion.tween(strip,.53,{Size=size})
  else
   strip.BackgroundColor3=gain
   strip.Size=size
   animation=Motion.tween(fill,.32,{Size=size})
  end
 end
end
local healthMeter=meter(healthFill,healthText,Color3.fromRGB(255,177,111),Color3.fromRGB(147,206,117))
local hungerMeter=meter(hungerFill,hungerText,Color3.fromRGB(224,130,61),Color3.fromRGB(246,215,117))
local manaMeter=meter(manaFill,manaText,Color3.fromRGB(139,216,248),Color3.fromRGB(146,224,228))
local function drawMana()
 local maximum=player:GetAttribute("MaxMana") or 50
 local n=player:GetAttribute("WildsMana") or 50
 manaMeter(math.clamp(n/maximum,0,1)); manaText.Text=string.format("%.0f / %d",n,maximum)
 manaBox.Visible=healthBox.Visible and player:GetAttribute("WildsManaUnlocked")==true
end
player:GetAttributeChangedSignal("MaxMana"):Connect(drawMana); player:GetAttributeChangedSignal("WildsMana"):Connect(drawMana); player:GetAttributeChangedSignal("WildsManaUnlocked"):Connect(drawMana); drawMana()
local poisonText=label(gui,"Envenenado",UDim2.fromOffset(146,18),UDim2.fromOffset(12,136),12); poisonText.TextColor3=Color3.fromRGB(155,232,96); poisonText.Visible=false
poisonText:GetPropertyChangedSignal("Visible"):Connect(function()
 if not poisonText.Visible then return end
 poisonText.TextColor3=Color3.fromRGB(232,255,172)
 Motion.tween(poisonText,.7,{TextColor3=Color3.fromRGB(155,232,96)})
end)
local function drawHunger()
 local maximum=player:GetAttribute("MaxHunger") or 20
 local h=player:GetAttribute("WildsHunger") or 20
 hungerMeter(math.clamp(h/maximum,0,1))
 hungerFill.BackgroundColor3=if (player:GetAttribute("WildsAttackFactor") or 1)<1 then Color3.fromRGB(181,77,36) else Color3.fromRGB(173,118,51)
 hungerText.Text=string.format("%.0f / %d",h,maximum)
end
player:GetAttributeChangedSignal("MaxHunger"):Connect(drawHunger); player:GetAttributeChangedSignal("WildsHunger"):Connect(drawHunger); player:GetAttributeChangedSignal("WildsAttackFactor"):Connect(drawHunger); drawHunger()
local function health(c)
 local h=c:WaitForChild("Humanoid",10); if not h then return end
 local initial=true
 local function draw()
  if player.Character~=c then return end
  healthMeter(math.clamp(h.Health/math.max(h.MaxHealth,1),0,1),initial)
  initial=false
  healthText.Text=math.ceil(h.Health).." / "..math.ceil(h.MaxHealth)
 end
 h.HealthChanged:Connect(draw); h:GetPropertyChangedSignal("MaxHealth"):Connect(draw); draw()
end
player.CharacterAdded:Connect(health); if player.Character then task.spawn(health,player.Character) end
local UIS=game:GetService("UserInputService")
local Language=require(RS:WaitForChild("Language"))
do
 local Food=require(RS:WaitForChild("FoodRules"))
 local px=UDim2.fromOffset
 local badge=Instance.new("TextButton")
 badge.Name="MealBuff"; badge.Text=""; badge.Size=px(30,28); badge.ZIndex=6
 badge.BackgroundColor3=UI.moss; badge.Visible=false; badge.BorderSizePixel=0; badge.Parent=gui
 local icon=UI.vitalIcon(badge,"food"); icon.Position=UDim2.new(.5,-7,.5,-1)
 for _,pixel in ipairs(icon:GetChildren()) do pixel.ZIndex=7 end
 local timer=Instance.new("Frame"); timer.BackgroundColor3=UI.brass; timer.BorderSizePixel=0
 timer.Position=UDim2.new(0,0,1,-3); timer.ZIndex=7; timer.Parent=badge
 local tip=Instance.new("Frame"); tip.Name="MealDetails"; tip.Size=px(232,80); tip.ZIndex=9
 tip.Position=px(39,0); tip.BackgroundColor3=UI.paper; tip.BorderSizePixel=0; tip.Visible=false; tip.Parent=badge
 local arrow=Instance.new("Frame"); arrow.Size=px(10,10); arrow.Position=px(-5,9); arrow.Rotation=45
 arrow.BackgroundColor3=UI.paper; arrow.BorderSizePixel=0; arrow.ZIndex=9; arrow.Parent=tip
 local title=label(tip,"",px(212,23),px(10,4),16)
 title.TextColor3=UI.brass; title.ZIndex=10; title.TextXAlignment=Enum.TextXAlignment.Left
 local description=label(tip,"Regeneração de vida e mana, velocidade de ataque e movimento, altura do pulo.",px(212,47),px(10,27),13)
 description.Font=UI.body; description.ZIndex=10; description.TextXAlignment=Enum.TextXAlignment.Left
 local dismissAt=0
 local function update()
  local meal=Food.meals[player:GetAttribute("Meal")]
  local left=(player:GetAttribute("MealUntil") or 0)-workspace:GetServerTimeNow()
  badge.Visible=healthBox.Visible and meal~=nil and left>0
  local bar=if manaBox.Visible then manaBox else hungerBox
  local y=bar.Position.Y.Offset+bar.Size.Y.Offset+5
  badge.Position=px(bar.Position.X.Offset,y)
  poisonText.Position=px(bar.Position.X.Offset,y+(if badge.Visible then 31 else 0))
  if not badge.Visible then tip.Visible=false; return end
  timer.Size=UDim2.new(math.clamp(left/120,0,1),0,0,3)
  badge.BackgroundColor3=if meal.percent==10 then UI.danger elseif meal.percent==6 then UI.moss else UI.tile
  tip.Visible=os.clock()<dismissAt
  if tip.Visible then
   local seconds=math.ceil(left)
   title.Text=string.format("%s  +%d%%   %d:%02d",Language.text(meal.name),meal.percent,math.floor(seconds/60),seconds%60)
  end
 end
 local closingInput
 UIS.InputBegan:Connect(function(input)
  if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
   closingInput=if tip.Visible then input else nil
   dismissAt=0; tip.Visible=false
  end
 end)
 badge.Activated:Connect(function(input)
  if closingInput==input then return end
  dismissAt=os.clock()+3; update()
  task.delay(3,update)
 end)
 task.spawn(function() while gui.Parent do update(); task.wait(.2) end end)
end
local Teleport=game:GetService("TeleportService")
local menuOpen,settingsOpen,waiting=false,false,false
local showTitle=not UIS.TouchEnabled
pcall(function() local value=Teleport:GetTeleportSetting("WildsShowTitle"); if type(value)=="boolean" then showTitle=value end end)
gui.DisplayOrder=24
local function round(o,r)
 UI.square(o)
end
local function button(parent,txt,size,pos,color)
 local b=Instance.new("TextButton"); b.Size=size; b.Position=pos
 b.Text=txt; b.TextColor3=UI.cream; b.TextSize=15; b.Font=UI.action
 b.BackgroundColor3=color or UI.tile; b.TextWrapped=true; b.BorderSizePixel=0; b.Parent=parent
 round(b,7); Motion.button(b); return b
end
local pause=button(gui,"Pausa",UDim2.fromOffset(46,44),UDim2.new(1,-57,0,10),UI.paper); Art.attach(pause,"gear","solo")
local function positionPause()
 if UIS.TouchEnabled then pause.Size=UDim2.fromOffset(38,38); pause.Position=UDim2.new(1,-(player:GetAttribute("WildsMapHUDWidth") or 100)-50,0,5) end
end
player:GetAttributeChangedSignal("WildsMapHUDWidth"):Connect(positionPause); positionPause()
pause.TextSize=23; pause.ZIndex=12
local shade=Instance.new("Frame"); shade.Name="PauseOverlay"; shade.Size=UDim2.fromScale(1,1); shade.BackgroundColor3=Color3.fromRGB(10,13,11)
shade.BackgroundTransparency=.3; shade.Active=true; shade.Visible=false; shade.ZIndex=20; shade.Parent=gui
local panel=Instance.new("Frame"); panel.AnchorPoint=Vector2.new(.5,.5); panel.Position=UDim2.fromScale(.5,.5)
panel.Size=UDim2.fromScale(.78,.88); panel.BackgroundColor3=UI.paper; panel.ZIndex=21; panel.Parent=shade; round(panel,10)
UI.rule(panel,UDim2.fromOffset(0,0),UDim2.new(1,0,0,3),UI.brass,22)
local limit=Instance.new("UISizeConstraint"); limit.MaxSize=Vector2.new(390,354); limit.Parent=panel
local outline=Instance.new("UIStroke"); outline.Color=UI.edge; outline.Thickness=1.7; outline.Parent=panel
local heading=label(panel,"Pausa",UDim2.new(1,-22,.15,0),UDim2.fromOffset(11,3),25); heading.ZIndex=22; heading.Font=UI.title; heading.TextColor3=UI.brass; heading.TextXAlignment=Enum.TextXAlignment.Left
local sub=label(panel,"O mundo continua ativo enquanto este menu está aberto.",UDim2.new(1,-24,.12,0),UDim2.new(0,12,.14,0),11); sub.ZIndex=22
local actions=Instance.new("Frame"); actions.Size=UDim2.new(1,-28,.63,0); actions.Position=UDim2.new(0,14,.27,0); actions.BackgroundTransparency=1; actions.ZIndex=22; actions.Parent=panel
local resume=button(actions,"Continuar",UDim2.new(1,0,.22,0),UDim2.fromScale(0,0),UI.moss)
local saveButton=button(actions,"Salvar",UDim2.new(1,0,.22,0),UDim2.fromScale(0,.25))
local settingsButton=button(actions,"Configurações",UDim2.new(1,0,.22,0),UDim2.fromScale(0,.5))
local exitButton=button(actions,"Salvar e sair",UDim2.new(1,0,.22,0),UDim2.fromScale(0,.75),UI.danger)
for _,v in ipairs({resume,saveButton,settingsButton,exitButton}) do v.ZIndex=23; v.TextXAlignment=Enum.TextXAlignment.Left; local p=Instance.new("UIPadding"); p.PaddingLeft=UDim.new(0,12); p.Parent=v end
local settings=Instance.new("Frame"); settings.Size=actions.Size; settings.Position=actions.Position; settings.BackgroundTransparency=1; settings.Visible=false; settings.ZIndex=22; settings.Parent=panel
local languageLabel=label(settings,"Idioma",UDim2.new(.34,0,.25,0),UDim2.fromScale(0,0),14); languageLabel.ZIndex=23
local languageButton=button(settings,"",UDim2.new(.66,0,.25,0),UDim2.fromScale(.34,0)); languageButton.ZIndex=23
local titleLabel=label(settings,"Mostrar nome do mundo",UDim2.new(.64,0,.25,0),UDim2.fromScale(0,.34),13); titleLabel.ZIndex=23
local titleButton=button(settings,"Sim",UDim2.new(.34,0,.25,0),UDim2.fromScale(.66,.34)); titleButton.ZIndex=23
local restoreFree=button(settings,"Retornar ao Modo Livre",UDim2.new(1,0,.20,0),UDim2.fromScale(0,.50)); restoreFree.ZIndex=23; restoreFree.Visible=false
local backSettings=button(settings,"Voltar",UDim2.new(1,0,.24,0),UDim2.fromScale(0,.72)); backSettings.ZIndex=23
local menuStatus=label(panel,"",UDim2.new(1,-24,.1,0),UDim2.new(0,12,.90,0),11); menuStatus.ZIndex=22
local controls
task.spawn(function()
 local ok,result=pcall(function() return require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls() end)
 if ok then controls=result; if menuOpen or player:GetAttribute("WildsAchievementsOpen") or player:GetAttribute("WildsInventoryOpen") or player:GetAttribute("WildsMapOpen") or player:GetAttribute("WildsTerminalOpen") then controls:Disable() end end
end)
local function updateSettings()
 local restore=workspace:GetAttribute("WildsFreeWorld")==true and workspace:GetAttribute("WildsWorldOwner")==player.UserId and player:GetAttribute("WildsGameMode")=="survival"
 restoreFree.Visible=restore
 for _,v in ipairs({languageLabel,languageButton,titleLabel,titleButton}) do v.Size=UDim2.new(v.Size.X.Scale,v.Size.X.Offset,if restore then .20 else .25,0) end
 titleLabel.Position=UDim2.fromScale(0,if restore then .25 else .34); titleButton.Position=UDim2.fromScale(.66,if restore then .25 else .34)
 backSettings.Size=UDim2.new(1,0,if restore then .20 else .24,0); backSettings.Position=UDim2.fromScale(0,if restore then .75 else .72)
 local labels={auto="Automático",pt="Português",en="English",es="Español"}
 languageButton.Text=labels[Language.choice()] or "Automático"
 titleButton.Text=if showTitle then "Sim" else "Não"
end
local function setMenu(value)
 if player:GetAttribute("WildsAchievementsOpen") or player:GetAttribute("WildsInventoryOpen") or player:GetAttribute("WildsMapOpen") or player:GetAttribute("WildsTerminalOpen") then return end
 if waiting and not value then return end
 menuOpen=value; shade.Visible=value; settingsOpen=false
 if value then
  shade.BackgroundTransparency=.82
  Motion.tween(shade,.18,{BackgroundTransparency=.3})
  Motion.enter(panel)
 end
 actions.Visible=true; settings.Visible=false; heading.Text="Pausa"
 player:SetAttribute("WildsMenuOpen",value)
 if controls then if value then controls:Disable() else controls:Enable() end end
end
player:GetAttributeChangedSignal("WildsAchievementsOpen"):Connect(function()
 if controls then if menuOpen or player:GetAttribute("WildsAchievementsOpen") or player:GetAttribute("WildsInventoryOpen") or player:GetAttribute("WildsMapOpen") or player:GetAttribute("WildsTerminalOpen") then controls:Disable() else controls:Enable() end end
end)
pause.Activated:Connect(function() setMenu(not menuOpen) end)
resume.Activated:Connect(function() setMenu(false) end)
settingsButton.Activated:Connect(function()
 if waiting then return end
 settingsOpen=true; heading.Text="Configurações"; actions.Visible=false; settings.Visible=true; updateSettings()
 Motion.enter(settings)
end)
restoreFree.Activated:Connect(function()
 if restoreFree.Visible and not waiting then RS:WaitForChild("FreeModeEvent"):FireServer("restoreFree") end
end)
player:GetAttributeChangedSignal("WildsGameMode"):Connect(updateSettings)
workspace:GetAttributeChangedSignal("WildsFreeWorld"):Connect(updateSettings)
workspace:GetAttributeChangedSignal("WildsWorldOwner"):Connect(updateSettings)
backSettings.Activated:Connect(function() settingsOpen=false; heading.Text="Pausa"; actions.Visible=true; settings.Visible=false; Motion.enter(actions) end)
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
local HUD=require(RS:WaitForChild("HUDLayout"))
local function mobileLayout()
 if not UIS.TouchEnabled then return end
 local size=gui.AbsoluteSize; local v=HUD.mobile(size.X,size.Y)
 for i,box in ipairs({healthBox,hungerBox,manaBox}) do
  box.Size=UDim2.fromOffset(v.barWidth,v.barHeight)
  box.Position=UDim2.fromOffset(8,v.barTop+(i-1)*(v.barHeight+v.barGap))
 end
 for _,label in ipairs({healthText,hungerText,manaText}) do label.TextSize=v.font end
 poisonText.Size=UDim2.fromOffset(v.barWidth,15); poisonText.Position=UDim2.fromOffset(8,v.barTop+3*(v.barHeight+v.barGap)); poisonText.TextSize=10
 header.Size=UDim2.new(.43,0,0,22); header.Position=UDim2.new(.285,0,0,4); header.TextSize=11; header.TextWrapped=false; header.TextTruncate=Enum.TextTruncate.AtEnd
 pause.TextSize=17; notice.TextSize=11; saveStatus.TextSize=10
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(mobileLayout); mobileLayout()
local serial=0
event.OnClientEvent:Connect(function(msg)
	waiting=false; menuStatus.Text=tostring(msg)
	notice.Text=tostring(msg); serial+=1
	local id=serial
	Motion.enter(notice)
	Motion.tween(notice,.12,{TextTransparency=0,TextStrokeTransparency=.35})
	task.delay(3.7,function()
		if serial==id and notice.Parent then Motion.tween(notice,.30,{TextTransparency=1,TextStrokeTransparency=1}) end
	end)
	task.delay(4,function() if serial==id and notice.Parent then notice.Text="" end end)
end)
local names={Small="Pequeno",Medium="Médio",Large="Grande"}
local function refresh()
	local n=workspace:GetAttribute("WorldName") or "Blank Wilds"
	local s=names[workspace:GetAttribute("WorldSize")] or ""
	header.Text=if UIS.TouchEnabled then n else n.."\n"..(if player:GetAttribute("WildsLayer")=="deep" then "Cavernas Profundas" elseif player:GetAttribute("WildsLayer")=="cave" then (if player:GetAttribute("TropicalCave") then "Cavernas Tropicais" elseif player:GetAttribute("SandstoneCave") then "Cavernas de Arenito" elseif player:GetAttribute("FrozenCave") then "Cavernas Gélidas" else "Cavernas") else s)
	loading.Text=n.."\n"..(workspace:GetAttribute("GenerationStatus") or "Gerando terreno...")
	local err=workspace:GetAttribute("GenerationError")
	if err then loading.Text ..= "\n\n"..err; loading.TextSize=15 else loading.TextSize=26 end
	overlay.Visible=false
	local blocked=player:GetAttribute("WildsAchievementsOpen") or player:GetAttribute("WildsInventoryOpen") or player:GetAttribute("WildsMapOpen") or player:GetAttribute("WildsTerminalOpen")
 header.Visible=showTitle and not player:GetAttribute("WildsKingHUD") and not overlay.Visible and not blocked and not menuOpen
 healthBox.Visible=not overlay.Visible and not menuOpen and not blocked and workspace:GetAttribute("WorldReady")==true
 hungerBox.Visible=healthBox.Visible; drawMana(); poisonText.Visible=healthBox.Visible and player.Character~=nil and (player.Character:GetAttribute("WildsPoisonUntil") or 0)>workspace:GetServerTimeNow()
 pause.Visible=not overlay.Visible and not blocked
 notice.Visible=not blocked and not menuOpen
 saveStatus.Text=workspace:GetAttribute("SaveStatus") or ""; saveStatus.Visible=not overlay.Visible and not menuOpen and not blocked and not UIS.TouchEnabled and saveStatus.Text~="Salvo" and saveStatus.Text~="Saved"
end
for _,a in ipairs({"WorldName","WorldSize","WorldReady","GenerationStatus","GenerationError","GenerationProgress","SaveStatus"}) do workspace:GetAttributeChangedSignal(a):Connect(refresh) end
player:GetAttributeChangedSignal("WildsAchievementsOpen"):Connect(refresh)
player:GetAttributeChangedSignal("WildsKingHUD"):Connect(refresh)
player:GetAttributeChangedSignal("WildsInventoryOpen"):Connect(function()
 if controls then if menuOpen or player:GetAttribute("WildsInventoryOpen") or player:GetAttribute("WildsMapOpen") or player:GetAttribute("WildsTerminalOpen") or player:GetAttribute("WildsAchievementsOpen") then controls:Disable() else controls:Enable() end end
 refresh()
end)
player:GetAttributeChangedSignal("WildsMenuOpen"):Connect(refresh)
player:GetAttributeChangedSignal("WildsTerminalOpen"):Connect(function() if controls then if player:GetAttribute("WildsTerminalOpen") or player:GetAttribute("WildsMapOpen") or player:GetAttribute("WildsInventoryOpen") or player:GetAttribute("WildsAchievementsOpen") or menuOpen then controls:Disable() else controls:Enable() end end; refresh() end)
player:GetAttributeChangedSignal("WildsMapOpen"):Connect(function()
 if controls then if menuOpen or player:GetAttribute("WildsInventoryOpen") or player:GetAttribute("WildsAchievementsOpen") or player:GetAttribute("WildsMapOpen") or player:GetAttribute("WildsTerminalOpen") then controls:Disable() else controls:Enable() end end
 refresh()
end)
refresh()

local Lighting=game:GetService("Lighting")
local Cycle=require(RS:WaitForChild("WorldCycle"))
local Visibility=require(RS:WaitForChild("VisibilityRules"))
local Run=game:GetService("RunService")
player.CameraMinZoomDistance=Visibility.CameraMin
player.CameraMaxZoomDistance=Visibility.CameraMax
-- Preserve the separate catacomb lighting. Cave navigation relies on equipment.
local lamp
local function caveLight()
 if lamp then lamp:Destroy(); lamp=nil end
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 if player:GetAttribute("WildsCatacomb") and root then
  lamp=Instance.new("PointLight")
  lamp.Name="CaveVision"
  lamp.Color=Color3.fromRGB(187,199,205)
  lamp.Brightness=1.25
  lamp.Range=40
  lamp.Shadows=false
  lamp.Parent=root
 end
 refresh()
end
player:GetAttributeChangedSignal("WildsCatacomb"):Connect(caveLight)
local sky=Lighting:FindFirstChildOfClass("Sky")
if not sky then sky=Instance.new("Sky"); sky.Name="WildsSky"; sky.Parent=Lighting end
sky.StarCount=3000; sky.MoonAngularSize=0; sky.CelestialBodiesShown=false
-- Surface: actual atmospheric scattering, never a flat opaque Lighting.FogColor.
-- Cave: independent black distance fog, with no surface Atmosphere in Lighting.
local atmosphere=Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
atmosphere.Name="WildsAtmosphere"
atmosphere.Density=.58
atmosphere.Offset=.035
atmosphere.Haze=.48
atmosphere.Glare=0
local supportsStart=pcall(function() atmosphere.StartDistance=Visibility.SurfaceStart end)
if not supportsStart then
 -- Older clients keep a clear foreground with the former gentle atmosphere;
 -- do not switch back to the broken opaque fog.
 atmosphere.Density=.26
end
atmosphere.Parent=Lighting
local fogStart,fogEnd=Visibility.SurfaceStart,Visibility.CaveEnd
local density=if supportsStart then .58 else .26
-- Fog does not cover the sky behind gaps in streamed terrain. Enclose
-- the camera just beyond the opaque distance with six local black faces.
local backdrop=Instance.new("Model")
backdrop.Name="CaveBackground"
local function face(size,offset)
 local part=Instance.new("Part")
 part.Anchored=true
 part.CanCollide=false
 part.CanTouch=false
 part.CanQuery=false
 part.CastShadow=false
 part.Material=Enum.Material.Neon
 part.Color=Color3.new(0,0,0)
 part.Size=size
 part.Position=offset
 part.Parent=backdrop
end
for _,d in ipairs({-1,1}) do
 face(Vector3.new(1,514,514),Vector3.new(256*d,0,0))
 face(Vector3.new(514,1,514),Vector3.new(0,256*d,0))
 face(Vector3.new(514,514,1),Vector3.new(0,0,256*d))
end
backdrop.WorldPivot=CFrame.new()
local lastLayer
local function visibility(dt)
 local which=if player:GetAttribute("WildsCatacomb") then "catacomb" else (player:GetAttribute("WildsLayer") or "surface")
 local deep=which=="deep"; local below=which~="surface"
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 local camera=workspace.CurrentCamera
 local sample=player:GetAttribute("WildsFogSample")
 local clearance=Visibility.StreamingMin
 local offset=0
 if root then
  if camera then offset=(camera.CFrame.Position-root.Position).Magnitude end
  if typeof(sample)=="Vector3" then
   clearance=math.max(0,sample.Y-Vector2.new(root.Position.X-sample.X,root.Position.Z-sample.Z).Magnitude)
  end
 end
 if below and camera then
  backdrop:PivotTo(CFrame.new(camera.CFrame.Position))
  if backdrop.Parent~=workspace then backdrop.Parent=workspace end
 elseif backdrop.Parent then
  backdrop.Parent=nil
 end
 if lastLayer~=which then
  atmosphere.Parent=if below then nil else Lighting
  if below then
   Lighting.FogColor=Color3.new(0,0,0)
   fogStart,fogEnd=(if deep then Visibility.deep else Visibility.cave)(clearance,offset)
   Lighting.FogEnd=fogEnd; Lighting.FogStart=fogStart
  else
   -- In case of an engine/client with a delayed atmosphere update.
   Lighting.FogEnd=100000; Lighting.FogStart=99999
  end
  lastLayer=which
 end
 local alpha=1-math.exp(-dt*1.8)
 if below then
  local a,b=(if deep then Visibility.deep else Visibility.cave)(clearance,offset)
  -- Contract immediately at stream boundaries and expand gradually.
  fogEnd=math.min(b,fogEnd+(b-fogEnd)*alpha)
  fogStart=math.min(a,fogStart+(a-fogStart)*alpha)
  Lighting.FogEnd=fogEnd; Lighting.FogStart=fogStart
 else
  local start,target=Visibility.surface(clearance,offset)
  if supportsStart then
   fogStart+=(start-fogStart)*alpha
   atmosphere.StartDistance=fogStart
   density+=(target-density)*alpha
   atmosphere.Density=density
  else
   atmosphere.Density=.26
  end
 end
end
Run:BindToRenderStep("WildsVisibility",Enum.RenderPriority.Camera.Value+1,visibility)
local rays=Instance.new("SunRaysEffect"); rays.Name="WildsSunRays"; rays.Intensity=.035; rays.Spread=.72; rays.Parent=Lighting
local C=Color3.fromRGB
local frames={
 {0,C(38,46,68),C(52,63,89),.58,-.23,C(77,95,145),C(31,43,82),0},
 {4.5,C(43,49,76),C(68,70,100),.64,-.20,C(112,119,172),C(74,57,101),0},
 {6,C(100,83,86),C(143,115,111),1.35,-.05,C(255,193,150),C(182,101,89),.18},
 {7.5,C(109,107,96),C(154,158,139),2.1,-.06,C(224,231,219),C(133,151,129),.10},
 {12,C(105,112,98),C(153,165,145),2.25,-.08,C(220,233,245),C(126,150,163),.045},
 {16.5,C(111,107,94),C(161,153,128),2.0,-.06,C(244,222,184),C(158,127,104),.12},
 {18,C(104,74,80),C(144,102,99),1.15,-.06,C(255,166,119),C(177,77,90),.23},
 {19.5,C(49,48,72),C(70,75,105),.66,-.20,C(126,127,186),C(74,53,105),0},
 {24,C(38,46,68),C(52,63,89),.58,-.23,C(77,95,145),C(31,43,82),0},
}
local stamp=os.clock(); local elapsed=workspace:GetAttribute("WildsElapsed") or 0
workspace:GetAttributeChangedSignal("WildsElapsed"):Connect(function() elapsed=workspace:GetAttribute("WildsElapsed") or 0; stamp=os.clock() end)
local function lighting()
 local seconds=elapsed+(if workspace:GetAttribute("WorldReady") then math.min(os.clock()-stamp,.65)*(workspace:GetAttribute("WildsTimeRate") or 1) else 0)
 local hour=Cycle.hour(seconds)
 local which=if player:GetAttribute("WildsCatacomb") then "catacomb" else (player:GetAttribute("WildsLayer") or "surface")
 local deep=which=="deep"; local below=which~="surface"
 Lighting.ClockTime=if which=="cave" or deep then frames[1][1] else hour
 -- Suppress the default moon disk at night (and all celestial bodies underground).
 -- Preserve the visible sun during the day; sky stars and the lighting cycle are independent.
 local showSun=not below and hour>=5.5 and hour<=18.5
 if sky.CelestialBodiesShown~=showSun then sky.CelestialBodiesShown=showSun end
 if below then
  local lush=which=="cave" and player:GetAttribute("TropicalCave")
  Lighting.FogColor=if lush then C(14,35,18) elseif which=="cave" and player:GetAttribute("SandstoneCave") then C(35,19,12) else C(0,0,0)
  Lighting.ColorShift_Top=C(0,0,0)
  rays.Enabled=false
  if lush then
   Lighting.Ambient=C(35,52,32)
   Lighting.OutdoorAmbient=C(44,63,39)
   Lighting.Brightness=.58
   Lighting.ExposureCompensation=-.22
  elseif which=="cave" and player:GetAttribute("SandstoneCave") then
   Lighting.Ambient=C(44,31,24)
   Lighting.OutdoorAmbient=C(51,37,29)
   Lighting.Brightness=.52
   Lighting.ExposureCompensation=-.29
  elseif which=="catacomb" then
   Lighting.Ambient=C(28,30,34)
   Lighting.OutdoorAmbient=C(19,23,27)
   Lighting.Brightness=.75
   Lighting.ExposureCompensation=-.35
  else
   local midnight=frames[1]
   Lighting.Ambient=midnight[2]
   Lighting.OutdoorAmbient=midnight[3]
   Lighting.Brightness=midnight[4]
   Lighting.ExposureCompensation=midnight[5]
  end
  return
 end
 local a,b=frames[1],frames[#frames]
 for i=1,#frames-1 do if hour>=frames[i][1] and hour<frames[i+1][1] then a,b=frames[i],frames[i+1]; break end end
 local t=math.clamp((hour-a[1])/(b[1]-a[1]),0,1); t=t*t*(3-2*t)
 local function mix(i) return a[i]+(b[i]-a[i])*t end
 Lighting.Ambient=a[2]:Lerp(b[2],t); Lighting.OutdoorAmbient=a[3]:Lerp(b[3],t); Lighting.Brightness=mix(4); Lighting.ExposureCompensation=mix(5)
 Lighting.GlobalShadows=true; Lighting.ShadowSoftness=.22
 local warm=math.max(0,1-math.min(math.abs(hour-6),math.abs(hour-18))/2.1)
 Lighting.ColorShift_Top=C(52,22,4):Lerp(C(0,0,0),1-warm)
 rays.Enabled=hour>=5.5 and hour<=18.5; rays.Intensity=.025+warm*.045
 -- Preserve a visible sky and blend the horizon rather than tinting silhouettes.
 local night=1-math.clamp(math.min((hour-4.5)/3,(19.5-hour)/3),0,1)
 atmosphere.Color=a[6]:Lerp(b[6],t):Lerp(C(35,43,66),night*.55)
 atmosphere.Decay=a[7]:Lerp(b[7],t):Lerp(C(24,30,48),night*.55)
 atmosphere.Haze=.48+warm*.25-night*.20
 atmosphere.Glare=math.min(.08,mix(8))*(1-night)
 atmosphere.Offset=.035

end
player:GetAttributeChangedSignal("TropicalCave"):Connect(refresh)
player:GetAttributeChangedSignal("SandstoneCave"):Connect(refresh)
player:GetAttributeChangedSignal("FrozenCave"):Connect(refresh)
player:GetAttributeChangedSignal("WildsLayer"):Connect(function() caveLight(); lighting() end)
player:GetAttributeChangedSignal("WildsCatacomb"):Connect(lighting)
player.CharacterAdded:Connect(function(c) task.spawn(function() c:WaitForChild("HumanoidRootPart",10); caveLight(); lighting() end) end)
caveLight(); lighting()
task.spawn(function() while gui.Parent do lighting(); task.wait(.15) end end)
Language.bind(gui)
-- The main world name is preserved; only its second-line label is localized.

-- Status uses a single lightweight timer, not a new per-effect loop.
task.spawn(function() while gui.Parent do local c=player.Character; poisonText.Visible=healthBox.Visible and c~=nil and (c:GetAttribute("WildsPoisonUntil") or 0)>workspace:GetServerTimeNow(); task.wait(.15) end end)

