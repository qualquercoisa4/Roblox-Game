local I=require("../src/shared/Inventory")
local C=require("../src/shared/ChestRules")
local items=require("../src/shared/Items")
local bag=I.new(items)
local favorite={id="wood",n=2,favorite=true}
bag.slots[10]={id="wood",n=8}
bag.slots[12]=favorite
bag.slots[13]={id="wood",n=25}
bag.slots[15]={id="stone",n=6}
C.sort(items,bag.slots,10)
assert(bag.slots[12]==favorite and not I.take(items,bag,12))
assert(I.new(items,bag).slots[12].favorite)
local a,b=table.create(27,false),table.create(27,false)
for i=1,26 do a[i]={id="coal",n=99} end
a[27]={id="wood",n=95}; b[1]={id="wood",n=1}
assert(C.depositMatching(items,bag,a) and C.depositMatching(items,bag,b))
assert(a[27].n==99 and b[1].n==30 and I.amount(bag,"stone")==6 and I.amount(bag,"wood")==2)
local recipe={cost={coal=5,stone=7},output="torch",count=4}
local totals={charcoal=2,coal=3,stone=1}
assert(I.canCraft(items,{slots=bag.slots,nearby=totals},recipe))
local ok,_,needed=I.craft(items,bag,recipe,totals)
assert(ok and needed.stone==1 and needed.coal==3 and needed.charcoal==2 and I.amount(bag,"torch")==4)
b[2]={id="charcoal",n=2}; b[3]={id="stone",n=1}
C.withdraw(a,needed); C.withdraw(b,needed)
assert(a[1].n==96 and not b[2] and not b[3])
for i=1,#bag.slots do bag.slots[i]={id="wood",n=99} end
assert(not I.craft(items,bag,recipe,{coal=5,stone=7}))
print("Favorites, matching deposit, mixed crafting and capacity OK")

-- Clicks and drags must request the same split, even in an expanded backpack.
local shared=C.copy({{id="wood",n=9}})
local viewer=I.new(items)
viewer.slots[4]={id="improved_backpack",n=1}
assert(I.upgradeBackpack(items,viewer,4))
local function gesture(from,to,mode)
 return C.request(shared,from,to,mode,true)
end
assert(C.transfer(items,viewer,shared,gesture(1,22,"withdraw")))
assert(shared[1].n==5 and viewer.slots[22].n==4)
assert(C.transfer(items,viewer,shared,gesture(22,2,"deposit")))
assert(shared[2].n==2 and viewer.slots[22].n==2)
assert(C.transfer(items,viewer,shared,gesture(1,2,"internal")))
assert(shared[1].n==3 and shared[2].n==4)
local take,put,move=gesture(1,22,"withdraw"),gesture(22,3,"deposit"),gesture(2,1,"internal")
local rev=viewer.revision
shared[1].n=2; shared[3]={id="stone",n=1}
for _,opt in ipairs({take,put,move}) do
 assert(not C.transfer(items,viewer,shared,opt))
end
assert(viewer.revision==rev and shared[1].n==2 and shared[2].n==4 and viewer.slots[22].n==2)
print("Split gestures and stale shared chest transfers passed")
