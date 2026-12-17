-- Authoritative Forest King encounter. Approved motion timeline drives damage windows.
local RS=game:GetService("ReplicatedStorage")
local Players=game:GetService("Players")
local Http=game:GetService("HttpService")
local Chunk=require(script.Parent:WaitForChild("Chunks"))
local Edits=require(script.Parent:WaitForChild("Edits"))
local Progress=require(script.Parent:WaitForChild("ForestProgress"))
local Motion=require(RS:WaitForChild("ForestKingMotion"))
local itemCatalog=require(RS:WaitForChild("Items"))
local SacredRewards=require(RS:WaitForChild("SacredRewards"))
local Difficulty=require(RS:WaitForChild("DifficultyRules"))
local Water=require(RS:WaitForChild("WaterSurface"))
local Achievements=require(script.Parent:WaitForChild("Achievements"))
local B={}
local allyTargets
function B.setAllyTargets(fn) allyTargets=fn end
local function audio(key,at)
 local event=RS:FindFirstChild("SurvivalEvent"); if event then event:FireAllClients("sfx",key,at) end
end
local V=Vector3.new
local SCALE=30.25/19.25
local HP={1000,1500,2000,3000}
local DM={pursuit=24,slam=44,direct=52,roll=36,spit=22,charge=42,grab=30}
local DM_SCALE={.60,1,1.15,1.30}
local data,dirty,live,allowed,loot,e,folder
local shots={}
local rng=Random.new()
local ray=RaycastParams.new(); ray.FilterType=Enum.RaycastFilterType.Include; ray.FilterDescendantsInstances={workspace.Terrain}; ray.IgnoreWater=true
local function flat(d) return V(d.X,0,d.Z) end
local function unit(d) return if d.Magnitude>.01 then d.Unit else V(0,0,-1) end
local function vec(p) return V(p[1],p[2],p[3]) end
local function arr(p) return {p.X,p.Y,p.Z} end
local function ground(at)
 local x,z=math.floor(at.X/64),math.floor(at.Z/64)
 if not Chunk.land(x,z) or not Chunk.has(x,z) then return nil end
 local y=Chunk.height(at.X,at.Z)
 local hit=workspace:Raycast(V(at.X,y+32,at.Z),V(0,-70,0),ray)
 if not hit or hit.Normal.Y<.4 then return nil end
 local sea=Water.surfaceAt(hit.Position); if sea and sea>hit.Position.Y+.3 then return nil end
 return hit.Position
end
local function candidates(contexts)
 local list={}
 for p in pairs(contexts) do
  local c=p.Character; local hr=c and c:FindFirstChild("HumanoidRootPart"); local h=c and c:FindFirstChildOfClass("Humanoid")
  if p.Parent and hr and h and h.Health>0 and p:GetAttribute("WildsLayer")=="surface" and not p:GetAttribute("WildsTransition") and allowed(p) then table.insert(list,{p=p,c=c,root=hr,h=h}) end
 end
 return list
end
local function nearest(at,list,limit)
 local best,dist=nil,limit or math.huge
 for _,v in ipairs(list) do local d=flat(v.root.Position-at).Magnitude; if d<dist then best,dist=v,d end end
 return best,dist
end
local function part(parent,name,size,cf,col,mat)
 local p=Instance.new("Part"); p.Name=name; p.Size=size; p.CFrame=cf; p.Color=col; p.Material=mat; p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; p.Parent=parent; return p
end
local function setRoot()
 local offset=V(0,7,0)
 local pose=Motion.sample(e.clip,math.max(0,workspace:GetServerTimeNow()-e.started))
 local jump=pose.root.Y*SCALE
 local cf=CFrame.lookAt(e.pos+offset+V(0,jump,0),e.pos+offset+V(0,jump,0)+e.dir)
 if e.root.CFrame~=cf then e.root.CFrame=cf end
 e.feet=e.pos
 if e.model:GetAttribute("GroundY")~=e.pos.Y then e.model:SetAttribute("GroundY",e.pos.Y) end
 if e.model:GetAttribute("KingHeading")~=e.dir then e.model:SetAttribute("KingHeading",e.dir) end
end
local function clip(id)
 e.clip=id; e.started=workspace:GetServerTimeNow(); e.prev=-.001; e.hitPlayers={}; e.jumpIndex=-1; e.from=nil; e.goal=nil; e.treeCut=false
 e.model:SetAttribute("KingClip",id..":"..string.format("%.4f",e.started))
 e.root.CanQuery=id~="emerge" and id~="death"
 e.invulnerable=not e.root.CanQuery
 if id=="emerge" then audio("kingEmerge",e.pos)
 elseif id=="roar" or id=="phase" then audio("kingRoar",e.pos)
 elseif id=="death" then audio("kingDeath",e.pos) end
end
local function spawn(rec,at)
 local m=Instance.new("Model"); m.Name="ForestKing"; m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
 local root=part(m,"CreatureRoot",V(39,16,18),CFrame.new(at+V(0,7,0)),Color3.fromRGB(91,68,45),Enum.Material.Wood)
 root.Transparency=1; m.PrimaryPart=root
 m:SetAttribute("CreatureKind","forest_king"); m:SetAttribute("CreatureLayer","surface"); m:SetAttribute("Health",rec.hp); m:SetAttribute("MaxHealth",rec.max); m:SetAttribute("KingScale",SCALE); m:SetAttribute("GroundY",at.Y)
 m.Parent=folder
 e={model=m,root=root,kind="forest_king",layer="surface",hp=rec.hp,max=rec.max,rank=rec.rank,id=rec.id,pos=at,dir=V(0,0,-1),record=rec,opening=rec.opening==true,phase=rec.phase==true,cooldown=0,grabCooldown=0}
 live[m]=e
 clip(if rec.emerged then "idle" else "emerge"); setRoot()
end
local function releaseGrab()
 if e and e.grab then
  local root=e.grab.root
  if root and root.Parent and not root.Anchored then pcall(function() root:SetNetworkOwnershipAuto() end) end
  if e.grab.c then e.grab.c:SetAttribute("WildsKingGrabbed",nil) end
  e.grab=nil
 end
end
local function discard()
 if not e then return end
 releaseGrab()
 live[e.model]=nil; e.model:Destroy(); e=nil
 for _,s in ipairs(shots) do s.model:Destroy() end; table.clear(shots)
end
function B.init(record,onDirty,targets,canEdit,drop)
 data=Progress.init(record,onDirty); dirty=onDirty; live=targets; allowed=canEdit; loot=drop
 folder=workspace:WaitForChild("WildsCreatures")
end
function B.summon(p,at)
 if e or data.active then return false,"Já existe um Forest King neste mundo." end
 if Chunk.biome(at.X,at.Z)~="forest" then return false,"Plante a miniatura na floresta." end
 if #Players:GetPlayers()==0 then return false,"Mundo indisponível." end
 -- Keep crater away from constructions, entrances and special vegetation.
 local q=OverlapParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={workspace.Terrain,p.Character}
 for _,part in ipairs(workspace:GetPartBoundsInBox(CFrame.new(at+V(0,2,0)),V(52,22,52),q)) do
  if part.CanCollide then
   local node=part; local normal=false
   while node and node~=workspace do
    if node:IsA("Model") and node.Name:sub(1,5)=="Tree_" and not node:GetAttribute("AncestralTree") and not node:GetAttribute("PlantedStage") then normal=true; break end
    node=node.Parent
   end
   if not normal then return false,"Afaste a miniatura de construções, entradas e árvores especiais." end
  end
 end
 for _,c in pairs(data.craters) do if flat(vec(c.p)-at).Magnitude<50 then return false,"Escolha um local distante de outra cratera." end end
 local rank=Difficulty.get(workspace:GetAttribute("WildsDifficulty")).rank
 local n=0
 for _,who in ipairs(Players:GetPlayers()) do local r=who.Character and who.Character:FindFirstChild("HumanoidRootPart"); if r and who:GetAttribute("WildsLayer")=="surface" and (r.Position-at).Magnitude<150 then n+=1 end end
 local hp=math.floor(HP[rank]*(1+.75*(math.max(1,n)-1))+.5)
 local rec={id=Http:GenerateGUID(false),p=arr(at),origin=arr(at),hp=hp,max=hp,rank=rank,emerged=false,opening=false,phase=false}
 data.active=rec; dirty(); spawn(rec,at)
 return true
end
function B.hit(model,amount,attacker,weapon)
 if not e or e.model~=model or e.invulnerable or e.hp<=0 or not attacker or not allowed(attacker) or type(amount)~="number" or amount~=amount or amount<=0 then return false end
 e.record.contributors=e.record.contributors or {}
 local uid=tostring(attacker.UserId)
 e.record.contributors[uid]=(e.record.contributors[uid] or 0)+math.min(e.hp,amount)
 local class=itemCatalog.weaponClass(weapon)
 if class then
  e.record.classDamage=e.record.classDamage or {}
  e.record.classDamage[class]=(e.record.classDamage[class] or 0)+math.min(e.hp,amount)
  e.record.personalClassDamage=e.record.personalClassDamage or {}
  local personal=e.record.personalClassDamage[uid] or {}; e.record.personalClassDamage[uid]=personal
  personal[class]=(personal[class] or 0)+math.min(e.hp,amount)
 end
 e.hp=math.max(0,e.hp-amount); e.record.hp=e.hp; e.model:SetAttribute("Health",e.hp); e.model:SetAttribute("HitAt",workspace:GetServerTimeNow()); dirty()
 if e.hp<=0 then
  for _,who in ipairs(Players:GetPlayers()) do
   if (e.record.contributors[tostring(who.UserId)] or 0)>0 then Achievements.record(who,"forest_king") end
  end
  releaseGrab()
  clip("death")
  local at=ground(e.pos) or e.pos; e.pos=at
  local personal=SacredRewards.personal(itemCatalog,e.record.contributors,e.record.personalClassDamage,e.record.classDamage)
  Progress.victory(e.id,at,Chunk.entry(math.floor(at.X/64),math.floor(at.Z/64)),itemCatalog.rewardWeapon(e.record.classDamage),personal)
  for _,s in ipairs(shots) do s.model:Destroy() end; table.clear(shots)
 end
 return true
end
local function hurt(v,kind,at,knock)
 if v and v.ally then
  if not v.root.Parent or v.h.Health<=0 or os.clock()<(v.p:GetAttribute("WildsMobHitUntil") or 0) then return false end
  local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={e.model,v.c}; q.RespectCanCollide=true; q.IgnoreWater=true
  local origin=at+V(0,2,0); local d=v.root.Position-origin
  if d.Magnitude>.01 and workspace:Raycast(origin,d,q) then return false end
  v.p:SetAttribute("WildsMobHitUntil",os.clock()+.65); v.h:TakeDamage(math.floor(DM[kind]*DM_SCALE[e.rank]+.5)); return true
 end
 if not v or not v.root.Parent or v.p.Character~=v.c or v.h.Health<=0 or not allowed(v.p) or v.p:GetAttribute("WildsGameMode")=="free" then return false end
 if os.clock()<(v.p:GetAttribute("WildsMobHitUntil") or 0) then return false end
 local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={e.model,v.c}; q.IgnoreWater=true
 local origin=at+V(0,2,0); local d=v.root.Position-origin
 if kind~="grab" and d.Magnitude>.01 and workspace:Raycast(origin,d,q) then return false end
 v.p:SetAttribute("WildsMobHitUntil",os.clock()+.65)
 local damage=math.floor(DM[kind]*DM_SCALE[e.rank]+.5)
 v.h:TakeDamage(damage*(1-math.clamp(v.c:GetAttribute("WildsDefense") or 0,0,.8)))
 if knock and v.h.Health>0 then v.root:ApplyImpulse((unit(flat(v.root.Position-at))*knock+V(0,knock*.6,0))*v.root.AssemblyMass) end
 return true
end
local function area(list,kind,at,radius,knock)
 for _,v in ipairs(list) do if flat(v.root.Position-at).Magnitude<radius and math.abs(v.root.Position.Y-at.Y)<10.4 then hurt(v,kind,at,knock) end end
end
local function safeGoal(at)
 local p=ground(at); if p then return p end
 for _,offset in ipairs({V(20,0,0),V(-20,0,0),V(0,0,20),V(0,0,-20)}) do p=ground(at+offset); if p then return p end end
 return e.pos
end
local function face(at,dt)
 local delta=flat(at-e.pos)
 if delta.Magnitude<.05 then return end
 local d=delta.Unit
 -- Signed yaw avoids the zero-vector singularity of lerping opposite headings.
 local a=math.atan2(e.dir.X,-e.dir.Z); local b=math.atan2(d.X,-d.Z)
 local turn=(b-a+math.pi)%(2*math.pi)-math.pi
 local yaw=a+math.clamp(turn,-dt*10,dt*10)
 e.dir=V(math.sin(yaw),0,-math.cos(yaw))
end
local function treeNear()
 local best,dist=nil,60
 for x=math.floor((e.pos.X-15.6)/64),math.floor((e.pos.X+15.6)/64) do for z=math.floor((e.pos.Z-15.6)/64),math.floor((e.pos.Z+15.6)/64) do
  local entry=Chunk.entry(x,z)
  if entry then for _,m in ipairs(entry.folder:GetChildren()) do
   if m:IsA("Model") and m.Name:sub(1,5)=="Tree_" and not m:GetAttribute("AncestralTree") and not m:GetAttribute("JungleTree") and not m:GetAttribute("PlantedStage") and not m:GetAttribute("Falling") then
    local d=flat(m:GetPivot().Position-e.pos).Magnitude
    if d<dist and d>9 then best={model=m,entry=entry}; dist=d end
   end
  end end
 end end
 return best
end
local function cut(t)
 if not t or not t.model.Parent then return end
 local p=t.model:GetPivot().Position; local id=t.model.Name
 if Edits.fell(t.entry.x,t.entry.z,id,arr(p)) then
  Edits.stump(t.entry.folder,id,arr(p)); t.model:Destroy(); dirty()
  if loot then loot("wood",rng:NextInteger(5,10),p+V(0,.7,0)) end
 end
end
local function projectile(kind,at,heading,target)
 local m=Instance.new("Model"); m.Name="KingProjectile"; m.Parent=folder
 local r=part(m,"Core",if kind=="spit" then V(1.8,1.5,2.6) else V(18,2.8,2.8),CFrame.new(at),Color3.fromRGB(122,87,52),Enum.Material.Wood); m.PrimaryPart=r
 if kind~="spit" then
  for i=0,2 do
   local c=part(m,"Crown",V(5.5,4.4,5.2),CFrame.new(at+V(6+i*2,0,0)),Color3.fromRGB(54+i*7,94+i*6,49),Enum.Material.LeafyGrass)
   for j=0,3 do local w=Instance.new("WedgePart"); w.Name="Leaf"; w.Size=V(5,3.5,2.5); w.CFrame=c.CFrame*CFrame.Angles(0,j*math.pi/2,0)*CFrame.new(0,0,-1.25); w.Color=c.Color; w.Material=c.Material; w.Anchored=true; w.CanCollide=false; w.CanQuery=false; w.CanTouch=false; w.CastShadow=false; w.Parent=m end
  end
 else
  local a=Instance.new("Attachment"); a.Position=V(0,.55,0); a.Parent=r
  local b=Instance.new("Attachment"); b.Position=V(0,-.55,0); b.Parent=r
  local trail=Instance.new("Trail"); trail.Attachment0=a; trail.Attachment1=b; trail.Lifetime=.18; trail.Color=ColorSequence.new(Color3.fromRGB(229,188,110)); trail.Parent=r
 end
 local speed=if kind=="spit" then 66 elseif kind=="roll" then 46 else 55
 local velocity=heading*speed
 if kind=="direct" then local flight=math.clamp(flat(target-at).Magnitude/speed,.35,1.4); velocity=(target-at)/flight+V(0,40*flight,0) end
 if kind=="spit" then velocity=unit(target-at)*speed end
 table.insert(shots,{kind=kind,model=m,pos=at,vel=velocity,dir=heading,age=0,hit={}})
end
local shotRay=RaycastParams.new(); shotRay.FilterType=Enum.RaycastFilterType.Exclude; shotRay.RespectCanCollide=true; shotRay.IgnoreWater=true
local function tickShots(dt,list)
 if #shots==0 then return end
 local excluded={folder}; for _,v in ipairs(list) do table.insert(excluded,v.c) end; shotRay.FilterDescendantsInstances=excluded
 for i=#shots,1,-1 do
  local s=shots[i]; s.age+=dt; local before=s.pos; local nextAt=before+s.vel*dt; local dead=s.age>(if s.kind=="spit" then 2 else 3)
  if s.kind=="direct" then s.vel-=V(0,80*dt,0) end
  if s.kind=="roll" then local g=ground(nextAt); if g then nextAt=V(nextAt.X,g.Y+2.8,nextAt.Z) else dead=true end end
  local seg=nextAt-before
    if seg.Magnitude>.01 and workspace:Raycast(before,seg,shotRay) then dead=true end
  for _,v in ipairs(list) do
   local d=v.root.Position-before; local along=math.clamp(d:Dot(unit(seg)),0,seg.Magnitude)
   if not dead and not s.hit[v.p] and (d-unit(seg)*along).Magnitude<(if s.kind=="spit" then 2.5 else 7.5) then
    s.hit[v.p]=true; hurt(v,s.kind,before,if s.kind=="spit" then 8 else 32); if s.kind~="roll" then dead=true end
   end
  end
  if dead then s.model:Destroy(); table.remove(shots,i)
  else
   s.pos=nextAt
   local rotation=if s.kind=="spit" then CFrame.Angles(0,0,s.age*8) else CFrame.Angles(s.age*9,0,0)
   s.model:PivotTo(CFrame.lookAt(nextAt,nextAt+s.dir)*rotation)
  end
 end
end
local function crossed(t,at) return e.prev<at and t>=at end
function B.tick(contexts,dt)
 if not e and (not data or not data.active) then return end
 local list=candidates(contexts)
 if not e then
  if data and data.active then local at=vec(data.active.p); local target=nearest(at,list,160); local g=target and ground(at); if g then spawn(data.active,g) end end
  return
 end
 local combatList=table.clone(list)
 if allyTargets then for _,v in ipairs(allyTargets()) do if v.layer=="surface" then table.insert(combatList,{p=v.p,c=v.char,root=v.root,h=v.hum,ally=true}) end end end
 tickShots(dt,combatList)
 local now=workspace:GetServerTimeNow(); local t=now-e.started; local id=e.clip
 local target,distance=nearest(e.pos,list,220)
 local rooted=(e.rootedUntil or 0)>os.clock() and (id=="idle" or id=="walk" or id=="charge")
 local beforeRoot=e.pos
 if id=="death" then
  if crossed(t,2.1) then audio("heavy",e.pos) end
  e.prev=t
  if t>=Motion.ById.death.duration then discard() end; return
 end
 if not target then
  e.record.p=arr(e.pos); dirty(); discard()
  return
 end
 e.cooldown=math.max(0,e.cooldown-dt); e.grabCooldown=math.max(0,e.grabCooldown-dt)
 if id=="emerge" then
  if t>=2.1 and not e.record.crater then
   e.record.crater=true; e.craterFrom=e.pos; if not workspace:GetAttribute("WeaponsLab") then Progress.crater(e.id,vec(e.record.origin),Chunk.entries()) end
   e.craterGoal=ground(e.pos) or e.pos; dirty()
  end
  if e.craterFrom and e.craterGoal then
   local u=math.clamp((t-2.1)/1.55,0,1); e.pos=e.craterFrom:Lerp(e.craterGoal,u*u*(3-2*u))
  end
  if crossed(t,3.85) then audio("kingRoar",e.pos) end
   if t>=4.8 then e.record.emerged=true; dirty(); clip("idle") end
 elseif id=="idle" then
  face(target.root.Position,dt)
  if t>=.65 then
   if e.hp<=e.max*.5 and not e.phase then e.phase=true; e.record.phase=true; dirty(); clip("phase")
   elseif distance>76 then clip("pursuit")
   elseif not e.opening then e.opening=true; e.record.opening=true; dirty(); clip("slam")
   elseif distance<14 and e.grabCooldown<=0 then e.grabCooldown=8; e.grabTarget=target; clip("grab")
   elseif e.phase and rng:NextNumber()<.62 then clip("charge")
   elseif e.cooldown<=0 then
    local tree=treeNear()
    if tree then e.tree=tree; local r=rng:NextNumber(); e.treeAttack=if e.rank==4 and r<.34 then "spit" elseif e.rank>=3 and r<.70 then "direct" else "roll"; clip("walk")
     local heading=unit(flat(target.root.Position-e.pos)); local right=V(-heading.Z,0,heading.X)
     e.walkHeading=heading; e.walkGoal=safeGoal(tree.model:GetPivot().Position-right*16-heading*7.5)
    else clip("slam") end
   else clip("slam") end
  end
 elseif id=="phase" or id=="roar" then if t>=1.15 then clip("idle") end
 elseif id=="slam" or id=="pursuit" then
  local high=id=="pursuit"
  local index=if high then 0 else math.min(2,math.floor(t/1.81))
  local phase=if high then t else t-index*1.81
  if (high and t<2.08) or (not high and t<5.43) then
   if e.jumpIndex~=index then
    e.jumpIndex=index; e.from=e.pos
    local aim=target.root.Position; if high then aim-=unit(flat(aim-e.pos))*12 end
    e.goal=safeGoal(aim); face(e.goal,dt); e.model:SetAttribute("LandingGoal",e.goal)
   end
   local start,finish=if high then .4 else .48,if high then 1.68 else 1.33
   if phase<start then face(e.goal,dt)
   elseif phase<=finish then
    local delta=flat(e.goal-e.from)
    if delta.Magnitude>.05 then e.dir=delta.Unit end
    e.pos=e.from:Lerp(e.goal,math.clamp((phase-start)/(finish-start),0,1))
   end
   local hitTime=(if high then 0 else index*1.81)+finish
   if crossed(t,hitTime) then e.pos=e.goal; audio("heavy",e.pos); area(combatList,if high then "pursuit" else "slam",e.goal,if high then 8.8 else 13.2,26) end
  end
  if t>=Motion.ById[id].duration then e.model:SetAttribute("LandingGoal",nil); clip("idle") end
 elseif id=="walk" then
  local tree=e.tree
  if not tree or not tree.model.Parent then e.cooldown=3; clip("idle")
  else
   local at=tree.model:GetPivot().Position
   local goal=e.walkGoal or safeGoal(at)
   local step=flat(goal-e.pos)
   if step.Magnitude>1.2 and t<3.6 then
    face(goal,dt)
    -- Do not slide sideways while turning; advance only as the facing aligns.
    if e.dir:Dot(step.Unit)>.86 then
     local g=ground(e.pos+step.Unit*math.min(step.Magnitude,14*dt))
     if g then e.pos=g end
    end
   else
    if flat(at-e.pos).Magnitude>30 then e.cooldown=3; clip("idle")
    else
     local direction=e.walkHeading or unit(flat(target.root.Position-e.pos))
     face(e.pos+direction*20,dt)
     if e.dir:Dot(direction)>.995 then clip(e.treeAttack); e.model:SetAttribute("TreeOrigin",at) end
    end
   end
  end
 elseif id=="roll" or id=="direct" or id=="spit" then
  if crossed(t,.62) then
   if not e.tree or not e.tree.model.Parent then e.cooldown=3; e.model:SetAttribute("TreeOrigin",nil); clip("idle"); setRoot(); return end
   cut(e.tree)
  end
  if id~="spit" and crossed(t,1.77) then
   local at=e.pos+e.dir*11+V(0,14,0)
   projectile(id,at,unit(flat(target.root.Position-at)),target.root.Position)
  elseif id=="spit" then
   for i=1,5 do if crossed(t,Motion.SpitFirst+(i-1)*Motion.SpitInterval) then local at=e.pos+e.dir*7+V(0,13,0); projectile("spit",at,unit(flat(target.root.Position-at)),target.root.Position) end end
  end
  if t>=Motion.ById[id].duration then e.cooldown=if id=="spit" then 9 else 8; e.model:SetAttribute("TreeOrigin",nil); clip("idle") end
 elseif id=="charge" then
  if t<.9 then face(target.root.Position,dt)
  elseif t<3.55 then
   local at=ground(e.pos+e.dir*34*dt)
   if at then e.pos=at end
   if (e.clearAt or 0)<now then
    e.clearAt=now+.12
    local count=0
    for x=math.floor(e.pos.X/64)-1,math.floor(e.pos.X/64)+1 do for z=math.floor(e.pos.Z/64)-1,math.floor(e.pos.Z/64)+1 do
     local entry=Chunk.entry(x,z)
     if entry and count<4 then
      for _,m in ipairs(entry.folder:GetChildren()) do
       if count<4 and m:IsA("Model") and m.Name:sub(1,5)=="Tree_" and not m:GetAttribute("AncestralTree") and not m:GetAttribute("JungleTree") and not m:GetAttribute("PlantedStage") and not m:GetAttribute("Falling") and flat(m:GetPivot().Position-e.pos).Magnitude<15.6 then
        cut({model=m,entry=entry}); count+=1
       end
      end
     end
    end end
   end
   for _,v in ipairs(combatList) do if not e.hitPlayers[v.p] and flat(v.root.Position-e.pos).Magnitude<16 and math.abs(v.root.Position.Y-e.pos.Y)<10 then e.hitPlayers[v.p]=hurt(v,"charge",e.pos,36) end end
  end
  if t>=4.7 then clip("idle") end
 elseif id=="grab" then
  if crossed(t,.22) then
   local v=e.grabTarget; e.grabTarget=nil
   local valid=v and v.root.Parent and v.p.Character==v.c and v.h.Health>0 and allowed(v.p) and v.p:GetAttribute("WildsLayer")=="surface" and v.p:GetAttribute("WildsGameMode")~="free" and not v.root.Anchored
   if valid then
    local delta=v.root.Position-e.pos; local horiz=flat(delta)
    local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={e.model,v.c}; q.IgnoreWater=true; q.RespectCanCollide=true
    local at=e.pos+V(0,3,0); local blocked=workspace:Raycast(at,v.root.Position-at,q)
    valid=horiz.Magnitude<14 and math.abs(delta.Y)<10 and (horiz.Magnitude<.1 or e.dir:Dot(horiz.Unit)>.65) and not blocked
   end
   if valid then e.grab=v; v.c:SetAttribute("WildsKingGrabbed",true); pcall(function() v.root:SetNetworkOwner(nil) end)
   else clip("grab_miss") end
  end
  if e.grab and t<.85 then
   local v=e.grab
   if v.root.Parent and v.p.Character==v.c and v.h.Health>0 and allowed(v.p) and v.p:GetAttribute("WildsLayer")=="surface" then
    v.root.AssemblyLinearVelocity=V(0,0,0); v.root.AssemblyAngularVelocity=V(0,0,0)
    v.root.CFrame=CFrame.new(e.pos+e.dir*10.6+V(0,1+12*math.clamp((t-.22)/.53,0,1),0))
   else releaseGrab(); clip("grab_miss") end
  elseif e.grab and crossed(t,.85) then
   local v=e.grab
   if v.root.Parent and v.p.Character==v.c and v.h.Health>0 and allowed(v.p) then hurt(v,"grab",e.pos,0); if v.h.Health>0 then v.root.AssemblyLinearVelocity=e.dir*50+V(0,68,0) end; releaseGrab()
   else releaseGrab(); clip("grab_miss") end
  end
  if e.clip=="grab" and t>=2 then releaseGrab(); clip("idle") end
 elseif id=="grab_miss" then
  if crossed(t,.20) then audio("mobSwing",e.pos) end
  if t>=Motion.ById.grab_miss.duration then clip("idle") end
 end
 if e.clip==id then e.prev=t end
 if rooted then e.pos=beforeRoot end
 e.record.p=arr(e.pos); setRoot()
end
function B.labSpawn(at)
 if e or data.active then return false end
 local rank=Difficulty.get(workspace:GetAttribute("WildsDifficulty")).rank
 local hp=HP[rank]
 local rec={id=Http:GenerateGUID(false),p=arr(at),origin=arr(at),hp=hp,max=hp,rank=rank,emerged=false,opening=false,phase=false}
 data.active=rec; spawn(rec,at); return true
end
function B.labClear() discard(); data.active=nil end
return B
