-- Deadlines belong to the player in this world, independent of gear slots.
local RS=game.ReplicatedStorage
local Items=require(RS.Items)
local Combat=require(RS.CombatRules)
local Achievements=require(script.Parent.Achievements)
local R={}
local event=Instance.new("RemoteEvent")
event.Name="RelicEvent"
event.Parent=RS
local function worn(c,id)
 for i=1,4 do if c.inventory.gear["accessory"..i]==id then return true end end
 return false
end
R.worn=worn
local function ready(c,id)
 return worn(c,id) and (c.deadlines[id] or 0)<=workspace:GetServerTimeNow()
end
local function boss(p)
 return (p:GetAttribute("BossCombat") or 0)>workspace:GetServerTimeNow()
end
function R.bonus(c,at)
 if worn(c,"scavenger_bag") and math.random(4)==1 then
  event:FireAllClients("scavenger_bag",at)
  return 1
 end
 return 0
end
function R.obtain(p,id)
 if Items.Definitions[id] and Items.Definitions[id].relic then Achievements.record(p,"find_"..id) end
end
function R.reaches(c,origin)
 local delta=origin-c.pos
 if c.range==12 then return delta.Magnitude<=12 end
 if delta.Magnitude>36 then return false end
 local q=RaycastParams.new()
 q.RespectCanCollide=true
 q.IgnoreWater=true
 q.FilterDescendantsInstances={c.char}
 return not workspace:Raycast(c.pos,delta+Vector3.yAxis*.25,q)
end
function R.fx(kind,at) event:FireAllClients(kind,at) end
function R.init(contexts,allowed,dirty)
 local function use(c,id,seconds,at)
  c.deadlines[id]=workspace:GetServerTimeNow()+seconds
  c.player:SetAttribute(id.."Ready",c.deadlines[id])
  dirty()
  R.fx(id,at)
 end
 Combat.intercept=function(h,n,enemy)
  if not h.Parent:IsA("Model") then return n end
  local p=game.Players:GetPlayerFromCharacter(h.Parent)
  local c=p and contexts[p]
  if not c or n<=0 or h.Health<=0 or h.Parent:FindFirstChildOfClass("ForceField") then return n end
  if (c.shield or 0)>os.clock() then return 0 end
  c.channel=nil
  if enemy and enemy.kind~="mummy" and enemy.kind~="forest_king" and ready(c,"symbiotic_seed") then
   enemy.rootedUntil=math.max(enemy.rootedUntil or 0,os.clock()+2)
   use(c,"symbiotic_seed",12,enemy.feet or enemy.pos or enemy.root.Position)
  end
  if n>=h.Health and ready(c,"broken_hourglass") then
   c.shield=os.clock()+1
   h.Health=1
   use(c,"broken_hourglass",300,h.Parent:GetPivot().Position)
   Achievements.record(p,"last_grain")
   return 0
  end
  return n
 end
 event.OnServerEvent:Connect(function(p,key,value)
  local c=contexts[p]
  if not c or not allowed(p) then return end
  if key=="jump" then c.jump=value==true; return end
  if key~="return" or c.channel or c.returning or boss(p) or not ready(c,"return_ring") then return end
  local hr=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  if hr and not hr.Anchored then c.channel={root=hr,at=hr.Position,finish=workspace:GetServerTimeNow()+5} end
 end)
 game:GetService("RunService").Heartbeat:Connect(function(dt)
  for p,c in pairs(contexts) do
   local char=p.Character
   local hr=char and char:FindFirstChild("HumanoidRootPart")
   local h=char and char:FindFirstChildOfClass("Humanoid")
   if not hr or not h or h.Health<=0 or not allowed(p) or hr.Anchored then
    c.channel=nil; c.jump=false
    p:SetAttribute("ReturnAt",nil); p:SetAttribute("Gliding",false)
    continue
   end
   local ring=worn(c,"return_ring")
   p:SetAttribute("ReturnRing",ring)
   local a=c.channel
   if a then
    if not ring or a.root~=hr or boss(p) or (hr.Position-a.at).Magnitude>.18 or h.MoveDirection.Magnitude>.01 then
     c.channel=nil
    elseif workspace:GetServerTimeNow()>=a.finish then
     c.channel=nil; c.returning=true
     task.spawn(function()
      local ok,result=pcall(R.home,p)
      if ok and result then use(c,"return_ring",180,hr.Position) end
      c.returning=nil
     end)
    end
   end
   p:SetAttribute("ReturnAt",c.channel and a.finish)
   if h.FloorMaterial~=Enum.Material.Air and h:GetState()~=Enum.HumanoidStateType.Freefall then c.flight=0 end
   local v=hr.AssemblyLinearVelocity
   local glide=c.jump==true and worn(c,"ghost_feather") and (c.flight or 0)<4 and v.Y<0 and h:GetState()==Enum.HumanoidStateType.Freefall
   if glide then
    c.flight=(c.flight or 0)+dt
    if v.Y< -7 then hr.AssemblyLinearVelocity=Vector3.new(v.X,-7,v.Z) end
   end
   p:SetAttribute("Gliding",glide)
  end
 end)
end
return R
