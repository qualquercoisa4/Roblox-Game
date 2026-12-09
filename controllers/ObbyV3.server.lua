local Players = game:GetService("Players")
local course = workspace:WaitForChild("ObbyV3")
local pads = course:WaitForChild("Checkpoints")
local hazards = course:WaitForChild("Hazards")
local function setup(player)
 local stats = Instance.new("Folder")
 stats.Name = "leaderstats"
 local stage = Instance.new("IntValue")
 stage.Name = "Fase"
 stage.Value = 0
 stage.Parent = stats
 local wins = Instance.new("IntValue")
 wins.Name = "Vitorias"
 wins.Parent = stats
 stats.Parent = player
 local function respawn(character)
  local root = character:WaitForChild("HumanoidRootPart", 10)
  local pad = stage.Value > 0 and pads:FindFirstChild("CP"..stage.Value) or workspace.StartSpawn
  if root and pad and character.Parent then
   character:PivotTo(pad.CFrame + Vector3.new(0,4,0))
  end
 end
 player.CharacterAdded:Connect(respawn)
 if player.Character then task.spawn(respawn,player.Character) end
end
local function getPlayer(hit)
 local model = hit:FindFirstAncestorOfClass("Model")
 return model and Players:GetPlayerFromCharacter(model)
end
for _,pad in ipairs(pads:GetChildren()) do
 local number = tonumber(string.match(pad.Name,"%d+"))
 pad.Touched:Connect(function(hit)
  local player = getPlayer(hit)
  local stats = player and player:FindFirstChild("leaderstats")
  local stage = stats and stats:FindFirstChild("Fase")
  if stage and number == stage.Value + 1 then
   stage.Value = number
   if number == 8 then stats.Vitorias.Value += 1 end
  end
 end)
end
for _,hazard in ipairs(hazards:GetChildren()) do
 hazard.Touched:Connect(function(hit)
  local model = hit:FindFirstAncestorOfClass("Model")
  local hum = model and model:FindFirstChildOfClass("Humanoid")
  if hum then hum.Health = 0 end
 end)
end
Players.PlayerAdded:Connect(setup)
for _,player in ipairs(Players:GetPlayers()) do task.spawn(setup,player) end
print("OBBY V3 SERVER READY")
