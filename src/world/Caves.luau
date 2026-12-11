-- Separate streamed underground layer; surface shafts and cave ladders share chunk IDs.
local Math=require(script.Parent:WaitForChild("CaveLayout"))
local Layout=require(script.Parent:WaitForChild("WorldLayout"))
local Bits=require(script.Parent:WaitForChild("TreeBits"))
local Caves={}
local terrain=workspace.Terrain
local MIN,MAX,BASE=-320,-184,-300
local SIZE,N=64,16
local NY=(MAX-MIN)/4
local seed,layout,plan,model,folder,callback,ensureSurface
local entries,gates={},{}
local function key(x,z) return x..":"..z end
function Caves.plan(record)
 if record.cavePlan then return record.cavePlan,false end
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
 local result={version=1,sites={}}
 for cz=math.floor(b.minZ/6),math.floor(b.maxZ/6) do
  for cx=math.floor(b.minX/6),math.floor(b.maxX/6) do
   local h=Math.hash(record.seed,cx+531,cz+889)
   local x,z=cx*6+1+h%4,cz*6+1+bit32.rshift(h,8)%4
   if x>b.minX and x<b.maxX and z>b.minZ and z<b.maxZ and not blocked[key(x,z)] and not Layout.seen(record.layout,x,z) then
    result.sites[key(x,z)]=true
   end
  end
 end
 return result,true
end
function Caves.init(record,travel,ensure)
 seed=record.seed; layout=record.layout; plan=record.cavePlan
 assert(plan.version==1,"Unsupported cave layout version")
 model=Math.new(seed,record.width/8)
 callback=travel; ensureSurface=ensure
 folder=Instance.new("Folder"); folder.Name="CaveChunks"; folder.Parent=workspace
end
function Caves.valid(x,z) return Layout.inside(layout.bounds,x,z) end
function Caves.has(x,z) return entries[key(x,z)]~=nil end
function Caves.entries() return entries end
function Caves.height(x,z)
 local f,h=model:sample(x/4,z/4)
 return BASE+f*4,h*4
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
 if gates[k]==false then return end
 local gate=gates[k]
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
   local clear=(x*x+z*z)>36^2
   for _,t in ipairs(trees) do if (t.X-x)^2+(t.Z-z)^2<13.2^2 then clear=false; break end end
   if clear then
    for _,dx in ipairs({-12,-4,0,4,12}) do for _,dz in ipairs({-12,-4,0,4,12}) do
     local v=height(x+dx,z+dz); lo=math.min(lo,v); hi=math.max(hi,v)
    end end
    if hi-lo<11.2 and lo>18 then
     gate={x=x,y=y,z=z,bottom=math.min(y-12,lo-8),hub=hub}; gates[k]=gate; break
    end
   end
  end
  if not gate then gates[k]=false; return end
 end
 -- Actual circular depression in the terrain, bounded by a rock floor.
 local bottom=math.floor(gate.bottom/4)*4
 local top=math.ceil((gate.y+18)/4)*4
 local gx,gz=gate.x,gate.z
 for x=math.floor((gx-8)/4)*4,math.floor((gx+8)/4)*4,4 do
  for z=math.floor((gz-8)/4)*4,math.floor((gz+8)/4)*4,4 do
   if (x+2-gx)^2+(z+2-gz)^2<=7.7^2 then
    terrain:FillBlock(CFrame.new(x+2,(bottom+top)/2,z+2),Vector3.new(4,top-bottom,4),Enum.Material.Air)
   end
  end
 end
 ladder(parent,gx,bottom,gz-5.6,math.max(8,gate.y-bottom))
 prompt(parent,Vector3.new(gx,gate.y-1,gz-4),cx,cz,false)
end
function Caves.gate(cx,cz)
 local k=key(cx,cz)
 if gates[k]==nil and plan.sites[k] then ensureSurface(cx,cz) end
 return gates[k] or nil
end
function Caves.generate(cx,cz)
 if not Caves.valid(cx,cz) or Caves.has(cx,cz) then return end
 local x0,z0=cx*64,cz*64
 local mats,occ=table.create(N),table.create(N)
 for x=1,N do
  local mx,ox=table.create(NY),table.create(NY); mats[x],occ[x]=mx,ox
  for y=1,NY do mx[y]=table.create(N); ox[y]=table.create(N) end
  for z=1,N do
   local floor,clearance=Caves.height(x0+(x-.5)*4,z0+(z-.5)*4)
   local roof=floor+clearance
   for y=1,NY do
    local bottom=MIN+(y-1)*4
    -- Rock outside the opening, smooth fractional floor and ceiling.
    local empty=math.clamp((math.min(roof,bottom+4)-math.max(floor,bottom))/4,0,1)
    local solid=1-empty
    mx[y][z]=if solid<=.001 then Enum.Material.Air else Enum.Material.Rock
    ox[y][z]=solid
   end
  end
 end
 local region=Region3.new(Vector3.new(x0,MIN,z0),Vector3.new(x0+64,MAX,z0+64)):ExpandToGrid(4)
 terrain:WriteVoxels(region,4,mats,occ)
 local f=Instance.new("Folder"); f.Name=key(cx,cz); f.Parent=folder
 entries[key(cx,cz)]={x=cx,z=cz,folder=f}
 local gate=Caves.gate(cx,cz)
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
 if g and (pos.X-g.x)^2+(pos.Z-g.z)^2<5.8^2 and pos.Y<g.y-1.5 and pos.Y>g.bottom-5 then return x,z,g end
end
function Caves.destination(cx,cz,below)
 local g=Caves.gate(cx,cz)
 if not g then return nil end
 if below then
  -- Return to dry ground next to the same shaft, not directly above the hole.
  return g.x,g.z+10.6
 end
 return g.hub.x*4,g.hub.z*4+5.6
end
return Caves
