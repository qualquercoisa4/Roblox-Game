local RS=game:GetService("ReplicatedStorage")
local UI=require(RS:WaitForChild("WildsUI"))
local Art=require(RS:WaitForChild("ShortcutArt"))
local UIS=game:GetService("UserInputService")
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local p=Players.LocalPlayer
local Motion=require(RS:WaitForChild("InterfaceMotion"))
local event=RS:WaitForChild("FreeModeEvent")
local Language=require(RS:WaitForChild("Language"))
local HUD=require(RS:WaitForChild("HUDLayout"))
local gui=Instance.new("ScreenGui"); gui.Name="FreeModeHUD"; gui.ResetOnSpawn=false; gui.DisplayOrder=28; gui.Parent=p:WaitForChild("PlayerGui")
local function button(parent,txt,size,pos)
 local b=Instance.new("TextButton"); b.Text=txt; b.Size=size; b.Position=pos; b.TextColor3=UI.cream; b.BackgroundColor3=UI.tile; b.Font=UI.action; b.TextSize=12; b.BorderSizePixel=0; b.Parent=parent
 UI.square(b); Motion.button(b); return b
end
local terminal=button(gui,"Terminal [T]",UDim2.fromOffset(104,28),UDim2.new(.5,-52,0,64))
Art.attach(terminal,"terminal","inline",0,13)
local fly=button(gui,"Voar [V]",UDim2.fromOffset(64,42),UDim2.new(0,66,1,-116)); fly.AnchorPoint=Vector2.new(0,1)
local function layoutFlightButton()
 if UIS.TouchEnabled then
  terminal.Text="Terminal"; terminal.TextSize=11; terminal.Size=UDim2.fromOffset(74,26); terminal.Position=UDim2.new(.5,-37,0,30)
  fly.TextSize=10; fly.Size=UDim2.fromOffset(52,34)
  fly.Position=UDim2.new(0,12,1,-math.max(204,HUD.controlBottom(gui.AbsoluteSize.Y)+88))
 else
  fly.Position=UDim2.new(0,140,1,-math.max(160,HUD.controlBottom(gui.AbsoluteSize.Y)+44))
 end
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutFlightButton); layoutFlightButton()
local up=button(gui,"Subir",UDim2.fromOffset(53,42),UDim2.new(1,-65,1,-151))
local down=button(gui,"Descer",UDim2.fromOffset(53,42),UDim2.new(1,-124,1,-151))
local panel=Instance.new("Frame"); panel.Size=UDim2.new(1,-24,1,-24); panel.Position=UDim2.fromOffset(12,12); panel.BackgroundColor3=UI.ink; panel.BorderSizePixel=0; panel.Active=true; panel.Visible=false; panel.Parent=gui
local title=button(panel,"TERMINAL · /help",UDim2.new(1,-96,0,34),UDim2.fromOffset(5,5)); title.Active=false
local close=button(panel,"Fechar",UDim2.fromOffset(80,34),UDim2.new(1,-85,0,5))
local entry=Instance.new("TextBox"); entry.Size=UDim2.new(1,-98,0,38); entry.Position=UDim2.fromOffset(5,44); entry.BackgroundColor3=UI.recess; entry.TextColor3=Color3.fromRGB(247,239,218); entry.TextSize=15; entry.Font=Enum.Font.Code; entry.BorderSizePixel=0; entry.TextXAlignment=Enum.TextXAlignment.Left; entry.Text=""; entry.PlaceholderText="/help"; entry.ClearTextOnFocus=false; entry.Parent=panel
local send=button(panel,"Executar",UDim2.fromOffset(84,38),UDim2.new(1,-89,0,44))
local scroll=Instance.new("ScrollingFrame"); scroll.Size=UDim2.new(1,-10,1,-92); scroll.Position=UDim2.fromOffset(5,87); scroll.BackgroundTransparency=1; scroll.ScrollBarThickness=5; scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y; scroll.CanvasSize=UDim2.new(); scroll.Parent=panel
local out=Instance.new("TextLabel"); out.Size=UDim2.new(1,-12,0,0); out.AutomaticSize=Enum.AutomaticSize.Y; out.TextWrapped=true; out.TextXAlignment=Enum.TextXAlignment.Left; out.TextYAlignment=Enum.TextYAlignment.Top; out.TextColor3=Color3.fromRGB(225,232,213); out.Font=Enum.Font.Code; out.TextSize=14; out.BackgroundTransparency=1; out.Text="Digite /help para consultar os comandos."; out.Parent=scroll
local history={}; local cursor=1; local open=false
local function ready() return workspace:GetAttribute("WorldReady")==true and p:GetAttribute("WildsSpawnReady")==true and not p:GetAttribute("WildsTransition") end
local function free() return workspace:GetAttribute("WildsFreeWorld")==true and p:GetAttribute("WildsGameMode")=="free" end
local function blocked() return not free() or not ready() or p:GetAttribute("WildsMenuOpen") or p:GetAttribute("WildsMapOpen") or p:GetAttribute("WildsInventoryOpen") or p:GetAttribute("WildsAchievementsOpen") end
local function show(value)
 if value and blocked() then return end
 if value and not open then Motion.enter(panel) end
 open=value; panel.Visible=value; gui.DisplayOrder=if value then 60 else 28; p:SetAttribute("WildsTerminalOpen",value)
 if value and not UIS.TouchEnabled then entry:CaptureFocus() elseif not value then entry:ReleaseFocus() end
end
local function write(s)
 out.Text=(out.Text.."\n"..tostring(s)):sub(-24000)
 task.defer(function() scroll.CanvasPosition=Vector2.new(0,math.max(0,out.AbsoluteSize.Y-scroll.AbsoluteWindowSize.Y)) end)
end
local function submit()
 if not open or blocked() then return end
 local value=entry.Text:match("^%s*(.-)%s*$"); if value=="" then return end
 if #value>180 then write("Comando muito longo."); return end
 table.insert(history,value); if #history>80 then table.remove(history,1) end; cursor=#history+1; entry.Text=""
 write("> "..value); event:FireServer("command",value)
end
terminal.Activated:Connect(function() show(not open) end); close.Activated:Connect(function() show(false) end); send.Activated:Connect(submit)
entry.FocusLost:Connect(function(enter) if enter then submit() end end)
fly.Activated:Connect(function() if not blocked() then event:FireServer("flight") end end)
event.OnClientEvent:Connect(function(action,msg,clear) if action=="result" then if clear then out.Text="" elseif msg and msg~="" then write(msg) end end end)
UIS.InputBegan:Connect(function(input,processed)
 if open then
  if input.KeyCode==Enum.KeyCode.Escape then show(false)
  elseif input.KeyCode==Enum.KeyCode.Up or input.KeyCode==Enum.KeyCode.Down then cursor=math.clamp(cursor+(if input.KeyCode==Enum.KeyCode.Up then -1 else 1),1,#history+1); entry.Text=history[cursor] or ""; entry.CursorPosition=#entry.Text+1 end
  return
 end
 if processed or UIS:GetFocusedTextBox() or blocked() then return end
 if input.KeyCode==Enum.KeyCode.T then show(true) elseif input.KeyCode==Enum.KeyCode.V and p:GetAttribute("WildsGameMode")=="free" then event:FireServer("flight") end
end)
local upTouch,downTouch
up.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch then upTouch=i end end)
down.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.Touch then downTouch=i end end)
UIS.InputEnded:Connect(function(i) if i==upTouch then upTouch=nil end; if i==downTouch then downTouch=nil end end)
local controls
task.spawn(function() local ok,c=pcall(function() return require(p:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule")):GetControls() end); if ok then controls=c end end)
local acc=0
Run.RenderStepped:Connect(function(dt)
 if open and blocked() then show(false) end
 local visible=not blocked() and not open
 local free=free(); local flying=p:GetAttribute("WildsFlying")==true
 terminal.Visible=visible and free; fly.Visible=visible and free and UIS.TouchEnabled; fly.Text=Language.text(if flying then "Pousar" else "Voar")
 up.Visible=visible and free and flying and UIS.TouchEnabled; down.Visible=up.Visible
 acc+=dt; if acc<.1 or not flying or not free then return end; acc=0
 local dir=Vector3.zero; local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
 if visible and h then
  local move=h.MoveDirection
  if controls and workspace.CurrentCamera then local input=controls:GetMoveVector(); local cf=workspace.CurrentCamera.CFrame; local look=Vector3.new(cf.LookVector.X,0,cf.LookVector.Z); local right=Vector3.new(cf.RightVector.X,0,cf.RightVector.Z); if look.Magnitude>.01 and right.Magnitude>.01 then move=right.Unit*input.X-look.Unit*input.Z end end
  local y=(if upTouch or UIS:IsKeyDown(Enum.KeyCode.Space) then 1 else 0)-(if downTouch or UIS:IsKeyDown(Enum.KeyCode.LeftControl) then 1 else 0)
  dir=Vector3.new(move.X,y,move.Z); if dir.Magnitude>1 then dir=dir.Unit end
 end
 event:FireServer("flightInput",dir,UIS:IsKeyDown(Enum.KeyCode.LeftShift))
end)
local function modeChanged()
 if not free() then show(false); terminal.Visible=false; fly.Visible=false; up.Visible=false; down.Visible=false; upTouch=nil; downTouch=nil end
end
p:GetAttributeChangedSignal("WildsGameMode"):Connect(modeChanged)
workspace:GetAttributeChangedSignal("WildsFreeWorld"):Connect(modeChanged)
modeChanged()
p.CharacterRemoving:Connect(function() show(false); upTouch=nil; downTouch=nil end)
Language.bind(gui)
