local Layout=require("../src/shared/WorldLayout")
local H=require("../src/shared/GenerationHistory")
local M=require("../src/world/MineLayout")
local Items=require("../src/shared/Items")
for _,id in ipairs({"old_lantern","sand_bag","frog_amulet","ice_skates"}) do
 assert(Items.Definitions[id].kind=="accessory" and Items.Definitions[id].max==1)
end
for _,width in ipairs({4096,8192,16384}) do
 local r={seed=12345,width=width,layout=Layout.new(width,false),cavePlan={starter={cx=0,cz=0}},minedOres={["2:2"]={1,0}}}
 H.prepare(r)
 H.upgrade(r.layout,"cave",8,9)
 local function safe(x,z) return H.versionAt(r.layout,"cave",x,z)==9 and z%6~=2 end
 local function biome(x) return math.floor(x/512)%3 end
 local routes,fresh=M.plan(r,safe,biome)
 assert(fresh and #routes==3*width/4096 and not safe(2,2))
 local used={}
 for _,line in ipairs(routes) do
  assert(not used[line.z]); used[line.z]=true
  local rise,fall=false,false
  for j=0,line.n-1 do
   local x=(line.x+j)*64
   assert(safe(line.x+j,line.z))
   local dy=M.y(line,x+64)-M.y(line,x)
   if M.station(line,j) then assert(dy==0) end
   assert(math.abs(M.y(line,x+64)-M.y(line,x+63.99))<.01)
   rise=rise or dy>0; fall=fall or dy<0
  end
  assert(rise and fall)
 end
 local again,regen=M.plan(r,safe,biome)
 assert(not regen and again==routes)
end
print("Mine layout OK")
