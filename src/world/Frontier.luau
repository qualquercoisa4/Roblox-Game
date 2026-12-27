-- Additive sites only. Terrain revisions and resource IDs remain unchanged.
local Chunk=require(script.Parent.Chunks)
local Layout=require(script.Parent.WorldLayout)
local History=require(script.Parent.GenerationHistory)
local Buildings=require(script.Parent.Buildings)
local Achievements=require(script.Parent.Achievements)
local Mines=require(script.Parent.Mines)
local Desert=require(game.ReplicatedStorage.DesertRules)
local F={}
local V=Vector3.new
local sites,live={},{}
local loot={
 watchtower={{"ghost_feather",1},{"arrow_iron",10},{"wood_bow",1},{"patches",3}},
 fishing_hut={{"rusty_magnet",1},{"bait_common",6},{"bait_good",3},{"iron_hook",1}},
 shelter={{"return_ring",1},{"scavenger_bag",1},{"hare_cooked",3},{"fur",4},{"torch",5}},
 frozen={{"snowball",8},{"fur",3},{"ice_skates",1},{"iron_ore",4}},
 rooted={{"vine",5},{"honey",2},{"bee_stinger",4},{"symbiotic_seed",1}},
 petrified={{"fossil",4},{"sand_bag",3},{"gold_coin",12},{"iron_ore",5}},
}
local function chest(kind,cx,cz,x,y,z,angle,cave)
 local id=kind..":"..cx..":"..cz
 local slots=table.create(27,false)
 for i,s in ipairs(loot[kind]) do slots[i]={id=s[1],n=s[2]} end
 return Buildings.addGenerated(id,{kind="chest",variant=kind,locked=cave or nil,slots=slots,
  angle=angle,mount="floor",layer=if cave then "cave" else "surface",p={x,y,z}})
end
local function cabin(kind,cx,cz)
 local x,z=cx*64+32,cz*64+32
 local angle=0
 if kind=="fishing_hut" then
  local found=false
  for i=0,3 do
   angle=i*math.pi/2
   local px,pz=x+math.sin(angle)*21,z+math.cos(angle)*21
   local _,level,wet=Chunk.paintSample(px,pz)
   if wet and Chunk.riverAt(px,pz) and math.abs(level-Chunk.height(x,z))<5 then found=true; break end
  end
  if not found then return end
 end
 local lo,hi=math.huge,-math.huge
 for dx=-8,8,4 do for dz=-8,8,4 do
  local biome,y,wet=Chunk.paintSample(x+dx,z+dz)
  if wet or (kind=="shelter" and biome~="snow") or (kind=="watchtower" and biome~="forest") then return end
  lo=math.min(lo,y); hi=math.max(hi,y)
  if hi-lo>3 then return end
 end end
 local y=hi+.4
 local at=CFrame.new(x,y,z)*CFrame.Angles(0,angle,0)*V(0,if kind=="watchtower" then 26 else 0,-4)
 if chest(kind,cx,cz,at.X,at.Y,at.Z,angle,false) then
  table.insert(sites,{kind=kind,cx=cx,cz=cz,x=x,y=y,z=z,angle=angle})
  return true
 end
end
local variants={snow="frozen",jungle="rooted",desert="petrified"}
local function underground(kind,cx,cz,caves,deep)
 if deep.site(cx,cz) then return end
 local x,y,z=caves.safeCenter(cx,cz)
 if math.abs(x-cx*64-32)>26 or math.abs(z-cz*64-32)>26 then return end
 local test=({frozen=caves.frozen,rooted=caves.tropical,petrified=caves.sandstone})[kind]
 if not test(x,z) then return end
 for dx=-4,4,4 do for dz=-4,4,4 do
  local floor,h,_,wet=caves.height(x+dx,z+dz)
  if wet or h<10 or math.abs(y-floor)>1.3 or Mines.reserved(x+dx,z+dz) then return end
  y=math.max(floor,y)
 end end
 return {x,y,z}
end
-- A spent chest still occupies a quota slot. The two ledgers can overlap
-- during recovery, so count each deterministic ID only once.
local function existing(record)
 local occupied={rooted={},frozen={},petrified={}}
 for _,ledger in ipairs({record.buildings or {},record.layout.collected or {}}) do
  for id in pairs(ledger) do
   local kind,x,z=id:match("^(%a+):(%-?%d+):(%-?%d+)$")
   if occupied[kind] then occupied[kind][id]={tonumber(x),tonumber(z)} end
  end
 end
 return occupied
end

local function distributeCaves(record,pool,kind,occupied,caves,deep)
 local needed=Desert.quota(#pool)
 for _ in pairs(occupied) do needed-=1 end
 if needed<=0 then return end
 local l,plan=record.layout,record.cavePlan
 local candidates,available={},{}
 for _,p in ipairs(pool) do
  local x,z=p[1],p[2]
  local k=x..":"..z
  if math.abs(x)+math.abs(z)<3 or Layout.seen(l.generationHistory.layers.cave,x,z)
   or plan.sites[k] or (plan.expeditions or {})[k] or occupied[kind..":"..k] then continue end
  p.distance=256
  available[x]=available[x] or {}
  available[x][z]=true
  table.insert(candidates,p)
 end
 -- Prefer junctions with surrounding biome on all sides over isolated tips.
 for _,p in ipairs(candidates) do
  local weight=0
  for dx=-5,5 do
   local row=available[p[1]+dx]
   if not row then continue end
   for dz=-5,5 do
    if row[p[2]+dz] then weight+=1 end
   end
  end
  p.weight=(weight+32)^2
 end
 -- Farthest-first traversal. Keep the minimum distance incrementally and
 -- sample cave geometry only when a candidate could improve the selection.
 local function include(site)
  for _,p in ipairs(candidates) do
   p.distance=math.min(p.distance,(p[1]-site[1])^2+(p[2]-site[2])^2)
  end
 end
 for _,site in pairs(occupied) do include(site) end
 local checks=0
 while needed>0 do
  local best
  for _,p in ipairs(candidates) do
   if p.distance==0 or (best and p.distance*p.weight<=best.distance*best.weight) then continue end
   if not p.at then
    checks+=1
    if checks%128==0 then task.wait() end
    p.at=underground(kind,p[1],p[2],caves,deep)
    if not p.at then p.distance=0; continue end
   end
   best=p
  end
  if not best then break end
  local at=best.at
  if chest(kind,best[1],best[2],at[1],at[2],at[3],0,true) then
   History.note(l,"cave",best[1],best[2],0)
   include(best)
   needed-=1
   if needed%16==0 then task.wait() end
  else best.distance=0 end
 end
end

function F.init(record,caves,deep,camps)
 local l=record.layout
 local changed=not l.frontier or not l.caveCacheRevision
 sites=l.frontier or {}
 if changed then
  History.refresh(record)
  local occupied=existing(record)
  local rng=Random.new(record.seed+89341)
  local pools={snow={},forest={},jungle={},desert={}}
  local b=l.bounds
  for cx=b.minX,b.maxX do
   for cz=b.minZ,b.maxZ do
    local pool=pools[Chunk.biome(cx*64+32,cz*64+32)]
    if pool then table.insert(pool,{cx,cz}) end
   end
   if cx%16==0 then task.wait() end
  end
  local function distributeSurface(pool,kind,count)
   for i,p in ipairs(pool) do
    if count<=0 then break end
    if i%128==0 then task.wait() end
    local cx,cz=p[1],p[2]
    local k=cx..":"..cz
    if math.abs(cx)+math.abs(cz)<3 or Layout.seen(l.generationHistory.layers.surface,cx,cz)
     or record.cavePlan.sites[k] or (record.cavePlan.expeditions or {})[k]
     or Layout.seen(l,cx,cz) or Layout.patchAt(l,cx,cz) then continue end
    if cabin(kind,cx,cz) then History.note(l,"surface",cx,cz,0); count-=1 end
   end
  end
  for _,biome in ipairs({"forest","snow","desert","jungle"}) do
   local pool=pools[biome]
   for i=#pool,2,-1 do local j=rng:NextInteger(1,i); pool[i],pool[j]=pool[j],pool[i] end
   if not l.frontier then
    local target=({Small=2,Medium=3,Large=5,Colossal=7})[record.size] or 2
    if biome=="forest" then distributeSurface(pool,"fishing_hut",target); distributeSurface(pool,"watchtower",target)
    elseif biome=="snow" then distributeSurface(pool,"shelter",target) end
   end
   local kind=variants[biome]
   if kind then distributeCaves(record,pool,kind,occupied[kind],caves,deep) end
  end
  l.frontier=sites
  l.caveCacheRevision=2
 end
 local clear=table.clone(camps)
 for _,s in ipairs(sites) do table.insert(clear,s) end
 Chunk.setCamps(clear)
 return changed
end

local function build(s)
 local m=Instance.new("Model")
 m.Name=s.kind
 m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
 local cf=CFrame.new(s.x,s.y,s.z)*CFrame.Angles(0,s.angle,0)
 local oak,bark,slate,linen=Color3.fromHex("986743"),Color3.fromHex("51392e"),Color3.fromHex("435966"),Color3.fromHex("ddd4ac")
 local function block(name,size,x,y,z,color,roll,mat,yaw)
  local p=Instance.new("Part")
  p.Anchored=true; p.CanTouch=false; p.Name=name; p.Size=size
  p.CFrame=cf*CFrame.new(x,y,z)*CFrame.Angles(0,yaw or 0,roll or 0)
  p.Color=color; p.Material=mat or Enum.Material.Wood
  p.Parent=m
 end
 local tower=s.kind=="watchtower"
 local high=if tower then 26 else 0
 block("Deck",V(16,.65,15),0,high-.325,0,oak,0,Enum.Material.WoodPlanks)
 for _,side in ipairs({-1,1}) do
  for _,z in ipairs({-6.8,6.8}) do
   block("Post",V(.85,high+13,.85),7.3*side,(high+3)/2,z,bark)
   if tower then
    for y=6,18,12 do block("Brace",V(.55,18,.55),0,y,z,oak,side*.84) end
   end
  end
  block("Eave",V(10,.65,17),4.4*side,high+9,0,if s.kind=="shelter" then Color3.fromHex("e5f4ff") else slate,-side*.38,if s.kind=="shelter" then Enum.Material.Snow else Enum.Material.WoodPlanks)
  block("Rail",V(.5,3,14),side*7.55,high+1.5,0,oak,0,Enum.Material.WoodPlanks)
  if not tower then
   block("Lintel",V(.5,2,14),side*7.55,6.6,0,bark)
   block("Facade",V(4.8,7.5,.55),side*5.4,3.75,7,oak,0,Enum.Material.WoodPlanks)
   block("Shutter",V(.6,3,6),side*7.55,4.5,-4,oak)
  end
 end
 block("Ridge",V(.75,.7,17),0,high+11,0,bark)
 block("Rear",V(15,if tower then 3 else 7.5,.6),0,high+(if tower then 1.5 else 3.75),-7,oak,0,Enum.Material.WoodPlanks)
 if tower then
  local ladder=Instance.new("TrussPart")
  ladder.Size=V(2,30,2); ladder.CFrame=cf*CFrame.new(0,11,8.55)
  ladder.Color=oak; ladder.Material=Enum.Material.Wood; ladder.Anchored=true; ladder.Parent=m
  block("Mast",V(.3,7,.3),0,39,-5,bark)
  block("Pennant",V(4,2,.15),2,41,-5,Color3.fromHex("bb5940"),-.12,Enum.Material.Fabric)
 elseif s.kind=="shelter" then
  for _,side in ipairs({-1,1}) do
   block("Cot",V(3,1,7),side*5, .5,-2,bark)
   block("Quilt",V(3,.45,5),side*5,1.2,-1,slate,0,Enum.Material.Fabric)
   block("Pillow",V(2.7,.6,1.5),side*5,1.35,-4.5,linen,0,Enum.Material.Fabric)
   block("Cinders",V(.52,.46,3),0,.32,2,Color3.fromHex("312927"),0,nil,side*.75)
  end
  for i=1,9 do local a=i*math.pi*2/9
   block("Hearth",V(1.2,.6,.8),2*math.sin(a),.28,2+2*math.cos(a),slate,0,Enum.Material.Slate,a)
  end
 else
  for i=1,11 do block("Pier",V(5,.4,1.44),0,-.2,6.8+i*1.5,if i%2==0 then bark else oak) end
  for _,x in ipairs({-2.5,2.5}) do for z=10,22,6 do block("Pile",V(.66,13,.66),x,-5.4,z,bark) end end
  for i=1,3 do block("Rod",V(.18,8,.18),5+i*.45,3.8,-3,oak,.12*i) end
 end
 m.Parent=workspace
 return m
end
function F.tick(players)
 for _,s in ipairs(sites) do
  local near=false
  for p in pairs(players) do
   local hr=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
   if not hr or p:GetAttribute("WildsLayer")~="surface" or not p:GetAttribute("WildsSpawnReady") then continue end
   local d=(hr.Position-V(s.x,s.y,s.z)).Magnitude
   if d<320 then near=true end
   if d<21 then Achievements.record(p,"find_"..s.kind) end
  end
  if near and Chunk.has(s.cx,s.cz) then
   if not live[s] then live[s]=build(s) end
  elseif live[s] then live[s]:Destroy(); live[s]=nil end
 end
end
return F
