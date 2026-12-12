-- Set to the actual Creator Dashboard pass ID, never a place or product ID.
local P={Id=2121694597}
function P.owns(userId)
 if game:GetService("RunService"):IsStudio() then return true end
 if P.Id<=0 then return false end
 local ok,value=pcall(function() return game:GetService("MarketplaceService"):UserOwnsGamePassAsync(userId,P.Id) end)
 return ok and value==true
end
return P
