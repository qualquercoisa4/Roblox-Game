local RS=game:GetService("ReplicatedStorage")
local TeleportService=game:GetService("TeleportService")
local player=game:GetService("Players").LocalPlayer
local event=RS:WaitForChild("LobbyEvent")
local Scale=require(RS:WaitForChild("WorldScale"))
local gui=Instance.new("ScreenGui")
gui.Name="BlankWildsLobby"
gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")
local function round(o,r)
	local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r); c.Parent=o
end
local function text(parent,value,size,pos,fontSize,button)
	local o=Instance.new(if button then "TextButton" else "TextLabel")
	o.Size=size; o.Position=pos
	o.BackgroundTransparency=if button then 0 else 1
	o.BackgroundColor3=Color3.fromRGB(73,113,75)
	o.TextColor3=Color3.fromRGB(248,241,219)
	o.Font=Enum.Font.GothamBold; o.TextSize=fontSize; o.TextWrapped=true; o.Text=value
	o.Parent=parent
	if button then round(o,8) end
	return o
end
local panel=Instance.new("Frame")
panel.AnchorPoint=Vector2.new(.5,.5); panel.Position=UDim2.fromScale(.5,.5)
panel.Size=UDim2.fromScale(.88,.82)
panel.BackgroundColor3=Color3.fromRGB(30,42,33); panel.Visible=false; panel.Parent=gui
round(panel,12)
local limit=Instance.new("UISizeConstraint"); limit.MaxSize=Vector2.new(440,350); limit.Parent=panel
local title=text(panel,"",UDim2.new(1,-52,.14,0),UDim2.fromOffset(10,0),22,false)
local close=text(panel,"×",UDim2.fromOffset(34,34),UDim2.new(1,-42,0,6),24,true)
local form=Instance.new("Frame")
form.Size=UDim2.new(1,-28,.70,0); form.Position=UDim2.new(0,14,.15,0); form.BackgroundTransparency=1; form.Parent=panel
text(form,"NOME DO MUNDO",UDim2.fromScale(1,.13),UDim2.fromScale(0,0),14,false)
local name=Instance.new("TextBox")
name.Size=UDim2.fromScale(1,.19); name.Position=UDim2.fromScale(0,.14)
name.BackgroundColor3=Color3.fromRGB(47,64,51); name.TextColor3=Color3.fromRGB(248,241,219)
name.PlaceholderText="Meu mundo"; name.PlaceholderColor3=Color3.fromRGB(181,192,174)
name.Text="Meu mundo"; name.ClearTextOnFocus=false; name.TextSize=18; name.Font=Enum.Font.GothamMedium; name.Parent=form; round(name,8)
text(form,"TAMANHO",UDim2.fromScale(1,.12),UDim2.fromScale(0,.36),14,false)
local choices={{"Pequeno","Small"},{"Médio","Medium"},{"Grande","Large"}}
local selected="Medium"
local buttons={}
for i,choice in ipairs(choices) do
	local b=text(form,choice[1].."\n"..Scale.WidthChunks[choice[2]].." × "..Scale.WidthChunks[choice[2]].." chunks",UDim2.fromScale(.31,.24),UDim2.fromScale((i-1)*.345,.50),14,true)
	buttons[choice[2]]=b
	b.Activated:Connect(function()
		selected=choice[2]
		for k,v in pairs(buttons) do v.BackgroundColor3=if k==selected then Color3.fromRGB(99,151,93) else Color3.fromRGB(47,64,51) end
	end)
	b.BackgroundColor3=if choice[2]==selected then Color3.fromRGB(99,151,93) else Color3.fromRGB(47,64,51)
end
local launch=text(form,"CRIAR MUNDO",UDim2.fromScale(1,.22),UDim2.fromScale(0,.78),17,true)
local status=text(panel,"",UDim2.new(1,-28,.15,0),UDim2.new(0,14,.85,0),13,false)
local other=text(panel,"",UDim2.new(1,-36,.60,0),UDim2.new(0,18,.22,0),17,false)
local busy=false
local loading
close.Activated:Connect(function() if not busy then panel.Visible=false end end)
launch.Activated:Connect(function()
	if busy then return end
	busy=true; status.Text="Preparando..."
	event:FireServer("launch",name.Text,selected)
	task.delay(50,function() if busy then busy=false; status.Text="Tente novamente."; if loading then loading:Destroy(); loading=nil end end end)
end)
local function loadingScreen(worldName)
	local g=Instance.new("ScreenGui")
	g.IgnoreGuiInset=true; g.DisplayOrder=100; g.ResetOnSpawn=false
	local f=Instance.new("Frame"); f.Size=UDim2.fromScale(1,1); f.BackgroundColor3=Color3.fromRGB(23,36,28); f.Parent=g
	text(f,"BLANK WILDS",UDim2.fromScale(.9,.10),UDim2.fromScale(.05,.27),24,false)
	text(f,worldName,UDim2.fromScale(.9,.18),UDim2.fromScale(.05,.39),32,false)
	text(f,"Preparando o mundo...",UDim2.fromScale(.9,.12),UDim2.fromScale(.05,.60),18,false)
	return g
end
event.OnClientEvent:Connect(function(kind,value,token)
	if kind=="open" then
		if busy then return end
		panel.Visible=true; status.Text=""
		form.Visible=value=="create"; other.Visible=value~="create"
		if value=="create" then title.Text="Criar mundo"
		elseif value=="saved" then title.Text="Meus mundos"; other.Text="O salvamento será implementado posteriormente."
		else title.Text="Entrar em mundo"; other.Text="Convites e partidas públicas ainda não estão disponíveis." end
	elseif kind=="busy" then status.Text=value
	elseif kind=="prepare" then
		loading=loadingScreen(value)
		loading.Parent=player.PlayerGui
		pcall(function() TeleportService:SetTeleportGui(loading) end)
		event:FireServer("ready",token)
	elseif kind=="status" then
		busy=false; status.Text=tostring(value)
		if loading then loading:Destroy(); loading=nil end
	end
end)
