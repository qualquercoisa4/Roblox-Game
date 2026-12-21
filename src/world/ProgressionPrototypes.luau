-- Isolated Weapons Lab progression mechanics. All damage and mobility validated on server.
local RS=game:GetService("ReplicatedStorage")
local Items=require(RS:WaitForChild("Items"))
local Creatures=require(script.Parent:WaitForChild("Creatures"))
local P={}
local summons,grapples={},{}
local function get(p)
 local c=p.Character; local h=c and c:FindFirstChildOfClass("Humanoid")
 if not h or h.Health<=0 or p:GetAttribute("WildsTransition") then return end
 local r=c:FindFirstChild("HumanoidRootPart"); if r then return c,r,h end
end
local function selection(ctx)
 local inv=ctx and ctx.inventory; local s=inv and inv.slots[inv.selected]; return s and s.id
end
local function part(parent,name,size,color,material)
 local v=Instance.new("Part"); v.Name=name; v.Size=size; v.Color=color; v.Material=material; v.Anchored=true; v.CanCollide=false; v.CanTouch=false; v.CanQuery=false; v.CastShadow=false; v.Parent=parent; return v
end
local function query(c)
 local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; local list={c}
 local mobs=workspace:FindFirstChild("WildsCreatures"); if mobs then table.insert(list,mobs) end
 q.FilterDescendantsInstances=list; q.RespectCanCollide=true; q.IgnoreWater=true; return q
end
function P.projectile(orbs,p,c,at,dir,weapon,damage)
 if #orbs>=96 then return false end
 local frost=weapon=="frost_staff"; local cfg=Items.magicConfig(weapon)
 local model=Instance.new("Model"); model.Name=if frost then "FrostSnowball" else "AbyssSpore"
 local core=part(model,"Core",Vector3.one*(if frost then .44 else .36),if frost then Color3.fromRGB(238,249,255) else Color3.fromRGB(106,225,255),if frost then Enum.Material.Snow else Enum.Material.Neon)
 core.Shape=Enum.PartType.Ball; model.PrimaryPart=core
 local a=Instance.new("Attachment"); a.Position=Vector3.new(0,.16,0); a.Parent=core
 local b=Instance.new("Attachment"); b.Position=Vector3.new(0,-.16,0); b.Parent=core
 local trail=Instance.new("Trail"); trail.Attachment0=a; trail.Attachment1=b; trail.Lifetime=.13; trail.Color=ColorSequence.new(core.Color); trail.Transparency=NumberSequence.new(.22,1); trail.Parent=core
 model:PivotTo(CFrame.new(at)); model.Parent=workspace
 table.insert(orbs,{p=p,char=c,layer=p:GetAttribute("WildsLayer") or "surface",model=model,origin=at,pos=at,dir=dir.Unit,remaining=cfg.Range,hits=0,damage=damage,weapon=weapon,exclude={c,model}})
 return true
end
local function capacity(c) return math.clamp(1+math.floor(c:GetAttribute("WildsExtraMinions") or 0),1,8) end
local function clearSummon(p)
 local e=summons[p]; if not e then return end
 for _,v in ipairs(e.units) do v.model:Destroy() end; summons[p]=nil
end
local function sphere(at)
 local m=Instance.new("Model"); m.Name="AbyssOrbit"
 local cyan=Color3.fromRGB(107,233,255); local violet=Color3.fromRGB(179,102,255)
 local core=part(m,"Core",Vector3.one*.66,cyan,Enum.Material.Neon); core.Shape=Enum.PartType.Ball; m.PrimaryPart=core
 local shell=part(m,"CrystalShell",Vector3.one*.98,Color3.fromRGB(90,137,230),Enum.Material.Glass); shell.Shape=Enum.PartType.Ball; shell.Transparency=.5
 for i=0,5 do
  local a=i*math.pi/3
  local shard=part(m,"OrbitFacet",Vector3.new(.20,.66,.26),if i%2==0 then violet else cyan,if i%2==0 then Enum.Material.Neon else Enum.Material.Glass)
  shard.CFrame=CFrame.new(math.cos(a)*.67,.10*math.sin(a*2),math.sin(a)*.67)*CFrame.Angles(.35,a,.25)
 end
 for i=0,7 do
  local a=i*math.pi/4
  local gem=part(m,"Halo",Vector3.new(.16,.11,.26),if i%2==0 then violet else cyan,Enum.Material.Neon)
  gem.CFrame=CFrame.new(math.cos(a)*.97,.05,math.sin(a)*.97)*CFrame.Angles(0,-a,0)
 end
 local glow=Instance.new("PointLight"); glow.Name="AbyssGlow"; glow.Color=cyan; glow.Range=9; glow.Brightness=.75; glow.Shadows=false; glow.Parent=core
 local dust=Instance.new("ParticleEmitter"); dust.Name="AbyssMotes"; dust.Rate=5; dust.Lifetime=NumberRange.new(.35,.65); dust.Speed=NumberRange.new(.25,.8); dust.SpreadAngle=Vector2.new(180,180)
 dust.Color=ColorSequence.new(cyan,violet); dust.LightEmission=.85; dust.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.13),NumberSequenceKeypoint.new(1,0)})
 dust.Transparency=NumberSequence.new(.15,1); dust.Parent=core
 m:PivotTo(CFrame.new(at)); m.Parent=workspace; return m
end
function P.summon(p)
 local c,r=get(p); if not r then return false end
 local e=summons[p]; local layer=p:GetAttribute("WildsLayer") or "surface"
 if e and (e.char~=c or e.layer~=layer) then clearSummon(p); e=nil end
 if not e then e={char=c,layer=layer,units={},phase=0}; summons[p]=e end
 if #e.units>=capacity(c) then return false end
 table.insert(e.units,{model=sphere(r.Position+Vector3.new(3,1.5,0)),nextAt=os.clock()+.2}); return true
end
-- Only the server chooses the actual surface and allowed pull destination.
-- The owning client drives the avatar and renders the chain at simulation rate.
local grappleSerial=0
local function clearGrapple(p)
 local e=grapples[p]; if not e then return end; grapples[p]=nil
 if e.char.Parent then e.char:SetAttribute("WildsGrappled",false) end
end
function P.releaseGrapple(p,serial)
 local e=grapples[p]
 if e and (serial==nil or serial==e.serial) then clearGrapple(p); return true end
 return false
end
function P.grapple(p,aim)
 if grapples[p] then return P.releaseGrapple(p) end
 local c,r,h=get(p)
 if not r or r.Anchored or p:GetAttribute("WildsFlying") or c:GetAttribute("WildsKingGrabbed") then return false end
 if typeof(aim)~="Vector3" or aim.X~=aim.X or aim.Y~=aim.Y or aim.Z~=aim.Z or aim.Magnitude<.1 or aim.Magnitude>2 then return false end
 local cfg=Items.Grapple
 local q=query(c)
 local hit=workspace:Raycast(r.Position,aim.Unit*cfg.Range,q)
 if hit and hit.Instance:IsA("BasePart") and not hit.Instance.Anchored then hit=nil end
 local start=r.Position
 local anchor=if hit then hit.Position+hit.Normal*.12 else start+aim.Unit*cfg.Range
 local normal=if hit then hit.Normal else -aim.Unit
 local goal=nil
 if hit then
  local clearance=if normal.Y>.45 then (h.HipHeight+r.Size.Y*.5+.15)/math.max(normal.Y,.45)
    elseif normal.Y<-.45 then 3.0 else 2.1
  goal=hit.Position+normal*clearance
  local obstruct=workspace:Raycast(start,goal-start,q)
  if obstruct and obstruct.Distance<(goal-start).Magnitude-.25 then goal=nil end
 end
 local launch=workspace:GetServerTimeNow()
 local duration=math.max(.045,(anchor-start).Magnitude/cfg.ShotSpeed)
 grappleSerial+=1
 local serial=grappleSerial
 grapples[p]={char=c,root=r,serial=serial,hit=hit and hit.Instance,layer=p:GetAttribute("WildsLayer"),goal=goal,anchor=anchor,finish=launch+duration}
 c:SetAttribute("WildsHookStart",start)
 c:SetAttribute("WildsHookAnchor",anchor)
 c:SetAttribute("WildsHookNormal",normal)
 c:SetAttribute("WildsHookGoal",goal)
 c:SetAttribute("WildsHookShotAt",launch)
 c:SetAttribute("WildsHookHitAt",launch+duration)
 c:SetAttribute("WildsHookSerial",serial)
 c:SetAttribute("WildsGrappled",true)
 return true
end
function P.tickGrapples(contexts)
 local now=workspace:GetServerTimeNow()
 for p,e in pairs(grapples) do
  local c,r=get(p)
  if not r or c~=e.char or r.Anchored or selection(contexts[p])~="climbing_hook"
    or p:GetAttribute("WildsLayer")~=e.layer or p:GetAttribute("WildsFlying")
    or c:GetAttribute("WildsKingGrabbed") or (e.hit and not e.hit.Parent)
    or (r.Position-e.anchor).Magnitude>Items.Grapple.Range+18
    or (not e.goal and now>e.finish+.16) then clearGrapple(p)
  elseif e.goal and now>e.finish+1.8 and (r.Position-e.goal).Magnitude>8 then
   -- Release if blocked by intervening geometry, rather than pulling through it.
   clearGrapple(p)
  end
 end
end
function P.rubyFactor(ctx,c)
 if not ctx or not c or ctx.rubyChar~=c or (ctx.rubyUntil or 0)<=os.clock() then return 1 end
 return Items.rubyFactor(ctx.rubyStacks)
end
function P.pickRubyTarget(ctx,chosen,candidate)
 if ctx and candidate==ctx.rubyTarget then return candidate end
 return chosen or candidate
end
local function rubyVisual(c,stacks)
 c:SetAttribute("WildsRubyStacks",stacks)
 for _,name in ipairs({"WildsHeld","WildsHeldLeft"}) do
  local m=c:FindFirstChild(name); local light=m and m:FindFirstChild("RubyFrenzyGlow",true); if light then light.Brightness=.60+stacks*.15 end
 end
end
function P.rubyHit(ctx,c,target)
 if not ctx then return end
 if ctx.rubyChar~=c or ctx.rubyTarget~=target or (ctx.rubyUntil or 0)<=os.clock() then ctx.rubyStacks=0 end
 ctx.rubyChar=c; ctx.rubyTarget=target; ctx.rubyStacks=math.min(10,(ctx.rubyStacks or 0)+1); ctx.rubyUntil=os.clock()+2
 c:SetAttribute("WildsRubyUntil",workspace:GetServerTimeNow()+2); rubyVisual(c,ctx.rubyStacks)
end
function P.tick(contexts,orbs,dt)
 local now=os.clock()
 for p,ctx in pairs(contexts) do
  if ctx.rubyStacks and ctx.rubyStacks>0 and (p.Character~=ctx.rubyChar or selection(ctx)~="ruby_daggers" or (ctx.rubyUntil or 0)<=now) then
   ctx.rubyStacks=0; ctx.rubyTarget=nil; ctx.rubyUntil=0
   if p.Character then p.Character:SetAttribute("WildsRubyUntil",0); rubyVisual(p.Character,0) end
  end
 end
 for p,e in pairs(summons) do
  local c,r=get(p)
  if not r or c~=e.char or selection(contexts[p])~="abyss_staff" or (p:GetAttribute("WildsLayer") or "surface")~=e.layer then clearSummon(p); continue end
  while #e.units>capacity(c) do table.remove(e.units).model:Destroy() end
  e.phase=(e.phase+dt*1.5)%(math.pi*2)
  local q=query(c)
  for i,v in ipairs(e.units) do
   local a=e.phase+(i-1)*math.pi*2/#e.units
   local at=r.Position+Vector3.new(math.cos(a)*3.4,1.7+.22*math.sin(a*2),math.sin(a)*3.4)
   local obstruction=workspace:Raycast(r.Position,at-r.Position,q); if obstruction then at=obstruction.Position+obstruction.Normal*.45 end
   v.model:PivotTo(CFrame.new(at)*CFrame.Angles(0,-a*2,0))
   if now>=v.nextAt then
    local best,dist=nil,Items.AbyssSpore.Range
    for _,mob in pairs(Creatures.targets()) do
     if mob.hp>0 and not mob.invulnerable and mob.root.Parent and mob.layer==e.layer and mob.kind~="hare" and mob.kind~="penguin" then
      local aim=Creatures.aimPoint(mob,at); local delta=aim-at; local d=delta.Magnitude
      if d>.1 and d<dist and not workspace:Raycast(at,delta,q) then best,dist=delta,d end
     end
    end
    if best and P.projectile(orbs,p,c,at,best,"abyss_staff",Items.AbyssSpore.Damage) then v.nextAt=now+Items.AbyssSpore.Interval else v.nextAt=now+.15 end
   end
  end
 end
end
function P.remove(p) clearSummon(p); clearGrapple(p) end
function P.clear() for p in pairs(summons) do clearSummon(p) end; for p in pairs(grapples) do clearGrapple(p) end end
return P

