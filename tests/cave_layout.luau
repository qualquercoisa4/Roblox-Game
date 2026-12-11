local C=require("../src/world/CaveLayout")
local bounds={minX=-4,maxX=4,minZ=-4,maxZ=4}
for _,seed in ipairs({1,12345,999999937}) do
 local c=C.new(seed,512,bounds)
 local d=C.new(seed,512,bounds)
 local visited,queue={["0:0"]=true},{{0,0}}
 local n=1
 while n<=#queue do
  local x,z=queue[n][1],queue[n][2]; n+=1
  local a=c:hub(x,z)
  local f,h=c:sample(a.x,a.z)
  local f2,h2=d:sample(a.x,a.z)
  assert(f==f2 and h==h2 and h>=4.5,"Hub not walkable")
  for _,dir in ipairs({{1,0},{-1,0},{0,1},{0,-1}}) do
   local u,v=x+dir[1],z+dir[2]
   if c:linked(x,z,u,v) then
    assert(c:linked(u,v,x,z),"Asymmetric link")
    local k=u..":"..v
    if not visited[k] then visited[k]=true; table.insert(queue,{u,v}) end
   end
  end
  -- Check actual geometry of each polyline at one-metre grid samples,
  -- including the chunk seam and neighboring cells.
  local net=c:neighborhood(x,z)
  for _,l in ipairs(net.links) do
   for _,leg in ipairs({{l.ax,l.az,l.mx,l.mz},{l.mx,l.mz,l.bx,l.bz}}) do
    local dx,dz=leg[3]-leg[1],leg[4]-leg[2]
    local steps=math.ceil(math.sqrt(dx*dx+dz*dz)*2)
    for i=0,steps do
     local px,pz=leg[1]+dx*i/steps,leg[2]+dz*i/steps
     local _,height=c:sample(math.floor(px)+.5,math.floor(pz)+.5)
     assert(height>=4.4,"Blocked centerline")
    end
   end
  end
 end
 assert(#queue==81,"Disconnected cave graph")
 local _,outside=c:sample(80,80); assert(outside==0)
end
print("Cave network connectivity and sampled clearance passed")
