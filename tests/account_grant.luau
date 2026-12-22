local G=require("../src/shared/GemRules")
local A=require("../src/shared/Atelier")
local user="TheLegendFoxy157"
assert(G.eligibleGrant(user,10787517308,0))
for _,place in ipairs({106517157314333,130653778869946}) do
 assert(G.eligibleGrant(user:lower(),1,place))
 assert(not G.eligibleGrant(user.."1",1,place))
end
assert(not G.eligibleGrant(user,1,1))
local d=G.profile({gems=19,cosmetics={atelier2_1_1=4},foxyCredit68=true})
assert(G.applyGrant(d)==50000 and d.gems==50019)
local count=0
for id in pairs(d.cosmetics) do
 assert(A.items[id] and not A.items[id].legacy)
 count+=1
end
assert(count==90 and d.cosmetics.atelier2_1_1==4)
d.gems-=200
assert(G.applyGrant(G.profile(d))==0 and d.gems==49819)
local old=G.profile({foxyGrant20261221=true,gems=8})
assert(G.applyGrant(old)==0 and old.gems==8 and not next(old.cosmetics))
print("Account eligibility, catalog and receipt replay passed")
