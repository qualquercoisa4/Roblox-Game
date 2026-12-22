local R={Version=4,Half=32}
function R.quota(size) return ({Small=1,Medium=2,Large=4,Colossal=6})[size] or 1 end
local accessories={"trail_boots","excavation_gloves","old_cloak"}
function R.loot(rng,count)
 local out={}; local guaranteed=rng:NextInteger(1,count)
 for i=1,count do
  local slots=table.create(27,false)
  local pool={{"wood",3,9},{"stone",5,13},{"iron_bar",1,4},{"fur",1,4},{"leather",1,3},{"torch",2,5},{"coal",2,6},{"hare_cooked",1,3}}
  for j=1,rng:NextInteger(3,5) do
   local idx=rng:NextInteger(1,#pool); local a=table.remove(pool,idx)
   slots[j]={id=a[1],n=rng:NextInteger(a[2],a[3])}
  end
  slots[7]={id="patches",n=rng:NextInteger(2,5)}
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
 if site.design==2 then return site.x,0,site.z+51 end
 return site.x-6.4,0,site.z+23
end
-- Each record uses a real craftable piece, aligned on the shared 12.8-stud module.
function R.blueprint()
 local result={}
 local function add(key,kind,x,y,z,angle) result[#result+1]={key=key,kind=kind,x=x,y=y,z=z,angle=angle or 0} end
 local step=12.8; local edge=31.64
 for i=-2,2 do for j=-2,2 do
  add("floor:"..i..":"..j,"stone_foundation",i*step,-2.8,j*step)
  add("roof:"..i..":"..j,"stone_roof",i*step,11.2,j*step)
 end end
 for i=-2,2 do
  add("north:"..i,"stone_wall",i*step,0,-edge)
  add("south:"..i,if i==0 then "stone_doorframe" else "stone_wall",i*step,0,edge)
  add("west:"..i,"stone_wall",-edge,0,i*step,math.pi/2)
  add("east:"..i,"stone_wall",edge,0,i*step,math.pi/2)
 end
 -- Two side chambers, a rear crypt and the central aisle; accessible doorways.
 for _,side in ipairs({-1,1}) do
  for j=-2,0 do
   add("partition:"..side..":"..j,if j==0 then "stone_doorframe" else "stone_wall",side*12.8,0,j*step,math.pi/2)
  end
  add("pillar:front:"..side,"stone_pillar",side*12.8,0,19.2)
  add("pillar:middle:"..side,"stone_pillar",side*5.7,0,5.6)
  add("pillar:back:"..side,"stone_pillar",side*5.7,0,-21)
  add("rear:"..side,"stone_wall",side*12.8,0,-12.8)
 end
 add("rearDoor","stone_doorframe",0,0,-12.8)
 -- Central approach descends to the surrounding snow (rise in local +Z, reversed).
 add("entranceStairs","stone_stairs",0,-11.2,38.4,math.pi)
 -- The masonry backing extends .36 studs and the handle has a .20 half-width.
 local outer,inner=edge-.56,step-.56
 for i,p in ipairs({{-outer,20,math.pi/2,"west:2"},{outer,20,-math.pi/2,"east:2"},
  {-inner,-9,math.pi/2,"partition:-1:-1"},{inner,-9,-math.pi/2,"partition:1:-1"},
  {-outer,-18,math.pi/2,"west:-1"},{outer,-18,-math.pi/2,"east:-1"},{0,-outer,0,"north:0"}}) do
  add("torch:"..i,"torch",p[1],4,p[2],p[3])
  result[#result].wall=p[4]
 end
 return result
end
R.ChestSpots={{-23,-21},{23,-21},{0,-24}}
R.SpawnSpots={{-21,6},{21,6},{-23,-9},{23,-9},{0,18},{0,-21},{-8,-4},{8,-4}}

return R
