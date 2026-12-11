local RS=game:GetService("ReplicatedStorage")
local player=game:GetService("Players").LocalPlayer
local event=RS:WaitForChild("LobbyEvent")
local gui=Instance.new("ScreenGui")
gui.Name="BlankWildsLobby"
gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")
local function text(parent, value, size, position, fontSize, button)
	local o=Instance.new(if button then "TextButton" else "TextLabel")
	o.Size=size
	o.Position=position
	o.BackgroundTransparency=if button then 0 else 1
	o.BackgroundColor3=Color3.fromRGB(73,113,75)
	o.TextColor3=Color3.fromRGB(248,241,219)
	o.Font=Enum.Font.GothamBold
	o.TextSize=fontSize
	o.TextWrapped=true
	o.Text=value
	o.Parent=parent
	if button then
		local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,8); c.Parent=o
	end
	return o
end
local panel=Instance.new("Frame")
panel.AnchorPoint=Vector2.new(.5,.5)
panel.Position=UDim2.fromScale(.5,.5)
panel.Size=UDim2.new(.87,0,0,240)
panel.BackgroundColor3=Color3.fromRGB(30,42,33)
panel.Visible=false
panel.Parent=gui
local limit=Instance.new("UISizeConstraint")
limit.MaxSize=Vector2.new(430,240)
limit.Parent=panel
local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,12); c.Parent=panel
local title=text(panel,"",UDim2.new(1,-50,0,46),UDim2.fromOffset(12,5),22,false)
local close=text(panel,"×",UDim2.fromOffset(34,34),UDim2.new(1,-43,0,9),24,true)
close.Activated:Connect(function() panel.Visible=false end)
local desc=text(panel,"",UDim2.new(1,-36,0,85),UDim2.fromOffset(18,56),16,false)
local launch=text(panel,"ABRIR MUNDO DE TESTE",UDim2.new(1,-36,0,48),UDim2.fromOffset(18,160),16,true)
launch.Activated:Connect(function() event:FireServer("launch") end)
event.OnClientEvent:Connect(function(kind,value)
	if kind=="open" then
		panel.Visible=true
		launch.Visible=value=="create"
		if value=="create" then
			title.Text="Criar mundo"
			desc.Text="Primeiro teste de conexão. A geração e o salvamento serão adicionados depois."
		elseif value=="saved" then
			title.Text="Meus mundos"
			desc.Text="O salvamento de mundos ainda não está disponível."
		else
			title.Text="Entrar em mundo"
			desc.Text="Convites e partidas públicas serão adicionados em uma próxima versão."
		end
	elseif kind=="status" then
		desc.Text=tostring(value)
	end
end)
