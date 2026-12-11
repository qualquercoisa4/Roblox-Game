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
local back=Instance.new("TextButton")
back.Text="Voltar ao lobby"; back.Size=UDim2.fromOffset(128,38); back.Position=UDim2.new(1,-140,0,66)
back.TextColor3=Color3.fromRGB(248,241,219); back.BackgroundColor3=Color3.fromRGB(45,65,48)
back.TextSize=14; back.Font=Enum.Font.GothamBold; back.ZIndex=5; back.Parent=gui
local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,8); c.Parent=back
back.Activated:Connect(function() back.Text="Voltando..."; event:FireServer("return") end)
local notice=label(gui,"",UDim2.new(.65,0,0,30),UDim2.new(.175,0,0,64),13)
notice.TextStrokeTransparency=.35
local saveStatus=label(gui,"",UDim2.fromOffset(160,25),UDim2.new(1,-170,0,108),12)
saveStatus.TextStrokeTransparency=.35
local serial=0
event.OnClientEvent:Connect(function(msg)
	back.Text="Voltar ao lobby"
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
	header.Visible=not overlay.Visible
	saveStatus.Text=workspace:GetAttribute("SaveStatus") or ""; saveStatus.Visible=not overlay.Visible
end
for _,a in ipairs({"WorldName","WorldSize","WorldReady","GenerationStatus","GenerationError","GenerationProgress","SaveStatus"}) do workspace:GetAttributeChangedSignal(a):Connect(refresh) end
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
