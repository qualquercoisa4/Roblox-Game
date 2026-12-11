local C=require("../src/world/CaveLayout")
local c=C.new(12345,512)
assert(c.spacing>=28 and c.spacing<=46)
for x=-5,30 do for z=-5,30 do
 local a,b=x,z
 for _=1,100 do
  local nx,nz=c:parent(a,b)
  if a==c.rootX and b==c.rootZ then break end
  assert(math.abs(nx-c.rootX)+math.abs(nz-c.rootZ)<math.abs(a-c.rootX)+math.abs(b-c.rootZ))
  a,b=nx,nz
 end
 assert(a==c.rootX and b==c.rootZ)
end end
local a,b=c:sample(5,7)
assert(a==a and b>=.04)
local d=C.new(12345,512)
local f,h=d:sample(5,7)
assert(a==f and b==h)
local hub=c:hub(2,2)
assert(hub and hub.x>=34 and hub.x<=45 and hub.z>=34 and hub.z<=45)
print("Cave layout tests passed")
