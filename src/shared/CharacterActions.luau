-- Held items layer over the same character pose used in the lobby.
local RS=game:GetService("ReplicatedStorage")
local Gait=require(RS:WaitForChild("CharacterGait"))
local Shards=require(RS:WaitForChild("LocalShards"))
local player=game:GetService("Players").LocalPlayer
local Items=require(RS:WaitForChild("Items"))
local Rig=require(RS:WaitForChild("CharacterRig"))
local poseJoint,crouchPose=Rig.pose,Rig.bend
local frames,childFrame,setJointFrame=Rig.frames,Rig.child,Rig.solve
local Actions={}

local ease=Gait.smooth
local crumbs={
 colors={Color3.fromRGB(182,114,60),Color3.fromRGB(232,179,98)},
 size=Vector3.new(.085,.09,.125),speed=1.2,life=.37,gravity=17,
}
local fruit={
 colors={Color3.fromRGB(203,62,66),Color3.fromRGB(250,177,93)},
 size=Vector3.new(.09,.10,.12),speed=1.2,life=.37,gravity=17,
}
local function biteCrumbs(c,kind)
 local head=c:FindFirstChild("Head")
 if not head or c:GetAttribute("WildsStealth") then return end
 local at=head.CFrame:PointToWorldSpace(Vector3.new(.15,-head.Size.Y*.18,-head.Size.Z*.52))
 Shards.emit(at,if kind=="red_berry" or kind=="sacred_fruit" then fruit else crumbs,4,head.CFrame.LookVector*.7)
end
local function aimPitch(aim)
 return if typeof(aim)=="Vector3" then math.clamp(math.deg(math.asin(math.clamp(aim.Y,-1,1))),-32,32) else 0
end
local function supportIK(c,joints,key,side,target,weight)
 local ik=joints[key]
 if ik and (not ik.Parent or ik.Target~=target or not target or not target.Parent) then ik:Destroy(); joints[key]=nil; ik=nil end
 if not target or weight<=.01 then if ik then ik.Enabled=false end; return false end
 if not ik then
  local hum=c:FindFirstChildOfClass("Humanoid"); local upper=c:FindFirstChild(side.."UpperArm"); local hand=c:FindFirstChild(side.."Hand")
  if not hum or not upper or not hand then return false end
  ik=Instance.new("IKControl"); ik.Name="LocalCombat"..key; ik.Type=Enum.IKControlType.Position; ik.ChainRoot=upper; ik.EndEffector=hand; ik.Target=target; ik.SmoothTime=.035; ik.Weight=0; ik.Parent=hum; joints[key]=ik
 end
 if side=="Left" then
  Rig.release(joints.ls); Rig.release(joints.le); Rig.release(joints.lw)
 else
  Rig.release(joints.arm); Rig.release(joints.elbow); Rig.release(joints.rw)
 end
 ik.Enabled=true; ik.Weight=math.clamp(weight,0,1); return true
end
local function clearSupport(joints,key)
 local ik=joints[key]; if ik then ik:Destroy(); joints[key]=nil end
end
local function ortho(direction,hint)
 if direction.Magnitude<.001 then return nil end
 local y=direction.Unit
 local x=hint-y*hint:Dot(y)
 if x.Magnitude<.001 then x=Vector3.zAxis-y*Vector3.zAxis:Dot(y) end
 if x.Magnitude<.001 then x=Vector3.xAxis-y*Vector3.xAxis:Dot(y) end
 x=x.Unit
 return CFrame.fromMatrix(Vector3.zero,x,y,x:Cross(y).Unit)
end
local function segmentFrame(localA,localB,worldA,worldB,normal)
 local localAxis=localB-localA; local worldAxis=worldB-worldA
 local source=ortho(localAxis,Vector3.xAxis); local target=ortho(worldAxis,normal)
 if not source or not target then return nil end
 local rot=target*source:Inverse()
 return CFrame.new(worldA-rot:VectorToWorldSpace(localA))*rot
end
local function torsoFrame(c,joints)
 local hr=c:FindFirstChild("HumanoidRootPart"); if not hr then return end
 local lower=childFrame(joints.root,hr.CFrame)
 return childFrame(joints.waist,lower) or (c:FindFirstChild("UpperTorso") and c.UpperTorso.CFrame)
end
local function armSolve(c,joints,right,target,handRot,weight)
 local sh=if right then joints.arm else joints.ls
 local el=if right then joints.elbow else joints.le
 local wr=if right then joints.rw else joints.lw
 local torso=torsoFrame(c,joints); if not torso then return nil end
 local _,upper,s0,s1=frames(sh); local _,lower,e0,e1=frames(el); local _,hand,w0,w1=frames(wr)
 if not upper or not lower or not hand or not s0 or not e0 or not w0 then return nil end
 -- Convert the desired palm frame into a wrist joint center before solving the elbow.
 local desiredHand=CFrame.new(target)*handRot
 local wanted=(desiredHand*w1).Position
 local shoulder=(torso*s0).Position
 local upperLen=(e0.Position-s1.Position).Magnitude
 local lowerLen=(w0.Position-e1.Position).Magnitude
 if upperLen<.05 or lowerLen<.05 then return nil end
 local delta=wanted-shoulder; if delta.Magnitude<.001 then return nil end
 local dir=delta.Unit; local distance=math.clamp(delta.Magnitude,math.abs(upperLen-lowerLen)+.035,upperLen+lowerLen-.035)
 local wrist=shoulder+dir*distance
 local root=c.HumanoidRootPart.CFrame
 -- Outward elbow bias prevents forearms crossing the chest or clipping the head.
 local pole=root:VectorToWorldSpace(Vector3.new(if right then 0.5 else -0.5,-0.7,1.4))
 local bend=pole-dir*pole:Dot(dir)
 if bend.Magnitude<.01 then bend=root.RightVector-dir*root.RightVector:Dot(dir) end
 if bend.Magnitude<.01 then bend=root.UpVector-dir*root.UpVector:Dot(dir) end
 bend=bend.Unit
 local along=(upperLen^2-lowerLen^2+distance^2)/(2*distance)
 local elbow=shoulder+dir*along+bend*math.sqrt(math.max(0,upperLen^2-along^2))
 local normal=(elbow-shoulder):Cross(wrist-elbow)
 -- Keep the elbow plane oriented continuously when the hand travels
 -- across the chest. Flipping the normal at world X=0 twists the arm.
 if normal.Magnitude<.001 then normal=bend:Cross(dir) end
 normal=normal.Unit
 local upFrame=segmentFrame(s1.Position,e0.Position,shoulder,elbow,normal)
 local lowFrame=segmentFrame(e1.Position,w0.Position,elbow,wrist,normal)
 if not upFrame or not lowFrame then return nil end
 local handFrame=CFrame.new(wrist-handRot:VectorToWorldSpace(w1.Position))*handRot
 setJointFrame(sh,torso,upFrame,weight)
 local actualUpper=childFrame(sh,torso) or upFrame
 setJointFrame(el,actualUpper,lowFrame,weight)
 local actualLower=childFrame(el,actualUpper) or lowFrame
 setJointFrame(wr,actualLower,handFrame,weight,true)
 return childFrame(wr,actualLower)
end
local gripCache=setmetatable({}, {__mode="k"})
local function gripGeometry(held)
 local cached=gripCache[held]
 if cached then return cached end
 local primary=held.PrimaryPart; if not primary then return end
 local primaryWeld=primary:FindFirstChildWhichIsA("Weld")
 if not primaryWeld or not primaryWeld.Part0 then return end
 local handToPivot=primaryWeld.C0*primaryWeld.C1:Inverse()*primary.PivotOffset
 local data={parts={},basis=CFrame.identity}
 for _,part in ipairs(held:GetDescendants()) do
  if part:IsA("BasePart") then
   local weld=part:FindFirstChildWhichIsA("Weld")
   if weld and weld.Part0==primaryWeld.Part0 then
    table.insert(data.parts,{weld=weld,relative=handToPivot:Inverse()*weld.C0})
   end
  end
 end
 -- Imported starter assets keep their original geometry. Infer their long shaft
 -- and cross-head axis in grip space; authored models have +Y shaft/+X cutting face.
 if held:GetAttribute("Official") then
  local grip=primary.PivotOffset
  local axes={Vector3.xAxis,Vector3.yAxis,Vector3.zAxis}
  local size=primary.Size
  local lengths={size.X,size.Y,size.Z}
  local order={1,2,3}; table.sort(order,function(a,b) return lengths[a]>lengths[b] end)
  local shaft=axes[order[1]]
  local center=-grip.Position
  if center:Dot(shaft)<0 then shaft=-shaft end
  local face=axes[order[2]]
  local off=center-shaft*center:Dot(shaft)
  if off:Dot(face)<0 then face=-face end
  data.basis=ortho(grip:VectorToObjectSpace(shaft),grip:VectorToObjectSpace(face)) or CFrame.identity
 end
 gripCache[held]=data
 return data
end
local function twoHand(c,joints,held,center,shaft,face,spacing,weight)
 if not held or not joints.rw or not joints.lw then return false end
 local data=gripGeometry(held); if not data then return false end
 local hr=c:FindFirstChild("HumanoidRootPart"); if not hr then return false end
 local root=hr.CFrame
 local axis=shaft.Unit; local across=face-axis*face:Dot(axis)
 if across.Magnitude<.01 then return false end
 across=across.Unit
 local toolBasis=CFrame.fromMatrix(Vector3.zero,across,axis,across:Cross(axis))
 local canonical=root*CFrame.new(center)*toolBasis
 local gripRight=canonical:PointToWorldSpace(Vector3.new(0,spacing*.5,0))
 local gripLeft=canonical:PointToWorldSpace(Vector3.new(0,-spacing*.5,0))
 -- Palm axes wrap around the same shaft. Both hands remain on the same grip
 -- and the striking face is fixed to the authored trajectory, not wrist roll.
 local palmY=root:VectorToWorldSpace(-across)
 local palmX=root:VectorToWorldSpace(axis)
 local rightRot=ortho(palmY,palmX)
 local leftRot=ortho(palmY,-palmX)
 if not rightRot or not leftRot then return false end
 local handFrame=armSolve(c,joints,true,gripRight,rightRot,weight)
 if not handFrame then return false end
 local leftFrame=armSolve(c,joints,false,gripLeft+(handFrame.Position-gripRight),leftRot,weight)
 if not leftFrame then return false end
 local pivot=canonical*data.basis:Inverse()
 -- Anchor the pivot to the solved right hand. The small correction compensates
 -- for different avatar arm lengths without visually stretching the joints.
 pivot=CFrame.new(handFrame.Position-gripRight)*pivot
 for _,entry in ipairs(data.parts) do
  local weld=entry.weld
  if weld.Parent then
   Rig.grip(weld,handFrame:Inverse()*pivot*entry.relative,weight)
  end
 end
 return true
end
-- Propagate the loaded curve from the handle up to the last line guide.
-- The tip attachment belongs to that guide, so the line follows the bend.
local function flexRod(held,joints,bend,turn)
 local data=gripGeometry(held)
 if not data then return end
 local grip=held.PrimaryPart:FindFirstChildWhichIsA("Weld")
 if not grip then return end
 local bends={CFrame.identity}
 for i=2,6 do
  local pivot=CFrame.new(0,.54+(i-1)*.69,-.022*(i-1)^2)
  bends[i]=bends[i-1]*pivot*CFrame.Angles(-bend*i/6,0,0)*pivot:Inverse()
 end
 joints.reelAngle=((joints.reelAngle or 0)+turn)%(2*math.pi)
 local reel=CFrame.new(0,.26,-.24)
 local crank=reel*CFrame.Angles(joints.reelAngle,0,0)*reel:Inverse()
 for _,entry in ipairs(data.parts) do
  local weld=entry.weld
  local part=weld.Part1
  if not part or not weld.Parent then continue end
  local transform=if part.Name=="ReelCrank" then crank else bends[part:GetAttribute("RodJoint")]
  if transform then Rig.grip(weld,grip.C0*transform*entry.relative,1) end
 end
end
local function arcAxes(yaw,elevation)
 local a,b=math.rad(yaw),math.rad(elevation)
 local shaft=Vector3.new(math.sin(a)*math.cos(b),math.sin(b),-math.cos(a)*math.cos(b))
 local down=Vector3.new(math.sin(a)*math.sin(b),-math.cos(b),-math.cos(a)*math.sin(b))
 return shaft,down
end
-- The base Animator continues to drive special states. Ground cycles and
-- ready stances are authored separately; no imported Action clip fights the arms.
local function normalTool(kind)
 if not kind then return false end
 return kind=="angler_spear" or kind=="tide_trident" or kind=="vine_trident" or kind=="sword" or kind=="stone_sword" or kind=="iron_sword" or kind=="ancestral_sword" or kind=="abissalite_sword"
  or kind=="axe" or kind=="stone_axe" or kind=="iron_axe" or kind=="pickaxe" or kind=="stone_pickaxe" or kind=="iron_pickaxe"
  or kind=="wood_hammer" or kind=="stone_hammer" or kind=="iron_hammer" or (kind=="piranha_daggers" or kind=="iron_daggers" or kind=="bone_daggers" or kind=="ruby_daggers") or kind=="wooden_stakes"
end
local function carrySupport(c,joints,held,kind)
 local w=joints.ready
 if w<.015 or not held then clearSupport(joints,"carryIK"); return end
 if (kind=="piranha_daggers" or kind=="iron_daggers" or kind=="bone_daggers" or kind=="ruby_daggers") or kind=="wooden_stakes" then
  clearSupport(joints,"carryIK"); poseJoint(joints.arm,13,0,9,w*.84); poseJoint(joints.ls,13,0,-9,w*.84); poseJoint(joints.elbow,33,0,0,w*.86); poseJoint(joints.le,33,0,0,w*.86); return
 end
 -- Quiet relaxed ready stance: upper arm near torso, forearm forward.
 local heavy=(kind=="fossil_maul" or kind=="abissalite_maul" or kind=="stone_maul")
 local breath=math.sin(joints.idle)*1.6
 poseJoint(joints.arm,(if heavy then 16 else 23)+breath,8,-10,w*.92)
 poseJoint(joints.elbow,(if heavy then 49 else 56)-breath,0,0,w*.95)
 poseJoint(joints.rw,0,0,0,w*.68)
 local primary=held.PrimaryPart; local upper=c:FindFirstChild("LeftUpperArm"); local hand=c:FindFirstChild("LeftHand")
 if not primary or not upper or not hand then clearSupport(joints,"carryIK"); return end
 local target=primary:FindFirstChild("WildsCarryGrip")
 if not target then
  target=Instance.new("Attachment"); target.Name="WildsCarryGrip"
  if (kind=="fossil_maul" or kind=="abissalite_maul" or kind=="stone_maul") then
   local a=primary:FindFirstChild("MaulSupportGrip"); target.CFrame=if a and a:IsA("Attachment") then a.CFrame else CFrame.new(0,.48,0)
  else
   -- The original grip is authoritative; use a short support point rather
   -- than moving the weapon or twisting wrists to an inferred mesh axis.
   local data=gripGeometry(held)
   local blade=kind=="sword" or kind:find("sword",1,true)~=nil
   local short=kind:find("hammer",1,true)~=nil
   local distance=if blade then -.23 elseif short then .12 else .31
   local axis=if data then data.basis.UpVector else Vector3.yAxis
   target.CFrame=primary.PivotOffset*CFrame.new(axis*distance)
  end
  target.Parent=primary
 end
 local lower=c:FindFirstChild("LeftLowerArm")
 local reach=upper.Size.Y+(lower and lower.Size.Y or 1)+hand.Size.Y*.55
 local shoulder=upper:FindFirstChild("LeftShoulderRigAttachment")
 local at=if shoulder and shoulder:IsA("Attachment") then shoulder.WorldPosition else upper.Position
 local distance=(target.WorldPosition-at).Magnitude
 -- Never stretch the left arm across the body if a model/pose is out of reach.
 local weight=ease((reach-distance)/.35)*.94*w
 if weight>.10 and supportIK(c,joints,"carryIK","Left",target,weight) then
  local torso=c:FindFirstChild("UpperTorso"); local ik=joints.carryIK
  if torso and ik then
   local pole=torso:FindFirstChild("WildsCarryElbowPole")
   if not pole then pole=Instance.new("Attachment"); pole.Name="WildsCarryElbowPole"; pole.Position=Vector3.new(-torso.Size.X*.85,-torso.Size.Y*.55,.28); pole.Parent=torso end
   ik.Pole=pole; ik.SmoothTime=.09
   local grip=hand:FindFirstChild("LeftGripAttachment")
   if grip and grip:IsA("Attachment") then ik.EndEffectorOffset=CFrame.new(grip.Position) end
  end
 else
  clearSupport(joints,"carryIK")
  poseJoint(joints.ls,12,0,-9,w*.73); poseJoint(joints.le,22,0,0,w*.75)
 end
end

function Actions.clear(joints)
 clearSupport(joints,"carryIK")
 clearSupport(joints,"bowIK")
 clearSupport(joints,"crossIK")
end

-- The fabric is welded at rest. Swing each fold from the collar, with a
-- slight phase lag across its width. The rig restores C0 before animation.
local function cloak(c,joints,dt,reduced)
 local outfit=if not reduced and c:GetAttribute("WildsOldCloak") then c:FindFirstChild("WildsAccessories") else nil
 if outfit~=joints.outfit then
  joints.outfit=outfit
  joints.folds=nil
 end
 if not outfit then return end
 if not joints.folds or (#joints.folds<5 and os.clock()>=joints.nextFoldCheck) then
  joints.nextFoldCheck=os.clock()+.6
  joints.folds={}
  for _,part in ipairs(outfit:GetChildren()) do
   if part.Name=="CloakFold" and part:IsA("BasePart") then
    local weld=part:FindFirstChildWhichIsA("Weld")
    if weld then table.insert(joints.folds,{weld=weld,half=part.Size.Y*.5,side=weld.C0.X}) end
   end
  end
 end
 local wind=math.clamp(joints.speed/24,0,1)
 local lift=wind*.42+joints.air*.24+joints.flight*.17
 joints.lift=Gait.follow(joints.lift or 0,lift,7,dt)
 for _,fold in ipairs(joints.folds) do
  local weld=fold.weld
  if not weld.Parent then continue end
  local ripple=math.sin(joints.idle*3+fold.side*1.6)*(.018+.043*wind)
  local pivot=CFrame.new(0,fold.half,0)
  local angle=CFrame.Angles(-.06-joints.lift+ripple,0,joints.turn*.08+fold.side*.055*wind)
  Rig.grip(weld,weld.C0*pivot*angle*pivot:Inverse(),1)
 end
end

function Actions.apply(c,hr,joints,locomotion,speed,crouching,dt,reduced)
 cloak(c,joints,dt,reduced)
 local maul=c:FindFirstChild("WildsHeld")
 local heldKind=maul and maul:GetAttribute("Kind")
 local own=c==player.Character
 local now=workspace:GetServerTimeNow()
 local heavyAt=c:GetAttribute("WildsMaulAt") or -100
 local heavyDuration=c:GetAttribute("WildsMaulDuration") or Items.Maul.Windup
 local heavyActive=(heldKind=="fossil_maul" or heldKind=="abissalite_maul" or heldKind=="stone_maul") and now-heavyAt<heavyDuration+.55
 local running=locomotion and joints.run>.30 and speed>10
 if joints.held~=maul then
  Actions.clear(joints)
  joints.held=maul
  joints.ready=0
  joints.equipTime=0
 end
 joints.equipTime=(joints.equipTime or 0)+dt
 local draw=ease(joints.equipTime/.16)
 local carrying=(normalTool(heldKind) or (heldKind=="fossil_maul" or heldKind=="abissalite_maul" or heldKind=="stone_maul")) and not heavyActive and locomotion and not running and not crouching
 joints.ready=Gait.follow(joints.ready or 0,if carrying then 1 else 0,18,dt)
 if heavyActive then clearSupport(joints,"carryIK") end
 if (heldKind=="fossil_maul" or heldKind=="abissalite_maul" or heldKind=="stone_maul") and not heavyActive then carrySupport(c,joints,maul,heldKind) end
 if heldKind~="glacial_bow" and heldKind~="wood_bow" then clearSupport(joints,"bowIK") end
 if heldKind~="wood_crossbow" then clearSupport(joints,"crossIK") end
 local rest=heldKind and maul:GetAttribute("FishRest")
 if rest and maul.PrimaryPart then
  local spine=maul.PrimaryPart
  local torso=torsoFrame(c,joints)
  local weld=spine:FindFirstChildWhichIsA("Weld")
  if torso and weld then
   local eat=c:GetAttribute("WildsEatingAt")
   local pose=rest
   if eat then
    local phase=math.clamp((now-eat)/(c:GetAttribute("WildsEatDuration") or 1.65),0,1)
    local lift=ease(phase*7)*(1-ease((phase-.88)*9))
    local bite=math.floor(phase*4)
    if joints.eatStamp~=eat then joints.eatStamp=eat; joints.eatBites=0 end
    if bite>joints.eatBites and bite<4 then joints.eatBites=bite; biteCrumbs(c,heldKind) end
    pose=rest:Lerp(CFrame.new(0,.48+.14*math.cos(phase*8*math.pi),-.99)*CFrame.Angles(.44,0,.04),lift)
    poseJoint(joints.neck,-20,0,0,lift)
   elseif c:GetAttribute("WildsCooking") then
    local t=now-(c:GetAttribute("WildsCookingAt") or now)
    pose=rest:Lerp(CFrame.new(0,-.62,-1.72)*CFrame.Angles(1.18+.14*math.sin(3*t),0,0),ease(t/.32))
    poseJoint(joints.neck,-19,0,0,draw)
   end
   weld.C0=pose
   for _,side in ipairs({-1,1}) do
    local palm=spine:FindFirstChild(if side==1 then "PalmR" else "PalmL")
    if palm then
     local point=(torso*weld.C0*palm.CFrame).Position
     local rot=torso.Rotation*CFrame.Angles(math.rad(96),side*.32,side*1.35)
     if not armSolve(c,joints,side==1,point,rot,draw) then
      poseJoint(if side==1 then joints.arm else joints.ls,72,0,-side*16,draw)
     end
    end
   end
   return
  end
 end
 if heldKind=="iron_flail" then
  local phase=c:GetAttribute("WildsFlailPhase")
  local start=c:GetAttribute("WildsFlailChargeAt")
  local release=c:GetAttribute("WildsFlailReleaseAt")
  local impact=c:GetAttribute("WildsFlailImpactAt")
  local returnDuration=c:GetAttribute("WildsFlailReturnDuration") or .16
  local finish=c:GetAttribute("WildsFlailReturnAt")
  local t=if type(start)=="number" then math.max(0,now-start) else 0
  local held=if type(release)=="number" and type(start)=="number" then math.max(0,release-start) else t
  local useFactor=c:GetAttribute("WildsFlailUseFactor") or 1
  local a=Items.flailAngle(held*useFactor)
  local blend=if phase=="charge" then ease(t/.24) elseif phase then 1 else 0
  joints.flailBlend=Gait.follow(joints.flailBlend or 0,blend,20,dt)
  local w=math.max(draw*.8,joints.flailBlend)
  local swing=math.sin(a)
  local lift=if phase=="charge" then ease(t/.24) elseif phase then 1 else 0
  local snap=if type(release)=="number" then ease((now-release)*useFactor/Items.Flail.CastTime) else 0
  local recall=if type(impact)=="number" then ease((now-impact)/returnDuration) else 0
  local rest=if type(finish)=="number" then ease((now-finish)/.30) else 0
  local upper=24+(90+7*swing)*lift-76*snap+18*recall
  local elbow=35+(32+8*math.cos(a))*lift-47*snap+27*recall
  local twist=(12+14*math.cos(a))*lift-24*snap
  local roll=(13+7*swing)*lift-23*snap
  local targetArm=if phase then upper+(24-upper)*rest else 24
  local targetElbow=if phase then elbow+(35-elbow)*rest else 35
  local targetTwist=if phase then twist*(1-rest) else 0
  local targetRoll=if phase then roll*(1-rest)+13*rest else 13
  joints.flailArm=Gait.follow(joints.flailArm or 24,targetArm,24,dt)
  joints.flailElbow=Gait.follow(joints.flailElbow or 35,targetElbow,24,dt)
  joints.flailTwist=Gait.follow(joints.flailTwist or 0,targetTwist,24,dt)
  joints.flailRoll=Gait.follow(joints.flailRoll or 13,targetRoll,24,dt)
  poseJoint(joints.arm,joints.flailArm,joints.flailTwist,joints.flailRoll,w)
  poseJoint(joints.elbow,joints.flailElbow,0,0,w)
  poseJoint(joints.rw,22*swing*lift*(1-snap),0,22*math.cos(a)*lift*(1-snap),w)
  poseJoint(joints.ls,22+12*snap,0,-27,w*joints.flailBlend*(1-rest))
  poseJoint(joints.le,34,0,0,w*joints.flailBlend*(1-rest))
  poseJoint(joints.waist,4*lift-15*snap+8*recall,8*swing*lift*(1-snap)+17*snap,-6,w*joints.flailBlend*(1-rest))
  poseJoint(joints.neck,-4,0,4,w*joints.flailBlend*(1-rest))
  return
 end
 if heldKind=="ancestral_fists" then
  -- Use an authored joint arc instead of solving two overextended hands
  -- every frame. The server's descent timestamp is latched; velocity noise
  -- cannot switch the pose back to the raised position.
  local stamp=c:GetAttribute("WildsMaulAt")
  local t=if type(stamp)=="number" then now-stamp else 10
  local landed=c:GetAttribute("WildsFistsImpactAt")
  local fall=c:GetAttribute("WildsFistsFallAt")
  local after=if type(landed)=="number" and type(stamp)=="number" and landed>=stamp then math.max(0,now-landed) else nil
  local descending=if type(fall)=="number" and type(stamp)=="number" and fall>=stamp then now-fall else nil
  if joints.fistStamp~=stamp then
   joints.fistStamp=stamp; joints.fistStrike=0; joints.fistWeight=0
  end
  local lift,strike,recovery,weight=Gait.fistArc(t,descending,after)
  joints.fistStrike=math.max(joints.fistStrike or 0,strike)
  strike=joints.fistStrike
  joints.fistWeight=Gait.follow(joints.fistWeight or 0,weight,26,dt)
  local w=joints.fistWeight
  if w>.008 then
   local load=lift*(1-strike)
   local hit=strike*(1-recovery)
   local shoulder=28+132*load+19*hit
   local elbow=56-30*load-42*hit
   local spread=12+9*load+5*hit
   poseJoint(joints.arm,shoulder,0,spread,w)
   poseJoint(joints.ls,shoulder,0,-spread,w)
   poseJoint(joints.elbow,elbow,0,0,w)
   poseJoint(joints.le,elbow,0,0,w)
   poseJoint(joints.rw,-8+18*hit,0,0,w)
   poseJoint(joints.lw,-8+18*hit,0,0,w)
   poseJoint(joints.waist,-10*load-30*hit,0,0,w)
   poseJoint(joints.neck,6*load+16*hit,0,0,w*.8)
   local knee=18*load+36*hit
   crouchPose(joints.root,0,.29*hit,w)
   crouchPose(joints.lh,knee,0,w); crouchPose(joints.rh,knee,0,w)
   crouchPose(joints.lk,-knee*2,0,w); crouchPose(joints.rk,-knee*2,0,w)
   crouchPose(joints.la,knee,0,w); crouchPose(joints.ra,knee,0,w)
  elseif locomotion then
   local guard=draw*(1-joints.run)*.83
   poseJoint(joints.arm,15,10,11,guard); poseJoint(joints.ls,20,-10,-11,guard)
   poseJoint(joints.elbow,64,0,0,guard); poseJoint(joints.le,78,0,0,guard)
  end
  return
 end
 if (heldKind=="fossil_maul" or heldKind=="abissalite_maul" or heldKind=="stone_maul") then
  local stamp=c:GetAttribute("WildsMaulAt"); local duration=c:GetAttribute("WildsMaulDuration") or Items.Maul.Windup
  local t=if type(stamp)=="number" then workspace:GetServerTimeNow()-stamp else 100
  local active=t>=0 and t<duration+.55
  if active then
   local phase=t/math.max(.1,duration)
   local lift=ease(phase/.64)
   local strike=ease((phase-.68)/.32)
   local recoil=Gait.compression(t-duration)
   local recover=ease((t-duration-.055)/.495)
   local blend=ease(t/.09)*(1-recover)
   local center=Vector3.new(.18,.18,-.85):Lerp(Vector3.new(.06,2.02,.65),lift):Lerp(Vector3.new(0,-.58,-1.55),strike):Lerp(Vector3.new(.18,.18,-.85),recover)
   -- Shaft sweeps from over and BEHIND the head through the forward arc.
   -- At contact the +X metal face points downward along the swing plane.
   local elevation=26+128*lift-181*strike+53*recover
   local shaft,face=arcAxes(0,elevation)
   poseJoint(joints.waist,15*lift-44*strike,0,0,blend*.93)
   poseJoint(joints.neck,-5*lift+13*strike,0,0,blend*.55)
   local knee=10+strike*29+recoil*15
   crouchPose(joints.root,0,.07+strike*.19+recoil*.12,blend); crouchPose(joints.lh,knee*.5,0,blend*.78); crouchPose(joints.rh,knee*.5,0,blend*.78)
   crouchPose(joints.lk,-knee,0,blend*.78); crouchPose(joints.rk,-knee,0,blend*.78)
   crouchPose(joints.la,knee*.5,0,blend*.78); crouchPose(joints.ra,knee*.5,0,blend*.78)
   if not twoHand(c,joints,maul,center,shaft,face,.64,blend) then
    poseJoint(joints.arm,35+lift*142-strike*140,0,-12,blend); poseJoint(joints.ls,35+lift*142-strike*140,0,12,blend)
    poseJoint(joints.elbow,22+lift*40-strike*42,0,0,blend); poseJoint(joints.le,22+lift*40-strike*42,0,0,blend)
   end
  end
  return
 end
 local bow=maul
 if bow and (heldKind=="bee_scroll" or heldKind=="vine_trident" or heldKind=="dead_grimoire" or heldKind=="autoseeder") then
  local at=c:GetAttribute("WildsBeeCastAt"); local t=if type(at)=="number" then workspace:GetServerTimeNow()-at else 10
  local charge=if t>=0 and t<.55 then ease(t/.11)*(1-ease((t-.22)/.33)) else 0
  local send=if t>=0 and t<.55 then ease((t-.10)/.10)*(1-ease((t-.27)/.28)) else 0
  local cast=math.max(charge,send)
  local w=math.max(draw,cast)
  local sweep=if heldKind=="autoseeder" then 1 else -1
  poseJoint(joints.arm,23+charge*18,9+send*8,7,.85*w)
  poseJoint(joints.elbow,52-send*19,0,0,.88*w)
  poseJoint(joints.ls,10+send*69,-8,-15-sweep*charge*13,(.39+.58*cast)*w)
  poseJoint(joints.le,25+charge*30-21*send,0,0,(.5+.38*cast)*w)
  poseJoint(joints.lw,9*send,0,24*sweep*send,cast)
  poseJoint(joints.waist,3*charge-10*send,-12*charge+20*send,4*sweep*send,.75*cast)
  poseJoint(joints.neck,-3*charge+5*send,6*charge-9*send,0,.65*cast)
  return
 end
 if bow and (heldKind=="glow_staff" or heldKind=="ruby_staff" or heldKind=="improvised_staff" or heldKind=="frost_staff" or heldKind=="rooter") then
  local at=c:GetAttribute("WildsMagicAt"); local t=if type(at)=="number" then workspace:GetServerTimeNow()-at else 10
  local prep=if t>=0 and t<.5 then ease(t/.09)*(1-ease((t-.12)/.10)) else 0
  local push=if t>=0 and t<.5 then ease(t/.10)*(1-ease((t-.18)/.32)) else 0
  local pitch=aimPitch(c:GetAttribute("WildsMagicAim"))
  local rooted=heldKind=="rooter"
  local cast=math.max(prep,push)
  local w=math.max(draw,cast)
  local arc=if rooted then 28*prep-18*push else 0
  poseJoint(joints.arm,20-9*prep+(48+pitch*.7)*push+arc,-14*prep+10*push,9+14*prep,(.63+.36*push)*w)
  poseJoint(joints.elbow,44+24*prep-30*push,0,0,(.72+.26*push)*w)
  poseJoint(joints.rw,arc*.4,0,12*push,cast)
  poseJoint(joints.ls,12+27*prep,-8,-14-push*23,(.40+.38*cast)*w)
  poseJoint(joints.le,30+prep*21,0,0,.56*w)
  poseJoint(joints.waist,7*prep-(if rooted then 20 else 12)*push,-14*prep+18*push,0,.84*cast)
  poseJoint(joints.neck,5*push,0,0,.65*cast)
  return
 end
 if bow and heldKind=="tree_launcher" then
  local stamp=c:GetAttribute("WildsCrossbowFireAt")
  local kick=if type(stamp)=="number" then math.clamp(1-(workspace:GetServerTimeNow()-stamp)/.22,0,1) else 0
  local w=math.max(draw,kick)
  poseJoint(joints.arm,43+kick*13+aimPitch(c:GetAttribute("WildsCrossbowAim"))*.40,0,-6,w*.9)
  poseJoint(joints.elbow,39+kick*10,0,0,w*.88)
  poseJoint(joints.ls,50,-8,9,w*.81); poseJoint(joints.le,36,0,0,w*.81)
  Rig.add(joints.waist,9*kick,-5*kick,0); return
 end
 if bow and bow:GetAttribute("Kind")=="wood_crossbow" then
  local stamp=c:GetAttribute("WildsCrossbowLoadAt"); local readyAt=c:GetAttribute("WildsCrossbowReadyAt")
  local load=if type(stamp)=="number" and type(readyAt)=="number" then math.clamp((now-stamp)/math.max(.05,readyAt-stamp),0,1) else 0
  local loaded=type(readyAt)=="number" and now>=readyAt
  local fire=c:GetAttribute("WildsCrossbowFireAt"); local kick=if type(fire)=="number" then math.clamp(1-(now-fire)/.18,0,1) else 0
  load=ease(load)
  for _,a in ipairs(bow:GetDescendants()) do
   if a:IsA("Attachment") and a.Name=="CrossbowStringPoint" then a.Position=Vector3.new(0,.52,-1.39+load*1.32)
   elseif a:IsA("BasePart") and (a.Name=="LoadedBolt" or a.Name=="LoadedTip") then a.Transparency=if loaded then (if c:GetAttribute("WildsStealth") then .7 else 0) else 1 end
  end
  local lift=math.max(kick,draw*(if type(readyAt)=="number" then .91 else .66))
  poseJoint(joints.arm,41+24*load+kick*9+aimPitch(c:GetAttribute("WildsCrossbowAim"))*.35,0,-8,lift)
  poseJoint(joints.elbow,27+kick*12,0,0,lift)
  local support=bow:FindFirstChild("CrossbowSupport",true)
  local stringPoint=bow:FindFirstChild("CrossbowStringPoint",true)
  local target=if type(readyAt)=="number" and not loaded then stringPoint else support
  if not supportIK(c,joints,"crossIK","Left",target,lift) then poseJoint(joints.ls,58+math.sin(load*math.pi)*10,8,22,lift); poseJoint(joints.le,32,0,0,lift) end
  poseJoint(joints.waist,9*kick,-8,-4*math.sin(load*math.pi),lift*.75)
  return
 end
 if bow and (heldKind=="glacial_bow" or heldKind=="wood_bow") then
  local stamp=c:GetAttribute("WildsBowAt"); local duration=c:GetAttribute("WildsBowDuration") or .72
  local t=if type(stamp)=="number" then workspace:GetServerTimeNow()-stamp else 100
  local drawing=t>=0 and t<duration; local release=t>=duration and t<duration+.22
  local pull=if drawing then math.clamp(t/duration,0,1) else 0
  pull=pull*pull*(3-2*pull)
  local grip=bow:FindFirstChild("BowGrip"); local drawPoint=grip and grip:FindFirstChild("DrawPoint")
  if drawPoint then drawPoint.Position=Vector3.new(0,0,.27+pull*.85) end
  local ammo=c:GetAttribute("WildsBowAmmo"); local tipColor=if ammo=="arrow_abissalite" then Color3.fromRGB(87,222,255) elseif ammo=="arrow_iron" then Color3.fromRGB(180,195,200) elseif ammo=="arrow_tusk" then Color3.fromRGB(226,211,168) else Color3.fromRGB(154,160,151)
  for _,name in ipairs({"NockedShaft","NockedTip","NockedFeather"}) do
   local part=bow:FindFirstChild(name); if part then part.Transparency=if drawing then (if c:GetAttribute("WildsStealth") then .7 else 0) else 1; if name=="NockedTip" then part.Color=tipColor; part.Material=if ammo=="arrow_abissalite" then Enum.Material.Neon else Enum.Material.Slate end
    local w=part:FindFirstChildWhichIsA("Weld"); if w then local original=w:GetAttribute("BowRest"); if not original then original=w.C0; w:SetAttribute("BowRest",original) end; w.C0=original*CFrame.new(0,0,pull*.85) end
   end
  end
  -- Left arm presents the bow, right hand pulls the string toward the cheek; release follows through.
  local pose=if drawing then .35+.65*ease(t/.10) elseif release then .35+.65*(1-ease((t-duration)/.22)) else .35*draw
  local aim=aimPitch(c:GetAttribute("WildsBowAim"))
  poseJoint(joints.ls,76+aim*.65,0,6,pose); poseJoint(joints.le,12,0,0,pose)
  local follow=if release then 1-ease((t-duration)/.22) else 0
  poseJoint(joints.waist,3*follow,-13*(pull+follow),-3*pull,pose)
  poseJoint(joints.neck,aim*.35,8*(pull+follow),0,pose)
  if not supportIK(c,joints,"bowIK","Right",drawPoint,if drawing then pose else 0) then
   poseJoint(joints.arm,22+32*follow,-22*follow,10+11*follow,pose); poseJoint(joints.elbow,28+36*follow,0,0,pose)
  end
  return
 end
 local eat=c:GetAttribute("WildsEatingAt")
 if type(eat)=="number" then
  local t=workspace:GetServerTimeNow()-eat
  local duration=c:GetAttribute("WildsEatDuration") or 1.65
  local interval=duration/4
  if t>=0 and t<duration then
   if heldKind and Items.Definitions[heldKind] and Items.Definitions[heldKind].potion then
    local sip=ease(t/.24)*(1-ease((t-duration+.2)/.2))
    poseJoint(joints.arm,48,28,-17,sip)
    poseJoint(joints.elbow,115,0,0,sip)
    poseJoint(joints.rw,22,0,-14,sip)
    poseJoint(joints.neck,13,-9,0,sip)
    return
   end
   if joints.eatStamp~=eat then joints.eatStamp=eat; joints.eatBites=0 end
   local bite=math.min(3,math.floor(t/interval))
   if bite>joints.eatBites then joints.eatBites=bite; biteCrumbs(c,heldKind) end
   local lift=.5+.5*math.cos(t/interval*2*math.pi)
   local blend=ease(t/.14)*(1-ease((t-duration+.15)/.15))
   poseJoint(joints.arm,33+9*lift,28,-16,blend)
   poseJoint(joints.elbow,92+16*lift,0,0,blend)
   poseJoint(joints.rw,7,0,-10,blend)
   poseJoint(joints.waist,-5,6,0,blend*.71)
   poseJoint(joints.neck,-11+6*lift,-10,3,blend*.83)
   return
  end
 end
 local cast=c:GetAttribute("FishCastAt")
 if cast and heldKind and heldKind:match("_rod$") then
  local t=now-cast
  local wind=ease(t/.26)-ease((t-.26)/.19)
  local follow=ease((t-.28)/.17)*(1-ease((t-.45)/.31))
  local pull=if c:GetAttribute("FishPull") then math.sin(t*12) else 0
  local jerk=if c:GetAttribute("FishFight") then math.sin(t*29)*4 else 0
  local lift=c:GetAttribute("FishLift")
  local raise=if lift then ease((now-lift)/.26) else 0
  local aim=hr.CFrame:PointToObjectSpace(c:GetAttribute("FishTarget") or hr.Position)
  local turn=math.clamp(-aim.X*2,-32,32)
  local w=ease(t/.16)
  local reel=if c:GetAttribute("FishPull") then 1 else 0
  local grip=Vector3.new(.32,.09,-1.22)
   +Vector3.new(.18,1.32,1.45)*wind+Vector3.new(-.17,-.17,-.48)*follow
   +Vector3.new(0,.1*pull+.46*raise,.16*reel+.21*raise)
  local shaft=arcAxes(-turn,31+119*wind-25*follow+jerk+pull*6+42*raise)
  poseJoint(joints.waist,-5+21*wind-11*follow+12*raise,turn*.53+19*wind-8*follow,2*pull,w)
  poseJoint(joints.neck,-5*wind+6*follow,-turn*.25,0,w*.7)
  if not twoHand(c,joints,maul,grip,shaft,Vector3.xAxis,.46,w) then
   poseJoint(joints.arm,25+108*wind-17*follow+5*pull+jerk+44*raise,turn,-9,w)
   poseJoint(joints.elbow,10+24*wind+6*pull,0,0,w)
   poseJoint(joints.ls,48+pull*7,-15,21,w)
   poseJoint(joints.le,33+pull*11,0,0,w)
  end
  local strain=if c:GetAttribute("FishFight") then .107+.009*jerk else .046*reel
  flexRod(maul,joints,strain+.05*wind-.058*follow+.04*raise,dt*reel*11)
  return
 end
 if c:GetAttribute("WildsCooking") then
  local t=now-(c:GetAttribute("WildsCookingAt") or now)
  local w=ease(t/.23)
  local target=c:GetAttribute("WildsCookingTarget")
  local direction=if typeof(target)=="Vector3" then hr.CFrame:PointToObjectSpace(target) else Vector3.zero
  local turn=math.clamp(-direction.X*6,-21,21)
  local tend=math.sin(t*2.8)
  poseJoint(joints.arm,55+tend*5,turn*.5,-7,w*.94)
  poseJoint(joints.elbow,21-tend*5,0,0,w*.93)
  poseJoint(joints.rw,0,0,math.sin(t*2)*29,w)
  poseJoint(joints.waist,-11,turn,0,w*.83); poseJoint(joints.neck,-7,0,0,w*.68)
  return
 end
 if not normalTool(heldKind) then
  local work=c:GetAttribute("LocalWorkAt")
  if locomotion and type(work)=="number" and now-work<.44 then
   local t=now-work
   local reach=ease(t/.12)*(1-ease((t-.15)/.29))
   local planting=c:GetAttribute("LocalWorkPlant")
   poseJoint(joints.arm,if planting then 34 else 62,8,-8,reach)
   poseJoint(joints.elbow,18,0,0,reach)
   poseJoint(joints.ls,if planting then -14 else 36,-7,-12,reach*.8)
   poseJoint(joints.le,31,0,0,reach*.8)
   poseJoint(joints.waist,if planting then -25 else -10,12,0,reach*.85)
   poseJoint(joints.neck,-8,-5,0,reach*.64)
   return
  end
  if heldKind and locomotion then
   local light=heldKind=="torch" or heldKind=="colored_torch" or heldKind=="abissalite_lantern" or heldKind=="old_lantern"
   local w=draw*(if light then .91 else .63)
   poseJoint(joints.arm,if light then 27 else 14,0,if light then 19 else 7,w)
   poseJoint(joints.elbow,if light then 48 else 35,0,0,w)
   poseJoint(joints.rw,0,0,0,w)
  end
  return
 end
 local start=c:GetAttribute("WildsSwingAt")
 local kind=c:GetAttribute("WildsSwingKind")
 local item=c:GetAttribute("WildsSwingItem")
 local predicted=false
 if own then
  local localStart=c:GetAttribute("LocalSwordStart")
  if type(localStart)=="number" and (not start or localStart>=start-.30) then
   start=localStart; kind="sword"; item=c:GetAttribute("LocalSwordItem"); predicted=true
  elseif kind=="sword" then start=nil end
 end
 local held=maul
 local weapon=item and Items.Definitions[item]
 local elapsed=if type(start)=="number" then now-start else math.huge
 if kind=="sword" then elapsed*=c:GetAttribute("WildsUseFactor") or 1 end
 local validSword=kind=="sword" and weapon and weapon.kind=="weapon" and not weapon.ranged and not weapon.magic and not weapon.summon and not weapon.slam and weapon.model==heldKind
 local toolFactor=c:GetAttribute("WildsToolFactor") or 1
 local validTool=kind=="tool" and not (heldKind=="sword" or heldKind:find("sword",1,true) or (heldKind=="piranha_daggers" or heldKind=="iron_daggers" or heldKind=="bone_daggers" or heldKind=="ruby_daggers") or heldKind=="wooden_stakes")
 local duration=if validSword then math.max((weapon.impact or .12)+.06,(weapon.interval or .58)*.92) else .68/toolFactor
 local attacking=(validSword or validTool) and elapsed>=0 and elapsed<duration
 if not attacking then
  carrySupport(c,joints,held,heldKind)
  return
 end
 -- Blend carry back in after the recovery.
 joints.ready=0
 clearSupport(joints,"carryIK")
 if kind=="sword" then
  local side=(if predicted then c:GetAttribute("LocalSwordSide") else c:GetAttribute("WildsSwingSide")) or 1
  local impact=weapon.impact or .12
  local prep=ease(elapsed/math.max(.02,impact*.52))
  local swing=Gait.cut(elapsed,impact,duration)
  local recoverStart=math.min(duration-.035,impact+duration*.17)
  local recover=ease((elapsed-recoverStart)/math.max(.035,duration-recoverStart))
  local w=(1-recover)*ease(elapsed/math.max(.042,impact*.43))
  if heldKind=="angler_spear" or heldKind=="tide_trident" or heldKind=="vine_trident" then
   -- Load at the hip, thrust through the contact frame, then retract.
   local jab=ease((elapsed-impact*.42)/(impact*.58))
   local reach=jab*(1-recover)
   local load=prep*(1-jab)
   local grip=Vector3.new(.28,.03,-.91)+Vector3.new(.24,-.26,.71)*load
    +Vector3.new(-.24,.24,-1.14)*reach
   local shaft=arcAxes(5*side*load,16+8*load-17*reach)
   poseJoint(joints.waist,5*load-15*reach,20*load-18*reach,0,w)
   poseJoint(joints.neck,7*reach,-9*load+7*reach,0,w*.73)
   if not twoHand(c,joints,held,grip,shaft,Vector3.xAxis,.68,w) then
    poseJoint(joints.arm,28+56*reach-20*load,-15*load,-9,w)
    poseJoint(joints.elbow,50-46*reach,0,0,w)
    poseJoint(joints.ls,42+35*reach,0,18,w)
   end
  elseif weapon.dual then
   -- Mirrored sword-like cross-body cuts, one hand at a time.
   -- Preserve the separate ancestral stakes pose.
   local right=side==1
   local shoulder=if right then joints.arm else joints.ls
   local elbow=if right then joints.elbow else joints.le
   local wrist=if right then joints.rw else joints.lw
   local off=if right then joints.ls else joints.arm
   local offElbow=if right then joints.le else joints.elbow
   local sign=if right then 1 else -1
   if heldKind=="wooden_stakes" then
    local roll=sign*(12+prep*13-swing*22)
    poseJoint(shoulder,24+prep*34+swing*21,sign*(-21*prep+29*swing),roll,w)
    poseJoint(elbow,29+prep*46-swing*53,0,0,w)
    poseJoint(wrist,0,sign*(prep*8-swing*12),0,w*.55)
    poseJoint(off,22,0,-sign*13,w*.72); poseJoint(offElbow,48,0,0,w*.76)
    poseJoint(joints.waist,3*swing,sign*(-11*prep+21*swing),-sign*3*swing,w*.86)
    poseJoint(joints.neck,-2*swing,sign*(5*prep-7*swing),0,w*.5)
   else
    local pitch,yaw,roll,bend,twist=Gait.daggerCut(prep,swing,recover)
    poseJoint(shoulder,pitch,sign*yaw,sign*roll,w)
    poseJoint(elbow,bend,0,0,w)
    poseJoint(wrist,-8+18*swing,sign*(8*prep-12*swing),0,w*.75)
    poseJoint(off,24,0,-sign*12,w*.78); poseJoint(offElbow,55,0,0,w*.82)
    poseJoint(joints.waist,-4*prep-7*swing,sign*twist,-sign*3*swing,w*.9)
    poseJoint(joints.neck,2*prep-3*swing,sign*(10*prep-13*swing),0,w*.55)
   end
  else
   local back=Vector3.new(side*.62,.70,-.12)
   local forward=Vector3.new(-side*.62,.42,-.86)
   local rest=Vector3.new(.10,.18,-.92)
   local center=rest:Lerp(back,prep):Lerp(forward,swing):Lerp(rest,recover)
   center+=Vector3.new(0,side*.16,-.28)*math.sin(math.pi*swing)
   if locomotion then Rig.add(joints.root,0,side*6*(swing-prep*.5)*w,0,.065*swing*w) end
   local yaw=side*(24+88*prep-176*swing)
   local elev=37+15*prep-21*swing+side*(9*prep-18*swing)
   local shaft=arcAxes(yaw,elev)
   local angle=math.rad(yaw)
   local edge=Vector3.new(-side*math.cos(angle),-.13,-side*math.sin(angle))
   poseJoint(joints.waist,-5*prep-6*swing,side*(-24*prep+49*swing),-side*4*swing,w*.93)
   poseJoint(joints.neck,2*prep-3*swing,side*(13*prep-23*swing),0,w*.55)
   if not twoHand(c,joints,held,center,shaft,edge,.42,w) then
    poseJoint(joints.arm,50+prep*28-swing*20,side*(-46*prep+82*swing),-12,w); poseJoint(joints.ls,50+prep*28-swing*20,side*(-46*prep+82*swing),12,w)
    poseJoint(joints.elbow,48-25*swing,0,0,w); poseJoint(joints.le,48-25*swing,0,0,w)
   end
  end
 else
  local t=elapsed*(c:GetAttribute("WildsToolFactor") or 1)
  if t>.68 or not held then return end
  local prep=ease(t/.19); local strike=ease((t-.19)/.11)
  local rebound=Gait.compression(t-.30)
  local settle=ease((t-.34)/.34); local w=ease(t/.075)*(1-settle)
  local tool=held:GetAttribute("Kind") or (weapon and weapon.model) or ""
  local rest=Vector3.new(.13,.10,-.82)
  local isPick=tool:find("pickaxe",1,true)~=nil
  local isAxe=not isPick and tool:find("axe",1,true)~=nil
  local isHammer=not isPick and not isAxe
  local raised=if isAxe then Vector3.new(.85,1.58,.36) elseif isPick then Vector3.new(.15,1.92,.58) else Vector3.new(.42,1.18,.12)
  local contact=if isAxe then Vector3.new(.07,.06,-1.42) elseif isPick then Vector3.new(.06,-.25,-1.42) else Vector3.new(.12,.05,-1.20)
  local center=rest:Lerp(raised,prep):Lerp(contact,strike):Lerp(rest,settle)
  local elev=if isAxe then 48+95*prep-106*strike elseif isPick then 38+111*prep-166*strike else 43+71*prep-92*strike
  elev+=rebound*(if isHammer then 13 else 6)
  if locomotion then
   local absorb=(strike*.65+rebound*.35)*w*(1-joints.crouch)
   Rig.add(joints.root,0,0,0,.085*absorb)
   Rig.add(joints.lh,9*absorb,0,0); Rig.add(joints.rh,9*absorb,0,0)
   Rig.add(joints.lk,-18*absorb,0,0); Rig.add(joints.rk,-18*absorb,0,0)
   Rig.add(joints.la,9*absorb,0,0); Rig.add(joints.ra,9*absorb,0,0)
  end
  local yaw=if isAxe then 10+40*prep-50*strike else 5*prep-5*strike
  local shaft,face=arcAxes(yaw,elev)
  if isAxe then
   -- A wood axe cuts with its actual +X blade, aimed into the tree, rather
   -- than the broad side. Cross-head tools use the rotating downstroke face.
   face=Vector3.new(-.10*prep,-.20,-1)
  end
  poseJoint(joints.waist,9*prep-23*strike,if isAxe then -21*prep+30*strike else -7*prep+11*strike,0,w*.88)
  poseJoint(joints.neck,-3*prep+8*strike,0,0,w*.55)
  if not twoHand(c,joints,held,center,shaft,face,if isHammer then .26 else .60,w) then
   poseJoint(joints.arm,28+prep*105-strike*92,-17*prep+22*strike,-12,w); poseJoint(joints.ls,28+prep*105-strike*92,-17*prep+22*strike,12,w)
   poseJoint(joints.elbow,32+prep*27-strike*35,0,0,w); poseJoint(joints.le,32+prep*27-strike*35,0,0,w)
  end
 end
end

return Actions

