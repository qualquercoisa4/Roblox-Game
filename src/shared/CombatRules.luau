-- Pure horizontal cone and independent vertical reach; server still checks walls and eligibility.
local C={Reach=13.8,Vertical=10.5,HalfAngle=47,Near=1.4}
function C.contains(horizontal,vertical,dot,reach,height)
 return horizontal<=(reach or C.Reach) and math.abs(vertical)<=(height or C.Vertical) and (horizontal<=C.Near or dot>=math.cos(math.rad(C.HalfAngle)))
end
function C.inReach(horizontal,vertical,reach,height)
 return horizontal<=(reach or C.Reach) and math.abs(vertical)<=(height or C.Vertical)
end
-- Range-sensitive selection with no fixed sequence.
function C.abyssAttack(canSpit,distance,last,streak,roll)
 if not canSpit then return "jump" end
 if streak>=2 then return if last=="spit" then "jump" else "spit" end
 local chance=if distance<18 then .27 elseif distance<42 then .49 else .68
 return if roll<chance then "spit" else "jump"
end
return C
