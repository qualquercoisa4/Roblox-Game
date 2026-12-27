local RS=game.ReplicatedStorage
local Rules=require(RS:WaitForChild("FishingRules"))
local Inv=require(RS:WaitForChild("Inventory"))
local Water=require(RS:WaitForChild("WaterSurface"))
local F={}
local rng=Random.new()

local function bait(inv)
 for i=#Rules.baits,1,-1 do
  local id=Rules.baits[i]
  if Inv.amount(inv,id)>0 then return id,i end
 end
end

function F.stop(ctx)
 local s=ctx.fishing
 if not s then return end
 ctx.fishing=nil
 for _,key in ipairs({"CastAt","Target","Catch","Pull","Fight","Reeled","Lift","Wet"}) do
  s.char:SetAttribute("Fish"..key,nil)
 end
end

local function clear(s,root)
 local origin=root.Position+Vector3.yAxis*1.6
 local delta=s.target+Vector3.yAxis*.18-origin
 local q=RaycastParams.new()
 q.FilterDescendantsInstances={s.char}
 q.RespectCanCollide=true
 return not workspace:Raycast(origin,delta,q)
end

function F.cast(ctx,root,slot,target,message)
 local now=workspace:GetServerTimeNow()
 if (ctx.fishing and ctx.fishing.tier) or now<(ctx.castAfter or 0) or typeof(target)~="Vector3" then return end
 ctx.castAfter=now+.75
 if not ((target-root.Position).Magnitude<=65) then return end
 local char=root.Parent
 local layer=ctx.player:GetAttribute("WildsLayer") or "surface"
 if not bait(ctx.inventory) then message("Compre uma isca com o mercador."); return end
 local y,_,zone=Water.sample(target)
 local wet=y and math.abs(y-target.Y)<.25 and Rules.waters[zone] and
  ((layer=="surface" and y> -180) or (layer=="cave" and y< -180))
 local s={char=char,layer=layer,slot=slot,target=target,zone=zone,start=now,last=now,progress=0,tension=0}
 if not clear(s,root) then return end
 F.stop(ctx)
 s.nextRoll=now+.85+Rules.rods[slot.id]
 s.wet=wet==true
 ctx.fishing=s
 char:SetAttribute("FishWet",s.wet)
 char:SetAttribute("FishTarget",target)
 char:SetAttribute("FishCastAt",now)
end

function F.pull(ctx,held,stamp)
 local s=ctx.fishing
 if s and s.tier and stamp==s.start and type(held)=="boolean" then s.pull=held end
end

-- Only the server advances time. Inputs never carry distance, rarity or a prize.
function F.tick(ctx,root,slot,changed,deliver)
 local s=ctx.fishing
 if not s then return end
 local now=workspace:GetServerTimeNow()
 local char=s.char
 if not root or root.Parent~=char or slot~=s.slot or (ctx.player:GetAttribute("WildsLayer") or "surface")~=s.layer
  or (root.Position-s.target).Magnitude>69 or now-s.start>120 then F.stop(ctx); return end
 local dt=math.clamp(now-s.last,0,.18)
 s.last=now
 if not s.wet then
  if now-s.start>1.15 then F.stop(ctx) end
  return
 end
 if now-s.start>=.85 and (now>=(s.check or 0) or (s.lift and now-s.lift>=.48)) then
  s.check=now+.5
  local y,_,zone=Water.sample(s.target)
  if not y or math.abs(y-s.target.Y)>.25 or zone~=s.zone or not clear(s,root) then F.stop(ctx); return end
 end
 if s.lift then
  if now-s.lift>=.48 then
   F.stop(ctx)
   deliver(s.item,s.zone,root)
  end
  return
 end
 if not s.tier then
  if now<s.nextRoll then return end
  local interval=Rules.rods[slot.id]
  s.nextRoll=math.max(s.nextRoll+interval,now+interval-.1)
  local id,quality=bait(ctx.inventory)
  if not id then F.stop(ctx); return end
  local tier=Rules.roll(rng:NextInteger(1,100),quality,rng:NextInteger(1,100),slot.id)
  if not tier then return end
  if not Inv.consume(ctx.inventory,id,1) then F.stop(ctx); return end
  s.tier=tier
  s.lastReel=now
  s.item=if tier==6 then Rules.waters[s.zone].weapon elseif tier==5 then "chest" else Rules.id(s.zone,tier)
  s.duration=1.5+tier*.58+(root.Position-s.target).Magnitude*.035
  s.switch=now+rng:NextNumber(.8,1.65)
  char:SetAttribute("FishCatch",s.item)
  changed()
  return
 end
 if now-s.lastReel>=Rules.escapeSeconds then
  char:SetAttribute("FishEscapedCast",s.start)
  F.stop(ctx)
  return
 end
 if now>=s.switch then
  s.fight=not s.fight
  char:SetAttribute("FishFight",s.fight)
  local spread=.12+.09*s.tier
  s.switch=now+(if s.fight then .78+.13*s.tier else 2.25-.14*s.tier)+rng:NextNumber(-spread,spread)
 end
 char:SetAttribute("FishPull",s.pull==true)
 if s.pull and s.fight then
  s.tension+=dt*(1+.055*s.tier)
  if s.tension>=1 then F.stop(ctx); return end
 else
  s.tension=math.max(0,s.tension-dt*(if s.pull then .15 else 1.25))
  if s.pull then
   s.lastReel=now
   s.progress=math.min(1,s.progress+dt/s.duration)
   char:SetAttribute("FishReeled",s.progress)
   if s.progress>=1 then s.lift=now; char:SetAttribute("FishLift",now) end
  end
 end
end
return F
