-- Pure horizontal cone and independent vertical reach; server still checks walls and eligibility.
local C={Reach=13.8,Vertical=10.5,HalfAngle=47,Near=1.4}
function C.contains(horizontal,vertical,dot)
 return horizontal<=C.Reach and math.abs(vertical)<=C.Vertical and (horizontal<=C.Near or dot>=math.cos(math.rad(C.HalfAngle)))
end
function C.inReach(horizontal,vertical)
 return horizontal<=C.Reach and math.abs(vertical)<=C.Vertical
end
return C
