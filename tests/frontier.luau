-- Real surface and cave fields with protected historic chunks.
local rb=require("@lune/roblox")
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local Layout=require("../src/shared/WorldLayout")
local History=require("../src/shared/GenerationHistory")
local Natural=require("../src/shared/NaturalWorld")
local Rules=require("../src/shared/DesertRules")
local Chest=require("../src/shared/ChestRules")
local Items=require("../src/shared/Items")
local Ach=require("../src/shared/AchievementRules")
local chunks,buildings={},{}
local modules={CaveLayout=require("../src/world/CaveLayout"),NaturalWorld=Natural,MixedCaveLayout=require("../src/world/MixedCaveLayout"),Minerals={init=function() end},WorldLayout=Layout,GenerationHistory=History,DesertRules=Rules,Chunks=chunks,Buildings=buildings,
 ForestV1={init=function() end},Mines={carve=function(x,z,...) return ... end,reserved=function() return false end}}
function modules:WaitForChild(k) return self[k] end
local function load(name)
 return luau.load(fs.readFile("src/world/"..name..".luau"),{environment={
  script={Parent=modules},game={ReplicatedStorage=modules,GetService=function() return modules end},require=function(m) return m end,
  Instance={new=function() return {} end},workspace={Terrain={Clear=function() end,SetMaterialColor=function() end}},
  Vector2=rb.Vector2,Vector3=rb.Vector3,CFrame=rb.CFrame,Color3=rb.Color3,Enum=rb.Enum,task={wait=function() end},
  Random={new=function(seed)
   return {NextInteger=function(_,a,b) seed=seed*48271%2147483647; return a+seed%(b-a+1) end}
  end}}})()
end
local terrain=load("GeneratorV1")
local caves=load("Caves")
local deep={site=function() return nil end}
function chunks.setCamps() end
for _,seed in ipairs({12345,5673,89231,716,3382}) do
 local F=load("Frontier")
 local record={seed=seed,width=4096,size="Small",layout=Layout.new(4096,false),cavePlan={sites={}},buildings={}}
 History.prepare(record); Layout.enableNatural(record); Layout.enableSnow(record)
 local b=record.layout.bounds
 local model=Natural.new(seed,b,function() return false end,nil,nil,8)
 terrain.init(seed,4096,b)
 model=Natural.plains(seed,b,model,function() return 9 end)
 chunks.biome=model.biome
 function chunks.height(x,z) return model.height(x,z,terrain.height(x,z),false) end
 function chunks.paintSample(x,z)
  local y=chunks.height(x,z)
  local level=model.wet(x,z,y)
  return model.biome(x,z),level or y,level~=nil
 end
 function chunks.riverAt(x,z) local d,w=model.river(x,z); return d<w end
 record.cavePlan.version=1
 History.upgrade(record.layout,"cave",1,History.Current.cave)
 History.upgrade(record.layout,"deep",1,History.Current.deep)
 caves.init(record,nil,nil,chunks.biome)
 local totals,counts={},{}
 for x=-32,31 do for z=-32,31 do
  local biome=chunks.biome(x*64+32,z*64+32)
  totals[biome]=(totals[biome] or 0)+1
  if x< -20 then History.note(record.layout,"surface",x,z,0); History.note(record.layout,"cave",x,z,0) end
 end end
 function buildings.addGenerated(id,e)
  assert(not record.buildings[id] and e.p[1]>=-20*64)
  assert(Ach.byId["find_"..e.variant])
  for _,slot in ipairs(e.slots) do if slot then assert(Items.Definitions[slot.id]) end end
  counts[e.variant]=(counts[e.variant] or 0)+1
  record.buildings[id]=e;return true
 end
 assert(F.init(record,caves,deep,{}))
 print(seed,counts)
 for biome,kind in pairs({snow="frozen",jungle="rooted",desert="petrified"}) do assert(counts[kind]==Rules.quota(totals[biome])) end
 assert(counts.watchtower and counts.shelter and counts.fishing_hut)
 local roots={}
 for id,e in pairs(record.buildings) do
  if e.variant=="rooted" then table.insert(roots,id) end
 end
 table.sort(roots)
 local worst=0
 for x=-20,31 do for z=-32,31 do
  local px,pz=x*64+32,z*64+32
  if chunks.biome(px,pz)~="jungle" then continue end
  local nearest=math.huge
  for _,id in ipairs(roots) do
   local at=record.buildings[id].p
   nearest=math.min(nearest,(at[1]-px)^2+(at[3]-pz)^2)
  end
  worst=math.max(worst,math.sqrt(nearest))
 end end
 print("Largest tropical gap",seed,math.ceil(worst))
 assert(worst<800)
 -- Simulate a partially populated 0.1.104 save. Only one slot is missing.
 record.layout.caveCacheRevision=nil
 record.layout.collected={[roots[1]]=1}
 record.buildings[roots[1]]=nil
 record.buildings[roots[2]]=nil
 local kept=record.buildings[roots[3]]
 kept.slots[1]=false
 local before=counts.rooted
 assert(load("Frontier").init(record,caves,deep,{}))
 assert(counts.rooted==before+1 and not record.buildings[roots[1]])
 assert(record.buildings[roots[3]]==kept and not kept.slots[1])
 assert(counts.shelter==2 and counts.fishing_hut==2 and counts.watchtower==2)
 local key=next(record.buildings)
 record.buildings[key]=nil
 assert(not load("Frontier").init(record,caves,deep,{}) and not record.buildings[key])
end
for _,id in ipairs({"broken_hourglass","return_ring","ghost_feather","symbiotic_seed","scavenger_bag","rusty_magnet"}) do
 assert(Ach.byId["find_"..id] and Items.canEquip(id,"accessory1"))
 assert(Items.rank(id)==(if id=="scavenger_bag" or id=="rusty_magnet" then 3 else 4))
end
for id,d in pairs(Items.Definitions) do
 assert(Chest.cuts("rooted",id,d)==(id=="iron_axe"))
 assert(Chest.cuts("petrified",id,d)==(id:match("_pickaxe$")~=nil))
end
local empty=table.create(27,false)
assert(not Chest.depleted({kind="chest",slots=empty}))
assert(Chest.depleted({kind="chest",ruin="old",slots=empty}))
local e={kind="chest",generated=true,rewards={["1"]="old_cloak",["2"]="return_ring"}}
for i=1,2 do
 assert(not Chest.depleted(e))
 assert(Chest.claim(Items,{revision=0,slots={false}},e,{UserId=i},{from=1}))
end
assert(Chest.depleted(e))

-- Run the actual chest prompt and concurrent transfers without a renderer.
local clock,trigger=0,nil
local function noop() end
local function no() return false end
local deps={MapSites={building=noop},ChestRules=Chest,Items=Items,WorldScale={ChunkStuds=64},MeshBank={available=no},CosmeticVisuals={buildKind=no},
 BuildRules={apply=noop},FenceRules={is=no},Achievements={record=noop},Relics={obtain=noop,fx=noop}}
function deps:WaitForChild(k) return self[k] end
local mock={SetAttribute=noop,GetAttribute=noop,AddTag=noop,GetDescendants=function() return {} end,PrimaryPart={FindFirstChildOfClass=noop}}
deps.BuildModels={make=function() return mock end,canonical=function(k) return k end,isPiece=function() return true end}
local world={GetServerTimeNow=function() return clock end,Raycast=noop}
local function server()
 return luau.load(fs.readFile("src/world/Buildings.luau"),{environment={
  game={GetService=function() return deps end},script={Parent=deps},require=function(m) return m end,workspace=world,
  CFrame=rb.CFrame,Vector3=rb.Vector3,Enum=rb.Enum,RaycastParams={new=function() return {} end},os={clock=world.GetServerTimeNow},
  Instance={new=function() return {Triggered={Connect=function(_,f) trigger=f end}} end}}})()
end
deps.AddItem=noop
local actors={}
local function player()
 local p={Parent=true,WildsLayer="cave",FrozenCave=true,
  GetAttribute=function(self,key) return self[key] end,SetAttribute=function(self,key,v) self[key]=v end,Character={FindFirstChild=function() return {Position=rb.Vector3.new()} end,
  FindFirstChildOfClass=function() return {Health=100} end}}
 actors[p]={inventory={slots={{id="torch"}},selected=1}}
 return p
end
local a,b=player(),player()
local save={layout={},buildings={}}
local function notify(p,action) p.last=action end
local B=server()
B.init(save,a,function() return true end,noop,notify,actors)
local frozen={kind="chest",variant="frozen",locked=true,layer="cave",angle=0,p={0,0,0},slots={{id="fur",n=1}}}
assert(B.addGenerated("f",frozen))
B.tickAll(actors); B.tickAll(actors)
trigger(a);assert(a.last=="notice" and not B.chestState("f") and not B.supplies().fur)
clock=4.9;B.tickAll(actors);assert(frozen.locked)
actors[a].inventory.selected=2; actors[b].inventory.selected=2
B.tickAll(actors)
actors[b].inventory.selected=1;clock=6;B.tickAll(actors)
clock=10;B.tickAll(actors);assert(frozen.locked)
clock=11;B.tickAll(actors);assert(not frozen.locked)
trigger(a);trigger(b);assert(a.last=="chestOpen" and b.last=="chestOpen")
local bag={slots={false},revision=0}
assert(B.transfer("f",bag,{from=1}) and bag.slots[1].id=="fur")
assert(a.last=="chestSpent" and b.last=="chestSpent" and not save.buildings.f and save.layout.collected.f==1)
B.tickAll(actors)
B.setPlayer(a);assert(not B.transfer("f",bag,{from=1}))
B=server(); B.init(save,a,function() return true end,noop,notify,actors)
assert(not B.addGenerated("f",frozen))
for _,case in ipairs({{"rooted","iron_axe"},{"petrified","starter_pickaxe"}}) do
 local entry={kind="chest",variant=case[1],locked=true,layer="cave",angle=0,p={15,0,0},slots={{id="fur",n=1}}}
 assert(B.addGenerated(case[1],entry))
 B.tickAll(actors)
 actors[a].inventory.selected=1
 actors[a].inventory.slots[1].id="stone_axe"
 a.Character.SetAttribute=noop
 trigger(a); assert(entry.locked and a.last=="notice")
 actors[a].inventory.slots[1].id=case[2]
 world.Raycast=function() return {} end
 trigger(a); assert(entry.locked)
 world.Raycast=noop
 trigger(a); assert(not entry.locked and a.last=="chestOpen")
 world.Raycast=function() return {} end
 assert(not B.transfer(case[1],bag,{from=1}) and entry.slots[1].n==1)
 B.tick(); world.Raycast=noop
 assert(not B.chestState(case[1]))
 trigger(a); assert(B.chestState(case[1])[1].id=="fur")
end
print("Interrupted thaw, concurrent viewers and persistent depletion passed")


require("./graves")
