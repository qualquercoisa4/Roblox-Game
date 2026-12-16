-- All transforms are local to this client. Before the Animator runs again,
-- put back the original pose, including joints it may skip on the next frame.
local Rig={}
local previous={}
local gripPrevious={}
local function restore()
 for joint,pose in pairs(previous) do if joint.Parent then joint.Transform=pose end end
 table.clear(previous)
 for weld,original in pairs(gripPrevious) do if weld.Parent then weld.C0=original end end
 table.clear(gripPrevious)
end
local function jointAt(c,names,childName)
 for _,name in ipairs(names) do
  local j=c:FindFirstChild(name,true)
  if j and (j:IsA("Motor6D") or j:IsA("AnimationConstraint")) then return j end
 end
 -- Upgraded avatar joints may not use the classic Motor6D names. Match the
 -- downstream limb as well, so knee bends are not silently omitted.
 for _,j in ipairs(c:GetDescendants()) do
  if j:IsA("Motor6D") or j:IsA("AnimationConstraint") then
   if table.find(names,j.Name) then return j end
   if childName then
    local part=if j:IsA("Motor6D") then j.Part1 else j.Attachment1 and j.Attachment1.Parent
    if part and part.Name==childName then return j end
   end
  end
 end
 return nil
end
-- A crouch is an authored lower-body pose, not an additive tilt on top of
-- the standard walking animation. Work in each joint's attachment basis.
local function jointBasis(j)
 if j:IsA("Motor6D") then return j.C0 end
 return if j.Attachment0 then j.Attachment0.CFrame else CFrame.identity
end
local function crouchPose(j,angle,drop,weight)
 if not j or not j.Parent or weight<=0 then return end
 local old=j.Transform
 if previous[j]==nil then previous[j]=old end
 local basis=jointBasis(j)
 local target=CFrame.new(basis:VectorToObjectSpace(Vector3.new(0,-drop,0)))*CFrame.fromAxisAngle(basis:VectorToObjectSpace(Vector3.xAxis),math.rad(angle))
 j.Transform=old:Lerp(target,weight)
end
-- Combat rotations are defined in the parent body's anatomical axes rather
-- than the avatar-specific attachment axes. Blend toward a pose instead of
-- multiplying large angles on top of walking arm swings.
local function poseJoint(j,pitch,yaw,roll,weight)
 if not j or not j.Parent or weight<=0 then return end
 local old=j.Transform
 if previous[j]==nil then previous[j]=old end
 local b=jointBasis(j).Rotation
 local target=b:Inverse()*CFrame.Angles(math.rad(pitch),math.rad(yaw),math.rad(roll))*b
 j.Transform=old:Lerp(target,math.clamp(weight,0,1))
end
local function frames(j)
 if not j then return end
 if j:IsA("Motor6D") then return j.Part0,j.Part1,j.C0,j.C1 end
 local a,b=j.Attachment0,j.Attachment1
 if a and b and a.Parent and b.Parent and a.Parent:IsA("BasePart") and b.Parent:IsA("BasePart") then return a.Parent,b.Parent,a.CFrame,b.CFrame end
 return nil
end
local function childFrame(j,parent)
 local p0,p1,a,b=frames(j)
 if not p0 or not p1 then return nil end
 return (parent or p0.CFrame)*a*j.Transform*b:Inverse()
end
local function setJointFrame(j,parent,child,weight,wrist)
 local p0,p1,a,b=frames(j)
 if not p0 or not p1 then return end
 local old=j.Transform
 if previous[j]==nil then previous[j]=old end
 -- Rotate around the anatomical pivot even during partial blends.
 -- Translating to the fully solved child's world position stretches limbs.
 local target=(a:Inverse()*parent:Inverse()*child*b).Rotation
 if wrist then
  -- Keep the wrist within a comfortable arc and smooth through half-turns.
  -- The grip weld absorbs the remaining orientation without twisting the hand.
  local axis,angle=target:ToAxisAngle()
  target=if math.abs(angle)<.0001 then CFrame.identity else CFrame.fromAxisAngle(axis,.73*math.sin(angle))
 end
 j.Transform=old:Lerp(target,math.clamp(weight,0,1))
end

-- Animator IK has already run. Release only the controlled limb from
-- this frame's procedural gait before applying an interaction.
function Rig.release(j)
 if j and j.Parent and previous[j] then j.Transform=previous[j] end
end

function Rig.grip(weld,target,weight)
 if not gripPrevious[weld] then gripPrevious[weld]=weld.C0 end
 weld.C0=gripPrevious[weld]:Lerp(target,weight)
end

-- Offsets are local to the parent limb. They preserve the underlying clip,
-- including any animation evaluated by an IKControl earlier in this frame.
function Rig.add(j,pitch,yaw,roll,drop)
 if not j or not j.Parent then return end
 local old=j.Transform
 if previous[j]==nil then previous[j]=old end
 local basis=jointBasis(j).Rotation
 local delta=CFrame.new(0,-(drop or 0),0)*CFrame.Angles(math.rad(pitch),math.rad(yaw),math.rad(roll))
 j.Transform=basis:Inverse()*delta*basis*old
end

function Rig.find(c)
 return {
   arm=jointAt(c,{"RightShoulder","Right Shoulder"},"RightUpperArm"),elbow=jointAt(c,{"RightElbow"},"RightLowerArm"),waist=jointAt(c,{"Waist"},"UpperTorso"),
   lh=jointAt(c,{"LeftHip","Left Hip"},"LeftUpperLeg"),rh=jointAt(c,{"RightHip","Right Hip"},"RightUpperLeg"),
   lk=jointAt(c,{"LeftKnee"},"LeftLowerLeg"),rk=jointAt(c,{"RightKnee"},"RightLowerLeg"),
   la=jointAt(c,{"LeftAnkle"},"LeftFoot"),ra=jointAt(c,{"RightAnkle"},"RightFoot"),
   root=jointAt(c,{"Root","RootJoint"},"LowerTorso"),ls=jointAt(c,{"LeftShoulder","Left Shoulder"},"LeftUpperArm"),le=jointAt(c,{"LeftElbow"},"LeftLowerArm"),
   neck=jointAt(c,{"Neck"},"Head"),rw=jointAt(c,{"RightWrist"},"RightHand"),lw=jointAt(c,{"LeftWrist"},"LeftHand"),
 }
end

Rig.restore=restore
Rig.pose=poseJoint
Rig.bend=crouchPose
Rig.frames=frames
Rig.child=childFrame
Rig.solve=setJointFrame
return Rig
