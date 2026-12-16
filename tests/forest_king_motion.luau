local M=require("../src/shared/ForestKingMotion")
assert(#M.Clips==15 and M.ById.grab_miss~=nil)
for _,c in ipairs(M.Clips) do
 for i=0,200 do
  local p=M.sample(c.id,c.duration*i/200)
  assert(p.body.Magnitude<30 and p.root.Magnitude<=35 and math.abs(p.jaw)<1)
  assert(math.abs(p.crown)<.21 and math.abs(p.yaw)<.25)
  assert(p.marker==(p.warning~=nil))
  if p.marker then assert(p.warning>=0 and p.warning<=1) end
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
for i=0,25 do local p=M.sample("grab_miss",i*.05); assert(p.prop=="none" and p.hand[1].Y<=0 and p.hand[2].Y<=0) end
assert(M.sample("grab_miss",1.25).hand[1].Magnitude<.001)
local d=M.sample("death",2.6); assert(d.body.Y< -4 and d.pitch<-.7 and not d.independentArms)
assert(M.sample("death",3.65).fade==1)

-- The server uses root.Y for its physical hitbox. Additional body motion
-- must never change the launch, parabola, landing or warning window.
local function flight(id,start,launch,duration,height)
 local previous=-1
 for i=0,119 do
  local t=(launch+duration)*i/120
  local p=M.sample(id,start+t+.000001)
  assert(p.marker and p.warning>previous)
  previous=p.warning
  local q=math.clamp((t-launch)/duration,0,1)
  assert(math.abs(p.root.Y-height*4*q*(1-q))<.001)
 end
 local land=M.sample(id,start+launch+duration+.000001)
 assert(not land.marker and land.root.Y==0 and land.dust>0)
end
for i=0,2 do flight("slam",1.81*i,.48,.85,17) end
flight("pursuit",0,.4,1.28,35)

for id,times in pairs({
 idle={120},charge={.9,3.55},grab={.22,.75,.85,1.27},
 spit={.62,1.05,1.95,3.35,6.6},direct={.62,1.05,1.77},
 pursuit={.4,1.68,2.08},death={.65,2.1,2.55},
}) do
 for _,t in ipairs(times) do
  local left=M.sample(id,t-.00001)
  local right=M.sample(id,if id=="idle" then 0 else t+.00001)
  assert((left.body-right.body).Magnitude<.01,id.." torso pops")
  for i=1,2 do assert((left.hand[i]-right.hand[i]).Magnitude<.01,id.." hand pops") end
  for _,field in ipairs({"jaw","crown","roll","pitch","yaw"}) do
   assert(math.abs(left[field]-right[field])<.01,id.." "..field.." pops")
  end
 end
end

for _,id in ipairs({"charge","walk"}) do
 local start=if id=="charge" then .9 else 0
 local contacts=0
 for i=0,260 do
  local p=M.sample(id,start+i*.01)
  assert(math.min(p.hand[1].Y,p.hand[2].Y)==0,"one hand must support the torso")
  if p.contact and p.contact~=contacts then
   assert(p.contact==contacts+1 and p.side==1+p.contact%2)
   assert(p.hand[p.side].Y==0 and p.wrist[p.side]==0)
   contacts=p.contact
  end
 end
 assert(contacts>=(if id=="charge" then 8 else 3))
end
print("Forest King timeline, root trajectory, landing cues, alternating support and pose continuity OK")
