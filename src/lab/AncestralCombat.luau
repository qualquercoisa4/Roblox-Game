-- Server-owned ancestral attacks. All damage is attributed to the weapon at cast time.
local RS=game:GetService("ReplicatedStorage")
local Debris=game:GetService("Debris")
local Tween=game:GetService("TweenService")
local Creatures=require(script.Parent:WaitForChild("Creatures"))
local Achievements=require(script.Parent:WaitForChild("Achievements"))
local Items=require(RS:WaitForChild("Items"))
local R={}
local V=Vector3.new
local wood=Color3.fromRGB(137,91,52)
local bark=Color3.fromRGB(93,60,36)
local moss=Color3.fromRGB(83,117,46)
local glow=Color3.fromRGB(151,255,76)
local rng=Random.new()
local projectiles,summons,jumps={},{},{}
local canUse,feedback,groundEffect,emitSound
local folder
local function unit(d) return if d.Magnitude>.01 then d.Unit else V(0,0,-1) end
local function flat(d) return V(d.X,0,d.Z) end
local function layer(p) return p:GetAttribute("WildsLayer") or "surface" end
local function char(p)
 local c=p.Character; local h=c and c:FindFirstChildOfClass("Humanoid"); local root=c and c:FindFirstChild("HumanoidRootPart")
 if p.Parent and h and h.Health>0 and root and not p:GetAttribute("WildsTransition") and canUse(p) then return c,root,h end
end
local function ray(c,extra)
 local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances=if extra then {c,folder,extra} else {c,folder}; q.IgnoreWater=true; return q
end
local function part(parent,name,size,cf,color,mat)
 local p=Instance.new("Part"); p.Name=name; p.Size=size; p.CFrame=cf; p.Color=color; p.Material=mat or Enum.Material.Wood; p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; p.Parent=parent; return p
end
local function beam(parent,name,a,b,width,depth,color,mat)
 return part(parent,name,V(width,depth,(b-a).Magnitude+.02),CFrame.lookAt((a+b)*.5,b),color,mat)
end
local function valid(m,l)
 local e=Creatures.targets()[m]; return e and e.hp>0 and not e.invulnerable and e.root.Parent and e.layer==l and e or nil
end
local function clear(c,from,to,target)
 local d=to-from; if d.Magnitude<.01 then return true end
 local h=workspace:Raycast(from,d,ray(c)); return not h or (target and h.Instance:IsDescendantOf(target))
end
local function hit(p,m,amount,origin,weapon,rootTime)
 local c=char(p); local e=c and valid(m,layer(p)); if not e then return false end
 amount=Items.smasherDamage(amount,weapon,c:GetAttribute("WildsSmasherFactor"))
 local at=Creatures.aimPoint(e,origin); local hp=e.hp; local kind=e.kind
 if Creatures.hit(m,amount,origin,p,weapon) then
  local achievement=({ancestral_sword="ancestral_sword_hit",ancestral_fists="ancestral_fists_hit",tree_launcher="tree_launcher_hit",wooden_stakes="wooden_stakes_hit",rooter="rooter_hit",autoseeder="autoseeder_hit"})[weapon]
  if achievement then Achievements.record(p,achievement) end
  if rootTime and e.hp>0 then e.rootedUntil=math.max(e.rootedUntil or 0,os.clock()+rootTime) end
  feedback(p,{{at=at,amount=math.min(amount,hp),dead=hp<=amount,kind=kind}})
  return true
 end
 return false
end
local function trail(p,color)
 local a=Instance.new("Attachment"); a.Position=V(0,.2,0); a.Parent=p
 local b=Instance.new("Attachment"); b.Position=V(0,-.2,0); b.Parent=p
 local t=Instance.new("Trail"); t.Attachment0=a; t.Attachment1=b; t.Lifetime=.14; t.Color=ColorSequence.new(color); t.Transparency=NumberSequence.new(.15,1); t.FaceCamera=true; t.Parent=p
end
local function projectile(p,at,dir,kind,damage,weapon,exclude)
 if #projectiles>=120 then return end
 local c=char(p); if not c then return end
 local size=if kind=="log" then V(.92,.92,1.75) elseif kind=="king_chip" then V(.78,.68,1.3) elseif kind=="spore" then V(.40,.40,.55) else V(.15,.19,.63)
 local model=part(folder,"Ancestral_"..kind,size,CFrame.lookAt(at,at+dir),if kind=="spore" then glow else wood,if kind=="spore" then Enum.Material.Neon else Enum.Material.Wood)
 if kind=="log" then
  for _,x in ipairs({-.32,.32}) do local p=part(model,"Bark",V(.22,.98,1.65),model.CFrame*CFrame.new(x,0,0),bark); p.Anchored=false; local w=Instance.new("WeldConstraint"); w.Part0=model; w.Part1=p; w.Parent=p; p.Massless=true end
 end
 trail(model,if kind=="spore" then glow else Color3.fromRGB(207,165,95))
 local speed=if kind=="log" then 92 elseif kind=="king_chip" then 88 elseif kind=="spore" then 64 else 62
 table.insert(projectiles,{p=p,c=c,l=layer(p),part=model,pos=at,vel=dir*speed,life=if kind=="splinter" then .28 else 1.4,kind=kind,damage=damage,weapon=weapon,exclude=exclude})
end
local function splinters(p,at,count,damage,weapon,exclude)
 for i=1,count do
  local a=rng:NextNumber(0,math.pi*2); local y=rng:NextNumber(-.12,.36)
  projectile(p,at,V(math.cos(a),y,math.sin(a)).Unit,"splinter",damage,weapon,exclude)
 end
end
function R.sword(p,origin,dir)
 if #projectiles>=120 or not char(p) then return end
 projectile(p,origin+dir*1.5,dir,"king_chip",28,"ancestral_sword")
 emitSound("ancestralChip",origin)
end
function R.stakes(p,at,target)
 if #projectiles>=120 or not char(p) then return end
 splinters(p,at,3,6,"wooden_stakes",target); emitSound("stakeBurst",at)
end
local function rootFx(at)
 local m=Instance.new("Folder"); m.Name="RooterBurst"; m.Parent=folder
 for i=1,7 do
  local a=i*math.pi*2/7; local d=V(math.cos(a),0,math.sin(a))
  local a0=at+d*4; local b=a0+d*-.85+V(0,2.1,0); local c=b+d*-1.25+V(0,1.7,0)
  for _,points in ipairs({{a0,b},{b,c}}) do
   local x,y=points[1],points[2]; local r=beam(m,"Root",x,y,.47,.49,bark)
   local endCf=r.CFrame; r.CFrame-=V(0,3.3,0)
   Tween:Create(r,TweenInfo.new(.15,Enum.EasingStyle.Quad),{CFrame=endCf}):Play()
   local sap=beam(m,"Sap",x+V(0,.15,0),y+V(0,.15,0),.09,.10,glow,Enum.Material.Neon); local endSap=sap.CFrame; sap.CFrame-=V(0,3.3,0); Tween:Create(sap,TweenInfo.new(.15),{CFrame=endSap}):Play()
  end
 end
 task.delay(.52,function() if m.Parent then for _,p in ipairs(m:GetChildren()) do Tween:Create(p,TweenInfo.new(.22),{Transparency=1,CFrame=p.CFrame-V(0,1,0)}):Play() end end end)
 Debris:AddItem(m,.82)
end
local function area(p,at,radius,weapon,damage,outer,rootTime)
 local c=char(p); if not c then return end
 local hits=0
 for m,e in pairs(Creatures.targets()) do
  local v=valid(m,layer(p))
  if v then local pos=Creatures.aimPoint(v,at); local d=flat(pos-at).Magnitude
   if d<=radius and math.abs(pos.Y-at.Y)<9 and clear(c,at+V(0,.8,0),pos,m) then
    hit(p,m,if outer and d>4.5 then outer else damage,at,weapon,rootTime); hits+=1
    if hits>=30 then break end
   end
  end
 end
end
function R.rooter(p,dir)
 local c,hr=char(p); if not hr then return false end
 local origin=hr.Position+V(0,1.1,0); local q=ray(c)
 local aim=workspace:Raycast(origin,dir*65,q)
 local at=if aim then aim.Position else origin+dir*math.min(38,65)
 -- Surface point may be the body of an enemy; find the floor below it.
 local floorRay=RaycastParams.new(); floorRay.FilterType=Enum.RaycastFilterType.Exclude; floorRay.FilterDescendantsInstances={c,folder,workspace:FindFirstChild("WildsCreatures") or folder}; floorRay.RespectCanCollide=true; floorRay.IgnoreWater=true
 local floor=workspace:Raycast(at+V(0,4,0),V(0,-22,0),floorRay)
 if not floor or floor.Normal.Y<.4 then return false end
 at=floor.Position
 if (at-origin).Magnitude>70 then return false end
 emitSound("rootCast",origin)
 rootFx(at); emitSound("rootBurst",at)
 area(p,at,9,"rooter",24,nil,.5)
 return true
end
function R.launcher(p,dir)
 local c,hr=char(p); if not hr or #projectiles>=120 then return false end
 projectile(p,hr.Position+V(0,1.1,0)+dir*1.1,dir,"log",30,"tree_launcher")
 emitSound("treeLaunch",hr.Position)
 c:SetAttribute("WildsCrossbowAim",dir); c:SetAttribute("WildsCrossbowFireAt",workspace:GetServerTimeNow())
 return true
end
function R.fists(p,dir)
 local c,hr,h=char(p); if not hr or jumps[p] or h.FloorMaterial==Enum.Material.Air or p:GetAttribute("WildsFlying") then return false end
 local flatDir=unit(flat(dir)); local state={c=c,l=layer(p),start=os.clock(),air=false,from=hr.Position}
 jumps[p]=state
 pcall(function() hr:SetNetworkOwner(nil) end)
 state.root=hr
 c:SetAttribute("WildsFistsFallAt",nil); c:SetAttribute("WildsFistsImpactAt",nil)
 c:SetAttribute("WildsMaulAt",workspace:GetServerTimeNow()); c:SetAttribute("WildsMaulDuration",.75); c:SetAttribute("WildsMaulAim",flatDir)
 h:ChangeState(Enum.HumanoidStateType.Jumping)
 hr.AssemblyLinearVelocity=flatDir*25+V(0,47,0)
 return true
end
local function makeMinion(at)
 local m=Instance.new("Model"); m.Name="AncestralTreeWarrior"
 -- Deliver the complete rest pose together for the decorative client rig.
 m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
 m:SetAttribute("SproutAt",workspace:GetServerTimeNow())
 local root=part(m,"Pivot",V(.1,.1,.1),CFrame.new(at),bark); root.Transparency=1; m.PrimaryPart=root
 local function box(n,x,y,z,sx,sy,sz,col,mat,rz)
  return part(m,n,V(sx,sy,sz),CFrame.new(at+V(x,y,z))*CFrame.Angles(0,0,rz or 0),col,mat)
 end
 box("Trunk",0,1.16,0,1.14,1.66,.90,wood)
 box("Heart",0,1.39,-.48,.36,.44,.12,glow,Enum.Material.Neon)
 box("Head",0,2.30,0,1.08,.83,.92,bark)
 for _,s in ipairs({-1,1}) do
  box("Eye",s*.24,2.33,-.49,.15,.16,.08,glow,Enum.Material.Neon)
  box("Bough",s*.82,1.51,0,.55,.95,.56,wood,nil,s*.23)
  box("Fist",s*1.03,1.06,-.09,.69,.66,.74,bark)
  box("Leg",s*.38,.38,0,.47,.76,.51,bark,nil,s*.06)
  box("RootFoot",s*.43,.12,-.18,.61,.30,.83,wood)
  box("Leaf",s*.39,2.77,0,.90,.55,.97,moss,Enum.Material.LeafyGrass,s*.21)
 end
 box("Crown",0,3.05,.09,1.15,.52,1.06,Color3.fromRGB(113,143,55),Enum.Material.LeafyGrass)
 m.Parent=folder; return m
end
local function unmark(e,i)
 local mark=table.remove(e.marks,i); if mark and mark.highlight then mark.highlight:Destroy() end
end
local function dismissExtra(e)
 if e and e.second then e.second.model:Destroy();e.second=nil end
 if e and e.extra then e.extra.model:Destroy(); e.extra=nil end end
local function dismiss(p)
 local e=summons[p]; if not e then return end
 dismissExtra(e)
 for i=#e.marks,1,-1 do unmark(e,i) end
 e.model:Destroy(); summons[p]=nil
end
function R.summon(p,target,dir)
 local c,hr=char(p); if not hr then return false end
 local e=summons[p]; if e and (e.c~=c or e.l~=layer(p)) then dismiss(p); e=nil end
 if not e then
  local count=0; for _ in pairs(summons) do count+=1 end; if count>=20 then return false end
  local at=hr.Position+hr.CFrame.RightVector*3-V(0,2.6,0)
  local g=workspace:Raycast(at+V(0,4,0),V(0,-10,0),ray(c)); if g then at=g.Position end
  e={c=c,l=layer(p),model=makeMinion(at),pos=at,marks={},next=0,seek=0,serial=0}; summons[p]=e
 end
 local origin=hr.Position+V(0,1,0); local choice,score=nil,math.huge
 for m,v in pairs(Creatures.targets()) do
  if valid(m,e.l) and v.kind~="hare" and v.kind~="penguin" then
   local d=Creatures.aimPoint(v,origin)-origin; local along=d:Dot(dir); local miss=(d-dir*along).Magnitude
   if along>0 and d.Magnitude<75 and (miss<math.max(4,along*.1) or m==target and d.Unit:Dot(dir)>.8) and clear(c,origin,Creatures.aimPoint(v,origin),m) then
    local n=miss*2+along*.025-(if m==target then 4 else 0); if n<score then choice,score=m,n end
   end
  end
 end
 if choice then
  local exists=false; for _,mark in ipairs(e.marks) do if mark.target==choice then exists=true end end
  if not exists then
   if #e.marks>=3 then unmark(e,1) end
   local hi=Instance.new("Highlight"); hi.Name="AutoseederMark"; hi.Adornee=choice; hi.DepthMode=Enum.HighlightDepthMode.Occluded; hi.FillColor=glow; hi.FillTransparency=.85; hi.OutlineColor=glow; hi.Parent=e.model
   table.insert(e.marks,{target=choice,highlight=hi})
   if #e.marks==3 then Achievements.record(p,"autoseeder_three") end
  end
 end
 c:SetAttribute("WildsBeeCastAt",workspace:GetServerTimeNow()); return true
end
local function marked(e,m)
 for _,v in ipairs(e.marks) do if v.target==m then return true end end
 return false
end
local function tickMinions(dt,contexts)
 local now=os.clock()
 local function tickOne(p,e,c,hr)
  if (e.pos-hr.Position).Magnitude>65 then e.pos=hr.Position+hr.CFrame.RightVector*(if e.bonus then -4 else 4)-V(0,2.5,0) end
  for i=#e.marks,1,-1 do local v=valid(e.marks[i].target,e.l); if not v or (v.root.Position-hr.Position).Magnitude>90 then unmark(e,i) end end
  if now>=e.seek then
   e.seek=now+.20; local best,bestScore=nil,math.huge
   for m,v in pairs(Creatures.targets()) do
    if valid(m,e.l) and v.kind~="hare" and v.kind~="penguin" then
     local d=(Creatures.aimPoint(v,e.pos)-hr.Position).Magnitude
     if d<50 then local score=d-(if marked(e,m) then 65 else 0); if score<bestScore then best,bestScore=m,score end end
    end
   end
   e.target=best
  end
  local v=valid(e.target,e.l)
  local target=if v then Creatures.aimPoint(v,e.pos+V(0,1,0)) elseif e.third then hr.Position-hr.CFrame.LookVector*5 else hr.Position+hr.CFrame.RightVector*(if e.bonus then -3 else 3)
  local delta=flat(target-e.pos); local direction=unit(delta)
  local goal=target
  if v then
   local front=unit(flat(hr.Position-target)); local angle=if e.third then 0 elseif e.bonus then -.75 else .75
   local approach=V(front.X*math.cos(angle)-front.Z*math.sin(angle),0,front.X*math.sin(angle)+front.Z*math.cos(angle))
   goal=target+approach*3.5
  end
  local travel=flat(goal-e.pos)
  if travel.Magnitude>(if v then .75 else 3.5) then
   local nextAt=e.pos+unit(travel)*math.min(travel.Magnitude,17*dt)
   local q=ray(c); q.RespectCanCollide=true
   local wall=workspace:Raycast(e.pos+V(0,1.3,0),nextAt-e.pos,q)
   local floor=workspace:Raycast(nextAt+V(0,5,0),V(0,-12,0),q)
   if floor and not wall then e.pos=floor.Position end
  end
  local cf=CFrame.lookAt(e.pos,e.pos+direction)
  e.model:PivotTo(cf)
  if v and now>=e.next and delta.Magnitude<30 and clear(c,e.pos+V(0,1.8,0),target,e.target) then
   e.next=now+.85; e.serial+=1
   local boosted=if marked(e,e.target) then 1.3 else 1
   if delta.Magnitude<5.5 and math.abs(target.Y-e.pos.Y)<6 and e.serial%2==1 then
    e.model:SetAttribute("PunchAt",workspace:GetServerTimeNow())
    hit(p,e.target,18*boosted,e.pos,"autoseeder")
   else
    e.model:SetAttribute("SporeAt",workspace:GetServerTimeNow())
    local at=e.pos+V(0,2.1,0)
    projectile(p,at,unit(target-at),"spore",13*boosted,"autoseeder"); emitSound("sporeShot",at)
   end
  end
 end
 for p,e in pairs(summons) do
  local ctx=contexts[p]; local c,hr=char(p); local slot=ctx and ctx.inventory.slots[ctx.inventory.selected]
  if not hr or c~=e.c or e.l~=layer(p) or not slot or slot.id~="autoseeder" then dismiss(p); continue end
  if (c:GetAttribute("WildsExtraMinions") or 0)>1 then
   if not e.second then local at=hr.Position-hr.CFrame.LookVector*5-V(0,2.5,0); e.second={c=c,l=e.l,model=makeMinion(at),pos=at,marks={},next=now+.42,seek=0,serial=1,bonus=true,third=true} end
   tickOne(p,e.second,c,hr)
  elseif e.second then e.second.model:Destroy();e.second=nil end
  if (c:GetAttribute("WildsExtraMinions") or 0)>0 then
   if not e.extra then local at=hr.Position-hr.CFrame.RightVector*3-V(0,2.5,0); e.extra={c=c,l=e.l,model=makeMinion(at),pos=at,marks={},next=now+.42,seek=0,serial=1,bonus=true} end
   tickOne(p,e.extra,c,hr)
  else dismissExtra(e) end
  tickOne(p,e,c,hr)
  if e.extra then
   local diff=flat(e.extra.pos-e.pos); local gap=3.4
   if diff.Magnitude<gap then
    local dir=if diff.Magnitude>.05 then diff.Unit else -hr.CFrame.RightVector
    local push=math.min((gap-diff.Magnitude)*.5,dt*9); local q=ray(c); q.RespectCanCollide=true
    for _,entry in ipairs({{e,-dir},{e.extra,dir}}) do
     local unit,d=entry[1],entry[2]; local step=d*push; local nextAt=unit.pos+step
     local wall=workspace:Raycast(unit.pos+V(0,1.3,0),step,q); local ground=workspace:Raycast(nextAt+V(0,5,0),V(0,-12,0),q)
     if not wall and ground and ground.Normal.Y>.48 then unit.pos=ground.Position; unit.model:PivotTo(CFrame.lookAt(unit.pos,unit.pos+unit.model:GetPivot().LookVector)) end
    end
   end
  end
 end
end
function R.init(allowed,report,wave,sound)
 canUse=allowed; feedback=report; groundEffect=wave; emitSound=sound
 folder=Instance.new("Folder"); folder.Name="AncestralEffects"; folder.Parent=workspace
end
local function endJump(p)
 local j=jumps[p]; if j and j.root and j.root.Parent and not j.root.Anchored then pcall(function() j.root:SetNetworkOwnershipAuto() end) end
 jumps[p]=nil
end
function R.remove(p) dismiss(p); endJump(p) end
function R.tick(dt,contexts)
 for i=#projectiles,1,-1 do
  local a=projectiles[i]; a.life-=dt
  local c=char(a.p); local dead=not c or c~=a.c or a.l~=layer(a.p)
  if not dead then
   local delta=a.vel*dt; local q=ray(c,a.exclude)
   local h=workspace:Spherecast(a.pos,if a.kind=="log" then .45 elseif a.kind=="king_chip" then .32 else .12,delta,q)
   if h then
    local node=h.Instance; local mob
    while node and node~=workspace do if Creatures.targets()[node] then mob=node; break end; node=node.Parent end
    if mob and mob~=a.exclude then hit(a.p,mob,a.damage,a.pos,a.weapon) end
    if a.kind=="log" then splinters(a.p,h.Position-unit(delta)*.20,6,8,a.weapon,mob); emitSound("treeSplinter",h.Position) end
    dead=true
   elseif a.life<=0 then
    if a.kind=="log" then splinters(a.p,a.pos,6,8,a.weapon,nil); emitSound("treeSplinter",a.pos) end
    dead=true
   else
    a.pos+=delta; a.vel-=V(0,(if a.kind=="log" then 24 else 8)*dt,0); a.part.CFrame=CFrame.lookAt(a.pos,a.pos+a.vel)
   end
  end
  if dead then a.part:Destroy(); table.remove(projectiles,i) end
 end
 for p,j in pairs(jumps) do
  local c,hr,h=char(p)
  if not hr or c~=j.c or layer(p)~=j.l or p:GetAttribute("WildsFlying") or (hr.Position-j.from).Magnitude>45 or os.clock()-j.start>2.5 then endJump(p)
  else
   if h.FloorMaterial==Enum.Material.Air then
    j.air=true
    if not j.descending and os.clock()-j.start>.10 and hr.AssemblyLinearVelocity.Y<=3 then j.descending=true; c:SetAttribute("WildsFistsFallAt",workspace:GetServerTimeNow()) end
   elseif j.air and os.clock()-j.start>.18 then
    endJump(p); local q=ray(c); q.RespectCanCollide=true
    local floor=workspace:Raycast(hr.Position,V(0,-9,0),q)
    if floor then c:SetAttribute("WildsFistsImpactAt",workspace:GetServerTimeNow()); local at=floor.Position+V(0,.12,0); groundEffect(at); area(p,at,20,"ancestral_fists",40,20) end
   end
  end
 end
 tickMinions(dt,contexts)
end
return R
