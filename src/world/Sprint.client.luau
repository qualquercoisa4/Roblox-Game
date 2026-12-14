local CAS=game:GetService("ContextActionService")
local UIS=game:GetService("UserInputService")
local p=game:GetService("Players").LocalPlayer
local RS=game:GetService("ReplicatedStorage")
local remote=RS:WaitForChild("SurvivalEvent")
local Language=require(RS:WaitForChild("Language"))
local HUD=require(RS:WaitForChild("HUDLayout"))
local held,crouch=false,false
local keys={}
local gui=Instance.new("ScreenGui"); gui.Name="SprintHUD"; gui.ResetOnSpawn=false; gui.DisplayOrder=13; gui.Parent=p:WaitForChild("PlayerGui")
local b=Instance.new("TextButton"); b.Name="SprintButton"; b.Size=UDim2.fromOffset(46,42); b.AnchorPoint=Vector2.new(0,1); b.Font=Enum.Font.GothamBold; b.TextSize=11; b.TextColor3=Color3.fromRGB(246,236,213); b.BackgroundColor3=Color3.fromRGB(35,65,56); b.BackgroundTransparency=.12; b.TextWrapped=false; b.BorderSizePixel=0; b.Parent=gui
local corner=Instance.new("UICorner"); corner.CornerRadius=UDim.new(0,9); corner.Parent=b
local stroke=Instance.new("UIStroke"); stroke.Color=Color3.fromRGB(89,120,105); stroke.Parent=b
local duck=b:Clone(); duck.Name="CrouchButton"; duck.Size=UDim2.fromOffset(66,42); duck.Parent=gui
local function ready()
 return workspace:GetAttribute("WorldReady")==true and p:GetAttribute("WildsSpawnReady")==true and not p:GetAttribute("WildsInventoryOpen") and not p:GetAttribute("WildsAchievementsOpen") and not p:GetAttribute("WildsMenuOpen") and not p:GetAttribute("WildsMapOpen") and not p:GetAttribute("WildsTerminalOpen") and not p:GetAttribute("WildsFlying") and not p:GetAttribute("WildsTransition")
end
local function setCrouch(value)
 if value~=crouch then crouch=value; remote:FireServer("crouch",value) end
 if value and held then held=false; remote:FireServer("sprint",false); b.BackgroundColor3=Color3.fromRGB(35,65,56) end
 duck.BackgroundColor3=if crouch then Color3.fromRGB(84,119,77) else Color3.fromRGB(35,65,56)
end
local function change(value)
 if value and crouch then setCrouch(false) end
 if value~=held then held=value; remote:FireServer("sprint",value) end
 b.BackgroundColor3=if held then Color3.fromRGB(84,119,77) else Color3.fromRGB(35,65,56)
end
local function update()
 local bottom=math.max(160,HUD.controlBottom(gui.AbsoluteSize.Y)+44)
 b.Size=UDim2.fromOffset(44,36); duck.Size=UDim2.fromOffset(57,36); b.TextSize=10; duck.TextSize=10
 b.Position=UDim2.new(0,12,1,-bottom); duck.Position=UDim2.new(0,62,1,-bottom); b.Visible=UIS.TouchEnabled and ready(); duck.Visible=b.Visible; b.Text=Language.text("Correr"); duck.Text=Language.text("Agachar")
 if not ready() then table.clear(keys); change(false); setCrouch(false) end
end
local function keyboard()
 if not ready() or UIS:GetFocusedTextBox() then change(false); setCrouch(false); return end
 local ctrl=keys[Enum.KeyCode.LeftControl] or keys[Enum.KeyCode.RightControl]
 local shift=keys[Enum.KeyCode.LeftShift] or keys[Enum.KeyCode.RightShift]
 if ctrl then change(false); setCrouch(true)
 else setCrouch(false); change(shift==true) end
end
-- Default PlayerModule camera bindings must not consume the movement modifiers.
-- Preserve text entry, inventory modifiers and creative flight while those modes are active.
local function hold(_,state,input)
 local active=ready() and not UIS:GetFocusedTextBox()
 local key=input and input.KeyCode
 if state==Enum.UserInputState.Cancel then
  table.clear(keys); change(false); setCrouch(false)
 elseif state==Enum.UserInputState.End then
  if key then keys[key]=nil end
  if active then keyboard() end
 elseif state==Enum.UserInputState.Begin and active and key then
  keys[key]=true; keyboard()
 end
 return if active then Enum.ContextActionResult.Sink else Enum.ContextActionResult.Pass
end
local priority=Enum.ContextActionPriority.High.Value+100
CAS:BindActionAtPriority("WildsKeyboardSprint",hold,false,priority,Enum.KeyCode.LeftShift,Enum.KeyCode.RightShift)
CAS:BindActionAtPriority("WildsKeyboardCrouch",hold,false,priority,Enum.KeyCode.LeftControl,Enum.KeyCode.RightControl)
CAS:BindAction("WildsSprint",function(_,state)
 if state==Enum.UserInputState.Begin then if ready() then change(true) end
 elseif state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel then change(false) end
 return Enum.ContextActionResult.Pass
end,false,Enum.KeyCode.ButtonL3)
b.Activated:Connect(function() if ready() then change(not held) end end)
duck.Activated:Connect(function() if ready() then setCrouch(not crouch) end end)
CAS:BindAction("WildsCrouch",function(_,state) if state==Enum.UserInputState.Begin and ready() then setCrouch(not crouch) end; return Enum.ContextActionResult.Pass end,false,Enum.KeyCode.ButtonB)
local function resetKeys() table.clear(keys); change(false); setCrouch(false) end
UIS.WindowFocusReleased:Connect(resetKeys)
UIS.TextBoxFocused:Connect(resetKeys)
for _,a in ipairs({"WildsSpawnReady","WildsInventoryOpen","WildsAchievementsOpen","WildsMenuOpen","WildsTransition","WildsMapOpen","WildsTerminalOpen","WildsFlying","WildsLanguageRevision"}) do p:GetAttributeChangedSignal(a):Connect(update) end
workspace:GetAttributeChangedSignal("WorldReady"):Connect(update)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
p.CharacterRemoving:Connect(resetKeys)
update()
