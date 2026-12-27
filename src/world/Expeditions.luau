-- Additive sites, stored alongside the cave network. No terrain rewrites.
local History=require(script.Parent.GenerationHistory)
local Layout=require(script.Parent.WorldLayout)
local Mines=require(script.Parent.Mines)
local Players=game:GetService("Players")
local E={}
local V=Vector3.new
local sites,loaded={},{}
local Caves,plan
local retry,views={},{}
local reward,dirty
local function key(x,z) return x..":"..z end

local function template()
 local description=Instance.new("HumanoidDescription")
 local attempt=0
 while true do
  attempt+=1
  local ok,rig=pcall(function()
   return Players:CreateHumanoidModelFromDescriptionAsync(description,Enum.HumanoidRigType.R15)
  end)
  if ok then
   rig.Name="MerchantR15"
   for _,v in ipairs(rig:GetDescendants()) do
    if v:IsA("BodyColors") or v:IsA("LuaSourceContainer") or v:IsA("Decal") or v:IsA("Animator") then v:Destroy()
    elseif v:IsA("BasePart") then
     v.CanCollide=false; v.CanTouch=false; v.CanQuery=false; v.Massless=true
    end
   end
   rig.HumanoidRootPart.Anchored=true
   rig.Humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
   rig.Humanoid.EvaluateStateMachine=false
   rig.Parent=game.ReplicatedStorage
   return
  end
  warn("Merchant R15",rig); task.wait(math.min(60,attempt*2))
 end
end

local function cache(s,rng)
 local slots=table.create(27,false)
 local gear={"excavation_gloves","trail_boots","old_cloak","bronze_bracelet"}
 slots[1]={id=gear[rng:NextInteger(1,#gear)],n=1}
 for i,id in ipairs({"torch","iron_ore","coal","patches","manekita"}) do
  slots[i+1]={id=id,n=rng:NextInteger(1,if i>=4 then 3 else 7)}
 end
 require(script.Parent.Buildings).addGenerated(s.id..":chest",{kind="chest",layer="cave",mount="floor",angle=math.pi,
  p={s.x,s.y+.25,s.z-3.5},camp=s.id,ruin=s.id,mine=true,slots=slots})
end

function E.init(record,caves,deep,onDirty,drop)
 dirty=onDirty; reward=drop
 task.spawn(template)
 Caves=caves; plan=record.cavePlan
 local upgrade=not plan.merchantRescues
 plan.merchantRescues=plan.merchantRescues or {}
 -- Keep retired sites as decoration masks for old chunks, never spawn them again.
 if plan.expeditions then sites=plan.expeditions; return upgrade end
 History.refresh(record)
 local l=record.layout
 local b=l.bounds
 local rng=Random.new(record.seed+19687)
 local target=math.max(4,math.floor(record.width/1024))
 local camps=0
 for attempt=1,2400 do
  if camps>=target then break end
  if attempt%100==0 then task.wait() end
  local cx,cz=rng:NextInteger(b.minX+1,b.maxX-1),rng:NextInteger(b.minZ+1,b.maxZ-1)
  local k=key(cx,cz)
  local x,z=cx*64+32,cz*64+32
  if sites[k] or plan.sites[k] or Mines.reserved(x,z) or Layout.seen(l.generationHistory.layers.cave,cx,cz) then continue end
  if deep.site(cx,cz) then continue end
  local low,high=math.huge,-math.huge
  local good=true
  local d=12
  for _,dx in ipairs({-d,0,d}) do
   for _,dz in ipairs({-math.min(7,d),0,math.min(7,d)}) do
    local y,h,_,water=caves.height(x+dx,z+dz)
    if h<13 or water then good=false; break end
    low=math.min(low,y); high=math.max(high,y)
   end
   if not good then break end
  end
  if not good or high-low>2.7 then continue end
  local s={id="expedition:"..k,cx=cx,cz=cz,x=x,y=high,z=z,variant=rng:NextInteger(1,3),mining=true}
  sites[k]=s; History.note(l,"cave",cx,cz,0)
  camps+=1; cache(s,rng)
 end
 plan.expeditions=sites
 return true
end

function E.reserved(x,z)
 local s=sites[key(math.floor(x/64),math.floor(z/64))]
 return s and math.abs(x-s.x)<(if s.ice then 8 else 17) and math.abs(z-s.z)<12
end

local function melt(ice,s)
 local heat=s.heat or 0
 local height=math.max(.16,7.6*(1-heat*heat))
 ice.Size=V(8-heat*1.6,height,5.8-heat)
 ice.CFrame=s.origin*CFrame.new(0,height/2,0)
 ice.Transparency=.42+.5*heat
 ice:SetAttribute("Heat",heat)
end
-- The marker is shared. Picking it records a personal, persistent site key.
local function hangingFruit(parent,at,ceiling,id)
 -- Replicate only the collection anchor. Foliage and fruit are local to each
 -- player, since every member can harvest the same site independently.
 local m=Instance.new("Model")
 m.Name="PrimordialFruit"; m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
 local anchor=Instance.new("Part")
 anchor.Size=V(.4,.4,.4); anchor.Anchored=true; anchor.Transparency=1
 anchor.CanCollide=false; anchor.CanTouch=false; anchor.CanQuery=false
 anchor.Position=at; anchor.Parent=m; m.PrimaryPart=anchor
 local q=Instance.new("ProximityPrompt")
 q.ActionText="Colher"; q.ObjectText="Fruta Primordial"
 q.KeyboardKeyCode=Enum.KeyCode.F; q.MaxActivationDistance=10; q.RequiresLineOfSight=false; q.Parent=anchor
 q.Triggered:Connect(function(p)
  local hr=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  if not m.Parent or not hr or p:GetAttribute("WildsLayer")~="cave" or (hr.Position-at).Magnitude>12 then return end
  local ray=RaycastParams.new(); ray.FilterDescendantsInstances={p.Character,m}; ray.RespectCanCollide=true
  if workspace:Raycast(hr.Position,at-hr.Position,ray) then return end
  require(script.Parent.Survival).pickFruit(p,id)
 end)
 m:SetAttribute("Site",id); m:SetAttribute("Ceiling",ceiling)
 m:AddTag("PrimordialFruit"); m.Parent=parent
 require(script.Parent.MapSites).fruit(id,at)
end
local function fruitLocation(x,z)
 local f,h,_,water=Caves.height(x,z)
 if h<6 or water or Mines.reserved(x,z) then return end
 local ray=RaycastParams.new()
 ray.FilterType=Enum.RaycastFilterType.Include; ray.FilterDescendantsInstances={workspace.Terrain}; ray.IgnoreWater=true
 local mid=V(x,f+math.min(3,h/2),z)
 local floor=workspace:Raycast(mid,V(0,-9,0),ray)
 local roof=workspace:Raycast(mid,V(0,h+6,0),ray)
 local low=if floor then floor.Position.Y else f
 local high=if roof then roof.Position.Y+.18 else f+h
 if high-low<5.5 then return end
 local at=V(x,low+math.min(4.6,high-low-2.25),z)
 return at,high
end
function E.generate(cx,cz,parent)
 local k=key(cx,cz)
 local s=sites[k]
 local start=plan.starter and plan.starter.cx==cx and plan.starter.cz==cz
 if start or (not s and not plan.sites[k] and require(script.Parent.CaveLayout).hash(workspace:GetAttribute("WorldSeed"),cx+819,cz+217)%19==0) then
  local x,y,z=Caves.safeCenter(cx,cz)
  -- This runs on every stream-in, including already explored starter caves.
  -- Keep the original cave ID to preserve each player's collection record.
  local offsets=if start then {V(-5,0,6),V(5,0,6),V(-4,0,3),V(4,0,3),V(0,0,8),V(0,0,0)}
   else {V(-5,0,4),V(5,0,3),V(0,0,6),V(0,0,0)}
  for _,d in ipairs(offsets) do
   local at,ceiling=fruitLocation(x+d.X,z+d.Z)
   if at then
    hangingFruit(parent,at,ceiling,"C"..(cx+512).."_"..(cz+512))
    break
   end
  end
 end
 if not s or s.ice then return end
 local m=require(script.Parent.Camps).mining(s)
 parent.Destroying:Once(function() m:Destroy() end)
end

-- Camera data only vetoes visible spawn points. Terrain, distance, rewards
-- and the encounter clock are all evaluated on the server.
local camera=Instance.new("RemoteEvent")
camera.Name="MerchantView"; camera.Parent=game.ReplicatedStorage
camera.OnServerEvent:Connect(function(p,cf,angle)
 local now=os.clock()
 if not p:GetAttribute("FrozenCave") or (views[p] and now-views[p].at<.15) then return end
 local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 if root and typeof(cf)=="CFrame" and (cf.Position-root.Position).Magnitude<100 and type(angle)=="number" and angle>0 and angle<180 then
  views[p]={at=now,cf=cf,cone=math.rad(angle*.5)}
 end
end)
Players.PlayerRemoving:Connect(function(p) views[p]=nil; retry[p]=nil end)

local function visible(pos,now)
 for _,v in pairs(views) do
  if now-v.at<1.25 then
   local d=pos-v.cf.Position
   if d.Magnitude<140 and (d.Magnitude<6 or d.Unit:Dot(v.cf.LookVector)>math.cos(v.cone+math.asin(6/d.Magnitude))) then return true end
  end
 end
 return false
end
local function spawnNear(player,root,now)
 local v=views[player]
 if not v or now-v.at>1 or not game.ReplicatedStorage:FindFirstChild("MerchantR15") then return end
 local from=root.Position
 local ray=RaycastParams.new(); ray.FilterType=Enum.RaycastFilterType.Exclude
 ray.FilterDescendantsInstances={player.Character}; ray.RespectCanCollide=true
 local box=OverlapParams.new(); box.RespectCanCollide=true
 local offset=math.random()*math.pi*2
 for i=1,18 do
  local a=offset+i*2.4
  local pos=from+V(math.sin(a),0,math.cos(a))*math.random(19,42)
  local cx,cz=math.floor(pos.X/64),math.floor(pos.Z/64)
  if visible(pos,now) or not Caves.has(cx,cz) or not Caves.frozen(pos.X,pos.Z) or Mines.reserved(pos.X,pos.Z) or E.reserved(pos.X,pos.Z) then continue end
  local hit=workspace:Raycast(pos+V(0,5,0),V(0,-17,0),ray)
  if not hit or hit.Normal.Y<.79 or (hit.Instance~=workspace.Terrain and not hit.Instance:GetAttribute("WildsIce")) then continue end
  local foot=hit.Position
  local center=foot+V(0,3.8,0)
  if visible(center,now) or workspace:Raycast(from,center-from,ray) then continue end
  local cf=CFrame.lookAt(foot,V(from.X,foot.Y,from.Z))
  if #workspace:GetPartBoundsInBox(cf*CFrame.new(0,4,0),V(8,7.5,6),box)>0 then continue end
  local good=true
  for _,corner in ipairs({V(0,0,0),V(3,0,2),V(-3,0,2),V(3,0,-2),V(-3,0,-2)}) do
   local top=cf:PointToWorldSpace(corner)+V(0,8,0)
   local floor=workspace:Raycast(top,V(0,-10,0),ray)
   if not floor or math.abs(floor.Distance-8)>1.45 or workspace:Raycast(top-V(0,5,0),V(0,5,0),ray) then good=false; break end
  end
  if not good then continue end
  local ice=Instance.new("Part")
  ice.Name="FrozenMerchant"; ice.Anchored=true; ice.Material=Enum.Material.Ice; ice.Color=Color3.fromRGB(143,218,242)
  local s={x=foot.X,y=foot.Y,z=foot.Z,origin=cf,ice=ice,born=now}
  ice:SetAttribute("Origin",cf); melt(ice,s)
  ice.Parent=workspace; ice:AddTag("WildsMerchant")
  loaded[ice]=s
  task.delay(5,function()
   if loaded[ice] and not s.heat and player.Parent and player:GetAttribute("FrozenCave") then
    game.ReplicatedStorage.SurvivalEvent:FireClient(player,"notice","Há alguém preso no gelo por perto. Aproxime uma tocha!")
   end
  end)
  return
 end
end

local last=0
function E.tick(players)
 local now=os.clock()
 if now-last<.2 then return end
 local dt=math.min(.4,now-last); last=now
 local nearby={}
 for p in pairs(players) do
  local c=p.Character
  local root=c and c:FindFirstChild("HumanoidRootPart")
  local hum=c and c:FindFirstChildOfClass("Humanoid")
  if root and hum and hum.Health>0 and p:GetAttribute("WildsSpawnReady") and not p:GetAttribute("WildsTransition")
   and p:GetAttribute("FrozenCave") and p:GetAttribute("WildsLayer")=="cave" and not plan.merchantRescues[tostring(p.UserId)] then
   nearby[p]=root
  else retry[p]=nil end
 end
 for ice,s in pairs(loaded) do
  local keep=false
  local target=V(s.x,s.y+3,s.z)
  for p,root in pairs(nearby) do
   local delta=target-root.Position
   if delta.Magnitude<=85 and (now-s.born<30 or delta.Magnitude<=42) then keep=true end
   if delta.Magnitude>11 then continue end
   local held=p.Character:FindFirstChild("WildsHeld")
   local kind=held and held:GetAttribute("Kind")
   if kind~="torch" and kind~="colored_torch" then continue end
   local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={p.Character,ice}; q.RespectCanCollide=true
   if workspace:Raycast(root.Position,delta,q) then continue end
   s.heat=math.min(1,(s.heat or 0)+dt/5)
   melt(ice,s)
   if s.heat==1 and reward(p,s.origin:PointToWorldSpace(V(0,1,-3))) then
    plan.merchantRescues[tostring(p.UserId)]=true; dirty()
    loaded[ice]=nil; nearby[p]=nil
    ice.CanCollide=false; ice.CanQuery=false
    ice:SetAttribute("Rescue",workspace:GetServerTimeNow())
    game:GetService("Debris"):AddItem(ice,3.7)
   end
   break
  end
  if not keep and not visible(target,now) then ice:Destroy(); loaded[ice]=nil end
 end
 for p,root in pairs(nearby) do
  local close=false
  for _,s in pairs(loaded) do if (s.origin.Position-root.Position).Magnitude<=88 then close=true; break end end
  if close then retry[p]=nil; continue end
  local t=retry[p] or {next=now+2,force=now+10}
  retry[p]=t
  if now>=t.next then
   t.next=now+2
   if now>=t.force or math.random()<.38 then spawnNear(p,root,now) end
  end
 end
end
return E
