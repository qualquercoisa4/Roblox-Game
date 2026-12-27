-- Lightweight water volumes shared by coast, future rivers and client swimming.
-- A volume is a single flat, noncolliding part; only the terrain defines the bed.
local Collection=game:GetService("CollectionService")
local Water={}
Water.Tag="WildsWater"
local CELL=64
local cells,registered={},{}
local function key(x,z) return x..":"..z end
local function unregister(p)
 local list=registered[p]
 if not list then return end
 for _,k in ipairs(list) do
  local bucket=cells[k]
  if bucket then bucket[p]=nil; if not next(bucket) then cells[k]=nil end end
 end
 registered[p]=nil
end
local function register(p)
 if registered[p] or not p:IsA("BasePart") then return end
 local q=p.Position; local h=p.Size*.5
 -- Surface tiles are horizontal. Index their X/Z coverage, including rotated river segments.
 local right,look=p.CFrame.RightVector,p.CFrame.LookVector
 local ex=math.abs(right.X)*h.X+math.abs(look.X)*h.Z
 local ez=math.abs(right.Z)*h.X+math.abs(look.Z)*h.Z
 local list={}
 for x=math.floor((q.X-ex)/CELL),math.floor((q.X+ex-.001)/CELL) do
  for z=math.floor((q.Z-ez)/CELL),math.floor((q.Z+ez-.001)/CELL) do
   local k=key(x,z); local b=cells[k]
   if not b then b={}; cells[k]=b end
   b[p]=true; table.insert(list,k)
  end
 end
 registered[p]=list
end
Collection:GetInstanceAddedSignal(Water.Tag):Connect(register)
Collection:GetInstanceRemovedSignal(Water.Tag):Connect(unregister)
for _,p in ipairs(Collection:GetTagged(Water.Tag)) do register(p) end
function Water.create(parent,cx,cz,sea,size,options)
 options=options or {}
 local p=Instance.new("Part")
 p.Name="WaterSurface"; p.Size=Vector3.new(options.width or size,.12,options.length or size)
 p.CFrame=CFrame.new(cx,sea-.06,cz)
 p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false
 p.CastShadow=false; p.Reflectance=0; p.Material=Enum.Material.SmoothPlastic
 p.Color=options.color or Color3.fromRGB(63,132,148)
 p.Transparency=options.transparency or .16
 p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
 p:SetAttribute("FishZone",options.zone or "beach")
 p:SetAttribute("SurfaceY",sea); p:SetAttribute("MaxDepth",options.depth or 40)
 p.Parent=parent
 Collection:AddTag(p,Water.Tag)
 register(p)
 return p
end
local ray=RaycastParams.new()
ray.FilterType=Enum.RaycastFilterType.Include
ray.FilterDescendantsInstances={workspace.Terrain}
ray.IgnoreWater=true
function Water.createIce(parent,x,z,y,width,length)
 -- Solid to below the bed; liquid and ice strips share the same surface and cell edges.
 local p=Instance.new("Part"); p.Name="FrozenRiver"; p.Size=Vector3.new(width,24,length); p.CFrame=CFrame.new(x,y-12,z)
 p.Anchored=true; p.CanCollide=true; p.CanQuery=true; p.CanTouch=false; p.CastShadow=false; p.Material=Enum.Material.SmoothPlastic; p.Color=Color3.fromRGB(149,193,215); p.Transparency=0; p.Reflectance=0; p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
 p.CustomPhysicalProperties=PhysicalProperties.new(.92,.015,0,100,1); p:SetAttribute("WildsIce",true); p:SetAttribute("SurfaceY",y); p:SetAttribute("MaxDepth",24); p.Parent=parent; Collection:AddTag(p,Water.Tag); register(p); return p
end
local function surfaceAt(pos,ice)
 local bucket=cells[key(math.floor(pos.X/CELL),math.floor(pos.Z/CELL))]
 if not bucket then return nil end
 local best,zone,tile
 for p in pairs(bucket) do
  if p:IsDescendantOf(workspace) and (p:GetAttribute("WildsIce")==true)==ice then
   local localPos=p.CFrame:PointToObjectSpace(pos)
   if math.abs(localPos.X)<=p.Size.X*.5+.01 and math.abs(localPos.Z)<=p.Size.Z*.5+.01 then
    local y=p:GetAttribute("SurfaceY") or p.Position.Y+p.Size.Y*.5
    local maxDepth=p:GetAttribute("MaxDepth") or 40
    if pos.Y<=y+5 and pos.Y>=y-maxDepth-4 and (not best or y>best) then best=y; zone=p:GetAttribute("FishZone"); tile=p end
   end
  end
 end
 return best,zone,tile
end
function Water.surfaceAt(pos) return (surfaceAt(pos,false)) end
function Water.iceAt(pos) return (surfaceAt(pos,true)) end
function Water.sample(pos)
 local y,zone,tile=surfaceAt(pos,false)
 if not y then return nil end
 -- A tile can overlap the beach, but solid terrain above sea is never water.
 -- Start below the cave roof when measuring the submerged bed.
 local lift=if y < -180 then 3 else 128
 local hit=workspace:Raycast(Vector3.new(pos.X,y+lift,pos.Z),Vector3.new(0,-192,0),ray)
 if not hit then return nil end
 local depth=y-hit.Position.Y
 if depth<=.15 then return nil end
 return y,depth,zone,if tile:GetAttribute("IceExit") then tile else nil
end
-- Non-queryable river strips cannot be hit by the normal mouse ray.
function Water.aim(ray,limit)
 if math.abs(ray.Direction.Y)<.00001 then return end
 local seen={}
 local distance=limit
 local target
 for t=0,limit+4,4 do
  local pos=ray.Origin+ray.Direction*t
  local bucket=cells[key(math.floor(pos.X/CELL),math.floor(pos.Z/CELL))]
  if not bucket or seen[bucket] then continue end
  seen[bucket]=true
  for tile in pairs(bucket) do
   if tile:GetAttribute("WildsIce") then continue end
   local y=tile:GetAttribute("SurfaceY")
   local d=(y-ray.Origin.Y)/ray.Direction.Y
   if d>0 and d<distance then
    local at=ray.Origin+ray.Direction*d
    if Water.surfaceAt(at)==y then distance=d; target=at end
   end
  end
 end
 return target
end
return Water
