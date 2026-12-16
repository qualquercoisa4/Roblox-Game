local Run=game:GetService("RunService")
local G=require(game:GetService("ReplicatedStorage"):WaitForChild("FacetedGeometry"))
local folder=workspace:WaitForChild("WildsBees")
local bees={}
local swarms={}
local sides={-1,1}
local gold=Color3.fromRGB(213,151,37); local dark=Color3.fromRGB(48,37,29); local pale=Color3.fromRGB(205,230,218)
local function pivot(m)
 local p=Instance.new("Part"); p.Name="Pivot"; p.Size=Vector3.one*.1; p.Transparency=1; p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; p.Parent=m; m.PrimaryPart=p
end
local function shape(m,x,y,z,sx,sy,sz,col,n,r)
 G.ellipsoid(m,CFrame.new(x,y,z),Vector3.new(sx,sy,sz),col,n,r,.035)
end
local function rig()
 local m=Instance.new("Model"); m.Name="LocalBeeArt"; pivot(m)
 shape(m,0,0,.52,1.78,1.45,2.1,gold,6,3)
 shape(m,0,0,.19,1.84,1.51,.55,dark,6,2)
 shape(m,0,0,.91,1.48,1.24,.45,dark,6,2)
 shape(m,0,.05,-.61,1.28,1.22,1.12,dark,6,3)
 shape(m,0,.10,-1.24,1.12,.97,.88,gold,6,3)
 local wings={}
 for _,side in ipairs(sides) do
  shape(m,side*.46,.18,-1.45,.37,.56,.48,dark,5,2)
  local a,b=Vector3.new(side*.24,.49,-1.4),Vector3.new(side*.46,.94,-1.63)
  local p=Instance.new("Part"); p.Name="Antenna"; p.Size=Vector3.new(.10,.10,(b-a).Magnitude); p.CFrame=CFrame.lookAt((a+b)*.5,b); p.Color=dark; p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; p.Parent=m
  local w=Instance.new("Model"); w.Name="Wing"..side; pivot(w); w.Parent=m
  local u=Vector3.new(0,0,0); local v=Vector3.new(side*1.35,.07,-.65); local k=Vector3.new(side*2.05,.12,-.13); local d=Vector3.new(side*1.8,.04,.55); local e=Vector3.new(side*.6,0,.5)
  for _,t in ipairs({{u,v,k},{u,k,d},{u,d,e}}) do local tri=G.triangle(w,t[1],t[2],t[3],pale); if tri then tri[4].Transparency=.2; tri[5].Transparency=.2 end end
  wings[side]=w
 end
 for k=0,3 do local a,b=k*math.pi/2,(k+1)*math.pi/2; G.triangle(m,Vector3.new(math.cos(a)*.27,math.sin(a)*.27,1.38),Vector3.new(math.cos(b)*.27,math.sin(b)*.27,1.38),Vector3.new(0,-.08,2.03),dark) end
 local socket=Instance.new("Attachment"); socket.Name="Pollen"; socket.Position=Vector3.new(0,-.33,1.21); socket.Parent=m.PrimaryPart
 local pollen=Instance.new("ParticleEmitter")
 pollen.Texture="rbxasset://textures/particles/sparkles_main.dds"
 pollen.Color=ColorSequence.new(Color3.fromRGB(255,236,158),gold)
 pollen.LightEmission=.53; pollen.Rate=5; pollen.Lifetime=NumberRange.new(.26,.48)
 pollen.Size=NumberSequence.new(.24,0); pollen.Transparency=NumberSequence.new(.1,1)
 pollen.Speed=NumberRange.new(.8,2.6); pollen.SpreadAngle=Vector2.new(90,90)
 pollen.Acceleration=Vector3.new(0,-8,0); pollen.Parent=socket
 return m,wings,pollen
end
local function add(m)
 if not m.Parent then return end
 if m:IsA("BasePart") and m.Name=="BeeStingerProjectile" then
  local cam=workspace.CurrentCamera
  if not cam or (m.Position-cam.CFrame.Position).Magnitude>90 then return end
  local a=Instance.new("Attachment"); a.Position=Vector3.new(0,.12,0); a.Parent=m
  local b=Instance.new("Attachment"); b.Position=Vector3.new(0,-.12,0); b.Parent=m
  local trail=Instance.new("Trail"); trail.Attachment0=a; trail.Attachment1=b; trail.FaceCamera=true
  trail.Lifetime=.085; trail.MaxLength=4; trail.Color=ColorSequence.new(Color3.fromRGB(255,245,173),gold)
  trail.WidthScale=NumberSequence.new(1,0); trail.Transparency=NumberSequence.new(.06,1); trail.LightEmission=.8; trail.Parent=m
  return
 end
 if not m:IsA("Model") then return end
 if m.Name=="WildSwarm" and not swarms[m] then
  local core=m:FindFirstChild("SwarmRoot")
  local swarm=core and core:FindFirstChild("Swarm")
  if swarm and swarm.Enabled then
   -- Keep the dark, threatening centre with a honey-coloured edge.
   swarm.Color=ColorSequence.new(Color3.fromRGB(21,17,12),Color3.fromRGB(201,135,35))
   swarm.Size=NumberSequence.new(.31,.18); swarm.Transparency=NumberSequence.new(.02,.45)
   swarms[m]=swarm
  end
 elseif m.Name=="SummonedBee" and not bees[m] then
  local body=m:FindFirstChild("BeeBody")
  if body then
   local seed=(body.Position.X*.32+body.Position.Z*.73)%6.28
   bees[m]={body=body,seed=seed,phase=seed,bank=0,speed=0}
  end
 end
end
local function remove(m)
 swarms[m]=nil
 local e=bees[m]; if e then if e.art then e.art:Destroy() end; bees[m]=nil end
end
for _,m in ipairs(folder:GetChildren()) do add(m) end
folder.ChildAdded:Connect(function(m) task.defer(add,m) end)
folder.DescendantAdded:Connect(function(p)
 if p.Name=="BeeBody" and p.Parent then add(p.Parent)
 elseif p.Name=="Swarm" and p.Parent and p.Parent.Parent then add(p.Parent.Parent) end
end)
folder.ChildRemoved:Connect(remove)
local nextSwarm=0
Run.RenderStepped:Connect(function()
 local cam=workspace.CurrentCamera; if not cam then return end
 local now=workspace:GetServerTimeNow()
 if now>=nextSwarm then
  nextSwarm=now+.14
  for m,swarm in pairs(swarms) do
   if not swarm.Parent or not swarm.Enabled then swarms[m]=nil; continue end
   local close=(cam.CFrame.Position-swarm.Parent.Position).Magnitude<55
   swarm.Rate=if close then 86+math.sin(now*9)*12 else 38
   swarm.Speed=NumberRange.new(3,7+math.sin(now*6)*1.7)
  end
 end
 for m,e in pairs(bees) do
  if not e.body.Parent or not m.Parent then remove(m); continue end
  local target=e.body.CFrame
  local distance=(cam.CFrame.Position-target.Position).Magnitude
  if distance>180 then
   if e.art then e.art:Destroy(); e.art=nil; e.wings=nil; e.pollen=nil end
   continue
  end
  if not e.art then
   e.art,e.wings,e.pollen=rig(); e.pose=target; e.last=now-.1
   e.art:PivotTo(target); e.art.Parent=workspace
  end
  local dt=now-e.last
  if distance>100 and dt<.09 then continue end
  e.last=now; dt=math.clamp(dt,.001,.1)
  -- Smooth the replicated, discrete path and bank into each turn. Keep a
  -- stable heading during nearly vertical climbs or dives.
  local dir=target.LookVector
  local flat=Vector3.new(dir.X,0,dir.Z)
  if flat.Magnitude>.1 then e.heading=flat.Unit end
  local facing=CFrame.lookAt(target.Position,target.Position+(e.heading or -Vector3.zAxis))
   *CFrame.Angles(math.asin(math.clamp(dir.Y,-.85,.85)),0,0)
  local old=e.pose
  local snap=(target.Position-old.Position).Magnitude>12
  e.pose=if snap then facing else old:Lerp(facing,1-math.exp(-dt*24))
  local turn=old.RightVector:Dot(e.pose.LookVector)
  local speed=if snap then 0 else math.min(55,(e.pose.Position-old.Position).Magnitude/dt)
  local blend=1-math.exp(-dt*11)
  e.bank+=(-math.clamp(turn/(dt*4),-1,1)*.47-e.bank)*blend
  e.speed+=(speed-e.speed)*blend
  local rush=math.clamp((e.speed-17)/26,0,1)
  local hover=math.sin(now*6+e.seed)*(1-rush)
  local cf=e.pose*CFrame.new(0,hover*.1,0)*CFrame.Angles(.065*hover-.14*rush,0,e.bank)
  e.art:PivotTo(cf)
  e.pollen.Enabled=distance<65
  e.pollen.Rate=5+10*rush
  -- Slow the beat on sparse far updates to avoid strobing.
  e.phase=(e.phase+dt*math.min(46+12*rush,2.2/dt))%(2*math.pi)
  local wave=.22+.77*math.sin(e.phase)
  local sweep=.23*math.cos(e.phase)+.18*rush
  for _,side in ipairs(sides) do
   e.wings[side]:PivotTo(cf*CFrame.new(side*.48,.57,-.46)*CFrame.Angles(0,-side*sweep,side*wave-e.bank*.21))
  end
 end
end)
