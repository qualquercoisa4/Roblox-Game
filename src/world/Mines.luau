local Layout=require(script.Parent.MineLayout)
local History=require(script.Parent.GenerationHistory)
local Combat=require(game.ReplicatedStorage:WaitForChild("CombatRules"))
local Players=game:GetService("Players")
local M={}
local rows={}
local V,C=Vector3.new,CFrame.new
local wood=Color3.fromRGB(107,68,43)
local oak=Color3.fromRGB(155,104,63)
local iron=Color3.fromRGB(76,78,82)
local rim=Color3.fromRGB(169,156,128)
local function part(parent,name,size,cf,color,solid,material)
 local p=Instance.new("Part")
 p.Name=name; p.Anchored=true; p.Size=size; p.CFrame=cf
 p.Material=material or Enum.Material.Wood; p.Color=color
 p.CanCollide=solid==true; p.CanQuery=p.CanCollide; p.CanTouch=false; p.CastShadow=false
 p.Parent=parent
 return p
end
local function segment(parent,name,a,b,width,height,color,solid,material)
 return part(parent,name,V(width,height,(b-a).Magnitude+.05),CFrame.lookAt((a+b)/2,b),color,solid,material)
end
local function treasure(r,j,caves,buildings,seed)
 local x,z=(r.x+j)*64+32,r.z*64+39
 local id="mine:"..r.x..":"..r.z..":"..j
 local rng=Random.new(seed+x*179+z*31)
 local slots=table.create(27,false)
 slots[1]={id="iron_ore",n=rng:NextInteger(3,8)}
 slots[2]={id="coal",n=rng:NextInteger(3,7)}
 if rng:NextNumber()<.46 or j==0 then slots[3]={id="old_lantern",n=1} end
 local rare=if caves.sandstone(x,z) then "sand_bag" elseif caves.frozen(x,z) then "ice_skates" elseif caves.tropical(x,z) then "frog_amulet" else nil
 if rare and rng:NextNumber()<.6 then slots[4]={id=rare,n=1} end
 buildings.addGenerated(id..":chest",{kind="chest",layer="cave",mount="floor",angle=0,ruin=id,mine=true,p={x,Layout.y(r,x),z},slots=slots})
end
function M.init(record,caves,deep)
 local buildings=require(script.Parent.Buildings)
 local chunks=require(script.Parent.Chunks)
 local routes,fresh=Layout.plan(record,function(x,z)
  local k=x..":"..z
  return History.versionAt(record.layout,"cave",x,z)>=9 and not record.cavePlan.sites[k] and not deep.site(x,z)
 end,chunks.biome)
 rows={}
 for _,r in ipairs(routes) do
  rows[r.z]=r
  if fresh then
   for j=0,r.n-1 do if Layout.station(r,j) then treasure(r,j,caves,buildings,record.seed) end end
  end
 end
 return fresh
end
local function route(x,z)
 local r=rows[math.floor(z/64)]
 if r and x>=r.x*64 and x<(r.x+r.n)*64 then return r end
end
function M.carve(x,z,f,h,cold,wet,depth,strata,lush)
 local r=route(x,z)
 if not r then return f,h,cold,wet,depth,strata,lush end
 local y=Layout.y(r,x)
 local edge=math.max(math.abs(z-r.z*64-32)-13,r.x*64+8-x,x-(r.x+r.n)*64+8)
 local w=math.clamp(1-edge/8,0,1)
 if w<=0 then return f,h,cold,wet,depth,strata,lush end
 -- Only remove rock. Never close a passage underneath a bridge.
 local floor=f+math.min(0,y-2-f)*w
 local roof=f+h+math.max(0,y+16-f-h)*w
 return floor,roof-floor,cold,wet,depth,strata,lush
end
function M.onMap(x,z,step)
 local r=route(x,z)
 return r and math.floor((r.z*64+32)/step)==math.floor(z/step)
end
function M.reserved(x,z)
 local r=route(x,z)
 return r and math.abs(z-r.z*64-32)<16
end

local function eligible(p,at)
 local c=p.Character
 local h=c and c:FindFirstChildOfClass("Humanoid")
 local root=c and c:FindFirstChild("HumanoidRootPart")
 if h and h.Health>0 and not h.Sit and root and (root.Position-at).Magnitude<=12 and p:GetAttribute("WildsLayer")=="cave" and p:GetAttribute("WildsSpawnReady") and not p:GetAttribute("WildsTransition") then return h end
end
local function prompt(parent,action)
 local q=Instance.new("ProximityPrompt")
 q.ActionText=action; q.ObjectText="Carrinho"; q.MaxActivationDistance=10; q.RequiresLineOfSight=false
 q.Parent=parent
 return q
end
local function impact(cart,driver,dir,seen,mobs)
 local at=cart:GetPivot().Position
 local function hit(key,pos)
  if seen[key] or (pos-at).Magnitude>5 then return false end
  seen[key]=true
  return true
 end
 for m,e in pairs(mobs.targets()) do
  if e.layer=="cave" and e.hp>0 and hit(m,e.root.Position) then mobs.hit(m,24,at-dir*5,driver,"minecart") end
 end
 if workspace:GetAttribute("WorldMode")~="PvP" then return end
 for _,p in ipairs(Players:GetPlayers()) do
  local h=eligible(p,at)
  if p~=driver and h and h.RootPart and p:GetAttribute("WildsGameMode")~="free" and hit(p,h.RootPart.Position) then
   Combat.damageImpact(h,22,at,36,16,dir)
  end
 end
end
local function seat(cart,z)
 local s=Instance.new("Seat")
 s.Size=V(3,.4,2.6); s.CFrame=C(0,1,z); s.Transparency=1; s.Anchored=true
 s.CanCollide=false; s.CanTouch=false; s.CanQuery=false; s.Parent=cart
 s:GetPropertyChangedSignal("Occupant"):Connect(function()
  local h=s.Occupant
  local p=h and h.Parent and Players:GetPlayerFromCharacter(h.Parent)
  if p then require(script.Parent.Achievements).record(p,"cart") end
 end)
 return s
end
local function makeCart(parked)
 local cart=Instance.new("Model"); cart.Name="Minecart"
 cart.PrimaryPart=part(cart,"Axle",V(4,.5,7),C(),iron,false,Enum.Material.Metal)
 for _,side in ipairs({-1,1}) do
  part(cart,"Side",V(.3,1.8,7),C(2*side,1,0)*CFrame.Angles(0,0,-side*.12),oak)
  part(cart,"Lip",V(.45,.25,7.3),C(2.12*side,2,0),rim,false,Enum.Material.Metal)
  part(cart,"End",V(4,1.8,.3),C(0,1,3.4*side),wood)
  for _,z in ipairs({-2.4,2.4}) do
   local wheel=part(cart,"Wheel",V(.5,1.5,1.5),C(side*1.65,-.4,z),iron,false,Enum.Material.Metal)
   wheel.Shape=Enum.PartType.Cylinder
   part(cart,"Hub",V(.22,.55,.55),C(side*1.95,-.4,z),rim).Shape=Enum.PartType.Cylinder
  end
 end
 if parked then return cart end
 return cart,seat(cart,-1.6),seat(cart,1.6)
end
local function station(parent,r,j,sign,caves)
 local x0=(r.x+j)*64+32+sign*9
 local z=r.z*64+32
 local post=part(parent,"Call",V(1,4,1),C(x0,Layout.y(r,x0)+2,z-5),wood)
 part(parent,"Beacon",V(1.2,.65,1.2),post.CFrame*C(0,2,0),Color3.fromRGB(255,184,75),false,Enum.Material.Neon)
 local parked=makeCart(true)
 parked:PivotTo(CFrame.lookAt(V(x0,Layout.y(r,x0)+1.15,z-7.5),V(x0+sign,Layout.y(r,x0)+1.15,z-7.5)))
 parked.Parent=parent
 local q=prompt(post,if sign==1 then "Viajar →" else "Viajar ←")
 q.Triggered:Connect(function(p)
  local h=eligible(p,post.Position)
  if not h or not q.Enabled then return end
  q.Enabled=false; parked.Parent=nil
  local cart,front,back=makeCart()
  local ok,err=pcall(function()
   local x,speed=x0,0
   local finish=(if sign==1 then r.x+r.n-1 else r.x)*64+32
   local function point(t) return V(t,Layout.y(r,t)+1.75,z) end
   local function pose() cart:PivotTo(CFrame.lookAt(point(x),point(x+sign))) end
   pose(); cart.Parent=workspace; front:Sit(h)
   local join=prompt(back,"Pegar carona")
   join.Triggered:Connect(function(friend)
    local guest=eligible(friend,back.Position)
    if guest and not back.Occupant and join.Enabled then back:Sit(guest) end
   end)
   task.wait(4); join.Enabled=false
   local seen={}
   local mobs=require(script.Parent.Creatures)
   local heartbeat=game:GetService("RunService").Heartbeat
   while front.Occupant or back.Occupant do
    local dt=math.min(.05,heartbeat:Wait())
    local rider=front.Occupant or back.Occupant
    if not rider or not rider.Parent then break end
    local driver=Players:GetPlayerFromCharacter(rider.Parent)
    if not driver or driver:GetAttribute("WildsLayer")~="cave" or driver:GetAttribute("WildsTransition") then break end
    speed=math.min(68,speed+dt*28,math.sqrt(70*math.abs(finish-x)))
    local nextX=x+sign*math.min(speed*dt,math.abs(finish-x))
    if not caves.has(math.floor(nextX/64),r.z) then speed=0; continue end
    x=nextX; pose()
    if speed>40 then impact(cart,driver,V(sign,0,0),seen,mobs) end
    if x==finish then break end
   end
  end)
  for _,s in ipairs({front,back}) do if s.Occupant then s.Occupant.Sit=false end end
  cart:Destroy()
  if q.Parent then parked.Parent=parent; q.Enabled=true else parked:Destroy() end
  if not ok then warn("Minecart",err) end
 end)
end
function M.generate(cx,cz,parent,caves)
 local x,z=cx*64,cz*64+32
 local r=route(x,z); if not r then return end
 local j=cx-r.x
 local a,b=V(x,Layout.y(r,x),z),V(x+64,Layout.y(r,x+64),z)
 local stop=Layout.station(r,j)
 segment(parent,"Bridge",a-V(0,.55,0),b-V(0,.55,0),if stop then 20 else 9,1.1,oak,true,Enum.Material.WoodPlanks)
 for _,side in ipairs({-1,1}) do
  local d=V(0,.35,side*1.65)
  segment(parent,"Rail",a+d,b+d,.33,.38,rim,false,Enum.Material.Metal)
  local beam=V(0,-1.2,side*3.5)
  segment(parent,"Stringer",a+beam,b+beam,.85,1,wood)
 end
 for t=2,62,4 do part(parent,"Tie",V(1,.24,5),C(a:Lerp(b,t/64)),wood) end
 for _,t in ipairs({12,52}) do
  local center=a:Lerp(b,t/64)
  local f,h=caves.height(center.X,z)
  local top=math.max(13,f+h-center.Y+1)
  for _,s in ipairs({-1,1}) do
   local foot=math.min(f-center.Y,-1)
   part(parent,"Prop",V(1.3,top-foot,1.3),C(center+V(0,(top+foot)/2,s*7)),wood)
   segment(parent,"Brace",center+V(0,top-5,s*7),center+V(0,top-1,s*3),1,1,oak)
  end
  part(parent,"Lintel",V(2,1.4,17),C(center+V(0,top-1,0)),oak)
 end
 if stop then
  -- A climbing route from the original cave floor to elevated platforms.
  local foot=caves.height(x+32,z-11)
  local height=math.ceil((a.Y-foot+3)/2)*2
  if height>=6 then
   local ladder=Instance.new("TrussPart")
   ladder.Name="MineLadder"; ladder.Size=V(2,height,2); ladder.Anchored=true
   ladder.Color=wood; ladder.Material=Enum.Material.Wood
   ladder.CFrame=C(x+32,foot+height/2,z-11); ladder.Parent=parent
  end
  if j>0 then station(parent,r,j,-1,caves) end
  if j<r.n-1 then station(parent,r,j,1,caves) end
 end
end
return M
