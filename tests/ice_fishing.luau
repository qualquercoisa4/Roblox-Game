local luau=require("@lune/luau")
local fs=require("@lune/fs")
local rb=require("@lune/roblox")
local history=require("../src/shared/GenerationHistory")
local layout={explored={},generationHistory={layers={surface={current=9,epochs={},explored={}}}}}
history.note(layout,"surface",0,0)
assert(history.surface(layout) and not history.surface(layout))
assert(history.versionAt(layout,"surface",0,0)==9)
local source=fs.readFile("src/world/Chunks.luau")
local function sample(seed,cx,depth)
 local water={}
 local tiles={}
 function water.createIce(_,x,z,y,w,h)
  table.insert(tiles,{x=x,z=z,w=w,h=h})
 end
 local pool
 function water.create(_,x,z,y,_,options)
  assert(options.zone=="snow")
  pool={x=x,z=z,SetAttribute=function(self,k,v) self[k]=v end,AddTag=function() end}
  return pool
 end
 local rng={new=function(n)
  return {NextInteger=function(_,a,b) n=n*16807%2147483647; return a+n%(b-a+1) end,
   NextNumber=function() return .3 end}
 end}
 local env={History=history,layout=layout,ancestralSeed=seed,Color3=rb.Color3,Vector3=rb.Vector3,Random=rng,Water=water,
  natural={protect=function() return 1 end,biome=function() return "snow" end},
  Chunk={land=function() return true end},wetLevel=function() return 28 end}
 local make=luau.load(source:sub(source:find("local function waterStrips",1,true),source:find("function Chunk.init",1,true)-1).."return waterStrips",{environment=env})()
 make({},cx,0,function() return 28-depth end)
 local area=0
 for _,tile in ipairs(tiles) do
  area+=tile.w*tile.h
  if pool then assert(math.abs(tile.x-pool.x)>=tile.w/2+4 or math.abs(tile.z-pool.z)>=tile.h/2+4) end
 end
 assert(area==(if pool then 4032 else 4096))
 return pool
end
assert(not sample(11,0,10) and not sample(11,1,2))
local a,b=sample(11,1,10),sample(11,1,10)
assert(a.x==b.x and a.z==b.z and a.IceExit.Magnitude==1)
local rules=require("../src/shared/AchievementRules")
local state=rules.new()
local player={}
local ledger=fs.readFile("src/world/Achievements.luau")
local api={record=function() end}
luau.load(ledger:sub(ledger:find("function A.journal",1,true),ledger:find("function A.outfit",1,true)-1),{environment={send=function() end,A=api,states={[player]=state},Rules=rules,workspace={GetAttribute=function() return false end}}})()
api.catch(player,"fish_snow_1","snow",1)
api.catch(player,"chest","snow")
api.catch(player,"glacial_bow","snow")
state.progress=rules.new(state).progress
local known=api.journal(player)
assert(known.snow_chest and known.glacial_bow and known.fish_snow_1 and not known.fish_snow_2 and not known.cave_chest)
print("Frozen river coverage, exits, reload, old map and journal persistence passed")
