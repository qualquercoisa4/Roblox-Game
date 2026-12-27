local I=require("../src/shared/Inventory")
local items=require("../src/shared/Items")
local bag=I.new(items)
local offer={"coal",2,"torch",6}
assert(not I.barter(items,bag,offer))
for i=1,#bag.slots do bag.slots[i]={id="stone",n=1} end
bag.slots[1]={id="coal",n=3}
bag.slots[2]={id="torch",n=62}
assert(not I.barter(items,bag,offer))
assert(bag.revision==0 and bag.slots[1].n==3 and bag.slots[2].n==62)
bag.slots[1].n=2
assert(I.barter(items,bag,offer) and I.amount(bag,"torch")==68)
bag.slots[1]={id="iron_ore",n=4}
assert(I.barter(items,bag,{"iron_ore",4,"iron_bar",1}) and I.amount(bag,"iron_bar")==1)
bag.slots[1]={id="merchant_station",n=1}
assert(I.new(items,bag).slots[1].id=="merchant_station")
local coins=I.new(items)
assert(I.add(items,coins,"iron_bar",5)==5)
assert(I.add(items,coins,"gold_coin",9970)==9970)
assert(I.barter(items,coins,items.MerchantOffers[1]))
assert(I.amount(coins,"iron_bar")==0 and I.amount(coins,"gold_coin")==10020)
assert(coins.slots[5].n==9999 and coins.slots[4].n==21)
assert(I.amount(I.new(items,coins),"gold_coin")==10020)
print("Merchant exchanges, coin overflow and saved station OK")
