-- Server-only entry point for future summon handlers. Capture once at spawn.
local Players=game:GetService("Players")
local Difficulty=require(game:GetService("ReplicatedStorage"):WaitForChild("DifficultyRules"))
local B={}
function B.capture(baseHealth,baseDamage)
 return Difficulty.bossSnapshot(workspace:GetAttribute("WildsDifficulty"),baseHealth,baseDamage,#Players:GetPlayers())
end
function B.apply(model,baseHealth,baseDamage)
 local s=B.capture(baseHealth,baseDamage)
 model:SetAttribute("BossPlayers",s.players); model:SetAttribute("BossDifficulty",s.difficulty)
 model:SetAttribute("MaxHealth",s.maxHealth); model:SetAttribute("Health",s.maxHealth); model:SetAttribute("BossDamage",s.damage)
 local hum=model:FindFirstChildOfClass("Humanoid")
 if hum then hum.MaxHealth=s.maxHealth; hum.Health=s.maxHealth end
 return s
end
return B
