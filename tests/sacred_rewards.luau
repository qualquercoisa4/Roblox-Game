local Items=require("../src/shared/Items")
local R=require("../src/shared/SacredRewards")
local Inv=require("../src/shared/Inventory")
local contributors={["10"]=80,["20"]=25,["30"]=1,["40"]=0}
local personal=R.personal(Items,contributors,{["10"]={warrior=80},["20"]={mage=25},["30"]={summoner=1}},{warrior=80})
assert(personal["10"]=="ancestral_sword" and personal["20"]=="rooter" and personal["30"]=="autoseeder" and not personal["40"])
local rec={rewards=personal,weapon="ancestral_sword",rewardRevision=R.Revision}
local rows=R.plan(Items,rec,true)
assert(#rows==10 and #R.plan(Items,rec,false)==10)
local seen={}
for _,r in ipairs(rows) do
 assert(not seen[r.key]); seen[r.key]=true
 if r.item~="ancestral_wood" then assert(r.owner and personal[tostring(r.owner)]) end
end
for uid in pairs(personal) do assert(seen["heart_"..uid] and seen["fruit_"..uid] and seen["weapon_"..uid]) end
rec.fruitClaims={["20"]=true}
assert(#R.plan(Items,rec,true)==9)
for _,r in ipairs(R.plan(Items,rec,true)) do assert(r.key~="fruit_20") end
local drop={rewardOwner=20}
assert(not Inv.rewardEligible(drop,10) and Inv.rewardEligible(drop,20))
assert(not Inv.discardEligible(drop,10,30,true) and Inv.discardEligible(drop,20,0,true))
local legacy={felled=true,fruitTaken=true,weapon="bad",p={0,0,0}}
assert(R.migrate(Items,legacy) and legacy.restorePending and legacy.weapon=="ancestral_sword")
assert(not R.restore(legacy,false,10,{0,0,0}))
assert(R.restore(legacy,true,10,{0,0,0}) and not legacy.felled and legacy.fruitTaken)
assert(not R.migrate(Items,legacy) and not R.restore(legacy,true,20))
legacy.felled=true
assert(not R.migrate(Items,legacy) and not legacy.restorePending)
assert(#R.plan(Items,legacy,false)==3)
assert(R.siteFree({0,0,0},{},{},{}) and not R.siteFree({0,0,0},{a={p={1,0,1}}},{},{}))
assert(not R.siteFree({0,0,0},{},{},{a={tree={pos={2,0,2}}}}))
assert(R.siteFree({0,0,0},{a={p={1,-220,1}}},{},{}))
local oldActive=R.personal(Items,{["50"]=1},nil,{tank=20})
assert(oldActive["50"]=="ancestral_fists")
print("Sacred rewards: individual class loot, ownership, legacy migration, footprint safety, idempotence OK")
