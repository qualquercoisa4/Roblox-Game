-- Cosmetic only. All resource quantities, hits and pickups are decided by the server.
-- Animate replicated anchored models locally at render rate, instead of streaming pivots over the network.
local Tags=game:GetService("CollectionService")
local Run=game:GetService("RunService")
local Players=game:GetService("Players")
local TAG="WildsResourceMotion"
local tracked={}
local function add(m)
 if m:IsA("Model") then
  local state={}; tracked[m]=state
  local function privacy(part)
   local owner=m:GetAttribute("RewardOwner")
   if part:IsA("BasePart") and type(owner)=="number" and owner~=0 and owner~=Players.LocalPlayer.UserId then part.LocalTransparencyModifier=1 end
  end
  for _,part in ipairs(m:GetDescendants()) do privacy(part) end
  state.privacy=m.DescendantAdded:Connect(privacy)
 end
end
local function remove(m)
 local state=tracked[m]
 if state and state.privacy then state.privacy:Disconnect() end
 tracked[m]=nil
 if state and state.moved and m.Parent then
  local base=m:GetAttribute("MotionBase")
  if typeof(base)=="CFrame" then m:PivotTo(base) end
 end
end
for _,m in ipairs(Tags:GetTagged(TAG)) do add(m) end
Tags:GetInstanceAddedSignal(TAG):Connect(add)
Tags:GetInstanceRemovedSignal(TAG):Connect(remove)
Run.RenderStepped:Connect(function()
 local now=workspace:GetServerTimeNow()
 local camera=workspace.CurrentCamera
 if not camera then return end
 local here=camera.CFrame.Position
 for m,state in pairs(tracked) do
  if not m:IsDescendantOf(workspace) then continue end
  local base=m:GetAttribute("MotionBase")
  if typeof(base)~="CFrame" then continue end
  local kind=m:GetAttribute("MotionKind")
  if (base.Position-here).Magnitude>200 then
   if state.moved then m:PivotTo(base); state.moved=false end
   continue
  end
  if kind=="drop" then
   local uid=m:GetAttribute("MagnetUser")
   local start=m:GetAttribute("MagnetStart")
   local duration=m:GetAttribute("MagnetDuration")
   local p=type(uid)=="number" and uid~=0 and Players:GetPlayerByUserId(uid)
   local hr=p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
   local tossAt=m:GetAttribute("ThrowStart")
    local tossFrom=m:GetAttribute("ThrowOrigin")
    local tossDuration=m:GetAttribute("ThrowDuration")
    if type(tossAt)=="number" and typeof(tossFrom)=="Vector3" and type(tossDuration)=="number" and tossDuration>0 and now<tossAt+tossDuration then
     local t=math.clamp((now-tossAt)/tossDuration,0,1)
     local pos=tossFrom:Lerp(base.Position,t)+Vector3.new(0,math.sin(t*math.pi)*1.35,0)
     m:PivotTo(CFrame.new(pos)*base.Rotation*CFrame.Angles(t*math.pi*2,0,0)); state.moved=true
    elseif hr and type(start)=="number" and type(duration)=="number" and duration>0 then
    local t=math.clamp((now-start)/duration,0,1)
    local target=hr.Position+Vector3.new(0,.25,0)
    local pos=base.Position:Lerp(target,t)
    m:PivotTo(CFrame.new(pos)*base.Rotation); state.moved=true
   elseif state.moved then m:PivotTo(base); state.moved=false end
  else
   local start=m:GetAttribute("MotionStart")
   local duration=m:GetAttribute("MotionDuration")
   local axis=m:GetAttribute("MotionAxis")
   if type(start)~="number" or type(duration)~="number" or duration<=0 then continue end
   local t=math.clamp((now-start)/duration,0,1)
   if t>=1 and state.finished==start then continue end
   if kind=="fall" and typeof(axis)=="Vector3" then
    m:PivotTo(CFrame.new(base.Position)*CFrame.fromAxisAngle(axis,math.rad(89)*t*t)*base.Rotation)
   elseif kind=="shake" and typeof(axis)=="Vector3" then
    local angle=math.sin(t*math.pi*3.6)*(1-t)*math.rad(3.4)
    m:PivotTo(CFrame.new(base.Position)*CFrame.fromAxisAngle(axis,angle)*base.Rotation)
   elseif kind=="ore" then
    m:PivotTo(base*CFrame.new(math.sin(t*math.pi)*.18,0,0))
   else continue end
   state.moved=true
   if t>=1 then state.finished=start end
  end
 end
end)
