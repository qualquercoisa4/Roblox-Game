-- The office uses client-local avatar copies and a private cast.
local Players=game:GetService("Players")
Players.CharacterAutoLoads=false
local progress=Instance.new("RemoteEvent")
progress.Name="ZuspiciousProgress" progress.Parent=game:GetService("ReplicatedStorage")
local store=game:GetService("DataStoreService"):GetDataStore("ZuspiciousTraining_v1")
local function load(player)
    task.spawn(function()
        local ok,value=pcall(function() return store:GetAsync(tostring(player.UserId)) end)
        if player.Parent and ok and value==true then player:SetAttribute("ZuspiciousTutorialDone",true) end
    end)
end
Players.PlayerAdded:Connect(load)
for _,player in ipairs(Players:GetPlayers()) do load(player) end
progress.OnServerEvent:Connect(function(player)
    if player:GetAttribute("ZuspiciousTutorialDone")==true then return end
    player:SetAttribute("ZuspiciousTutorialDone",true)
    task.spawn(function()
        local ok,err=pcall(function() store:SetAsync(tostring(player.UserId),true) end)
        if not ok then warn("Training progress:",err) end
    end)
end)
