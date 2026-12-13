local M=require("../src/shared/ForestKingMotion")
assert(#M.Clips==14)
for _,c in ipairs(M.Clips) do
 for i=0,200 do
  local p=M.sample(c.id,c.duration*i/200)
  assert(p.body.X==p.body.X and p.root.Y==p.root.Y and p.jaw==p.jaw)
  assert(#p.hand==2 and #p.arm==2 and p.shots>=0 and p.shots<=5)
 end
end
local a=M.sample("emerge",.85)
assert(a.emerge and a.emergeHand[1]>a.emergeFore[1] and a.emergeHand[2]==0 and a.body.Y< -19)
local b=M.sample("emerge",2.6)
assert(b.emergeHand[1]==1 and b.emergeHand[2]==1 and b.emergeUpper<1)
assert(M.sample("roar",.55).jaw<-.5)
assert(M.sample("slam",.9).root.Y>12)
assert(M.sample("pursuit",1.04).root.Y>30)
for _,t in ipairs({.48,1.33,1.81,2.29,3.14,5.43}) do
 local l,r=M.sample("slam",t-.0001),M.sample("slam",t+.0001)
 assert((l.body-r.body).Magnitude<.08 and (l.hand[1]-r.hand[1]).Magnitude<.08)
end
local before,after=M.sample("pull",.61999),M.sample("pull",.62001)
assert(before.prop=="planted" and after.prop=="held" and (before.hand[2]-after.hand[2]).Magnitude<.001)
assert(M.sample("roll",.8).prop=="held" and M.sample("roll",2).prop=="rolling")
assert(M.sample("direct",2).prop=="airborne")
assert(M.sample("spit",2.2).prop=="chew" and M.sample("spit",3).propT<.5)
for i=1,5 do assert(M.sample("spit",M.SpitFirst+(i-1)*M.SpitInterval+.01).shots==i) end
assert(M.sample("grab",.7).hand[1].Y>4)
local d=M.sample("death",2.6); assert(d.body.Y< -4 and d.pitch<-.7 and not d.independentArms)
assert(M.sample("death",3.65).fade==1)
print("Forest King preview timeline and continuity OK")
