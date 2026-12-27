local fs=require("@lune/fs")
local luau=require("@lune/luau")
local rb=require("@lune/roblox")
local serde=require("@lune/serde")
local Items=require("../src/shared/Items")
local Fishing=require("../src/shared/FishingRules")
local Atelier=require("../src/shared/Atelier")
local Ach=require("../src/shared/AchievementRules")
local Gait=require("../src/shared/CharacterGait")
local counts=table.create(6,0)
local total=0
for id,d in pairs(Items.Definitions) do
 local rank=Items.rank(id)
 assert(Items.Ranks[rank] and d.rarity==rank and Items.info(id).rarity==rank,id)
 assert(rb.Color3.fromHex(Items.RankHex[rank]),id)
 if d.buildSkin then assert(rank==Atelier.items[d.buildSkin].rank,id) end
 if d.cooksTo and d.fish then assert(Items.rank(d.cooksTo)==rank,id) end
 if Fishing.weapons[id] then assert(rank==5) end
 counts[rank]+=1; total+=1
end
for _,n in ipairs(counts) do assert(n>0) end
assert(Items.coloredName("wood","A & B <C>"):find("A &amp; B &lt;C&gt;",1,true))
assert(Items.rank("frost_charm")==Items.rank("excavation_gloves"))
print("Rarities",total,table.concat(counts,", "))

local state=Ach.new({version=12,earned={trade=true,journey=true,retired=true}})
Ach.outfit(state,{head="fisher_helmet",chest="fisher_vest",legs="fisher_boots"})
assert(state.earned.fisher_set)
for i,zone in ipairs(Fishing.order) do
 assert(Ach.fished(state,zone))
 state=Ach.new(state)
 assert(not Ach.fished(state,zone) and state.progress.fish_tour==i)
end
assert(state.earned.fish_tour and state.earned.trade and state.earned.retired)
assert(Ach.add(state,"fish_meal",5) and state.earned.fish_meal)
assert(not Ach.add(state,"fish_meal",1))
print("Seven habitats saved once, old ledger retained")

-- Simulate the player's alternating swings through the same observer used by the client.
local scripts=serde.decode("json",fs.readFile("world.project.json")).tree.StarterPlayer.StarterPlayerScripts
local source=fs.readFile(scripts.SwordEffects["$path"])
local function section(a,b)
 return source:sub(assert(source:find(a,1,true)),assert(source:find(b,1,true))-1)
end
local code=section("local function part(","local goldBurst")..section("local casts=","local function cooking")..
 section("local function observe(","Run.RenderStepped:Connect").."return observe,updateArc"
local player={}
local arcs,emissions={},{}
local env={player=player,arcs=arcs,seen={},Items=Items,Gait=Gait,C=rb.Color3.fromRGB,V=rb.Vector3.new,
 Gui={ReducedMotionEnabled=false},play=function() end,Shards={emit=function(pos,opts) table.insert(emissions,opts) end},
 Instance={new=function() return {} end}}
for _,key in ipairs({"CFrame","Vector3","Enum","ColorSequence","NumberSequence","NumberSequenceKeypoint"}) do env[key]=rb[key] end
local observe,update=luau.load(code,{environment=env})()
local function get(self,key) return self[key] end
local c={GetAttribute=get,FindFirstChild=get,LocalSwordStart=5}
local hr={Parent=c,CFrame=rb.CFrame.new(),Position=rb.Vector3.zero}
local held={Parent=c,GetAttribute=get,FindFirstChild=get,GetPivot=function() return hr.CFrame end}
c.WildsHeldLeft={Parent=c}
player.Character=c
for _,id in ipairs({"piranha_daggers","angler_spear","tide_trident","vine_trident","iron_daggers"}) do
 for _,side in ipairs({-1,1}) do
  local start=c.LocalSwordStart+2
  c.LocalSwordStart=start; c.LocalSwordItem=id; c.LocalSwordSide=side; held.Kind=id
  observe(player,c,hr,held,start+.01,15)
  local e=arcs[1]
  assert(e and e.active,id)
  update(e,e.contact,hr)
  assert(e.edge.Enabled and e.edge.Width1>0 and e.wash.Enabled,id)
  if id=="piranha_daggers" then
   assert(e.dagger and e.edge.CurveSize0>0 and e.held==(if side==-1 then c.WildsHeldLeft else held))
  end
  assert(e.forks[1].beam.Enabled==(id=="tide_trident" or id=="vine_trident" or id=="piranha_daggers"))
  update(e,e.contact+1,hr)
  assert(not e.edge.Enabled and not e.forks[1].beam.Enabled)
 end
end
for i,entry in ipairs({{"glacial_bow","WildsBowAt",Items.Bow.Draw},{"glow_staff","WildsMagicAt",.1},{"fossil_maul","WildsMaulAt",Items.Maul.Windup*.68}}) do
 held.Kind=entry[1]; c[entry[2]]=100+i
 local before=#emissions
 observe(player,c,hr,held,100+i+entry[3]+.04,10)
 assert(#emissions>before,entry[1])
end
print("Fishing weapon effects, both dagger hands, trident forks and pooled cleanup passed")
