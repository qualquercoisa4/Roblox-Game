-- One visual driver in both places. Nothing here moves the physical root,
-- sends input or changes WalkSpeed. The world adds its own item layer.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local Gui=game:GetService("GuiService")
local Rig=require(RS:WaitForChild("CharacterRig"))
local Gait=require(RS:WaitForChild("CharacterGait"))
local Effects=require(RS:WaitForChild("CharacterEffects"))
local Actions=if script:FindFirstChild("Actions") then require(script.Actions) else nil
local Water=if Actions then require(RS:WaitForChild("WaterSurface")) else nil
local me=Players.LocalPlayer
local pose,add=Rig.pose,Rig.add
local follow,smooth=Gait.follow,Gait.smooth
local State=Enum.HumanoidStateType
local rigs={}
local reduced=false
pcall(function()
 local function update() reduced=Gui.ReducedMotionEnabled end
 update()
 Gui:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(update)
end)

local function forget(c,j)
 if Actions then Actions.clear(j) end
 rigs[c]=nil
end

local function bind(c,p,h)
 local j=Rig.find(c)
 j.phase=0
 j.gait,j.crouch,j.run=0,0,0
 j.forward,j.side=1,0
 j.idle=(p.UserId%79)*.079
 j.airTime,j.fall,j.air,j.rise=0,0,0,0
 j.landTime,j.landWeight=1,0
 j.swim,j.stroke,j.flight=0,0,0
 j.lastHP,j.hurt=h.Health,0
 j.turn,j.speed,j.accel=0,0,0
 j.owner=p
 j.hasLegs=j.lk~=nil and j.rk~=nil
 j.r15=h.RigType==Enum.HumanoidRigType.R15
 j.retry=if not (j.arm and j.ls and j.root and (not j.r15 or (j.hasLegs and j.rw and j.lw and j.waist))) then os.clock()+.4 else nil
 rigs[c]=j
 return j
end

local function leg(hip,knee,ankle,phase,j,w)
 local pitch,bend,foot,roll=Gait.leg(phase,j.run,j.forward,j.side,j.crouch,j.gait)
 pose(hip,pitch,0,roll,w)
 pose(knee,bend,0,0,w)
 pose(ankle,foot,0,-roll*.76,w)
 -- Project the two segments onto the vertical to estimate leg shortening.
 local extension=(math.cos(math.rad(pitch))+math.cos(math.rad(pitch+bend)))*math.cos(math.rad(roll))
 return math.max(0,2-extension)
end

local function grounded(j,scale)
 local phase,g,run,duck=j.phase,j.gait,j.run,j.crouch
 local breath=math.sin(j.idle)
 local wave=math.sin(phase)
 local lean=j.side*g
 local quiet=if reduced then .24 else 1
 local contact=Gait.compression(j.landTime)*j.landWeight
 local w=math.max(g,duck)
 if not j.hasLegs then
  -- Classic rigs have straight limbs. Use a shorter stride and transfer
  -- weight through the torso instead of folding the missing knees.
  local step=wave*g*(23+run*9-12*duck)*j.forward
  local lateral=wave*lean*14
  local drive=-(4+run*5)*g*j.forward-8*duck
  local drop=.21*duck+.10*wave*wave*g*quiet
  Rig.bend(j.root,drive,drop,w)
  pose(j.lh,17*duck+step,0,lateral,w)
  pose(j.rh,-14*duck-step,0,-lateral,w)
  pose(j.arm,step+9*duck,0,8-lateral*.3,w)
  pose(j.ls,-step+9*duck,0,-8+lateral*.3,w)
  pose(j.neck,-drive*.56,0,0,w)
  add(j.root,-5*contact,0,-j.turn*3*quiet,.12*contact)
  return
 end

 if w>.005 then
  local leftDrop=leg(j.lh,j.lk,j.la,phase,j,w)
  local rightDrop=leg(j.rh,j.rk,j.ra,phase+math.pi,j,w)
  local right,left,re,le=Gait.arms(phase,run,j.forward*g)
  local guard=duck*17
  local spread=8+run*3+math.abs(lean)*6
  local sway=wave*lean*9
  pose(j.arm,right*(1-duck*.55)+guard,0,spread-sway,w*.97)
  pose(j.elbow,re+23*duck,0,0,w*.97)
  pose(j.rw,-run*4,0,0,w*.68)
  if not j.carryIK or not j.carryIK.Enabled then
   pose(j.ls,left*(1-duck*.55)+guard,0,-spread+sway,w*.97)
   pose(j.le,le+23*duck,0,0,w*.97)
   pose(j.lw,-run*4,0,0,w*.68)
  end
  -- Follow the longer (supporting) leg. Limit the peak on fast strides
  -- so the departure into the airborne phase reads as a short flight.
  local support=math.min(leftDrop,rightDrop,.26+.30*duck)
  local drop=(.45*duck+(support-.45*duck)*quiet)*scale
  Rig.bend(j.root,0,drop,w)
  local twist=wave*(4+run*3)*g*j.forward
  local bank=(-lean*(3+run*4)+wave*1.8*g+4*j.turn)*quiet
  local drive=-(3+run*8)*g*j.forward-12*duck-4*j.accel*quiet
  pose(j.waist,drive,twist,bank,w*.93)
  pose(j.neck,-drive*.52,-twist*.66,-bank*.66,w*.86)
 end

 -- Breathing and weight shift keep the animator's own idle and emotes.
 local idle=(1-w)*(1-j.air)*quiet
 if idle>.005 then
  local sway=math.sin(j.idle*.5)
  add(j.waist,breath*1.25*idle,sway*1.9*idle,sway*.85*idle)
  add(j.neck,-breath*.8*idle,-sway*1.25*idle,-sway*.65*idle)
  add(j.arm,breath*.75*idle,0,breath*.85*idle)
  add(j.ls,breath*.75*idle,0,-breath*.85*idle)
 end
 if contact>.001 then
  local flex=contact*(1-duck*.75)
  add(j.root,0,0,0,.21*scale*flex)
  add(j.lh,23*flex,0,0); add(j.rh,23*flex,0,0)
  add(j.lk,-46*flex,0,0); add(j.rk,-46*flex,0,0)
  add(j.la,23*flex,0,0); add(j.ra,23*flex,0,0)
  add(j.waist,-13*flex,0,0); add(j.neck,7*flex,0,0)
  add(j.arm,-10*flex,0,9*flex); add(j.ls,-10*flex,0,-9*flex)
 end
end

local function airborne(j)
 local w,rise=j.air,j.rise
 local lead=j.lead or 1
 local tuck=if j.hasLegs then 17+rise*17 else 3+rise*5
 local spread=53-rise*29
 pose(j.waist,-6-rise*6,lead*5*rise,0,w)
 pose(j.neck,5+rise*4,-lead*3,0,w)
 pose(j.lh,tuck+lead*17*rise,0,-5,w); pose(j.rh,tuck-lead*17*rise,0,5,w)
 pose(j.lk,-tuck*1.5+lead*10,0,0,w); pose(j.rk,-tuck*1.5-lead*10,0,0,w)
 pose(j.la,3-rise*15,0,0,w); pose(j.ra,3-rise*15,0,0,w)
 pose(j.arm,12+lead*34*rise,0,spread,w); pose(j.ls,12-lead*34*rise,0,-spread,w)
 pose(j.elbow,16+rise*31,0,0,w); pose(j.le,16+rise*31,0,0,w)
end

local function swimming(j)
 local w,t=j.swim,j.stroke
 local speed=math.clamp(j.speed/11,0,1)
 local stroke=math.sin(t)
 local scull=math.cos(t)
 -- A short breaststroke blends to treading water. The head stays above
 -- the surface while the feet trail the chest through the kick.
 local reach=(.5+.5*stroke)*speed
 local open=(.5+.5*scull)*speed
 local kick=(.5+.5*math.sin(t-1.6))*speed
 local pitch=-6-speed*34
 Rig.bend(j.root,pitch,if reduced then 0 else -.065*stroke,w)
 pose(j.waist,-7,0,3*scull,w)
 pose(j.neck,9+speed*26,0,-2*scull,w)
 pose(j.arm,27+99*reach,0,40+39*open,w)
 pose(j.ls,27+99*reach,0,-40-39*open,w)
 pose(j.elbow,47-35*reach,0,0,w); pose(j.le,47-35*reach,0,0,w)
 pose(j.lh,15-24*speed+22*kick+8*stroke,0,-11-16*kick,w)
 pose(j.rh,15-24*speed+22*kick-8*stroke,0,11+16*kick,w)
 pose(j.lk,-27-29*kick+8*stroke,0,0,w); pose(j.rk,-27-29*kick-8*stroke,0,0,w)
end

local function flying(j)
 local w=j.flight
 local drive=math.clamp(j.speed/33,0,1)
 local float=if reduced then 0 else math.sin(j.idle)
 Rig.bend(j.root,-24*drive,-.07*float,w)
 pose(j.waist,-10*drive,0,j.turn*8,w)
 pose(j.neck,22*drive,0,-j.turn*5,w)
 pose(j.lh,-7+float*5,0,-6,w); pose(j.rh,13-drive*21,0,6,w)
 pose(j.lk,-11,0,0,w); pose(j.rk,-27+drive*14,0,0,w)
 pose(j.arm,-20*drive,0,31+drive*12+float*4,w)
 pose(j.ls,-20*drive,0,-31-drive*12-float*4,w)
 pose(j.elbow,15,0,0,w); pose(j.le,15,0,0,w)
end

local function animate(p,c,hr,h,dt)
 local j=rigs[c]
 if j and ((j.retry and os.clock()>=j.retry) or (j.arm and not j.arm.Parent) or (j.root and not j.root.Parent)) then
  forget(c,j); j=nil
 end
 j=j or bind(c,p,h)
 local state=h:GetState()
 local v=hr.AssemblyLinearVelocity
 local vel=hr.CFrame:VectorToObjectSpace(Vector3.new(v.X,0,v.Z))
 local speed=vel.Magnitude
 local ground=(state==State.Running or state==State.Landed or state==State.RunningNoPhysics)
    and h.FloorMaterial~=Enum.Material.Air and h.FloorMaterial~=Enum.Material.Water
 local flight=p:GetAttribute("WildsFlying")==true
 local surface
 if Water and not flight and not ground and p:GetAttribute("WildsLayer")=="surface" then
  if (p==me and hr:FindFirstChild("WildsSwimVelocity")) or (p~=me and (state==State.Physics or state==State.Swimming)) then
   surface=Water.surfaceAt(hr.Position)
  end
 end
 local air=not surface and not flight and (state==State.Jumping or state==State.Freefall)
 local fx=not reduced and not c:GetAttribute("WildsStealth")
 local crouch=c:GetAttribute("WildsCrouching")==true
 local scale=if j.hasLegs then math.clamp(h.HipHeight/2,.68,1.45) else 1
 ground=ground and not flight
 j.idle=(j.idle+dt*2.12)%(math.pi*4)
 j.turn=follow(j.turn,math.clamp(hr.AssemblyAngularVelocity.Y*.17,-1,1),9,dt)
 local target=math.min(speed,36)
 j.accel=follow(j.accel,math.clamp((target-j.speed)*.13,-1,1),13,dt)
 j.speed=follow(j.speed,target,9,dt)
 local step=Gait.advance(j,dt,speed,-vel.Z/math.max(.01,speed),vel.X/math.max(.01,speed),h.WalkSpeed>17,crouch,ground,scale)
 j.landTime+=dt
 if air then
  if j.airTime==0 then
   j.lead=if math.sin(j.phase)>=0 then 1 else -1
   if fx and j.onGround and v.Y>5 then Effects.jump(c,hr) end
  end
  j.airTime+=dt
  j.fall=math.max(j.fall,-v.Y)
 elseif ground and j.airTime>0 then
  j.landWeight=Gait.landing(j.fall,j.airTime)
  j.landTime=0
  if fx and j.landWeight>.09 then Effects.land(c,hr,j.landWeight) end
  j.fall,j.airTime=0,0
 else
  j.fall,j.airTime=0,0
 end
 if ground and fx and step and speed>2 and j.landTime>.12 then
  local y=if Water and p:GetAttribute("WildsLayer")=="surface" then Water.surfaceAt(hr.Position) else nil
  local foot=hr.Position.Y-hr.Size.Y*.5-(if j.r15 then h.HipHeight else 2)
  if y and y>foot+.14 and y<hr.Position.Y+1 then
   Effects.water(c,hr,y,"stroke")
  else
   Effects.step(c,hr,step,speed,j.run)
  end
 end
 j.onGround=ground
 j.rise=follow(j.rise,smooth((v.Y+15)/37),19,dt)
 j.air=follow(j.air,if air then 1 else 0,if air then 17 else 29,dt)
 j.flight=follow(j.flight,if flight then 1 else 0,13,dt)
 j.swim=follow(j.swim,if surface then 1 else 0,14,dt)
 if surface then
  local last=j.stroke
  j.stroke=(last+dt*(2.6+math.min(1,j.speed/11)*3.8))%(math.pi*2)
  if fx and not j.surface then Effects.water(c,hr,surface,"enter")
  elseif fx and last<2.25 and j.stroke>=2.25 then Effects.water(c,hr,surface,if speed>2 then "stroke" else "idle") end
 elseif j.surface and fx and math.abs(hr.Position.Y-j.surface)<4 then
  Effects.water(c,hr,j.surface,"exit")
 end
 j.surface=surface
 if ground or (air and j.gait>.01) then grounded(j,scale) end
 if ground or air or flight or surface then
  if j.air>.01 then airborne(j) end
  if j.swim>.01 then swimming(j) end
  if j.flight>.01 then flying(j) end
 end
 if h.Health<j.lastHP then j.hurt=math.min(1,.32+(j.lastHP-h.Health)/24) end
 j.lastHP=h.Health
 if j.hurt>.005 then
  local flinch=j.hurt*(if reduced then .3 else 1)
  add(j.waist or j.root,-11*flinch,5*flinch,-5*flinch)
  add(j.neck,8*flinch,0,3*flinch)
  j.hurt*=math.exp(-dt*12)
 end
 if Actions then Actions.apply(c,hr,j,ground,speed,crouch,dt,reduced) end
end

Run.PreAnimation:Connect(Rig.restore)
Run.PreSimulation:Connect(function(dt)
 local camera=workspace.CurrentCamera
 for _,p in ipairs(Players:GetPlayers()) do
  local c=p.Character
  local hr=c and c:FindFirstChild("HumanoidRootPart")
  local h=c and c:FindFirstChildOfClass("Humanoid")
  if hr and h and h.Health>0 and not hr.Anchored and not p:GetAttribute("WildsTransition")
   and (p==me or (camera and (camera.CFrame.Position-hr.Position).Magnitude<100)) then
   animate(p,c,hr,h,math.clamp(dt,0,.1))
  elseif c and rigs[c] then forget(c,rigs[c]) end
 end
 for c,j in pairs(rigs) do
  if not c.Parent or not j.owner.Parent or j.owner.Character~=c then forget(c,j) end
 end
end)
