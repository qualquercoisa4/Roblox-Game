local Players=game:GetService("Players")
local A=require(script.Parent:WaitForChild("Atelier"))
local cache=setmetatable({},{__mode="k"})
local S={}
function S.selected(player,category,base)
 if not player then return nil end
 local token=player:GetAttribute("WildsCosmetics") or ""
 local cached=cache[player]
 if not cached or cached.token~=token then cached={token=token,slots=A.visualSlots(token)}; cache[player]=cached end
 return cached.slots[tostring(category)..":"..base]
end
function S.creature(model,base)
 local owner=model:GetAttribute("OwnerUserId")
 local viewer=if type(owner)=="number" then Players:GetPlayerByUserId(owner) else Players.LocalPlayer
 return S.selected(viewer,4,base)
end
return S
