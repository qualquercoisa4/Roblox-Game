local RS=game:GetService("ReplicatedStorage")
local player=game:GetService("Players").LocalPlayer
local Rig=require(RS:WaitForChild("CharacterRig"))
local gait=require(RS:WaitForChild("CharacterGait"))
local ground=require(RS:WaitForChild("GroundPose"))
local F,R=CFrame.new,CFrame.Angles

-- Pose a private copy. Resolve the joints in parent order, including reversed
-- accessory welds, so a viewport needs neither physics nor a second Animator.
local function copy(source,world)
 local old=source.Archivable
 source.Archivable=true
 local ok,c=pcall(source.Clone,source)
 source.Archivable=old
 if not ok or not c then return end
 local root=c:FindFirstChild("HumanoidRootPart")
 local h=c:FindFirstChildOfClass("Humanoid")
 if not root or not h then c:Destroy(); return end
 h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
 for _,p in ipairs(c:GetDescendants()) do
  if p:IsA("LuaSourceContainer") or p:IsA("Animator") or p:IsA("Tool") or p:IsA("LayerCollector") or p:IsA("Sound") or p:IsA("ParticleEmitter") or p:IsA("Trail") or p:IsA("Beam") then p:Destroy() end
 end
 c.PrimaryPart=root
 c:PivotTo(CFrame.identity)
 local parts,edges,ordered={},{},{}
 for _,p in ipairs(c:GetDescendants()) do
  if p:IsA("BasePart") then
   p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.LocalTransparencyModifier=0
   parts[p]=p.Transparency
  elseif p:IsA("Decal") then parts[p]=p.Transparency
  elseif p:IsA("Motor6D") or p:IsA("Weld") then
   table.insert(edges,{p.Part0,p.Part1,p.C0,p.C1:Inverse(),if p:IsA("Motor6D") then p else nil})
  elseif p:IsA("AnimationConstraint") and p.Attachment0 and p.Attachment1 then
   table.insert(edges,{p.Attachment0.Parent,p.Attachment1.Parent,p.Attachment0.CFrame,p.Attachment1.CFrame:Inverse(),p})
  elseif p:IsA("WeldConstraint") and p.Part0 and p.Part1 then
   table.insert(edges,{p.Part0,p.Part1,p.Part0.CFrame:ToObjectSpace(p.Part1.CFrame),CFrame.identity})
  end
 end
 local seen={[root]=true}
 repeat
  local last=#ordered
  for _,e in ipairs(edges) do
   local a,b=e[1],e[2]
   if parts[a] and parts[b] and seen[a]~=seen[b] then
    if seen[b] then e.reverse=true; a,b=b,a end
    e.parent=a; e.child=b; seen[b]=true
    table.insert(ordered,e)
   end
  end
 until #ordered==last
 local j=Rig.find(c)
 j.hasLegs=j.lk~=nil and j.rk~=nil
 j.phase,j.gait,j.crouch,j.run,j.forward,j.side=0,0,0,0,1,0
 j.landTime,j.landWeight,j.turn,j.accel,j.air=1,0,0,0,0
 local groundY=-root.Size.Y*.5-h.HipHeight
 if h.RigType==Enum.HumanoidRigType.R6 then
  local leg=c:FindFirstChild("Left Leg")
  if leg then groundY=-root.Size.Y*.5-leg.Size.Y end
 end
 local scale=if j.hasLegs then math.clamp(h.HipHeight/2,.68,1.45) else 1
 c.Parent=world
 return function(time,dt,face,walk,run,fade,lift,hurt,reduced)
  for _,e in ipairs(ordered) do if e[5] then e[5].Transform=CFrame.identity end end
  j.idle=time*2.12
  local step=gait.advance(j,dt,if run then 23 elseif walk then 12 else 0,1,0,run,false,true,scale)
  ground(j,scale,reduced)
  Rig.add(j.waist or j.root,-11*hurt,5*hurt,-5*hurt)
  Rig.add(j.neck,8*hurt,0,3*hurt)
  root.CFrame=face*F(0,lift,0)
  for _,e in ipairs(ordered) do
   local x=e[3]*(if e[5] then e[5].Transform else CFrame.identity)*e[4]
   e.child.CFrame=e.parent.CFrame*(if e.reverse then x:Inverse() else x)
  end
  for p,alpha in pairs(parts) do p.Transparency=alpha+(1-alpha)*fade end
  if step then
   local foot=c:FindFirstChild(step.."Foot") or c:FindFirstChild(step.." Leg")
   if foot then return F(foot.Position-Vector3.yAxis*foot.Size.Y*.5+Vector3.yAxis*.035)*face,groundY end
  end
  return nil,groundY
 end,c
end
return function(world)
 local animate,model,source,loaded
 local last=0
 return function(time,...)
  local current=player.Character
  local ready=player:HasAppearanceLoaded()
  if current and (current~=source or ready~=loaded) and current:FindFirstChild("HumanoidRootPart") then
   local nextPose,nextModel=copy(current,world)
   if nextPose then
    if model then model:Destroy() end
    animate,model,source,loaded=nextPose,nextModel,current,ready
   end
  end
  local dt=math.min(.1,time-last); last=time
  if animate then return animate(time,dt,...) end
 end
end
