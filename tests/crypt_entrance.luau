local R=require("../src/world/CryptRules")
local function check(top)
 local p=R.entrance(top)
 local last=top
 local n=0
 for _,b in ipairs(p.parts) do
  assert(b[5]>0 and b[6]>0 and b[7]>0)
  if b[1]=="Descent" and b[4]==0 then
   local y=b[3]+.8
   assert(y<last and last-y<=1.001)
   last=y;n+=1
  end
 end
 assert(n==math.ceil(math.min(36,math.max(4,top-1))))
 assert(math.abs(last-(top-math.min(36,math.max(4,top-1))))<.001)
 local sawOpen=false
 for _,b in ipairs(p.cuts) do
  assert(b[1]>=-96 and b[2]<=288 and b[5]>=-96 and b[6]<=96)
  if b[4]==256 then
   sawOpen=true
   assert(b[1]>=180 and b[2]<=236 and b[5]==-12 and b[6]==12)
  end
  for cx=-1,4 do for cz=-1,1 do
   local a,c,d,e,f,g=R.cutCells(b,32,-32,32,cx,cz)
   if a then assert(a>=1 and c<=16 and d>=1 and e<=34 and f>=1 and g<=16 and a<=c and d<=e and f<=g) end
  end end
 end
 assert(sawOpen)
 assert(R.entranceContains(200,-32,0,top))
 assert(not R.entranceContains(210,top+2,0,top))
 assert(not R.entranceContains(210,top-3,70,top))
end
for _,h in ipairs({28,48,75,110,140}) do check(h) end
print("Catacomb access: LAB-style stepped excavation, reserved footprint, clipped voxel seams, and saved-depth tunnel")

require("./crypt_encounter")
require("./enemy_tactics")
require("./enemy_art")
