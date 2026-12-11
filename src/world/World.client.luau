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
event.OnClientEvent:Connect(function(msg) back.Text="Voltar ao lobby"; loading.Text=tostring(msg) end)
local names={Small="Pequeno",Medium="Médio",Large="Grande"}
local function refresh()
	local n=workspace:GetAttribute("WorldName") or "Blank Wilds"
	local s=names[workspace:GetAttribute("WorldSize")] or ""
	header.Text=n.."\n"..s
	loading.Text=n.."\n"..(workspace:GetAttribute("GenerationStatus") or "Gerando terreno...")
	local err=workspace:GetAttribute("GenerationError")
	if err then loading.Text ..= "\n\n"..err; loading.TextSize=15 else loading.TextSize=26 end
	overlay.Visible=not workspace:GetAttribute("WorldReady")
	header.Visible=not overlay.Visible
end
for _,a in ipairs({"WorldName","WorldSize","WorldReady","GenerationStatus","GenerationError","GenerationProgress"}) do workspace:GetAttributeChangedSignal(a):Connect(refresh) end
refresh()
