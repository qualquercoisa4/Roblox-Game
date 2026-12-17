-- Server-owned lab summons. Allies are never in the hostile creature registry.
local RS=game:GetService("ReplicatedStorage")
local Items=require(RS.Items)
local Creatures=require(script.Parent.Creatures)
local N={}
local cfg=Items.Necromancy
local V=Vector3.new
local states={}
local equipped,notice,report,effect
local sizes={skeleton=V(3.2,6.2,2.5),frozen_skeleton=V(3.2,6.2,2.5),slime=V(3.08,2.68,3.08),cave_slime=V(1.9,1.65,1.9),abyss_slime=V(12,8.6,12),boar=V(2.9,4.2,4.9),carnivore=V(5.2,4.8,5.2),bee=V(2.5,2.5,2.5)}
local function flat(v) return V(v.X,0,v.Z) end
local function unit(v) return if v.Magnitude>.01 then v.Unit else V(0,0,-1) end
local function get(p)
 local c=p.Character; local h=c and c:FindFirstChildOfClass("Humanoid"); local r=c and c:FindFirstChild("HumanoidRootPart")
 if p.Parent and h and h.Health>0 and r and equipped(p) then return c,r end
end
local function floor(at)
 local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Include; q.FilterDescendantsInstances={workspace.Terrain}; q.IgnoreWater=true
 local hit=workspace:Raycast(at+V(0,20,0),V(0,-60,0),q)
 return hit and hit.Position or V(at.X,0,at.Z)
end
local function clear(from,to)
 local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={workspace:FindFirstChild("WildsCreatures")}; q.RespectCanCollide=true; q.IgnoreWater=true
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
local function create(p,kind,spectral,r)
 local scale=if spectral then cfg.SoulScale else cfg.SkeletonScale
 local hp,damage=Items.soulStats(kind)
 if not spectral then hp,damage=cfg.SkeletonHP,cfg.SkeletonDamage end
 local m=Instance.new("Model"); m.Name=if spectral then "CapturedSoul" else "UndeadCompanion"; m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
 local root=Instance.new("Part"); root.Name="CreatureRoot"; root.Size=sizes[kind]*scale; root.Transparency=1; root.Anchored=true; root.CanCollide=false; root.CanTouch=false; root.CanQuery=false; root.Parent=m
 local at=floor(r.Position+r.CFrame.RightVector*(if spectral then -4 else 4)); local dir=unit(flat(r.CFrame.LookVector))
 root.CFrame=CFrame.lookAt(at+V(0,root.Size.Y*.5,0),at+V(0,root.Size.Y*.5,0)+dir)
 m.PrimaryPart=root; m:SetAttribute("CreatureKind",kind); m:SetAttribute("CreatureLayer",p:GetAttribute("WildsLayer") or "surface"); m:SetAttribute("SummonedAlly",true); m:SetAttribute("SoulAlly",spectral); m:SetAttribute("AllyScale",scale); m:SetAttribute("OwnerUserId",p.UserId); m:SetAttribute("Health",hp); m:SetAttribute("MaxHealth",hp); m:SetAttribute("Motion","idle")
 if kind=="bee" then
  local fx=Instance.new("ParticleEmitter"); fx.Texture="rbxasset://textures/particles/sparkles_main.dds"; fx.Color=ColorSequence.new(Color3.fromRGB(73,148,216),Color3.fromRGB(187,240,255)); fx.LightEmission=.6; fx.Rate=28; fx.Lifetime=NumberRange.new(.2,.4); fx.Speed=NumberRange.new(1,4); fx.SpreadAngle=Vector2.new(180,180); fx.Size=NumberSequence.new(.22,0); fx.Parent=root
 end
 m.Parent=workspace:WaitForChild("WildsCreatures")
 local a={model=m,root=root,kind=kind,layer=m:GetAttribute("CreatureLayer"),hp=hp,max=hp,damage=damage,spectral=spectral,feet=at,dir=dir,velocity=V(0,0,0),grounded=true,blocked=0,next=0,attackEnd=0}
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
  if get(p) then for _,a in pairs({skeleton=s.skeleton,soul=s.soul}) do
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
local function damage(p,a,m)
 local e=Creatures.targets()[m]
 if not e or e.hp<=0 or e.invulnerable or e.layer~=a.layer or e.kind=="hare" or e.kind=="penguin" then return end
 local at=Creatures.aimPoint(e,a.root.Position)
 if not clear(a.root.Position,at) then return end
 local hp,kind=e.hp,e.kind
 if Creatures.hit(m,a.damage,a.root.Position,p,"dead_grimoire") then
  if kind=="boar" and e.hp>0 then e.attacker=a.model end
  report(p,{{at=at,amount=math.min(hp,a.damage),dead=hp<=a.damage,kind=kind}})
 end
end
local function motion(a,name) if a.model:GetAttribute("Motion")~=name then a.model:SetAttribute("Motion",name) end end
local function tickAlly(p,a,r,dt,now,players)
 local spec=Items.SoulSpecies[a.kind]
 local from=a.root.Position
 local target,point,best=nil,nil,cfg.Range
 for m,e in pairs(Creatures.targets()) do
  if e.hp>0 and not e.invulnerable and e.layer==a.layer and e.kind~="hare" and e.kind~="penguin" and (e.root.Position-r.Position).Magnitude<cfg.Leash then
   local at=Creatures.aimPoint(e,from); local d=(at-from).Magnitude
   if d<best then target,point,best=m,at,d end
  end
 end
 if (from-r.Position).Magnitude>cfg.Leash+12 then
  a.feet=floor(r.Position+r.CFrame.RightVector*(if a.spectral then -4 else 4)); a.root.CFrame=CFrame.new(a.feet+V(0,a.root.Size.Y*.5,0)); a.velocity=V(0,0,0); a.grounded=true; a.pending=nil; a.navPoints=nil; motion(a,"idle"); return
 end
 if a.pending and now>=a.pending.at then
  local m=a.pending.target; a.pending=nil
  local e=Creatures.targets()[m]
  if e and e.hp>0 and (Creatures.aimPoint(e,a.root.Position)-a.root.Position).Magnitude<=spec.reach+2 then
   damage(p,a,m)
   if a.kind=="abyss_slime" then
    effect("soulSlam",a.feet,true)
    local n=0; for other,v in pairs(Creatures.targets()) do if other~=m and v.hp>0 and v.layer==a.layer and (v.root.Position-a.root.Position).Magnitude<=8 then damage(p,a,other); n+=1; if n>=2 then break end end end
   end
  end
 end
 if now<a.attackEnd then return end
 local goal=if target then point else r.Position+r.CFrame.RightVector*(if a.spectral then -4 else 4)
 local delta=flat(goal-from); local reach=if a.spectral then spec.reach else 5
 if target and best<=reach and clear(from,point) then
  a.dir=unit(delta); a.root.CFrame=CFrame.lookAt(from,from+a.dir)
  if now>=a.next then
   a.next=now+(if a.spectral then spec.period else 1.1)
   local duration=if a.kind=="frozen_skeleton" then .8 elseif a.kind=="abyss_slime" then .85 else .78
   a.attackEnd=now+duration; a.pending={target=target,at=now+duration-.35}
   a.model:SetAttribute("AttackAt",workspace:GetServerTimeNow()); a.model:SetAttribute("AttackDuration",duration)
   motion(a,if a.kind=="frozen_skeleton" then "throw" elseif a.kind=="abyss_slime" then "slam" elseif a.kind=="carnivore" then "bite" elseif a.kind=="slime" or a.kind=="cave_slime" then "jump" elseif a.kind=="boar" then "charge" else "swing")
   if a.kind=="frozen_skeleton" then effect("soulBolt",from,p.UserId) end
  else motion(a,"idle") end
 elseif delta.Magnitude>(if target then 1 else 3) then
  local hopping=a.kind=="slime" or a.kind=="cave_slime" or a.kind=="abyss_slime"
  local jump=if hopping and a.grounded and now>=(a.nextHop or 0) then 14 else nil
  if jump then a.nextHop=now+.65 end
  Creatures.moveAlly(a,dt,goal,spec.speed,players,now,jump)
  motion(a,if hopping then (if a.grounded then "crouch" else "jump") else "walk")
 else motion(a,"idle") end
end
function N.tick(dt,contexts)
 local now=os.clock(); local players={}
 for p in pairs(contexts) do local c=p.Character; if c then table.insert(players,{char=c}) end end
 for p in pairs(contexts) do
  local c,r=get(p); local s=states[p]
  if not c then
   if s then dismiss(s.skeleton,false); dismiss(s.soul,false); s.skeleton=nil; s.soul=nil end
   continue
  end
  s=s or state(p)
  if s.skeleton and s.skeleton.hp<=0 then dismiss(s.skeleton,true); s.skeleton=nil; s.skeletonReady=now+cfg.Respawn end
  if s.soul and s.soul.hp<=0 then dismiss(s.soul,true); s.soul=nil; s.soulReady=now+cfg.SoulCooldown end
  if not s.skeleton and now>=s.skeletonReady then s.skeleton=create(p,"skeleton",false,r); effect("soulSpawn",s.skeleton.root.Position,false) end
  if s.skeleton then tickAlly(p,s.skeleton,r,dt,now,players) end
  if s.soul then tickAlly(p,s.soul,r,dt,now,players) end
 end
end
function N.remove(p)
 local s=states[p]; if not s then return end; dismiss(s.skeleton,false); dismiss(s.soul,false); states[p]=nil
end
function N.clearArena()
 for _,s in pairs(states) do dismiss(s.skeleton,false); dismiss(s.soul,false); s.skeleton=nil; s.soul=nil end
end
return N
