local R=require("../src/world/CryptRules")
-- Check reachability from both sides of all six columns, including the far corners.
local function clear(x,z)
 for _,cx in ipairs({-39,1,41}) do
  if math.abs(x-cx)<5 and math.abs(math.abs(z)-35)<5 then return false end
 end
 return true
end
for x=-57,57,2 do for z=-55,55,2 do
 if not clear(x,z) then continue end
 local a,b=x,z
 for _,point in ipairs(R.homePath(x,z)) do
  local dx,dz=point[1]-a,point[2]-b
  local steps=math.max(1,math.ceil(math.sqrt(dx*dx+dz*dz)))
  for i=1,steps do assert(clear(a+dx*i/steps,b+dz*i/steps)) end
  a,b=point[1],point[2]
 end
 assert(a==-14 and b==0)
end end
print("Mummy return paths clear all six columns")
