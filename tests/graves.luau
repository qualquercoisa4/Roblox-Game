local G=require("../src/world/GraveRules")
local I=require("../src/shared/Inventory")
local C=require("../src/shared/ChestRules")
local A=require("../src/shared/Items")
for rank=1,4 do
 local inv=I.new(A)
 inv.gear.accessory1="broken_hourglass"
 inv.slots[4]={id="wood",n=12,favorite=true}
 inv.slots[5]={id="recipe_book",n=1}
 local stacks=G.death(A,inv,rank)
 assert((stacks==nil)==(rank==1))
 assert((inv.slots[4]~=false)==(rank==1))
 assert((inv.slots[5]~=false)==(rank<3))
 assert((inv.gear.accessory1~=false)==(rank<4))
 if not stacks then continue end
 inv=I.new(A,inv)
 if rank==4 then
  assert(inv.slots[1].temporary and not I.take(A,inv,1))
  assert(not I.move(A,inv,1,4) and not I.consume(inv,"starter_sword",1))
  local chest=C.copy({{id="wood",n=1}})
  assert(not C.transfer(A,inv,chest,{deposit=true,from=1}))
  assert(not C.transfer(A,inv,chest,{from=1,to=1}))
  assert(not G.death(A,inv,4))
  assert(I.add(A,inv,"bone",1)==1)
  local other=G.death(A,inv,4)
  assert(#other==1 and other[1].id=="bone")
 end
 local g={items=stacks}
 assert(G.recover(A,I,inv,g)>0 and #g.items==0)
 assert(G.recover(A,I,inv,g)==0)
 assert(inv.gear.accessory1=="broken_hourglass" and inv.slots[4].favorite)
 assert(I.amount(inv,"wood")==12 and I.amount(inv,"starter_sword")==1)
end
local bag=I.new(A)
for i=1,#bag.slots do bag.slots[i]={id="wood",n=99} end
local grave={items={{id="wood",n=5,slot=1}},left=G.Lifetime}
assert(G.recover(A,I,bag,grave)==0)
bag.slots[1].n=97
assert(G.recover(A,I,bag,grave)==2 and grave.items[1].n==3)
assert(G.recover(A,I,bag,grave)==0)
assert(not G.advance(grave,6599))
assert(G.advance(grave,1)=="ten")
assert(not G.advance(grave,539))
assert(G.advance(grave,1)=="minute")
assert(G.advance(grave,60)=="expired")
local luau=require("@lune/luau")
local fs=require("@lune/fs")
local map=require("../src/shared/MapRules")
local S=luau.load(fs.readFile("src/world/MapSites.luau"),{environment={
 game={ReplicatedStorage={MapRules=map}},require=function(m) return m end
}})()
local events={}
S.init({layout={},sharedMap={surface={},cave={},step=16},cavePlan={}},function(k,v) table.insert(events,{k,v}) end)
local e={kind="chest",variant="rooted",p={17,0,-1},layer="cave"}
S.building("test",e)
S.discover("surface",1,-1)
assert(#events==0)
S.discover("cave",1,-1)
assert(#events==1 and events[1][2].kind=="rooted")
S.building("test",e,true)
S.discover("cave",1,-1)
assert(#events==2 and events[2][2]==false)
print("Death tiers, temporary gear, recovery, expiry and discovery passed")

-- The old slot was taken while the player was returning to the grave.
local full=I.new(A)
full.slots[4]={id="wood",n=98}
local favorites={items={{slot=1,id="wood",n=3,favorite=true}}}
assert(G.recover(A,I,full,favorites)==3)
assert(full.slots[4].n==99 and full.slots[4].favorite)
assert(full.slots[5].n==2 and full.slots[5].favorite)
assert(not I.take(A,full,5) and I.new(A,full).slots[5].favorite)
return true
