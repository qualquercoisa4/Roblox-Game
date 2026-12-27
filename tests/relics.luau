-- Server controller with a simulated clock, client inputs and avatar physics.
local rb=require("@lune/roblox")
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local V=rb.Vector3.new
local now=1000
local function signal()
 return {Connect=function(self,fn) self.fire=fn end}
end
local rs={Items=require("../src/shared/Items"),CombatRules={},Heartbeat=signal(),IsServer=function() return false end}
local event={OnServerEvent=signal(),FireAllClients=function() end}
local root={Position=V(),AssemblyLinearVelocity=V(0,-30,0)}
local h={Health=5,FloorMaterial=rb.Enum.Material.Air,MoveDirection=V(),GetState=function() return rb.Enum.HumanoidStateType.Freefall end}
local char={FindFirstChild=function() return root end,FindFirstChildOfClass=function(_,k) return if k=="Humanoid" then h else nil end,GetPivot=function() return rb.CFrame.new() end,IsA=function() return true end}
h.Parent=char
local p={Character=char,GetAttribute=function(self,k) return self[k] end,SetAttribute=function(self,k,v) self[k]=v end}
local world={GetServerTimeNow=function() return now end,Raycast=function(self) return self.blocked end}
local saves=0
local env={script={Parent={Achievements={record=function(_,id) assert(id=="last_grain"); saves+=1 end}}},game={ReplicatedStorage=rs,Players={GetPlayerFromCharacter=function() return p end},GetService=function() return rs end},
 workspace=world,require=function(x) return x end,Instance={new=function() return event end},RaycastParams={new=function() return {} end},
 os={clock=function() return now end},Enum=rb.Enum,Vector3=rb.Vector3,task={spawn=function(fn) fn() end}}
local R=luau.load(fs.readFile("src/world/Relics.luau"),{environment=env})()
local gear={accessory1="broken_hourglass",accessory2="symbiotic_seed",accessory3="return_ring",accessory4="ghost_feather"}
local function session(saved)
 return {player=p,deadlines=table.clone(saved),inventory={gear=gear}}
end
local contexts={[p]=session({})}
local returned=0
R.home=function() returned+=1; return true end
R.init(contexts,function() return true end,function() end)
local hit=rs.CombatRules.intercept
local fire,tick=event.OnServerEvent.fire,rs.Heartbeat.fire
local foe={feet=V()}
assert(hit(h,8,foe)==0 and h.Health==1 and foe.rootedUntil==1002)
gear.accessory1=false
now+=.9
assert(hit(h,1)==0)
gear.accessory1="broken_hourglass"
contexts[p]=session(contexts[p].deadlines)
now=1002
assert(hit(h,1,{feet=V()})==1 and contexts[p].deadlines.symbiotic_seed==1012)
now=1013
local boss={kind="mummy"}
hit(h,1,boss)
assert(not boss.rootedUntil)
hit(h,1,foe)
assert(foe.rootedUntil==1015)
p.BossCombat=now+2;fire(p,"return");tick(.1);assert(not p.ReturnAt)
now+=3;fire(p,"return");tick(.1);assert(p.ReturnAt==now+5)
root.Position=V(2,0,0);tick(.1);assert(not p.ReturnAt)
fire(p,"return");hit(h,1);tick(.1);assert(not p.ReturnAt)
fire(p,"return");now+=4.99;tick(.1);assert(returned==0)
now+=.02;tick(.1);assert(returned==1)
contexts[p]=session(contexts[p].deadlines)
fire(p,"return");tick(.1);assert(not p.ReturnAt)
now+=180;fire(p,"return");tick(.1);assert(p.ReturnAt)
now=1300;assert(hit(h,1)==0)
fire(p,"jump",true);tick(1);assert(p.Gliding and root.AssemblyLinearVelocity.Y==-7)
tick(3);tick(.1);assert(not p.Gliding)
local magnet={pos=V(),range=36,char=char}
assert(R.reaches(magnet,V(36,0,0)) and not R.reaches(magnet,V(37,0,0)))
world.blocked=true;assert(not R.reaches(magnet,V(4,0,0)))
assert(saves==2)
-- Check the actual inventory geometry in a Roblox instance tree.
rs.WaitForChild=function(self,k) return self[k] end
rs.FindFirstChild=function() return nil end
rs.FishingArt={make=function() end}
rs.BuildModels={isPiece=function() return false end,isHammer=function() return false end}
env.Instance=rb.Instance;env.CFrame=rb.CFrame;env.Color3=rb.Color3
local models=luau.load(fs.readFile("src/shared/ItemModels.luau"),{environment=env})()
for id,d in pairs(rs.Items.Definitions) do
 if d.relic then
  local m=models.make(id,true)
  assert(m.PrimaryPart and #m:GetChildren()>=6)
  for _,v in ipairs(m:GetChildren()) do assert(not v.CanCollide and not v.CanQuery) end
 end
end
print("Relics, saved deadlines, controls, models and line of sight passed")
