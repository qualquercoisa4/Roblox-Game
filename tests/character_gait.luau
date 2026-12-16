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

-- Compare directions, halfway blends, and the actual contact order at
-- variable rendering rates. Stopping mid-step must relax both legs.
for _,run in ipairs({0,.5,1}) do
 for _,duck in ipairs({0,.5,1}) do
  for i=0,240 do
   local t=i*math.pi/120
   local pitch,bend,ankle,roll=G.leg(t,run,.8,.6,duck,1)
   local _,_,_,opposite=G.leg(t+math.pi,run,.8,.6,duck,1)
   near(roll,-opposite)
   assert(pitch>=-40 and pitch<=66 and bend>=-91 and bend<=0)
   assert(ankle>=-26 and ankle<=53)
   local hip,knee,foot,rollAtRest=G.leg(t,run,1,0,1,0)
   near(hip,78*.49); near(knee,-78); near(foot,78-hip); near(rollAtRest,0)
  end
 end
end
for _,fps in ipairs({15,24,30,60,120}) do
 local state={forward=1,side=0,crouch=0,gait=0,run=0,phase=0}
 local last,count=nil,0
 for i=1,5*fps do
  local step=G.advance(state,1/fps,13,0,1,false,false,true,1)
  if step then
   assert(step~=last,"foot contacts must alternate")
   count+=1; last=step
  end
 end
 assert(count==19,"stride count should not depend on frame rate")
 for i=1,fps do
  assert(G.advance(state,1/fps,24,1,0,true,false,false,1)==nil,"airborne step")
 end
 assert(state.gait<.001 and state.run<.001)
end
near(G.landing(6,.4),0); near(G.landing(50,.02),0)
assert(G.landing(38,.25)>G.landing(22,.25))
near(G.compression(0),0); near(G.compression(.065),1); near(G.compression(.32),0)
for _,impact in ipairs({.06,.085,.12}) do
 local mid=G.cut(impact,impact,.5)
 assert(math.abs(mid-.63)<.005,"arm and sweep meet at the confirmed contact")
 assert(G.cut(impact+.001,impact,.5)-G.cut(impact-.001,impact,.5)>.02,"contact must pass through")
 near(G.cut(0,impact,.5),0); near(G.cut(.5,impact,.5),1)
end
print("Ground contacts, crouch rest, leg limits, landing and sweep timing OK")

-- A fractional blend must not stretch the chain by moving a joint anchor.
local roblox=require("@lune/roblox")
local luau=require("@lune/luau")
local Rig=luau.load(require("@lune/fs").readFile("src/shared/CharacterRig.luau"),{
 environment={CFrame=roblox.CFrame,Vector3=roblox.Vector3}
})()
local CF=roblox.CFrame
local motor={Part0={},Part1={},C0=CF.identity,C1=CF.identity,Transform=CF.identity,Parent=true}
function motor:IsA(name) return name=="Motor6D" end
local grip={Parent=true,C0=CF.new(.2,0,0)}
local rest=grip.C0
for i=0,180 do
 local target=CF.new(.8,.5,.1)*CF.Angles(0,math.rad(i),0)
 Rig.solve(motor,CF.identity,target,.6,true)
 near(motor.Transform.Position.Magnitude,0)
 local _,angle=motor.Transform:ToAxisAngle()
 assert(math.abs(angle)<.45,"bounded wrist blend")
 Rig.grip(grip,target,.6)
 Rig.restore()
 assert(motor.Transform==CF.identity and grip.C0==rest,"per-frame cleanup")
end
print("Wrist limits, attachment continuity and grip restoration OK")
