-- Additive, deterministic region sites. Historic chunks are never selected.
local D={Version=4,RuinEvery=120,CacheDistance=6}
function D.quota(desertChunks)
 return if desertChunks<30 then 0 else math.max(1,math.floor(desertChunks/D.RuinEvery))
end
function D.farFromRuins(x,z,sites)
 for _,s in ipairs(sites) do
  if (x-s.x)^2+(z-s.z)^2<(64*D.CacheDistance)^2 then return false end
 end
 return true
end
function D.cryptQuota(size,ruins) return ruins.quota(size) end
function D.footprint(cx,cz,crypt)
 local out={}
 for x=cx-(if crypt then 1 else 0),cx+(if crypt then 4 else 0) do
  for z=cz-(if crypt then 1 else 0),cz+(if crypt then 1 else 0) do table.insert(out,{x,z}) end
 end
 return out
end
return D
