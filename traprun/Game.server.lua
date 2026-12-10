
-- Trap Run 0.2.1
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Physics=game:GetService("PhysicsService")
local Run=game:GetService("RunService")
local Course=require(script.Parent:WaitForChild("Course"))
local V=Vector3.new
local rng=Random.new()
local world=Instance.new("Folder"); world.Name="TrapRunWorld"; world.Parent=workspace
local net=Instance.new("Folder"); net.Name="TrapRun"; net.Parent=RS
local remote=Instance.new("RemoteEvent"); remote.Name="Station"; remote.Parent=net
local cue=Instance.new("RemoteEvent"); cue.Name="Cue"; cue.Parent=net
local look=Instance.new("RemoteEvent"); look.Name="Look"; look.Parent=net
local lobby=Course.buildLobby(world)
local phase,states,turns,traps="waiting",{},{},{}
local map,training,request,bot=nil,nil,nil,nil
local stop=false
local sequence=setmetatable({}, {__mode="k"})
local function phaseTo(p,msg,time)
 phase=p; net:SetAttribute("Phase",p); net:SetAttribute("Message",msg); net:SetAttribute("Time",time or 0)
end
local function rootOf(p)
 local c=p.Character; return c and c:FindFirstChild("HumanoidRootPart")
end
local function attr(p,key,value)
 if p:GetAttribute(key)~=value then p:SetAttribute(key,value) end
end
local function teleport(p,pos,dir,speed,camera)
 local c=p.Character; local root=rootOf(p); local h=c and c:FindFirstChildOfClass("Humanoid")
 if not root or not h or h.Health<=0 then return end
 local serial=(sequence[c] or 0)+1; sequence[c]=serial
 local oldForce=root:FindFirstChild("TrapWind")
 if oldForce then oldForce:Destroy() end
 local oldAttachment=root:FindFirstChild("TrapWindAttachment")
 if oldAttachment then oldAttachment:Destroy() end
 h.PlatformStand=false; h.AutoRotate=true
 root.Anchored=true; c:PivotTo(CFrame.lookAt(pos,pos+dir))
 root.AssemblyLinearVelocity=V(0,0,0); root.AssemblyAngularVelocity=V(0,0,0)
 h.WalkSpeed=speed
 if camera then look:FireClient(p,dir) end
 task.delay(.13,function()
  if p.Character==c and root.Parent and sequence[c]==serial then
   root.AssemblyLinearVelocity=V(0,0,0); root.Anchored=false
   pcall(function() root:SetNetworkOwnershipAuto() end)
  end
 end)
end
local function active() return phase=="prep" or phase=="race" end
local function routeSpawn(p,s,dist,camera)
 local cf=Course.at(dist)
 teleport(p,cf.Position+V(0,4,0)+cf.ZVector*(s.lane or 0),cf.XVector,22,camera)
end
local function controllerSpawn(p,s,camera)
 local t=traps[s.station or 1]; if not t then return end
 teleport(p,t.control.Position+V(0,4,0),-t.cf.ZVector,27,camera)
end
local function place(p,camera)
 local s=states[p]
 if s and active() and map then
  s.protected=os.clock()+1.3; s.relocated=os.clock(); s.impact=nil; s.pendingReset=nil; s.lastPush={}; s.lastSource=nil; s.sourceUntil=0; s.offSince=nil; s.lastImpactCue=0
  if s.role=="controller" then controllerSpawn(p,s,camera)
  elseif s.finished then routeSpawn(p,s,Course.length,camera)
  else routeSpawn(p,s,s.checkpointDistance or 0,camera) end
 else teleport(p,Course.lobby,V(1,0,0),16,camera) end
end
pcall(function() Physics:RegisterCollisionGroup("TrapPlayers") end)
pcall(function() Physics:CollisionGroupSetCollidable("TrapPlayers","TrapPlayers",false) end)
local function onCharacter(p,c)
 local root=c:WaitForChild("HumanoidRootPart",10)
 local hum=c:WaitForChild("Humanoid",10)
 if not root or not hum or p.Character~=c then return end
 local function group(v) if v:IsA("BasePart") then v.CollisionGroup="TrapPlayers" end end
 for _,v in c:GetDescendants() do group(v) end
 c.DescendantAdded:Connect(group)
 place(p,true)
 hum.Died:Connect(function()
  local s=states[p]
  if p.Character==c and phase=="race" and s and s.role=="runner" and not s.finished then s.progress=s.checkpoint end
 end)
 task.delay(.5,function()
  if p.Character~=c or hum.Health<=0 then return end
  local s=states[p]
  if s and active() and (root.Position-Course.lobby).Magnitude<35 then place(p,true)
  elseif not (s and active()) and (root.Position-Course.lobby).Magnitude>35 then place(p,true) end
 end)
end
local function addPlayer(p)
 attr(p,"Role","lobby"); attr(p,"Station",1); attr(p,"TrapName",""); attr(p,"TrapCooldown",0); attr(p,"TrapNear",false)
 p.CharacterAdded:Connect(function(c) onCharacter(p,c) end)
 if p.Character then task.spawn(onCharacter,p,p.Character) end
end
Players.RespawnTime=1.5
Players.PlayerAdded:Connect(addPlayer)
Players.PlayerRemoving:Connect(function(p) states[p]=nil; turns[p]=nil end)
for _,p in Players:GetPlayers() do addPlayer(p) end
local function nearestStation(pos)
 local best,dist=1,math.huge
 for i,t in ipairs(traps) do
  local d=(V(pos.X,Course.top,pos.Z)-t.control.Position).Magnitude
  if d<dist then best=i; dist=d end
 end
 return best,dist
end
local function controllerInfo(p,s,root)
 local i,d=nearestStation(root.Position)
 s.station=i
 local t=traps[i]
 attr(p,"Station",i); attr(p,"TrapName",t.name)
 attr(p,"TrapCooldown",math.max(0,math.ceil(t.ready-os.clock())))
 attr(p,"TrapNear",d<=10)
end
local function chooseStation(p,s,i)
 if os.clock()<(s.nextMove or 0) then return end
 s.nextMove=os.clock()+.45; s.station=math.clamp(i,1,#traps)
 s.relocated=os.clock()
 controllerSpawn(p,s,true)
 attr(p,"Station",s.station); attr(p,"TrapName",traps[s.station].name)
 attr(p,"TrapCooldown",math.max(0,math.ceil(traps[s.station].ready-os.clock()))); attr(p,"TrapNear",true)
end
remote.OnServerEvent:Connect(function(p,action)
 if action=="practiceRunner" or action=="practiceController" then
  if #Players:GetPlayers()==1 and phase=="waiting" then request=action=="practiceRunner" and "runner" or "controller" end
  return
 elseif action=="leave" then if training and states[p] then stop=true end; return end
 local s=states[p]; if not s or s.role~="controller" or phase~="race" then return end
 local root=rootOf(p); if not root then return end
 if action=="activate" then
  local i,d=nearestStation(root.Position)
  if d<=10 and math.abs(root.Position.Y-Course.top)<12 then Course.trigger(traps[i],os.clock()) end
 elseif action=="next" then chooseStation(p,s,s.station+1)
 elseif action=="prev" then chooseStation(p,s,s.station-1)
 elseif action=="front" then
  local lead=bot and bot.d or 0
  for q,v in states do
   if v.role=="runner" and not v.finished then local rt=rootOf(q); if rt then local d=Course.project(rt.Position); lead=math.max(lead,d) end end
  end
  local i=#traps
  for j,t in ipairs(traps) do if t.d>=lead then i=j; break end end
  chooseStation(p,s,i)
 end
end)
local function resetRunner(p,s,force,reason)
 if s.finished or os.clock()-(s.relocated or 0)<.4 then return end
 if not force and os.clock()<(s.protected or 0) then return end
 s.progress=s.checkpoint; place(p,true)
 if reason then cue:FireClient(p,reason,"fall") end
end
local function pushRunner(p,s,root,t,dir,strength,lift,now)
 s.lastPush=s.lastPush or {}
 if now<(s.lastPush[t] or 0) then return end
 s.lastPush[t]=now+(t.kind=="fan" and .25 or .8)
 s.lastSource=t.name; s.sourceUntil=now+2.4
 local hum=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
 if not hum or root.Anchored then return end
 local serial=sequence[p.Character]
 pcall(function() root:SetNetworkOwner(nil) end)
 if t.kind~="fan" then
  hum.PlatformStand=true; hum.AutoRotate=false
  root.AssemblyAngularVelocity=V(0,0,0)
 end
 local wind=root:FindFirstChild("TrapWind")
 if wind then wind:Destroy() end
 local attachment=root:FindFirstChild("TrapWindAttachment")
 if attachment then attachment:Destroy() end
 if t.kind=="fan" then
  attachment=Instance.new("Attachment"); attachment.Name="TrapWindAttachment"; attachment.Parent=root
  wind=Instance.new("LinearVelocity"); wind.Name="TrapWind"; wind.Attachment0=attachment
  wind.RelativeTo=Enum.ActuatorRelativeTo.World
  wind.VelocityConstraintMode=Enum.VelocityConstraintMode.Plane
  wind.PrimaryTangentAxis=dir
  wind.SecondaryTangentAxis=V(-dir.Z,0,dir.X)
  wind.PlaneVelocity=Vector2.new(strength,0)
  wind.ForceLimitsEnabled=false; wind.Parent=root
  task.delay(.38,function()
   if wind and wind.Parent then wind:Destroy() end
   if attachment and attachment.Parent then attachment:Destroy() end
  end)
 end
 root.AssemblyLinearVelocity=dir*strength+V(0,lift,0)
 s.impact=now+(t.kind=="fan" and .4 or .65)
 local release=s.impact
 task.delay(t.kind=="fan" and .4 or .65,function()
  if p.Character and root==rootOf(p) and sequence[p.Character]==serial and s.impact==release and root.Parent then
   hum.PlatformStand=false; hum.AutoRotate=true
   if not root.Anchored then pcall(function() root:SetNetworkOwnershipAuto() end) end
  end
 end)
 if now>(s.lastImpactCue or 0) then
  s.lastImpactCue=now+1.1
  cue:FireClient(p,t.name..": empurrão!","push")
 end
end
local function redContact(p,s,t,now)
 if s.pendingReset then return end
 s.pendingReset=now+.28
 cue:FireClient(p,"Você tocou em "..t.name..".","danger")
 local root=rootOf(p)
 local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
 if root and h then
  pcall(function() root:SetNetworkOwner(nil) end)
  local wind=root:FindFirstChild("TrapWind"); if wind then wind:Destroy() end
  local attachment=root:FindFirstChild("TrapWindAttachment"); if attachment then attachment:Destroy() end
  root.AssemblyLinearVelocity=V(0,0,0); root.Anchored=true
 end
end
local function tickRunner(p,s,root,now)
 local pos=root.Position
 if s.pendingReset then
  if now>=s.pendingReset then resetRunner(p,s,true) end
  return
 end
 local d,gap=Course.project(pos)
 if (pos-Course.lobby).Magnitude<36 then
  if now-(s.relocated or 0)>.45 then place(p,true) end
  return
 end
 if phase=="prep" then
  if d>9 or gap>13 or pos.Y<Course.top-6 then resetRunner(p,s,true) end
  return
 end
 local impacted=now<(s.sourceUntil or 0)
 -- Allow actual knockback flight. A player is not reset merely for leaving the lane while airborne.
 if pos.Y<Course.top-10 then
  resetRunner(p,s,true,impacted and ("Caiu após "..s.lastSource..".") or "Você caiu do percurso.")
  return
 end
 if gap>13 then
  if impacted and pos.Y>Course.top-10 then
   if not s.offSince then s.offSince=now end
   if now-s.offSince>2 then resetRunner(p,s,true,"Fora do percurso após "..s.lastSource..".") end
   return
  end
  resetRunner(p,s,true,"Você saiu do percurso."); return
 end
 s.offSince=nil
 if pos.Y>Course.top+45 then resetRunner(p,s,true,"Você saiu do percurso."); return end
 local nextTrap=traps[s.progress+1]
 if nextTrap and d>nextTrap.d+32 and not impacted then resetRunner(p,s,true,"Volte pelo caminho."); return end
 for _,t in ipairs(traps) do
  if t.active and math.abs(d-t.d)<20 and Course.floorMissing(t,pos) and pos.Y<Course.top+3.5 then
   s.lastSource=t.name; s.sourceUntil=now+2.4
  end
 end
 if training=="runner" then
  for _,t in ipairs(traps) do
   if d>=t.d-14 and d<t.d+4 and not t.attempt then
    if now>=t.ready then t.attempt=true; if rng:NextNumber()<.86 then Course.trigger(t,now) end end
   elseif d<t.d-19 then t.attempt=false end
  end
 end
 if now>=(s.protected or 0) then
  for _,t in ipairs(traps) do
   if t.active and math.abs(d-t.d)<24 then
    local kind,dir,strength,lift=Course.contact(t,pos)
    if kind=="danger" then redContact(p,s,t,now); return
    elseif kind=="push" then pushRunner(p,s,root,t,dir,strength,lift,now) end
   end
  end
 end
 if nextTrap and d>=nextTrap.d+15 and d<=nextTrap.d+29 and gap<10 then
  s.progress+=1
  if s.progress%3==0 then
   s.checkpoint=s.progress; s.checkpointDistance=nextTrap.d+19
   cue:FireClient(p,"Checkpoint!")
  end
 end
 if s.progress==#traps and d>=Course.length-8 and gap<10 then
  s.finished=true; attr(p,"Role","finished")
  local rank=0; for _,v in states do if v.finished then rank+=1 end end
  attr(p,"Rank",rank); cue:FireClient(p,rank.."º lugar!")
  place(p,true)
 end
end
local function makeBot()
 local model=Instance.new("Model"); model.Name="Corredor de treino"; model.Parent=map
 local function b(name,size,color,shape)
  local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Color=color
  p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false
  if shape then p.Shape=shape end; p.Parent=model; return p
 end
 bot={d=0,checkpoint=0,checkpointDistance=0,progress=0,protected=0,finished=false,model=model,
  torso=b("Torso",V(2,2,1.2),Color3.fromRGB(32,137,230)),
  head=b("Head",V(1.4,1.4,1.4),Color3.fromRGB(249,216,173),Enum.PartType.Ball),
  l=b("Leg L",V(.8,1.7,.8),Color3.fromRGB(57,69,94)),r=b("Leg R",V(.8,1.7,.8),Color3.fromRGB(57,69,94))}
end
local function drawBot(dt,now)
 if not bot or bot.finished then return end
 local b=bot
 if now>=b.protected and not b.flight then b.d=math.min(Course.length,b.d+19*dt) end
 local cf=Course.at(b.d); local z=math.sin(b.d*.06)*2
 local pos=cf.Position+V(0,2.7,0)+cf.ZVector*z
 if b.flight then
  local e=now-b.flight.start
  local target=b.flight.pos+b.flight.dir*b.flight.speed*e+V(0,b.flight.lift*e-36*e*e,0)
  if e<.65 then
   local body=CFrame.lookAt(target,target+cf.XVector)
   b.torso.CFrame=body; b.head.CFrame=body*CFrame.new(0,1.7,0)
   b.l.CFrame=body*CFrame.new(-.45,-1.5,0); b.r.CFrame=body*CFrame.new(.45,-1.5,0)
   return
  end
  local nextD,gap=Course.project(target)
  if gap>10 or target.Y<Course.top-3 then b.d=b.checkpointDistance; b.progress=b.checkpoint
  else b.d=nextD end
  b.flight=nil; b.protected=now+.8
 end
 if now>=b.protected then
  local hit=false
  for _,t in ipairs(traps) do
   if t.active and math.abs(b.d-t.d)<24 then
    local kind,dir,speed,lift=Course.contact(t,pos)
    if kind=="push" then
     b.flight={start=now,pos=pos,dir=dir,speed=speed,lift=lift}
     for p,s in states do if s.role=="controller" then cue:FireClient(p,"Empurrou o corredor!","push") end end
     return
    elseif kind=="danger" or Course.floorMissing(t,pos) then hit=true; break end
   end
  end
  if hit then
   b.d=b.checkpointDistance; b.progress=b.checkpoint; b.protected=now+1.1
   for p,s in states do if s.role=="controller" then cue:FireClient(p,"Acertou!") end end
  else
   local t=traps[b.progress+1]
   if t and b.d>=t.d+15 then
    b.progress+=1
    if b.progress%3==0 then b.checkpoint=b.progress; b.checkpointDistance=t.d+19 end
   end
  end
 end
 cf=Course.at(b.d); pos=cf.Position+V(0,2.7,0)+cf.ZVector*math.sin(b.d*.06)*2
 local body=CFrame.lookAt(pos,pos+cf.XVector)
 b.torso.CFrame=body; b.head.CFrame=body*CFrame.new(0,1.7,0)
 b.l.CFrame=body*CFrame.new(-.45,-1.5,0)*CFrame.Angles(math.sin(now*11)*.5,0,0)
 b.r.CFrame=body*CFrame.new(.45,-1.5,0)*CFrame.Angles(-math.sin(now*11)*.5,0,0)
 if b.d>=Course.length-3 then b.finished=true end
end
local elapsed=0
Run.Heartbeat:Connect(function(dt)
 if not map or not active() then
  elapsed+=dt
  if elapsed>.25 then elapsed=0
   for _,p in Players:GetPlayers() do local rt=rootOf(p); if rt and ((rt.Position-Course.lobby).Magnitude>35 or rt.Position.Y<Course.top-5) then place(p,false) end end
  end
  return
 end
 local now=os.clock()
 -- Update moving models and authoritative collision at a fixed 20 Hz.
 elapsed+=dt
 if elapsed<.05 then return end
 local delta=elapsed; elapsed=0
 for _,t in ipairs(traps) do Course.update(t,now,phase=="race") end
 if phase=="race" and bot then drawBot(delta,now) end
 for _,p in Players:GetPlayers() do
  local s=states[p]; local root=rootOf(p)
  local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
  if root and h and h.Health>0 then
   if not s then
    if (root.Position-Course.lobby).Magnitude>35 or root.Position.Y<Course.top-5 then place(p,false) end
   elseif s.role=="controller" then
    if Course.controlDistance(root.Position)>9 or root.Position.Y<Course.top-6 then
     if now-(s.relocated or 0)>.45 then place(p,true) end
    else controllerInfo(p,s,root) end
   elseif s.finished then
    if (root.Position-Course.at(Course.length).Position).Magnitude>16 then place(p,true) end
   else tickRunner(p,s,root,now) end
  end
 end
end)
local function counts()
 local r,f,c=0,0,0
 for _,s in states do
  if s.role=="runner" then r+=1; if s.finished then f+=1 end else c+=1 end
 end
 return r,f,c
end
local function round(practice)
 local list=Players:GetPlayers()
 if (practice and #list~=1) or (not practice and #list<2) then return end
 training=practice; stop=false; states={}; bot=nil
 net:SetAttribute("Training",practice~=nil)
 local jitter={}; for _,p in list do jitter[p]=rng:NextNumber() end
 table.sort(list,function(a,b)
  local x,y=turns[a] or 0,turns[b] or 0
  if x==y then return jitter[a]<jitter[b] end
  return x<y
 end)
 map,traps=Course.build(world,rng)
 local count=#list>=8 and 2 or 1
 if practice=="controller" then makeBot(); drawBot(0,os.clock()) end
 local prep=practice and 3 or 5
 phaseTo("prep","Prepare-se!",prep)
 for i,p in ipairs(list) do
  local role=practice or (i<=count and "controller" or "runner")
  if role=="controller" and not practice then turns[p]=(turns[p] or 0)+1 end
  states[p]={role=role,station=1,progress=0,checkpoint=0,checkpointDistance=0,lane=((i-1)%5-2)*2.2}
  attr(p,"Role",role); attr(p,"Station",1); attr(p,"TrapName",traps[1].name); attr(p,"TrapCooldown",0); attr(p,"TrapNear",true); attr(p,"Rank",0)
  place(p,true)
 end
 for t=prep,1,-1 do net:SetAttribute("Time",t); task.wait(1) end
 local duration=practice and 180 or 150
 phaseTo("race","Vá!",duration)
 local deadline=os.clock()+duration; local abort=false
 while os.clock()<deadline do
  local r,f,c=counts()
  if practice then
   if stop or #Players:GetPlayers()~=1 or not next(states) then abort=true; break end
   if (practice=="runner" and r>0 and f==r) or (bot and bot.finished) then break end
  else
   if r==0 or c==0 then abort=true; break end
   if f==r then break end
  end
  net:SetAttribute("Time",math.ceil(deadline-os.clock()))
  task.wait(.2)
 end
 local r,f,c=counts()
 local message=practice and "Treino encerrado." or abort and "Partida encerrada." or f==r and "Corredores venceram!" or f==0 and "Controladores venceram!" or f.." de "..r.." chegaram!"
 phaseTo("results",message,4)
 for _,t in ipairs(traps) do Course.reset(t) end
 for p in states do attr(p,"Role","lobby"); place(p,true) end
 states={}; task.wait(.3); map:Destroy(); map=nil; traps={}; bot=nil; training=nil
 net:SetAttribute("Training",false)
 for i=4,1,-1 do net:SetAttribute("Time",i); task.wait(1) end
end
net:SetAttribute("Training",false)
while true do
 if #Players:GetPlayers()<2 then
  phaseTo("waiting","Escolha um treino",0)
  if request then local v=request; request=nil; if #Players:GetPlayers()==1 then round(v) end
  else task.wait(.3) end
 else
  request=nil; local ready=true
  for i=10,1,-1 do
   if #Players:GetPlayers()<2 then ready=false; break end
   phaseTo("intermission","Próxima corrida",i); task.wait(1)
  end
  if ready then round(nil) end
 end
end
