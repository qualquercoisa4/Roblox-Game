local CAS=game:GetService("ContextActionService")
local p=game:GetService("Players").LocalPlayer
local RS=game:GetService("ReplicatedStorage")
local remote=RS:WaitForChild("SurvivalEvent")
local Language=require(RS:WaitForChild("Language"))
local held=false
local function ready()
 return workspace:GetAttribute("WorldReady")==true and p:GetAttribute("WildsSpawnReady")==true and not p:GetAttribute("WildsInventoryOpen") and not p:GetAttribute("WildsAchievementsOpen") and not p:GetAttribute("WildsMenuOpen") and not p:GetAttribute("WildsMapOpen") and not p:GetAttribute("WildsTransition")
end
local function change(value)
 if value~=held then held=value; remote:FireServer("sprint",value) end
end
CAS:BindAction("WildsSprint",function(_,state)
 if state==Enum.UserInputState.Begin then if ready() then change(true) end
 elseif state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel then change(false) end
 return Enum.ContextActionResult.Pass
end,true,Enum.KeyCode.LeftShift,Enum.KeyCode.ButtonL3)
CAS:SetTitle("WildsSprint",Language.text("Correr"))
CAS:SetPosition("WildsSprint",UDim2.new(1,-150,1,-215))
for _,a in ipairs({"WildsSpawnReady","WildsInventoryOpen","WildsAchievementsOpen","WildsMenuOpen","WildsTransition","WildsMapOpen"}) do p:GetAttributeChangedSignal(a):Connect(function() if not ready() then change(false) end end) end
p:GetAttributeChangedSignal("WildsLanguageRevision"):Connect(function() CAS:SetTitle("WildsSprint",Language.text("Correr")) end)
p.CharacterRemoving:Connect(function() change(false) end)
