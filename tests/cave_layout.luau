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

-- Organic branch must remain deterministic and walkable at real voxel sample centres.
for _,seed in ipairs({1,12345,999999937}) do
 local c=C.new(seed,512,bounds,true); local other=C.new(seed,512,bounds,true)
 local seen={["0:0"]=true}; local todo={{0,0}}; local idx=1
 while idx<=#todo do
  local x,z=todo[idx][1],todo[idx][2]; idx+=1
  local a=c:hub(x,z); local f,h=c:sample(a.x,a.z); local f2,h2=other:sample(a.x,a.z)
  assert(f==f2 and h==h2 and h>=4.5)
  for dx=-1,1 do for dz=-1,1 do
   if c:linked(x,z,x+dx,z+dz) then
    assert(c:linked(x+dx,z+dz,x,z))
    local k=(x+dx)..":"..(z+dz); if not seen[k] then seen[k]=true; table.insert(todo,{x+dx,z+dz}) end
   end
  end end
 end
 assert(#todo==81)
end
local Deep=require("../src/shared/DeepLayout")
local wide={minX=-32,maxX=31,minZ=-32,maxZ=31}
for _,seed in ipairs({12345,42}) do
 local d=Deep.new(seed,wide,true); local other=Deep.new(seed,wide,true)
 local gate=d:gate(2,2); assert(gate and math.floor(gate.x/64)==2 and math.floor(gate.z/64)==2)
 local f,h=d:sample(gate.x,gate.z); local f2,h2=other:sample(gate.x,gate.z)
 assert(f==f2 and h==h2 and h>=70)
 local n=d:node(1,1); local _,room=d:sample(n.x,n.z); assert(room>=24)
end
print("Organic cave graph connectivity and deterministic deep gates passed")

-- The new cave geometry stays inside its terrain band and maintains clear tunnel cores.
for _,seed in ipairs({1,12345,999999937}) do
 local c=C.new(seed,512,bounds,true)
 for x=-4,4 do for z=-4,4 do
  local net=c:neighborhood(x,z)
  for _,l in ipairs(net.links) do
   for _,leg in ipairs({{l.ax,l.az,l.mx,l.mz},{l.mx,l.mz,l.bx,l.bz}}) do
    local dx,dz=leg[3]-leg[1],leg[4]-leg[2]; local steps=math.ceil(math.sqrt(dx*dx+dz*dz))
    for j=0,steps do
     local px,pz=leg[1]+dx*j/steps,leg[2]+dz*j/steps
     local f,h=c:sample(math.floor(px)+.5,math.floor(pz)+.5)
     if px>-60 and px<76 and pz>-60 and pz<76 then assert(h>=4.4,"Organic cave blocked centerline") end
     assert(f+h<=27.001,"Organic vault breaches terrain ceiling")
    end
   end
  end
 end end
end
print("Organic cave ceiling and walkable centerlines passed")

-- Legacy world upgrade: frozen chunks, separate layers, persistent revisions, same old geometry.
local H=require("../src/shared/GenerationHistory")
local L=require("../src/shared/WorldLayout")
local Mixed=require("../src/world/MixedCaveLayout")
local r={width=4096,seed=12345,layout=L.new(4096,false),members={guest={position={0,-250,0},cartography={step=16,cave={["1:1"]="k"..string.rep(".",255)},deep={["-1:-1"]="s"..string.rep(".",255)}}}},minedOres={["8:8"]={1,0}},buildings={b={p={-640,-590,640}}},cavePlan={geometry=1,deep={opened={["2:2"]=true}}}}
assert(H.prepare(r))
assert(H.upgrade(r.layout,"cave",1,2) and H.upgrade(r.layout,"deep",1,2))
H.upgrade(r.layout,"surface",1,1)
assert(H.versionAt(r.layout,"cave",0,0)==1 and H.versionAt(r.layout,"cave",4,4)==1)
assert(H.versionAt(r.layout,"cave",8,8)==1 and H.versionAt(r.layout,"deep",-10,10)==1)
assert(H.versionAt(r.layout,"deep",-4,-4)==1 and H.versionAt(r.layout,"cave",24,24)==2)
local m=Mixed.normal(r.seed,512,r.layout)
local old=C.new(r.seed,512,r.layout.bounds,false)
local fresh=C.new(r.seed,512,r.layout.bounds,true)
for x=0,15 do for z=0,15 do local a,b=m:sample(x+.5,z+.5); local c,d=old:sample(x+.5,z+.5); assert(a==c and b==d) end end
for x=384,399 do for z=384,399 do local a,b=m:sample(x+.5,z+.5); local c,d=fresh:sample(x+.5,z+.5); assert(a==c and b==d) end end
local md=Mixed.deep(r.seed,r.layout)
local od=Deep.new(r.seed,r.layout.bounds,false)
local nd=Deep.new(r.seed,r.layout.bounds,true)
for x=-638,-582,4 do for z=642,698,4 do local a,b=md:sample(x,z); local c,d=od:sample(x,z); assert(a==c and b==d) end end
local a,b=md:sample(1500,1500); local c,d=nd:sample(1500,1500); assert(a==c and b==d)
-- A new-side seam keeps every old passage open for a full chunk before fading.
for x=48,63 do for z=0,15 do local _,h=m:sample(x+.5,z+.5); local _,legacy=old:sample(x+.5,z+.5); assert(h+1e-6>=legacy,"Legacy seam closed") end end
H.note(r.layout,"cave",24,24,0)
assert(H.versionAt(r.layout,"cave",24,24)==2 and not H.prepare(r) and not H.upgrade(r.layout,"cave",1,2))
assert(H.upgrade(r.layout,"cave",1,3))
assert(H.versionAt(r.layout,"cave",0,0)==1 and H.versionAt(r.layout,"cave",24,24)==2 and H.versionAt(r.layout,"cave",30,30)==3)
print("Legacy per-layer protection, exact old and new geometry, and idempotent revision history passed")

local surfaceRecord={width=4096,seed=7,layout=L.new(4096,false)}
L.mark(surfaceRecord.layout,4,4)
H.prepare(surfaceRecord)
L.enableNatural(surfaceRecord)
L.mark(surfaceRecord.layout,12,12)
L.enableSnow(surfaceRecord)
assert(H.surface(surfaceRecord.layout))
assert(H.versionAt(surfaceRecord.layout,"surface",4,4)==1)
assert(H.versionAt(surfaceRecord.layout,"surface",12,12)==2)
assert(H.versionAt(surfaceRecord.layout,"surface",24,24)==10)
assert(not H.surface(surfaceRecord.layout))
print("Historical surface generator masks retained")

-- Surface changes without a map or player position must also survive subsequent updates.
local Bits=require("../src/shared/TreeBits")
local editsRecord={width=4096,seed=12,layout=L.new(4096,false),edits={["13:13"]={}},treeTiles={}}
Bits.set(editsRecord.treeTiles,-12,-12,0)
H.prepare(editsRecord)
assert(L.seen(editsRecord.layout.generationHistory.layers.surface,13,13))
assert(L.seen(editsRecord.layout.generationHistory.layers.surface,-12,-12))
assert(not L.seen(editsRecord.layout.generationHistory.layers.cave,13,13))
print("Unmapped surface edits are protected across revisions")

