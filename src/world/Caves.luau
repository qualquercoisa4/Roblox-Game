-- Separate streamed underground layer; surface shafts and cave ladders share chunk IDs.
local History=require(script.Parent:WaitForChild("GenerationHistory"))
local Math=require(script.Parent:WaitForChild("CaveLayout"))
local Mixed=require(script.Parent:WaitForChild("MixedCaveLayout"))
local Layout=require(script.Parent:WaitForChild("WorldLayout"))
local Bits=require(script.Parent:WaitForChild("TreeBits"))
local Expeditions=require(script.Parent.Expeditions)
local Mines=require(script.Parent.Mines)
local Caves={}
local Jungle=require(script.Parent:WaitForChild("Jungle"))
local Water=require(game:GetService("ReplicatedStorage"):WaitForChild("WaterSurface"))
local Minerals=require(script.Parent:WaitForChild("Minerals"))
local terrain=workspace.Terrain
local MIN,MAX,BASE=-320,-184,-300
local SIZE,N=64,16
local NY=(MAX-MIN)/4
local seed,layout,plan,model,folder,callback,ensureSurface
local entries,gates={},{}
local deepDecorator
function Caves.setDeepDecorator(fn) deepDecorator=fn end
local function key(x,z) return x..":"..z end
local function safeUpgrade(record)
 -- Do not move existing underground structures, exhausted deposits, saved players or open gates.
 local function underground(p) return type(p)=="table" and type(p[2])=="number" and p[2]<-184 end
 if underground(record.position) then return false end
 for _,m in pairs(record.members or {}) do if underground(m.position) then return false end end
 for _,group in ipairs({record.buildings or {},record.benches or {},record.drops or {}}) do for _,e in pairs(group) do if underground(e.p) then return false end end end
 if next(record.minedOres or {}) then return false end
 local deep=record.cavePlan and record.cavePlan.deep
 if deep and (next(deep.opened or {}) or next(deep.mined or {}) or next(deep.blocked or {})) then return false end
 return true
end
function Caves.plan(record)
 local previous=record.cavePlan
 if previous and previous.starter then
  local changed=previous.networkVersion~=2
  previous.networkVersion=2
  if previous.geometry==nil then previous.geometry=if safeUpgrade(record) then 2 else 1; changed=true end
  return previous,changed
 end
 local b=record.layout.bounds
 local blocked={}
 local function protect(x,z,r)
  for dx=-r,r do for dz=-r,r do blocked[key(x+dx,z+dz)]=true end end
 end
 protect(0,0,2)
 if record.position then protect(math.floor(record.position[1]/64),math.floor(record.position[3]/64),2) end
 for k in pairs(record.edits or {}) do
  local x,z=k:match("^(-?%d+):(-?%d+)$")
  if x and z then protect(tonumber(x),tonumber(z),3) end
 end
 Bits.eachChunk(record.treeTiles,function(x,z) protect(x,z,3) end)
 local result=previous or {version=1,sites={}}
 result.networkVersion=2
 result.geometry=result.geometry or (if safeUpgrade(record) then 2 else 1)
 if not previous then
 for cz=math.floor(b.minZ/6),math.floor(b.maxZ/6) do
  for cx=math.floor(b.minX/6),math.floor(b.maxX/6) do
   local h=Math.hash(record.seed,cx+531,cz+889)
   local x,z=cx*6+1+h%4,cz*6+1+bit32.rshift(h,8)%4
   if x>b.minX and x<b.maxX and z>b.minZ and z<b.maxZ and not blocked[key(x,z)] and not Layout.seen(record.layout,x,z) and not Layout.patchAt(record.layout,x,z) then
    result.sites[key(x,z)]=true
   end
  end
 end
 end
 -- Explicit starter entrance migration. Explored ground may receive this one
 -- entrance; never overwrite a chunk containing a recorded player edit or drop.
 local occupied={}
 for k in pairs(record.edits or {}) do occupied[k]=true end
 Bits.eachChunk(record.treeTiles,function(x,z) occupied[key(x,z)]=true end)
 for _,drop in pairs(record.drops or {}) do
  local p=drop.p
  if type(p)=="table" and type(p[1])=="number" and type(p[3])=="number" then
   occupied[key(math.floor(p[1]/64),math.floor(p[3]/64))]=true
  end
 end
 local generator=Math.new(record.seed,record.width/8,b,result.geometry==2)
 local candidates={}
 for z=-4,3 do for x=-4,3 do
  local k=key(x,z)
  if Layout.inside(b,x,z) and not occupied[k] and not result.sites[k] then
   local px,pz=x*64+32,z*64+32
   local distance=px*px+pz*pz
   local pos=record.position
   if not pos or (px-pos[1])^2+(pz-pos[3])^2>18^2 or (pos[2] or 0)< -184 then
    table.insert(candidates,{cx=x,cz=z,x=px,z=pz,distance=distance})
   end
  end
 end end
 table.sort(candidates,function(a,b)
  if a.distance~=b.distance then return a.distance<b.distance end
  if a.cz~=b.cz then return a.cz<b.cz end
  return a.cx<b.cx
 end)
 local choice,hub
 -- Prefer a nearby usable chamber. If the closest has a low ceiling,
 -- widen the landing rather than silently discard the entrance.
 for _,c in ipairs(candidates) do
  local h=generator:hub(c.cx,c.cz)
  if h then
   choice,hub=c,h
   break
  end
 end
 if choice then
  result.starter={cx=choice.cx,cz=choice.cz,x=choice.x,z=choice.z,hub={x=hub.x,z=hub.z,floor=hub.floor,clearance=hub.clearance}}
  result.sites[key(choice.cx,choice.cz)]=true
 end
 return result,not previous or choice~=nil
end
local NaturalWorld=require(game:GetService("ReplicatedStorage"):WaitForChild("NaturalWorld"))
local surfaceBiome,deepLayout,drainage
function Caves.init(record,travel,ensure,biome)
 surfaceBiome=biome
 seed=record.seed; layout=record.layout; plan=record.cavePlan
 Minerals.init(record)
 assert(plan.version==1,"Unsupported cave layout version")
 deepLayout=Mixed.deep(seed,layout)
 -- Independent drainage seed. Pin the course algorithm for saved cave revision 6.
 drainage=NaturalWorld.new(seed+19349663,layout.bounds,function() return false end,nil,nil,8)
 model=Mixed.normal(seed,record.width/8,layout)
 if plan.starter then
  workspace:SetAttribute("StarterCaveX",plan.starter.x)
  workspace:SetAttribute("StarterCaveZ",plan.starter.z)
 end
 callback=travel; ensureSurface=ensure
 folder=Instance.new("Folder"); folder.Name="CaveChunks"; folder.Parent=workspace
end
function Caves.valid(x,z) return Layout.inside(layout.bounds,x,z) end
function Caves.has(x,z) return entries[key(x,z)]~=nil end
function Caves.entries() return entries end
local LEVEL=-256
function Caves.frozen(x,z)
 local cx,cz=math.floor(x/64),math.floor(z/64)
 return Caves.valid(cx,cz) and History.versionAt(layout,"cave",cx,cz)>=4 and surfaceBiome(x,z)=="snow"
end

-- Revision 5. A signed distance to a single winding axis per watershed
-- keeps the channel connected. Noise varies its width and opens lake basins.
local function gorge(x,z,cx,cz,u,v,frozen,rim,distance,revision)
 local f,h=model:sample(x/4,z/4)
 local base,room=BASE+f*4,h*4
 local shore,pool
 if revision>=6 then
  local d,w=drainage.river(x,z)
  -- Widen connected stretches into basins without adding isolated patches.
  pool=math.clamp((math.noise(u/192,v/192,6.37)-.09)*2.8,0,1)
  pool=pool*pool*(3-2*pool)
  shore=d-math.max(13,w*1.32+pool*42+math.noise(u/45,v/45,2.3)*4)
 else
  local along=u+.27*v
  local across=v-.27*u
  local bend=math.noise(along/224,4.31,seed%101)*113+math.noise(along/82,2.1,7.8)*19
  local delta=math.abs((across+bend+220)%440-220)
  pool=math.clamp((math.noise(along/154,across/290,2.8)+.04)*2,0,1)
  local width=23+pool*36+math.noise(u/64,v/64,1.5)*6
  shore=delta-width
 end
 local k=key(cx,cz)
 local extra=plan.deep and plan.deep.extra
 local landing=plan.sites[k] or (extra and extra[k]) or deepLayout:gate(cx,cz)
 if landing then shore=math.max(shore,15-distance) end
 local wet=shore<0 and rim==1
 local bank=math.clamp(1-math.max(shore,0)/34,0,1)
 bank=bank*bank*(3-2*bank)
 local ground=base+(LEVEL+1.1+math.clamp(shore,0,22)*.21-base)*bank
 local open=math.max(room,math.clamp(1-shore/19,0,1)*23*rim)
 if not frozen then
  if wet then
   local depth=math.min(15+pool*7,1.4-shore*.83)
   return LEVEL-depth,open+depth,false,true,depth
  end
  return ground,open,false,false,0
 end
 -- Retain the connected tunnel network through the bases of buttresses.
 local mass=math.noise(u/86,v/86,4.97)+.29*math.noise(u/30,v/30,1.7)
 local ribs=math.abs(math.noise(u/28,v/28,7.6))
 local vault=math.clamp(.66+mass*1.53-ribs*.36,0,1)
 local shelf=math.noise(u/59,v/59,9.3)*13+math.noise(u/21,v/21,2.47)*2.8
 ground=ground+(1-bank)*(shelf+math.max(0,.48-vault)*17)
 if wet then ground=LEVEL end
 local roof=math.min(MAX-9,LEVEL+13+vault*46+math.noise(u/18,v/18,5.7)*10)
 local arch=math.max(0,roof-ground)*math.clamp(vault*4,0,1)
 local gap=math.max(open,arch*rim)
 if landing then gap=math.max(gap,math.clamp((21-distance)/9,0,1)*22*rim) end
 -- Narrow hanging ice ribs leave the ladder shaft and routes below clear.
 if gap>34 and distance>14 then
  local ridge=math.abs(math.noise(x/65,z/65,seed%127+.44))
  gap=gap-math.min(gap-16,math.max(0,1-ridge*8)^2*24)
 end
 return ground,math.min(MAX-8-ground,gap),true,wet,0
end

-- World-space fields keep the channels continuous across streamed chunk edges.
-- Return the walkable floor, headroom, biome flag and channel flag.
function Caves.tropical(x,z)
 local cx,cz=math.floor(x/64),math.floor(z/64)
 return Caves.valid(cx,cz) and History.versionAt(layout,"cave",cx,cz)>=8 and surfaceBiome(x,z)=="jungle"
end
function Caves.sandstone(x,z)
 local cx,cz=math.floor(x/64),math.floor(z/64)
 return Caves.valid(cx,cz) and History.versionAt(layout,"cave",cx,cz)>=7 and surfaceBiome(x,z)=="desert"
end

-- Keep the connected cave routes open through high ridges as low arches.
local function canyon(x,z,u,v,rim,distance,hub)
 local f,h=model:sample(x/4,z/4)
 local axis=math.abs(math.noise(u/158,v/158,1.73)+.12*math.noise(u/45,v/45,3.7))
 local ledge=math.clamp((axis-.08)*3.2,0,1)
 local steps=ledge*3
 local terrace=math.floor(steps)+math.clamp((steps%1-.24)*1.9,0,1)
 local floor=BASE+4*f+(terrace*6-8)*math.clamp((distance-10)/18,0,1)
 local pillar=math.noise(u/39,v/39,7.4)+.14*math.noise(u/14,v/14,2.3)
 local aperture=math.min((.22-pillar)*6,(.36-axis)*8)
 local vault=(57-ledge*24+math.noise(u/49,v/49,8.6)*13)*math.clamp(aperture,0,1)
 local gap=math.max(math.min(h*4,17),vault*rim,24*rim*math.clamp((18-distance)/7,0,1))
 -- An isolated column opposite the junction, with a flared stone capital.
 local cx,cz=math.floor(x/64),math.floor(z/64)
 local hash=Math.hash(seed,cx,cz)
 if hash%5<3 then
  local px=cx*64+(if hub.x*4-cx*64<32 then 47 else 17)+hash%7-3
  local pz=cz*64+(if hub.z*4-cz*64<32 then 47 else 17)+bit32.rshift(hash,7)%7-3
  local radius=6+hash%4+math.noise(u/10,v/10,2.5)*2
  local radial=math.sqrt((x-px)^2+(z-pz)^2)
  gap*=math.clamp(math.max((radial-radius)/5,(18-distance)/6),0,1)
 end
 local sand=ledge<.4 and math.noise(u/30,v/30,4.1)>-.12
 return floor,math.min(MAX-8-floor,gap),false,false,0,if sand then Enum.Material.Sand else Enum.Material.Sandstone
end
local function baseHeight(x,z)
 local cx,cz=math.floor(x/64),math.floor(z/64)
 if not Caves.valid(cx,cz) or History.versionAt(layout,"cave",cx,cz)<4 then
  local f,h=model:sample(x/4,z/4)
  return BASE+f*4,h*4,false,false
 end
 -- Match the original outer rock shell even where water carves a new opening.
 local bounds=layout.bounds
 local edge=math.min(x-bounds.minX*64,(bounds.maxX+1)*64-x,z-bounds.minZ*64,(bounds.maxZ+1)*64-z)
 local rim=math.clamp((edge-2)/10,0,1)
 local biome=surfaceBiome(x,z)
 local frozen=biome=="snow"
 local u,v=x+seed%8191,z+math.floor(seed/8191)%8191
 local hub=model:hub(cx,cz)
 local distance=math.sqrt((x-hub.x*4)^2+(z-hub.z*4)^2)
 local revision=History.versionAt(layout,"cave",cx,cz)
 if revision>=7 and biome=="desert" then return canyon(x,z,u,v,rim,distance,hub) end
 if revision>=8 and biome=="jungle" then
  local floor,gap,_,wet,depth=gorge(x,z,cx,cz,u,v,false,rim,distance,revision)
  local mass=math.noise(u/90,v/90,3.14)+.24*math.noise(u/27,v/27,6.77)
  local vault=math.clamp(.78+1.48*mass,0,1)
  local rise=math.clamp((floor-LEVEL-1.1)/4,0,1)*math.clamp((distance-11)/15,0,1)
  if not wet then floor+=rise*(5+math.noise(u/54,v/54,4.58)*15) end
  local roof=LEVEL+47+math.noise(u/54,v/54,2.86)*18
  gap=math.max(gap,(roof-floor)*vault*rim)
  return floor,math.min(gap,MAX-8-floor),false,wet,depth,nil,true
 end
 if revision>=5 then
  return gorge(x,z,cx,cz,u,v,frozen,rim,distance,revision)
 end
 local field=math.abs(math.noise(u/94,v/94,8.37)+.12*math.noise(u/29,v/29,4.9))
 -- A dry landing also protects the return path from deep ladders.
 local shore=math.max((field-(if frozen then .46 else .064))*74,12-distance)
 if frozen then
  -- Intersecting winding ridges provide narrow crossings over broad ice.
  local a=math.abs(math.sin(u*.032+1.6*math.noise(u/144,v/112,1.1)))
  local b=math.abs(math.sin(v*.028+1.5*math.noise(u/120,v/156,2.9)))
  shore=math.max(shore,(.14-math.min(a,b))*33)
 end
 local river=shore<0 and rim==1
 local bed=LEVEL+(if river then (if frozen then 0 else -2.4) else .8+math.min(shore*.27,2.4))
 if frozen then
  local roof=-204+math.noise(u/52,v/52,3.23)*12+math.noise(u/13,v/13,5.7)*5
  return bed,(roof-bed)*rim,true,river
 end
 local f,h=model:sample(x/4,z/4)
 local weight=math.clamp(1-shore/26,0,1)
 local ground=BASE+f*4
 ground+=(bed-ground)*weight
 -- Carve a low gallery with dry banks even where the old field was solid.
 return ground,math.max(h*4,math.clamp(1-shore/10,0,1)*18*rim),false,river
end
function Caves.height(x,z)
 return Mines.carve(x,z,baseHeight(x,z))
end
local function decorationHeight(x,z)
 if Mines.reserved(x,z) or Expeditions.reserved(x,z) then return 0,0,false,false end
 return Caves.height(x,z)
end
function Caves.safeCenter(cx,cz)
 local hub=model:hub(cx,cz)
 local x,z=hub.x*4,hub.z*4
 local y=Caves.height(x,z)
 return x,y,z
end
function Caves.isBelow(y) return y< -180 end
local function makePart(parent,name,size,cf,mat,color,collide)
 local p=Instance.new("Part"); p.Name=name; p.Size=size; p.CFrame=cf
 p.Anchored=true; p.CanCollide=collide==true; p.CanTouch=false; p.CanQuery=collide==true
 p.Material=mat; p.Color=color; p.Parent=parent
 return p
end
local function ladder(parent,x,y,z,length)
 local m=Instance.new("Model"); m.Name="CaveLadder"; m.Parent=parent
 local c=Color3.fromRGB(103,76,45)
 for _,dx in ipairs({-1.35,1.35}) do
  makePart(m,"Rail",Vector3.new(.34,length,.38),CFrame.new(x+dx,y+length/2,z),Enum.Material.Wood,c,false)
 end
 for i=1,math.floor(length/1.25) do
  makePart(m,"Rung",Vector3.new(2.8,.24,.35),CFrame.new(x,y+i*1.25,z),Enum.Material.Wood,Color3.fromRGB(143,107,65),false)
 end
 return m
end
local function prompt(parent,pos,cx,cz,below)
 local anchor=makePart(parent,"Passage",Vector3.new(.25,.25,.25),CFrame.new(pos),Enum.Material.SmoothPlastic,Color3.new(),false)
 anchor.Transparency=1
 local p=Instance.new("ProximityPrompt")
 p.ActionText=if below then "Subir à superfície" else "Descer à caverna"
 p.ObjectText="Escada"; p.KeyboardKeyCode=Enum.KeyCode.F; p.GamepadKeyCode=Enum.KeyCode.ButtonX
 p.MaxActivationDistance=10; p.RequiresLineOfSight=false; p.HoldDuration=.15; p.Parent=anchor
 p.Triggered:Connect(function(player) callback(player,cx,cz,below,pos) end)
end
function Caves.decorate(cx,cz,parent,height)
 if not plan or not plan.sites[key(cx,cz)] then return end
 local k=key(cx,cz)
 local patch=Layout.patchAt(layout,cx,cz)
 if patch and patch.id=="river_valley" and (not layout.natural or Layout.seen({explored=layout.natural.protected},cx,cz)) then gates[k]=false; return end
 if gates[k]==false then return end
 local gate=gates[k]
 local starter=plan.starter
 local guaranteed=starter and starter.cx==cx and starter.cz==cz
 if not gate and guaranteed then
  local x,z=starter.x,starter.z
  local y=height(x,z); local lo=y
  for _,dx in ipairs({-8,0,8}) do for _,dz in ipairs({-8,0,8}) do lo=math.min(lo,height(x+dx,z+dz)) end end
  gate={x=x,y=y,z=z,bottom=math.max(-16,math.min(y-16,lo-12)),hub=model:hub(cx,cz)}; gates[k]=gate
 end
 if not gate then
  local hub=model:hub(cx,cz)
  if not hub or hub.clearance<2.4 then gates[k]=false; return end
  local trees={}
  for _,m in ipairs(parent:GetChildren()) do if m:IsA("Model") and m.Name:sub(1,5)=="Tree_" then table.insert(trees,m:GetPivot().Position) end end
  local offset=Math.hash(seed,cx,cz)%64
  for attempt=0,63 do
   local index=(offset+attempt*37)%64
   -- Site search follows BPG: central 8x8 metre region, flat ground, away from trees.
   local x,z=cx*64+(4+index%8+.5)*4,cz*64+(4+math.floor(index/8)+.5)*4
   local y=height(x,z); local lo,hi=y,y
   local clear=(x*x+z*z)>36^2 and not Water.surfaceAt(Vector3.new(x,y,z))
   for _,t in ipairs(trees) do if (t.X-x)^2+(t.Z-z)^2<13.2^2 then clear=false; break end end
   if clear then
    for _,dx in ipairs({-12,-4,0,4,12}) do for _,dz in ipairs({-12,-4,0,4,12}) do
     local v=height(x+dx,z+dz); lo=math.min(lo,v); hi=math.max(hi,v)
     local sea=Water.surfaceAt(Vector3.new(x+dx,v,z+dz)); if sea and sea>v then clear=false end
    end end
    if clear and hi-lo<11.2 and lo>18 then
     gate={x=x,y=y,z=z,bottom=math.min(y-16,lo-12),hub=hub}; gates[k]=gate; break
    end
   end
  end
  if not gate then gates[k]=false; return end
 end
 -- Dark shaft with irregular stone lip, no floating marker.
 local gx,gz=gate.x,gate.z
 local lo,hi=gate.y,gate.y
 for i=0,15 do
  local a=i*math.pi/8
  local h=height(gx+math.cos(a)*10,gz+math.sin(a)*10)
  lo=math.min(lo,h); hi=math.max(hi,h)
 end
 local bottom=math.floor(math.min(gate.bottom,lo-14)/4)*4
 bottom=math.max(-20,bottom)
 gate.bottom=bottom
 local top=math.ceil((hi+12)/4)*4
 -- Keep all terrain edits within this entrance's chunk.
 local x0,z0=cx*64,cz*64
 for x=math.floor((gx-12)/4)*4,math.floor((gx+12)/4)*4,4 do
  for z=math.floor((gz-12)/4)*4,math.floor((gz+12)/4)*4,4 do
   if x>=x0 and x<x0+64 and z>=z0 and z<z0+64 and (x+2-gx)^2+(z+2-gz)^2<=10.4^2 then
    terrain:FillRegion(Region3.new(Vector3.new(x,bottom,z),Vector3.new(x+4,top,z+4)),4,Enum.Material.Air)
   end
  end
 end
 if guaranteed then
  for _,m in ipairs(parent:GetChildren()) do
   if m:IsA("Model") or m:IsA("BasePart") then
    local p=m:GetPivot().Position
    if (p.X-gx)^2+(p.Z-gz)^2<=12^2 then m:Destroy() end
   end
  end
 end
 local shaft=Instance.new("Model"); shaft.Name="CaveEntrance"; shaft.Parent=parent
 local dark=Color3.fromRGB(6,7,7)
 -- A noncolliding black depth mask hides the sunlit floor; characters pass through it.
 local disk=makePart(shaft,"ShaftDarkness",Vector3.new(.2,18.6,18.6),CFrame.new(gx,lo-3.5,gz)*CFrame.Angles(0,0,math.pi/2),Enum.Material.SmoothPlastic,dark,false)
 disk.Shape=Enum.PartType.Cylinder; disk.CastShadow=false
 for i=0,13 do
  local a=i*math.pi*2/14
  local rx,rz=math.cos(a),math.sin(a)
  local x,z=gx+rx*9.6,gz+rz*9.6
  local y=height(x,z)
  local h=math.max(4,y-bottom)
  local cf=CFrame.lookAt(Vector3.new(x,bottom+h*.5,z),Vector3.new(gx,bottom+h*.5,gz))
  -- Solid overlapping wall segments close the gaps left by the voxel cut.
  -- Their inner face stays behind the visible lip, leaving the shaft open.
  local wall=makePart(shaft,"DarkStoneWall",Vector3.new(4.7,h+.3,1.3),cf*CFrame.new(0,.15,0),Enum.Material.Slate,Color3.fromRGB(27,28,27),true)
  wall.CastShadow=false
  local tint=48+Math.hash(seed,cx*17+i,cz)%17
  local rim=makePart(shaft,"StoneLip",Vector3.new(4.9,1.65+(i%3)*.35,2.5),CFrame.lookAt(Vector3.new(x,y+.1,z),Vector3.new(gx,y+.1,gz))*CFrame.Angles(0,0,math.rad((i%3-1)*7)),Enum.Material.Slate,Color3.fromRGB(tint,tint+2,tint),true)
 end
 ladder(shaft,gx,bottom,gz-7,math.max(8,hi-bottom+1.5))
 prompt(shaft,Vector3.new(gx,lo-1,gz-5),cx,cz,false)
end
-- Cartography must not cause new chunks to generate.
function Caves.knownGate(cx,cz) return gates[key(cx,cz)] or nil end
function Caves.gate(cx,cz)
 local k=key(cx,cz)
 if gates[k]==nil and plan.sites[k] then ensureSurface(cx,cz) end
 return gates[k] or nil
end
-- Greedy rectangles avoid one replicated part per voxel.
local function rivers(parent,grid,x0,z0)
 for z=1,N do
  for x=1,N do
   local kind=grid[z][x]
   if not kind then continue end
   local w,h=1,1
   while grid[z][x+w]==kind do w+=1 end
   while z+h<=N do
    local full=true
    for i=x,x+w-1 do if grid[z+h][i]~=kind then full=false; break end end
    if not full then break end
    h+=1
   end
   for j=z,z+h-1 do for i=x,x+w-1 do grid[j][i]=nil end end
   local px,pz=x0+(x-1+w/2)*4,z0+(z-1+h/2)*4
   if kind=="ice" then
    local ice=Water.createIce(parent,px,pz,LEVEL,w*4,h*4)
    ice.Material=Enum.Material.Ice
    ice.Color=Color3.fromRGB(18,68,79)
    ice.Reflectance=.12
   else
    Water.create(parent,px,pz,LEVEL,4,{zone=if Caves.tropical(px,pz) then "grotto" else "cave",width=w*4,length=h*4,depth=28,color=Color3.fromRGB(18,75,83),transparency=.32})
   end
  end
 end
end
-- Paired facets share a ridge. Bury the wide end in the terrain and
-- keep the silhouette clear of the walking surface and ladders.
local function spire(parent,origin,length,radius,hanging,lit,clearance)
 local frame=origin*CFrame.Angles(0,0,hanging and math.pi or 0)
 for side=-1,1,2 do
  local p=Instance.new("WedgePart")
  p.Name="GlacialShard"
  p.Size=Vector3.new(radius*.87,length,radius)
  p.CFrame=frame*CFrame.new(0,length*.5,side*radius*.5)*CFrame.Angles(0,side==1 and math.pi or 0,0)
  p.Color=side==1 and Color3.fromRGB(55,141,166) or Color3.fromRGB(116,208,214)
  p.Material=Enum.Material.Ice
  p.Anchored=true
  p.CastShadow=false
  p.CanCollide=false
  p.CanTouch=false
  p.CanQuery=false
  p.Parent=parent
  if hanging and side==1 then
   p.Material=Enum.Material.Neon
   p.Color=Color3.fromRGB(37,106,124)
  end
  if lit and side==1 then
   local tip=Instance.new("Attachment")
   tip.Position=Vector3.new(0,length*.45,radius*.46)
   tip.Parent=p
   local glow=Instance.new("PointLight")
   glow.Color=Color3.fromRGB(73,234,238)
   glow.Range=math.clamp(clearance-length+16,23,60)
   glow.Brightness=1.25
   glow.Shadows=false
   glow.Parent=tip
  end
 end
end

local function frost(parent,cx,cz)
 local rng=Random.new(bit32.bxor(seed,cx*73856093,cz*19349663))
 local hub=model:hub(cx,cz)
 local clusters,foot,lit=0,false,false
 for attempt=1,14 do
  local x,z=cx*64+rng:NextInteger(2,13)*4+2,cz*64+rng:NextInteger(2,13)*4+2
  local y,h,cold,ice=Caves.height(x,z)
  if Mines.reserved(x,z) or Expeditions.reserved(x,z) or not cold or h<19 or (x-hub.x*4)^2+(z-hub.z*4)^2<17^2 then continue end
  local hanging=ice or foot or (clusters==0 and h>=32)
  local length=math.min(h-12,rng:NextNumber(10,29))
  if not hanging then
   local _,near=Caves.height(x+8,z+4)
   if near>18 and attempt<10 then continue end
   foot=true
   length=math.min(length,12)
  end
  local at=CFrame.new(x,hanging and y+h+2 or y-1.7,z)*CFrame.Angles(0,rng:NextNumber(0,6.28),0)
  local radius=length*.24
  spire(parent,at,length,radius,hanging,hanging and not lit,h)
  lit=lit or hanging
  spire(parent,at*CFrame.new(radius*.68,0,0)*CFrame.Angles(.14,.65,-.23),length*.68,radius*.67,hanging,false)
  clusters+=1
  if clusters==3 then break end
 end
end

function Caves.generate(cx,cz)
 if not Caves.valid(cx,cz) or Caves.has(cx,cz) then return end
 local x0,z0=cx*64,cz*64
 local hasFrost,hasSandstone,hasGrove=false,false,false
 local grid=table.create(N)
 for z=1,N do grid[z]=table.create(N) end
 local mats,occ=table.create(N),table.create(N)
 for x=1,N do
  local mx,ox=table.create(NY),table.create(NY); mats[x],occ[x]=mx,ox
  for y=1,NY do mx[y]=table.create(N); ox[y]=table.create(N) end
  for z=1,N do
   local floor,clearance,frozen,river,_,strata,lush=Caves.height(x0+(x-.5)*4,z0+(z-.5)*4)
   hasGrove=hasGrove or lush==true
   hasSandstone=hasSandstone or strata~=nil
   hasFrost=hasFrost or frozen
   local roof=floor+clearance
   if river then
    grid[z][x]=if frozen then "ice" else "water"
    if frozen then floor-=4 end
   end
   for y=1,NY do
    local bottom=MIN+(y-1)*4
    -- Rock outside the opening, smooth fractional floor and ceiling.
    local empty=math.clamp((math.min(roof,bottom+4)-math.max(floor,bottom))/4,0,1)
    local solid
    if clearance<1 then solid=1
    elseif bottom+4<=floor or bottom>=roof then solid=1
    elseif bottom>=floor and bottom+4<=roof then solid=0
    else solid=1-empty end
    mx[y][z]=if solid<=.01 then Enum.Material.Air elseif lush then (if not river and clearance>7 and bottom<floor and bottom>=floor-5 then Enum.Material.LeafyGrass else Enum.Material.Slate) elseif strata then (if bottom<floor and bottom>=floor-6 and clearance>8 then strata else Enum.Material.Sandstone) elseif frozen then (if bottom>=floor+4 or clearance<12 or river then Enum.Material.Glacier else Enum.Material.Snow) else Enum.Material.Rock
    ox[y][z]=solid
   end
  end
 end
 local region=Region3.new(Vector3.new(x0,MIN,z0),Vector3.new(x0+64,MAX,z0+64)):ExpandToGrid(4)
 terrain:WriteVoxels(region,4,mats,occ)
 local f=Instance.new("Folder"); f.Name=key(cx,cz); f.Parent=folder
 rivers(f,grid,x0,z0)
 if History.versionAt(layout,"cave",cx,cz)>=5 and hasFrost then frost(f,cx,cz) end
 entries[key(cx,cz)]={x=cx,z=cz,folder=f}
 local gate=Caves.gate(cx,cz)
 Minerals.populate(cx,cz,f,decorationHeight,model:hub(cx,cz),gate~=nil,History.versionAt(layout,"cave",cx,cz)>=3)
 if hasGrove then Jungle.grove(f,cx,cz,seed,decorationHeight,model:hub(cx,cz),Minerals.depleted) end
 if hasSandstone then Minerals.sandstone(cx,cz,f,decorationHeight,model:hub(cx,cz)) end
 Mines.generate(cx,cz,f,Caves)
 Expeditions.generate(cx,cz,f)
 if deepDecorator then deepDecorator(cx,cz,f) end
 if gate then
  local h=gate.hub; local x,z=h.x*4,h.z*4
  local floor,clearance=Caves.height(x,z)
  ladder(f,x,floor,z-2.2,math.max(7,clearance-1))
  prompt(f,Vector3.new(x,floor+4,z),cx,cz,true)
 end
end
function Caves.remove(cx,cz)
 local k=key(cx,cz); local e=entries[k]; if not e then return end
 terrain:FillBlock(CFrame.new(cx*64+32,(MIN+MAX)/2,cz*64+32),Vector3.new(64,MAX-MIN,64),Enum.Material.Air)
 e.folder:Destroy(); entries[k]=nil
end
function Caves.autoGate(pos)
 local x,z=math.floor(pos.X/64),math.floor(pos.Z/64)
 local g=gates[key(x,z)]
 if g and (pos.X-g.x)^2+(pos.Z-g.z)^2<7.5^2 and pos.Y<g.y-1.5 and pos.Y>g.bottom-6 then return x,z,g end
end
function Caves.destination(cx,cz,below)
 local g=Caves.gate(cx,cz)
 if not g then return nil end
 if below then
  -- Return to dry ground next to the same shaft, not directly above the hole.
  return g.x,g.z+15
 end
 return g.hub.x*4,g.hub.z*4+5.6
end
return Caves

