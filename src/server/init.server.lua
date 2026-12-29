local Players = game:GetService("Players")
-- The organism is a 2D entity; do not spawn the Roblox humanoid.
Players.CharacterAutoLoads = false
Players.PlayerAdded:Connect(function(player)
    player:SetAttribute("ZavolutionPhase", "Intro")
end)
