-- Creator-authorized complimentary access. Resolve an exact username once,
-- then permanently bind the entitlement to the Roblox numeric UserId.
local Players=game:GetService("Players")
local DSS=game:GetService("DataStoreService")
local RS=game:GetService("ReplicatedStorage")
local Pass=require(RS:WaitForChild("FreePass"))
local store=DSS:GetDataStore("BlankWilds_FreeEntitlements_v1")
local M={}
local grants={{key="grant_001",username="carlaolegalzao"},{key="grant_002",username="eunascifeio"}}
local resolved={}
local function resolve(grant)
 if resolved[grant.key] then return resolved[grant.key] end
 local ok,value=pcall(function()
  return store:GetAsync(grant.key)
 end)
 if not ok then return nil end
 if type(value)=="number" and value>0 then resolved[grant.key]=value; return value end
 -- Roblox supplies the exact account identity, never a display name or client input.
 local found,id=pcall(function() return Players:GetUserIdFromNameAsync(grant.username) end)
 if not found or type(id)~="number" or id<=0 then return nil end
 local saved,pinned=pcall(function()
  return store:UpdateAsync(grant.key,function(old)
   if type(old)=="number" and old>0 then return old end
   return id
  end)
 end)
 if saved and type(pinned)=="number" and pinned>0 then resolved[grant.key]=pinned; return pinned end
 return nil
end
function M.owns(userId)
 if Pass.owns(userId) then return true end
 for _,grant in ipairs(grants) do
  if resolve(grant)==userId then return true end
 end
 return false
end
-- Resolve at startup, even before the recipient first enters.
task.spawn(function()
 for _,grant in ipairs(grants) do resolve(grant) end
end)
return M
