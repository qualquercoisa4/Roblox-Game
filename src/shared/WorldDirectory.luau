local MS=game:GetService("MemoryStoreService")
local map=MS:GetSortedMap("WildsSessions_v3")
local Difficulty=require(game:GetService("ReplicatedStorage"):WaitForChild("DifficultyRules"))
local D={}
local reservations=MS:GetHashMap("WildsReservations_v3")
function D.reserve(private,v) local ok=pcall(function() reservations:SetAsync(private,v,120) end); return ok end
function D.reservation(private) local ok,v=pcall(function() return reservations:GetAsync(private) end); return if ok then v else nil end
function D.settings(v)
 v=type(v)=="table" and v or {}
 local mode=if v.mode=="PvP" or v.mode=="PvE" then v.mode else "N/"
 local access=if v.access=="Public" or v.access=="Friends" then v.access else "Invited"
 local ids={}
 if type(v.invites)=="table" then for _,id in ipairs(v.invites) do if type(id)=="number" and id>0 and id%1==0 and #ids<20 and not table.find(ids,id) then table.insert(ids,id) end end end
 return {mode=mode,access=access,invites=ids,difficulty=Difficulty.normalize(v.difficulty)}
end
function D.allowed(p,owner,s)
 if p.UserId==owner then return true end
 s=D.settings(s)
 if s.mode=="N/" then return false end
 if table.find(s.invites,p.UserId) or s.access=="Public" then return true end
 if s.access=="Friends" then local ok,result=pcall(function() return p:IsFriendsWith(owner) end); return ok and result end
 return false
end
local function key(owner,id) return tostring(owner)..":"..id end
function D.get(owner,id)
 local ok,v=pcall(function() return map:GetAsync(key(owner,id)) end); return if ok and v and not v.closed then v else nil
end
function D.publish(owner,id,v)
 pcall(function() map:SetAsync(key(owner,id),v,45,os.time()) end)
end
function D.remove(owner,id,job)
 pcall(function() map:UpdateAsync(key(owner,id),function(v) if v and v.job==job then v.count=5; v.closed=true; return v end; return nil end,1) end)
end
function D.list(p)
 local ok,rows=pcall(function() return map:GetRangeAsync(Enum.SortDirection.Descending,100) end)
 if not ok then return nil end
 local out={}
 for _,row in ipairs(rows) do local v=row.value
  if v and not v.closed and v.owner~=p.UserId and D.allowed(p,v.owner,v.settings) then table.insert(out,{id=v.id,owner=v.owner,name=v.name,mode=v.settings.mode,difficulty=Difficulty.normalize(v.settings.difficulty),count=v.count,max=5}) end
 end
 return out
end
return D
