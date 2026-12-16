local G=require("../src/shared/CharacterGait")
local function near(a,b) assert(math.abs(a-b)<1e-7) end
for _,run in ipairs({0,.25,.5,.75,1}) do
 for _,forward in ipairs({-1,0,1}) do
  for i=0,240 do
   local t=math.pi*2*i/240
   local r,l,re,le=G.arms(t,run,forward)
   local mr,ml,mre,mle=G.arms(t+math.pi,run,forward)
   near(r,ml); near(l,mr); near(re,mle); near(le,mre)
   assert(r>=-35 and r<=42 and l>=-35 and l<=42,"shoulder arc")
   assert(re>=0 and le>=0 and re<=85 and le<=85,"elbows flex forward")
   if run==1 then assert(r+re>=20 and r+re<=120 and l+le>=20 and l+le<=120,"forearm stays within natural run arc") end
  end
 end
end
local r,l,re,le=G.arms(math.pi*.5,1,1)
assert(r>30 and l< -20 and re>60 and le>45,"opposed sprint arm pump")
print("Character gait: 3615 phase samples, symmetry, bounded shoulder arc and forward elbow flexion OK")
