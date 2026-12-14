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
return C
