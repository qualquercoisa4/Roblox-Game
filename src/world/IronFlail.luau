-- Server owns the charge, cast, outbound sweep, recall and cooldown.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Items=require(RS.Items)
local Creatures=require(script.Parent.Creatures)
local F={}
local cfg=Items.Flail
local states,cooldowns={},{}
local valid,feedback,sound
local function stamp() return workspace:GetServerTimeNow() end
local function attr(c,k,v) if c and c.Parent then c:SetAttribute("WildsFlail"..k,v) end end
local function reset(c)
 attr(c,"Phase",nil)
 for _,k in ipairs({"UseFactor","ChargeAt","ReleaseAt","OutAt","OutDuration","Origin","Direction","Range","ImpactAt","ImpactPoint","ReturnDuration","ReturnAt","ReadyAt","SplashAt","SplashPoint"}) do attr(c,k,nil) end
end
local function root(p)
 local c=p.Character; local r=c and c:FindFirstChild("HumanoidRootPart"); local h=c and c:FindFirstChildOfClass("Humanoid")
 if r and h and h.Health>0 then return r,c end
end
local function phase(e,name) e.phase=name; attr(e.char,"Phase",name) end
function F.init(v,f,s) valid,feedback,sound=v,f,s end
function F.busy(p) return states[p]~=nil end
function F.charging(p) local e=states[p]; return e~=nil and (e.phase=="charge" or e.phase=="cast") end
function F.clear(p)
 local e=states[p]; if not e then return end
 if (e.phase=="charge" and e.nextSpin) or e.phase=="cast" or e.phase=="out" or e.phase=="return" then cooldowns[p]=math.max(cooldowns[p] or 0,stamp()+cfg.Recovery/e.useFactor) end
 reset(e.char); states[p]=nil
end
function F.cancelCharge(p) local e=states[p]; if e and e.phase=="charge" then F.clear(p) end end
function F.begin(p)
 if not valid(p) or states[p] or stamp()<(cooldowns[p] or 0) then return false end
 local r,c=root(p); if not r then return false end
 reset(c); local t=stamp()
 local e={char=c,start=t,useFactor=c:GetAttribute("WildsUseFactor") or 1}; states[p]=e; attr(c,"UseFactor",e.useFactor); attr(c,"ChargeAt",t); phase(e,"charge")
 return true
end
function F.release(p,direction)
 local e=states[p]; if not e or e.phase~="charge" or not valid(p) then return false end
 local r,c=root(p); if not r or c~=e.char then F.clear(p); return false end
 local t=stamp()
 if t-e.start<cfg.MinHold/e.useFactor then F.clear(p); return false end
 if typeof(direction)~="Vector3" or direction.X~=direction.X or direction.Y~=direction.Y or direction.Z~=direction.Z or direction.Magnitude<.1 or direction.Magnitude>2 then F.clear(p); return false end
 local dir=direction.Unit
 local flat=Vector3.new(dir.X,0,dir.Z)
 if flat.Magnitude<.05 then flat=Vector3.new(r.CFrame.LookVector.X,0,r.CFrame.LookVector.Z) end
 if flat.Magnitude<.05 then flat=Vector3.new(0,0,-1) end
 -- The head travels at combat height, not straight into the floor when the camera looks down.
 dir=(flat.Unit+Vector3.yAxis*math.clamp(dir.Y/math.max(flat.Magnitude,.1),-.025,.65)).Unit
 e.release=t; e.outAt=t+cfg.CastTime/e.useFactor; e.dir=dir; e.range=Items.flailRange((t-e.start)*e.useFactor); e.outDuration=Items.flailOutTime(e.range); e.distance=0
 attr(c,"Direction",dir); attr(c,"Range",e.range); attr(c,"ReleaseAt",t); attr(c,"OutAt",e.outAt); attr(c,"OutDuration",e.outDuration)
 phase(e,"cast")
 return true
end
local function beginOut(p,e,r,now)
 e.origin=r.Position+Vector3.new(0,-.35,0); e.outAt=now
 local exclude={}
 for _,who in ipairs(Players:GetPlayers()) do if who.Character then table.insert(exclude,who.Character) end end
 local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances=exclude; q.RespectCanCollide=true; q.IgnoreWater=true; e.query=q
 local layer=p:GetAttribute("WildsLayer") or "surface"
 local roots={}
 local bestDir,bestScore=nil,math.huge
 for _,v in pairs(Creatures.targets()) do
  if v.hp>0 and not v.invulnerable and v.layer==layer and v.root and v.root.Parent and v.root.CanQuery then
   table.insert(roots,v.root)
   local at=Creatures.aimPoint(v,e.origin)
   local delta=at-e.origin; local distance=delta.Magnitude
   if distance>.05 then
    local direction=delta.Unit
    local score=Items.flailAimScore(e.dir:Dot(direction),distance,e.range)
    if score and score<bestScore and not workspace:Raycast(e.origin,delta,q) then
     bestScore=score; bestDir=direction
    end
   end
  end
 end
 if bestDir then e.dir=bestDir end
 -- A more forgiving creature-only sweep does not enlarge the physical
 -- collision radius against walls, ground or trees.
 local mobQuery=RaycastParams.new(); mobQuery.FilterType=Enum.RaycastFilterType.Include; mobQuery.FilterDescendantsInstances=roots; mobQuery.IgnoreWater=true
 e.mobQuery=mobQuery; e.hasTargets=#roots>0
 attr(e.char,"Direction",e.dir); attr(e.char,"Origin",e.origin); attr(e.char,"OutAt",now); phase(e,"out")
 sound("mobSwing",e.origin)
end
local function damageMob(p,model,damage,origin,at)
 damage=Items.smasherDamage(damage,"iron_flail",p.Character and p.Character:GetAttribute("WildsSmasherFactor"))
 local v=Creatures.targets()[model]
 if not v or v.hp<=0 or v.invulnerable or v.layer~=(p:GetAttribute("WildsLayer") or "surface") then return false end
 local before,kind=v.hp,v.kind
 if Creatures.hit(model,damage,origin,p,"iron_flail") then
  feedback(p,at,math.min(before,damage),before<=damage,kind)
  return true
 end
 return false
end
local function splash(p,e,point,direct,t)
 -- The primary target is never hit twice. Only the nearest three exposed
 -- secondary targets take half-strength splash and existing creature knockback.
 attr(e.char,"SplashPoint",point); attr(e.char,"SplashAt",t)
 local targets=Creatures.targets()
 local layer=p:GetAttribute("WildsLayer") or "surface"
 local exclude={}
 for _,who in ipairs(Players:GetPlayers()) do if who.Character then table.insert(exclude,who.Character) end end
 local folder=workspace:FindFirstChild("WildsCreatures"); if folder then table.insert(exclude,folder) end
 local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances=exclude; q.RespectCanCollide=true; q.IgnoreWater=true
 local candidates={}
 for model,v in pairs(targets) do
  if model~=direct and v.hp>0 and not v.invulnerable and v.layer==layer and v.root and v.root.Parent then
   local at=Creatures.aimPoint(v,point)
   local delta=at-point
   local distance=delta.Magnitude
   if distance<=cfg.SplashRadius then table.insert(candidates,{model=model,at=at,distance=distance}) end
  end
 end
 table.sort(candidates,function(a,b) return a.distance<b.distance end)
 local count=0
 for _,candidate in ipairs(candidates) do
  local delta=candidate.at-point
  if delta.Magnitude<.05 or not workspace:Raycast(point,delta,q) then
   if damageMob(p,candidate.model,cfg.SplashDamage,point,candidate.at) then count+=1; if count>=cfg.SplashTargets then break end end
  end
 end
 -- The heavy SFX key also launches the Abissalite maul crystal shockwave.
 -- Use a separate, ordinary physical impact sound; the flail has its own VFX.
 sound("stoneHit",point)
end
local function impact(p,e,point,t,r)
 e.impact=point; e.impactAt=t; e.returnDuration=Items.flailReturnTime((point-r.Position).Magnitude)
 attr(e.char,"ImpactPoint",point); attr(e.char,"ImpactAt",t); attr(e.char,"ReturnDuration",e.returnDuration)
 phase(e,"return")
end
function F.tick()
 local now=stamp()
 for p,e in pairs(states) do
  local r,c=root(p)
  if not r or c~=e.char or not valid(p) then F.clear(p); continue end
  if e.phase=="charge" then
   if now-e.start>25 then F.clear(p); continue end
   -- One server pulse per sweep window, independent of frame rate.
   if now>=(e.nextSpin or e.start+.3) then
    e.nextSpin=now+cfg.SpinInterval
    local origin=r.Position
    local q=RaycastParams.new()
    q.FilterDescendantsInstances={c,workspace:FindFirstChild("WildsCreatures")}
    q.IgnoreWater=true; q.RespectCanCollide=true
    local radius=3.6+.9*Items.flailProgress((now-e.start)*e.useFactor)+cfg.HitRadius
    for model,v in pairs(Creatures.targets()) do
     if v.layer~=(p:GetAttribute("WildsLayer") or "surface") or v.hp<=0 or v.invulnerable or not v.root or not v.root.Parent or not v.root.CanQuery then continue end
     local at=Creatures.aimPoint(v,origin)
     local delta=at-origin
     if delta.Magnitude<=radius and (delta.Magnitude<.01 or not workspace:Raycast(origin,delta,q)) then
      damageMob(p,model,cfg.SpinDamage,origin,at)
     end
    end
   end
  elseif e.phase=="cast" then
   if now>=e.outAt then beginOut(p,e,r,now) end
  elseif e.phase=="out" then
   local distance=e.range*math.clamp((now-e.outAt)/e.outDuration,0,1)
   local step=distance-e.distance
   if step<=0 then continue end
   local from=e.origin+e.dir*e.distance
   local wall=workspace:Spherecast(from,cfg.Radius,e.dir*step,e.query)
   local mobHit=if e.hasTargets then workspace:Spherecast(from,cfg.HitRadius,e.dir*step,e.mobQuery) else nil
   local hit=if mobHit and (not wall or mobHit.Distance<wall.Distance) then mobHit else wall
   if hit then
    local point=from+e.dir*hit.Distance
    local node=hit.Instance; local mob
    while node and node~=workspace do if Creatures.targets()[node] then mob=node; break end; node=node.Parent end
    if mob then damageMob(p,mob,cfg.Damage,e.origin,hit.Position) end
    splash(p,e,point,mob,now)
    impact(p,e,point,now,r)
   elseif distance>=e.range then impact(p,e,e.origin+e.dir*e.range,now,r)
   else e.distance=distance end
  elseif e.phase=="return" then
   if now-e.impactAt>=e.returnDuration then
    e.finish=now; cooldowns[p]=now+cfg.Recovery/e.useFactor
    attr(c,"ReturnAt",now); attr(c,"ReadyAt",cooldowns[p]); phase(e,"recover")
   end
  elseif e.phase=="recover" and now>=cooldowns[p] then F.clear(p) end
 end
end
Players.PlayerRemoving:Connect(function(p) F.clear(p); cooldowns[p]=nil end)
return F

