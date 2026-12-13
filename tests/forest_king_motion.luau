local M=require("../src/shared/ForestKingMotion")
assert(#M.Clips==14)
for _,c in ipairs(M.Clips) do
 for i=0,100 do
  local p=M.sample(c.id,c.duration*i/100)
  assert(p.body.X==p.body.X and p.root.Y==p.root.Y and p.jaw==p.jaw)
  assert(#p.hand==2 and #p.arm==2 and p.shots>=0 and p.shots<=5)
 end
end
local a=M.sample("emerge",.9); assert(a.arm[1].Y>a.arm[2].Y and a.body.Y<0)
local lifted=M.sample("emerge",1.8); assert(lifted.independentArms and math.abs(lifted.arm[1].Y)<.001 and lifted.body.Y< -10)
assert(M.sample("roar",.55).jaw<-.5)
assert(M.sample("slam",.9).root.Y>12)
assert(M.sample("pursuit",.64).root.Y>30)
assert(M.sample("roll",.8).prop=="held" and M.sample("roll",2).prop=="rolling")
assert(M.sample("direct",2).prop=="airborne")
assert(M.sample("spit",4.1).shots==5)
assert(M.sample("grab",.7).hand[1].Y>4)
assert(M.sample("death",2.4).arm[1].X< -10 and M.sample("death",2.4).body.Y< -4)
print("Forest King preview timeline OK")
