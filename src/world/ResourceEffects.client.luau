-- Cosmetic only. All quantities, hits, visibility rules and pickups are server-owned.
local Tags = game:GetService("CollectionService")
local Run = game:GetService("RunService")
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Gui = game:GetService("GuiService")
local Shards = require(RS:WaitForChild("LocalShards"))
local event = RS:WaitForChild("SurvivalEvent")
local player = Players.LocalPlayer
local V, C = Vector3.new, Color3.fromRGB
local TAG = "WildsResourceMotion"
local tracked = {}

local bark = {colors={C(139,78,39),C(244,191,114),C(205,142,76)}, size=V(.09,.18,.56), speed=6, gravity=46, life=.54}
local leaves = {colors={C(101,162,69),C(194,213,96),C(73,121,59)}, size=V(.06,.32,.48), speed=5, gravity=14, life=.85}
local gravel = {colors={C(182,185,179),C(114,124,128),C(223,214,193)}, size=V(.25,.28,.31), speed=8, gravity=56, life=.47}
local deposits = {
 stone=gravel,
 deep_gate={colors={C(65,77,94),C(151,180,196)}, size=V(.22,.33,.42), speed=8, gravity=55, life=.53},
 coal={colors={C(33,35,39),C(84,90,96),C(155,162,163)}, size=V(.22,.25,.34), speed=8, gravity=54, life=.5},
 iron_ore={colors={C(235,133,65),C(143,91,62),C(166,163,154)}, size=V(.17,.23,.37), speed=8, gravity=53, life=.5},
 ruby={colors={C(246,64,101),C(255,174,179)}, size=V(.10,.23,.51), speed=9, gravity=35, life=.45, neon=true},
 abissalite={colors={C(112,231,255),C(143,121,252),C(240,110,231)}, size=V(.09,.21,.54), speed=9, gravity=35, life=.45, neon=true},
}
local glint = {colors={C(255,245,188),C(255,173,81)}, size=V(.035,.11,.67), speed=14, life=.17, rays=true, neon=true}
local mote = {colors={C(249,236,162),C(178,246,174)}, size=V(.09,.14,.27), speed=1.6, life=.27, neon=true}
local material = {
 stoneHit="stone", stoneBreak="stone", oreHit="iron_ore", oreBreak="iron_ore",
 crystalHit="abissalite", crystalBreak="abissalite", woodHit="wood", woodBreak="wood",
}

-- Use the same server contact as the audio. Final deposits can already be
-- destroyed when the event arrives, so the visuals must not depend on the model.
event.OnClientEvent:Connect(function(action,key,at,ore,source)
 if action=="hit" and typeof(key)=="Instance" and key.Parent and key:GetAttribute("BeeHive") and key.PrimaryPart then
  Shards.emit(key.PrimaryPart.Position,glint,6)
  return
 end
 if action=="plant" or (action=="sfx" and key=="build") then
  -- Placement is confirmed by the server at the final snapped position.
  -- Local timestamps drive a short reach without a replicated animation track.
  local builder=Players:GetPlayerByUserId(source)
  local c=builder and builder.Character
  if c then
   c:SetAttribute("LocalWorkPlant",action=="plant")
   c:SetAttribute("LocalWorkAt",workspace:GetServerTimeNow())
  end
  if typeof(at)~="Vector3" then return end
  if action=="plant" then
   Shards.emit(at,leaves,6,V(0,4,0),.66)
  else
   local stone=ore=="furnace" or ore=="anvil" or (type(ore)=="string" and ore:sub(1,6)=="stone_")
   Shards.emit(at+V(0,.24,0),if stone then gravel else bark,8,V(0,3,0),.74)
   Shards.emit(at+V(0,.46,0),glint,4)
  end
  return
 end
 if action~="sfx" then return end
 if key=="pickup" then
  local ch=player.Character
  local hr=ch and ch:FindFirstChild("HumanoidRootPart")
  if hr and not ch:GetAttribute("WildsStealth") then Shards.emit(hr.Position,mote,6,V(0,3,0),1.35) end
  return
 end
 local camera=workspace.CurrentCamera
 if not camera or typeof(at)~="Vector3" or (at-camera.CFrame.Position).Magnitude>98 then return end
 if key=="demolish" then
  Shards.emit(at,bark,10,V(0,5,0),1.5)
  return
 end
 local kind=material[key]
 if not kind then return end
 local final=key:sub(-5)=="Break"
 local delta=(if typeof(source)=="Vector3" then source else camera.CFrame.Position)-at
 local flat=V(delta.X,0,delta.Z)
 local face=if flat.Magnitude>.01 then flat.Unit else Vector3.xAxis
 if kind=="wood" then
  local center=at+V(0,if final then 1.3 else 2.8,0)
  if not final then center+=face*1.45 end
  Shards.emit(center,bark,if final then 12 else 6,if final then V(0,6,0) else face*5+V(0,2,0),if final then 1.4 else 1)
  return
 end
 local style=deposits[ore] or deposits[kind]
 local height=if kind=="abissalite" or ore=="deep_gate" then 0 else 2
 local offset=if final then 0 elseif ore=="deep_gate" then 3.3 elseif kind=="abissalite" then 1 else 2.1
 local center=at+V(0,height,0)+face*offset
 Shards.emit(center,style,if final then 13 else 5,if final then V(0,5,0) else face*4,if final then 1.6 else 1)
 if not final then Shards.emit(center,glint,if kind=="stone" then 3 else 6) end
end)

local function add(m)
 if not m:IsA("Model") or tracked[m] then return end
 local state={}
 tracked[m]=state
 -- RewardOwner is supplied before tagging. Streaming can supply descendants
 -- after the model, including lights and trails that would reveal a hidden drop.
 local owner=m:GetAttribute("RewardOwner")
 if type(owner)=="number" and owner~=0 and owner~=player.UserId then
  state.hidden=true
  local function hide(part)
   if part:IsA("BasePart") then part.LocalTransparencyModifier=1
   elseif part:IsA("Light") or part:IsA("ParticleEmitter") or part:IsA("Trail") or part:IsA("Beam") then part.Enabled=false end
  end
  state.privacy=m.DescendantAdded:Connect(hide)
  for _,part in ipairs(m:GetDescendants()) do hide(part) end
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

local function animateDrop(m,state,base,now)
 local tossAt=m:GetAttribute("ThrowStart")
 if type(tossAt)=="number" then
  local origin=m:GetAttribute("ThrowOrigin")
  local duration=m:GetAttribute("ThrowDuration")
  if typeof(origin)=="Vector3" and type(duration)=="number" and duration>0 and now<tossAt+duration then
   local t=math.clamp((now-tossAt)/duration,0,1)
   local pos=origin:Lerp(base.Position,t)+Vector3.yAxis*(5.4*t*(1-t))
   if Gui.ReducedMotionEnabled then t=0 end
   m:PivotTo(CFrame.new(pos)*base.Rotation*CFrame.Angles(t*math.pi*2,0,.28*math.sin(t*math.pi)))
   state.moved=true
   return
  end
 end
 local uid=m:GetAttribute("MagnetUser")
 local p=type(uid)=="number" and uid~=0 and Players:GetPlayerByUserId(uid)
 local hr=p and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 if hr then
  local start=m:GetAttribute("MagnetStart")
  local duration=m:GetAttribute("MagnetDuration")
  if type(start)=="number" and type(duration)=="number" and duration>0 then
   local t=math.clamp((now-start)/duration,0,1)
   local target=hr.Position+V(0,.25,0)
   local lift=math.min(1.15,(target-base.Position).Magnitude*.16)*4*t*(1-t)
   local pos=base.Position:Lerp(target,t*t*(2-t))+Vector3.yAxis*lift
   m:PivotTo(CFrame.new(pos)*base.Rotation*CFrame.Angles(0,t*.84,lift*.22))
   state.moved=true
   if t<.9 and (not state.last or (pos-state.last).Magnitude>1.4) and not hr.Parent:GetAttribute("WildsStealth") then
    Shards.emit(pos,mote,1)
    state.last=pos
   end
   return
  end
 end
 -- An interrupted magnet returns the item to its authoritative resting place.
 if state.moved then m:PivotTo(base); state.moved=false; state.last=nil end
end

local function animateResource(m,state,base,kind,now)
 local start=m:GetAttribute("MotionStart")
 local duration=m:GetAttribute("MotionDuration")
 local axis=m:GetAttribute("MotionAxis")
 if type(start)~="number" or type(duration)~="number" or duration<=0 or state.finished==start then return end
 local t=math.clamp((now-start)/duration,0,1)
 if kind=="fall" and typeof(axis)=="Vector3" then
  -- Catch the crown just before the end of the replicated fall, then settle.
  local strike=.88
  local rebound=math.max(0,(t-strike)/(1-strike))
  local angle=89*math.min(1,t/strike)^2.45-3.1*math.sin(rebound*math.pi)*(1-rebound)
  m:PivotTo(CFrame.new(base.Position)*CFrame.fromAxisAngle(axis,math.rad(angle))*base.Rotation)
  if t>=strike and not state.landed then
   state.landed=true
   if t<.98 then
    local direction=axis:Cross(Vector3.yAxis)
    local trunk=m.PrimaryPart
    local length=if trunk then math.clamp(trunk.Size.Magnitude,8,35) else 12
    local contact=base.Position+direction*length+V(0,1,0)
    Shards.emit(contact,bark,7,direction*3,1.45)
    Shards.emit(contact,leaves,12,direction*4,1.5)
   end
  end
 elseif kind=="shake" and typeof(axis)=="Vector3" then
  local bush=m:GetAttribute("BerryBush")
  if bush and state.rustle~=start then
   state.rustle=start
   if t<.65 then Shards.emit(base.Position+V(0,1.4,0),leaves,7) end
  end
  local angle=math.sin(t*math.pi*4.5)*(1-t)^2*math.rad(if Gui.ReducedMotionEnabled then 1 elseif bush then 10 else 4)
  m:PivotTo(CFrame.new(base.Position)*CFrame.fromAxisAngle(axis,angle)*base.Rotation)
 elseif kind=="ore" then
  local recoil=math.sin(t*math.pi*3)*(1-t)^2
  m:PivotTo(base*CFrame.new(recoil*.18,0,0)*CFrame.Angles(0,0,recoil*.018))
 else return end
 state.moved=true
 if t>=1 then state.finished=start end
end

Run.RenderStepped:Connect(function()
 local now=workspace:GetServerTimeNow()
 local camera=workspace.CurrentCamera
 if not camera then return end
 local here=camera.CFrame.Position
 for m,state in pairs(tracked) do
  if state.hidden or not m:IsDescendantOf(workspace) then continue end
  local base=m:GetAttribute("MotionBase")
  if typeof(base)~="CFrame" then continue end
  if (base.Position-here).Magnitude>200 then
   if state.moved then m:PivotTo(base); state.moved=false; state.finished=nil end
   continue
  end
  local kind=m:GetAttribute("MotionKind")
  if kind=="drop" then animateDrop(m,state,base,now)
  else animateResource(m,state,base,kind,now) end
 end
end)
