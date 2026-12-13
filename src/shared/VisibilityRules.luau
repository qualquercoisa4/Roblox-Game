-- Shared fog/zoom limits; distances in Roblox studs.
local V={CameraMin=.5,CameraMax=32,StreamingMin=256,SurfaceStart=112,CaveStart=55,CaveEnd=124,Margin=16}
-- Distance from the player to the nearest ungenerated chunk, including world edges.
function V.clearance(x,z,chunk,has,valid)
 local cx,cz=math.floor(x/chunk),math.floor(z/chunk)
 local distance=V.StreamingMin
 local radius=math.ceil(distance/chunk)
 for dx=-radius,radius do for dz=-radius,radius do
  local i,j=cx+dx,cz+dz
  if not valid(i,j) or not has(i,j) then
   local ex=math.max(i*chunk-x,0,x-(i+1)*chunk)
   local ez=math.max(j*chunk-z,0,z-(j+1)*chunk)
   distance=math.min(distance,math.sqrt(ex*ex+ez*ez))
  end
 end end
 return math.floor(distance/4)*4
end
-- Never pull the surface fog onto the player to disguise a temporary chunk delay.
-- StartDistance is camera-relative. Density/offset blend distant geometry with the sky.
function V.surface(clearance,offset)
 local available=math.max(0,clearance-math.max(0,offset))
 local start=math.clamp(available*.56,88,V.SurfaceStart)
 local pressure=math.clamp((220-available)/132,0,1)
 return start,.58+pressure*.10
end
function V.cave(clearance,offset)
 local available=math.max(0,clearance-math.max(0,offset)-V.Margin)
 local finish=math.clamp(available,76,V.CaveEnd)
 return math.min(V.CaveStart,finish*.66),finish
end
function V.deep(clearance,offset)
 local available=math.max(0,clearance-math.max(0,offset)-V.Margin)
 local finish=math.clamp(available,85,220)
 return math.min(110,finish*.65),finish
end
return V
