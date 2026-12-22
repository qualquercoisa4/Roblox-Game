-- Shared by the lobby and survival. Contacts are driven by the character's
-- pose clock. Only a ground contact needs a ray, and water already has a height.
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local touch=game:GetService("UserInputService").TouchEnabled
local RS=game:GetService("ReplicatedStorage")
local selectionModule=RS:FindFirstChild("CosmeticSelection")
local effectsModule=RS:FindFirstChild("CosmeticEffects")
local Selection=selectionModule and require(selectionModule)
local Cosmetics=effectsModule and require(effectsModule)
local Effects={}
local V=Vector3.new
local C=Color3.fromRGB
local up=Vector3.yAxis
local rng=Random.new()
local live,free={},{}
local limit=if touch then 30 else 56
local connection

-- Leave room for the local player's next landing even in a crowded lobby.
local function budget(c,hr)
 local camera=workspace.CurrentCamera
 if not camera or c:GetAttribute("WildsStealth") then return end
 local own=c==Players.LocalPlayer.Character
 local cap=if own then limit else math.floor(limit*.58)
 if #live>=cap then return end
 local delta=hr.Position-camera.CFrame.Position
 local distance=delta.Magnitude
 if distance>(if touch then 42 else 60) or (not own and delta:Dot(camera.CFrame.LookVector)<-3) then return end
 return cap,not touch and distance<34
end

-- Each piece follows a ballistic arc, spreads along the surface, or stays
-- planted. Recycle unparented parts and stop the clock when nothing is visible.
local function sample(e,t)
 local p=e.part
 if e.goal then
    local u=if e.height then t else t*(2-t)
    local cf=e.start:Lerp(e.goal,u)
    p.CFrame=if e.height then cf+up*(4*e.height*t*(1-t)) else cf
    p.Size=e.size:Lerp(e.finish,u)
   end
   p.Transparency=e.alpha+(1-e.alpha)*t*t
end
local function animate(dt)
 for i=#live,1,-1 do
  local e=live[i]
  local p=e.part
  e.age+=dt
  local t=e.age/e.life
  if t>=1 then
   p.Parent=nil
   free[#free+1]=p
   live[i]=live[#live]
   live[#live]=nil
  else
   sample(e,t)
  end
 end
 if #live==0 then connection:Disconnect(); connection=nil end
end

local function emit(cap,name,shape,color,alpha,life,cf,size,goal,finish,height)
 if #live>=cap then return end
 local p=table.remove(free)
 if not p then
  p=Instance.new("Part")
  p.Anchored=true; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.CastShadow=false
  p.Material=Enum.Material.SmoothPlastic
 end
 p.Name=name; p.Shape=shape; p.Color=color; p.Transparency=alpha
 p.Size=size; p.CFrame=cf; p.Parent=workspace
 live[#live+1]={part=p,start=cf,goal=goal,size=size,finish=finish,height=height,alpha=alpha,age=0,life=life}
 if not connection then connection=Run.Heartbeat:Connect(animate) end
end

local ray=RaycastParams.new()
ray.FilterType=Enum.RaycastFilterType.Exclude
ray.RespectCanCollide=true
ray.IgnoreWater=true
local function contact(c,hr,side)
 local foot=side and (c:FindFirstChild(side.."Foot") or c:FindFirstChild(side.." Leg"))
 local offset=if side=="Left" then -.48 elseif side=="Right" then .48 else 0
 local at=if foot then foot.Position else hr.Position+hr.CFrame.RightVector*offset
 local hum=c:FindFirstChildOfClass("Humanoid")
 local reach=math.max(3,hr.Size.Y*.5+(if hum then hum.HipHeight else 2))
 ray.FilterDescendantsInstances={c}
 local hit=workspace:Raycast(V(at.X,hr.Position.Y+.25,at.Z),-up*(reach+1.65),ray)
 ray.FilterDescendantsInstances={}
 if not hit or hit.Normal.Y<.52 or (hit.Instance~=workspace.Terrain and not hit.Instance.Anchored) then return end
 local n=hit.Normal
 local forward=hr.CFrame.LookVector
 local tangent=forward-n*forward:Dot(n)
 if tangent.Magnitude<.01 then return end
 local origin=hit.Position+n*.035
 local material=if hit.Instance:GetAttribute("WildsIce") then Enum.Material.Ice else hit.Material
 return CFrame.lookAt(origin,origin+tangent,n),material
end

local M=Enum.Material
local grass={color=C(133,174,72),size=V(.11,.045,.26),leaf=true}
local snow={color=C(210,231,247),size=V(.14,.12,.13),print=C(107,145,175)}
local sand={color=C(224,193,132),size=V(.12,.09,.13),print=C(127,90,51)}
local soil={color=C(163,126,83),size=V(.11,.09,.12)}
local ice={color=C(190,237,255),size=V(.065,.07,.31)}
local rock={color=C(166,163,148),size=V(.10,.075,.115),hard=true}
local wood={color=C(184,153,105),size=V(.075,.06,.14),hard=true}
local surfaces={
 [M.Grass]=grass,[M.LeafyGrass]=grass,[M.Snow]=snow,[M.Glacier]=ice,[M.Ice]=ice,
 [M.Sand]=sand,[M.Ground]=soil,[M.Mud]={color=soil.color,size=soil.size,print=C(69,50,39)},
 [M.Wood]=wood,[M.WoodPlanks]=wood,
}
local white=C(252,253,240)

local function scatter(cap,cf,surface,amount,power,drift)
 local phase=rng:NextNumber(0,math.pi*2)
 for i=1,amount do
  local a=phase+math.pi*2*i/amount
  local direction=cf.RightVector*math.sin(a)+cf.LookVector*math.cos(a)
  local size=surface.size*rng:NextNumber(.85,1.35)
  local h=power*rng:NextNumber(.3,.67)
  local start=cf.Position+direction*.11
  local endpoint=start+direction*(power*rng:NextNumber(.4,1.16))+drift
  local color=surface.color:Lerp(white,rng:NextNumber(0,.32))
  local life=math.sqrt(h)*.50+(if surface.leaf then .10 else 0)
  emit(cap,"FootContact",Enum.PartType.CornerWedge,color,if surface.hard then .42 else .12,life,
   CFrame.new(start)*CFrame.Angles(.18,a,.4),size,
   CFrame.new(endpoint)*CFrame.Angles(2,a+1.7,-.9),size*.48,h)
 end
end

function Effects.step(c,hr,side,speed,run)
 if speed<2 or c:GetAttribute("WildsCrouching") then return end
 local cap,detail=budget(c,hr)
 local player=Players:GetPlayerFromCharacter(c)
 local layer=Players.LocalPlayer:GetAttribute("WildsLayer")
 local sameLayer=player and (not layer or player:GetAttribute("WildsLayer")==layer)
 local camera=workspace.CurrentCamera
 local close=camera and (camera.CFrame.Position-hr.Position).Magnitude<(if touch then 48 else 76)
 local canPlay=sameLayer and close and Selection and Cosmetics and not c:GetAttribute("WildsStealth")
 local stepItem,runItem
 if canPlay then
  stepItem=Selection.selected(player,5,"step")
  if run>.55 then runItem=Selection.selected(player,5,"run") end
 end
 if not cap and not stepItem and not runItem then return end
 local cf,material=contact(c,hr,side)
 if not cf then return end
 if stepItem or runItem then
  local vel=hr.AssemblyLinearVelocity; local planar=Vector3.new(vel.X,0,vel.Z)
  local back=if planar.Magnitude>.1 then -planar.Unit else -cf.LookVector
  Cosmetics.contact(player,stepItem,runItem,cf,back)
 end
 if not cap then return end
 local surface=surfaces[material] or rock
 if surface.hard and run<.4 then return end
 local sign=if side=="Left" then -1 else 1
 if surface.print then
  -- Short paired heel and toe impressions follow the slope under each shoe.
  local sole=cf*CFrame.Angles(0,-sign*.09,0)
  emit(cap,"ToePrint",Enum.PartType.Block,surface.print,.62,1.6,sole*CFrame.new(0,0,-.16),V(.45,.018,.44))
  if detail then
   emit(cap,"HeelPrint",Enum.PartType.Block,surface.print,.68,1.5,sole*CFrame.new(0,0,.22),V(.36,.018,.22))
  end
 end
 local v=hr.AssemblyLinearVelocity
 local trail=v-cf.UpVector*v:Dot(cf.UpVector)
 local back=if trail.Magnitude>.1 then -trail.Unit else -cf.LookVector
 if surface==ice then
  local p=cf.Position
  local line=CFrame.lookAt(p,p+back,cf.UpVector)
  emit(cap,"IceSkid",Enum.PartType.Block,ice.color,.38,.27,line,V(.08,.018,.24),
   line*CFrame.new(0,0,-.35),V(.025,.012,1.1))
  return
 end
 local amount=if detail and not surface.hard then (if run>.55 then 3 else 2) else 1
 local strength=math.clamp(speed/20,.25,1)
 scatter(cap,cf,surface,amount,.42*strength+.28*run,back*strength*.58+cf.RightVector*sign*.12)
end

local function burst(c,hr,power)
 local cap,detail=budget(c,hr)
 if not cap then return end
 local cf,material=contact(c,hr)
 if not cf then return end
 local surface=surfaces[material] or rock
 local count=math.floor(3+power*(if detail then 5 else 2))
 scatter(cap,cf,surface,count,power,Vector3.zero)
end
function Effects.land(c,hr,weight)
 burst(c,hr,.48+.84*math.clamp(weight,0,1))
end
function Effects.jump(c,hr)
 burst(c,hr,.57)
end

local foam=C(204,243,237)
local teal=C(127,208,218)
function Effects.water(c,hr,surfaceY,kind)
 local cap,detail=budget(c,hr)
 if not cap or not surfaceY then return end
 local at=V(hr.Position.X,surfaceY+.04,hr.Position.Z)
 if kind=="stroke" then
  -- The two foam crests linger where the swimmer passed. Steering bends the
  -- wake naturally, without attaching trails to the moving avatar.
  local vel=hr.AssemblyLinearVelocity*V(1,0,1)
  if vel.Magnitude<.1 then return end
  local heading=CFrame.lookAt(at,at+vel)
  for _,side in ipairs({-1,1}) do
   local start=heading*CFrame.new(side*.64,0,.12)*CFrame.Angles(0,side*.42,0)
   emit(cap,"SwimWake",Enum.PartType.Wedge,foam,.29,.52,start,V(.22,.058,.82),
    start*CFrame.new(side*.46,0,.72),V(.075,.022,2.45))
  end
  return
 end
 local splash=kind=="enter" or kind=="exit"
 local count=if detail then 9 else 5
 local phase=rng:NextNumber(0,math.pi*2)
 for i=1,count do
  local angle=phase+math.pi*2*i/count
  local cf=CFrame.new(at)*CFrame.Angles(0,angle,0)
  local radius=if splash then 2.65 else 1.78
  local width=(math.pi*2/count)*rng:NextNumber(.44,.82)
  emit(cap,"SwimRipple",Enum.PartType.Block,if splash then foam else teal,if splash then .34 else .49,
   if splash then .64 else .94,cf*CFrame.new(0,0,.88),V(width*.88,.026,.105),
   cf*CFrame.new(0,0,radius),V(width*radius,.018,.042))
  if splash then
   local height=rng:NextNumber(.46,1.28)*(if kind=="enter" then 1 else .73)
   emit(cap,"Splash",Enum.PartType.CornerWedge,teal:Lerp(foam,rng:NextNumber(.25,1)),.13,.46*math.sqrt(height),
    cf*CFrame.new(0,0,.70)*CFrame.Angles(.46,0,.22),V(.16,.35,.16),
    cf*CFrame.new(0,0,1.75+height*.6)*CFrame.Angles(-.52,0,-.2),V(.09,.14,.10),height)
  end
 end
end
return Effects

