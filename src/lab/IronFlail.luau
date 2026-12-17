-- Server-authoritative telescoping flail. Only the outward head can deal damage.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Items=require(RS.Items)
local Creatures=require(script.Parent.Creatures)
local F={}
local cfg=Items.Flail
local states,cooldowns={},{}
local valid,feedback,sound
local function stamp() return workspace:GetServerTimeNow() end
local function attr(c,k,v) if c and c.Parent then c:SetAttribute(k,v) end end
local function reset(c)
 for _,k in ipairs({"ChargeAt","ReleaseAt","Origin","Direction","Range","ImpactAt","ImpactPoint","ReturnAt"}) do attr(c,"WildsFlail"..k,nil) end
end
local function root(p)
 local c=p.Character; local r=c and c:FindFirstChild("HumanoidRootPart"); local h=c and c:FindFirstChildOfClass("Humanoid")
 if r and h and h.Health>0 then return r,c end
end
function F.init(v,f,s) valid,feedback,sound=v,f,s end
function F.busy(p) return states[p]~=nil end
function F.charging(p) return states[p]~=nil and states[p].phase=="charge" end
function F.clear(p)
 local e=states[p]; if e then if e.phase=="out" or e.phase=="return" then cooldowns[p]=math.max(cooldowns[p] or 0,stamp()+cfg.Recovery) end; reset(e.char); states[p]=nil end
end
function F.cancelCharge(p) if F.charging(p) then F.clear(p) end end
function F.begin(p)
 if not valid(p) or states[p] or stamp()<(cooldowns[p] or 0) then return false end
 local r,c=root(p); if not r then return false end
 reset(c); local t=stamp()
 states[p]={char=c,phase="charge",start=t}; attr(c,"WildsFlailChargeAt",t)
 return true
end
function F.release(p,direction)
 local e=states[p]; if not e or e.phase~="charge" or not valid(p) then return false end
 local r,c=root(p); if not r or c~=e.char then F.clear(p); return false end
 if typeof(direction)~="Vector3" or direction.X~=direction.X or direction.Y~=direction.Y or direction.Z~=direction.Z or direction.Magnitude<.1 or direction.Magnitude>2 then F.clear(p); return false end
 local dir=direction.Unit
 local horizontal=Vector3.new(dir.X,0,dir.Z); if horizontal.Magnitude<.05 then horizontal=Vector3.new(r.CFrame.LookVector.X,0,r.CFrame.LookVector.Z) end
 dir=(horizontal.Unit+Vector3.yAxis*math.clamp(dir.Y/math.max(horizontal.Magnitude,.1),-.35,.7)).Unit
 local t=stamp()
 e.phase="out"; e.release=t; e.origin=r.Position+Vector3.new(0,.65,0); e.dir=dir; e.range=Items.flailRange(t-e.start); e.distance=0
 local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={c}; q.IgnoreWater=true; e.query=q
 attr(c,"WildsFlailOrigin",e.origin); attr(c,"WildsFlailDirection",dir); attr(c,"WildsFlailRange",e.range); attr(c,"WildsFlailReleaseAt",t)
 sound("mobSwing",e.origin)
 return true
end
local function impact(p,e,point,t)
 e.phase="return"; e.impact=point; e.impactAt=t
 attr(e.char,"WildsFlailImpactPoint",point); attr(e.char,"WildsFlailImpactAt",t)
end
function F.tick()
 local now=stamp()
 for p,e in pairs(states) do
  local r,c=root(p)
  if not r or c~=e.char or not valid(p) then F.clear(p); continue end
  if e.phase=="charge" then
   if now-e.start>15 then F.clear(p) end
  elseif e.phase=="out" then
   local distance=math.min(e.range,(now-e.release)*cfg.OutSpeed)
   local step=distance-e.distance
   if step<=0 then continue end
   local from=e.origin+e.dir*e.distance
   local hit=workspace:Spherecast(from,cfg.Radius,e.dir*step,e.query)
   if hit then
    local point=from+e.dir*hit.Distance
    local node=hit.Instance; local mob
    while node and node~=workspace do if Creatures.targets()[node] then mob=node; break end; node=node.Parent end
    if mob then
     local v=Creatures.targets()[mob]
     if v and v.hp>0 and v.layer==(p:GetAttribute("WildsLayer") or "surface") then
      local before=v.hp
      if Creatures.hit(mob,cfg.Damage,e.origin,p,"iron_flail") then feedback(p,hit.Position,math.min(before,cfg.Damage),before<=cfg.Damage,v.kind); sound("heavy",hit.Position) end
     end
    end
    impact(p,e,point,now)
   elseif distance>=e.range then impact(p,e,e.origin+e.dir*e.range,now)
   else e.distance=distance end
  elseif e.phase=="return" then
   local duration=math.max(.075,(e.impact-(r.Position+Vector3.new(0,.65,0))).Magnitude/cfg.ReturnSpeed)
   if now-e.impactAt>=duration or now-e.impactAt>.5 then
    e.phase="recover"; e.finish=now; attr(c,"WildsFlailReturnAt",now); cooldowns[p]=now+cfg.Recovery
   end
  elseif now-e.finish>=cfg.Recovery then F.clear(p) end
 end
end
Players.PlayerRemoving:Connect(function(p) F.clear(p); cooldowns[p]=nil end)
return F
