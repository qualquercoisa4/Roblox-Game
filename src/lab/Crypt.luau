local R=require(script.Parent.CryptRules)
local Creatures=require(script.Parent.Creatures)
local Buildings=require(script.Parent.Buildings)
local Dead=require(script.Parent.Necromancy)
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local Shapes=require(game.ReplicatedStorage.BuildModels)
local V,F,C=Vector3.new,CFrame.new,Color3.fromRGB
local stone,dark,gold,ink=C(199,151,94),C(127,86,56),C(241,179,66),C(46,63,66)
local A={}
local world,coffin,lid,boss,won,awakening
local hazards,states,adds={},{},{}
local tomb=V(-14,-36,-64)
local function part(name,at,size,color,solid,parent,class)
 local p=Instance.new(class or "Part"); p.Name=name;p.Anchored=true;p.Size=size;p.Position=at;p.Color=color or stone
 p.Material=if color==ink or color==gold then Enum.Material.Metal else Enum.Material.Sandstone
 p.CanCollide=solid~=false;p.CanTouch=false;p.CanQuery=p.CanCollide;p.Parent=parent or world
 return p
end
local function light(p,range,color)
 local l=Instance.new("PointLight"); l.Color=color or C(255,189,104);l.Range=range;l.Brightness=1.8;l.Parent=p;return l
end
local function torch(anchor,normal)
 local center=anchor+normal*.55
 part("WallBracket",center,V(.45, .42,1.6),ink,false)
 part("Sconce",center+normal*.58,V(.34,2,.34),dark,false)
 local fire=part("Ember",center+normal*.58+V(0,1,0),V(.62,.55,.62),gold,false)
 fire.Material=Enum.Material.Neon;light(fire,28)
 local f=Instance.new("Fire");f.Size=2.4;f.Heat=3;f.Parent=fire
end
local function spike(parent,x,y,z,w,h)
 for _,side in ipairs({-1,1}) do
  local p=part("Fang",V(x,y+h/2,z+side*w/4),V(w,h,w/2),ink,false,parent,"WedgePart")
  p.CFrame*=CFrame.Angles(0,if side==1 then math.pi else 0,0)
 end
end
function A.build(parent,ruinY)
 world=Instance.new("Folder");world.Name="LostCatacomb";world.Parent=parent
 for _,x in ipairs({49,81}) do torch(V(x,ruinY+6,-89.3),V(0,0,1)) end
 -- Cut a voxel-aligned shaft. Stone cheeks and a landing overlap the cut edges.
 workspace.Terrain:FillBlock(F(208,-4,-64),V(56,24,24),Enum.Material.Air)
 for i=1,36 do
  part("Descent",V(236-(i-.5)*1.56,-i,-64),V(1.57,2,20),stone)
 end
 part("Threshold",V(239,-1,-64),V(6,2,24),dark)
 part("Headwall",V(237,-19,-64),V(2,36,24),stone)
 for _,s in ipairs({-1,1}) do
  local z=-64+s*10
  part("StairCheek",V(208,-17,z+s*2),V(60,38,4),dark)
  part("GatePier",V(234,5,z),V(4,10,4),stone)
  part("GateCap",V(234,10,z),V(5,1,5),dark)
  part("Passage",V(120,-25,z+s),V(120,22,2),stone)
  part("PitWall",V(104,-51,z+s),V(52,30,2),dark)
  for x=68,176,12 do
   part("Recess",V(x,-25,z-s*.15),V(1.6,22,.5),dark)
   if x%24==8 then torch(V(x,-29,z-s*.32),V(0,0,-s)) end
  end
  torch(V(202,-12,z),V(0,0,-s))
  part("ChamberLong",V(0,-24,-64+s*61),V(124,24,2),stone)
  part("DoorJamb",V(61,-24,-64+s*35),V(2,24,50),stone)
  for x=-50,50,20 do
   local p=V(x,-24,-64+s*57)
   part("Pilaster",p,V(5,24,6),dark)
   for _,y in ipairs({-35,-15}) do part("GildedBand",V(x,y,p.Z),V(6,1,7),gold) end
   torch(V(x,-29,-64+s*54),V(0,0,-s))
  end
  for _,x in ipairs({-39,1,41}) do
   local pos=V(x,-24,-64+s*35)
   part("SunColumn",pos,V(6,24,6),dark,true)
   for _,y in ipairs({-35,-15}) do part("Capital",V(x,y,pos.Z),V(8,2,8),stone,false) end
   torch(V(x,-29,pos.Z-s*3),V(0,0,-s))
  end
 end
 part("GateLintel",V(234,11,-64),V(5,2,25),stone)
 part("SunSeal",V(236.6,11,-64),V(.5,3,3),gold,false).CFrame*=CFrame.Angles(math.pi/4,0,0)
 part("Roof",V(120,-13,-64),V(120,2,24),dark)
 part("PassageFloor",V(155,-37,-64),V(50,2,20),stone)
 part("ExitFloor",V(69,-37,-64),V(18,2,20),stone)
 part("PitBed",V(104,-67,-64),V(52,2,20),dark)
 for _,x in ipairs({77,131}) do part("DropWall",V(x,-51,-64),V(2,30,20),dark) end
 for _,q in ipairs(R.columns) do
  part("Pillar",V(q[1],-51.5,q[2]),V(5,29,5),dark)
  part("JumpCap",V(q[1],-36.5,q[2]),V(6,1,6),stone)
 end
 part("Recovery",V(129,-51,-56),V(2,32,2),ink,true,world,"TrussPart")
 part("SafeFooting",V(127,-65.8,-56),V(6,.4,4),stone)
 for x=79,129,2 do for z=-73,-55,2 do
  local free=not (x>=124 and z>=-58)
  for _,q in ipairs(R.columns) do if math.abs(x-q[1])<=2.5 and math.abs(z-q[2])<=2.5 then free=false end end
  if free then spike(world,x,-66,z,1.65,1.65) end
 end end
 for i,x in ipairs(R.rows) do
  local m=Instance.new("Model");m.Name="SpikeRow";m.Parent=world
  part("Slot",V(x,-36,-64),V(2,.08,20),ink,false)
  for z=-73,-55,2 do spike(m,x,-39.5,z,1.95,3.5) end
  hazards[i]={m=m,cf=m:GetPivot()}
 end
 part("ChamberFloor",V(0,-37,-64),V(120,2,120),stone)
 part("ChamberCeiling",V(0,-11,-64),V(124,2,124),dark)
 part("WestWall",V(-61,-24,-64),V(2,24,120),stone)
 part("Lintel",V(61,-13,-64),V(2,2,20),dark)
 for _,s in ipairs({-1,1}) do
  part("Inlay",V(0,-35.95,-64+s*9),V(120,.12,1),ink,false)
  part("GoldInlay",V(0,-35.94,-64+s*8),V(120,.12,.4),gold,false)
 end
 coffin=part("Sarcophagus",tomb+V(0,1,0),V(12,2,6),ink,false)
 lid=part("SunLid",tomb+V(0,2.3,0),V(12.4,.65,6.4),gold,false)
 light(lid,32)
 for _,x in ipairs({-44,24,53}) do light(part("Skylight",V(x,-14,-64),V(5,.4,5),gold,false),45) end
end
local function hurt(p,h,n)
 if p:GetAttribute("WildsGameMode")~="free" then h:TakeDamage(n) end
end
local function burst(at)
 local p=part("ScarabLight",at,V(.3,.3,.3),gold,false)
 p.Transparency=1;local l=light(p,28);l.Brightness=6
 local dust=Instance.new("ParticleEmitter");dust.Texture="rbxasset://textures/particles/sparkles_main.dds";dust.Rate=0
 dust.Color=ColorSequence.new(gold,C(255,248,175));dust.Speed=NumberRange.new(5,15);dust.Lifetime=NumberRange.new(.5,1.5)
 dust.SpreadAngle=Vector2.new(80,80);dust.LightEmission=1;dust.Parent=p;dust:Emit(50)
 Tween:Create(l,TweenInfo.new(1.5),{Brightness=0}):Play();Debris:AddItem(p,2)
end
local function reward()
 won=true
 local at=V(-14,-35.95,-50)
 local ghost=Shapes.make("chest")
 for _,p in ipairs(ghost:GetDescendants()) do if p:IsA("BasePart") then p.Anchored=true;p.CanCollide=false;p.CanQuery=false end end
 ghost:PivotTo(F(at-V(0,5,0)));ghost.Parent=world
 burst(at)
 local start=os.clock()
 while os.clock()-start<1.6 do
  ghost:PivotTo(F(at-V(0,5*(1-(os.clock()-start)/1.6)^3,0)));task.wait()
 end
 ghost:Destroy();burst(at+V(0,2,0))
 local slots=table.create(27,false)
 for i,id in ipairs({"cursed_necklace","thorn_crown","torn_grimoire"}) do slots[i]={id=id,n=1} end
 Buildings.addGenerated("lab_crypt_reward",{kind="chest",layer="surface",mount="floor",angle=0,p={at.X,at.Y,at.Z},slots=slots})
 Buildings.prepare(at,"surface")
end
local function awaken()
 awakening=true
 Tween:Create(lid,TweenInfo.new(1.1,Enum.EasingStyle.Quart),{Position=tomb+V(0,1,7)}):Play()
 burst(tomb+V(0,3,0))
 local m=Instance.new("Model");m.Name="Múmia";m:SetAttribute("CreatureKind","mummy");m:SetAttribute("CreatureLayer","surface")
 m:SetAttribute("Health",210);m:SetAttribute("MaxHealth",210)
 local root=part("CreatureRoot",tomb+V(0,3,0),V(4.2,8,3),ink,false,m)
 root.Transparency=1;m.PrimaryPart=root
 local face=CFrame.lookAt(tomb,tomb+V(1,0,0))
 local function pose(t)
  root.CFrame=face*F(0,2+2*t,0)*CFrame.Angles(math.pi*.5*(1-t),0,0)
 end
 pose(0);m.Parent=workspace.WildsCreatures
 task.wait(.9)
 local start=os.clock()
 while os.clock()-start<2.3 do
  local t=math.min(1,(os.clock()-start)/2.3);pose(t*t*(3-2*t));task.wait()
 end
 pose(1);root.CanQuery=true
 local e={kind="mummy",hp=210,root=root,layer="surface",feet=tomb,dir=V(1,0,0),velocity=Vector3.zero,grounded=true,blocked=0,recoil=0,timer=0,attack=0,call=0}
 e.defeat=function()
  boss=nil;won=true;burst(root.Position);task.spawn(reward)
 end
 Creatures.targets()[m]=e;boss=m;awakening=false
end
local function chamber(v)
 return v.Y< -15 and v.Y> -40 and math.abs(v.X)<60 and math.abs(v.Z+64)<60
end
local function fight(dt,now,targets)
 local e=Creatures.targets()[boss]
 if not e then return end
 local m=boss;local root=e.root
 local victim,dist=nil,math.huge
 for _,v in ipairs(targets) do
  local d=(v.root.Position-root.Position).Magnitude
  if d<dist and chamber(v.root.Position) and v.hum.Health>0 then victim=v;dist=d end
 end
 if not victim then m:SetAttribute("Motion","idle");return end
 local dir=(victim.root.Position-root.Position)*V(1,0,1)
 local flat=if dir.Magnitude>.01 then dir.Unit else e.dir
 if e.swing then
  if now>=e.swing then
   local v=e.target;e.swing=nil
   local ray=RaycastParams.new();ray.RespectCanCollide=true;ray.FilterType=Enum.RaycastFilterType.Include;ray.FilterDescendantsInstances={world}
   if v.root.Parent and (v.root.Position-root.Position).Magnitude<7.5 and not workspace:Raycast(root.Position,v.root.Position-root.Position,ray) then
    hurt(v.p,v.hum,12*(1-(v.char:GetAttribute("WildsDefense") or 0)))
   end
  end
  return
 end
 if dist>26 and now>=e.call then
  e.call=now+8
  local n=0
  for a in pairs(adds) do if a.Parent and Creatures.targets()[a] then n+=1 else adds[a]=nil end end
  for _,side in ipairs({-1,1}) do
   if n>=4 then break end
   local q=e.feet+flat*6+V(flat.Z,0,-flat.X)*side*5
   q=V(math.clamp(q.X,-52,52),-36,math.clamp(q.Z,-116,-12))
   local free=true
   for _,x in ipairs({-39,1,41}) do if math.abs(q.X-x)<5 and math.abs(math.abs(q.Z+64)-35)<5 then free=false end end
   if not free then continue end
   local a=Creatures.cryptSkeleton(q,victim.root.Position)
   adds[a]=true;n+=1;burst(q)
  end
 end
 if dist>5.5 then
  Creatures.moveAlly(e,dt,victim.root.Position,10,targets,now);m:SetAttribute("Motion","walk")
 else
  root.CFrame=CFrame.lookAt(root.Position,root.Position+flat);m:SetAttribute("Motion","idle")
  if now>=e.attack then
   e.attack=now+1.55;e.swing=now+.48;e.target=victim;m:SetAttribute("Strike",workspace:GetServerTimeNow())
  end
 end
end
local function curse(p,r,now,s)
 if now<(s.nextCurse or 0) then return end
 s.nextCurse=now+2+math.random()*3
 local choices={}
 for m,e in pairs(Creatures.targets()) do
  if e.hp>0 and e.kind~="hare" and e.kind~="penguin" and (r.Position-e.root.Position).Magnitude<30 then
   local ray=RaycastParams.new();ray.RespectCanCollide=true;ray.FilterDescendantsInstances={p.Character,workspace.WildsCreatures}
   if not workspace:Raycast(r.Position,e.root.Position-r.Position,ray) then table.insert(choices,m) end
  end
 end
 if #choices==0 then return end
 local m=choices[math.random(#choices)];local e=Creatures.targets()[m]
 local hand=Instance.new("Model");hand.Name="CursedHand";hand.Parent=world
 local bone=C(241,221,174)
 part("Palm",V(0,0,0),V(1.8,1.4,.6),bone,false,hand)
 for j=-2,2 do
  local h=1.6-.16*math.abs(j)
  part("Phalanx",V(j*.4,.6+h/2,0),V(.29,h,.35),bone,false,hand)
  part("Knuckle",V(j*.4,.6+h,-.25),V(.3,.38,.8),bone,false,hand)
 end
 hand.WorldPivot=F();local start=os.clock()
 local origin=e.root.Position+V(3,-3,0);hand:PivotTo(F(origin))
 task.spawn(function()
  while os.clock()-start<.42 and m.Parent do
   local t=(os.clock()-start)/.42
   hand:PivotTo(F(origin:Lerp(e.root.Position,t)+V(0,3*math.sin(t*math.pi),0))*CFrame.Angles(0,0,t*1.5));task.wait()
  end
  hand:Destroy()
  if m.Parent and p.Character==r.Parent and r.Parent and r.Parent:GetAttribute("CursedNecklace") then Creatures.hit(m,8,origin,p,"cursed_necklace") end
 end)
end
function A.start()
 Players.PlayerRemoving:Connect(function(p) states[p]=nil end)
 local elapsed=0
 Run.Heartbeat:Connect(function(dt)
  elapsed+=dt;if elapsed<.05 then return end
  dt=math.min(elapsed,.12);elapsed=0
  local now=os.clock();local targets={}
  for i,row in ipairs(hazards) do
   local h=R.height(now,i)
   if row.h~=h then row.m:PivotTo(row.cf+V(0,h,0));row.h=h end
  end
  for _,p in ipairs(Players:GetPlayers()) do
   local c=p.Character;local r=c and c:FindFirstChild("HumanoidRootPart");local hum=c and c:FindFirstChildOfClass("Humanoid")
   if not r or not hum or hum.Health<=0 then continue end
   local s=states[p];if not s or s.c~=c then s={c=c};states[p]=s end
   local v=r.Position
   if c:GetAttribute("CursedNecklace") then curse(p,r,now,s) end
   if chamber(v) then
    if not won and not boss and not awakening then awakening=true;task.spawn(awaken) end
    table.insert(targets,{p=p,root=r,hum=hum,char=c})
   end
   local feet=v.Y-hum.HipHeight-r.Size.Y/2-(if hum.RigType==Enum.HumanoidRigType.R6 then 2 else 0)
   for i,x in ipairs(R.rows) do
    local touching=math.abs(v.Z+64)<10 and feet>=-38 and feet< -36+hazards[i].h and hazards[i].h>.2 and math.abs(v.X-x)<1.8
    if touching and not s[i] then hurt(p,hum,30) end
    s[i]=touching
   end
   local on=v.X>78 and v.X<130 and math.abs(v.Z+64)<10 and feet< -64.4 and feet> -68 and not (v.X>=124 and v.Z>=-58)
   local n=R.steps(s,v.X,v.Z,on)
   if n==40 and not s.falling then n=1 end
   if on or feet< -65 then s.falling=false elseif feet> -62 then s.falling=true end
   if n>0 then hurt(p,hum,n) end
  end
  if boss then
   if not boss.Parent then boss=nil;lid.Position=tomb+V(0,2.3,0)
   else
    if #targets>0 then for _,a in ipairs(Dead.targets()) do table.insert(targets,a) end end
    fight(dt,now,targets)
   end
  end
 end)
end
return A
