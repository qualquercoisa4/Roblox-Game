local Tactics=require(script.Parent.EnemyTactics)
local R=require(script.Parent.CryptRules)
local Difficulty=require(game:GetService("ReplicatedStorage"):WaitForChild("DifficultyRules"))
local Combat=require(game:GetService("ReplicatedStorage"):WaitForChild("CombatRules"))
local Creatures=require(script.Parent.Creatures)
local Buildings=require(script.Parent.Buildings)
local Dead=require(script.Parent.Necromancy)
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")

local V,F,C=Vector3.new,CFrame.new,Color3.fromRGB
local stone,dark,gold,ink=C(199,151,94),C(127,86,56),C(241,179,66),C(46,63,66)
local A={}
function A.new(site,parent,dirty)
 local instance={}
 local mode=Difficulty.normalize(workspace:GetAttribute("WildsDifficulty"))
 local rules=Difficulty.get(mode)
 local rank=rules.rank
 local addLimit=({2,4,5,6})[rank]
 local offset=V(site.x,site.y,site.z+64)
 local function atWorld(q) return q+offset end
 local function localAt(q) return q-offset end
 local alive=true
local world,lid,boss,awakening,emerging,returning
local arenaPlayers={}
local won=site.won==true
local hazards,states,adds={},{},{}
local tomb=V(-14,-36,-64)
local function part(name,at,size,color,solid,parent,class)
 local p=Instance.new(class or "Part"); p.Name=name;p.Anchored=true;p.Size=size;p.Position=atWorld(at);p.Color=color or stone
 p.Material=if color==ink or color==gold then Enum.Material.Metal else Enum.Material.Sandstone
 p.CanCollide=solid~=false;p.CanTouch=false;p.CanQuery=p.CanCollide;p.Parent=parent or world
 return p
end
local function light(p,range,color)
 local l=Instance.new("PointLight"); l.Color=color or C(255,189,104);l.Range=range;l.Brightness=1.8;l.Parent=p;return l
end
local function torch(anchor,normal)
 -- anchor is the wall face. Keep the bracket flush and place the torch
 -- center half its depth into the room from that face.
 local center=anchor+normal*.55
 local bracket=part("WallBracket",center,V(.45,.42,1.6),ink,false)
 bracket.CFrame=CFrame.lookAt(bracket.Position,bracket.Position+normal)
 local post=center+normal*.48
 local sconce=part("Sconce",post,V(.34,2,.34),dark,false)
 sconce.CFrame=CFrame.lookAt(sconce.Position,sconce.Position+normal)
 local fire=part("Ember",post+V(0,1,0),V(.62,.55,.62),gold,false)
 fire.Material=Enum.Material.Neon;light(fire,28)
 local f=Instance.new("Fire");f.Size=2.4;f.Heat=3;f.Parent=fire
end
local function spike(parent,x,y,z,w,h)
 for _,side in ipairs({-1,1}) do
  local p=part("Fang",V(x,y+h/2,z+side*w/4),V(w,h,w/2),ink,false,parent,"WedgePart")
  p.CFrame*=CFrame.Angles(0,if side==1 then math.pi else 0,0)
 end
end
local function build()
 world=Instance.new("Folder");world.Name=site.id;world.Parent=parent
 local top=site.entryY-site.y
 local plan=R.entrance(top)
 for _,b in ipairs(plan.parts) do
  part(b[1],V(b[2],b[3],b[4]-64),V(b[5],b[6],b[7]),if b[8]=="dark" then dark else stone)
 end
 part("SunSeal",V(236.6,top+11,-64),V(.5,3,3),gold,false).CFrame*=CFrame.Angles(math.pi/4,0,0)
 for _,t in ipairs(plan.torches) do torch(V(t[1],t[2],t[3]-64),V(0,0,t[4])) end
 for _,s in ipairs({-1,1}) do
  local z=-64+s*10
  part("Passage",V(120,-25,z+s),V(120,22,2),stone)
  part("PitWall",V(104,-51,z+s),V(52,30,2),dark)
  for x=68,176,12 do
   part("Recess",V(x,-25,z-s*.15),V(1.6,22,.5),dark)
   if x%24==8 then torch(V(x,-29,z-s*.32),V(0,0,-s)) end
  end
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
 part("TunnelHeader",V(180,-19,-64),V(2,10,24),dark)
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
 for x=79,129,4 do for z=-73,-55,4 do
  local free=not (x>=124 and z>=-58)
  for _,q in ipairs(R.columns) do if math.abs(x-q[1])<=2.5 and math.abs(z-q[2])<=2.5 then free=false end end
  if free then spike(world,x,-66,z,2.3,1.85) end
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
 part("Sarcophagus",tomb+V(0,.1,0),V(12,.2,6),ink,false)
 for _,s in ipairs({-1,1}) do
  part("TombSide",tomb+V(0,1.6,s*2.8),V(12,2.8,.4),ink,false)
  part("TombEnd",tomb+V(s*5.8,1.6,0),V(.4,2.8,5.2),ink,false)
 end
 lid=part("SunLid",tomb+V(0,3.325,0),V(12.4,.65,6.4),gold,false)
 light(lid,32); if won then lid.Position=atWorld(tomb+V(0,.36,7)) end
 for _,x in ipairs({-44,24,53}) do light(part("Skylight",V(x,-14,-64),V(5,.4,5),gold,false),45) end
end
local function hurt(p,h,n,origin,profile)
 if p:GetAttribute("WildsGameMode")~="free" then
  if profile then Combat.profileImpact(h,n,origin,profile) else Combat.raw(h,n) end
 end
end
local function burst(at)
 local p=part("ScarabLight",localAt(at),V(.3,.3,.3),gold,false)
 p.Transparency=1;local l=light(p,28);l.Brightness=6
 local dust=Instance.new("ParticleEmitter");dust.Texture="rbxasset://textures/particles/sparkles_main.dds";dust.Rate=0
 dust.Color=ColorSequence.new(gold,C(255,248,175));dust.Speed=NumberRange.new(5,15);dust.Lifetime=NumberRange.new(.5,1.5)
 dust.SpreadAngle=Vector2.new(80,80);dust.LightEmission=1;dust.Parent=p;dust:Emit(50)
 Tween:Create(l,TweenInfo.new(1.5),{Brightness=0}):Play();Debris:AddItem(p,2)
end
local function reward(contributors)
 if site.won then return end
 won=true; site.won=true
 local at=atWorld(tomb+V(11,.05,0))
 local relics={"cursed_necklace","thorn_crown","torn_grimoire"}
 local rewards={}
 for uid in pairs(contributors) do
  rewards[uid]=relics[math.random(#relics)]
 end
 Buildings.addGenerated(site.id..":reward",{kind="chest",layer="surface",mount="floor",angle=0,p={at.X,at.Y,at.Z},rewards=rewards,ruin=site.id})
 dirty(); Buildings.prepare(at,"surface"); burst(at)
end
local function sound(key,pos)
 local event=game.ReplicatedStorage:FindFirstChild("SurvivalEvent")
 if event then event:FireAllClients("sfx",key,pos) end
end
local function bury()
 for a in pairs(adds) do
  local e=Creatures.targets()[a]
  if not a.Parent or (e and e.deadAt) then adds[a]=nil;continue end
  a:SetAttribute("Burrowing",true)
  a:SetAttribute("Motion","burrow")
  Creatures.targets()[a]=nil
  local root=a.PrimaryPart
  root.CanQuery=false
  local sink=Tween:Create(root,TweenInfo.new(1.15,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{CFrame=root.CFrame-V(0,9,0)})
  sink.Completed:Once(function() adds[a]=nil;a:Destroy() end)
  sink:Play()
 end
end
local face=CFrame.lookAt(atWorld(tomb),atWorld(tomb+V(1,0,0)))
local function pose(root,t)
 root.CFrame=face*F(0,1.56+2.44*t,0)*CFrame.Angles(math.pi*.5*(1-t),0,0)
end
local function awaken()
 awakening=true
 local slide=Tween:Create(lid,TweenInfo.new(.85,Enum.EasingStyle.Quart),{Position=atWorld(tomb+V(0,3.325,7))})
 slide.Completed:Once(function()
  if alive then Tween:Create(lid,TweenInfo.new(.45),{Position=atWorld(tomb+V(0,.36,7))}):Play() end
 end)
 slide:Play()
 burst(atWorld(tomb+V(0,3,0)))
 local m=Instance.new("Model");m.Name="Múmia";m:SetAttribute("CreatureKind","mummy");m:SetAttribute("CreatureLayer","surface")
 local count=0
 for _,v in ipairs(arenaPlayers) do
  if v.p:GetAttribute("WildsGameMode")~="free" then count+=1 end
 end
 local hp=Difficulty.bossSnapshot(mode,500,12,count).maxHealth
 m:SetAttribute("Health",hp);m:SetAttribute("MaxHealth",hp)
 local root=part("CreatureRoot",tomb+V(0,3,0),V(4.2,8,3),ink,false,m)
 root.Transparency=1;m.PrimaryPart=root
 pose(root,0);m.Parent=workspace.WildsCreatures;emerging=m
 task.wait(.9)
 if not alive or not m.Parent then m:Destroy(); return end
 local start=os.clock()
 while alive and m.Parent and os.clock()-start<2.3 do
  local t=math.min(1,(os.clock()-start)/2.3);pose(root,t*t*(3-2*t));task.wait()
 end
 if not alive or not m.Parent then m:Destroy(); return end
 pose(root,1);root.CanQuery=true
 local e={kind="mummy",hp=hp,max=hp,root=root,layer="surface",feet=atWorld(tomb),crypt=true,dir=V(1,0,0),velocity=Vector3.zero,grounded=true,blocked=0,recoil=0,timer=0,attack=0,call=0}
 e.contributors={}
 e.wrapAt=os.clock()+3.5
 e.stomp=os.clock()+5
 e.call=os.clock()+2
 e.defeat=function()
  boss=nil;bury();burst(root.Position);reward(e.contributors)
 end
 Creatures.targets()[m]=e;boss=m;emerging=nil;awakening=false
end
local function retreat(m)
 local root=m.PrimaryPart
 m:SetAttribute("Summon",nil)
 m:SetAttribute("LinenAt",nil)
 returning=m;boss=nil;Creatures.targets()[m]=nil
 root.CanQuery=false
 m:SetAttribute("Returning",true)
 m:SetAttribute("Motion","idle")
 m:SetAttribute("Strike",nil);m:SetAttribute("Stomp",nil)
 m:SetAttribute("Roar",workspace:GetServerTimeNow())
 sound("kingRoar",root.Position)
 bury()
 task.wait(1.35)
 if not alive then return end
 local q=localAt(root.Position)
 m:SetAttribute("Motion","walk")
 for _,point in ipairs(R.homePath(q.X,q.Z+64)) do
  local dest=atWorld(V(point[1],-32,point[2]-64))
  local delta=dest-root.Position
  if delta.Magnitude<.01 then continue end
  local dir=delta*V(1,0,1)
  if dir.Magnitude>.01 then
   local pivot=Tween:Create(root,TweenInfo.new(.22),{CFrame=CFrame.lookAt(root.Position,root.Position+dir)})
   pivot:Play();pivot.Completed:Wait()
   if not alive then return end
  end
  local step=Tween:Create(root,TweenInfo.new(delta.Magnitude/10,Enum.EasingStyle.Linear),{CFrame=root.CFrame+delta})
  step:Play();step.Completed:Wait()
  if not alive then return end
 end
 m:SetAttribute("Motion","idle")
 local turn=Tween:Create(root,TweenInfo.new(.4),{CFrame=face*F(0,4,0)})
 turn:Play();turn.Completed:Wait()
 if not alive then return end
 local start=os.clock()
 while alive do
  local t=math.min(1,(os.clock()-start)/1.6)
  pose(root,1-t*t*(3-2*t))
  if t>=1 then break end
  task.wait()
 end
 if not alive then return end
 m:SetAttribute("Health",m:GetAttribute("MaxHealth"))
 local raise=Tween:Create(lid,TweenInfo.new(.45),{Position=atWorld(tomb+V(0,3.325,7))})
 raise:Play();raise.Completed:Wait()
 if not alive then return end
 local close=Tween:Create(lid,TweenInfo.new(1,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{Position=atWorld(tomb+V(0,3.325,0))})
 close:Play();close.Completed:Wait()
 if not alive then return end
 sound("stoneHit",lid.Position)
 m:Destroy();returning=nil
end
local function chamber(v)
 local q=localAt(v); return q.Y< -15 and q.Y> -40 and math.abs(q.X)<60 and math.abs(q.Z+64)<60
end
local function rockfall(m,center)
 local hit={}
 local q=localAt(center)
 local count=({4,7,8,10})[rank]
 for i=1,count do
  local angle=(i+math.random())*2*math.pi/(count-1)
  local radius=if i==1 then math.random()*2 else math.random(5,12)
  local at=V(math.clamp(q.X+radius*math.cos(angle),-56,56),-35.9,math.clamp(q.Z+radius*math.sin(angle),-117,-11))
  local mark=part("RockWarning",at,V(.12,8,8),C(255,85,30),false)
  mark.Shape=Enum.PartType.Cylinder
  mark.CFrame*=CFrame.Angles(0,0,math.pi/2)
  mark.Material=Enum.Material.Neon
  mark.Transparency=.45
  task.delay(.8,function()
   if not alive or boss~=m then mark:Destroy();return end
   local rock=part("FallingStone",at+V(0,22,0),V(4,4,4),dark,false)
   rock.Orientation=V(25,angle*57,35)
   Tween:Create(rock,TweenInfo.new(.45,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=atWorld(at)}):Play()
   task.wait(.45)
   mark:Destroy();rock:Destroy()
   if not alive or boss~=m then return end
   for _,p in ipairs(Players:GetPlayers()) do
    local c=p.Character
    local r=c and c:FindFirstChild("HumanoidRootPart")
    local h=c and c:FindFirstChildOfClass("Humanoid")
    if not hit[p] and r and h and p:GetAttribute("WildsLayer")=="surface" and chamber(r.Position) and ((r.Position-atWorld(at))*V(1,0,1)).Magnitude<=4 then
     hit[p]=true
     hurt(p,h,Combat.enemyDamage(18*rules.bossDamage),atWorld(at),"rockfall")
    end
   end
  end)
 end
end
local function fight(dt,now,targets,playerTarget)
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
 if e.wrap then
  local w=e.wrap
  if now>=w.due then
   e.wrap=nil
   e.recover=now+(if e.enraged then .58 else .88)
   local v=w.target
   if v.p.Character==v.char and v.root.Parent and v.hum.Health>0 and chamber(v.root.Position)
    and v.p:GetAttribute("WildsLayer")=="surface" and v.p:GetAttribute("WildsSpawnReady")
    and not v.p:GetAttribute("WildsTransition") and v.p:GetAttribute("WildsGameMode")~="free"
    and now>=(v.p:GetAttribute("WildsMobHitUntil") or 0) and Tactics.caught(w.start,w.tip,v.root.Position) then
    local q=RaycastParams.new(); q.RespectCanCollide=true; q.FilterDescendantsInstances={m,v.char}
    local pull=root.Position-v.root.Position
    if not workspace:Raycast(w.start,v.root.Position-w.start,q) and not workspace:Raycast(root.Position,-pull,q) then
     v.p:SetAttribute("WildsMobHitUntil",now+.8)
     Combat.damageImpact(v.hum,Combat.enemyDamage(7*rules.bossDamage),root.Position,19,4,pull,e)
    end
   end
  end
  return
 end
 if e.swing then
  if now>=e.swing then
   local v=e.target;e.swing=nil
   local ray=RaycastParams.new();ray.RespectCanCollide=true;ray.FilterType=Enum.RaycastFilterType.Include;ray.FilterDescendantsInstances={world}
   if v.root.Parent and (v.root.Position-root.Position).Magnitude<7.5 and not workspace:Raycast(root.Position,v.root.Position-root.Position,ray) then
    hurt(v.p,v.hum,Combat.enemyDamage(12*rules.bossDamage),root.Position,"mummy")
   end
  end
  return
 end
 if now<(e.recover or 0) then return end
 if not e.enraged and e.hp<=e.max*.5 and not e.landing and not e.summon then
  e.enraged=true
  m:SetAttribute("Roar",workspace:GetServerTimeNow())
  m:SetAttribute("Motion","idle")
  sound("kingRoar",root.Position)
  e.recover=now+1.35;e.stomp=e.recover
  return
 end
 if e.landing then
  if now>=e.landing then
   e.landing=nil;e.recover=now+.9
   sound("stoneHit",root.Position);burst(e.feet)
   rockfall(m,playerTarget.root.Position)
  end
  return
 end
 if not e.summon and now>=e.stomp then
  e.stomp=now+(if e.hp<=e.max*.5 then 7 else 10)
  e.landing=now+.8
  m:SetAttribute("Motion","idle")
  m:SetAttribute("Stomp",workspace:GetServerTimeNow())
  return
 end
 if now>=e.call or e.summon then
  local n=0
  for a in pairs(adds) do if a.Parent and not a:GetAttribute("Burrowing") then n+=1 else adds[a]=nil end end
  if not e.summon then
   e.call=now+12
   if n>=addLimit then return end
   e.summon=now+.75
   m:SetAttribute("Motion","idle")
   m:SetAttribute("Summon",workspace:GetServerTimeNow())
   return
  end
  if now<e.summon then return end
  e.summon=nil;e.recover=now+.7
  for _,side in ipairs({-1,1}) do
   if n>=addLimit then break end
   local q=playerTarget.root.Position+V(flat.Z,0,-flat.X)*side*8
   q=localAt(q); q=V(math.clamp(q.X,-52,52),-36,math.clamp(q.Z,-116,-12))
   local free=true
   for _,x in ipairs({-39,1,41}) do if math.abs(q.X-x)<5 and math.abs(math.abs(q.Z+64)-35)<5 then free=false end end
   if not free then continue end
   local pos=atWorld(q); local a=Creatures.cryptSkeleton(pos,playerTarget.root.Position,function() return arenaPlayers end)
   if a then adds[a]=true;n+=1;burst(pos) end
  end
  return
 end
 -- The cloth is aimed once, leaving a sidestep window even during phase two.
 if rank>=3 and now>=e.wrapAt and victim==playerTarget and dist>=10 then
  local tip=Tactics.linen(rank,root.Position,victim.root.Position,victim.root.AssemblyLinearVelocity)
  if tip then
   local facing=CFrame.lookAt(root.Position,V(tip.X,root.Position.Y,tip.Z))
   local start=(facing*F(1.94,1.69,-3.3)).Position
   local q=RaycastParams.new(); q.RespectCanCollide=true; q.FilterDescendantsInstances={m,victim.char}
   if not workspace:Raycast(start,tip-start,q) and not workspace:Raycast(root.Position,start-root.Position,q) then
    e.wrapAt=now+(if e.enraged then 6 else 9)
    e.wrap={target=victim,start=start,tip=tip,due=now+.9}
    root.CFrame=facing
    m:SetAttribute("Motion","idle")
    m:SetAttribute("LinenTip",tip)
    m:SetAttribute("LinenAt",workspace:GetServerTimeNow())
    return
   end
   e.wrapAt=now+.4
  end
 end
 if dist>5.5 then
  Creatures.moveAlly(e,dt,victim.root.Position,if e.hp<=e.max*.5 then 13 else 10,targets,now);m:SetAttribute("Motion","walk")
 else
  root.CFrame=CFrame.lookAt(root.Position,root.Position+flat);m:SetAttribute("Motion","idle")
  if now>=e.attack then
   e.attack=now+1.55;e.swing=now+.48;e.target=victim;m:SetAttribute("Strike",workspace:GetServerTimeNow())
  end
 end
end
local function start()
 local leaving=Players.PlayerRemoving:Connect(function(p) states[p]=nil end)
 local elapsed=0
 local connection=Run.Heartbeat:Connect(function(dt)
  elapsed+=dt;if elapsed<.05 then return end
  dt=math.min(elapsed,.12);elapsed=0
  local now=os.clock();local targets={}
  for i,row in ipairs(hazards) do
   local h=R.height(now,i)
   if row.h~=h then row.m:PivotTo(row.cf+V(0,h,0));row.h=h end
  end
  for _,p in ipairs(Players:GetPlayers()) do
   local c=p.Character;local r=c and c:FindFirstChild("HumanoidRootPart");local hum=c and c:FindFirstChildOfClass("Humanoid")
   if not r or not hum or hum.Health<=0 or not p:GetAttribute("WildsSpawnReady") or p:GetAttribute("WildsLayer")~="surface" then continue end
   local s=states[p];if not s or s.c~=c then s={c=c};states[p]=s end
   local v=localAt(r.Position)
   if math.abs(v.Z+64)>70 or v.X< -66 or v.X>250 or v.Y>5 or v.Y< -75 then states[p]=nil;continue end
   if chamber(r.Position) then
    if not won then p:SetAttribute("BossCombat",workspace:GetServerTimeNow()+.6) end
    table.insert(targets,{p=p,root=r,hum=hum,char=c,layer="surface"})
   end
   local feet=v.Y-hum.HipHeight-r.Size.Y/2-(if hum.RigType==Enum.HumanoidRigType.R6 then 2 else 0)
   for i,x in ipairs(R.rows) do
    local touching=math.abs(v.Z+64)<10 and feet>=-38 and feet< -36+hazards[i].h and hazards[i].h>.2 and math.abs(v.X-x)<1.8
    if touching and not s[i] then hurt(p,hum,22) end
    s[i]=touching
   end
   local on=v.X>78 and v.X<130 and math.abs(v.Z+64)<10 and feet< -64.4 and feet> -68 and not (v.X>=124 and v.Z>=-58)
   local n=R.steps(s,v.X,v.Z,on)
   if n==40 then n=if s.falling then 24 else 1 end
   if on or feet< -65 then s.falling=false elseif feet> -62 then s.falling=true end
   if n>0 then hurt(p,hum,n) end
  end
  arenaPlayers=targets
  if #targets>0 and not won and not boss and not returning and not awakening then
   awakening=true; task.spawn(awaken)
  end
  if boss and not boss.Parent then
   Creatures.targets()[boss]=nil;boss=nil;bury();lid.Position=atWorld(tomb+V(0,3.325,0))
  elseif boss and #targets==0 then
   task.spawn(retreat,boss)
  elseif boss then
   local playerTarget=targets[1]
   local nearest=math.huge
   for _,v in ipairs(targets) do
    local d=(v.root.Position-boss.PrimaryPart.Position).Magnitude
    if d<nearest then nearest=d;playerTarget=v end
   end
   local combatants=table.clone(targets)
   for _,a in ipairs(Dead.targets()) do if chamber(a.root.Position) then table.insert(combatants,a) end end
   fight(dt,now,combatants,playerTarget)
  end
 end)
 function instance:destroy()
  alive=false
  connection:Disconnect();leaving:Disconnect()
  if boss then Creatures.targets()[boss]=nil;boss:Destroy() end
  if returning then returning:Destroy() end
  if emerging then emerging:Destroy() end
  for a in pairs(adds) do Creatures.targets()[a]=nil;a:Destroy() end
  world:Destroy()
 end
end
build();start()
return instance
end


-- Runs after each reserved surface chunk is generated, including reloads.
local plans=setmetatable({},{__mode="k"})
function A.carve(site,cx,cz)
 local plan=plans[site]
 if not plan then plan=R.entrance(site.entryY-site.y); plans[site]=plan end
 local ranges={}
 for _,b in ipairs(plan.cuts) do
  local a,c,d,e,f,g=R.cutCells(b,site.x,site.y,site.z,cx,cz)
  if a then table.insert(ranges,{a,c,d,e,f,g}) end
 end
 if #ranges==0 then return end
 local region=Region3.new(V(cx*64,-24,cz*64),V((cx+1)*64,112,(cz+1)*64))
 local terrain=workspace.Terrain
 local mats,occ=terrain:ReadVoxels(region,4)
 for _,q in ipairs(ranges) do
  for x=q[1],q[2] do for y=q[3],q[4] do for z=q[5],q[6] do
   mats[x][y][z]=Enum.Material.Air; occ[x][y][z]=0
  end end end
 end
 terrain:WriteVoxels(region,4,mats,occ)
end
function A.entranceContains(site,pos)
 return R.entranceContains(pos.X-site.x,pos.Y-site.y,pos.Z-site.z,site.entryY-site.y)
end
local function relicPart(name,pos,size,color,solid,parent)
 local p=Instance.new("Part");p.Name=name;p.Size=size;p.Position=pos;p.Color=color;p.Anchored=true;p.CanCollide=false;p.CanQuery=false;p.CanTouch=false;p.Parent=parent;return p
end
function A.relics(folder)
 local states={}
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
 local hand=Instance.new("Model");hand.Name="CursedHand";hand.Parent=folder
 local bone=C(241,221,174)
 relicPart("Palm",V(0,0,0),V(1.8,1.4,.6),bone,false,hand)
 for j=-2,2 do
  local h=1.6-.16*math.abs(j)
  relicPart("Phalanx",V(j*.4,.6+h/2,0),V(.29,h,.35),bone,false,hand)
  relicPart("Knuckle",V(j*.4,.6+h,-.25),V(.3,.38,.8),bone,false,hand)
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
 Players.PlayerRemoving:Connect(function(p) states[p]=nil end)
 task.spawn(function()
  while folder.Parent do
   local now=os.clock()
   for _,p in ipairs(Players:GetPlayers()) do
    local c=p.Character;local r=c and c:FindFirstChild("HumanoidRootPart");local h=c and c:FindFirstChildOfClass("Humanoid")
    if r and h and h.Health>0 and p:GetAttribute("WildsSpawnReady") and not p:GetAttribute("WildsTransition") and c:GetAttribute("CursedNecklace") then
     local state=states[p] or {};states[p]=state;curse(p,r,now,state)
    end
   end
   task.wait(.3)
  end
 end)
end
return A
