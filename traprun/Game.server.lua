
-- Trap Run 0.1.0 | authoritative multiplayer prototype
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
local participants = 0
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
 g.Size=UDim2.fromOffset(w or 230,h or 65); g.MaxDistance=65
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
 char:PivotTo(CFrame.lookAt(pos,pos+Vector3.new(1,0,0)))
 root.AssemblyLinearVelocity=Vector3.zero
 root.AssemblyAngularVelocity=Vector3.zero
 hum.WalkSpeed=speed
end
local function spawnPos(p)
 local s=states[p]
 if s and (phase=="prep" or phase=="race") then
  if s.role=="controller" then return Vector3.new((s.station or 1)*STEP,TOP+4,29),32 end
  if s.role=="runner" and not s.finished then
   return Vector3.new(s.checkpoint==0 and 0 or s.checkpoint*STEP+20,TOP+4,s.lane),22
  end
 end
 return Vector3.new(-150,TOP+4,0),16
end
local function placePlayer(p)
 local pos,speed=spawnPos(p)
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
 local ff=char:FindFirstChildOfClass("ForceField"); if ff then ff:Destroy() end
 placePlayer(p)
 hum.Died:Connect(function()
  local s=states[p]
  if phase=="race" and s and s.role=="runner" and not s.finished then
   s.deaths+=1; s.progress=s.checkpoint
   s.protectedUntil=os.clock()+2.5
   p:SetAttribute("Deaths",s.deaths); p:SetAttribute("Progress",s.progress)
  end
 end)
end
local function addPlayer(p)
 p:SetAttribute("Role","lobby"); p:SetAttribute("Progress",0)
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
 sign(lobby,Vector3.new(-139,TOP+9,0),"TRAP RUN",WHITE,310,80)
 sign(lobby,Vector3.new(-139,TOP+5,0),"Corra ou controle as armadilhas!",ORANGE,290,55)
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
 sign(map,Vector3.new(0,TOP+8,0),"LARGADA",BLUE)
 sign(map,Vector3.new(FINISH,TOP+8,0),"CHEGADA",GREEN)
 for i=0,N do
  local x=i*STEP+20
  floor(map,"Connector",x,12,0,24, i>0 and i%3==0 and GREEN or BASE)
  if i>0 and i%3==0 then
   sign(map,Vector3.new(x,TOP+5,-12),"CHECKPOINT "..(i/3),GREEN,135,40)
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
  local panel=part(t.folder,"Button "..i,Vector3.new(x,TOP+1.3,29),Vector3.new(3,2.6,3),GREEN,Enum.Material.Neon)
  t.panel=panel
  t.label=sign(t.folder,Vector3.new(x,TOP+6,29),i.." | "..spec[1].."\nPRONTA",WHITE,170,60)
  local prompt=Instance.new("ProximityPrompt")
  prompt.ActionText="Ativar"; prompt.ObjectText=spec[1]; prompt.HoldDuration=0
  prompt.MaxActivationDistance=10; prompt.RequiresLineOfSight=false
  prompt.KeyboardKeyCode=Enum.KeyCode.E; prompt.GamepadKeyCode=Enum.KeyCode.ButtonX
  prompt.Enabled=false; prompt.Parent=panel
  t.prompt=prompt
  sign(t.folder,Vector3.new(x,TOP+5,-12),i.." • "..spec[1],WHITE,145,44)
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
 if phase~="race" or not map or not t.panel.Parent then return end
 local s=states[p]; local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 if not s or s.role~="controller" or not root or (root.Position-t.panel.Position).Magnitude>12 or os.clock()<t.ready then return end
 local token=roundId
 t.ready=os.clock()+t.cooldown; t.prompt.Enabled=false
 t.warning.Color=ORANGE; t.panel.Color=ORANGE
 t.lastHit={}; s.activations+=1
 p:SetAttribute("Activations",s.activations)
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
  t.prompt.Triggered:Connect(function(p) activate(t,p) end)
 end
end
local function chooseStation(p,index)
 local s=states[p]
 if not s or s.role~="controller" or phase~="race" or os.clock()<(s.nextTravel or 0) then return end
 if typeof(index)~="number" or index~=index or index<1 or index>N or index%1~=0 then return end
 s.nextTravel=os.clock()+.9; s.station=index
 teleport(p,Vector3.new(index*STEP,TOP+4,29),32)
 p:SetAttribute("Station",index)
end
jumpStation.OnServerEvent:Connect(function(p,action)
 local s=states[p]; if not s or s.role~="controller" then return end
 if action=="front" then
  local best=0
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
local function kill(hum,s)
 if os.clock()<(s.protectedUntil or 0) then return end
 hum.Health=0
end
local function tickRunner(p,s,root,hum)
 local pos=root.Position
 if pos.Y<8 or math.abs(pos.Z)>14 or pos.X< -25 or pos.X>FINISH+25 then
  hum.Health=0; return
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
   teleport(p,Vector3.new(FINISH+8,TOP+4,0),16)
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
     kill(hum,s); return
    end
   end
  end
 end
end
local accum=0
RunService.Heartbeat:Connect(function(dt)
 if phase=="race" then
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
 if phase~="race" and phase~="prep" then
  for _,p in Players:GetPlayers() do
   local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
   if root and root.Position.Y<8 then placePlayer(p) end
  end
  return
 end
 for p,s in states do
  local c=p.Character; local root=c and c:FindFirstChild("HumanoidRootPart"); local hum=c and c:FindFirstChildOfClass("Humanoid")
  if root and hum and hum.Health>0 then
   if s.role=="controller" then
    if root.Position.Y<8 or root.Position.Z<20 or root.Position.Z>39 or root.Position.X< -20 or root.Position.X>FINISH+20 then placePlayer(p)
    else
     local station=math.clamp(math.floor(root.Position.X/STEP+.5),1,N)
     if station~=s.station then s.station=station; p:SetAttribute("Station",station) end
    end
   elseif s.role=="runner" and not s.finished then
    if phase=="prep" then
     if root.Position.X>9 or root.Position.X< -18 or math.abs(root.Position.Z)>12 or root.Position.Y<8 then placePlayer(p) end
    else tickRunner(p,s,root,hum) end
   elseif s.finished and (root.Position.X<FINISH-18 or math.abs(root.Position.Z)>14 or root.Position.Y<8) then
    teleport(p,Vector3.new(FINISH+8,TOP+4,0),16)
   end
  end
 end
 for _,t in traps do
  local remaining=math.max(0,math.ceil(t.ready-os.clock()))
  local ready=phase=="race" and remaining==0
  t.prompt.Enabled=ready
  t.panel.Color=ready and GREEN or (t.active and RED or ORANGE)
  if not t.active and remaining==0 then t.warning.Color=GREEN end
  local text= t.i.." | "..specs[t.i][1].."\n"..(ready and "PRONTA" or (phase=="prep" and "AGUARDE" or remaining.."s"))
  if t.label.Text~=text then t.label.Text=text end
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
local function startRound()
 local list=Players:GetPlayers()
 if #list<2 then return end
 roundId+=1; states={}; participants=#list
 -- Prioritize players who have controlled fewer times; randomize ties.
 local jitter={}; for _,p in list do jitter[p]=rng:NextNumber() end
 table.sort(list,function(a,b)
  local aa,bb=turns[a] or 0,turns[b] or 0
  return aa==bb and jitter[a]<jitter[b] or aa<bb
 end)
 local nc=#list>=8 and 2 or 1
 buildMap(); hookMap()
 setPhase("prep","Prepare-se!",8)
 for i,p in ipairs(list) do
  local role=i<=nc and "controller" or "runner"
  if role=="controller" then turns[p]=(turns[p] or 0)+1 end
  states[p]={role=role,progress=0,checkpoint=0,deaths=0,station=1,lane=((i-1)%5-2)*3.5,activations=0}
  p:SetAttribute("Role",role); p:SetAttribute("Progress",0); p:SetAttribute("Checkpoint",0)
  p:SetAttribute("Deaths",0); p:SetAttribute("Activations",0); p:SetAttribute("Station",1); p:SetAttribute("Rank",0)
  placePlayer(p)
 end
 counts()
 for t=8,1,-1 do net:SetAttribute("Time",t); task.wait(1) end
 setPhase("race","Vá!",ROUND_TIME)
 local abort=false
 local deadline=os.clock()+ROUND_TIME
 while os.clock()<deadline do
  local runners,finished,controllers=counts()
  if runners==0 or controllers==0 then abort=true; break end
  if finished==runners then break end
  net:SetAttribute("Time",math.ceil(deadline-os.clock()))
  task.wait(.2)
 end
 local runners,finished,controllers=counts()
 local msg
 if abort then msg="Partida encerrada: faltam jogadores."
 elseif finished==runners then msg="Os corredores venceram!"
 elseif finished==0 then msg="Os controladores venceram!"
 else msg=finished.." de "..runners.." corredores chegaram!" end
 setPhase("results",msg,7)
 roundId+=1
 for _,t in traps do t.prompt.Enabled=false; resetTrap(t) end
 for p,s in states do
  if not abort then
   if s.role=="runner" then cue:FireClient(p,s.finished and "Você venceu!" or "Tempo esgotado!")
   else cue:FireClient(p,"Você impediu "..(runners-finished).." corredor(es) de chegar!") end
  end
  p:SetAttribute("Role","lobby"); teleport(p,Vector3.new(-150,TOP+4,0),16)
 end
 states={}; task.wait(.5)
 map:Destroy(); map=nil; traps={}
 for t=7,1,-1 do net:SetAttribute("Time",t); task.wait(1) end
end
setPhase("waiting","Aguardando pelo menos 2 jogadores",0)
while true do
 if #Players:GetPlayers()<2 then
  setPhase("waiting","Aguardando pelo menos 2 jogadores",0); task.wait(1)
 else
  local valid=true
  for t=12,1,-1 do
   if #Players:GetPlayers()<2 then valid=false; break end
   setPhase("intermission","Próxima corrida",t); task.wait(1)
  end
  if valid then startRound() end
 end
end
