-- Pure horizontal cone and independent vertical reach; server still checks walls and eligibility.
local C={Reach=13.8,Vertical=10.5,HalfAngle=47,Near=1.4}
function C.contains(horizontal,vertical,dot,reach,height)
 return horizontal<=(reach or C.Reach) and math.abs(vertical)<=(height or C.Vertical) and (horizontal<=C.Near or dot>=math.cos(math.rad(C.HalfAngle)))
end
function C.inReach(horizontal,vertical,reach,height)
 return horizontal<=(reach or C.Reach) and math.abs(vertical)<=(height or C.Vertical)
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
function C.plantDamage(multiplier,defense)
 return C.Plant.Damage*multiplier*(1-math.clamp(defense,0,.8))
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
function C.plantHost(seed,cx,cz,ix,iz)
 local n=(seed+cx*73856093+cz*19349663+ix*83492791+iz*49979687)%2147483647
 n=(n*48271)%2147483647
 return n%100<8
end
return C
