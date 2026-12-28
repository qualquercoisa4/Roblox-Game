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
  if id=="ancestral_fists" then assert(calls[1][3]==dir,"ancestral fists require aim") else assert(calls[1].n==2,"maul retains original dispatch") end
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


-- Exercise the server dispatch as well as the trajectory used for a real release.
do
 local rb=require("@lune/roblox")
 local V=rb.Vector3.new
 local items=require("../src/shared/Items")
 local inv=require("../src/shared/Inventory")
 local src=fs.readFile("src/world/Survival.luau")
 local aim=assert(src:match("(local function consumeAmmo.-)local function fireBow"))
 local attack=assert(src:match("(local function attack%(target,aim,ammo%).-) if slot.id==\"climbing_hook\""))
 local player={Character={GetAttribute=function() return 0 end},GetAttribute=function() return "surface" end}
 local ctx={player=player,inventory=inv.new(items),lastAttack=-10}
 local at=V(85,9,0)
 local mob={layer="surface",hp=20,root={Position=at,CanQuery=true,Parent=true}}
 local hr={Position=V(5,1,0)}
 local direction,blocked
 local function noop() end
 local fire=luau.load(aim..attack.."end\nreturn attack",{environment={
  Items=items,Inv=inv,Combat=require("../src/shared/CombatRules"),Vector3=rb.Vector3,
  currentContext=function() return ctx end,contexts={[player]=ctx},root=function() return hr end,
  selected=function() return items.Definitions.tree_launcher,{id="tree_launcher"} end,
  Flail={busy=function() return false end},attackFactor=function() return 1 end,
  Creatures={targets=function() return {enemy=mob} end,aimPoint=function(e) return e.root.Position end},
  workspace={FindFirstChild=noop,Raycast=function() return blocked end},RaycastParams={new=function() return {} end},
  Rewards={launcher=function(p,dir) assert(p==player); direction=dir; return true end},
  message=noop,onDirty=noop,send=noop
 }})()
 local straight=(at-hr.Position-V(0,1.1,0)).Unit
 inv.add(items,ctx.inventory,"wood",2)
 fire(nil,straight)
 assert(direction.Y>straight.Y and inv.amount(ctx.inventory,"wood")==1)
 local cfg=items.TreeLauncher
 local t=80/(direction.X*cfg.Speed)
 assert(math.abs(2.1+direction.Y*cfg.Speed*t-.5*cfg.Gravity*t*t-at.Y)<.001)
 blocked=true; ctx.lastAttack=-10; fire(nil,straight)
 assert((direction-straight).Magnitude<.001 and inv.amount(ctx.inventory,"wood")==0)
 direction=nil; ctx.lastAttack=-10; fire(nil,straight); assert(not direction)
 hr=nil; inv.add(items,ctx.inventory,"wood",1); fire(nil,straight)
 assert(not direction and inv.amount(ctx.inventory,"wood")==1)
 print("Tree launcher server dispatch, gravity, obstruction and ammo passed")
end
