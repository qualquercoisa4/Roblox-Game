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
assert(Ach.add(a,"wood",10)); assert(not Ach.completed(a).wood)
assert(Ach.add(a,"tree",1) and a.pinned=="bench_craft")
assert(Ach.add(a,"bench",1)); assert(not Ach.completed(a).bench)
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
assert(not Ach.completed(Ach.new({progress={stone=1}})).stone)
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
