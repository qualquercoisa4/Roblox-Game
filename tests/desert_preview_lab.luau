local I=require("../src/lab/Items")
local Inv=require("../src/lab/Inventory")
local function near(a,b) assert(math.abs(a-b)<.000001, tostring(a).." != "..tostring(b)) end
local gear={head="sunglasses",chest="tank_top",legs="flip_flops",accessory1="bronze_bracelet"}
local stats=I.gearStats(gear)
assert(stats.set=="desert" and stats.bracelet)
near(stats.defense,0); near(stats.use,1.05)
near(I.moveSpeed(stats,false),1.25); near(I.moveSpeed(stats,true),1.45)
gear.accessory2="bronze_bracelet"; near(I.gearStats(gear).move,1.25)
gear.head=false; stats=I.gearStats(gear)
assert(stats.set==nil); near(I.moveSpeed(stats,true),1.25)
gear.chest=false; near(I.gearStats(gear).use,1)
gear.legs=false; near(I.gearStats(gear).move,1.10)
assert(I.canEquip("bronze_bracelet","accessory1") and not I.canEquip("bronze_bracelet","head"))
assert(I.canEquip("sunglasses","head") and I.canEquip("tank_top","chest") and I.canEquip("flip_flops","legs"))
local inv=Inv.new(I); assert(Inv.add(I,inv,"treasure_map",1)==1); assert(Inv.add(I,inv,"patches",3)==3)
print("Desert equipment bonuses, nonstacking bracelet, set and loot IDs OK")
local L=require("../src/lab/LabLayout")
local Rules=require("../src/shared/MapRules")
local total,sand=0,0
for cx=L.Bounds.minX,L.Bounds.maxX do
 for cz=L.Bounds.minZ,L.Bounds.maxZ do
  if L.insideChunk(cx,cz) then
   total+=1
   if L.regionAt((cx+.5)*64,(cz+.5)*64).biome=="desert" then sand+=1 end
  end
 end
end
assert(total==20 and sand==8)
assert(L.within(190,-64,2) and not L.within(190,64,2))
assert(L.within(127,-64,2) and L.within(129,-64,2))
for _,p in ipairs({{300,-40},{200,45},{126,2},{-200,60},{200,-150}}) do
 local x,z=L.safePosition(p[1],p[2],12)
 assert(L.within(x,z,12))
end
local tiles=L.tiles(Rules,4)
assert(Rules.get(tiles,50,-16)=="k" and Rules.get(tiles,50,-8)=="e")
assert(Rules.get(tiles,50,16)==Rules.Unknown)
assert(Rules.get(tiles,-16,-16)=="a")
assert(Rules.get(tiles,-16,16)=="u")
print("Extended desert bounds, continuous arena and lab cartography OK")
local R=require("../src/lab/CryptRules")
assert(R.cryptWeight==R.ruinWeight)
assert(R.underground(210,-17,-64) and R.underground(100,-66,-64) and R.underground(-47,-36,-10))
assert(not R.underground(100,-90,-64) and not R.underground(150,-36,-10))
assert(#R.rows==3 and R.height(.5,1)==3.5 and R.height(2,1)==0)
for i=2,#R.columns do
 local a,b=R.columns[i-1],R.columns[i]
 assert(math.sqrt((a[1]-b[1])^2+(a[2]-b[2])^2)<13)
end
local s={}
assert(R.steps(s,0,0,true)==40 and R.steps(s,0,0,true)==0 and R.steps(s,3,0,true)==1)
assert(R.steps(s,3,0,false)==0 and R.steps(s,3,0,true)==40)
local relics={head="ancient_skull",accessory1="torn_grimoire",accessory2="cursed_necklace",accessory3="thorn_crown"}
local bonus=I.gearStats(relics)
assert(bonus.crown and bonus.curse and bonus.minions==1 and bonus.defense==.05)
for key,id in pairs(relics) do assert(I.canEquip(id,key)) end
local set=I.ArmorSets.necro
assert(I.gearStats({head=set.head,chest=set.chest,legs=set.legs,accessory1="torn_grimoire"}).minions==2)
print("Crypt route, traps, relic slots and summon stacking OK")
