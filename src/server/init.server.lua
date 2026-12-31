local players=game:GetService("Players")
players.CharacterAutoLoads=false
-- Resolve Roblox's classic catalog faces independently of the R15 head.
-- Only a texture URI is replicated, never any instance from the catalog.
local assets=Instance.new("Folder")
assets.Name="CaseFaces"
assets.Parent=game:GetService("ReplicatedStorage")
for i,id in ipairs({20418658,31117267,23219981,147144644}) do
    task.spawn(function()
        local ok,asset=pcall(function() return game:GetService("InsertService"):LoadAsset(id) end)
        if not ok then warn("Case face unavailable",id) return end
        local face=asset:FindFirstChildWhichIsA("Decal",true)
        if face and face.Texture~="" then assets:SetAttribute("Face"..i,face.Texture) end
        asset:Destroy()
    end)
end
