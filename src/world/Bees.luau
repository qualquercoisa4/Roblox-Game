-- Server-owned bees; one shared simulation, no per-bee scripts or physics bodies.
local RS=game:GetService("ReplicatedStorage")
local Players=game:GetService("Players")
local Items=require(RS:WaitForChild("Items"))
local Difficulty=require(RS:WaitForChild("DifficultyRules"))
local Creatures=require(script.Parent:WaitForChild("Creatures"))
local Achievements=require(script.Parent:WaitForChild("Achievements"))
local B={}
local cfg=Items.Bee
local wild,summoned,poison,shots={},{},{},{}
local folder,loot,feedback,canUse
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
local function makeBee(at,large)
 local m=Instance.new("Model"); m.Name=if large then "SummonedBee" else "WildBee"
 local s=if large then 1.6 else .58
 local gold=Color3.fromRGB(245,183,44); local black=Color3.fromRGB(63,43,27)
 local core=part(m,"BeeBody",Vector3.new(1.25,1.05,1.65)*s,CFrame.identity,gold,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
 m.PrimaryPart=core
 part(m,"Head",Vector3.new(.88,.80,.77)*s,CFrame.new(0,.06*s,-.77*s),gold,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
 for _,z in ipairs({-.22,.34}) do part(m,"Stripe",Vector3.new(1.27,1.06,.24)*s,CFrame.new(0,0,z*s),black,Enum.Material.SmoothPlastic,Enum.PartType.Ball) end
 for _,side in ipairs({-1,1}) do
  part(m,"Eye",Vector3.new(.24,.32,.20)*s,CFrame.new(side*.35*s,.12*s,-1.02*s),black,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
  part(m,"Wing"..side,Vector3.new(1.3,.085,.84)*s,CFrame.new(side*.75*s,.42*s,.05*s),Color3.fromRGB(221,241,250),Enum.Material.Glass,Enum.PartType.Ball,.32)
  part(m,"Antenna",Vector3.new(.07,.37,.07)*s,CFrame.new(side*.20*s,.53*s,-.84*s)*CFrame.Angles(0,0,-side*.38),black,Enum.Material.SmoothPlastic)
 end
 part(m,"Stinger",Vector3.new(.22,.22,.48)*s,CFrame.new(0,0,.96*s),black,Enum.Material.SmoothPlastic)
 if large then
  local a=Instance.new("Attachment"); a.Parent=core
  local particles=Instance.new("ParticleEmitter"); particles.Rate=6; particles.Lifetime=NumberRange.new(.3,.6); particles.Speed=NumberRange.new(.5,1.5); particles.Color=ColorSequence.new(gold); particles.LightEmission=.7; particles.Size=NumberSequence.new(.14,0); particles.Transparency=NumberSequence.new(.1,1); particles.Parent=a
 end
 m:SetAttribute("BeeScale",s); m:PivotTo(CFrame.new(at)); m.Parent=folder; return m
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
function B.swarm(p,at)
 local c,hr=get(p); if not hr then return end
 local count=if Difficulty.get(workspace:GetAttribute("WildsDifficulty")).rank>=3 then 6 else 5
 local q=params(c)
 for i=1,count do
  local a=i*math.pi*2/count; local pos=at+Vector3.new(math.cos(a)*.75, .4+i*.12,math.sin(a)*.75)
  if not clear(at,pos,q) then pos=at end
  local m=makeBee(pos,false); table.insert(wild,{model=m,pos=pos,p=p,char=c,age=0,phase=a})
 end
end
local function unmark(e)
 if e.beam then e.beam:Destroy(); e.beam=nil end
 if e.a0 then e.a0:Destroy(); e.a0=nil end
 if e.a1 then e.a1:Destroy(); e.a1=nil end
 if e.highlight then e.highlight:Destroy(); e.highlight=nil end
 e.mark=nil
end
local function dismiss(p)
 local e=summoned[p]; if not e then return end
 unmark(e); e.model:Destroy(); summoned[p]=nil
end
local function hostile(e)
 return e.kind~="hare" and e.kind~="penguin"
end
local function valid(m,ownerLayer,origin,range)
 local e=Creatures.targets()[m]; return e and e.hp>0 and e.root.Parent and e.layer==ownerLayer and (e.root.Position-origin).Magnitude<=range and hostile(e) and e or nil
end
function B.cast(p,target,aim)
 local c,hr=get(p); if not hr or not canUse(p) then return false end
 local origin=hr.Position+Vector3.new(0,1.0,0); local ownerLayer=layer(p); local q=params(c)
 local e=summoned[p]
 if e and (e.char~=c or e.layer~=ownerLayer) then dismiss(p); e=nil end
 if not e then
  local pos=origin+hr.CFrame.RightVector*2+Vector3.new(0,1,0); if not clear(origin,pos,q) then pos=origin end
  e={model=makeBee(pos,true),pos=pos,large=true,char=c,layer=ownerLayer,nextAttack=0,age=0,serial=0}; summoned[p]=e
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
 if Creatures.hit(m,damage,at,p) then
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
  if not hr or c~=e.char or layer(e.p)~="surface" or e.age>25 then e.model:Destroy(); table.remove(wild,i); continue end
  local q=params(c)
  local goal=hr.Position+Vector3.new(math.cos(e.phase+e.age*5)*.55,.4+math.sin(e.phase+e.age*5)*.45,math.sin(e.phase+e.age*5)*.55)
  fly(e,goal,24,dt,q)
  if (e.pos-hr.Position).Magnitude<2.1 and clear(e.pos,hr.Position,q) then
   if e.p:GetAttribute("WildsGameMode")~="free" then
    local defense=math.clamp(c:GetAttribute("WildsDefense") or 0,0,.8); h:TakeDamage(cfg.WildSting*(1-defense))
    local state=poison[e.p]; if not state or state.char~=c then state={char=c,next=now+1}; poison[e.p]=state end
    state.untilAt=now+cfg.PoisonTime; c:SetAttribute("WildsPoisonUntil",workspace:GetServerTimeNow()+cfg.PoisonTime)
   end
   loot("bee_stinger",1,groundDrop(e.pos,q)); e.model:Destroy(); table.remove(wild,i)
  end
 end
 for p,state in pairs(poison) do
  local c,hr,h=get(p)
  if not hr or c~=state.char or now>=state.untilAt or p:GetAttribute("WildsGameMode")=="free" then
   if state.char.Parent then state.char:SetAttribute("WildsPoisonUntil",nil) end; poison[p]=nil
  elseif now>=state.next then state.next+=1; h:TakeDamage(cfg.PoisonDamage) end
 end
 for p,e in pairs(summoned) do
  local ctx=contexts[p]; local c,hr=get(p); local slot=ctx and ctx.inventory.slots[ctx.inventory.selected]
  if not hr or c~=e.char or layer(p)~=e.layer or not slot or slot.id~="bee_scroll" or not canUse(p) then dismiss(p); continue end
  e.age+=dt; local q=params(c); local origin=hr.Position
  local marked=e.mark and valid(e.mark,e.layer,origin,cfg.Range+15)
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
   local goal=origin+Vector3.new(math.cos(e.age*1.9)*4,3.4+math.sin(e.age*3)*.65,math.sin(e.age*1.9)*4)
   fly(e,goal,25,dt,q); continue
  end
  local at=v.root.Position; local distance=(at-e.pos).Magnitude
  if e.charge and e.charge~=target then e.charge=nil end
  if e.charge then
   fly(e,at,50,dt,q)
   if (e.pos-at).Magnitude<=math.max(2.3,v.root.Size.Magnitude*.32) and clear(e.pos,at,q) then
    damageMob(p,e,target,cfg.ChargeDamage,e.pos); e.charge=nil; e.nextAttack=now+cfg.AttackInterval
   elseif now>e.chargeUntil then e.charge=nil; e.nextAttack=now+.25 end
  else
   local orbit=at+Vector3.new(math.cos(e.age*2)*8,2.5+math.sin(e.age*3)*1.1,math.sin(e.age*2)*8)
   fly(e,orbit,28,dt,q)
   if now>=e.nextAttack and distance<30 and clear(e.pos,at,q) then
    e.serial+=1
    if e.serial%2==1 then e.charge=target; e.chargeUntil=now+.65
    else shot(e,p,target); e.nextAttack=now+cfg.AttackInterval end
   end
  end
 end
 for i=#shots,1,-1 do
  local s=shots[i]; s.life-=dt
  local c,hr=get(s.p); local v=Creatures.targets()[s.target]; local dead=not hr or summoned[s.p]~=s.e or s.life<=0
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
 for i=#wild,1,-1 do if wild[i].p==p then wild[i].model:Destroy(); table.remove(wild,i) end end
end
return B
