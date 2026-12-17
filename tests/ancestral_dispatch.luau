local fs=require("@lune/fs")
local luau=require("@lune/luau")
local function check(path)
 local src=fs.readFile(path)
 local start=assert(string.find(src,' if d.slam then\n',1,true))
 local finish=assert(string.find(src,'\n local factor=',start,true))
 local body=string.sub(src,start,finish-1)
 local test=[=[
 local function dispatch(id)
  local calls={}
  local target={}
  local dir={tag="forward"}
  local player={Character={FindFirstChild=function(_,name) assert(name=="HumanoidRootPart"); return {CFrame={LookVector=dir}} end},GetAttribute=function() return 1 end}
  local cameraDir={tag="camera"}
  local workspace={CurrentCamera={CFrame={LookVector=cameraDir}}}
  local Items={Maul={Cooldown=1.75}}
  local remote={FireServer=function(_,...) table.insert(calls,table.pack(...)) end}
  local lastSwing=-math.huge
  local slots={{id=id}}
  local selected=1
  local d={slam=true,interval=1.75}
  local function attack()
 ]=]..body..[=[

  end
  attack()
  assert(#calls==1 and calls[1][1]=="attack" and calls[1][2]==target)
  if id=="ancestral_fists" then assert(calls[1][3]==dir,"ancestral fists require aim") else assert(calls[1][3]==cameraDir,"private maul retains original camera dispatch") end
 end
 dispatch("ancestral_fists")
 dispatch("abissalite_maul")
 ]=]
 luau.load(test)()
end
if fs.isFile("src/lab/Survival.client.luau") then
 check("src/lab/Survival.client.luau")
 local mobs=fs.readFile("src/lab/Creatures.luau")
 assert(string.find(mobs,'source=m,layer=e.layer',1,true))
 assert(string.find(mobs,'v.layer~=w.layer',1,true))
 assert(not string.find(mobs,'damage=12,layer="deep"',1,true))
else
 check("src/world/Survival.client.luau")
end
print("Ancestral fist dispatch and lab abyss layer regression checks OK")
