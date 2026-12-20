local RS=game:GetService("ReplicatedStorage")
local UI=require(RS:WaitForChild("WildsUI"))
local Art=require(RS:WaitForChild("ShortcutArt"))
local TeleportService=game:GetService("TeleportService")
local player=game:GetService("Players").LocalPlayer
-- Lobby only: keep the camera close enough that the distant backdrop fills the view.
player.CameraMinZoomDistance=0.5
player.CameraMaxZoomDistance=22
local event=RS:WaitForChild("LobbyEvent")
local Motion=require(RS:WaitForChild("InterfaceMotion"))
local Scale=require(RS:WaitForChild("WorldScale"))
local Difficulty=require(RS:WaitForChild("DifficultyRules"))
local difficulty=Difficulty.Default
local Pass=require(RS:WaitForChild("FreePass"))
local Market=game:GetService("MarketplaceService")
local gameMode="survival"
local owns=false
local accessChecked=false
local Language=require(RS:WaitForChild("Language"))
local gui=Instance.new("ScreenGui")
gui.Name="BlankWildsLobby"
gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")
local function round(o,r)
	UI.square(o)
end
local function text(parent,value,size,pos,fontSize,button,customBorder)
	local o=Instance.new(if button then "TextButton" else "TextLabel")
	o.Size=size; o.Position=pos
	o.BackgroundTransparency=if button then 0 else 1
	o.BackgroundColor3=UI.tile
	o.TextColor3=UI.cream
	o.Font=if button then UI.action elseif fontSize>=20 then UI.title else UI.body; o.TextSize=fontSize; o.TextWrapped=true; o.Text=value
	o.BorderSizePixel=0; o.Parent=parent
	if button then
		round(o,8)
		if not customBorder then Motion.button(o) end
	end
	return o
end
local panel=Instance.new("Frame")
panel.AnchorPoint=Vector2.new(.5,.5); panel.Position=UDim2.fromScale(.5,.5)
panel.Size=UDim2.fromScale(.87,.91)
panel.BackgroundColor3=Color3.fromRGB(24,27,30); panel.BackgroundTransparency=.07; panel.Active=true; panel.Visible=false; panel.Parent=gui
round(panel,8)
panel.BorderSizePixel=0
local limit=Instance.new("UISizeConstraint"); limit.MaxSize=Vector2.new(630,410); limit.Parent=panel
local title=text(panel,"",UDim2.new(1,-60,.14,0),UDim2.fromOffset(14,0),24,false); title.TextXAlignment=Enum.TextXAlignment.Center; title.Font=Enum.Font.SourceSansBold; title.TextColor3=Color3.new(1,1,1)
local close=text(panel,"×",UDim2.fromOffset(36,34),UDim2.new(1,-42,0,6),24,true); close.BackgroundColor3=Color3.fromRGB(174,48,48); close.TextColor3=Color3.new(1,1,1)
local form=Instance.new("Frame")
form.Size=UDim2.new(1,-28,.70,0); form.Position=UDim2.new(0,14,.15,0); form.BackgroundTransparency=1; form.Parent=panel
text(form,"Nome do mundo",UDim2.fromScale(1,.10),UDim2.fromScale(0,0),15,false)
local name=Instance.new("TextBox")
name.Size=UDim2.fromScale(.78,.18); name.Position=UDim2.fromScale(.11,.105)
name.BackgroundColor3=Color3.fromRGB(54,58,64); name.TextColor3=Color3.new(1,1,1)
name.PlaceholderText="Meu mundo"; name.PlaceholderColor3=UI.muted
name.Text=Language.text("Meu mundo"); name.ClearTextOnFocus=false; name.TextSize=18; name.Font=UI.body; name.Parent=form; round(name,8)
text(form,"Tamanho do mundo",UDim2.fromScale(1,.10),UDim2.fromScale(0,.29),16,false).Font=Enum.Font.SourceSansBold
local choices={{"Pequeno","Small"},{"Médio","Medium"},{"Grande","Large"}}
local selected="Medium"
local buttons={}
local function markChoice(button,active)
 local color=if active then Color3.fromRGB(64,133,82) else Color3.fromRGB(70,75,82)
 Motion.tween(button,.16,{BackgroundColor3=color})
end
for i,choice in ipairs(choices) do
	local b=text(form,Language.text(choice[1]).."\n"..Scale.WidthChunks[choice[2]].." × "..Scale.WidthChunks[choice[2]].." chunks",UDim2.fromScale(.24,.19),UDim2.fromScale(.12+(i-1)*.26,.40),15,true)
	buttons[choice[2]]=b
	b.Activated:Connect(function()
		selected=choice[2]
		for k,v in pairs(buttons) do markChoice(v,k==selected) end
	end)
	markChoice(b,choice[2]==selected)
end
local launch=text(form,"Criar mundo",UDim2.fromScale(.54,.18),UDim2.fromScale(.23,.63),20,true)
launch.BackgroundColor3=Color3.fromRGB(66,158,78); launch.TextColor3=Color3.new(1,1,1); launch.Font=Enum.Font.SourceSansBold
local customize=text(form,"Personalizar",UDim2.fromScale(.44,.14),UDim2.fromScale(.28,.84),14,true)
customize.BackgroundColor3=Color3.fromRGB(65,70,76)
local configSummary=text(panel,"",UDim2.new(1,-28,.09,0),UDim2.new(0,14,.85,0),13,false)
configSummary.TextColor3=Color3.fromRGB(190,202,212)
local survivalChoice=text(form,"Sobrevivência",UDim2.fromScale(.49,.15),UDim2.fromScale(0,.62),12,true)
local freeChoice=text(form,"Livre · Bloqueado",UDim2.fromScale(.49,.15),UDim2.fromScale(.51,.62),12,true)
local warning=text(form,"Modo Livre não contabiliza conquistas.",UDim2.fromScale(1,.07),UDim2.fromScale(0,.77),10,false)
warning.TextColor3=Color3.fromRGB(229,197,119)
local function modeUI()
 markChoice(survivalChoice,gameMode=="survival")
 markChoice(freeChoice,gameMode=="free")
 freeChoice.Text=if owns then "Livre" elseif not accessChecked then "Livre · ..." elseif Pass.Id<=0 then "Livre · Em breve" else "Livre · Bloqueado"
end
survivalChoice.Activated:Connect(function() gameMode="survival"; modeUI() end)
freeChoice.Activated:Connect(function()
 if not accessChecked then event:FireServer("freeAccess"); return end
 if owns then gameMode="free"; modeUI() elseif Pass.Id>0 then pcall(function() Market:PromptGamePassPurchase(player,Pass.Id) end) end
end)
local function refreshPass() accessChecked=false; modeUI(); event:FireServer("freeAccess") end
Market.PromptGamePassPurchaseFinished:Connect(function(who,id,success) if who==player and id==Pass.Id and success then task.spawn(refreshPass) end end)
modeUI()
local status=text(panel,"",UDim2.new(1,-28,.09,0),UDim2.new(0,14,.91,0),13,false)
local other=text(panel,"",UDim2.new(1,-36,.60,0),UDim2.new(0,18,.22,0),17,false)
local saved=Instance.new("ScrollingFrame")
saved.Size=UDim2.new(1,-28,.53,0); saved.Position=UDim2.new(0,14,.17,0); saved.BackgroundTransparency=1; saved.ScrollBarThickness=5; saved.AutomaticCanvasSize=Enum.AutomaticSize.Y; saved.CanvasSize=UDim2.new(); saved.Visible=false; saved.Parent=panel
local refreshButton=text(panel,"ATUALIZAR LISTA",UDim2.new(1,-28,.12,0),UDim2.new(0,14,.72,0),14,true)
refreshButton.Visible=false
local listLayout=Instance.new("UIListLayout"); listLayout.Padding=UDim.new(0,5); listLayout.Parent=saved
local busy=false
local fromPlay=false
local current="create"
local loading
local editing,mode,access,keep=nil,"N/","Invited",true
local settings=Instance.new("Frame"); settings.Size=form.Size; settings.Position=form.Position; settings.BackgroundTransparency=1; settings.Visible=false; settings.Parent=panel
local modes={"N/","PvE","PvP"}; local keys={"Invited","Friends","Public"}; local labelsAccess={Invited="Apenas convidados",Friends="Amigos",Public="Público"}
local modeButton=text(settings,"",UDim2.fromScale(1,.20),UDim2.fromScale(0,0),15,true)
local accessButton=text(settings,"",UDim2.fromScale(1,.20),UDim2.fromScale(0,.23),15,true)
local names=Instance.new("TextBox"); names.Size=UDim2.fromScale(1,.20); names.Position=UDim2.fromScale(0,.46); names.BackgroundColor3=UI.recess; names.TextColor3=UI.cream; names.PlaceholderText="Usuários Roblox, separados por vírgula"; names.Text=""; names.TextSize=13; names.ClearTextOnFocus=false; names.Parent=settings; round(names,8)
local keepButton=text(settings,"",UDim2.fromScale(1,.13),UDim2.fromScale(0,.67),12,true)
local confirm=text(settings,"CONFIRMAR",UDim2.fromScale(1,.18),UDim2.fromScale(0,.82),15,true)
local function sync()
 modeButton.Text=if mode=="N/" then "N/ — Individual" elseif mode=="PvE" then "PvE — Cooperativo" else "PvP — Todos contra todos"
 accessButton.Text=labelsAccess[access]; accessButton.Visible=mode~="N/"; names.Visible=mode~="N/" and access=="Invited"; keepButton.Visible=editing~=nil and names.Visible
 keepButton.Text=if keep then "Manter convites anteriores: Sim" else "Manter convites anteriores: Não"
end
modeButton.Activated:Connect(function() mode=modes[(table.find(modes,mode) or 1)%3+1]; sync() end)
accessButton.Activated:Connect(function() access=keys[(table.find(keys,access) or 1)%3+1]; sync() end)
keepButton.Activated:Connect(function() keep=not keep; sync() end)
local function openSettings(w)
 editing=w and w.id or nil
 if w then mode=w.settings.mode; access=w.settings.access; names.Text=""; keep=true end
 configSummary.Visible=false
 confirm.Text=if editing then "CONFIRMAR" else "Aplicar"
 form.Visible=false; saved.Visible=false; refreshButton.Visible=false; other.Visible=false; settings.Visible=true; title.Text="Multiplayer"; sync()
 Motion.enter(settings)
end
local difficultyForm=Instance.new("Frame"); difficultyForm.Size=form.Size; difficultyForm.Position=form.Position; difficultyForm.BackgroundTransparency=1; difficultyForm.Visible=false; difficultyForm.Parent=panel
local descriptions=text(difficultyForm,"",UDim2.fromScale(1,.14),UDim2.fromScale(0,.58),13,false)
survivalChoice.Parent=difficultyForm; survivalChoice.Size=UDim2.fromScale(.49,.15); survivalChoice.Position=UDim2.fromScale(0,0)
freeChoice.Parent=difficultyForm; freeChoice.Size=UDim2.fromScale(.49,.15); freeChoice.Position=UDim2.fromScale(.51,0)
warning.Parent=difficultyForm; warning.Size=UDim2.fromScale(1,.07); warning.Position=UDim2.fromScale(0,.74)
local dButtons={}
local function glyph(parent,kind,color)
 local area=Instance.new("Frame"); area.BackgroundTransparency=1; area.Size=UDim2.fromOffset(27,27); area.Position=UDim2.new(0,7,.5,-13); area.Parent=parent
 local function shape(x,y,w,h,angle,r)
  local p=Instance.new("Frame"); p.BorderSizePixel=0; p.BackgroundColor3=color; p.Size=UDim2.fromOffset(w,h); p.Position=UDim2.fromOffset(x,y); p.Rotation=angle or 0; p.Parent=area
  if r then local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r); c.Parent=p end
  return p
 end
 if kind=="leaf" then shape(6,4,15,18,36,9); shape(12,10,2,17,42,1)
 elseif kind=="shield" then shape(4,3,19,18,0,5); shape(9,14,10,10,45,2)
 elseif kind=="swords" then shape(12,0,4,24,42,1); shape(12,0,4,24,-42,1); shape(4,15,12,3,42,1); shape(12,15,12,3,-42,1)
 else
  shape(4,2,19,18,0,8); shape(8,14,11,10,0,2)
  for _,x in ipairs({8,16}) do local eye=shape(x,9,4,5,0,2); eye.BackgroundColor3=Color3.fromRGB(39,33,39) end
  local nose=shape(12,15,3,4,0,1); nose.BackgroundColor3=Color3.fromRGB(39,33,39)
 end
end
local function difficultyUI()
 local cfg=Difficulty.get(difficulty); local c=Color3.fromRGB(table.unpack(cfg.rgb))
 descriptions.Text=cfg.description; descriptions.TextColor3=c
 for id,b in pairs(dButtons) do
  local active=id==difficulty
  local col=b.Selection.Color
  Motion.tween(b,.15,{BackgroundColor3=if active then col:Lerp(Color3.fromRGB(25,29,32),.55) else Color3.fromRGB(45,43,39)})
  Motion.tween(b.Selection,.16,{Thickness=if active then 2.5 else 1,Transparency=if active then 0 else .5})
 end
end
for i,id in ipairs(Difficulty.Order) do
 local cfg=Difficulty.get(id); local color=Color3.fromRGB(table.unpack(cfg.rgb)); local x=(i-1)%2; local y=math.floor((i-1)/2)
 local b=text(difficultyForm,"",UDim2.fromScale(.485,.19),UDim2.fromScale(x*.515,.17+y*.205),13,true,true)
 local caption=text(b,cfg.name,UDim2.new(1,-40,1,0),UDim2.fromOffset(35,0),13,false); caption.TextColor3=color
 glyph(b,cfg.icon,color)
 local stroke=Instance.new("UIStroke"); stroke.Name="Selection"; stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border; stroke.Color=color; stroke.Parent=b
 dButtons[id]=b; b.Activated:Connect(function() difficulty=id; difficultyUI() end)
end
local backDifficulty=text(difficultyForm,"Voltar",UDim2.fromScale(.32,.18),UDim2.fromScale(0,.82),13,true)
local nextDifficulty=text(difficultyForm,"Multiplayer",UDim2.fromScale(.65,.18),UDim2.fromScale(.35,.82),14,true)
local function summary()
 configSummary.Visible=form.Visible
 configSummary.Text=Language.text(Difficulty.get(difficulty).name).." · "..Language.text(if gameMode=="free" then "Livre" else "Sobrevivência").." · "..Language.text(if mode=="N/" then "Individual" else mode)
end
backDifficulty.Activated:Connect(function() difficultyForm.Visible=false; form.Visible=true; title.Text="Criar mundo"; summary(); Motion.enter(form) end)
nextDifficulty.Activated:Connect(function() if not busy then difficultyForm.Visible=false; openSettings(nil) end end)
difficultyUI()
local function requestList()
	status.Text="Carregando..."; event:FireServer(if current=="join" then "discover" else "list")
end
refreshButton.Activated:Connect(function() if not busy then requestList() end end)
local function renderWorlds(worlds,err)
 configSummary.Visible=false
	for _,child in ipairs(saved:GetChildren()) do if child~=listLayout then child:Destroy() end end
	settings.Visible=false; saved.Visible=true; refreshButton.Visible=true; title.Text=if current=="join" then "Entrar em mundo" else "Meus mundos"
 status.Text=err or (#worlds==0 and (if current=="join" then "Nenhum mundo disponível." else "Nenhum mundo salvo.") or "")
	local labels={Small="Pequeno",Medium="Médio",Large="Grande"}
	for _,w in ipairs(worlds) do
		local row=Instance.new("Frame"); row.Size=UDim2.new(1,-7,0,58); row.BackgroundColor3=UI.paper; row.Parent=saved; round(row,7)
		local joining=current=="join"
  local detail=if joining then w.mode.." · "..w.count.."/5" else (labels[w.size] or w.size).." · "..(w.settings and w.settings.mode or "N/")..(if w.freeWorld then " · Livre" else "")
  local d=Difficulty.get(if joining then w.difficulty else w.settings and w.settings.difficulty)
  detail=detail.." · "..Language.text(d.name)
  local button=text(row,w.name.."\n"..detail,UDim2.new(if joining then 1 else .52,0,1,0),UDim2.fromScale(0,0),14,true)
		button.Activated:Connect(function() if not busy then busy=true; status.Text="Abrindo mundo..."; if joining then event:FireServer("join",w.id,w.owner) else event:FireServer("load",w.id) end; task.delay(65,function() if busy then busy=false; status.Text="Tente novamente."; if loading then loading:Destroy(); loading=nil end end end) end end)
		if joining then continue end
  local edit=text(row,"Config.",UDim2.fromScale(.23,.72),UDim2.fromScale(.53,.14),12,true)
  edit.Activated:Connect(function() if not busy then if w.active then status.Text="Feche o mundo antes de alterar as configurações." else openSettings(w) end end end)
  local del=text(row,"Excluir",UDim2.fromScale(.22,.72),UDim2.fromScale(.77,.14),12,true); del.BackgroundColor3=UI.danger
		local confirmed=false
		del.Activated:Connect(function()
			if busy then return end
			if not confirmed then confirmed=true; del.Text="Confirmar?"; task.delay(4,function() confirmed=false; if del.Parent then del.Text="Excluir" end end); return end
			confirmed=false; del.Text="Excluir"; event:FireServer("delete",w.id)
		end)
	end
end
close.Activated:Connect(function() if not busy then panel.Visible=false end end)
customize.Activated:Connect(function()
 if busy then return end
 form.Visible=false; configSummary.Visible=false; difficultyForm.Visible=true; title.Text="Personalizar"; difficultyUI(); Motion.enter(difficultyForm)
end)
local function submit()
 if busy then return end
 busy=true; status.Text="Preparando..."
 local opts={mode=mode,access=access,names=names.Text,keep=keep,gameMode=gameMode,difficulty=difficulty}
 if editing then event:FireServer("configure",editing,opts) else event:FireServer("launch",name.Text,selected,opts) end
 task.delay(50,function() if busy then busy=false; status.Text="Tente novamente."; if loading then loading:Destroy(); loading=nil end end end)
end
launch.Activated:Connect(submit)
confirm.Activated:Connect(function()
 if busy then return end
 if editing then submit(); return end
 settings.Visible=false; form.Visible=true; title.Text="Criar mundo"; summary(); Motion.enter(form)
end)
local settingsBack=text(settings,"Voltar",UDim2.fromScale(.30,.18),UDim2.fromScale(0,.82),14,true)
confirm.Size=UDim2.fromScale(.66,.18); confirm.Position=UDim2.fromScale(.34,.82)
settingsBack.Activated:Connect(function()
 if busy then return end
 settings.Visible=false
 if editing then editing=nil; saved.Visible=true; refreshButton.Visible=true; title.Text="Meus mundos"; requestList()
 else difficultyForm.Visible=true; title.Text="Personalizar" end
end)
local function loadingScreen(worldName)
	local g=Instance.new("ScreenGui")
	g.IgnoreGuiInset=true; g.DisplayOrder=100; g.ResetOnSpawn=false
	local f=Instance.new("Frame"); f.Size=UDim2.fromScale(1,1); f.BackgroundColor3=UI.ink; f.Parent=g
	Motion.trail(f,UDim2.fromScale(.5,.77))
	text(f,"BLANK WILDS",UDim2.fromScale(.9,.10),UDim2.fromScale(.05,.27),24,false)
	text(f,worldName,UDim2.fromScale(.9,.18),UDim2.fromScale(.05,.39),32,false):SetAttribute("WildsNoTranslate",true)
	text(f,"Preparando o mundo...",UDim2.fromScale(.9,.12),UDim2.fromScale(.05,.60),18,false)
	return g
end
local function openPanel(value,viaPlay)
 if busy then return end
 fromPlay=viaPlay==true
 panel.Visible=true; status.Text=""; current=value
 Motion.enter(panel)
 settings.Visible=false; difficultyForm.Visible=false; form.Visible=value=="create"; other.Visible=false
 saved.Visible=value~="create"; refreshButton.Visible=value~="create"
 status.Position=UDim2.new(0,14,if value=="create" then .91 else .85,0); status.Size=UDim2.new(1,-28,if value=="create" then .09 else .15,0)
 configSummary.Visible=value=="create"
 status.TextSize=if value=="saved" then 11 else 13
 if value=="create" then title.Text="Criar mundo"; editing=nil; mode="N/"; access="Invited"; names.Text=""; keep=true; gameMode="survival"; difficulty=Difficulty.Default; difficultyUI(); modeUI(); summary(); task.spawn(refreshPass)
 elseif value=="saved" then title.Text="Meus mundos"; requestList()
 else title.Text="Entrar em mundo"; requestList() end
end
-- The large Play shortcut is the only entry to the three-choice menu.
local toggle=text(gui,"Jogar",UDim2.fromOffset(100,86),UDim2.new(1,-12,0,10),18,true,true)
toggle.Name="CampMenuToggle"; toggle.AnchorPoint=Vector2.new(1,0)
Art.attach(toggle,"play","tile",20,18)
local expanded=false
local syncMenu
local home=require(RS:WaitForChild("WorldMenu")).mount(gui,function(key)
 if expanded and not busy then openPanel(key,true) end
end,function()
 expanded=false; syncMenu()
end)
local backToPlay=text(panel,"‹",UDim2.fromOffset(36,34),UDim2.fromOffset(7,6),26,true)
backToPlay.Name="BackToPlay"; backToPlay.BackgroundColor3=Color3.fromRGB(62,75,85); backToPlay.Visible=false
backToPlay.Activated:Connect(function()
 if busy or not fromPlay then return end
 panel.Visible=false; expanded=true; fromPlay=false; syncMenu()
end)
local function layoutPlay()
 local compact=gui.AbsoluteSize.Y<315
 local w,h=if compact then 78 else 100,if compact then 65 else 86
 toggle.Size=UDim2.fromOffset(w,h)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutPlay); layoutPlay()
syncMenu=function()
 toggle.Visible=not panel.Visible and not expanded
 home.Visible=expanded and not panel.Visible
 backToPlay.Visible=panel.Visible and fromPlay
 title.Size=if fromPlay then UDim2.new(1,-96,.14,0) else UDim2.new(1,-60,.14,0)
 title.Position=if fromPlay then UDim2.fromOffset(48,0) else UDim2.fromOffset(14,0)
end
toggle.Activated:Connect(function()
 if panel.Visible or busy then return end
 expanded=true; syncMenu()
end)
panel:GetPropertyChangedSignal("Visible"):Connect(function()
 if panel.Visible then expanded=false end
 syncMenu()
end)
syncMenu()
event.OnClientEvent:Connect(function(kind,value,token)
 if kind=="freeAccess" then owns=value==true; accessChecked=true; modeUI()
	elseif kind=="open" then if not home.Visible and (not player:GetAttribute("WildsLobbyModal") or panel.Visible) then openPanel(value,false) end
	elseif kind=="worlds" and current=="saved" and panel.Visible then busy=false; renderWorlds(value,token)
 elseif kind=="discover" and current=="join" and panel.Visible then busy=false; renderWorlds(value,token)
	elseif kind=="busy" then status.Text=value
	elseif kind=="prepare" then
		if loading then loading:Destroy() end
		loading=loadingScreen(value)
		loading.Parent=player.PlayerGui
		Language.bind(loading)
		pcall(function() TeleportService:SetTeleportGui(loading) end)
		event:FireServer("ready",token)
	elseif kind=="status" then
		busy=false; status.Text=tostring(value)
		if loading then loading:Destroy(); loading=nil end
	end
end)

Language.bind(gui)
require(RS:WaitForChild("LobbyCollection")).mount(gui,text,round,panel,home,toggle,function()
 expanded=false
 syncMenu()
end)
task.spawn(function() while gui.Parent do if not accessChecked then event:FireServer("freeAccess") end; task.wait(3) end end)
task.spawn(function() while gui.Parent do task.wait(10); if current=="join" and panel.Visible and not busy then requestList() end end end)

-- Animate the existing portal pieces locally. A travelling highlight circles
-- the six rim facets, then the center brightens as the player approaches.
local function readPortal(folder,phase)
 local disk=folder:FindFirstChild("PortalInterior")
 local veil=folder:FindFirstChild("PortalVeil")
 local center=folder:FindFirstChild("PortalInnerGlow")
 local light=disk and disk:FindFirstChildOfClass("PointLight")
 local motes=disk and disk:FindFirstChild("PortalMotes")
 if not (veil and center and light and motes) then return end
 local rim={}
 for _,part in ipairs(folder:GetChildren()) do
  if part.Name=="PortalRim" then
   local offset=part.Position-disk.Position
   table.insert(rim,{part=part,angle=math.atan2(offset.Y,offset.X)})
  end
 end
 if #rim<6 then return end
 return {disk=disk,veil=veil,center=center,motes=motes,light=light,rim=rim,phase=phase,
  base=light.Brightness,outer=veil.Transparency,inner=center.Transparency}
end

local function illuminate(portal,t,strength,near)
 local angle=t*1.7+portal.phase
 local pulse=.5+.5*math.sin(angle)
 portal.light.Brightness=portal.base+strength*(.14*math.sin(angle)+.48*near)
 portal.veil.Transparency=portal.outer-strength*(.07*pulse+.08*near)
 portal.center.Transparency=portal.inner-strength*(.08*(1-pulse)+.13*near)
 for _,facet in ipairs(portal.rim) do
  facet.part.Transparency=.24*strength*(1-math.cos(angle-facet.angle))
 end
 if near>.75 and not portal.lit and strength>0 then
  portal.lit=true
  portal.motes:Emit(7)
 elseif near<.42 then portal.lit=false end
end

task.spawn(function()
 local map=workspace:WaitForChild("Lobby",15)
 if not map then return end
 Language.bind(map)
 local fire=map:WaitForChild("Campfire",15)
 if not (fire and gui.Parent) then return end
 local light=fire:WaitForChild("PointLight",3)
 local base=light and light.Brightness
 local embers=Instance.new("ParticleEmitter")
 embers.Name="CampEmbers"; embers.Texture="rbxasset://textures/particles/sparkles_main.dds"
 embers.Color=ColorSequence.new(Color3.fromRGB(255,219,132),Color3.fromRGB(255,91,32))
 embers.LightEmission=.9; embers.Rate=5; embers.Lifetime=NumberRange.new(.8,1.9)
 embers.Speed=NumberRange.new(3.2,5.4); embers.SpreadAngle=Vector2.new(21,21)
 embers.Acceleration=Vector3.new(.75,.8,0); embers.RotSpeed=NumberRange.new(-90,90)
 embers.Size=NumberSequence.new(.19,.025); embers.Transparency=NumberSequence.new(.08,1)
 embers.Enabled=false; embers.Parent=fire
 local portals={}
 local routes={"create","saved","join"}
 local preferences=game:GetService("GuiService")
 while gui.Parent and map.Parent and fire.Parent do
  local camera=workspace.CurrentCamera
  local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  local moving=camera and not preferences.ReducedMotionEnabled and not loading
  local t=os.clock()
  local strength=if moving then math.clamp((75-(camera.CFrame.Position-fire.Position).Magnitude)/20,0,1) else 0
  embers.Enabled=strength>0
  if light then light.Brightness=base+strength*(.4*math.noise(t*3,2)+.22*math.noise(t*7,1)) end
  for i,route in ipairs(routes) do
   local portal=portals[route]
   if not portal or not portal.disk.Parent then
    local folder=map:FindFirstChild(route)
    portal=folder and readPortal(folder,i*2.1)
    portals[route]=portal
   end
   if not portal then continue end
   local pos=portal.disk.Position
   local weight=if moving then math.clamp((90-(camera.CFrame.Position-pos).Magnitude)/30,0,1) else 0
   if weight>0 or portal.active then
    local near=if root then math.clamp((25-(root.Position-pos).Magnitude)/14,0,1) else 0
    illuminate(portal,t,weight,near)
    portal.active=weight>0
   end
  end
  task.wait(if moving then .08 else .35)
 end
 embers:Destroy()
 if light and light.Parent then light.Brightness=base end
 for _,portal in pairs(portals) do if portal.disk.Parent then illuminate(portal,0,0,0) end end
end)
