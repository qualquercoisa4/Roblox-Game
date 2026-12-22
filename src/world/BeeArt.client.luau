local RS=game:GetService("ReplicatedStorage")
local Selection=require(RS:WaitForChild("CosmeticSelection"))
local Cosmetics=require(RS:WaitForChild("CreatureCosmetics"))
local Palette=require(RS:WaitForChild("AtelierArt"))
local Run=game:GetService("RunService")
local G=require(game:GetService("ReplicatedStorage"):WaitForChild("FacetedGeometry"))
local folder=workspace:WaitForChild("WildsBees")
local bees={}
local swarms={}
local sides={-1,1}
local gold=Color3.fromRGB(213,151,37); local dark=Color3.fromRGB(48,37,29); local pale=Color3.fromRGB(205,230,218)
local rig=require(game:GetService("ReplicatedStorage"):WaitForChild("CreatureModels")).bee
local Bank=require(RS:WaitForChild("MeshBank"))
local function bakedBody(m) return Bank.clone("minor","bee","Root",CFrame.identity,m,false) end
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
   local item=Selection.creature(m,"bee")
   if item then local a,b=Palette.palette(item); swarm.Color=ColorSequence.new(Color3.fromHex(a),Color3.fromHex(b)) else swarm.Color=ColorSequence.new(Color3.fromRGB(21,17,12),Color3.fromRGB(201,135,35)) end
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
  local skin=Selection.creature(m,"bee_summon")
  if e.art and (e.skin~=(skin and skin.id) or (not skin and not e.art:GetAttribute("BakedBee") and Bank.available("minor","bee"))) then e.art:Destroy(); e.art=nil end
  if not e.art then
   e.art,e.wings,e.pollen=rig(if not skin and Bank.available("minor","bee") then bakedBody else nil); e.pose=target; e.last=now-.1
   e.skin=skin and skin.id
   if skin then Cosmetics.paint(e.art,skin); Cosmetics.decorate(e.art,skin) end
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


