-- Same game pose functions, without game AI, combat or particle bursts.
local RS=game:GetService("ReplicatedStorage")
local G=require(RS:WaitForChild("FacetedGeometry"))
local Baked=require(RS:WaitForChild("BakedCreatureRig"))
local function spray() end
local A={}
local function ease(value,target,rate,dt)
 return value+(target-value)*(1-math.exp(-rate*dt))
end
local function smooth(x)
 x=math.clamp(x,0,1)
 return x*x*(3-2*x)
end
local function gait(e,moving,dt,rate)
 e.stride=ease(e.stride,if moving then 1 else 0,14,dt)
 e.phase=(e.phase+dt*rate*e.stride)%(2*math.pi)
 return e.phase,e.stride
end
local function animateHare(e,r,base,motion,dt,now)
 local fleeing=motion=="flee"
 e.panic=ease(e.panic or 0,if fleeing then 1 else 0,12,dt)
 local phase,move=gait(e,fleeing or motion=="walk",dt,9+6*e.panic)
 -- One bound per cycle. Hind paws push off, forepaws reach ahead for
 -- contact, then all four compress briefly before the next push.
 local cycle=phase/(2*math.pi)
 local t=math.min(cycle/.66,1)
 local air=4*t*(1-t)*move
 local load=math.sin(math.max(0,cycle-.66)*math.pi/.34)*move
 if r.airborne and cycle>=.66 and move>.6 then spray(e,base*CFrame.new(0,.12,.72),if fleeing then 4 else 2) end
 r.airborne=cycle<.66
 local idle=now+e.seed
 local breath=math.sin(idle*3.6)*(1-move)
 local bob=air*(.52+.44*e.panic)-load*.16+.034*breath
 local pitch=.22*math.sin(t*2*math.pi)*move+.15*e.recoil
 local body=base*CFrame.new(0,1+bob,0)*CFrame.Angles(pitch,0,-.12*e.bank)*CFrame.new(0,-1,0)
 r.body.root.CFrame=body
 local listen=smooth((math.sin(idle*1.3)-.15)/.85)*(1-move)
 local head=body*r.head.offset*CFrame.Angles(-pitch*.55+.12*listen+.036*breath,listen*math.sin(idle*.73)*.4,.09*listen)
 r.head.root.CFrame=head
 for i,ear in ipairs(r.ears) do
  local twitch=math.max(0,math.sin(idle*2.1+i*1.2))^18*(1-move)
  local fold=.57*air+.16*move+.16*load+.24*e.recoil
  -- The original geometry is centred on the ear. Rotate at its base.
  ear.root.CFrame=head*ear.offset*CFrame.new(0,-.61,0)*CFrame.Angles(fold-.21*twitch+.04*breath,0,(i*2-3)*.12*twitch)*CFrame.new(0,.61,0)
 end
 for i,leg in ipairs(r.legs) do
  local front=i%2==0
  local swing=(if front then .68 else -.87)*math.sin(2*math.pi*(t-.5))*air
  leg.root.CFrame=body*leg.offset*CFrame.new(0,.16*load-.034*breath,0)*CFrame.Angles(swing+(if front then -.24 else .37)*load,0,0)
 end
 for i,offset in ipairs(r.offsets) do r.frames[i]=r.owners[i].CFrame*offset end
 workspace:BulkMoveTo(r.parts,r.frames,Enum.BulkMoveMode.FireCFrameChanged)
end
local function animatePenguin(e,r,base,motion,dt,now)
 local slide=motion=="slide"
 local phase,move=gait(e,motion=="walk" or motion=="flee" or slide,dt,if motion=="flee" then 14 else 8)
 e.slide=ease(e.slide or 0,if slide then 1 else 0,8,dt)
 local glide=e.slide
 local step=move*(1-glide)
 local lean=math.sin(phase)*step
 local breath=math.sin(now*2.7+e.seed)
 local bob=.15*step*math.sin(phase)^2+.03*breath
 local roll=.13*lean-.21*e.bank*glide+e.death*1.52+.19*e.recoil
 local pose=base*CFrame.new(-lean*.13,2.08-.71*glide+bob-e.death*.66,-.65*glide)
  *CFrame.Angles(-math.pi*.49*glide-.08*step,0,roll)*CFrame.new(0,-2.08,0)
 r.body.root.CFrame=pose
 r.head.root.CFrame=pose*r.head.offset*CFrame.Angles(.69*glide+.09*step+.052*breath,
  .18*math.sin(now*1.4+e.seed)*(1-move)+.11*lean,-.09*lean)
 for i,wing in ipairs(r.wings) do
  local side=2*i-3
  local spread=.11+.77*glide+.22*step+.09*breath+.45*e.recoil
  wing.root.CFrame=pose*wing.offset*CFrame.new(0,.77,0)*CFrame.Angles(.31*side*lean,0,side*spread)*CFrame.new(0,-.77,0)
  local lift=math.max(0,-side*math.cos(phase))*step
  local foot=r.feet[i]
  foot.root.CFrame=pose*foot.offset*CFrame.new(0,.28*lift,.36*side*lean)*CFrame.Angles(.18*lift+.32*glide*math.sin(phase*2+side),0,0)
 end
 if slide and glide>.4 and now>=(r.nextIce or 0) then
  r.nextIce=now+.14; spray(e,base*CFrame.new(.66*math.sin(phase),.16,1.4),2)
 end
end
-- Shared, volume-preserving motion for all gel bodies. The root already
-- follows the server jump. Only the surface stretches and rebounds here.
local function gelScale(e,base,motion,dt,now)
 local air=motion=="jump" or motion=="heavy_jump"
 if e.air and not air and motion~="hurt" then
  e.landed=now
  spray(e,base*CFrame.new(0,.2,-e.root.Size.Z*.58),3)
 end
 e.air=air
 local wanted=1
 if motion=="heavy_crouch" then wanted=.55+.026*math.sin(now*16)
 elseif motion=="crouch" then wanted=.71
 elseif motion=="slam" then wanted=.54
 elseif air then wanted=1.04+math.abs(math.clamp(e.velocity.Y/30,-1,1))*(if motion=="heavy_jump" then .34 else .21)
 elseif motion=="hurt" then wanted=.9
 elseif e.landed then
  local t=now-e.landed
  if t<.52 then wanted=1-.37*math.exp(-6*t)*math.cos(t*19) end
 end
 e.squash=ease(e.squash or 1,math.clamp(wanted-e.recoil*.23,.52,1.38),19,dt)
 local spread=1/math.sqrt(e.squash)
 return Vector3.new(spread,e.squash,spread)
end
local function animateBoar(e,r,base,motion,dt,now)
 local running=motion=="charge" or motion=="flee"
 local digging=motion=="dig" or motion=="windup"
 local phase,move=gait(e,running or motion=="walk",dt,if running then 18 else 9)
 local clock=now+e.seed
 local breath=math.sin(clock*2.4)
 e.rest=ease(e.rest or 0,if motion=="lie" then 1 else 0,5,dt)
 e.paw=ease(e.paw or 0,if digging then 1 else 0,9,dt)
 e.gallop=ease(e.gallop or 0,if running then 1 else 0,10,dt)
 e.brace=ease(e.brace or 0,if motion=="windup" then 1 else 0,10,dt)
 local scrape=math.sin(clock*11)*e.paw
 local nose=if digging then -.53+.13*scrape elseif motion=="sniff" then -.21+math.sin(clock*8)*.1
  elseif motion=="charge" then -.31 elseif motion=="recover" then -.14+.06*math.sin(clock*6) else .065*breath
 e.nose=ease(e.nose or 0,nose,12,dt)
 local bob=.045*breath+move*(.12+.16*e.gallop)*math.sin(phase)^2
 local pitch=e.gallop*.095*math.sin(phase)-e.paw*.09-.072*e.brace+e.recoil*.15
 local body=base*CFrame.new(0,2.42-1.11*e.rest+bob-e.death*.83-.14*e.paw,.18*e.brace)
  *CFrame.Angles(pitch,0,.09*e.rest+e.death*1.5-.14*e.bank)*CFrame.new(0,-2.42,0)
 r.body.root.CFrame=body
 local head=body*r.head.offset*CFrame.Angles(e.nose+.08*math.sin(phase-.6)*move,
  if motion=="sniff" then .21*math.sin(clock*2.4) else -.06*scrape,.1*e.recoil)
 r.head.root.CFrame=head
 for i,leg in ipairs(r.legs) do
  -- Diagonal pairs at a walk, offset fore and hind beats at a gallop.
  local front=i%2==1
  local beat=phase+(if front then 0 else math.pi)+(if i>2 then math.pi-2.55*e.gallop else 0)
  local swing=move*(.42+.33*e.gallop)*math.sin(beat)
  if i==1 then swing+=.66*scrape elseif not front then swing-=.34*e.brace end
  swing+=e.rest*(if front then 1.18 else -1.18)
  local lift=math.max(0,math.cos(beat))*.12*move
  leg.root.CFrame=body*leg.offset*CFrame.new(0,lift,0)*CFrame.Angles(swing,0,0)
 end
 for i,ear in ipairs(r.ears) do
  local flick=math.max(0,math.sin(clock*2+i))^16
  ear.root.CFrame=head*ear.offset*CFrame.Angles(.15*move*math.sin(phase+i*.3)+.38*e.gallop,0,(2*i-3)*.27*flick)
 end
 r.tail.root.CFrame=body*r.tail.offset*CFrame.Angles(.12*breath,math.sin(clock*5)*.21+math.sin(phase-.5)*move*.34,0)
 if (digging and scrape<-.3 or motion=="charge") and now>=(r.nextDust or 0) then
  r.nextDust=now+.13
  spray(e,base*CFrame.new(if digging then -.86 else math.sin(phase)*.85,.15,if digging then -2.4 else 1.8),4)
 end
end
local function animateCarnivore(e,rig,motion,dt,now)
 local pos=e.pose.Position; local dir=e.pose.LookVector
 local anchor=if e.model:GetAttribute("SoulAlly") then pos-Vector3.new(0,2.5,0)-dir*2 else e.model:GetAttribute("PlantAnchor") or pos+Vector3.new(0,8,0)
 local dead=motion=="death"
 local clock=now+e.seed
 local winding=motion=="windup"
 local biting=motion=="bite"
 local wanted=if winding then .27+.77*smooth(e.motionAge/.62) elseif motion=="lunge" then .94
  elseif biting then .015 elseif motion=="retract" then .18 else .13+math.sin(clock*2)*.053
 rig.open=ease(rig.open,wanted,if biting then 38 else 12,dt)
 local toss=if biting then math.sin(math.min(e.motionAge/.18,1)*math.pi) else 0
 local tilt=if dead then .95 elseif winding then .17 elseif motion=="lunge" then -.34 else -.15
 e.tilt=ease(e.tilt or -.15,tilt,10,dt)
 local head=e.pose*CFrame.Angles(e.tilt+.17*toss+.16*e.recoil,0,.65*e.death+.082*math.sin(clock*1.6))
 local snapped=biting and e.motionAge>=.04
 if snapped and not rig.snap then spray(e,head*CFrame.new(0,0,-3.12),3) end
 rig.snap=snapped
 rig.head.root.CFrame=head
 rig.upper.root.CFrame=head*CFrame.new(0,.16,.85)*CFrame.Angles(rig.open,0,0)
 rig.lower.root.CFrame=head*CFrame.new(0,-.16,.85)*CFrame.Angles(-rig.open,0,0)
 if dead then anchor=anchor:Lerp(pos+Vector3.new(0,4.3,0)-dir*2,e.death) end
 local endPoint=head:PointToWorldSpace(Vector3.new(0,1.1,1.8))
 local last=anchor
 local n=#rig.stem
 for i,g in ipairs(rig.stem) do
  local t=i/n
  local bend=math.sin(t*math.pi)*(2.3-1.5*rig.open-1.4*e.death)
  local nextPoint=anchor:Lerp(endPoint,t)+Vector3.new(math.sin(clock*1.4+t*4)*bend,0,math.cos(clock*1.4+t*4)*bend)
  local d=nextPoint-last; local axis=if d.Magnitude>.001 then d.Unit else Vector3.yAxis
  local up=if math.abs(axis.Y)>.94 then Vector3.zAxis else Vector3.yAxis
  local radius=.58-.26*t
  g.p.Size=Vector3.new(math.max(.05,d.Magnitude+.16),radius*2,radius*2)
  g.p.CFrame=CFrame.fromMatrix((last+nextPoint)*.5,axis,(up-axis*up:Dot(axis)).Unit)
  g.leaf.CFrame=CFrame.new(nextPoint)*CFrame.Angles(.45+.27*math.sin(clock*2.1-t*4),e.seed+i*2.4,.35+.33*rig.open)*CFrame.new(0,0,-1.1)
  last=nextPoint
 end
end

function A.state(rig,model,base)
 return {rig=rig,art=model,phase=0,stride=0,seed=.8,recoil=0,death=0,bank=0,near=false,pose=base,model=model,motionAge=0,velocity=Vector3.zero,root={Size=Vector3.one}}
end
function A.pose(kind,e,base,motion,dt,now,age)
 local r=e.rig
 if kind=="boar" then animateBoar(e,r,base,motion,dt,now)
 elseif kind=="penguin" then animatePenguin(e,r,base,motion,dt,now)
 elseif kind=="hare" then animateHare(e,r,base,motion,dt,now); return
 elseif kind=="carnivore" then
  e.pose=base*CFrame.new(0,6,-1); e.motionAge=age
  e.model:SetAttribute("PlantAnchor",base.Position)
  animateCarnivore(e,r,motion,dt,now)
 elseif kind=="slime" then
  local scale=gelScale(e,base,motion,dt,now)
  if r.gel then
   local rot=r.offset.Rotation
   r.gel.Size=r.restSize*Vector3.new((rot.RightVector*scale).Magnitude,(rot.UpVector*scale).Magnitude,(rot.LookVector*scale).Magnitude)
   r.gel.CFrame=base*CFrame.new(r.offset.Position*scale)*rot
  else
   for _,t in ipairs(r.triangles) do
    G.placeTriangle(t[1]*scale,t[2]*scale,t[3]*scale,t[4],t[5])
    for i=4,5 do t[i].CFrame=base*t[i].CFrame end
   end
  end
 end
 if r.baked and r.parts then Baked.pose(r) end
end
return A
