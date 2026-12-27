local R=require("../src/shared/FishingRules")
local I=require("../src/shared/Inventory")
local Items=require("../src/shared/Items")
local Food=require("../src/shared/FoodRules")
local Recipes=require("../src/shared/Recipes")
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local V=require("@lune/roblox").Vector3
for rod,slots in pairs({wood_rod=0,iron_rod=2,abissalite_rod=3}) do
 for quality=1,3 do
  local counts=table.create(7,0)
  for n=1,100 do
   for bonus=1,100 do
    local tier=R.roll(n,quality,bonus,rod) or 7
    counts[tier]+=1
   end
  end
  assert(counts[7]==5100)
  assert(counts[6]==(if slots==0 then 0 else slots*100+100*(quality-1)))
  if quality==1 then assert(counts[5]==400 and counts[4]==(8-slots)*100) end
 end
end
assert(R.roll(26,2,25,"wood_rod")==2 and R.roll(26,2,26,"wood_rod")==1)
local bag=I.new(Items)
I.add(Items,bag,"iron_bar",5)
assert(#Items.MerchantOffers==4 and I.barter(Items,bag,Items.MerchantOffers[1]))
assert(I.amount(bag,"gold_coin")==50)
I.add(Items,bag,"gold_coin",120)
for i,id in ipairs(R.baits) do
 assert(I.barter(Items,bag,Items.MerchantOffers[i+1]))
 assert(I.amount(bag,id)==1)
end
assert(I.amount(bag,"gold_coin")==0)
local rods=0
for _,r in ipairs(Recipes) do
 if R.rods[r.output] then
  rods+=1
  local inv=I.new(Items)
  for k,n in pairs(r.cost) do I.add(Items,inv,k,n) end
  assert(I.craft(Items,inv,r))
 end
end
assert(rods==3)
local rng={NextInteger=function(_,a) return a end}
for _,zone in ipairs(R.order) do
 local pool=R.waters[zone]
 assert(#pool==4 and Items.Definitions[pool.weapon].damage)
 for _,item in ipairs(pool.loot) do assert(Items.Definitions[item],item) end
 assert(#R.loot(zone,rng)==27)
 for tier=1,4 do
  local id=R.id(zone,tier)
  local inv=I.new(Items)
  I.add(Items,inv,id,6)
  local cooked=Items.Definitions[id].cooksTo
  assert(Food.replace(Items,inv,4,id,cooked))
  assert(Items.Definitions[cooked].hunger)
  assert(not Food.meals[id])
  if tier==1 then assert(not Food.meals[cooked])
  else
   local meal,expires=Food.meal(nil,nil,cooked,10)
   assert(meal==cooked and expires==130)
   assert(Food.meals[meal].percent==({0,3,6,10})[tier])
   assert(Items.Definitions[cooked].description)
   if tier>2 then
    local kept,untilTime=Food.meal(meal,expires,R.id(zone,2).."_cooked",20)
    assert(kept==meal and untilTime==expires)
   end
  end
  local found=false
  for _,dish in ipairs(Food.dishes) do
   if dish.output==cooked then
    local cost,count=Food.ingredients(I,inv,{},dish)
    assert(count==5 and cost[id]==5)
    found=true
   end
  end
  assert(found)
 end
end

-- Execute the server state machine with a deterministic clock and water surface.
local now,roll=0,26
local source=fs.readFile("src/world/Fishing.luau")
local factory=luau.load("return function(Rules,Inv,Water,workspace,Vector3,RaycastParams,Random)\n"..source:sub((assert(source:find("local F={}",1,true)))).."\nend")()
local wet=true
local water={sample=function() if wet then return 0,4,"forest" end end}
local world={GetServerTimeNow=function() return now end,Raycast=function() return nil end}
local random={new=function() return {NextInteger=function() return roll end,NextNumber=function(_,a,b) return (a+b)/2 end} end}
local F=factory(R,I,water,world,V,{new=function() return {} end},random)
local c={SetAttribute=function(self,key,val) self[key]=val end}
local hr={Parent=c,Position=V.new(0,3,0)}
local ctx={player={GetAttribute=function() return "surface" end},inventory=I.new(Items)}
local slot={id="wood_rod",n=1}
ctx.inventory.slots[1]=slot
local paid,received=0,0
local function tick(dt)
 now+=dt
 F.tick(ctx,hr,slot,function() paid+=1 end,function(id)
  assert(id=="fish_forest_1")
  received+=1
 end)
end
local function cast()
 now+=2
 F.cast(ctx,hr,slot,V.new(13,0,0),function() end)
end
cast(); assert(not ctx.fishing)
I.add(Items,ctx.inventory,"bait_common",4)
wet=false; cast(); tick(2); assert(not ctx.fishing and paid==0)
wet=true
for id,interval in pairs(R.rods) do
 slot.id=id
 roll=75; cast(); tick(interval+.84); assert(paid==0)
 tick(.02); assert(paid==0)
 roll=26; tick(interval); assert(c.FishCatch)
 F.pull(ctx,true,c.FishCastAt-1); assert(not ctx.fishing.pull)
 F.pull(ctx,true,c.FishCastAt)
 for _=1,40 do tick(.1) end
 assert(not ctx.fishing and received==0)
 assert(I.amount(ctx.inventory,"bait_common")==3 and paid==1)
 paid=0
 I.add(Items,ctx.inventory,"bait_common",1)
end
cast(); tick(6)
for _=1,150 do
 if ctx.fishing then
  F.pull(ctx,not c.FishFight,c.FishCastAt)
  F.pull(ctx,not c.FishFight,c.FishCastAt)
 end
 tick(.1)
end
assert(received==1 and paid==1 and not ctx.fishing)
cast(); tick(6)
local stamp=c.FishCastAt
for _=1,57 do tick(.1) end
assert(ctx.fishing and not c.FishFight and received==1)
F.pull(ctx,true,stamp); tick(.1)
F.pull(ctx,false,stamp); tick(.4)
assert(ctx.fishing and c.FishReeled>0)
tick(R.escapeSeconds)
assert(not ctx.fishing and c.FishEscapedCast==stamp and received==1 and paid==2)
cast(); tick(6); slot=nil; tick(.1)
assert(not ctx.fishing and received==1)
print("Fishing tables, bait, merchant, rods, dishes, snap, cancel and single delivery passed")
