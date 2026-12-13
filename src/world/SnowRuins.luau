-- Additive structure placement. Plan and loot live in the same save as regular buildings.
local RS=game:GetService("ReplicatedStorage")
local Layout=require(script.Parent:WaitForChild("WorldLayout"))
local History=require(script.Parent:WaitForChild("GenerationHistory"))
local Chunk=require(script.Parent:WaitForChild("Chunks"))
local Buildings=require(script.Parent:WaitForChild("Buildings"))
local Rules=require(RS:WaitForChild("RuinRules"))
local M={}
local sites={}
function M.init(record)
 local layout=record.layout
 if layout.snowRuins and layout.snowRuins.version==Rules.Version then sites=layout.snowRuins.sites; return false end
 History.refresh(record)
 sites={}; layout.snowRuins={version=Rules.Version,sites=sites}
 local bounds=layout.bounds; local w=bounds.maxX-bounds.minX+1; local h=bounds.maxZ-bounds.minZ+1
 local rng=Random.new((record.seed+782129)%2147483647)
 local target=Rules.quota(record.size)
 local function fit(cx,cz)
  if not Layout.inside(bounds,cx,cz) or math.abs(cx)<4 and math.abs(cz)<4 then return nil end
  for dx=-1,1 do for dz=-1,1 do
   if Layout.seen(layout,cx+dx,cz+dz) or Layout.seen(layout.generationHistory.layers.surface,cx+dx,cz+dz) then return nil end
  end end
  for _,site in ipairs(sites) do if (cx-site.cx)^2+(cz-site.cz)^2<64 then return nil end end
  if (record.cavePlan.sites or {})[cx..":"..cz] then return nil end
  local starter=record.cavePlan.starter; if starter and starter.cx==cx and starter.cz==cz then return nil end
  local x,z=cx*64+32,cz*64+32; local low,high=math.huge,-math.huge
  for dx=-20,20,5 do for dz=-24,24,6 do
   local b,y,wet=Chunk.paintSample(x+dx,z+dz)
   if b~="snow" or wet then return nil end
   low=math.min(low,y); high=math.max(high,y)
  end end
  if high-low>6 then return nil end
  return high+.8
 end
 local function place(cx,cz,floor)
  local id="snowruin:"..cx..":"..cz; local x,z=cx*64+32,cz*64+32
  local site={id=id,cx=cx,cz=cz,x=x,y=floor,z=z}; table.insert(sites,site)
  local n=0
  local function add(k,dx,y,dz,angle,extra)
   n+=1; local e={kind=k,p={x+dx,y,z+dz},angle=angle or 0,layer="surface",mount="floor",ruin=id}
   if extra then for a,b in pairs(extra) do e[a]=b end end
   Buildings.addGenerated(id..":"..n,e)
  end
  local module=12.8; local side=module-.36
  -- 2 by 3 modules, an entrance and a few collapsed sections; all real building pieces.
  for _,dx in ipairs({-6.4,6.4}) do for _,dz in ipairs({-12.8,0,12.8}) do
   add("stone_foundation",dx,floor-2.8,dz)
   if not (dx>0 and dz==12.8) then add("stone_roof",dx,floor+11.2,dz) end
  end end
  for _,dx in ipairs({-6.4,6.4}) do
   add("stone_wall",dx,floor,-19.2+.36)
   add(if dx<0 then "stone_doorframe" else "stone_wall",dx,floor,19.2-.36)
  end
  for _,dz in ipairs({-12.8,0,12.8}) do
   add("stone_wall",-side,floor,dz,math.pi/2)
   if dz==12.8 then add("stone_triangle",side,floor,dz,math.pi/2) else add("stone_wall",side,floor,dz,math.pi/2) end
  end
  for _,dx in ipairs({-6.4,6.4}) do add("stone_pillar",dx,floor,-5.5) end
  add("torch",-10,floor+4,-13,math.pi/2,{mount="wall"})
  add("torch",10,floor+4,1,-math.pi/2,{mount="wall"})
  local loot=Rules.loot(rng,rng:NextInteger(1,3))
  local spots={{-8,-15},{8,-14},{-8,10}}
  for i,slots in ipairs(loot) do local p=spots[i]; add("chest",p[1],floor+.08,p[2],0,{slots=slots}) end
  -- Only additive content: remember the footprint permanently for subsequent migrations.
  History.note(layout,"surface",cx,cz,1)
 end
 -- Deterministic bounded full search via a coprime odd stride, no full terrain generation.
 local total=w*h; local offset=rng:NextInteger(0,total-1); local stride=7919
 local function gcd(a,b) while b~=0 do a,b=b,a%b end; return a end
 while gcd(stride,total)~=1 do stride+=2 end
 for i=0,total-1 do
  local idx=(offset+i*stride)%total; local cx=bounds.minX+idx%w; local cz=bounds.minZ+math.floor(idx/w)
  local x,z=cx*64+32,cz*64+32
  if Chunk.biome(x,z)=="snow" then local y=fit(cx,cz); if y then place(cx,cz,y); if #sites>=target then break end end end
  if i%1024==1023 then task.wait() end
 end
 return true
end
function M.sites() return sites end
function M.nearest(x,z) return Rules.nearest(sites,x,z) end
function M.contains(x,z)
 for _,s in ipairs(sites) do if math.abs(x-s.x)<17 and math.abs(z-s.z)<23 then return true end end
 return false
end
return M
