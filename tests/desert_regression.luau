local rb=require("@lune/roblox")
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local Layout=require("../src/shared/WorldLayout")
local History=require("../src/shared/GenerationHistory")
local Natural=require("../src/shared/NaturalWorld")
local Rules=require("../src/shared/DesertRules")
local Snow=require("../src/shared/RuinRules")
local modules={WorldLayout=Layout,GenerationHistory=History,DesertRules=Rules,RuinRules=Snow,
 MapRules=require("../src/shared/MapRules"),Crypt={relics=function() end}}
function modules:WaitForChild(k) return self[k] end
local event={OnServerEvent={Connect=function(self,f) self.sync=f end}}
function event:FireClient(p,action,marks) if action=="treasures" then self.marks=marks end end
local function loadModule(name)
 local env={script={Parent=modules},game={GetService=function() return modules end},require=function(x) return x end,
  Instance={new=function(k) return if k=="RemoteEvent" then event else {} end},workspace={Terrain={Clear=function() end,SetMaterialColor=function() end}},
  Vector2=rb.Vector2,Color3=rb.Color3,Enum=rb.Enum,task={wait=function() end},
  Random={new=function(seed)
   return {NextInteger=function(_,a,b) seed=seed*48271%2147483647; return a+seed%(b-a+1) end}
  end}}
 return luau.load(fs.readFile("src/world/"..name..".luau"),{environment=env})()
end
local chunks,buildings={},{}
modules.Chunks=chunks; modules.Buildings=buildings
function chunks.setDesertDecorator(f) chunks.decorate=f end
function chunks.land() return true end
local record
function buildings.addGenerated(id,e) assert(not record.buildings[id]); record.buildings[id]=e end
function buildings.relocateGenerated(id,ruin,p)
 local e=record.buildings[id]
 if e then assert(e.ruin==ruin);e.p=p end
end
modules.ForestV1={init=function() end}
local terrain=loadModule("GeneratorV1")
local drawn={}
modules.SandstoneArt={build=function(_,s) drawn[s.id]=s.depth end,cache=function(_,s) drawn[s.id]=s.depth end}
local D=loadModule("DesertStructures")
for _,seed in ipairs({12345,5673,89231,716,3382}) do
 record={seed=seed,width=4096,size="Small",layout=Layout.new(4096,false),cavePlan={sites={}},buildings={}}
 History.prepare(record); Layout.enableNatural(record); Layout.enableSnow(record)
 local b=record.layout.bounds
 local model=Natural.new(seed,b,function() return false end,nil,nil,8)
 terrain.init(seed,4096,b)
 model=Natural.plains(seed,b,model,function() return 9 end)
 chunks.biome=model.biome
 function chunks.height(x,z) return model.height(x,z,terrain.height(x,z),false) end
 function chunks.paintSample(x,z)
  local y=chunks.height(x,z)
  return model.biome(x,z),y,model.wet(x,z,y)~=nil
 end
 local count=0
 for x=-32,31 do for z=-32,31 do if chunks.biome(x*64+32,z*64+32)=="desert" then count+=1 end end end
 assert(D.init(record))
 local d=record.layout.desertStructures
 print(seed,count,#d.ruins,#d.caches,#d.crypts)
 assert(#d.ruins==Rules.quota(count))
 for _,list in ipairs({d.ruins,d.caches}) do
  local prior={}
  for _,s in ipairs(list) do
   assert(Rules.farFromRuins(s.x,s.z,prior) and Rules.farFromRuins(s.x,s.z,d.crypts))
   table.insert(prior,s)
  end
 end
 for _,c in ipairs(d.caches) do assert(Rules.farFromRuins(c.x,c.z,d.ruins)) end
 assert(not D.init(record))
 for _,list in ipairs({d.ruins,d.caches}) do
  for _,site in ipairs(list) do
   D.decorate(site.cx,site.cz,{folder={GetChildren=function() return {} end}})
   assert(drawn[site.id]>=(if site.cache then 4 else 6))
  end
 end
end
local r={id="sandstone:0:0",cx=0,cz=0,x=32,y=60,z=26}
local c={id="desertcache:1:0",cx=1,cz=0,x=96,y=60,z=32,cache=true}
record.layout.desertStructures={version=3,ruins={},caches={c},crypts={}}
record.buildings={}
for _,s in ipairs({r,c}) do
 buildings.addGenerated(s.id..":chest",{kind="chest",ruin=s.id,p={s.x+(s.cache and 0 or 1),60.28,s.z-(s.cache and 0 or 9)},slots={false}})
end
chunks.biome=function() return "desert" end
chunks.paintSample=function() return "desert",54,false end
assert(D.init(record))
local d=record.layout.desertStructures
assert(d.ruins[1].id==r.id and d.caches[1].id==c.id and Rules.farFromRuins(d.caches[1].x,d.caches[1].z,d.ruins))
assert(record.buildings[c.id..":chest"].slots[1]==false)
modules.MapSites={init=function() end,sync=function() end}
local map=loadModule("Cartography")
local player={Character={FindFirstChild=function() return {Position={X=0,Z=0}} end}}
d.crypts={{id="a",x=100,z=0},{id="b",x=300,z=0},{id="c",x=0,z=0,won=true}}
map.init(record,1,function() return true end)
local saved={}
map.add(player,saved)
assert(map.treasure(player) and event.marks.a[1]==339)
assert(map.treasure(player) and event.marks.b[1]==539 and not event.marks.a)
assert(not map.treasure(player))
map.add(player,saved)
event.OnServerEvent.sync(player,"sync")
assert(event.marks.b and not event.marks.a)
print("Desert migration and single treasure marker passed")
