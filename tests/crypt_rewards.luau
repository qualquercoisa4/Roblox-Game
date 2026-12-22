local C=require("../src/shared/ChestRules")
local e={rewards={["1"]="thorn_crown",["2"]="torn_grimoire"}}
local items={Definitions={thorn_crown={max=1},torn_grimoire={max=1}}}
local bag={slots={{id="stone",n=1}},revision=0}
local function claim(uid,opt)
 return C.claim(items,bag,e,{UserId=uid},opt or {from=1})
end
assert(not claim(1) and not claim(1,{from=1,to=1}))
bag.slots[1]=false
assert(not claim(3) and not claim(1,{from=1,deposit=true}))
assert(claim(1) and bag.slots[1].id=="thorn_crown")
bag.slots[1]=false
assert(not claim(1) and claim(2) and bag.slots[1].id=="torn_grimoire")
assert(not next(e.rewards) and bag.revision==2)
print("Crypt rewards passed")
