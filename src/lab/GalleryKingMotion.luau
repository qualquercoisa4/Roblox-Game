-- The game's articulated Forest King pose solver, without combat effects.
local V=Vector3.new
local Motion=require(game:GetService("ReplicatedStorage"):WaitForChild("ForestKingMotion"))
local K={}
function K.make(king,base,scale)
 local torso=king:WaitForChild("Torso")
 local crown=torso:WaitForChild("Crown")
local jaw=torso:WaitForChild("Face"):WaitForChild("JawHinge")
local function localPosition(m) return m:GetPivot().Position end
local bodyPivot=localPosition(torso)
local jawPivot=localPosition(jaw)
local crownPivot=localPosition(crown)
-- Each BasePart belongs to exactly one rigid region, including nested decorative models.
local parts,original,region,frames={},{},{},{}
local currentFade=0
local function add(m,skip,id)
 for _,p in ipairs(m:GetDescendants()) do
  if p:IsA("BasePart") and not (skip and p:IsDescendantOf(skip)) then
   local joint=if id==1 and p:IsDescendantOf(crown) then 9 else id
   local cf=p.CFrame
   table.insert(parts,p); table.insert(original,CFrame.new(cf.Position*scale)*cf.Rotation)
   table.insert(region,joint); table.insert(frames,p.CFrame); p.Size*=scale
   p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.CastShadow=false
  end
 end
end
add(torso,jaw,1); add(jaw,nil,2)
local arms={}
for i,suffix in ipairs({"Left","Right"}) do
 local upper=king:WaitForChild("Shoulder"..suffix)
 local lower=upper:WaitForChild("Elbow"..suffix)
 local hand=lower:WaitForChild("Wrist"..suffix)
 local a,b,c=localPosition(upper),localPosition(lower),localPosition(hand)
 local id=3+(i-1)*3
 add(upper,lower,id); add(lower,hand,id+1); add(hand,nil,id+2)
 arms[i]={a=a,b=b,c=c,l1=(b-a).Magnitude,l2=(c-b).Magnitude,id=id}
end
local function rotateFrom(a,b)
 local u,v=a.Unit,b.Unit; local d=math.clamp(u:Dot(v),-1,1)
 if d>.999999 then return CFrame.identity end
 local axis=u:Cross(v)
 if axis.Magnitude<.00001 then axis=u:Cross(if math.abs(u.Y)<.9 then Vector3.yAxis else Vector3.xAxis) end
 return CFrame.fromAxisAngle(axis.Unit,math.acos(d))
end
local function about(point,rotation)
 return CFrame.new(point)*rotation*CFrame.new(-point)
end
local function segment(a,b,at,to)
 return CFrame.new(at)*rotateFrom(b-a,to-at)*CFrame.new(-a)
end
local function elbowFor(arm,a,c,pole)
 local d=c-a; local len=d.Magnitude
 local u=if len>.00001 then d.Unit else (arm.c-arm.a).Unit
 len=math.clamp(len,math.abs(arm.l1-arm.l2)+.02,arm.l1+arm.l2-.02)
 c=a+u*len
 local x=(arm.l1^2-arm.l2^2+len^2)/(2*len)
 local r=math.sqrt(math.max(0,arm.l1^2-x*x))
 local v=pole-a; v-=u*v:Dot(u)
 if v.Magnitude<.001 then v=Vector3.yAxis-u*u.Y end
 if v.Magnitude<.001 then v=Vector3.xAxis-u*u.X end
 return a+u*x+v.Unit*r,c
end
local function scaled(cf)
 return base*CFrame.new(cf.Position*scale)*cf.Rotation
end
local function transform(p,apply)
 local root=CFrame.new(p.root)
 local body=CFrame.new(p.body)*about(bodyPivot,CFrame.Angles(p.pitch,p.yaw,p.roll))
 local joints={root*body,root*body*about(jawPivot,CFrame.Angles(p.jaw,0,0))}
 joints[9]=joints[1]*about(crownPivot,CFrame.Angles(p.crown,0,-p.roll*.25))
 local wrists={}
 for i,arm in ipairs(arms) do
  local separate=p.independentArms or p.arm[i].Magnitude>.0001 or math.abs(p.armRoll[i])>.0001
  if p.emerge then
   -- Reverse FK: the fist is the anchor. Forearm unfolds from below ground, then upper arm.
   local s=if i==1 then -1 else 1
   local c=arm.c+V(0,-8*(1-p.emergeHand[i]),0)
   local foreTurn=CFrame.Angles(0,0,-s*1.68*(1-p.emergeFore[i]))
   local b=c+foreTurn:VectorToWorldSpace(arm.b-arm.c)
   local upperTurn=CFrame.Angles(0,0,s*1.72*(1-p.emergeUpper))
   local a=b+upperTurn:VectorToWorldSpace(arm.a-arm.b)
   joints[arm.id]=root*segment(arm.a,arm.b,a,b)
   joints[arm.id+1]=root*segment(arm.b,arm.c,b,c)
   joints[arm.id+2]=root*CFrame.new(c)*CFrame.Angles(-.18*(1-p.emergeHand[i]),0,0)*CFrame.new(-arm.c)
  elseif separate then
   local free=CFrame.new(p.arm[i])*about(arm.a,CFrame.Angles(0,0,p.armRoll[i]))
   joints[arm.id]=root*free; joints[arm.id+1]=root*free; joints[arm.id+2]=root*free
  else
   local a=body:PointToWorldSpace(arm.a)
   local b,c=elbowFor(arm,a,arm.c+p.hand[i],body:PointToWorldSpace(arm.b))
   joints[arm.id]=root*segment(arm.a,arm.b,a,b)
   joints[arm.id+1]=root*segment(arm.b,arm.c,b,c)
   joints[arm.id+2]=root*CFrame.new(c)*CFrame.Angles(p.wrist[i],0,0)*CFrame.new(-arm.c)
  end
  wrists[i]=joints[arm.id+2]*CFrame.new(arm.c)
 end
 if apply~=false then
  -- Uniform scale distributes over the joint and its local rest transform.
  -- Convert nine joints into world space, not each of the rig's facets.
  for i=1,9 do joints[i]=scaled(joints[i]) end
  for i=1,#parts do frames[i]=joints[region[i]]*original[i] end
  workspace:BulkMoveTo(parts,frames,Enum.BulkMoveMode.FireCFrameChanged)
  local fade=p.fade or 0
  if math.abs(fade-currentFade)>.015 or (fade==0 and currentFade~=0) then
   for _,part in ipairs(parts) do part.LocalTransparencyModifier=fade end
   currentFade=fade
  end
 end
 return {scaled(wrists[1]),scaled(wrists[2])},scaled(root*body)
end

 return function(clip,t) transform(Motion.sample(clip,t)) end
end
return K
