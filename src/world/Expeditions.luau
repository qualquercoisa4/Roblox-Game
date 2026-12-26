-- Additive sites, stored alongside the cave network. No terrain rewrites.
local History=require(script.Parent.GenerationHistory)
local Layout=require(script.Parent.WorldLayout)
local Mines=require(script.Parent.Mines)
local Players=game:GetService("Players")
local E={}
local V=Vector3.new
local sites,loaded={},{}
local reward,dirty
local function key(x,z) return x..":"..z end

local function template()
 local description=Instance.new("HumanoidDescription")
 for attempt=1,3 do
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
  warn("Merchant R15",rig); task.wait(attempt*2)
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
 local plan=record.cavePlan
 if plan.expeditions then sites=plan.expeditions; return false end
 History.refresh(record)
 local l=record.layout
 local b=l.bounds
 local rng=Random.new(record.seed+19687)
 local target=math.max(4,math.floor(record.width/1024))
 local camps,frozen=0,0
 for attempt=1,2400 do
  if camps>=target and frozen>=math.ceil(target/4) then break end
  if attempt%100==0 then task.wait() end
  local cx,cz=rng:NextInteger(b.minX+1,b.maxX-1),rng:NextInteger(b.minZ+1,b.maxZ-1)
  local k=key(cx,cz)
  local x,z=cx*64+32,cz*64+32
  if sites[k] or plan.sites[k] or Mines.reserved(x,z) or Layout.seen(l.generationHistory.layers.cave,cx,cz) then continue end
  local ice=frozen<math.ceil(target/4) and caves.frozen(x,z)
  if not ice and camps>=target then continue end
  if deep.site(cx,cz) then continue end
  local low,high=math.huge,-math.huge
  local good=true
  local d=if ice then 4 else 12
  for _,dx in ipairs({-d,0,d}) do
   for _,dz in ipairs({-math.min(7,d),0,math.min(7,d)}) do
    local y,h,cold,water=caves.height(x+dx,z+dz)
    if h<13 or water or (ice and not cold) then good=false; break end
    low=math.min(low,y); high=math.max(high,y)
   end
   if not good then break end
  end
  if not good or high-low>2.7 then continue end
  local s={id="expedition:"..k,cx=cx,cz=cz,x=x,y=high,z=z,ice=ice,variant=rng:NextInteger(1,3),mining=true}
  sites[k]=s; History.note(l,"cave",cx,cz,0)
  if ice then frozen+=1 else camps+=1; cache(s,rng) end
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
 ice.CFrame=CFrame.new(s.x,s.y+height/2,s.z)
 ice.Transparency=.42+.5*heat
 ice:SetAttribute("Heat",heat)
end
function E.generate(cx,cz,parent)
 local k=key(cx,cz)
 local s=sites[k]
 if not s or s.saved then return end
 if not s.ice then
  local m=require(script.Parent.Camps).mining(s)
  parent.Destroying:Once(function() m:Destroy() end)
  return
 end
 local ice=Instance.new("Part")
 ice.Name="FrozenMerchant"; ice.Anchored=true; ice.Size=V(8,7.6,5.8)
 ice.CFrame=CFrame.new(s.x,s.y+3.8,s.z)
 ice.Material=Enum.Material.Ice; ice.Color=Color3.fromRGB(143,218,242); ice.Transparency=.42
 ice:SetAttribute("Origin",CFrame.new(s.x,s.y,s.z)); melt(ice,s)
 ice.Parent=parent; ice:AddTag("WildsMerchant")
 loaded[k]=ice
 parent.Destroying:Once(function() if loaded[k]==ice then loaded[k]=nil end end)
end

local last=0
function E.tick(players)
 local now=os.clock()
 if now-last<.2 then return end
 local dt=math.min(.4,now-last); last=now
 for k,ice in pairs(loaded) do
  local s=sites[k]
  if s.saved or not ice.Parent or not game.ReplicatedStorage:FindFirstChild("MerchantR15") then continue end
  for p in pairs(players) do
   local c=p.Character
   local held=c and c:FindFirstChild("WildsHeld")
   local kind=held and held:GetAttribute("Kind")
   local root=c and c:FindFirstChild("HumanoidRootPart")
   local hum=c and c:FindFirstChildOfClass("Humanoid")
   if not root or not hum or hum.Health<=0 or not p:GetAttribute("WildsSpawnReady") or p:GetAttribute("WildsTransition")
    or p:GetAttribute("WildsLayer")~="cave" or (kind~="torch" and kind~="colored_torch") then continue end
   local delta=V(s.x,s.y+3,s.z)-root.Position
   if delta.Magnitude>11 then continue end
   local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={c,ice}; q.RespectCanCollide=true
   if workspace:Raycast(root.Position,delta,q) then continue end
   s.heat=math.min(1,(s.heat or 0)+dt/5)
   melt(ice,s); dirty()
   if s.heat==1 and reward(p,V(s.x,s.y+1,s.z-3)) then
    s.saved=true; ice.CanCollide=false; ice.CanQuery=false
    ice:SetAttribute("Rescue",workspace:GetServerTimeNow())
    task.delay(3.7,function() ice:Destroy(); loaded[k]=nil end)
   end
   break
  end
 end
end
return E
