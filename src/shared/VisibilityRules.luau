-- Shared fog/zoom limits; distances in Roblox studs.
local V={CameraMin=.5,CameraMax=32,StreamingMin=192,SurfaceEnd=140,CaveEnd=84,Margin=18}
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
function V.range(below,clearance,offset,night)
 local cap=if below then V.CaveEnd else V.SurfaceEnd-12*math.clamp(night or 0,0,1)
 -- Extra room for camera perspective, movement and replication delay.
 local finish=math.max(12,math.min(cap,(math.min(clearance,V.StreamingMin)-math.max(0,offset)-V.Margin)*.82))
 local start=finish*(if below then .26 else .46)
 return start,finish
end
return V
