local CAS=game:GetService("ContextActionService")
local UIS=game:GetService("UserInputService")
local p=game:GetService("Players").LocalPlayer
local RS=game:GetService("ReplicatedStorage")
local remote=RS:WaitForChild("SurvivalEvent")
local Language=require(RS:WaitForChild("Language"))
local HUD=require(RS:WaitForChild("HUDLayout"))
local held=false
local gui=Instance.new("ScreenGui"); gui.Name="SprintHUD"; gui.ResetOnSpawn=false; gui.DisplayOrder=13; gui.Parent=p:WaitForChild("PlayerGui")
local b=Instance.new("TextButton"); b.Name="SprintButton"; b.Size=UDim2.fromOffset(46,42); b.AnchorPoint=Vector2.new(1,1); b.Font=Enum.Font.GothamBold; b.TextSize=11; b.TextColor3=Color3.fromRGB(246,236,213); b.BackgroundColor3=Color3.fromRGB(35,65,56); b.BackgroundTransparency=.12; b.TextWrapped=false; b.BorderSizePixel=0; b.Parent=gui
local corner=Instance.new("UICorner"); corner.CornerRadius=UDim.new(0,9); corner.Parent=b
local stroke=Instance.new("UIStroke"); stroke.Color=Color3.fromRGB(89,120,105); stroke.Parent=b
local function ready()
 return workspace:GetAttribute("WorldReady")==true and p:GetAttribute("WildsSpawnReady")==true and not p:GetAttribute("WildsInventoryOpen") and not p:GetAttribute("WildsAchievementsOpen") and not p:GetAttribute("WildsMenuOpen") and not p:GetAttribute("WildsMapOpen") and not p:GetAttribute("WildsTransition")
end
local function change(value)
 if value~=held then held=value; remote:FireServer("sprint",value) end
 b.BackgroundColor3=if held then Color3.fromRGB(84,119,77) else Color3.fromRGB(35,65,56)
end
local function update()
 b.Position=UDim2.new(1,-12,1,-HUD.controlBottom(gui.AbsoluteSize.Y)); b.Visible=UIS.TouchEnabled and ready(); b.Text=Language.text("Correr")
 if not ready() then change(false) end
end
CAS:BindAction("WildsSprint",function(_,state)
 if state==Enum.UserInputState.Begin then if ready() then change(true) end
 elseif state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel then change(false) end
 return Enum.ContextActionResult.Pass
end,false,Enum.KeyCode.LeftShift,Enum.KeyCode.ButtonL3)
local touch
b.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.Touch and ready() then touch=input; change(true) end end)
UIS.InputEnded:Connect(function(input) if input==touch then touch=nil; change(false) end end)
for _,a in ipairs({"WildsSpawnReady","WildsInventoryOpen","WildsAchievementsOpen","WildsMenuOpen","WildsTransition","WildsMapOpen","WildsLanguageRevision"}) do p:GetAttributeChangedSignal(a):Connect(update) end
workspace:GetAttributeChangedSignal("WorldReady"):Connect(update)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
p.CharacterRemoving:Connect(function() touch=nil; change(false) end)
update()
