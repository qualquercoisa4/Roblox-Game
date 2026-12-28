local C=require("../src/shared/ChestRules")
local items=require("../src/shared/Items")
local e={kind="chest",rewards={["1"]="thorn_crown",["2"]="torn_grimoire"}}
local bag={slots={{id="stone",n=13,favorite=true},{id="starter_sword",n=1,temporary=true}},revision=0}
local function claim(uid,opt)
 return C.claim(items,bag,e,{UserId=uid},opt or {from=1})
end
assert(not claim(1) and not claim(3) and not claim(1,{from=1,to=2}))
assert(not claim(1,{from=1,to=1,half=true}) and not claim(1,{from=1,deposit=true}))
local view=C.contents(e,{UserId=1})
local swap=C.request(view,1,1,"withdraw",false)
local ok,earned=claim(1,swap)
assert(ok and earned and bag.slots[1].id=="thorn_crown" and bag.revision==1)
assert(not claim(1,swap) and not C.depleted(e))
assert(C.contents(e,{UserId=2})[1].id=="torn_grimoire")
assert(not C.contents(e,{UserId=3})[1])
-- Persist the exchanged stack independently from the remaining prize.
local serde=require("@lune/serde")
e=serde.decode("json",serde.encode("json",e))
local saved=C.contents(e,{UserId=1})[1]
assert(saved.id=="stone" and saved.n==13 and saved.favorite)
assert(C.copy(C.contents(e,{UserId=1}))[1].favorite)
local reverse=C.request(C.contents(e,{UserId=1}),1,1,"deposit",false)
local moved,more=claim(1,reverse)
assert(moved and not more and bag.slots[1].id=="stone" and bag.slots[1].favorite)
assert(not claim(1,reverse))
moved,more=claim(1,{from=1,to=1,deposit=true})
assert(moved and not more and bag.slots[1].id=="thorn_crown")
bag.slots[1]=false
local recovered,again=claim(1)
assert(recovered and not again and bag.slots[1].n==13 and bag.slots[1].favorite)
assert(not claim(1) and not C.depleted(e))
assert(claim(2,{from=1,to=1,deposit=true}) and bag.slots[1].id=="torn_grimoire")
bag.slots[1]=false
assert(claim(2) and bag.slots[1].n==13 and C.depleted(e) and bag.revision==6)
print("Private crypt swaps in both directions, stale clicks, loans and save reload passed")
return true
