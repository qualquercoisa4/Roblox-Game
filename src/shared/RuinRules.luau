local R={Version=1}
function R.quota(size) return ({Small=1,Medium=2,Large=4,Colossal=6})[size] or 1 end
local accessories={"frost_charm","trail_boots","abissalite_lantern"}
function R.loot(rng,count)
 local out={}; local guaranteed=rng:NextInteger(1,count)
 for i=1,count do
  local slots=table.create(27,false)
  local pool={{"wood",3,9},{"stone",5,13},{"iron_bar",1,4},{"fur",1,4},{"leather",1,3},{"torch",2,5},{"coal",2,6},{"hare_cooked",1,3}}
  for j=1,rng:NextInteger(3,5) do
   local idx=rng:NextInteger(1,#pool); local a=table.remove(pool,idx)
   slots[j]={id=a[1],n=rng:NextInteger(a[2],a[3])}
  end
  if i==guaranteed or rng:NextNumber()<.38 then slots[8]={id=accessories[rng:NextInteger(1,#accessories)],n=1} end
  out[i]=slots
 end
 return out
end
-- Horizontal nearest site works even from a different world layer.
function R.nearest(sites,x,z)
 local best,dist=nil,math.huge
 for _,site in ipairs(sites) do
  local d=(site.x-x)^2+(site.z-z)^2
  if d<dist then best,dist=site,d end
 end
 return best,if best then math.sqrt(dist) else nil
end
function R.isTarget(token)
 return token=="ruins" or token=="ruin" or token=="ruinas" or token=="ruina" or token=="snow_ruins"
end
-- The entrance is on the positive-Z side of the ruin, clear of its roof.
function R.arrival(site)
 return site.x-6.4,0,site.z+23
end
return R
