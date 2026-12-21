-- Server-owned lab summons. Allies are never in the hostile creature registry.
local RS=game:GetService("ReplicatedStorage")
local Items=require(RS.Items)
local Creatures=require(script.Parent.Creatures)
local N={}
local cfg=Items.Necromancy
local V=Vector3.new
local states,bolts={},{}
local equipped,notice,report,effect,beeTargets,beeHit
function N.setBeeHooks(targets,hit) beeTargets,beeHit=targets,hit end
local sizes={skeleton=V(3.2,6.2,2.5),frozen_skeleton=V(3.2,6.2,2.5),slime=V(3.08,2.68,3.08),cave_slime=V(1.9,1.65,1.9),abyss_slime=V(12,8.6,12),boar=V(2.9,4.2,4.9),carnivore=V(5.2,4.8,5.2),bee=V(2.5,2.5,2.5)}
local function flat(v) return V(v.X,0,v.Z) end
local function unit(v) return if v.Magnitude>.01 then v.Unit else V(0,0,-1) end
local function alive(p)
 local c=p.Character; local h=c and c:FindFirstChildOfClass("Humanoid"); local r=c and c:FindFirstChild("HumanoidRootPart")
 if p.Parent and h and h.Health>0 and r and not p:GetAttribute("WildsTransition") and p:GetAttribute("WildsSpawnReady")==true then return c,r end
end
local function get(p)
 if equipped(p) then return alive(p) end
end
local function floor(at)
 if at.Y< -24 and at.Y> -155 then
  local crypts=workspace:FindFirstChild("WildsCatacombs")
  if crypts then
   local q=RaycastParams.new();q.FilterType=Enum.RaycastFilterType.Include;q.FilterDescendantsInstances={crypts};q.RespectCanCollide=true
   local hit=workspace:Raycast(at+V(0,2,0),V(0,-50,0),q);if hit then return hit.Position end
  end
 end
 local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Include; q.FilterDescendantsInstances={workspace.Terrain}; q.IgnoreWater=true
 local hit=workspace:Raycast(at+V(0,20,0),V(0,-60,0),q)
 return hit and hit.Position or at-V(0,3,0)
end
local function clear(from,to)
 local excluded={workspace:FindFirstChild("WildsCreatures")}; for _,p in ipairs(game:GetService("Players"):GetPlayers()) do if p.Character then table.insert(excluded,p.Character) end end
 local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances=excluded; q.RespectCanCollide=true; q.IgnoreWater=true
 return (to-from).Magnitude<.01 or not workspace:Raycast(from,to-from,q)
end
local function dismiss(a,death)
 if not a then return end
 if a.model.Parent then
  if death then
   a.model:SetAttribute("Motion","death"); a.model:SetAttribute("Health",0)
   effect("soulDeath",a.root.Position,a.spectral)
   task.delay(.65,function() if a.model.Parent then a.model:Destroy() end end)
  else a.model:Destroy() end
 end
end
local function kill(a,amount)
 if a.hp<=0 or not a.model.Parent or amount<=0 then return end
 a.hp=math.max(0,a.hp-amount); a.model:SetAttribute("Health",a.hp); a.model:SetAttribute("HitAt",workspace:GetServerTimeNow())
end
local function radius(a) return math.max(a.root.Size.X,a.root.Size.Z)*.5 end
local function formation(r,slot,space)
 local side=if slot==1 then 1 elseif slot==2 then -1 else 0
 if slot>=4 then return r.Position+r.CFrame.RightVector*(if slot==4 then space else -space)+r.CFrame.LookVector*3 end
 return r.Position+r.CFrame.RightVector*(side*space)-r.CFrame.LookVector*(if slot==3 then space+2 else 2)
end
local function spawnPoint(p,r,slot,newRadius)
 local s=states[p]
 for _,dist in ipairs({4,7,10,13,16}) do
  local candidate=floor(formation(r,slot,dist+math.max(0,newRadius-1.2)))
  local free=clear(r.Position,candidate+V(0,2,0))
  if s then for _,other in pairs({s.skeleton,s.soul,s.extra,s.guard,s.second}) do
   if other.hp>0 and other.root.Parent and (flat(candidate-other.feet)).Magnitude<newRadius+radius(other)+.6 then free=false; break end
  end end
  if free then return candidate end
 end
 return floor(formation(r,slot,18+newRadius))
end
local function create(p,kind,spectral,r,savedHP,slot)
 local scale=if spectral then cfg.SoulScale else cfg.SkeletonScale
 local hp,damage=Items.soulStats(kind)
 if not spectral then hp,damage=cfg.SkeletonHP,cfg.SkeletonDamage end
 local max=hp; hp=math.clamp(savedHP or hp,1,max)
 local m=Instance.new("Model"); m.Name=if spectral then "CapturedSoul" else "UndeadCompanion"; m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
 local root=Instance.new("Part"); root.Name="CreatureRoot"; root.Size=sizes[kind]*scale; root.Transparency=1; root.Anchored=true; root.CanCollide=false; root.CanTouch=false; root.CanQuery=false; root.Parent=m
 slot=slot or (if spectral then 2 else 1)
 local at=spawnPoint(p,r,slot,math.max(root.Size.X,root.Size.Z)*.5); local dir=unit(flat(r.CFrame.LookVector))
 root.CFrame=CFrame.lookAt(at+V(0,root.Size.Y*.5,0),at+V(0,root.Size.Y*.5,0)+dir)
 m.PrimaryPart=root; m:SetAttribute("CreatureKind",kind); m:SetAttribute("CreatureLayer",p:GetAttribute("WildsLayer") or "surface"); m:SetAttribute("SummonedAlly",true); m:SetAttribute("SoulAlly",spectral); m:SetAttribute("AllyScale",scale); m:SetAttribute("OwnerUserId",p.UserId); m:SetAttribute("Health",hp); m:SetAttribute("MaxHealth",max); m:SetAttribute("Motion","idle")
 if kind=="bee" then
  local fx=Instance.new("ParticleEmitter"); fx.Texture="rbxasset://textures/particles/sparkles_main.dds"; fx.Color=ColorSequence.new(Color3.fromRGB(73,148,216),Color3.fromRGB(187,240,255)); fx.LightEmission=.6; fx.Rate=28; fx.Lifetime=NumberRange.new(.2,.4); fx.Speed=NumberRange.new(1,4); fx.SpreadAngle=Vector2.new(180,180); fx.Size=NumberSequence.new(.22,0); fx.Parent=root
 end
 m.Parent=workspace:WaitForChild("WildsCreatures")
 local a={model=m,root=root,kind=kind,layer=m:GetAttribute("CreatureLayer"),hp=hp,max=max,damage=damage,spectral=spectral,slot=slot,feet=at,dir=dir,velocity=V(0,0,0),grounded=true,blocked=0,next=0,attackEnd=0}
 a.hum={Health=hp,HipHeight=0,RigType=Enum.HumanoidRigType.R15,TakeDamage=function(_,n) kill(a,n); a.hum.Health=a.hp end}
 return a
end
local function state(p)
 local s=states[p]; if not s then s={skeletonReady=0,soulReady=0}; states[p]=s end; return s
end
function N.capture(p,kind,at)
 if not Items.SoulSpecies[kind] or not get(p) then return end
 local s=state(p); s.last=kind; p:SetAttribute("WildsCapturedSoul",kind)
 effect("soulCapture",at,p.UserId)
 notice(p,"Alma capturada: "..Items.SoulSpecies[kind].name)
end
function N.targets()
 local out={}
 for p,s in pairs(states) do
  if alive(p) then for _,a in pairs({skeleton=s.skeleton,soul=s.soul,extra=s.extra,guard=s.guard,second=s.second}) do
   if a.hp>0 and a.root.Parent then table.insert(out,{p=a.model,char=a.model,root=a.root,hum=a.hum,layer=a.layer,ally=true}) end
  end end
 end
 return out
end
function N.init(allowed,msg,feedback,fx)
 equipped,notice,report,effect=allowed,msg,feedback,fx
 Creatures.setSoulHooks(N.capture,N.targets)
end
function N.cast(p)
 local c,r=get(p); if not c then return false end
 local s=state(p); local now=os.clock()
 c:SetAttribute("WildsBeeCastAt",workspace:GetServerTimeNow())
 if not s.last then notice(p,"Derrote um monstro com o grimório equipado para capturar sua alma."); return false end
 if s.soul and s.soul.hp>0 and s.soul.kind==s.last then notice(p,"Essa alma já está ativa."); return false end
 if now<s.soulReady then notice(p,"A alma ainda está se recuperando."); return false end
 dismiss(s.soul,false); s.soul=create(p,s.last,true,r); s.soulReady=now+cfg.SoulCooldown
 effect("soulSpawn",s.soul.root.Position,true); notice(p,"Alma invocada: "..Items.SoulSpecies[s.last].name)
 return true
end
local function hostile(m) return Creatures.targets()[m] or (beeTargets and beeTargets()[m]) end
local function damage(p,a,m)
 local e=hostile(m)
 if not e or e.hp<=0 or e.invulnerable or e.layer~=a.layer or e.kind=="hare" or e.kind=="penguin" then return end
 local at=Creatures.aimPoint(e,a.root.Position)
 if not clear(a.root.Position,at) then return end
 local hp,kind=e.hp,e.kind
 local hit=if kind=="bee" then beeHit and beeHit(m,a.damage,p) else Creatures.hit(m,a.damage,a.root.Position,p,"dead_grimoire")
 if hit then
  if kind=="boar" and e.hp>0 then e.attacker=a.model end
  report(p,{{at=at,amount=math.min(hp,a.damage),dead=hp<=a.damage,kind=kind}})
 end
end
local function bolt(p,a,m)
 if #bolts>=40 then return end
 local e=hostile(m); if not e then return end
 local at=a.root.Position+a.dir*1.5+V(0,.35,0)
 local goal=Creatures.aimPoint(e,at); local dir=unit(goal-at)
 local part=Instance.new("Part"); part.Name="SpectralProjectile"; part.Shape=Enum.PartType.Ball; part.Size=Vector3.one*(if a.kind=="abyss_slime" then .65 else .43); part.Material=Enum.Material.Neon; part.Color=Color3.fromRGB(137,219,255); part.Transparency=.15; part.Anchored=true; part.CanCollide=false; part.CanTouch=false; part.CanQuery=false; part.CastShadow=false; part.Position=at; part.Parent=workspace:FindFirstChild("WildsCreatures")
 local x=Instance.new("Attachment"); x.Position=V(0,.18,0); x.Parent=part; local y=Instance.new("Attachment"); y.Position=V(0,-.18,0); y.Parent=part
 local t=Instance.new("Trail"); t.Attachment0=x; t.Attachment1=y; t.Color=ColorSequence.new(Color3.fromRGB(123,216,255)); t.Lifetime=.18; t.Transparency=NumberSequence.new(.1,1); t.Parent=part
 table.insert(bolts,{p=p,a=a,target=m,part=part,at=at,dir=dir,life=1.1})
end
local function tickBolts(dt)
 for i=#bolts,1,-1 do
  local b=bolts[i]; b.life-=dt; local e=hostile(b.target)
  local dead=b.life<=0 or not get(b.p) or not e or e.hp<=0 or not b.a.root.Parent
  if not dead then
   local target=Creatures.aimPoint(e,b.at); local delta=b.dir*math.min(58*dt,(target-b.at).Magnitude+1.0)
   local to=b.at+delta
   if not clear(b.at,to) then dead=true
   else
    local off=target-b.at; local along=math.clamp(off:Dot(b.dir),0,delta.Magnitude)
    if (off-b.dir*along).Magnitude<=math.min(e.root.Size.X,e.root.Size.Y)*.55+.55 then
     -- The bolt is a real moving hit, not damage applied at the casting position.
     local hp,kind=e.hp,e.kind
     local hit=if kind=="bee" then beeHit and beeHit(b.target,b.a.damage,b.p) else Creatures.hit(b.target,b.a.damage,b.at,b.p,"dead_grimoire")
     if hit then report(b.p,{{at=target,amount=math.min(hp,b.a.damage),dead=hp<=b.a.damage,kind=kind}}); effect("soulSlam",target,true) end
     dead=true
    else b.at=to; b.part.Position=to end
   end
  end
  if dead then b.part:Destroy(); table.remove(bolts,i) end
 end
end
local function motion(a,name) if a.model:GetAttribute("Motion")~=name then a.model:SetAttribute("Motion",name) end end
local function tickAlly(p,a,r,dt,now,players)
 local spec=Items.SoulSpecies[a.kind]
 local layer=p:GetAttribute("WildsLayer") or "surface"
 if layer~=a.layer then
  a.layer=layer; a.model:SetAttribute("CreatureLayer",layer)
  a.feet=spawnPoint(p,r,a.slot,radius(a)); a.root.CFrame=CFrame.new(a.feet+V(0,a.root.Size.Y*.5,0)); a.velocity=V(0,0,0); a.grounded=true; a.pending=nil; a.navPoints=nil; motion(a,"idle"); return
 end
 local from=a.root.Position
 local target,point,best=nil,nil,cfg.Range
 local function consider(m,e)
  if e.hp>0 and not e.invulnerable and e.layer==a.layer and e.kind~="hare" and e.kind~="penguin" and (e.root.Position-r.Position).Magnitude<cfg.Leash then
   local at=Creatures.aimPoint(e,from); local d=(at-from).Magnitude
   if d<best then target,point,best=m,at,d end
  end
 end
 for m,e in pairs(Creatures.targets()) do consider(m,e) end
 if beeTargets then for m,e in pairs(beeTargets()) do consider(m,e) end end
 if (from-r.Position).Magnitude>cfg.Leash+12 then
  a.feet=spawnPoint(p,r,a.slot,radius(a)); a.root.CFrame=CFrame.new(a.feet+V(0,a.root.Size.Y*.5,0)); a.velocity=V(0,0,0); a.grounded=true; a.pending=nil; a.navPoints=nil; motion(a,"idle"); return
 end
 if a.pending then
  local pending=a.pending
  if pending.hop and not a.grounded then
   local e=hostile(pending.target); local goal=e and e.root.Position or a.feet
   Creatures.moveAlly(a,dt,goal,if a.kind=="abyss_slime" then 6 else 9,players,now)
   motion(a,if a.kind=="abyss_slime" then "heavy_jump" else "jump")
  elseif pending.charge and now<pending.at then
   local e=hostile(pending.target)
   if e then Creatures.moveAlly(a,dt,e.root.Position,18,players,now) end
  end
  if now>=pending.at and (not pending.hop or a.grounded) then
   a.pending=nil
   local m=pending.target; local e=hostile(m)
   if e and e.hp>0 and (Creatures.aimPoint(e,a.root.Position)-a.root.Position).Magnitude<=(if pending.ranged then 28 else spec.reach+2) then
    if pending.ranged then bolt(p,a,m)
    else
     damage(p,a,m)
     if a.kind=="abyss_slime" then
      motion(a,"slam"); effect("soulSlam",a.feet,true)
      local count=0; for other,v in pairs(Creatures.targets()) do if other~=m and v.hp>0 and v.layer==a.layer and (v.root.Position-a.root.Position).Magnitude<=8 then damage(p,a,other); count+=1; if count>=2 then break end end end
     end
    end
   end
  end
  if a.pending then return end
 end
 if now<a.attackEnd then return end
 local ranged=a.kind=="frozen_skeleton" or (a.kind=="abyss_slime" and (a.serial or 0)%2==0)
 local reach=if ranged then (if a.kind=="abyss_slime" then 22 else spec.reach) elseif a.spectral then spec.reach else 5
 local goal=formation(r,a.slot,math.max(4,radius(a)+2))
 if target then
  local enemy=hostile(target)
  local center=enemy and enemy.root.Position or point
  local front=unit(flat(r.Position-center)); local angle=if a.slot==1 then .62 elseif a.slot==2 then -.75 else 1.85
  local approach=V(front.X*math.cos(angle)-front.Z*math.sin(angle),0,front.X*math.sin(angle)+front.Z*math.cos(angle))
  local stand=math.max(1.6,math.min(reach*.72,reach-1))
  if enemy then stand=math.max(stand,math.min(reach*.83,math.min(enemy.root.Size.X,enemy.root.Size.Z)*.4+radius(a)*.4)) end
  goal=center+approach*stand
  -- Keep the attack check pointed at the real enemy, not the formation slot.
  if not clear(from,goal+V(0,.5,0)) then goal=point end
 end
 local delta=flat(goal-from)
 if target and best<=reach and clear(from,point) then
  a.dir=unit(flat(point-from)); a.root.CFrame=CFrame.lookAt(from,from+a.dir)
  if now>=a.next then
   a.next=now+(if a.spectral then spec.period else 1.1)
   local duration=if a.kind=="frozen_skeleton" then .8 elseif a.kind=="abyss_slime" then .85 else .78
   a.serial=(a.serial or 0)+1
   local hop=not ranged and (a.kind=="abyss_slime" or a.kind=="slime" or a.kind=="cave_slime")
   a.attackEnd=now+duration; a.pending={target=target,at=now+duration-.35,hop=hop,ranged=ranged,charge=a.kind=="boar"}
   a.model:SetAttribute("AttackAt",workspace:GetServerTimeNow()); a.model:SetAttribute("AttackDuration",duration)
   if hop and a.grounded then Creatures.moveAlly(a,dt,point,if a.kind=="abyss_slime" then 6 else 9,players,now,if a.kind=="abyss_slime" then 22 else 16) end
   motion(a,if a.kind=="frozen_skeleton" then "throw" elseif a.kind=="abyss_slime" then (if ranged then "crouch" else "heavy_jump") elseif a.kind=="carnivore" then "bite" elseif hop then "jump" elseif a.kind=="boar" then "charge" else "swing")
  else motion(a,"idle") end
 elseif delta.Magnitude>(if target then 1 else 3) then
  local hopping=a.kind=="slime" or a.kind=="cave_slime" or a.kind=="abyss_slime"
  local jump=if hopping and a.grounded and now>=(a.nextHop or 0) then 14 else nil
  if jump then a.nextHop=now+.65 end
  Creatures.moveAlly(a,dt,goal,spec.speed,players,now,jump)
  motion(a,if hopping then (if a.grounded then "crouch" else "jump") else "walk")
 else motion(a,"idle") end
end
-- Resolve overlaps after the independent AI updates, without physical
-- collisions or changes to the damage/attack timers. Ground units retain
-- their feet and facing; the existing terrain-aware mover checks walls.
local function separate(s,r,dt,players,now)
 local allies={}
 for _,a in pairs({s.skeleton,s.soul,s.extra,s.guard,s.second}) do if a.hp>0 and a.root.Parent then table.insert(allies,a) end end
 table.sort(allies,function(a,b) return a.slot<b.slot end)
 for i=1,#allies do
  for j=i+1,#allies do
   local a,b=allies[i],allies[j]; local diff=flat(b.feet-a.feet)
   local min=radius(a)+radius(b)+.38
   if diff.Magnitude<min and math.abs(a.feet.Y-b.feet.Y)<math.max(a.root.Size.Y,b.root.Size.Y) then
    local dir=if diff.Magnitude>.05 then diff.Unit else unit(flat(formation(r,b.slot,4)-formation(r,a.slot,4)))
    local push=math.min((min-diff.Magnitude)*.5,dt*10)
    for _,entry in ipairs({{a,-dir},{b,dir}}) do
     local e,d=entry[1],entry[2]
     if e.grounded and push>.002 then
      local facing=e.dir; Creatures.moveAlly(e,dt,e.feet+d*push,10,players,now)
      e.dir=facing; local at=e.root.Position; e.root.CFrame=CFrame.lookAt(at,at+facing)
     end
    end
   end
  end
 end
end
function N.tick(dt,contexts)
 local now=os.clock(); tickBolts(dt); local players={}
 for p in pairs(contexts) do local c=p.Character; if c then table.insert(players,{char=c}) end end
 for p in pairs(contexts) do
  local body,root=alive(p)
  local s=states[p]
  if body and body:GetAttribute("AncientSkull") then
   s=s or state(p)
   if s.guard and s.guard.hp<=0 then dismiss(s.guard,true);s.guard=nil;s.guardReady=now+5 end
   if not s.guard and now>=(s.guardReady or 0) then
    s.guard=create(p,"skeleton",false,root,nil,4);s.guard.damage=9;effect("soulSpawn",s.guard.root.Position,false)
   end
   if s.guard then tickAlly(p,s.guard,root,dt,now,players) end
  elseif s and s.guard then
   if s.guard.hp<=0 then s.guardReady=now+5 end
   dismiss(s.guard,false);s.guard=nil
  end
  local c,r=get(p)
  if c and (c:GetAttribute("WildsExtraMinions") or 0)>=2 then
   s=s or state(p)
   if s.second and s.second.hp<=0 then dismiss(s.second,true);s.second=nil;s.secondReady=now+cfg.Respawn end
   if not s.second and now>=(s.secondReady or 0) then s.second=create(p,"skeleton",false,r,nil,5) end
   if s.second then tickAlly(p,s.second,r,dt,now,players) end
  elseif s and s.second then dismiss(s.second,false);s.second=nil end
  if not c then
   if s then
    if s.skeleton then if s.skeleton.hp<=0 then s.skeletonReady=now+cfg.Respawn; s.skeletonHP=nil else s.skeletonHP=s.skeleton.hp end end
    if s.soul then if s.soul.hp<=0 then s.soulReady=now+cfg.SoulCooldown end end
    dismiss(s.skeleton,false); dismiss(s.soul,false); dismiss(s.extra,false); s.skeleton=nil; s.soul=nil; s.extra=nil
   end
   continue
  end
  s=s or state(p)
  if s.skeleton and s.skeleton.hp<=0 then dismiss(s.skeleton,true); s.skeleton=nil; s.skeletonHP=nil; s.skeletonReady=now+cfg.Respawn end
  if s.soul and s.soul.hp<=0 then dismiss(s.soul,true); s.soul=nil; s.soulReady=now+cfg.SoulCooldown end
  if not s.skeleton and now>=s.skeletonReady then s.skeleton=create(p,"skeleton",false,r,s.skeletonHP); s.skeletonHP=nil; effect("soulSpawn",s.skeleton.root.Position,false) end
  if s.skeleton then tickAlly(p,s.skeleton,r,dt,now,players) end
  if s.soul then tickAlly(p,s.soul,r,dt,now,players) end
  if (c:GetAttribute("WildsExtraMinions") or 0)>0 then
   if s.extra and s.extra.hp<=0 then dismiss(s.extra,true); s.extra=nil; s.extraReady=now+cfg.Respawn end
   if not s.extra and now>=(s.extraReady or 0) then s.extra=create(p,"skeleton",false,r,nil,3); effect("soulSpawn",s.extra.root.Position,false) end
   if s.extra then tickAlly(p,s.extra,r,dt,now,players) end
  elseif s.extra then dismiss(s.extra,false); s.extra=nil end
  separate(s,r,dt,players,now)
 end
end
function N.remove(p)
 local s=states[p]; if not s then return end; dismiss(s.skeleton,false); dismiss(s.soul,false); dismiss(s.extra,false);dismiss(s.guard,false);dismiss(s.second,false); states[p]=nil
end
function N.clearArena()
 for _,b in ipairs(bolts) do b.part:Destroy() end; table.clear(bolts)
 for _,s in pairs(states) do dismiss(s.guard,false);dismiss(s.second,false);s.guard=nil;s.second=nil;dismiss(s.skeleton,false); dismiss(s.soul,false); dismiss(s.extra,false); s.skeleton=nil; s.soul=nil; s.extra=nil end
end
return N

