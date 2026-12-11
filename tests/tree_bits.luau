local B=require("../src/shared/TreeBits")
local t={}
assert(B.index("Tree_-3_2_2_1",-3,2)==7)
assert(B.index("Tree_-3_2_3_1",-3,2)==nil)
assert(B.set(t,-3,2,7) and not B.set(t,-3,2,7))
assert(B.set(t,-4,2,8) and B.has(t,-4,2,8))
assert(B.has(t,-3,2,7) and not B.has(t,-3,2,8))
assert(B.set(t,0,0,0) and B.set(t,1,0,8))
assert(B.mask(t,0,0)==1 and B.mask(t,1,0)==256)
local n=0
B.eachChunk(t,function(x,z) assert(B.mask(t,x,z)>0); n+=1 end)
assert(n==4)
local all={}
for x=-16,15 do for z=-16,15 do for i=0,8 do B.set(all,x,z,i) end end end
local tiles=0
for _,s in pairs(all) do assert(#s==384); tiles+=1 end
assert(tiles==4 and B.mask(all,-16,-16)==511 and B.mask(all,15,15)==511)
print("Tree bitmap tests passed")
