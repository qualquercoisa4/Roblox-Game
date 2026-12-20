local I=require("../src/lab/Items")
local Inv=require("../src/lab/Inventory")
local Recipes=require("../src/lab/Recipes")
local expected={iron=.13,heavy=.20,rogue=.10,mage=.08,hunter=.07,necro=.04}
local function near(a,b) assert(math.abs(a-b)<.000001, tostring(a).." != "..tostring(b)) end
for _,key in ipairs(I.ArmorOrder) do
 if key=="desert" then continue end
 local s=I.ArmorSets[key]; local gear={head=s.head,chest=s.chest,legs=s.legs}
 local stats=I.gearStats(gear); assert(stats.set==key); near(stats.defense,expected[key]); near(Inv.defense(I,{gear=gear}),expected[key])
 assert(I.setCount(gear,key)==3); gear.legs=false; assert(I.gearStats(gear).set==nil); assert(I.setCount(gear,key)==2)
 for _,slot in ipairs({"head","chest","legs"}) do assert(I.canEquip(s[slot],slot)); local found=false; for _,r in ipairs(Recipes) do if r.output==s[slot] then found=true; for id in pairs(r.cost) do assert(I.Definitions[id],id) end end end; assert(found,s[slot]) end
end
local function stats(k) local s=I.ArmorSets[k]; return I.gearStats({head=s.head,chest=s.chest,legs=s.legs}) end
near(stats("heavy").smasher,1.1); near(I.smasherDamage(22,"iron_flail",1.1),24.2); near(I.smasherDamage(40,"ancestral_fists",1.1),44); near(I.smasherDamage(12,"iron_sword",1.1),12)
near(stats("rogue").detection,.75); near(stats("mage").mana,1.3); near(stats("hunter").ammo,.1); assert(stats("necro").minions==1)
assert(I.sparesAmmo(.1,.099) and not I.sparesAmmo(.1,.1) and not I.sparesAmmo(0,0))
assert(I.gearStats({head="witch_hat",chest="necro_mantle",legs="scrap_boots"}).set==nil)
print("Six armor sets, recipes, mixed pieces and 3/3 bonuses OK")
