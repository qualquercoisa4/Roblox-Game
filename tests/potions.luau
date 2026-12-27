local fs=require("@lune/fs")
local luau=require("@lune/luau")
local Items=require("../src/shared/Items")
local Food=require("../src/shared/FoodRules")
local Recipes=require("../src/shared/Recipes")
local Inv=require("../src/shared/Inventory")
local bag=Inv.new(Items)
Inv.add(Items,bag,"abissalite",1)
for _,r in ipairs(Recipes) do
 if r.output=="glass_flask" then assert(r.station=="anvil" and Inv.craft(Items,bag,r)) end
end
assert(Inv.amount(bag,"glass_flask")==1)
local src=fs.readFile("src/world/Survival.luau")
local h={Health=10,MaxHealth=200}
local p={Character={FindFirstChild=function() end,FindFirstChildOfClass=function() return h end}}
function p:GetAttribute(k) return self[k] end
function p:SetAttribute(k,v) self[k]=v end
local ctx={inventory=bag,limits={mana=200},mana=5}
local eating={}
local function noop() end
local env={Items=Items,Food=Food,currentContext=function() return ctx end,contexts={[p]=ctx},eating=eating,
 stopEat=function() eating[p]=nil end,workspace={GetServerTimeNow=function() return 100 end},
 manaUpdate=noop,onDirty=noop,equip=noop,send=noop}
local tickEat=luau.load(src:sub(src:find("local function tickEat",1,true),src:find("local function stopCook",1,true)-1).."return tickEat",{environment=env})()
local function drink(id,swap)
 local slot={id=id,n=2}
 bag.slots[bag.selected]=slot
 eating[p]={char=p.Character,id=id,slot=slot,index=bag.selected,started=os.clock()-1}
 if swap then bag.slots[bag.selected]=false end
 tickEat(p)
 assert(not eating[p])
 return slot.n
end
local count=0
for _,dish in ipairs(Food.dishes) do
 local id=dish.output
 local spec=Items.Definitions[id].potion
 if not spec then continue end
 count+=1
 local tier=spec.tier
 local cost=dish.cost
 assert(cost.glass_flask==1 and cost.red_berry==5*tier)
 assert((cost.abissalite or 0)==(if spec.resource=="heal" then ({0,1,5})[tier] else 0))
 assert((cost.manekita or 0)==(if spec.resource=="mana" then ({0,1,6})[tier] else ({0,0,1})[tier]))
 h.Health=10; ctx.mana=5; p.PotionUntil=nil
 assert(drink(id,true)==2 and drink(id)==1)
 local gain=({25,75,150})[tier]
 assert(h.Health==(if spec.resource=="heal" then 10+gain else 10))
 assert(ctx.mana==(if spec.resource=="mana" then 5+gain else 5))
 assert(p.PotionUntil==100+({25,40,60})[tier])
 assert(drink("mana_potion_1")==2 and drink("heal_potion_1")==2)
 p.PotionUntil=100; h.Health=199; ctx.mana=199
 assert(drink(id)==1)
 assert((if spec.resource=="heal" then h.Health else ctx.mana)==200)
 p.PotionUntil=nil; assert(drink(id)==2)
end
assert(count==6)
print("Flask, six brews, server consumption, swap, shared lockout, expiry and caps passed")
local rb=require("@lune/roblox")
local models=fs.readFile("src/shared/ItemModels.luau")
local build=models:sub(models:find("local function part(",1,true),models:find("local wood=",1,true)-1)
 ..models:sub(models:find("function Models.make(",1,true),models:find(" local fishModel=",1,true)-1).."end return Models.make"
local make=luau.load(build,{environment={Models={},Items=Items,Vector3=rb.Vector3,CFrame=rb.CFrame,Color3=rb.Color3,Enum=rb.Enum,Instance=rb.Instance}})()
assert(not make("glass_flask"):FindFirstChild("Elixir"))
for _,id in ipairs(Items.Potions) do assert(make(id):FindFirstChild("Elixir")) end
print("Flask and six potion models built")
