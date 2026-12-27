-- Server-owned bees; one shared simulation, no per-bee scripts or physics bodies.
local RS=game:GetService("ReplicatedStorage")
local Players=game:GetService("Players")
local Combat=require(RS:WaitForChild("CombatRules"))
local Items=require(RS:WaitForChild("Items"))
local Difficulty=require(RS:WaitForChild("DifficultyRules"))
local Creatures=require(script.Parent:WaitForChild("Creatures"))
local Achievements=require(script.Parent:WaitForChild("Achievements"))
local B={}
local cfg=Items.Bee
local wild,summoned,poison,shots={},{},{},{}
local activeHives={}
local folder,loot,feedback,canUse
local soulCapture,allyTargets
function B.setSoulCapture(fn,targets) soulCapture,allyTargets=fn,targets end
local rng=Random.new()
local queries=setmetatable({}, {__mode="k"})
local function unit(d) return if d.Magnitude>.001 then d.Unit else Vector3.zAxis end
local function get(p)
 local c=p.Character; local hr=c and c:FindFirstChild("HumanoidRootPart"); local h=c and c:FindFirstChildOfClass("Humanoid")
 if p.Parent and hr and h and h.Health>0 and not p:GetAttribute("WildsTransition") and p:GetAttribute("WildsSpawnReady") then return c,hr,h end
end
local function layer(p) return p:GetAttribute("WildsLayer") or "surface" end
local function part(m,n,size,cf,col,mat,shape,alpha)
 local p=Instance.new("Part"); p.Name=n; p.Size=size; p.CFrame=cf; p.Color=col; p.Material=mat; p.Shape=shape or Enum.PartType.Block
 p.Transparency=alpha or 0; p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; p.Parent=m; return p
end
local function buzz(root,volume)
 local s=Instance.new("Sound"); s.Name="WildsBeeSFX"; s.SoundId="rbxassetid://9113414508"; s.Volume=volume; s.Looped=true; s.RollOffMode=Enum.RollOffMode.InverseTapered; s.RollOffMinDistance=4; s.RollOffMaxDistance=35; s.Parent=root; s:Play()
end
local function makeBee(at,large,owner)
 local m=Instance.new("Model"); m.Name="SummonedBee"; m:SetAttribute("OwnerUserId",owner.UserId)
 local core=part(m,"BeeBody",Vector3.new(2,1.7,2.6),CFrame.identity,Color3.fromRGB(205,149,43),Enum.Material.SmoothPlastic,nil,1)
 m.PrimaryPart=core; m:SetAttribute("BeeScale",1.6); m:PivotTo(CFrame.new(at)); m.Parent=folder; buzz(core,.16); return m
end
local function emitter(root)
 local p=Instance.new("ParticleEmitter"); p.Name="Swarm"; p.Texture="rbxasset://textures/particles/sparkles_main.dds"
 p.Color=ColorSequence.new(Color3.fromRGB(9,9,8),Color3.fromRGB(40,34,27)); p.LightInfluence=0; p.LightEmission=0
 p.Rate=95; p.Lifetime=NumberRange.new(.16,.28); p.Speed=NumberRange.new(3,8); p.SpreadAngle=Vector2.new(180,180); p.Size=NumberSequence.new(.29); p.Transparency=NumberSequence.new(.05); p.Parent=root; return p
end
local function makeSwarm(at)
 local m=Instance.new("Model"); m.Name="WildSwarm"; m:SetAttribute("BeeSwarm",true)
 local root=part(m,"SwarmRoot",Vector3.new(2.5,2.5,2.5),CFrame.new(at),Color3.new(0,0,0),Enum.Material.SmoothPlastic,nil,1)
 m.PrimaryPart=root; emitter(root); m.Parent=folder; buzz(root,.24); return m
end
local function params(char)
 local q=queries[char]; if not q then q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={folder,char}; q.IgnoreWater=true; q.RespectCanCollide=true; queries[char]=q end; return q
end
local function clear(a,b,q)
 local d=b-a; return d.Magnitude<.01 or workspace:Raycast(a,d,q)==nil
end
local function fly(e,goal,speed,dt,q)
 local at=e.pos; local d=goal-at; if d.Magnitude<.05 then return end
 local dir=d.Unit; local step=math.min(d.Magnitude,speed*dt)
 local delta=dir*step
 local hit=workspace:Spherecast(at,if e.large then .65 else .22,delta,q)
 if hit then
  local options={Vector3.yAxis,unit(Vector3.yAxis:Cross(dir)),-unit(Vector3.yAxis:Cross(dir)), -Vector3.yAxis}
  for _,v in ipairs(options) do
   local alt=unit(dir*.25+v)*step
   if not workspace:Spherecast(at,if e.large then .65 else .22,alt,q) then delta=alt; hit=nil; break end
  end
 end
 if not hit then e.pos+=delta end
 e.model:PivotTo(CFrame.lookAt(e.pos,e.pos+dir))
end
local function groundDrop(at,q)
 local hit=workspace:Raycast(at+Vector3.new(0,1,0),Vector3.new(0,-50,0),q)
 return if hit then hit.Position+Vector3.new(0,.7,0) else at
end
function B.init(drop,hitFeedback,allowed)
 loot=drop; feedback=hitFeedback; canUse=allowed
 folder=Instance.new("Folder"); folder.Name="WildsBees"; folder.Parent=workspace
end
function B.swarm(p,at,key,onResolved)
 local c,hr=get(p); if not hr or (key and activeHives[key]) then return false end
 local count=if Difficulty.get(workspace:GetAttribute("WildsDifficulty")).rank>=3 then 6 else 5
 local e={model=makeSwarm(at),pos=at,p=p,char=c,age=0,count=count,key=key,onResolved=onResolved,hp=12,kind="bee",layer="surface"}; e.root=e.model.PrimaryPart
 if key then activeHives[key]=e end
 table.insert(wild,e); return true
end
local function forget(e)
 if e.key and activeHives[e.key]==e then activeHives[e.key]=nil end
end
local function finishSwarm(e,q)
 forget(e); if e.onResolved then e.onResolved() end
 local m=e.model; local root=m.PrimaryPart
 if root then
  local old=root:FindFirstChild("Swarm"); if old then old.Enabled=false end
  local fall=emitter(root); fall.Enabled=false; fall.Rate=0; fall.Lifetime=NumberRange.new(.65,1.15); fall.Speed=NumberRange.new(1,4); fall.Acceleration=Vector3.new(0,-30,0); fall:Emit(e.count*5)
 end
 loot("bee_stinger",e.count,groundDrop(e.pos,q))
 task.delay(1.3,function() if m.Parent then m:Destroy() end end)
end
function B.soulTargets()
 local out={}
 for _,e in ipairs(wild) do if e.hp>0 and not e.stungAt and e.root.Parent then out[e.model]=e end end
 return out
end
function B.soulHit(model,amount,p)
 for i=#wild,1,-1 do
  local e=wild[i]
  if e.model==model and e.hp>0 and not e.stungAt then
   e.hp=math.max(0,e.hp-amount)
   if e.hp<=0 then
    table.remove(wild,i); if soulCapture then soulCapture(p,"bee",e.pos) end; finishSwarm(e,params(p.Character))
   end
   return true
  end
 end
 return false
end
function B.strike(p,origin,forward,reach,vertical)
 if layer(p)~="surface" then return false end
 local c,hr=get(p); if not hr then return false end
 local q=params(c); local flatForward=Vector3.new(forward.X,0,forward.Z)
 if flatForward.Magnitude>.01 then flatForward=flatForward.Unit else flatForward=hr.CFrame.LookVector end
 local hit=false
 for i=#wild,1,-1 do
  local e=wild[i]; local d=e.pos-origin; local flat=Vector3.new(d.X,0,d.Z)
  local dot=if flat.Magnitude>.01 then flatForward:Dot(flat.Unit) else 1
  if Combat.contains(flat.Magnitude,d.Y,dot,reach,vertical) and clear(origin,e.pos,q) then
   table.remove(wild,i); if soulCapture then soulCapture(p,"bee",e.pos) end; finishSwarm(e,q); hit=true
  end
 end
 return hit
end
local function unmark(e)
 if e.beam then e.beam:Destroy(); e.beam=nil end
 if e.a0 then e.a0:Destroy(); e.a0=nil end
 if e.a1 then e.a1:Destroy(); e.a1=nil end
 if e.highlight then e.highlight:Destroy(); e.highlight=nil end
 e.mark=nil
end
local function dismissExtra(e)
 if e and e.second then e.second.model:Destroy();e.second=nil end

 if e and e.extra then e.extra.model:Destroy(); e.extra=nil end
end
local function dismiss(p)
 local e=summoned[p]; if not e then return end
 dismissExtra(e); unmark(e); e.model:Destroy(); summoned[p]=nil
end
local function hostile(e)
 return e.kind~="hare" and e.kind~="penguin"
end
local function valid(m,ownerLayer,origin,range)
 local e=Creatures.targets()[m]; return e and e.hp>0 and not e.invulnerable and e.root.Parent and e.layer==ownerLayer and (e.root.Position-origin).Magnitude<=range and hostile(e) and e or nil
end
function B.cast(p,target,aim)
 local c,hr=get(p); if not hr or not canUse(p) then return false end
 local origin=hr.Position+Vector3.new(0,1.0,0); local ownerLayer=layer(p); local q=params(c)
 local e=summoned[p]
 if e and (e.char~=c or e.layer~=ownerLayer) then dismiss(p); e=nil end
 if not e then
  local pos=origin+hr.CFrame.RightVector*2+Vector3.new(0,1,0); if not clear(origin,pos,q) then pos=origin end
  e={model=makeBee(pos,true,p),pos=pos,large=true,char=c,layer=ownerLayer,nextAttack=0,age=0,serial=0}; summoned[p]=e
 end
 local chosen=nil; local direct=valid(target,ownerLayer,origin,cfg.Range)
 if direct and (direct.root.Position-origin).Magnitude>.01 and unit(direct.root.Position-origin):Dot(aim)>.82 and clear(origin,direct.root.Position,q) then chosen=target end
 if not chosen then
  local score=math.huge
  for m,v in pairs(Creatures.targets()) do
   if valid(m,ownerLayer,origin,cfg.Range) then
    local d=v.root.Position-origin; local along=d:Dot(aim); local miss=(d-aim*along).Magnitude
    if along>0 and miss<math.max(4,along*.09) and clear(origin,v.root.Position,q) then
     local n=miss*3+along*.03; if n<score then score=n; chosen=m end
    end
   end
  end
 end
 if chosen then
  unmark(e); e.mark=chosen
  local held=c:FindFirstChild("WildsHeld"); local from=held and held.PrimaryPart or hr
  local a=Instance.new("Attachment"); a.Position=Vector3.new(0,.25,-.2); a.Parent=from
  local b=Instance.new("Attachment"); b.Parent=Creatures.targets()[chosen].root
  local beam=Instance.new("Beam"); beam.Name="BeeMarkBeam"; beam.Attachment0=a; beam.Attachment1=b; beam.Width0=.10; beam.Width1=.21; beam.FaceCamera=true; beam.LightEmission=1; beam.Color=ColorSequence.new(Color3.fromRGB(255,226,98),Color3.fromRGB(242,157,26)); beam.Transparency=NumberSequence.new(.18); beam.Parent=from
  local hi=Instance.new("Highlight"); hi.Name="BeeMarked"; hi.Adornee=chosen; hi.DepthMode=Enum.HighlightDepthMode.Occluded; hi.FillColor=Color3.fromRGB(255,178,35); hi.FillTransparency=.82; hi.OutlineColor=Color3.fromRGB(255,218,81); hi.Parent=e.model
  e.beam=beam; e.a0=a; e.a1=b; e.highlight=hi
  Achievements.record(p,"bee_mark")
 end
 c:SetAttribute("WildsBeeCastAt",workspace:GetServerTimeNow()); return true
end
local function damageMob(p,e,m,base,at)
 local v=Creatures.targets()[m]; if not v or v.hp<=0 or v.layer~=e.layer then return end
 local damage=base*(if e.mark==m then cfg.MarkMultiplier else 1)
 local before=v.hp; local hitAt=v.root.Position
 if Creatures.hit(m,damage,at,p,"bee_scroll") then
  Achievements.record(p,"bee_hit")
  feedback(p,{{at=hitAt,amount=math.min(before,damage),dead=before<=damage,kind=v.kind}})
 end
end
local function shot(e,p,target)
 local v=Creatures.targets()[target]; if not v or not v.root.Parent then return end
 local d=v.root.Position-e.pos; if d.Magnitude<.1 then return end
 local m=part(folder,"BeeStingerProjectile",Vector3.new(.15,.15,.8),CFrame.lookAt(e.pos,e.pos+d),Color3.fromRGB(255,205,50),Enum.Material.Neon)
 table.insert(shots,{p=p,e=e,target=target,part=m,pos=e.pos,dir=d.Unit,life=1.0})
end
function B.tick(dt,contexts)
 local now=os.clock()
 for i=#wild,1,-1 do
  local e=wild[i]; e.age+=dt
  local c,hr,h=get(e.p)
  if not hr or c~=e.char or layer(e.p)~="surface" or (not e.stungAt and e.age>25) then forget(e); e.model:Destroy(); table.remove(wild,i); continue end
  local q=params(c)
  if e.stungAt then
   if now>=e.stungAt+1 then table.remove(wild,i); finishSwarm(e,q) end
   continue
  end
  local ally,near=nil,(e.pos-hr.Position).Magnitude
  if allyTargets then for _,v in ipairs(allyTargets()) do local d=(v.root.Position-e.pos).Magnitude; if v.layer=="surface" and v.hum.Health>0 and d<near then ally,near=v,d end end end
  if ally then
   fly(e,ally.root.Position,32,dt,q)
   if (e.pos-ally.root.Position).Magnitude<2.5 and clear(e.pos,ally.root.Position,q) then e.stungAt=now; ally.hum:TakeDamage(cfg.WildSting+cfg.PoisonDamage*3) end
   continue
  end
  fly(e,hr.Position+Vector3.new(0,.5,0),32,dt,q)
  if (e.pos-hr.Position).Magnitude<2.5 and clear(e.pos,hr.Position,q) then
   e.stungAt=now
   if e.p:GetAttribute("WildsGameMode")~="free" then
    Combat.profileImpact(h,Combat.enemyDamage(cfg.WildSting),e.pos,"bee")
    local event=RS:FindFirstChild("SurvivalEvent"); if event then event:FireAllClients("sfx","beeSting",e.pos) end
    if c:GetAttribute("FrogAmulet") then continue end
    local state=poison[e.p]; if not state or state.char~=c then state={char=c,next=now+1}; poison[e.p]=state end
    if not state.untilAt or now>=state.untilAt then c:SetAttribute("PoisonAt",workspace:GetServerTimeNow()) end
    state.untilAt=now+cfg.PoisonTime; c:SetAttribute("WildsPoisonUntil",workspace:GetServerTimeNow()+cfg.PoisonTime)
   end
  end
 end
 for p,state in pairs(poison) do
  local c,hr,h=get(p)
  if not hr or c~=state.char or c:GetAttribute("FrogAmulet") or now>=state.untilAt or p:GetAttribute("WildsGameMode")=="free" then
   if state.char.Parent then state.char:SetAttribute("WildsPoisonUntil",nil) end; poison[p]=nil
  elseif now>=state.next then state.next+=1; h:TakeDamage(cfg.PoisonDamage) end
 end
 local function tickBee(p,e,c,hr)
  e.age+=dt; local q=params(c); local origin=hr.Position
  local marked=e.mark and valid(e.mark,e.layer,origin,cfg.MarkRelease)
  if e.mark and (not marked or not e.a0 or not e.a0.Parent) then unmark(e); marked=nil end
  local target=if marked then e.mark else nil; local v=marked
  if not target then
   local best=cfg.Seek
   for m,enemy in pairs(Creatures.targets()) do
    if valid(m,e.layer,origin,cfg.Seek) then local d=(enemy.root.Position-origin).Magnitude; if d<best and clear(e.pos,enemy.root.Position,q) then target=m; v=enemy; best=d end end
   end
  end
  if not target or not v then
   e.charge=nil
   local phase=if e.third then math.pi*.5 elseif e.bonus then math.pi else 0
   local goal=origin+Vector3.new(math.cos(e.age*1.9+phase)*4,3.4+math.sin(e.age*3+phase)*.65+(if e.bonus then 1.4 else 0),math.sin(e.age*1.9+phase)*4)
   fly(e,goal,25,dt,q); return
  end
  local at=v.root.Position; local distance=(at-e.pos).Magnitude
  if e.charge and e.charge~=target then e.charge=nil end
  if e.charge then
   local approach=at+Vector3.new(0,if e.bonus then 1.4 else 0,0)
   fly(e,approach,50,dt,q)
   if (e.pos-at).Magnitude<=math.max(2.3,v.root.Size.Magnitude*.32) and clear(e.pos,at,q) then
    damageMob(p,e,target,cfg.ChargeDamage,e.pos); e.charge=nil; e.nextAttack=now+cfg.AttackInterval
   elseif now>e.chargeUntil then e.charge=nil; e.nextAttack=now+.25 end
  else
   local phase=if e.third then math.pi*.5 elseif e.bonus then math.pi else 0
   local orbit=at+Vector3.new(math.cos(e.age*2+phase)*8,2.5+math.sin(e.age*3+phase)*1.1+(if e.bonus then 1.4 else 0),math.sin(e.age*2+phase)*8)
   fly(e,orbit,28,dt,q)
   if now>=e.nextAttack and distance<30 and clear(e.pos,at,q) then
    e.serial+=1
    if e.serial%2==1 then e.charge=target; e.chargeUntil=now+.65
    else shot(e,p,target); e.nextAttack=now+cfg.AttackInterval end
   end
  end
 end
 for p,e in pairs(summoned) do
  local ctx=contexts[p]; local c,hr=get(p); local slot=ctx and ctx.inventory.slots[ctx.inventory.selected]
  if not hr or c~=e.char or layer(p)~=e.layer or not slot or slot.id~="bee_scroll" or not canUse(p) then dismiss(p); continue end
  if (c:GetAttribute("WildsExtraMinions") or 0)>1 then
   if not e.second then local pos=hr.Position-hr.CFrame.LookVector*5+Vector3.new(0,3,0); e.second={model=makeBee(pos,true,p),pos=pos,large=true,char=c,layer=e.layer,nextAttack=now+.4,age=e.age,serial=1,bonus=true,third=true} end
   tickBee(p,e.second,c,hr)
  elseif e.second then e.second.model:Destroy();e.second=nil end
  if (c:GetAttribute("WildsExtraMinions") or 0)>0 then
   if not e.extra then local pos=hr.Position-hr.CFrame.RightVector*3+Vector3.new(0,3,0); e.extra={model=makeBee(pos,true,p),pos=pos,large=true,char=c,layer=e.layer,nextAttack=now+.4,age=e.age,serial=1,bonus=true} end
   tickBee(p,e.extra,c,hr)
  else dismissExtra(e) end
  tickBee(p,e,c,hr)
  if e.extra then
   local offset=e.extra.pos-e.pos; local gap=3.2
   if offset.Magnitude<gap then
    local dir=if offset.Magnitude>.05 then offset.Unit else hr.CFrame.RightVector
    local push=math.min((gap-offset.Magnitude)*.5,dt*12)
    local q=params(c); fly(e,e.pos-dir*push,12,dt,q); fly(e.extra,e.extra.pos+dir*push,12,dt,q)
   end
  end
 end
 for i=#shots,1,-1 do
  local s=shots[i]; s.life-=dt
  local c,hr=get(s.p); local v=Creatures.targets()[s.target]; local dead=not hr or (summoned[s.p]~=s.e and (not summoned[s.p] or summoned[s.p].extra~=s.e and summoned[s.p].second~=s.e)) or s.life<=0
  if not dead then
   local q=params(c); local delta=s.dir*75*dt; local to=s.pos+delta
   if not clear(s.pos,to,q) then dead=true
   elseif v and v.hp>0 and v.layer==s.e.layer then
    local off=v.root.Position-s.pos; local t=math.clamp(off:Dot(s.dir),0,delta.Magnitude)
    if (off-s.dir*t).Magnitude<=math.max(1.2,v.root.Size.Magnitude*.38) then damageMob(s.p,s.e,s.target,cfg.StingerDamage,s.pos); dead=true end
   end
   s.pos=to; s.part.CFrame=CFrame.lookAt(to,to+s.dir)
  end
  if dead then s.part:Destroy(); table.remove(shots,i) end
 end
end
function B.remove(p)
 dismiss(p); poison[p]=nil
 for i=#wild,1,-1 do if wild[i].p==p then forget(wild[i]); wild[i].model:Destroy(); table.remove(wild,i) end end
end
function B.labClear()
 for _,e in ipairs(wild) do forget(e); e.model:Destroy() end
 table.clear(wild)
 for p,state in pairs(poison) do if state.char.Parent then state.char:SetAttribute("WildsPoisonUntil",nil) end; poison[p]=nil end
end
return B


