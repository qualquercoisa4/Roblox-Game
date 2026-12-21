-- Additive, deterministic region sites. Historic chunks are never selected.
local D={Version=2,RuinEvery=30}
function D.ruinCandidate(seed,cx,cz)
 local n=bit32.band(bit32.bxor(seed,cx*73856093,cz*19349663,937111),0x7fffffff)
 return math.floor((n*48271)%2147483647)%D.RuinEvery==0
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
