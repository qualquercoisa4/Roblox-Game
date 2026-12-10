
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local TweenService=game:GetService("TweenService")
local p=Players.LocalPlayer
local net=RS:WaitForChild("TrapRun")
local station=net:WaitForChild("Station")
local cue=net:WaitForChild("Cue")
local gui=Instance.new("ScreenGui")
gui.Name="TrapRunHUD"; gui.ResetOnSpawn=false; gui.IgnoreGuiInset=false; gui.Parent=p:WaitForChild("PlayerGui")
local function corner(o,r) local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r or 10); c.Parent=o end
local function text(parent,name,position,size,content,sz,color)
 local t=Instance.new("TextLabel")
 t.Name=name; t.Position=position; t.Size=size; t.BackgroundTransparency=1
 t.Text=content; t.TextColor3=color or Color3.fromRGB(240,245,255)
 t.TextSize=sz; t.Font=Enum.Font.GothamBold; t.TextWrapped=true
 t.Parent=parent; return t
end
local blue=Color3.fromRGB(65,177,255); local orange=Color3.fromRGB(255,185,68)
local top=Instance.new("Frame")
top.AnchorPoint=Vector2.new(.5,0); top.Position=UDim2.new(.5,0,0,8)
top.Size=UDim2.new(.84,0,0,96); top.BackgroundColor3=Color3.fromRGB(22,30,45); top.BackgroundTransparency=.1; top.Parent=gui; corner(top)
local limit=Instance.new("UISizeConstraint"); limit.MaxSize=Vector2.new(430,96); limit.MinSize=Vector2.new(200,96); limit.Parent=top
local title=text(top,"Title",UDim2.fromScale(.03,0),UDim2.fromScale(.94,.32),"TRAP RUN",19)
local msg=text(top,"Message",UDim2.fromScale(.03,.32),UDim2.fromScale(.94,.31),"",15)
local detail=text(top,"Detail",UDim2.fromScale(.03,.64),UDim2.fromScale(.94,.32),"",13,Color3.fromRGB(185,203,225))
local note= text(gui,"Cue",UDim2.new(.15,0,.28,0),UDim2.new(.7,0,0,45),"",23,Color3.fromRGB(101,245,166))
note.TextStrokeTransparency=.3; note.Visible=false
local version=text(gui,"Version",UDim2.new(0,8,1,-26),UDim2.fromOffset(110,18),"TRAP RUN • 0.1",10,Color3.fromRGB(185,203,225))
version.TextXAlignment=Enum.TextXAlignment.Left
local tools=Instance.new("Frame")
tools.AnchorPoint=Vector2.new(.5,1); tools.Position=UDim2.new(.5,0,1,-14); tools.Size=UDim2.new(.54,0,0,46)
tools.BackgroundTransparency=1; tools.Parent=gui; tools.Visible=false
local cap=Instance.new("UISizeConstraint"); cap.MaxSize=Vector2.new(330,46); cap.MinSize=Vector2.new(180,46); cap.Parent=tools
local function button(x,w,label,action)
 local b=Instance.new("TextButton"); b.Size=UDim2.new(w,-4,1,0); b.Position=UDim2.new(x,2,0,0)
 b.BackgroundColor3=Color3.fromRGB(31,46,65); b.TextColor3=orange
 b.TextSize=15; b.TextWrapped=true; b.Font=Enum.Font.GothamBold; b.Text=label; b.Parent=tools; corner(b)
 b.Activated:Connect(function() station:FireServer(action) end)
end
button(0,.22,"◀","prev"); button(.22,.56,"Ir à frente","front"); button(.78,.22,"▶","next")
local seq=0
cue.OnClientEvent:Connect(function(message)
 seq+=1; local token=seq
 note.Text=message; note.Visible=true
 task.delay(3,function() if seq==token then note.Visible=false end end)
end)
local function render()
 local role=p:GetAttribute("Role") or "lobby"
 local phase=net:GetAttribute("Phase") or "waiting"
 local time=net:GetAttribute("Time") or 0
 local clock=string.format("%d:%02d",math.floor(time/60),time%60)
 local active=phase=="race" or phase=="prep"
 tools.Visible=role=="controller" and phase=="race"
 if active and role=="runner" then
  title.Text="CORREDOR • "..clock; title.TextColor3=blue
  msg.Text=phase=="prep" and "Prepare-se para correr!" or "Chegue ao final. Cuidado com as armadilhas!"
  detail.Text=string.format("Percurso %d/15  |  Checkpoint %d/5  |  Quedas %d",p:GetAttribute("Progress") or 0,p:GetAttribute("Checkpoint") or 0,p:GetAttribute("Deaths") or 0)
 elseif active and role=="controller" then
  title.Text="CONTROLADOR • "..clock; title.TextColor3=orange
  msg.Text=phase=="prep" and "Espere a largada!" or "Ative os botões verdes para impedir a fuga!"
  detail.Text=string.format("Estação %d/15  |  Ativações %d",p:GetAttribute("Station") or 1,p:GetAttribute("Activations") or 0)
 elseif active and role=="finished" then
  title.Text="VOCÊ CHEGOU! • "..clock; title.TextColor3=blue
  msg.Text=(p:GetAttribute("Rank") or 1).."º lugar"
  detail.Text="Aguarde os demais corredores."
 else
  title.Text="TRAP RUN"; title.TextColor3=Color3.fromRGB(240,245,255)
  msg.Text=(net:GetAttribute("Message") or "Carregando")..(time>0 and " • "..clock or "")
  detail.Text=active and "Você entra na próxima partida." or "Corra até a chegada ou controle as armadilhas."
 end
end
net.AttributeChanged:Connect(render); p.AttributeChanged:Connect(render); render()
