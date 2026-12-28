-- Pure horizontal cone and independent vertical reach; server still checks walls and eligibility.
local C={Reach=13.8,Vertical=10.5,HalfAngle=47,Near=1.4}
function C.contains(horizontal,vertical,dot,reach,height,item)
 if item and item:match("_daggers$") then
  return C.inReach(horizontal,vertical,reach,height) and (horizontal<=3 or dot>=.32)
 end
 return horizontal<=(reach or C.Reach) and math.abs(vertical)<=(height or C.Vertical) and (horizontal<=C.Near or dot>=math.cos(math.rad(C.HalfAngle)))
end
function C.inReach(horizontal,vertical,reach,height)
 return horizontal<=(reach or C.Reach) and math.abs(vertical)<=(height or C.Vertical)
end
-- Low ballistic arc, including the target elevation. Reject unreachable shots.
function C.flightTime(distance,height,speed,gravity)
 local k=speed*speed-gravity*height
 local disc=k*k-gravity*gravity*distance*distance
 if k<=0 or disc<0 then return nil end
 return math.sqrt(2*distance*distance/(k+math.sqrt(disc)))
end
-- Two committed landings, alternating only after a completed combat hop.
function C.abyssNext(last)
 return if last=="spikes" then "heavy" else "spikes"
end
local slam={
 [1]={directions=0,perDirection=0,radius=0,damage=0,push=0,lift=0,life=.95},
 [2]={directions=2,perDirection=3,radius=22,damage=7,push=15,lift=6,life=.90},
 [3]={directions=12,perDirection=1,radius=34,damage=11,push=28,lift=11,life=.95},
 [4]={directions=16,perDirection=1,radius=40,damage=14,push=36,lift=14,life=1.0},
}
function C.abyssSlam(rank) return slam[rank] or slam[2] end
function C.abyssJump(heavy,roll)
 return if heavy then 58+6*math.clamp(roll,0,1) else 38+6*math.clamp(roll,0,1)
end
C.Plant={Health=48,Damage=30,Range=24,Speed=12,Contact=1.2,MarkRange=28,MarkRelease=32}
function C.plantEligible(distance,vertical,wet,free)
 return not wet and not free and distance<=C.Plant.Range and math.abs(vertical)<=18
end
-- Full heavy armor (25 DEF) absorbs 10, 12, 13.5 or 15 per hit.
local absorption={explorer=.4,survivor=.48,relentless=.54,cataclysm=.6}
function C.afterArmor(damage,defense,difficulty)
 if damage<=0 then return 0 end
 return math.max(1,damage-math.max(0,defense)*(absorption[difficulty] or absorption.survivor))
end
local kingBase={pursuit=36,slam=55,direct=64,roll=45,spit=28,charge=52,grab=42}
local kingScale={.60,1,1.15,1.30}
function C.kingDamage(kind,rank)
 return math.floor(kingBase[kind]*kingScale[rank]+.5)
end
function C.enemyDamage(value)
 return value*(if workspace:GetAttribute("KingDefeated") then 1.35 else 1.12)+3
end
function C.plantDamage(multiplier)
 return C.Plant.Damage*multiplier
end
function C.pushFactor(character,now)
 if not character or character:GetAttribute("WildsArmorSet")~="heavy" then return 1 end
 local phase=character:GetAttribute("WildsFlailPhase")
 local swing=now-(character:GetAttribute("WildsMaulAt") or -math.huge)
 local falling=character:GetAttribute("WildsFistsFallAt") or -math.huge
 local impact=character:GetAttribute("WildsFistsImpactAt") or -math.huge
 if phase=="charge" or phase=="cast" or phase=="out" or phase=="return" or swing<(character:GetAttribute("WildsMaulDuration") or 0)
  or (falling>impact and now-falling<3) or now-impact<.3 then return .5 end
 return 1
end
-- Impact speeds are studs/second, applied as mass-scaled impulses after a real hit.
-- Do not alter WalkSpeed, network ownership, hunger, poison or passive damage.
C.Impact={
 cave_slime={9,6},slime={13,8},abyss_slime={27,13},
 mirmex={16,9},nicteris={14,8},soliscorpius={14,8},
 claw={24,12},skeleton={18,9},frozen_skeleton={18,9},
 boar={26,5},carnivore={23,11},bee={8,5},
 snowball={11,7},crystal={19,9},mummy={24,12},rockfall={19,10},
 arrow={12,7},magic={15,8},slash={17,9},melee={16,8},dagger={10,6},maul={25,12},
}
-- Shared calculation uses the velocity of the character's actual physics owner.
function C.impactDelta(velocity,dir,speed,lift)
 local along=velocity:Dot(dir)
 local desired=math.min(46,math.max(along+speed,speed))
 local horizontal=math.max(0,desired-along)
 local vertical=math.max(0,math.min(lift,27-velocity.Y))
 return horizontal,vertical
end
-- Remaining horizontal impulse is distributed over the short impact window.
function C.impactEase(t)
 t=math.clamp(t,0,1)
 return 1-(1-t)^2
end
-- Use one shared implementation for both normal monsters and PvP.
function C.raw(hum,n,enemy)
 if C.intercept and typeof(hum)=="Instance" and hum.Parent then n=C.intercept(hum,n,enemy) end
 if n>0 then hum:TakeDamage(n) end
end
function C.damageImpact(hum,damage,origin,push,lift,direction,enemy)
 if not hum or hum.Health<=0 or damage<=0 then return 0 end
 local character=if typeof(hum)=="Instance" and hum:IsA("Humanoid") then hum.Parent else nil
 local player=character and game:GetService("Players"):GetPlayerFromCharacter(character)
 if player and (player:GetAttribute("WildsGameMode")=="free" or player:GetAttribute("WildsTransition")) then return 0 end
 if player then
  damage=C.afterArmor(damage,character:GetAttribute("WildsDefense") or 0,workspace:GetAttribute("WildsDifficulty"))
  if damage<=0 then return 0 end
 end
 local before=hum.Health
 C.raw(hum,damage,enemy)
 local dealt=math.max(0,before-hum.Health)
 if dealt<=0 or hum.Health<=0 or not player or player.Character~=character or not push or push<=0 then return dealt end
 local root=character:FindFirstChild("HumanoidRootPart")
 if not root or not root:IsA("BasePart") or root.Anchored or not root:IsDescendantOf(workspace) or character:GetAttribute("WildsKingGrabbed") then return dealt end
 local delta=direction or (root.Position-origin)
 local flat=Vector3.new(delta.X,0,delta.Z)
 if flat.Magnitude<.05 then
  delta=root.CFrame.LookVector
  flat=Vector3.new(-delta.X,0,-delta.Z)
 end
 if flat.Magnitude<.05 then flat=Vector3.zAxis end
 local dir=flat.Unit
 local stamp=workspace:GetServerTimeNow()
 local factor=C.pushFactor(character,stamp)
 local speed=math.clamp(math.min(push*1.65,36)*factor,0,36)
 local upward=math.clamp(math.min((lift or 0)*1.75,24)*factor,0,24)
 character:SetAttribute("WildsImpactUntil",stamp+.32)
 local event=game:GetService("ReplicatedStorage"):FindFirstChild("SurvivalEvent")
 local ok,owner=pcall(function() return root:GetNetworkOwner() end)
 -- A player normally simulates their own character. Send exactly one approved
 -- impact to that client; a server-owned assembly uses the server fallback.
 if event and event:IsA("RemoteEvent") and player.Parent and (not ok or owner==player) then
  event:FireClient(player,"playerImpact",character,dir,speed,upward,stamp)
 else
  local horizontal,vertical=C.impactDelta(root.AssemblyLinearVelocity,dir,speed,upward)
  root:ApplyImpulse((dir*horizontal+Vector3.yAxis*vertical)*root.AssemblyMass)
 end
 return dealt
end
function C.profileImpact(hum,damage,origin,profile,direction,enemy)
 if (profile=="acid" or profile=="poison") and hum and hum.Parent and hum.Parent:GetAttribute("FrogAmulet") then return 0 end
 local v=C.Impact[profile] or C.Impact.melee
 return C.damageImpact(hum,damage,origin,v[1],v[2],direction,enemy)
end
function C.plantHost(seed,cx,cz,ix,iz)
 local n=(seed+cx*73856093+cz*19349663+ix*83492791+iz*49979687)%2147483647
 n=(n*48271)%2147483647
 return n%100<8
end
return C
