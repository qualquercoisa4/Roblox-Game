local RS=game:GetService("ReplicatedStorage")
local Rig=require(RS:WaitForChild("CharacterRig"))
local Gait=require(RS:WaitForChild("CharacterGait"))
local pose,add=Rig.pose,Rig.add
local function leg(hip,knee,ankle,phase,j,w)
 local pitch,bend,foot,roll=Gait.leg(phase,j.run,j.forward,j.side,j.crouch,j.gait)
 pose(hip,pitch,0,roll,w)
 pose(knee,bend,0,0,w)
 pose(ankle,foot,0,-roll*.76,w)
 -- Project the two segments onto the vertical to estimate leg shortening.
 local extension=(math.cos(math.rad(pitch))+math.cos(math.rad(pitch+bend)))*math.cos(math.rad(roll))
 return math.max(0,2-extension)
end

return function(j,scale,reduced)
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
