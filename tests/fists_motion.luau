local G=require("../src/shared/CharacterGait")
local function near(a,b) assert(math.abs(a-b)<.00001) end
local l,s,r,w=G.fistArc(0,nil,nil); near(l,0); near(s,0); near(w,0)
l,s,r,w=G.fistArc(.19,nil,nil); near(l,1); near(s,0); near(w,1)
local prev=0
for i=0,30 do
 local _,strike=G.fistArc(.24+i*.01,i*.01,nil)
 assert(strike>=prev); prev=strike
end
near(prev,1)
local _,impact,recovery,blend=G.fistArc(.5,.25,0); near(impact,1); near(recovery,0); near(blend,1)
local _,_,r2,w2=G.fistArc(1.1,.85,.60); near(r2,1); near(w2,0)
local _,_,_,cancel=G.fistArc(3.2,nil,nil); near(cancel,0)
print("Ancestral fists monotonic descent and smooth landing recovery OK")
