
-- Trap Run 0.1.1 | clean UI, resilient respawn, solo practice
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local PhysicsService = game:GetService("PhysicsService")
local RunService = game:GetService("RunService")
local rng = Random.new()
local N, STEP, TOP = 15, 40, 20
local FINISH = N*STEP+40
local ROUND_TIME = 120
local BASE = Color3.fromRGB(49,64,83)
local BLUE = Color3.fromRGB(46,158,237)
local ORANGE = Color3.fromRGB(255,175,50)
local RED = Color3.fromRGB(239,76,79)
local GREEN = Color3.fromRGB(73,216,139)
local WHITE = Color3.fromRGB(230,241,255)
local world = Instance.new("Folder")
world.Name = "TrapRunWorld"
world.Parent = workspace
local net = Instance.new("Folder")
net.Name = "TrapRun"
net.Parent = RS
local jumpStation = Instance.new("RemoteEvent")
jumpStation.Name = "Station"
jumpStation.Parent = net
local cue = Instance.new("RemoteEvent")
cue.Name = "Cue"
cue.Parent = net
local phase, roundId = "waiting", 0
local states, turns, traps = {}, {}, {}
local map, lobby
local trainingRole, trainingRequest, stopTraining = nil, nil, false
local bot
local LOBBY_POS=Vector3.new(-150,TOP+4,0)
local teleports=setmetatable({}, {__mode="k"})
local function setPhase(p, msg, t)
 phase = p
 net:SetAttribute("Phase",p)
 net:SetAttribute("Message",msg)
 net:SetAttribute("Time",t or 0)
end
local function part(parent,name,pos,size,color,material)
 local p = Instance.new("Part")
 p.Name=name; p.Anchored=true; p.Size=size; p.Position=pos
 p.Color=color; p.Material=material or Enum.Material.SmoothPlastic
 p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
 p.Parent=parent
 return p
end
local function sign(parent,pos,txt,color,w,h)
 local p=part(parent,"Sign",pos,Vector3.new(1,1,1),color)
 p.Transparency=1; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false
 local g=Instance.new("BillboardGui")
 g.Size=UDim2.fromOffset(w or 145,h or 38); g.MaxDistance=32
 g.AlwaysOnTop=false; g.Parent=p
 local l=Instance.new("TextLabel")
 l.Size=UDim2.fromScale(1,1); l.BackgroundTransparency=.18
 l.BackgroundColor3=Color3.fromRGB(20,28,42)
 l.TextColor3=color; l.Font=Enum.Font.GothamBold
 l.TextScaled=true; l.TextWrapped=true; l.Text=txt; l.Parent=g
 local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,9); c.Parent=l
 return l
end
local function floor(parent,name,x,length,z,width,color)
 return part(parent,name,Vector3.new(x,TOP-1,z),Vector3.new(length,2,width),color)
end
local function cosmetic(p)
 p.CanCollide=false; p.CanTouch=false; p.CanQuery=false
 return p
end
local function rail(parent,x,length,z)
 part(parent,"Rail",Vector3.new(x,TOP+1.4,z),Vector3.new(length,2.8,.45),BASE)
end
local function teleport(p,pos,speed)
 local char=p.Character
 local hum=char and char:FindFirstChildOfClass("Humanoid")
 local root=char and char:FindFirstChild("HumanoidRootPart")
 if not hum or not root or hum.Health<=0 then return end
 -- Stabilize the assembly through the network handoff, instead of killing it.
 local ticket=(teleports[char] or 0)+1
 teleports[char]=ticket
 root.Anchored=true
 char:PivotTo(CFrame.lookAt(pos,pos+Vector3.new(1,0,0)))
 root.AssemblyLinearVelocity=Vector3.zero
 root.AssemblyAngularVelocity=Vector3.zero
 hum.WalkSpeed=speed
 task.delay(.12,function()
  if p.Character==char and root.Parent and teleports[char]==ticket then
   root.AssemblyLinearVelocity=Vector3.zero
   root.Anchored=false
  end
 end)
end
local function spawnPos(p)
 local s=states[p]
 if s and (phase=="prep" or phase=="race") then
  if s.role=="controller" then return Vector3.new((s.station or 1)*STEP,TOP+4,29),32 end
  if s.role=="runner" then
   if s.finished then return Vector3.new(FINISH+8,TOP+4,0),16 end
   return Vector3.new(s.checkpoint==0 and 0 or s.checkpoint*STEP+20,TOP+4,s.lane),22
  end
 end
 return LOBBY_POS,16
end
local function placePlayer(p)
 local pos,speed=spawnPos(p)
 local s=states[p]
 if s then
  s.protectedUntil=os.clock()+1.6
  s.relocatedAt=os.clock()
 end
 teleport(p,pos,speed)
end
pcall(function() PhysicsService:RegisterCollisionGroup("TrapPlayers") end)
pcall(function() PhysicsService:CollisionGroupSetCollidable("TrapPlayers","TrapPlayers",false) end)
local function onCharacter(p,char)
 local root=char:WaitForChild("HumanoidRootPart",10)
 local hum=char:WaitForChild("Humanoid",10)
 if not root or not hum or p.Character~=char then return end
 local function noBump(v) if v:IsA("BasePart") then v.CollisionGroup="TrapPlayers" end end
 for _,v in char:GetDescendants() do noBump(v) end
 char.DescendantAdded:Connect(noBump)
 placePlayer(p)
 hum.Died:Connect(function()
  local s=states[p]
  if p.Character==char and phase=="race" and s and s.role=="runner" and not s.finished then
   s.deaths+=1; s.progress=s.checkpoint
   p:SetAttribute("Deaths",s.deaths); p:SetAttribute("Progress",s.progress)
  end
 end)
 -- Roblox's default spawn placement can occur after CharacterAdded.
 task.delay(.45,function()
  if p.Character~=char or hum.Health<=0 then return end
  local pos=spawnPos(p)
  if (pos.X>-30 and root.Position.X<-90) or (pos.X<-90 and root.Position.X>-90) or root.Position.Y<10 then
   placePlayer(p)
  end
 end)
end
local function addPlayer(p)
 p:SetAttribute("Role","lobby"); p:SetAttribute("Progress",0)
 p:SetAttribute("TrapName",""); p:SetAttribute("TrapCooldown",0)
 p:SetAttribute("Checkpoint",0); p:SetAttribute("Deaths",0)
 p.CharacterAdded:Connect(function(c) onCharacter(p,c) end)
 if p.Character then task.spawn(onCharacter,p,p.Character) end
end
Players.RespawnTime=1.5
Players.PlayerAdded:Connect(addPlayer)
for _,p in Players:GetPlayers() do addPlayer(p) end
Players.PlayerRemoving:Connect(function(p) states[p]=nil; turns[p]=nil end)
local function buildLobby()
 lobby=Instance.new("Folder"); lobby.Name="Lobby"; lobby.Parent=world
 floor(lobby,"Lobby floor",-150,54,0,44,BASE)
 for _,z in {-22,22} do rail(lobby,-150,54,z) end
 for _,x in {-177,-123} do
  part(lobby,"Guardrail",Vector3.new(x,TOP+1.4,0),Vector3.new(.5,2.8,44),BASE)
 end
 local spawn=Instance.new("SpawnLocation")
 spawn.Name="LobbySpawn"; spawn.Size=Vector3.new(8,1,8)
 spawn.Position=Vector3.new(-150,TOP+.5,0); spawn.Anchored=true
 spawn.Neutral=true; spawn.Duration=0; spawn.Color=BLUE; spawn.Parent=lobby
 sign(lobby,Vector3.new(-139,TOP+8,0),"TRAP RUN",WHITE,200,48)
 for _,z in {-17,17} do
  for _,x in {-172,-158,-142,-128} do
   local p=part(lobby,"Light",Vector3.new(x,TOP+4,z),Vector3.new(1,8,1),BASE)
   local bulb=cosmetic(part(lobby,"Neon",p.Position+Vector3.new(0,4,0),Vector3.new(3,1,3),BLUE,Enum.Material.Neon))
  end
 end
end
buildLobby()
local specs={
 {"Chão falso","drop",10,2.3},
 {"Martelo lateral","sweep",8,2.4},
 {"Soco hidráulico","piston",8,2},
 {"Laser de segurança","laser",10,2.6},
 {"Barril rolante","roller",10,2.5},
 {"Prensa gigante","crusher",10,2.5},
 {"Ponte partida","split",11,2.8},
 {"Portões surpresa","gates",9,2.5},
 {"Barra giratória","spin",9,3},
 {"Ventilador","wind",10,2.8},
 {"Placas alternadas","tiles",9,2.7},
 {"Aríete duplo","double",10,2.6},
 {"Laser em movimento","movinglaser",10,2.5},
 {"Pêndulo","pendulum",10,3},
 {"Última prensa","final",12,3}
}
local function hazard(t,name,pos,size,color,shape)
 local p=cosmetic(part(t.folder,name,pos,size,color or RED,Enum.Material.Metal))
 if shape then p.Shape=shape end
 local h={p=p,home=p.CFrame,visible=p.Transparency}
 table.insert(t.hazards,h)
 return h
end
local function bridge(t,x,len,z,width)
 local p=floor(t.folder,"Bridge",x,len,z,width,Color3.fromRGB(87,109,130))
 table.insert(t.bridge,p)
 return p
end
local function buildMap()
 map=Instance.new("Folder"); map.Name="Factory"; map.Parent=world
 traps={}
 floor(map,"Starting platform",0,40,0,24,BASE)
 floor(map,"Finish",FINISH,40,0,24,GREEN)
 sign(map,Vector3.new(8,TOP+7,0),"LARGADA  →",BLUE)
 sign(map,Vector3.new(FINISH,TOP+7,0),"CHEGADA",GREEN)
 for i=0,N do
  local x=i*STEP+20
  for _,z in {-8,8} do
   cosmetic(part(map,"Direction marking",Vector3.new(x,TOP+.035,z),Vector3.new(4,.06,.35),WHITE))
  end
  local arrow=cosmetic(part(map,"Arrow",Vector3.new(x+1.5,TOP+.04,0),Vector3.new(3,.07,.4),WHITE))
  arrow.CFrame*=CFrame.Angles(0,math.rad(40),0)
  local arrow2=cosmetic(part(map,"Arrow",Vector3.new(x+1.5,TOP+.04,0),Vector3.new(3,.07,.4),WHITE))
  arrow2.CFrame*=CFrame.Angles(0,math.rad(-40),0)
 end
 for i=0,N do
  local x=i*STEP+20
  floor(map,"Connector",x,12,0,24, i>0 and i%3==0 and GREEN or BASE)
  if i>0 and i%3==0 then
   cosmetic(part(map,"Checkpoint stripe",Vector3.new(x,TOP+.04,0),Vector3.new(2,.08,24),GREEN,Enum.Material.Neon))
  end
 end
 floor(map,"Final approach",N*STEP+28,16,0,24,BASE)
 floor(map,"Controller walk",FINISH/2,FINISH+40,29,14,BASE)
 rail(map,FINISH/2,FINISH+40,36)
 part(map,"Separator",Vector3.new(FINISH/2,TOP+8,17),Vector3.new(FINISH+40,16,1),Color3.fromRGB(77,108,135),Enum.Material.Glass).Transparency=.72
 for _,z in {-12,12} do
  rail(map,0,40,z); rail(map,FINISH,40,z)
  for i=0,N do rail(map,i*STEP+20,12,z) end
 end
 for i,spec in ipairs(specs) do
  local x=i*STEP
  local t={i=i,x=x,kind=spec[2],cooldown=spec[3],duration=spec[4],ready=0,active=false,hazards={},bridge={},lastHit={}}
  t.folder=Instance.new("Folder"); t.folder.Name=string.format("%02d %s",i,spec[1]); t.folder.Parent=map
  traps[i]=t
  local kind=t.kind
  if kind=="drop" then bridge(t,x,28,0,24)
  elseif kind=="split" then
   bridge(t,x,28,-6,12); bridge(t,x,28,6,12)
  elseif kind=="tiles" then
   for j=-1,1 do bridge(t,x+j*9.33,9.33,-6,12); bridge(t,x+j*9.33,9.33,6,12) end
  else floor(t.folder,"Track",x,28,0,24,BASE); rail(t.folder,x,28,-12); rail(t.folder,x,28,12) end
  if kind=="sweep" then
   hazard(t,"Hammer",Vector3.new(x,TOP+5,-17),Vector3.new(5,8,8),ORANGE)
  elseif kind=="piston" then
   for j=-1,1 do hazard(t,"Piston",Vector3.new(x+j*8,TOP+3,-17),Vector3.new(5,5,7),ORANGE) end
  elseif kind=="laser" or kind=="movinglaser" then
   local h=hazard(t,"Laser",Vector3.new(x,TOP+2.3,0),Vector3.new(1,4.6,24),RED)
   h.p.Material=Enum.Material.Neon; h.p.Transparency=1; h.visible=.15
  elseif kind=="roller" then
   local h=hazard(t,"Barrel",Vector3.new(x+18,TOP+3,0),Vector3.new(6,6,8),ORANGE,Enum.PartType.Cylinder)
   h.p.CFrame=CFrame.new(h.p.Position)*CFrame.Angles(0,math.pi/2,0)
   h.home=h.p.CFrame
   h.p.Transparency=1
  elseif kind=="crusher" or kind=="final" then
   hazard(t,"Press",Vector3.new(x,TOP+15,0),Vector3.new(kind=="final" and 16 or 10,3,24),ORANGE)
   if kind=="final" then hazard(t,"Second press",Vector3.new(x+9,TOP+15,0),Vector3.new(6,3,24),ORANGE) end
  elseif kind=="gates" then
   for j=-1,1 do hazard(t,"Gate",Vector3.new(x+j*8,TOP+12,j%2==0 and 6 or -6),Vector3.new(2,8,12),ORANGE) end
  elseif kind=="spin" then
   hazard(t,"Rotating bar",Vector3.new(x,TOP+2,0),Vector3.new(24,1.5,2),ORANGE)
  elseif kind=="wind" then
   local fan=cosmetic(part(t.folder,"Fan",Vector3.new(x,TOP+6,-15),Vector3.new(11,11,2),BLUE,Enum.Material.Metal))
   local blade=cosmetic(part(t.folder,"Rotor",fan.Position+Vector3.new(0,0,1.2),Vector3.new(9,1.3,.5),WHITE))
   t.fan=blade
  elseif kind=="double" then
   hazard(t,"Ram left",Vector3.new(x-6,TOP+3,-17),Vector3.new(7,5,8),ORANGE)
   hazard(t,"Ram right",Vector3.new(x+6,TOP+3,17),Vector3.new(7,5,8),ORANGE)
  elseif kind=="pendulum" then
   hazard(t,"Pendulum",Vector3.new(x,TOP+10,-15),Vector3.new(7,7,7),ORANGE,Enum.PartType.Ball)
  end
  t.warning=cosmetic(part(t.folder,"Warning stripe",Vector3.new(x-13.6,TOP+.08,0),Vector3.new(.7,.15,24),GREEN,Enum.Material.Neon))
  local panel=cosmetic(part(t.folder,"Button "..i,Vector3.new(x,TOP+.12,24),Vector3.new(5,.22,3),GREEN,Enum.Material.Neon))
  t.panel=panel
 end
 -- Separate low safety plane: no hidden traversable floor beneath traps.
 local pit=cosmetic(part(map,"Pit",Vector3.new(FINISH/2,0,8),Vector3.new(FINISH+100,1,100),Color3.fromRGB(18,25,37)))
end
local function animate(h,cf,seconds)
 return TweenService:Create(h.p,TweenInfo.new(seconds,Enum.EasingStyle.Linear),{CFrame=cf})
end
local function resetTrap(t)
 t.active=false
 for _,h in t.hazards do
  h.p.CFrame=h.home
  h.p.Transparency=(t.kind=="laser" or t.kind=="movinglaser" or t.kind=="roller" or t.kind=="spin") and 1 or h.visible
 end
 for _,p in t.bridge do p.CanCollide=true; p.Transparency=0; p.Color=Color3.fromRGB(87,109,130) end
end
local function activate(t,p)
 if phase~="race" or not map or not t or not t.panel.Parent or os.clock()<t.ready then return end
 if p then
  local s=states[p]; local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  if not s or s.role~="controller" or not root or (root.Position-t.panel.Position).Magnitude>15 then return end
  s.activations+=1; p:SetAttribute("Activations",s.activations)
 elseif trainingRole~="runner" then return end
 local token=roundId
 t.ready=os.clock()+t.cooldown
 t.warning.Color=ORANGE; t.panel.Color=ORANGE
 t.lastHit={}
 task.spawn(function()
  task.wait(.38)
  if phase~="race" or token~=roundId or not t.folder.Parent then return end
  t.active=true; t.warning.Color=RED; t.started=os.clock()
  local k=t.kind; local animations={}
  local function move(h,cf,d) local tw=animate(h,cf,d); table.insert(animations,tw); tw:Play() end
  for j,h in t.hazards do
   h.p.Transparency=h.visible
   if k=="sweep" then move(h,CFrame.new(t.x,TOP+5,17),t.duration)
   elseif k=="piston" then move(h,h.home+Vector3.new(0,0,24),.45)
   elseif k=="roller" then move(h,h.home+Vector3.new(-36,0,0),t.duration)
   elseif k=="crusher" or k=="final" then move(h,h.home+Vector3.new(0,-12,0),.45)
   elseif k=="gates" then move(h,h.home+Vector3.new(0,-9,0),.3)
   elseif k=="double" then move(h,h.home+Vector3.new(0,0,j==1 and 22 or -22),.45)
   elseif k=="movinglaser" then h.p.CFrame=CFrame.new(t.x-13,TOP+2.3,0); move(h,CFrame.new(t.x+13,TOP+2.3,0),t.duration)
   end
  end
  if k=="drop" or k=="split" or k=="tiles" then
   for j,b in t.bridge do
    if k=="drop" or (k=="split" and j==1) or (k=="tiles" and j%2==1) then b.CanCollide=false; b.Transparency=.9 end
   end
  end
  task.wait(t.duration)
  for _,tw in animations do tw:Cancel() end
  if token==roundId and t.folder.Parent then resetTrap(t) end
 end)
end
local function hookMap()
 for _,t in traps do
  resetTrap(t)
 end
end
local function chooseStation(p,index)
 local s=states[p]
 if not s or s.role~="controller" or phase~="race" or os.clock()<(s.nextTravel or 0) then return end
 if typeof(index)~="number" or index~=index or index<1 or index>N or index%1~=0 then return end
 s.nextTravel=os.clock()+.9; s.station=index
 teleport(p,Vector3.new(index*STEP,TOP+4,29),32)
 p:SetAttribute("Station",index)
 p:SetAttribute("TrapName",specs[index][1])
 p:SetAttribute("TrapCooldown",math.max(0,math.ceil(traps[index].ready-os.clock())))
end
jumpStation.OnServerEvent:Connect(function(p,action)
 if action=="practiceRunner" or action=="practiceController" then
  if #Players:GetPlayers()==1 and phase=="waiting" and not trainingRequest then
   trainingRequest=action=="practiceRunner" and "runner" or "controller"
  end
  return
 elseif action=="leave" then
  if trainingRole and states[p] then stopTraining=true end
  return
 end
 local s=states[p]; if not s or s.role~="controller" or phase~="race" then return end
 if action=="activate" then
  local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  if root then
   local idx=math.clamp(math.floor(root.Position.X/STEP+.5),1,N)
   activate(traps[idx],p)
  end
 elseif action=="front" then
  local best=bot and bot.x or 0
  for q,rs in states do
   if rs.role=="runner" and not rs.finished then
    local root=q.Character and q.Character:FindFirstChild("HumanoidRootPart")
    if root and root.Position.Z<14 and root.Position.Z>-14 and root.Position.X>=-20 then
     best=math.max(best,root.Position.X)
    end
   end
  end
  chooseStation(p,math.clamp(math.floor(best/STEP+.5)+1,1,N))
 elseif action=="next" then chooseStation(p,math.min(N,(s.station or 1)+1))
 elseif action=="prev" then chooseStation(p,math.max(1,(s.station or 1)-1)) end
end)
local function resetRunner(p,s)
 if phase~="race" or s.finished or os.clock()<(s.protectedUntil or 0) then return end
 s.deaths+=1; s.progress=s.checkpoint
 p:SetAttribute("Deaths",s.deaths); p:SetAttribute("Progress",s.progress)
 placePlayer(p)
 cue:FireClient(p,"Voltou ao checkpoint!")
end
local function tickRunner(p,s,root,hum)
 local pos=root.Position
 -- The engine's lobby spawn is never a lethal runner location.
 if pos.X<-90 then
  if os.clock()-(s.relocatedAt or 0)>.45 then placePlayer(p) end
  return
 end
 if pos.Y<12 or math.abs(pos.Z)>15 or pos.X< -25 or pos.X>FINISH+25 then
  resetRunner(p,s); return
 end
 if trainingRole=="runner" then
  for _,t in traps do
   if pos.X>=t.x-15 and pos.X<t.x+2 and os.clock()>=t.ready and not t.practiceAttempt then
    t.practiceAttempt=true
    if rng:NextNumber()<.85 then activate(t,nil) end
   elseif pos.X<t.x-19 then t.practiceAttempt=false end
  end
 end
 if pos.Y>TOP-2 and pos.Y<TOP+13 then
  local nextIndex=s.progress+1
  if nextIndex<=N and pos.X>=nextIndex*STEP+14 and pos.X<=nextIndex*STEP+26 then
   s.progress=nextIndex; p:SetAttribute("Progress",s.progress)
   if nextIndex%3==0 then
    s.checkpoint=nextIndex; p:SetAttribute("Checkpoint",nextIndex/3)
    cue:FireClient(p,"Checkpoint "..(nextIndex/3).." salvo!")
   end
  end
  if s.progress==N and pos.X>=FINISH-13 then
   s.finished=true; s.finishTime=os.clock()
   p:SetAttribute("Role","finished")
   local rank=1
   for q,v in states do if q~=p and v.finished then rank+=1 end end
   p:SetAttribute("Rank",rank)
   cue:FireClient(p,"Chegou em "..rank.."º lugar!")
   placePlayer(p)
   return
  end
 end
 for _,t in traps do
  if t.active and math.abs(pos.X-t.x)<23 and os.clock()>=(s.protectedUntil or 0) then
   if t.kind=="wind" and not t.lastHit[p] and math.abs(pos.X-t.x)<13 and pos.Y<TOP+12 then
    t.lastHit[p]=true; root.AssemblyLinearVelocity=Vector3.new(0,18,65)
   end
   for _,h in t.hazards do
    local relative=h.p.CFrame:PointToObjectSpace(pos); local half=h.p.Size*.5
    if math.abs(relative.X)<half.X+1.2 and math.abs(relative.Y)<half.Y+1.5 and math.abs(relative.Z)<half.Z+1.2 then
     resetRunner(p,s); return
    end
   end
  end
 end
end
-- A simple visible practice runner, not a real player or matchmaking participant.
local function makeBot()
 local model=Instance.new("Model"); model.Name="Corredor de treino"; model.Parent=map
 local torso=cosmetic(part(model,"Torso",Vector3.zero,Vector3.new(2,2,1.2),BLUE))
 local head=cosmetic(part(model,"Head",Vector3.zero,Vector3.new(1.5,1.5,1.5),WHITE))
 head.Shape=Enum.PartType.Ball
 local legs={}
 for i=1,2 do legs[i]=cosmetic(part(model,"Leg",Vector3.zero,Vector3.new(.8,1.7,.8),BASE)) end
 bot={model=model,torso=torso,head=head,legs=legs,x=0,z=0,checkpoint=0,deaths=0,protectedUntil=0,finished=false}
end
local function tickBot(dt)
 if not bot or bot.finished then return end
 local b=bot; local now=os.clock()
 local protected=now<b.protectedUntil
 if not protected then b.x=math.min(FINISH,b.x+17*dt) end
 b.z=math.sin(b.x*.052)*4
 local pos=Vector3.new(b.x,TOP+2.7,b.z)
 local hit=false
 if not protected then
  for _,t in traps do
   if t.active and math.abs(b.x-t.x)<23 then
    if t.kind=="wind" and math.abs(b.x-t.x)<13 then hit=true end
    for _,bridgePart in t.bridge do
     if not bridgePart.CanCollide and math.abs(b.x-bridgePart.Position.X)<bridgePart.Size.X/2 and math.abs(b.z-bridgePart.Position.Z)<bridgePart.Size.Z/2 then hit=true end
    end
    for _,h in t.hazards do
     local q=h.p.CFrame:PointToObjectSpace(pos); local half=h.p.Size*.5
     if math.abs(q.X)<half.X+1 and math.abs(q.Y)<half.Y+1.5 and math.abs(q.Z)<half.Z+1 then hit=true end
    end
   end
  end
 end
 if hit then
  b.deaths+=1; b.x=b.checkpoint==0 and 0 or b.checkpoint*STEP+20
  b.protectedUntil=now+1.1
  for p,s in states do if s.role=="controller" then cue:FireClient(p,"Corredor de treino atingido!") end end
 elseif not protected then
  local cp=math.floor((b.x-20)/(STEP*3))*3
  b.checkpoint=math.clamp(cp,0,N)
 end
 if b.x>=FINISH-8 then b.finished=true end
 local base=CFrame.new(b.x,TOP+2.7,b.z)*CFrame.Angles(0,math.pi/2,0)
 b.torso.CFrame=base
 b.head.CFrame=base*CFrame.new(0,1.7,0)
 for i,leg in ipairs(b.legs) do
  local swing=protected and 0 or math.sin(now*10+(i-1)*math.pi)*.5
  leg.CFrame=base*CFrame.new((i-1.5)*.9,-1.5,0)*CFrame.Angles(swing,0,0)
 end
end
local accum=0
RunService.Heartbeat:Connect(function(dt)
 if phase=="race" then
  tickBot(dt)
  for _,t in traps do
   if t.active then
    local e=os.clock()-t.started
    if t.kind=="spin" then t.hazards[1].p.CFrame=CFrame.new(t.x,TOP+2,0)*CFrame.Angles(0,e*4,0)
    elseif t.kind=="pendulum" then t.hazards[1].p.CFrame=CFrame.new(t.x,TOP+3+9*math.abs(math.cos(e*2.6)),15*math.cos(e*2.6))
    elseif t.kind=="wind" then t.fan.CFrame=CFrame.new(t.fan.Position)*CFrame.Angles(0,0,e*12) end
   end
  end
 end
 accum+=dt; if accum<.07 then return end; accum=0
 for _,p in Players:GetPlayers() do
  if not states[p] or (phase~="race" and phase~="prep") then
   local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
   if root and (root.Position.Y<12 or math.abs(root.Position.X+150)>35 or math.abs(root.Position.Z)>27) then placePlayer(p) end
  end
 end
 if phase~="race" and phase~="prep" then return end
 for p,s in states do
  local c=p.Character; local root=c and c:FindFirstChild("HumanoidRootPart"); local hum=c and c:FindFirstChildOfClass("Humanoid")
  if root and hum and hum.Health>0 then
   if s.role=="controller" then
    if root.Position.Y<12 or root.Position.Z<20 or root.Position.Z>39 or root.Position.X< -20 or root.Position.X>FINISH+20 then
     if os.clock()-(s.relocatedAt or 0)>.45 then placePlayer(p) end
    else
     local station=math.clamp(math.floor(root.Position.X/STEP+.5),1,N)
     if station~=s.station then s.station=station; p:SetAttribute("Station",station) end
     local t=traps[station]
     p:SetAttribute("TrapName",specs[station][1])
     p:SetAttribute("TrapCooldown",math.max(0,math.ceil(t.ready-os.clock())))
     p:SetAttribute("TrapNear",(root.Position-t.panel.Position).Magnitude<=15)
    end
   elseif s.role=="runner" and not s.finished then
    if phase=="prep" then
     if (root.Position.X>9 or root.Position.X< -18 or math.abs(root.Position.Z)>12 or root.Position.Y<12) and os.clock()-(s.relocatedAt or 0)>.45 then placePlayer(p) end
    else tickRunner(p,s,root,hum) end
   elseif s.finished and (root.Position.X<FINISH-18 or math.abs(root.Position.Z)>14 or root.Position.Y<8) then
    teleport(p,Vector3.new(FINISH+8,TOP+4,0),16)
   end
  end
 end
 for _,t in traps do
  local remaining=math.max(0,math.ceil(t.ready-os.clock()))
  local ready=phase=="race" and remaining==0
  t.panel.Color=ready and GREEN or (t.active and RED or ORANGE)
  if not t.active and remaining==0 then t.warning.Color=GREEN end
 end
end)
local function counts()
 local runners,finished,controllers=0,0,0
 for _,s in states do
  if s.role=="runner" then runners+=1; if s.finished then finished+=1 end
  elseif s.role=="controller" then controllers+=1 end
 end
 net:SetAttribute("Finished",finished)
 net:SetAttribute("Runners",runners)
 return runners,finished,controllers
end
local function startRound(practice)
 local list=Players:GetPlayers()
 if (practice and #list~=1) or (not practice and #list<2) then return end
 trainingRole=practice; stopTraining=false; bot=nil
 net:SetAttribute("Training",practice~=nil)
 roundId+=1; states={}
 -- Prioritize players who have controlled fewer times; randomize ties.
 local jitter={}; for _,p in list do jitter[p]=rng:NextNumber() end
 table.sort(list,function(a,b)
  local aa,bb=turns[a] or 0,turns[b] or 0
  return aa==bb and jitter[a]<jitter[b] or aa<bb
 end)
 local nc=#list>=8 and 2 or 1
 buildMap(); hookMap()
 if practice=="controller" then makeBot(); tickBot(0) end
 local prep=practice and 3 or 5
 setPhase("prep","Prepare-se!",prep)
 for i,p in ipairs(list) do
  local role=practice or (i<=nc and "controller" or "runner")
  if role=="controller" and not practice then turns[p]=(turns[p] or 0)+1 end
  states[p]={role=role,progress=0,checkpoint=0,deaths=0,station=1,lane=((i-1)%5-2)*3.5,activations=0}
  p:SetAttribute("Role",role); p:SetAttribute("Progress",0); p:SetAttribute("Checkpoint",0)
  p:SetAttribute("Deaths",0); p:SetAttribute("Activations",0); p:SetAttribute("Station",1); p:SetAttribute("Rank",0)
  p:SetAttribute("TrapName",specs[1][1]); p:SetAttribute("TrapCooldown",0); p:SetAttribute("TrapNear",true)
  placePlayer(p)
 end
 counts()
 for t=prep,1,-1 do net:SetAttribute("Time",t); task.wait(1) end
 setPhase("race","Vá!",ROUND_TIME)
 local abort=false
 local deadline=os.clock()+(practice and 180 or ROUND_TIME)
 while os.clock()<deadline do
  local runners,finished,controllers=counts()
  if practice then
   if stopTraining or #Players:GetPlayers()~=1 or not next(states) then abort=true; break end
   if (practice=="runner" and finished==runners) or (bot and bot.finished) then break end
  else
   if runners==0 or controllers==0 then abort=true; break end
   if finished==runners then break end
  end
  net:SetAttribute("Time",math.ceil(deadline-os.clock()))
  task.wait(.2)
 end
 local runners,finished,controllers=counts()
 local msg
 if practice then msg="Treino encerrado."
 elseif abort then msg="Partida encerrada: faltam jogadores."
 elseif finished==runners then msg="Os corredores venceram!"
 elseif finished==0 then msg="Os controladores venceram!"
 else msg=finished.." de "..runners.." corredores chegaram!" end
 setPhase("results",msg,7)
 roundId+=1
 for _,t in traps do resetTrap(t) end
 for p,s in states do
  if not abort and not practice then
   if s.role=="runner" then cue:FireClient(p,s.finished and "Você venceu!" or "Tempo esgotado!")
   else cue:FireClient(p,"Você impediu "..(runners-finished).." corredor(es) de chegar!") end
  end
  p:SetAttribute("Role","lobby"); teleport(p,Vector3.new(-150,TOP+4,0),16)
 end
 states={}; task.wait(.5)
 map:Destroy(); map=nil; traps={}; bot=nil; trainingRole=nil
 net:SetAttribute("Training",false)
 for t=(practice and 2 or 5),1,-1 do net:SetAttribute("Time",t); task.wait(1) end
end
net:SetAttribute("Training",false)
setPhase("waiting","Jogue sozinho no treino",0)
while true do
 if #Players:GetPlayers()<2 then
  setPhase("waiting","Jogue sozinho no treino",0)
  if trainingRequest then
   local requested=trainingRequest; trainingRequest=nil
   if #Players:GetPlayers()==1 then startRound(requested) end
  else task.wait(.3) end
 else
  trainingRequest=nil
  local valid=true
  for t=12,1,-1 do
   if #Players:GetPlayers()<2 then valid=false; break end
   setPhase("intermission","Próxima corrida",t); task.wait(1)
  end
  if valid then startRound() end
 end
end
