local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local SFX=require(RS:WaitForChild("WildsSFX"))
local gui=player:WaitForChild("PlayerGui")
local wired=setmetatable({}, {__mode="k"})
local function bind(o)
 if not o:IsA("GuiButton") or wired[o] then return end
 wired[o]=true
 o.Activated:Connect(function()
  if o.Active and not o:GetAttribute("WildsSpecialSFX") then SFX.play("click") end
 end)
end
gui.DescendantAdded:Connect(bind)
for _,o in ipairs(gui:GetDescendants()) do bind(o) end
if not RS:FindFirstChild("Items") then return end -- lobby only needs menu clicks
local remote=RS:WaitForChild("SurvivalEvent")
remote.OnClientEvent:Connect(function(kind,key,at) if kind=="sfx" and type(key)=="string" then SFX.play(key,at) end end)
local function onCharacter(c)
 local h=c:WaitForChild("Humanoid",10); if not h or player.Character~=c then return end
 local hp=h.Health
 h.HealthChanged:Connect(function(n)
  if n<hp and player.Character==c then SFX.play(if n<=0 then "heavy" else "hit") end
  hp=n
 end)
end
player.CharacterAdded:Connect(onCharacter)
if player.Character then task.spawn(onCharacter,player.Character) end
