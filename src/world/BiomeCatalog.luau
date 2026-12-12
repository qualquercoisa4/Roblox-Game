-- Immutable additive regions. Keep all existing profile IDs/revisions available.
local Catalog={}
local Forest=require(script.Parent:WaitForChild("ForestV1"))
local Water=require(game:GetService("ReplicatedStorage"):WaitForChild("WaterSurface"))
local function smooth(a,b,x) local t=math.clamp((x-a)/(b-a),0,1); return t*t*(3-2*t) end
local function edge(p,x,z) return math.min(x-p.minX*64,(p.maxX+1)*64-x,z-p.minZ*64,(p.maxZ+1)*64-z) end
local function seedFor(record,cx,cz,salt) return (record.seed+cx*73856093+cz*19349663+salt)%2147483647 end
local ray=RaycastParams.new(); ray.FilterType=Enum.RaycastFilterType.Include; ray.FilterDescendantsInstances={workspace.Terrain}; ray.IgnoreWater=true
local function ground(x,z,height)
 local hit=workspace:Raycast(Vector3.new(x,115,z),Vector3.new(0,-145,0),ray)
 return if hit then hit.Position.Y else height(x,z)
end
local function cactus(parent,x,y,z,scale,yaw)
 local model=Instance.new("Model"); model.Name="DesertCactus"; model.Parent=parent
 local cf=CFrame.new(x,y,z)*CFrame.Angles(0,yaw,0)
 local function stem(a,b,r,color)
  a=cf:PointToWorldSpace(a*scale); b=cf:PointToWorldSpace(b*scale)
  local d=b-a; local side=d.Unit
  local up=if math.abs(side.Y)>.95 then Vector3.zAxis else Vector3.yAxis
  local part=Instance.new("Part"); part.Name="CactusStem"; part.Shape=Enum.PartType.Cylinder
  part.Size=Vector3.new(d.Magnitude+r*scale*.35,r*2*scale,r*2*scale)
  part.CFrame=CFrame.fromMatrix((a+b)/2,side,(up-side*up:Dot(side)).Unit)
  part.Material=Enum.Material.SmoothPlastic; part.Color=color; part.Anchored=true; part.CanCollide=true; part.CanTouch=false; part.Parent=model
 end
 local green=Color3.fromRGB(68,120,68); local light=Color3.fromRGB(83,136,78)
 stem(Vector3.new(0,0,0),Vector3.new(0,11.2,0),1.08,green)
 stem(Vector3.new(0,3.8,0),Vector3.new(-2.6,4.3,0),.62,green)
 stem(Vector3.new(-2.6,4.1,0),Vector3.new(-2.6,8.1,0),.59,light)
 stem(Vector3.new(0,5.8,0),Vector3.new(2.36,6.25,0),.62,green)
 stem(Vector3.new(2.36,6.1,0),Vector3.new(2.36,9.8,0),.55,light)
end
Catalog.cactus=cactus
local function desert(record,patch)
 local shift=record.seed%8191*.13
 return {
  height=function(x,z,base)
   -- Original dunes: 18 + 3.1 relief + 1.35 sinusoidal detail, converted to studs.
   local dune=72+12.4*math.noise(x/140+shift,z/140+shift,5)+5.4*math.sin(x*.02625+z*.01125+math.noise(x/43,z/43,shift)*1.9)
   return base(x,z)*.22+dune*.78
  end,
  surface=function() return Enum.Material.Sand end,
  populate=function(parent,cx,cz,sx,sz,height)
   local rng=Random.new(seedFor(record,cx,cz,7643))
   -- The inner transition ring fades forest vegetation rather than leaving a bare grass strip.
   if edge(patch,cx*64+32,cz*64+32)<128 then
    Forest.populate(parent,cx,cz,sx,sz,height)
    for _,obj in ipairs(parent:GetChildren()) do
     if obj:IsA("Model") or obj:IsA("BasePart") then local p=obj:GetPivot().Position; if edge(patch,p.X,p.Z)>64 then obj:Destroy() end end
    end
   end
   for i=1,3 do
    local x,z=cx*64+rng:NextNumber(6,58),cz*64+rng:NextNumber(6,58)
    if edge(patch,x,z)>64 and rng:NextNumber()>=.35 then
     cactus(parent,x,ground(x,z,height),z,rng:NextNumber(.65,1.15),rng:NextNumber(0,math.pi*2))
    end
   end
  end
 }
end
local function river(record,patch)
 -- Seeded curved drainages, inspired by BPG7's quadratic courses, meanders and tributaries.
 -- Courses end in inland pools so no protected coastline or previously explored chunk is rewritten.
 local rng=Random.new(seedFor(record,patch.minX,patch.minZ,92851))
 local mx,mz=(patch.minX+patch.maxX+1)*32,(patch.minZ+patch.maxZ+1)*32
 local span=(patch.maxX-patch.minX+1)*64
 local theta=rng:NextNumber(0,math.pi*2)
 local dir=Vector2.new(math.cos(theta),math.sin(theta)); local normal=Vector2.new(-dir.Y,dir.X)
 local center=Vector2.new(mx,mz)
 local segments={}
 local function course(a,b,c,width,phase)
  local prev=a
  for i=1,40 do
   local t=i/40
   local point=a:Lerp(b,t):Lerp(b:Lerp(c,t),t)+normal*math.sin(t*math.pi*4.4+phase)*math.sin(t*math.pi)*span*.045
   table.insert(segments,{a=prev,b=point,w=width}); prev=point
  end
 end
 local a=center-dir*span*.28; local c=center+dir*span*.28
 local b=center+normal*span*rng:NextNumber(-.12,.12)
 local width=rng:NextNumber(16,24)
 course(a,b,c,width,rng:NextNumber(0,math.pi*2))
 local join=segments[20].b
 course(center+normal*span*.25,center+normal*span*.12-dir*span*.08,join,width*.65,rng:NextNumber(0,math.pi*2))
 local level=34
 local cache={}
 local function info(x,z)
  local cx,cz=math.floor(x/64),math.floor(z/64)
  local k=cx..":"..cz
  local list=cache[k]
  if not list then
   list={}
   for _,seg in ipairs(segments) do
    local minX,maxX=math.min(seg.a.X,seg.b.X)-180,math.max(seg.a.X,seg.b.X)+180
    local minZ,maxZ=math.min(seg.a.Y,seg.b.Y)-180,math.max(seg.a.Y,seg.b.Y)+180
    if cx*64<=maxX and (cx+1)*64>=minX and cz*64<=maxZ and (cz+1)*64>=minZ then table.insert(list,seg) end
   end
   cache[k]=list
  end
  local p=Vector2.new(x,z); local best=math.huge
  for _,seg in ipairs(list) do
   local d=seg.b-seg.a; local t=math.clamp((p-seg.a):Dot(d)/math.max(.001,d:Dot(d)),0,1)
   local distance=(p-(seg.a+d*t)).Magnitude
   best=math.min(best,distance-seg.w)
  end
  -- Widen the two ends into pools, and the join naturally merges both branches.
  best=math.min(best,(p-a).Magnitude-width*1.8,(p-c).Magnitude-width*1.9)
  return best
 end
 return {
  mapWater=function(x,z,height) return info(x,z)<5 and height<level end,
  height=function(x,z,base)
   local h=base(x,z); local d=info(x,z)
   local bank=math.clamp(48+math.abs(h-level)*1.35,56,140)
   if d>=bank then return h end
   local bed=level-10+12.2*smooth(-width*.85,5.2,d)
   return bed+(h-bed)*smooth(5.2,bank,d)
  end,
  surface=function(x,z,base) return if info(x,z)<8 then Enum.Material.Sand else base end,
  populate=function(parent,cx,cz,sx,sz,height)
   Forest.populate(parent,cx,cz,sx,sz,height)
   for _,obj in ipairs(parent:GetChildren()) do
    if obj:IsA("Model") or obj:IsA("BasePart") then
     local at=obj:GetPivot().Position
     if info(at.X,at.Z)<(if obj:IsA("Model") then 10 else 3) then obj:Destroy() end
    end
   end
   -- Merge strips of four-stud cells; the voxel bank occludes their outside edges.
   for iz=0,15 do
    local z=cz*64+iz*4+2; local start=nil
    for ix=0,16 do
     local x=cx*64+ix*4+2
     local wet=ix<16 and info(x,z)<5 and height(x,z)<level+1
     if wet and not start then start=ix end
     if not wet and start then
      local length=(ix-start)*4
      Water.create(parent,cx*64+start*4+length*.5,z,level,4,{width=length,length=4,depth=20,color=Color3.fromRGB(58,139,150),transparency=.23})
      start=nil
     end
    end
   end
  end
 }
end
Catalog.Definitions={
 {id="desert",revision=1,side=14,profile=desert},
 {id="river_valley",revision=1,side=20,profile=river},
}
function Catalog.find(id,revision)
 for _,d in ipairs(Catalog.Definitions) do if d.id==id and d.revision==revision then return d end end
end
return Catalog
