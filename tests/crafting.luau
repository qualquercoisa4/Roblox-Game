local Items=require("../src/shared/Items")
local Inv=require("../src/shared/Inventory")
local Recipes=require("../src/shared/Recipes")
local Ore=require("../src/shared/OreRules")
local a=Inv.new(Items,nil)
assert(not Inv.craft(Items,a,Recipes[1]))
Inv.add(Items,a,"wood",13)
Inv.add(Items,a,"stone",6)
assert(Inv.craft(Items,a,Recipes[1]) and Inv.amount(a,"wood")==3 and Inv.amount(a,"bench")==1)
assert(Inv.craft(Items,a,Recipes[2]) and Inv.amount(a,"stone_pickaxe")==1 and Inv.amount(a,"wood")==0)
assert(Items.Definitions.starter_pickaxe.tier<Ore.Defs.iron_ore.tier)
assert(Items.Definitions.stone_pickaxe.tier>=Ore.Defs.iron_ore.tier)
local state={}
for i=0,48 do assert(Ore.mark(state,-1,2,i)); assert(Ore.has(state,-1,2,i)); assert(not Ore.mark(state,-1,2,i)) end
assert(not Ore.has(state,0,2,0))
assert(Ore.kind(14)=="iron_ore" and Ore.kind(15)=="coal" and Ore.kind(40)=="stone")
local full=Inv.new(Items,nil)
for i=1,18 do full.slots[i]={id="wood",n=99} end
assert(not Inv.craft(Items,full,Recipes[1]))
assert(Inv.amount(full,"wood")==18*99)
print("Crafting and mining rules passed")

-- Achievement v2: topological order, real recipes, migration and independent progress.
local Ach=require("../src/shared/AchievementRules")
local a=Ach.new(nil); local other=Ach.new(nil)
local seen,positions={},{}
for _,node in ipairs(Ach.nodes) do
 assert(not seen[node.id] and not positions[node.x..":"..node.y])
 for _,parent in ipairs(node.parents) do assert(seen[parent],"Parent must precede child: "..parent) end
 assert(Items.Definitions[node.icon],"Missing icon "..node.icon)
 seen[node.id]=true; positions[node.x..":"..node.y]=true
end
assert(a.pinned=="journey")
assert(Ach.add(a,"journey",1) and a.pinned=="tree")
assert(not Ach.revealed(Ach.byId.wood,Ach.completed(a)))
assert(Ach.add(a,"wood",9)); assert(not Ach.revealed(Ach.byId.wood,Ach.completed(a)))
local woodChanged,woodNew=Ach.add(a,"wood",1)
assert(woodChanged and #woodNew==1 and woodNew[1]=="wood" and a.earned.wood)
assert(Ach.revealed(Ach.byId.wood,Ach.completed(a)) and not Ach.completed(a).tree)
assert(Ach.add(a,"tree",1) and a.pinned=="bench_craft")
assert(Ach.add(a,"bench",1)); assert(Ach.completed(a).bench and not Ach.completed(a).bench_craft)
assert(Ach.add(a,"bench_craft",1) and a.pinned=="cave")
assert(not Ach.pin(a,"stone"))
assert(Ach.add(a,"cave",1) and a.pinned=="rock")
assert(Ach.add(a,"rock",6) and a.pinned=="stone")
assert(Ach.add(a,"stone",1) and a.pinned=="iron")
assert(other.progress.wood==0)
assert(Ach.pin(a,false)); assert(Ach.add(a,"iron",5)); assert(a.pinned==false)
assert(not Ach.pin(a,"bars")); assert(Ach.pin(a,"furnace_craft"))
a.auto=false; assert(Ach.add(a,"furnace_craft",1)); assert(a.pinned==false)
for i=1,60 do Ach.visit(a,i..":0"); Ach.visit(a,i..":0") end
assert(a.progress.chunks==50 and #a.visited==50)
local restored=Ach.new(a); assert(restored.progress.wood==10 and restored.pinned==false and not restored.auto and #restored.visited==50)
local old=Ach.new({progress={journey=1,wood=10,bench=1,stone=1,cave=1,iron=3},pinned="iron"})
assert(Ach.completed(old).stone and Ach.completed(old).cave and old.progress.iron==3 and old.progress.bench_craft==0)
assert(Ach.completed(Ach.new(old)).stone)
assert(Ach.completed(Ach.new({progress={stone=1}})).stone)
print("Achievement v2 rules OK")

local F=require("../src/shared/FurnaceRules")
local Food=require("../src/shared/FoodRules")
local bag=Inv.new(Items,nil); bag.slots[4]={id="wood",n=3}; bag.slots[5]={id="coal",n=2}
local kiln=F.new(); assert(F.transfer(Items,bag,kiln,"ore",4,true,false,Inv.add)==3); assert(F.transfer(Items,bag,kiln,"fuel",5,true,false,Inv.add)==2)
assert(F.advance(kiln,6)); assert(F.output(kiln)=="charcoal" and kiln.output==1)
bag.slots[6]={id="iron_ore",n=1}; assert(F.transfer(Items,bag,kiln,"ore",6,true,false,Inv.add)==0)
assert(F.transfer(Items,bag,kiln,"output",7,false,false,Inv.add)==1 and bag.slots[7].id=="charcoal")
assert(F.output(F.new())=="iron_bar")
bag.slots[8]={id="hare_raw",n=2}; local index=Food.replace(Items,bag,8,"hare_raw","hare_cooked"); assert(index and bag.slots[8].n==1 and bag.slots[index].id=="hare_cooked")
assert(Food.replace(Items,bag,index,"hare_cooked","charcoal")); assert(Food.share(5,2)==2.5 and Food.share(5,0)==0)
print("Cooking, charcoal and shared damage rules OK")

local Combat=require("../src/shared/CombatRules")
assert(Combat.contains(10,10,1) and Combat.contains(10,-10,1))
assert(Combat.contains(13.8,10.5,1) and not Combat.contains(13.81,0,1))
assert(not Combat.contains(10,10.6,1) and not Combat.contains(10,-10.6,1))
assert(Combat.contains(10,0,math.cos(math.rad(46))))
assert(not Combat.contains(10,0,math.cos(math.rad(50))))
assert(Combat.contains(11,8,.32,11,8,"bone_daggers"))
assert(Combat.contains(3,0,-1,11,8,"ruby_daggers"))
assert(not Combat.contains(3.01,0,.31,11,8,"iron_daggers"))
assert(not Combat.contains(11,8.1,1,11,8,"piranha_daggers"))
assert(not Combat.contains(3,0,-1) and Combat.contains(1,0,1))
print("Sword horizontal and vertical reach passed")

-- Permanent completions survive new prerequisites, removed nodes and reloads.
local v2Guest=Ach.new({version=2,progress={journey=1,tree=1,wood=10,bench_craft=1,bench=1,hammer=1,pieces=4,home=10,architect=50},pinned="home"})
assert(Ach.completed(v2Guest).home and Ach.completed(v2Guest).architect and Ach.completed(v2Guest).pieces)
assert(not Ach.completed(v2Guest).foundation)
assert(Ach.completed(Ach.new(v2Guest)).home)
local client={progress=v2Guest.progress,earned=v2Guest.earned}
assert(Ach.completed(client).home)
local historical=Ach.new({version=2,progress={journey=1,wood=10,bench=1,stone=1,cave=1},legacy={journey=true,wood=true,bench=true,stone=true,cave=true}})
assert(Ach.completed(historical).cave and Ach.completed(historical).wood)
local removed=Ach.new({version=3,progress={retired=77},earned={retired=true,home=true}})
assert(removed.earned.retired and removed.progress.retired==77 and Ach.completed(removed).home)
local fresh=Ach.new({version=3,progress={journey=1,tree=1,wood=10,bench_craft=1,bench=1,hammer=1,pieces=4,home=10}})
assert(Ach.completed(fresh).home and fresh.earned.home and not Ach.completed(fresh).foundation)
assert(Ach.add(fresh,"foundation_craft",1)); assert(Ach.add(fresh,"foundation",1)); assert(Ach.completed(fresh).home and fresh.earned.home)
print("Permanent achievement ledger and foundation migration passed")

-- Armor transactions, legacy inventory compatibility and recipe restrictions.
local armorInv=Inv.new(Items,nil)
assert(Inv.defense(Items,armorInv)==0)
assert(Inv.add(Items,armorInv,"iron_helmet",1)==1)
assert(not Inv.equip(Items,armorInv,4,"chest"))
assert(Inv.equip(Items,armorInv,4,"head") and armorInv.gear.head=="iron_helmet" and not armorInv.slots[4])
assert(math.abs(Inv.defense(Items,armorInv)-3)<.0001)
local reload=Inv.new(Items,armorInv)
assert(reload.gear.head=="iron_helmet" and Inv.unequip(Items,reload,"head",4))
assert(reload.slots[4].id=="iron_helmet" and not reload.gear.head)
assert(Items.Definitions.iron_pickaxe.tier>Items.Definitions.stone_pickaxe.tier)
local equippedSave=Inv.new(Items,{slots=armorInv.slots,selected=1,gear=armorInv.gear})
for i=1,Items.Slots do equippedSave.slots[i]={id="wood",n=99} end
assert(not Inv.unequip(Items,equippedSave,"head",false) and equippedSave.gear.head=="iron_helmet")
local oldLedger=Ach.new({version=3,progress={bars=5},earned={bars=true,home=true,retired=true}})
assert(Ach.completed(oldLedger).bars and Ach.completed(oldLedger).home and oldLedger.earned.retired)
assert(not Ach.completed(oldLedger).anvil_craft)
print("Iron equipment transactions and achievement retention passed")

local Cycle=require("../src/shared/WorldCycle")
do
 local asleep={a=true}
 local function sleeping(p) return asleep[p] end
 assert(Cycle.rate({},sleeping)==1 and Cycle.rate({a=true},sleeping)==12)
 local party={a=true,b=true}
 assert(Cycle.rate(party,sleeping)==1)
 asleep.b=true
 assert(Cycle.rate(party,sleeping)==12)
 asleep.a=nil
 assert(Cycle.rate(party,sleeping)==1)
 local stations={bed="loom",rug="loom",armchair="loom",antique_clock="anvil",chandelier="anvil"}
 for _,recipe in ipairs(Recipes) do
  if stations[recipe.output] then
   assert(recipe.station==stations[recipe.output] and Items.Definitions[recipe.output].kind=="placeable")
   for item in pairs(recipe.cost) do assert(Items.Definitions[item],item) end
   stations[recipe.output]=nil
  end
 end
 assert(next(stations)==nil)
 print("Furniture recipes and cooperative sleep passed")
end
assert(Cycle.hour(0)==6 and Cycle.hour(300)==18 and Cycle.hour(450)==0 and Cycle.hour(600)==6)
assert(not Cycle.night(299.9) and Cycle.night(300) and not Cycle.night(600))
assert(Cycle.stage(0,0)==0 and Cycle.stage(60,0)==1 and Cycle.stage(600,0)==10 and Cycle.stage(1199,0)==19 and Cycle.stage(1200,0)==20)
assert(Cycle.stage(2400,1200)==20 and Cycle.stage(400,500)==0)
local StumpBits=require("../src/shared/TreeBits")
local felled,cleared={},{}
assert(StumpBits.set(felled,-2,3,7) and not StumpBits.has(cleared,-2,3,7))
assert(StumpBits.set(cleared,-2,3,7) and not StumpBits.set(cleared,-2,3,7))
assert(StumpBits.has(felled,-2,3,7) and StumpBits.has(cleared,-2,3,7) and not StumpBits.has(cleared,-2,3,8))
assert(Items.Definitions.tree_seed.max==99)
print("World cycle, tree growth and stump flags passed")

assert(Food.normalize(nil)==20 and Food.normalize(-1)==0 and Food.normalize(21)==20)
assert(Food.attackFactor(4)==.65 and Food.attackFactor(0)==.55 and Food.attackFactor(5)==1)
assert(Food.canSprint(5) and not Food.canSprint(4.99))
assert(Food.moveFactor(0)==.65 and Food.moveFactor(1)==1)
assert(math.abs(Food.drain(72,false,false,false)-.25)<.00001)
assert(Food.drain(1,true,true,true)>Food.drain(1,false,false,false))
assert(Food.starvationDamage(13,50)==0 and Food.starvationDamage(14,50)==1)
assert(Items.Definitions.hare_cooked.hunger==6 and Food.Eat==1.65)
local retained=Ach.new({version=3,earned={eat=true,home=true,retired=true},progress={eat=1}})
assert(retained.earned.eat and retained.earned.home and retained.earned.retired and not retained.earned.hunger_meal)
print("Hunger and additive achievement ledger passed")

local newRecipes={}; for _,r in ipairs(Recipes) do newRecipes[r.id]=r end
local ab=Inv.new(Items,nil); Inv.add(Items,ab,"abissalite",5); Inv.add(Items,ab,"coal",2); Inv.add(Items,ab,"iron_bar",2); Inv.add(Items,ab,"torch",1)
assert(Inv.craft(Items,ab,newRecipes.abissalite_lantern) and Inv.amount(ab,"abissalite_lantern")==1)
assert(Inv.craft(Items,ab,newRecipes.colored_torch) and Inv.amount(ab,"colored_torch")==1)

-- Recipe discovery uses any current ingredient, independent of station proximity.
local discovery=Inv.new(Items,nil)
assert(not Inv.recipeVisible(discovery,Recipes[1]))
Inv.add(Items,discovery,"stone",1)
assert(Inv.recipeVisible(discovery,Recipes[2]) and not Inv.recipeVisible(discovery,Recipes[1]))
assert(not Inv.craft(Items,discovery,Recipes[2]))
Inv.add(Items,discovery,"wood",1)
assert(Inv.recipeVisible(discovery,Recipes[1]))
Inv.take(Items,discovery,5)
assert(not Inv.recipeVisible(discovery,Recipes[1]))
assert(Items.recipeCategory("stone_pickaxe")=="tools" and Items.recipeCategory("iron_sword")=="weapons")
assert(Items.recipeCategory("wood_foundation")=="construction" and Items.recipeCategory("wood_hammer")=="tools")
assert(Items.recipeCategory("wood_table")=="utility" and Items.recipeCategory("iron_helmet")=="armor" and Items.recipeCategory("abissalite_lantern")=="accessories")
print("Crafting discovery and categories passed")

local branch=Ach.new({progress={journey=1,berry_collect=3,hunger_meal=1}})
assert(Ach.completed(branch).hunger_meal and not Ach.completed(branch).cook)
assert(not Ach.revealed(Ach.byId.iron_pick,Ach.completed(branch)))
assert(Ach.revealed(Ach.byId.berry_eat,Ach.completed(branch)))
assert(Food.eatTime(Items.Definitions.red_berry)<Food.Eat and Items.Definitions.red_berry.hunger<Items.Definitions.hare_cooked.hunger)
print("Hidden achievements, alternative food route and berry rules passed")

-- New crafting rules, station restriction and fence connection limits.
local FR=require("../src/shared/FenceRules")
local a=FR.ends("wood_fence",0,0,0,0)
local b=FR.ends("wood_fence",4.8,0,0,0)
assert(FR.best(a,b)); assert(not FR.best(a,FR.ends("wood_fence",4.81,0,0,0)))
assert(not FR.best(a,FR.ends("wood_fence",4,2,0,0)))
assert(FR.best(a,FR.ends("wood_gate",5.5,0,0,0)))
assert(not FR.best(a,FR.ends("wood_gate",0,0,4,0)))
local newBag=Inv.new(Items,nil)
local recs={}; for _,r in ipairs(Recipes) do recs[r.id]=r end
Inv.add(Items,newBag,"wood",20); Inv.add(Items,newBag,"fur",5); Inv.add(Items,newBag,"leather",1)
local show,ready=Inv.recipeStatus(Items,newBag,recs.loom,{},true); assert(not show and not ready)
show,ready=Inv.recipeStatus(Items,newBag,recs.loom,{bench=true},false); assert(show and ready)
assert(Inv.craft(Items,newBag,recs.loom))
assert(not Inv.recipeStatus(Items,newBag,recs.painting_sunset,{bench=true},true))
assert(Inv.recipeStatus(Items,newBag,recs.painting_sunset,{loom=true},false))
assert(Inv.craft(Items,newBag,recs.painting_sunset))
assert(not Inv.recipeStatus(Items,newBag,recs.painting_landscape,{loom=true},false))
assert(Inv.recipeStatus(Items,newBag,recs.painting_landscape,{loom=true},true))
print("Fence span, gate endpoints, loom recipes and station-only recipe visibility passed")

local RuinRules=require("../src/shared/RuinRules")
assert(RuinRules.quota("Small")==1 and RuinRules.quota("Medium")==2 and RuinRules.quota("Large")==4 and RuinRules.quota("Colossal")==6)
local seed=49
local rr={}
function rr:NextInteger(a,b) seed=(seed*48271)%2147483647; return a+seed%(b-a+1) end
function rr:NextNumber() return self:NextInteger(0,999)/1000 end
for i=1,100 do
 local n=rr:NextInteger(1,3); local loot=RuinRules.loot(rr,n); local has=false
 assert(#loot==n)
 for _,slots in ipairs(loot) do for _,s in ipairs(slots) do if s then assert(Items.Definitions[s.id]); if Items.Definitions[s.id].kind=="accessory" then has=true end end end end
 assert(has)
end
for _,k in ipairs({"foundation","wall","roof","door","doorframe","window","triangle","pillar","stairs","ramp"}) do
 assert(Items.recipeCategory("stone_"..k)=="construction")
end
print("Snow ruin loot guarantees and stone catalogue passed")

-- Locate and teleport use actual saved sites and safe exterior arrival.
local sites={{x=100,y=42,z=20},{x=-100,y=35,z=50}}
local site,dist=RuinRules.nearest(sites,90,20)
assert(site==sites[1] and dist==10)
assert(RuinRules.nearest(sites,-90,50)==sites[2])
assert(RuinRules.nearest({},0,0)==nil)
local x,y,z=RuinRules.arrival(sites[1]); assert(x==93.6 and y==0 and z==43)
assert(RuinRules.isTarget("ruins") and RuinRules.isTarget("ruinas") and not RuinRules.isTarget("forest"))
print("Ruin locate and exterior teleport target passed")

local blueprint=RuinRules.blueprint(); local floors,roofs,outer,doors=0,0,0,0; local seenKeys={}
for _,p in ipairs(blueprint) do
 assert(not seenKeys[p.key]); seenKeys[p.key]=true; assert(Items.Definitions[p.kind])
 if p.kind=="stone_foundation" then floors+=1 end
 if p.kind=="stone_roof" then roofs+=1 end
 if p.key:match("^north:") or p.key:match("^south:") or p.key:match("^west:") or p.key:match("^east:") then outer+=1 end
 if p.kind=="stone_doorframe" then doors+=1 end
end
assert(floors==25 and roofs==25 and outer==20 and doors>=3)
local a,b,c=RuinRules.arrival({x=0,z=0,design=2}); assert(a==0 and b==0 and c==51)
print("Full roof, exterior walls, doors, and new ruin teleport verified")

for id,d in pairs(Items.Definitions) do local info=Items.info(id); assert(info and #info.lines>0 and #info.description>0) end
assert(Items.resolve("frost_charm")=="excavation_gloves")
assert(Items.Accessory.BootMultiplier==1.3 and Items.Accessory.Run==24)
for i=1,100 do for _,slots in ipairs(RuinRules.loot(rr,3)) do for _,s in ipairs(slots) do if s then assert(s.id~="frost_charm" and s.id~="abissalite_lantern") end end end end
print("Accessory loot and item information passed")

-- Stealth alpha is derived from the original value and is idempotent even if applied repeatedly.
for _,alpha in ipairs({0,.2,.7,.9,1}) do
 local hidden=Items.cloakAlpha(alpha)
 assert(hidden==math.max(alpha,.7))
 for _=1,100 do hidden=Items.cloakAlpha(hidden) end
 assert(hidden==math.max(alpha,.7))
end
local walking=Food.drain(60,true,false,false)
local running=Food.drain(60,true,true,false)
local oldRunning=.4*60*(1/72+1/145+1/24)
assert(math.abs(walking-.25*60*(1/72+1/145))<.00001)
assert(running>walking and running/oldRunning<.43)
print("Fixed cloak opacity and sprint hunger balance passed")

local progress=Ach.new({version=4,progress={journey=1,snow_visit=1}})
assert(Ach.revealed(Ach.byId.snow_ruin,Ach.completed(progress)))
assert(not Ach.revealed(Ach.byId.ruin_chest,Ach.completed(progress)))
assert(Ach.add(progress,"ruin_accessory",1))
assert(Ach.completed(progress).ruin_accessory and Ach.revealed(Ach.byId.ruin_accessory,Ach.completed(progress)))
assert(not Ach.completed(progress).ruin_chest and not Ach.revealed(Ach.byId.ruin_chest,Ach.completed(progress)))
local duplicate,duplicateNew=Ach.add(progress,"ruin_accessory",1); assert(not duplicate and #duplicateNew==0)
assert(Ach.add(progress,"snow_ruin",1) and Ach.add(progress,"ruin_chest",1))
assert(Ach.completed(progress).ruin_accessory)
assert(Ach.add(progress,"accessory_wear",1) and Ach.add(progress,"boots_run",1))
assert(Ach.completed(progress).boots_run and Ach.revealed(Ach.byId.cloak_hide,Ach.completed(progress)))
assert(Ach.completed(Ach.new(progress)).ruin_accessory)
print("New hidden ruin and accessory achievement paths passed")

assert(Items.bowDamage("wood_bow","arrow_stone")==6 and Items.bowDamage("wood_bow","arrow_iron")==9 and Items.bowDamage("wood_bow","arrow_tusk")==12)
assert(Items.bowDamage("wood_bow","wood")==nil)
local ammoBag=Inv.new(Items,nil); Inv.add(Items,ammoBag,"arrow_stone",16); assert(Inv.consume(ammoBag,"arrow_stone",1) and Inv.amount(ammoBag,"arrow_stone")==15); assert(not Inv.consume(ammoBag,"arrow_stone",16))
local arrowRecipes={}; for _,r in ipairs(Recipes) do arrowRecipes[r.id]=r end
assert(arrowRecipes.arrow_stone.count==16 and arrowRecipes.arrow_iron.count==16 and arrowRecipes.arrow_tusk.count==8)
assert(arrowRecipes.wood_bow.cost.wood and arrowRecipes.wood_bow.cost.fur)
local bprog=Ach.new({version=5,earned={journey=true,bench=true}}); assert(Ach.add(bprog,"bow_craft",1)); assert(Ach.add(bprog,"bow_shot",1)); assert(Ach.add(bprog,"bow_hit",1)); assert(Ach.completed(bprog).bow_hit)
print("Bow damage, ammo consumption, recipes and achievements passed")

assert(Items.bowDamage("wood_bow","arrow_abissalite")==11)
assert(Items.bowConfig("arrow_abissalite").Draw<Items.Bow.Draw and Items.bowConfig("arrow_abissalite").Speed>Items.Bow.Speed)
assert(Items.maulDamage(0)==24 and Items.maulDamage(4)==24 and Items.maulDamage(4.01)==12 and Items.maulDamage(20)==12 and Items.maulDamage(20.01)==0)
local crystalRecipes={}; for _,r in ipairs(Recipes) do crystalRecipes[r.id]=r end
assert(crystalRecipes.arrow_abissalite.count==12 and crystalRecipes.arrow_abissalite.cost.stone==1 and crystalRecipes.arrow_abissalite.cost.abissalite==1)
assert(crystalRecipes.abissalite_maul.cost.pressure_core==1)
print("Abissalite ammunition and maul damage verified")

local Difficulty=require("../src/shared/DifficultyRules")
assert(Difficulty.normalize(nil)=="survivor" and Difficulty.normalize("invalid")=="survivor")
for i,id in ipairs(Difficulty.Order) do assert(Difficulty.get(id).rank==i) end
assert(Difficulty.get("explorer").crystalWaves==0 and Difficulty.get("survivor").crystalWaves==1 and Difficulty.get("relentless").crystalWaves==2 and Difficulty.get("cataclysm").crystalWaves==2)
local solo=Difficulty.bossSnapshot("survivor",1000,20,1); local party=Difficulty.bossSnapshot("survivor",1000,20,5)
assert(solo.maxHealth==1000 and party.maxHealth==4000 and party.damage==20 and party.players==5)
assert(Difficulty.starvation("explorer",5,50)==0 and Difficulty.starvation("cataclysm",2,50)==2)
assert(Difficulty.lootCount("cataclysm",3,.1)==5 and Difficulty.lootCount("cataclysm",3,.9)==4)
print("World difficulty, loot and fixed boss snapshot passed")

assert(Items.bowDamage("wood_crossbow","arrow_stone")==8)
assert(Items.bowConfig("arrow_abissalite","wood_crossbow").Draw<Items.Crossbow.Draw)
assert(Items.meleeInterval(Items.Definitions.iron_daggers)<Items.meleeInterval(Items.Definitions.abissalite_sword))
assert(Items.meleeReach(Items.Definitions.iron_daggers)<Items.meleeReach(Items.Definitions.iron_sword))
assert(Ore.Defs.ruby.tier==3 and Items.Magic.Cost==5 and Items.Magic.Pierce==2)
print("Alternative weapons rules passed")

assert(Items.Definitions.iron_daggers.damage==8)
assert(Items.Bee.MarkMultiplier==1.3 and Items.Definitions.bee_scroll.summon)
local beeRecipe; for _,r in ipairs(Recipes) do if r.id=="bee_scroll" then beeRecipe=r end end
assert(beeRecipe and beeRecipe.cost.vine and beeRecipe.cost.tree_seed and beeRecipe.cost.bee_stinger and beeRecipe.cost.honey)

-- Forest King progression: exact workbench recipe, no extra input loss on failure.
local miniRecipe
for _,r in ipairs(Recipes) do if r.id=="strange_miniature" then miniRecipe=r end end
assert(miniRecipe and miniRecipe.station=="bench" and miniRecipe.cost.wood==20 and miniRecipe.cost.forest_core==1 and miniRecipe.cost.pressure_core==1)
local kingBag=Inv.new(Items,nil)
local existingWood=Inv.amount(kingBag,"wood")
Inv.add(Items,kingBag,"wood",20); Inv.add(Items,kingBag,"forest_core",1)
assert(not Inv.craft(Items,kingBag,miniRecipe) and Inv.amount(kingBag,"wood")==existingWood+20 and Inv.amount(kingBag,"forest_core")==1)
Inv.add(Items,kingBag,"pressure_core",1)
assert(Inv.craft(Items,kingBag,miniRecipe) and Inv.amount(kingBag,"strange_miniature")==1)
assert(Inv.amount(kingBag,"forest_core")==0 and Inv.amount(kingBag,"pressure_core")==0 and Inv.amount(kingBag,"wood")==existingWood)
print("Forest King progression recipe passed")

-- Sacred fruit unlock is permanent in saves and cannot grant a fifth slot.
local sacredBag=Inv.new(Items,nil)
assert(sacredBag.gear.accessory4==nil)
Inv.add(Items,sacredBag,"trail_boots",1)
assert(not Inv.equip(Items,sacredBag,4,"accessory4"))
assert(Inv.unlockAccessory(sacredBag) and not Inv.unlockAccessory(sacredBag))
assert(Inv.equip(Items,sacredBag,4,"accessory4"))
local sacredReload=Inv.new(Items,sacredBag)
assert(sacredReload.gear.accessory4=="trail_boots" and not Inv.unlockAccessory(sacredReload))
assert(Inv.unequip(Items,sacredReload,"accessory4",4))
assert(Inv.new(Items,sacredReload).gear.accessory4==false)
for _,id in ipairs({"iron_sword","abissalite_maul","wood_crossbow","iron_daggers","ruby_staff","bee_scroll"}) do
 local class=Items.weaponClass(id); assert(class and Items.Definitions[Items.RewardWeapons[class]])
end
assert(Items.rewardWeapon({warrior=30,tank=100,ranged=20})=="ancestral_fists")
assert(Items.rewardWeapon({assassin=100,mage=150,summoner=120})=="rooter")
assert(Items.rewardWeapon({summoner=500})=="autoseeder")
assert(Items.rewardWeapon({})=="ancestral_sword")
print("Sacred fruit save and six class reward rules passed")

-- Onboarding and Forest King achievement graph.
local Dstart=require("../src/shared/DifficultyRules")
assert(Dstart.earlySpawn(0,false)==0 and Dstart.earlySpawn(119,false)==0)
assert(Dstart.earlySpawn(120,false)==.4 and Dstart.earlySpawn(599,false)==.4 and Dstart.earlySpawn(600,false)==1)
assert(Dstart.earlySpawn(0,true)==1)
local kingAch=Ach.new({version=8,earned={journey=true,iron_wood=true,pressure_core=true},progress={}})
assert(Ach.revealed(Ach.byId.ancestral_fell,Ach.completed(kingAch)))
assert(not Ach.revealed(Ach.byId.forest_king,Ach.completed(kingAch)))
for _,id in ipairs({"ancestral_fell","forest_core","miniature_craft","king_summon","forest_king","sacred_fruit_collect","sacred_fruit_eat","sacred_fell","forest_heart","ancestral_sword","ancestral_fists","tree_launcher","wooden_stakes","rooter","autoseeder"}) do
 assert(Ach.add(kingAch,id,1)); assert(Ach.completed(kingAch)[id])
end
assert(Ach.new(kingAch).earned.autoseeder)
local guest=Ach.new({version=Ach.version,earned={journey=true},progress={}})
local changed,new=Ach.add(guest,"forest_king",1)
assert(changed and #new==1 and new[1]=="forest_king")
assert(Ach.revealed(Ach.byId.forest_king,Ach.completed(guest)) and not Ach.completed(guest).king_summon)
assert(Ach.revealed(Ach.byId.sacred_fell,Ach.completed(guest)))
assert(Ach.new(guest).earned.forest_king)
local _,later=Ach.add(guest,"king_summon",1); assert(#later==1 and later[1]=="king_summon")
print("Forest King achievement chain, out-of-order completion and early spawn rules passed")

-- Added ancestral ability achievements keep discovery gating and preserve old earned IDs.
local ability=Ach.new({version=9,earned={ancestral_sword=true,autoseeder=true},progress={}})
assert(Ach.revealed(Ach.byId.ancestral_sword_hit,Ach.completed(ability)))
assert(Ach.add(ability,"ancestral_sword_hit",1) and Ach.completed(ability).ancestral_sword_hit)
assert(Ach.add(ability,"autoseeder_three",1) and Ach.completed(ability).autoseeder_three)
assert(Ach.completed(Ach.new(ability)).ancestral_sword_hit)

-- Persistent discard lock and independent abyssal attack selection.
local discarded={discardOwner=17}
local eligible,changed=Inv.discardEligible(discarded,17,5,true)
assert(not eligible and not changed and discarded.discardOwner==17)
assert(Inv.discardEligible(discarded,42,5,true) and discarded.discardOwner==17)
assert(not Inv.discardEligible(discarded,17,14,true))
eligible,changed=Inv.discardEligible(discarded,17,15,true)
assert(eligible and changed and discarded.discardOwner==nil)
assert(Inv.discardEligible(discarded,17,4,true))
assert(Inv.discardEligible({discardOwner=17},17,0,false))
assert(Inv.discardEligible({},17,0,true))
assert(Combat.abyssNext(nil)=="spikes")
assert(Combat.abyssNext("spikes")=="heavy" and Combat.abyssNext("heavy")=="spikes")
assert(Combat.abyssJump(true,0)>Combat.abyssJump(false,1))
local easy,normal,hard,extreme=Combat.abyssSlam(1),Combat.abyssSlam(2),Combat.abyssSlam(3),Combat.abyssSlam(4)
assert(easy.directions==0 and easy.radius==0)
assert(normal.directions==2 and normal.perDirection==3)
assert(hard.directions>=8 and extreme.directions>=hard.directions)
assert(normal.radius<hard.radius and hard.radius<extreme.radius)
assert(normal.damage<hard.damage and hard.damage<extreme.damage)
assert(normal.push<hard.push and hard.push<extreme.push)
print("Discard owner lock and alternating abyssal landing patterns passed")

assert(Combat.Plant.Speed==12 and Combat.Plant.Range==24 and Combat.Plant.Contact==1.2)
assert(Items.AbyssSpore.Damage==10 and Items.Definitions.abyss_staff.damage==10)
do
 local attrs={WildsArmorSet="heavy",WildsMaulAt=20,WildsMaulDuration=1}
 function attrs:GetAttribute(k) return self[k] end
 assert(Combat.pushFactor(attrs,20.5)==.5 and Combat.pushFactor(attrs,22)==1)
 attrs.WildsFlailPhase="out"
 assert(Combat.pushFactor(attrs,22)==.5)
 attrs.WildsArmorSet="iron"
 assert(Combat.pushFactor(attrs,22)==1)
end
assert(Combat.plantEligible(20,3,false,false))
assert(not Combat.plantEligible(20,3,true,false))
assert(not Combat.plantEligible(25,3,false,false))
assert(not Combat.plantEligible(10,3,false,true))
assert(Combat.plantDamage(1)==30 and Combat.afterArmor(30,10,"survivor")==25.2)
assert(Items.Bee.Range==28 and Items.Bee.MarkRelease==32 and Items.Bee.Seek==70)
local hosts=0
for x=-8,8 do for z=-8,8 do for i=0,3 do for j=0,3 do
 local has=Combat.plantHost(123,x,z,i,j)
 assert(has==Combat.plantHost(123,x,z,i,j))
 if has then hosts+=1 end
end end end end
assert(hosts>200 and hosts<550)
print("Carnivore water eligibility, damage, host distribution and bee mark range passed")

local Guide=require("../src/shared/RecipeGuideRules")
local guideBag=Inv.new(Items,nil)
guideBag.slots[4]={id="wood",n=2}
guideBag.slots[5]={id="wood",n=3}
assert(Guide.materials(guideBag.slots,Items).wood==5)
local woodRecipes=Guide.forMaterial(Recipes,Items,"wood")
local foundBench,foundCharcoal=false,false
for _,r in ipairs(woodRecipes) do assert(r.cost.wood); if r.output=="bench" then foundBench=true elseif r.output=="charcoal" then foundCharcoal=true end end
assert(foundBench and foundCharcoal and #woodRecipes>5)
local patchRecipes=Guide.forMaterial(Recipes,Items,"patches")
assert(#patchRecipes==1 and patchRecipes[1].output=="improved_backpack" and patchRecipes[1].station=="loom")
assert(#Guide.forMaterial(Recipes,Items,"recipe_book")==0)
assert(Inv.amount(guideBag,"wood")==5)

-- Coal/charcoal share a single recipe cost group, but remain distinct inventory items.
local mixed=Inv.new(Items,nil)
Inv.add(Items,mixed,"abissalite",4); Inv.add(Items,mixed,"iron_bar",2); Inv.add(Items,mixed,"coal",1); Inv.add(Items,mixed,"charcoal",1)
assert(Inv.recipeAmount(mixed,"coal")==2 and Inv.amount(mixed,"coal")==1)
assert(Inv.canCraft(Items,mixed,newRecipes.abissalite_lantern))
assert(Inv.craft(Items,mixed,newRecipes.abissalite_lantern))
assert(Inv.amount(mixed,"coal")==0 and Inv.amount(mixed,"charcoal")==0)
local coalOnly=Inv.new(Items,nil); Inv.add(Items,coalOnly,"wood",6); Inv.add(Items,coalOnly,"stone",3); Inv.add(Items,coalOnly,"charcoal",2)
assert(Inv.craft(Items,coalOnly,newRecipes.torch) and Inv.craft(Items,coalOnly,newRecipes.campfire_coal))
local coalRecipes=Guide.forMaterial(Recipes,Items,"coal")
local charcoalRecipes=Guide.forMaterial(Recipes,Items,"charcoal")
assert(#coalRecipes==#charcoalRecipes and #coalRecipes>=3)
for i,r in ipairs(coalRecipes) do assert(r.id==charcoalRecipes[i].id) end
local double=Inv.new(Items,nil); Inv.add(Items,double,"coal",1)
assert(not Inv.craft(Items,double,{output="torch",cost={coal=1,charcoal=1}}))
assert(Inv.amount(double,"coal")==1)

-- Replay old worlds with independent difficulty claims and one account title.
do
 local G=require("../src/shared/GemRules")
 local profile=G.profile(nil)
 assert(#Ach.nodes==247)
 for _,node in ipairs(Ach.nodes) do assert(node.level>=1 and node.level<=10 and G.value(node,"explorer")>0) end
 local old=Ach.new({version=10,earned={forest_king=true,retired=true,plant_tree=true},progress={wood=10}})
 Ach.restoreExtras(old,{upgraded=true,gear={head="iron_helmet",chest="iron_chestplate",legs="iron_leggings",accessory1="a",accessory2="b",accessory4="c"}},{treasures={ruin={1,2}}})
 assert(old.earned.full_iron and old.earned.three_accessories and old.earned.map_used and old.earned.bag_upgrade)
 assert(old.progress.plant_ten==1 and old.earned.wood and not old.earned.marked_treasure)
 local pending,fresh=G.apply(profile,Ach.byId,"survivor",{forest_king="pending",retired="pending",journey=true},nil)
 assert(pending==50 and fresh==5 and profile.gems==55)
 G.apply(profile,Ach.byId,"survivor",{forest_king=true,journey=true},"forest_king")
 assert(profile.gems==55 and profile.featured=="forest_king")
 G.apply(profile,Ach.byId,"free",{tree=true},"tree")
 assert(profile.gems==55 and profile.featured=="forest_king")
 for _,mode in ipairs({"explorer","relentless","cataclysm"}) do
  G.apply(profile,Ach.byId,mode,{forest_king=true},nil)
 end
 assert(profile.gems==255 and #G.summary(profile,Ach.byId).ids==2)
 G.apply(profile,Ach.byId,nil,{},"")
 assert(profile.featured=="")
 for _,key in ipairs({"ancestral_sword","ancestral_fists","tree_launcher","wooden_stakes","rooter","autoseeder","deep_enter","jungle_visit","snow_visit","desert_visit","cave","ocean"}) do old.earned[key]=true end
 old.progress.seen_forest=1
 local restored=Ach.new(old)
 Ach.restoreExtras(restored)
 assert(restored.earned.all_biomes and restored.earned.ancestral_collection and restored.progress.plant_ten==1)
 print("Account rewards and achievement backfill passed")
end

do
 local atelier=require("../src/shared/Atelier")
 assert(#atelier.boxes==15)
 for index,box in ipairs(atelier.boxes) do
  assert(#box.drops==6)
  local counts={}
  for n=1,atelier.scale do local id=atelier.roll(box,n); counts[id]=(counts[id] or 0)+1 end
  for rank,item in ipairs(box.drops) do assert(item.target and item.index and item.rank==rank and counts[item.id]==item.weight) end
  local data={gems=box.cost,cosmetics={}}
  local order={index=index,token="a",id=box.drops[1].id}
  atelier.purchase(data,order)
  atelier.purchase(data,order)
  assert(data.gems==0 and data.cosmetics[order.id]==1)
  order.token="b"
  assert(atelier.purchase(data,order).error)
  data.gems=box.cost
  atelier.purchase(data,order)
  assert(data.cosmetics[order.id]==2)
 end
 print("Atelier: all 150000 outcomes and purchases passed")
end

do
 local catalog=require("../src/shared/Atelier")
 local art=require("../src/lobby/AtelierArt")
 local unique={}
 local count=0
 local function check(spec)
  local solids,hinged=0,0
  art.draw(spec,function(group,x,y,z,w,h,d,hex,a,n,lo,hi)
   assert(w>0 and h>0 and d>0 and a==a and #hex==6 and hex:match("^%x+$"))
   assert(math.max(math.abs(x),math.abs(y),math.abs(z))<10)
   if group==1 then hinged+=1 end
   solids+=1
  end)
  assert(solids>2 and solids<150)
  assert((hinged>0)==(spec.rank==nil))
  count+=1
 end
 for _,box in ipairs(catalog.boxes) do
  check(box)
  assert(box.drops[6].weight==({1,5,10})[box.tier])
  for _,item in ipairs(box.drops) do
   assert(not unique[item.id] and not unique[item.name])
   unique[item.id]=true; unique[item.name]=true
   assert(item.base and #item.base>0)
   assert(item.remodel==(item.category==1 or box.tier==3 or (box.tier==2 and item.rank>=3) or item.rank>=4))
   if item.category==3 then assert(Items.Definitions[item.base].model==item.base) end
   local base,trim,accent=art.palette(item)
   for _,hex in ipairs({base,trim,accent}) do assert(#hex==6 and hex:match("^%x+$")) end
   count+=1
  end
 end
 assert(count==105 and catalog.items.atelier1_1_1.legacy)
 assert(catalog.items.atelier2_8_5.target=="Espada de abissalita")
 assert(catalog.items.atelier2_11_5.base=="abyss_slime")
 assert(catalog.items.atelier2_11_6.base=="abyss_slime")
 assert(catalog.items.atelier2_8_5.base=="abissalite_sword")
 print("Atelier: 15 hinged boxes, 90 base mappings and palettes passed")
end
do
 local gems=require("../src/shared/GemRules")
 local d=gems.profile({gems=17,claims={x=true},cosmetics={test=3}})
 local user="TheLegendFoxy157"
 assert(gems.testCredit(d,1,user)==0 and gems.testCredit(d,10787517308,user.."1")==0)
 assert(gems.testCredit(d,10787517308,user)==9999)
 d.gems-=50
 assert(gems.testCredit(gems.profile(table.clone(d)),10787517308,user:lower())==0)
 assert(d.gems==9966 and d.claims.x and d.cosmetics.test==3)
 print("Atelier: isolated one-time credit passed")
end


do
local I=require("../src/shared/Items")
local Inv=require("../src/shared/Inventory")
local Recipes=require("../src/shared/Recipes")
local expected={fisher=7,iron=13,heavy=25,rogue=10,mage=8,hunter=7,necro=4}
local function near(a,b) assert(math.abs(a-b)<.000001, tostring(a).." != "..tostring(b)) end
for _,key in ipairs(I.ArmorOrder) do
 if key=="desert" then continue end
 local s=I.ArmorSets[key]; local gear={head=s.head,chest=s.chest,legs=s.legs}
 local stats=I.gearStats(gear); assert(stats.set==key); near(stats.defense,expected[key]); near(Inv.defense(I,{gear=gear}),expected[key])
 assert(I.setCount(gear,key)==3); gear.legs=false; assert(I.gearStats(gear).set==nil); assert(I.setCount(gear,key)==2)
 for _,slot in ipairs({"head","chest","legs"}) do assert(I.canEquip(s[slot],slot)); local found=false; for _,r in ipairs(Recipes) do if r.output==s[slot] then found=true; for id in pairs(r.cost) do assert(I.Definitions[id],id) end end end; assert(found,s[slot]) end
end
local function stats(k) local s=I.ArmorSets[k]; return I.gearStats({head=s.head,chest=s.chest,legs=s.legs}) end
near(stats("fisher").monsterRate,.6); near(I.gearStats({head="fisher_helmet",legs="fisher_boots"}).monsterRate,1)
near(stats("heavy").smasher,1.15); near(I.smasherDamage(22,"iron_flail",1.1),24.2); near(I.smasherDamage(40,"ancestral_fists",1.1),44); near(I.smasherDamage(12,"iron_sword",1.1),12)
near(stats("rogue").detection,.75); near(stats("mage").mana,1.4); near(stats("hunter").ammo,.2); near(stats("hunter").cadence,1.1); near(stats("rogue").move,1.1); assert(stats("necro").minions==1)
assert(I.sparesAmmo(.1,.099) and not I.sparesAmmo(.1,.1) and not I.sparesAmmo(0,0))
assert(I.gearStats({head="witch_hat",chest="necro_mantle",legs="scrap_boots"}).set==nil)
print("Six armor sets, recipes, mixed pieces and 3/3 bonuses OK")

end

do
local I=require("../src/shared/Items")
local O=require("../src/shared/OreRules")
local R=require("../src/shared/Recipes")
assert(I.weaponClass("improvised_staff")=="mage")
assert(I.Definitions.improvised_staff.damage<I.Definitions.ruby_staff.damage)
assert(I.magicConfig("improvised_staff").Pierce==1 and I.magicConfig("ruby_staff")==I.Magic)
assert(O.Defs.manekita.tier==2 and O.Defs.manekita.min==2)
assert(O.manekitaKind("stone",13)=="manekita" and O.manekitaKind("stone",14)=="stone")
assert(O.manekitaKind("iron_ore",0)=="iron_ore")
local found=false
for _,r in ipairs(R) do if r.id=="improvised_staff" then assert(r.cost.manekita==2 and r.cost.wood==4 and r.cost.slime_gel==3 and r.cost.fur==2); found=true; break end end
assert(found,"Missing recipe"); print("Manekita prototype recipe and magic configuration OK")

end

do
local I=require("../src/shared/Items")
local recipes=require("../src/shared/Recipes")
assert(I.Definitions.bone_daggers.dual and I.Definitions.bone_daggers.damage<I.Definitions.iron_daggers.damage)
assert(I.Definitions.bone_daggers.interval==I.Definitions.iron_daggers.interval)
local s=I.maulConfig("stone_maul")
assert(s.DirectDamage<I.Maul.DirectDamage and s.Radius<I.Maul.Radius and I.maulDamage(5,s)==0 and I.maulDamage(2,s)==16)
assert(I.Necromancy.SkeletonHP==20 and I.Necromancy.Respawn==8)
local hp,damage=I.soulStats("abyss_slime"); assert(hp==56 and damage==8)
assert(not I.soulStats("forest_king") and not I.soulStats("hare") and not I.soulStats("penguin"))
local n=0; for _,r in ipairs(recipes) do if r.id=="dead_grimoire" or r.id=="stone_maul" or r.id=="bone_daggers" then n+=1; assert(r.station=="bench") end end
assert(n==3)
print("Prototype equipment, recipes, stone maul and soul balancing OK")

end

do
local Items=require("../src/shared/Items")
for _,cfg in ipairs({Items.Bow,Items.FastArrow,Items.Crossbow,Items.FastCrossbow}) do
 for _,height in ipairs({-12,0,12}) do
  local time=assert(Combat.flightTime(math.sqrt(80^2+height^2),height,cfg.Speed,cfg.Gravity))
  local vy=math.sqrt(cfg.Speed^2-(80/time)^2)
  if height+.5*cfg.Gravity*time^2<0 then vy=-vy end
  assert(math.abs(vy*time-.5*cfg.Gravity*time^2-height)<.001)
 end
end
assert(not Combat.flightTime(400,0,100,34))
local f=Items.Flail
assert(f.ChargeTime==3 and f.Recovery==.5 and f.Damage==22)
assert(Items.flailRange(0)==12)
assert(Items.flailRange(1.5)==18)
assert(Items.flailRange(3)==24 and Items.flailRange(12)==24)
assert(Items.flailAngle(2)-Items.flailAngle(1)>Items.flailAngle(1)-Items.flailAngle(0))
assert(math.abs((Items.flailAngle(4)-Items.flailAngle(3))-f.SpinMax)<.00001)
assert(Items.flailOutTime(6)>=.2 and Items.flailOutTime(24)>Items.flailOutTime(6))
assert(Items.flailReturnTime(24)<Items.flailOutTime(24))
assert(Items.flailReturnTime(0)>=.16)
assert(f.SplashRadius==3.25 and f.SplashDamage==10 and f.SplashTargets==3)
assert(f.SplashDamage<f.Damage and f.HitRadius>f.Radius)
assert(Items.flailAimScore(1,10,15)~=nil)
assert(Items.flailAimScore(math.cos(math.rad(15)),10,15)~=nil)
assert(Items.flailAimScore(math.cos(math.rad(28)),10,15)==nil)
assert(Items.flailAimScore(1,20,15)==nil)
assert(Items.flailAimScore(1,8,15)<Items.flailAimScore(math.cos(math.rad(12)),8,15))
print("Flail charge, acceleration, range, travel, recovery, aim assistance and reduced splash rules OK")

end

do
 local D=require("../src/shared/DesertRules")
 local R=require("../src/shared/RuinRules")
 assert(D.RuinEvery==120)
 for _,size in ipairs({"Small","Medium","Large","Colossal"}) do assert(D.cryptQuota(size,R)==R.quota(size)) end
 assert(#D.footprint(4,-2,true)==18 and #D.footprint(4,-2,false)==1)
 assert(D.quota(29)==0 and D.quota(30)==1 and D.quota(91)==1 and D.quota(240)==2)
 print("Independent desert and catacomb rarity and footprint passed")
end

do
 local C=require("../src/world/CryptRules")
 assert(C.height(0,1)==0 and C.height(.4,1)==3.5 and C.height(2,1)==0)
 assert(C.underground(0,-36,-64) and not C.underground(300,-36,-64))
 print("Catacomb trap cycle and chamber bounds OK")
end
