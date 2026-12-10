
-- Trap Run 0.2.1 | one objective and role-specific controls
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local UIS=game:GetService("UserInputService")
local TweenService=game:GetService("TweenService")
local p=Players.LocalPlayer
local net=RS:WaitForChild("TrapRun")
local station=net:WaitForChild("Station")
local cue=net:WaitForChild("Cue")
local look=net:WaitForChild("Look")
look.OnClientEvent:Connect(function(dir)
 task.defer(function()
  local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  local camera=workspace.CurrentCamera
  if root and camera then
   local target=root.Position+Vector3.new(0,2,0)
   camera.CFrame=CFrame.lookAt(target-dir*14+Vector3.new(0,7,0),target+dir*5)
  end
 end)
end)
local gui=Instance.new("ScreenGui")
gui.Name="TrapRunHUD"; gui.ResetOnSpawn=false; gui.IgnoreGuiInset=false; gui.Parent=p:WaitForChild("PlayerGui")
local white=Color3.fromRGB(247,249,255)
local dark=Color3.fromRGB(25,34,48)
local blue=Color3.fromRGB(60,160,235)
local green=Color3.fromRGB(28,146,87)
local orange=Color3.fromRGB(255,187,70)
local function round(o,r) local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r or 8); c.Parent=o end
local function panel(name,anchor,position,size)
 local f=Instance.new("Frame"); f.Name=name; f.AnchorPoint=anchor; f.Position=position; f.Size=size
 f.BackgroundTransparency=1; f.Parent=gui; return f
end
local function label(parent,name,pos,size,sz)
 local l=Instance.new("TextLabel"); l.Name=name; l.Position=pos; l.Size=size; l.Text=""
 l.BackgroundTransparency=1; l.TextColor3=white; l.TextSize=sz; l.TextWrapped=true
 l.Font=Enum.Font.GothamBold; l.TextStrokeTransparency=.4; l.Parent=parent; return l
end
local function button(parent,name,pos,size,caption,action,color)
 local b=Instance.new("TextButton"); b.Name=name; b.Position=pos; b.Size=size; b.Text=caption
 b.TextColor3=white; b.TextSize=15; b.Font=Enum.Font.GothamBold; b.TextWrapped=true
 b.BackgroundColor3=color or dark; b.AutoButtonColor=true; b.Parent=parent; round(b)
 b.Activated:Connect(function() station:FireServer(action) end)
 return b
end
local function maxSize(f,w,h)
 local c=Instance.new("UISizeConstraint"); c.MaxSize=Vector2.new(w,h); c.Parent=f
end
local top=panel("Objective",Vector2.new(.5,0),UDim2.new(.5,0,0,5),UDim2.new(.78,0,0,48))
maxSize(top,350,48)
local title=label(top,"Role",UDim2.fromScale(0,0),UDim2.new(1,0,0,23),18)
local goal=label(top,"Goal",UDim2.fromOffset(0,23),UDim2.new(1,0,0,25),14)
local note=label(gui,"Feedback",UDim2.new(.2,0,.17,0),UDim2.new(.6,0,0,26),16)
note.Visible=false; note.TextColor3=Color3.fromRGB(129,255,176)
local flash=Instance.new("Frame")
flash.Name="ImpactFeedback"; flash.Size=UDim2.fromScale(1,1); flash.BackgroundColor3=Color3.fromRGB(255,25,35); flash.BackgroundTransparency=1; flash.BorderSizePixel=0; flash.ZIndex=1; flash.Active=false; flash.Parent=gui
note.ZIndex=3
local flashTween
local training=panel("Practice",Vector2.new(.5,.5),UDim2.fromScale(.5,.44),UDim2.new(.73,0,0,112))
maxSize(training,300,112)
training.BackgroundColor3=dark; training.BackgroundTransparency=.1; round(training)
local trainingTitle=label(training,"Title",UDim2.fromOffset(0,4),UDim2.new(1,0,0,25),16)
trainingTitle.Text="Treino individual"
local br=button(training,"Runner",UDim2.new(0,8,0,35),UDim2.new(1,-16,0,31),"Correr","practiceRunner",blue)
local bc=button(training,"Controller",UDim2.new(0,8,0,73),UDim2.new(1,-16,0,31),"Ativar armadilhas","practiceController",green)
local tools=panel("Controller",Vector2.new(.5,1),UDim2.new(.5,0,1,-16),UDim2.new(.52,0,0,82))
maxSize(tools,300,82)
local trap=label(tools,"Trap",UDim2.fromScale(0,0),UDim2.new(1,0,0,24),14)
local prev=button(tools,"Prev",UDim2.new(0,0,0,28),UDim2.new(.18,-3,0,50),"‹","prev")
local fire=button(tools,"Activate",UDim2.new(.18,0,0,28),UDim2.new(.64,0,0,50),"ATIVAR","activate",green)
local nextButton=button(tools,"Next",UDim2.new(.82,3,0,28),UDim2.new(.18,-3,0,50),"›","next")
local leave=button(gui,"LeavePractice",UDim2.new(1,-91,0,5),UDim2.fromOffset(83,29),"Sair treino","leave")
leave.TextSize=12
local seq=0
cue.OnClientEvent:Connect(function(message,kind)
 seq+=1; local token=seq
 note.Text=message; note.Visible=true
 note.TextColor3=kind=="danger" and Color3.fromRGB(255,104,104) or kind=="push" and Color3.fromRGB(129,216,255) or kind=="fall" and Color3.fromRGB(255,213,120) or Color3.fromRGB(129,255,176)
 if flashTween then flashTween:Cancel() end
 if kind=="danger" or kind=="push" then
  flash.BackgroundColor3=kind=="danger" and Color3.fromRGB(255,25,35) or Color3.fromRGB(49,150,255)
  flash.BackgroundTransparency=kind=="danger" and .83 or .93
  flashTween=TweenService:Create(flash,TweenInfo.new(.38),{BackgroundTransparency=1}); flashTween:Play()
 else flash.BackgroundTransparency=1 end
 task.delay(kind=="danger" and 2.2 or 1.6,function() if seq==token then note.Visible=false end end)
end)
local function render()
 local role=p:GetAttribute("Role") or "lobby"
 local phase=net:GetAttribute("Phase") or "waiting"
 local time=net:GetAttribute("Time") or 0
 local clock=string.format("%d:%02d",math.floor(time/60),time%60)
 local active=phase=="race" or phase=="prep"
 local solo=net:GetAttribute("Training")==true
 training.Visible=phase=="waiting" and #Players:GetPlayers()==1
 tools.Visible=role=="controller" and phase=="race"
 leave.Visible=solo and active and role~="lobby"
 if active and role=="runner" then
  title.Text=(phase=="prep" and "CORREDOR  •  "..time or "CORREDOR  •  "..clock)
  title.TextColor3=white
  goal.Text=phase=="prep" and "Vermelho: perigo. Azul: empurrão." or "Chegue ao final. Evite o vermelho."
 elseif active and role=="controller" then
  title.Text="CONTROLADOR  •  "..(phase=="prep" and tostring(time) or clock)
  title.TextColor3=orange
  goal.Text=phase=="prep" and "Espere a largada!" or "Ative quando o corredor passar."
  local n=p:GetAttribute("Station") or 1
  trap.Text=tostring(n).."/15"
  local cd=p:GetAttribute("TrapCooldown") or 0
  local near=p:GetAttribute("TrapNear")==true
  fire.Text=cd>0 and (cd.."s") or (near and "ATIVAR" or "VÁ AO BOTÃO")
  fire.BackgroundColor3=cd==0 and near and green or dark
  fire.Active=cd==0 and near; fire.AutoButtonColor=fire.Active
 elseif active and role=="finished" then
  title.Text="VOCÊ CHEGOU!"; title.TextColor3=white; goal.Text="Aguarde os demais."
 else
  title.Text="TRAP RUN"; title.TextColor3=white
  if phase=="waiting" then goal.Text="Escolha um modo de treino."
  elseif phase=="intermission" then goal.Text="Próxima corrida em "..time.."s"
  elseif phase=="results" then goal.Text=net:GetAttribute("Message") or ""
  else goal.Text="Aguarde a próxima partida." end
 end
end
UIS.InputBegan:Connect(function(input,processed)
 if processed or not tools.Visible then return end
 if input.KeyCode==Enum.KeyCode.E or input.KeyCode==Enum.KeyCode.ButtonX then
  if fire.Active then station:FireServer("activate") end
 elseif input.KeyCode==Enum.KeyCode.Q then station:FireServer("prev")
 elseif input.KeyCode==Enum.KeyCode.R then station:FireServer("next") end
end)
net.AttributeChanged:Connect(render); p.AttributeChanged:Connect(render)
Players.PlayerAdded:Connect(render); Players.PlayerRemoving:Connect(function() task.defer(render) end)
render()
