local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local DSS=game:GetService("DataStoreService")
local Http=game:GetService("HttpService")
local Hazards=require(RS:WaitForChild("MovingHazards"))
local CityMotion=require(RS:WaitForChild("CityMotion"))
local PirateMotion=require(RS:WaitForChild("PirateMotion"))
local WorldAssets=require(RS:WaitForChild("WorldAssets"))
WorldAssets.start()
local state=RS:WaitForChild("RoundState")
local voteEvent=RS:WaitForChild("VoteMap")
local reward=RS:WaitForChild("RewardEffect")
local maps=workspace:WaitForChild("Arenas")
local spawn=workspace:WaitForChild("LobbySpawn")
local names={"Cidade","Baía dos Piratas","Laboratório Vulcânico"}
local ids={"City","Pirates","Lab"}
local store=DSS:GetDataStore("LavaProgress_v1")
local rankStores={Wins=DSS:GetOrderedDataStore("LavaWins_v1"),Height=DSS:GetOrderedDataStore("LavaTotalHeight_v2"),Time=DSS:GetOrderedDataStore("LavaTotalSurvival_v2")}
local ROUND=60
local PREP=12
local PRIZE_POOL=100
Players.RespawnTime=2
-- Gentle entry, gradual acceleration. Final rise = 149 studs over 60s.
local function lavaRise(t,isCity,isPirates)
 local rise=0
 local segments=isCity and {{12,.5,1.4},{26,1.4,5.6},{12,5.6,3.2},{10,3.2,1.24}} or {{12,.5,1.4},{28,1.4,3},{20,3,4.6}}
 for _,seg in ipairs(segments) do
  local d=math.clamp(t,0,seg[1])
  rise+=seg[2]*d+(seg[3]-seg[2])*d*d/(2*seg[1])
  t-=d
  if t<=0 then break end
 end
 return isCity and math.min(156,rise*(156/177.4)) or isPirates and math.min(148,rise*(148/149)) or rise
end
-- Existing, walkable ramp entry platforms. No mandatory ladder or blind run.
local entrances={
 City={"ParkingGarage","GarageRampEntry_387",-7},
 Pirates={"CoastalCliffs","RockTrailEntry_100",-8},
 Lab={"UtilityGalleries","ServiceRampEntry_137",-7},
}
local function entryPlatform(arena)
 if arena.Name=="City" or arena.Name=="Pirates" then return arena.Start,0 end
 local e=entrances[arena.Name]
 local folder=e and arena:FindFirstChild(e[1])
 local platform=folder and folder:FindFirstChild(e[2])
 return platform or arena.Start,e and e[3] or 0
end
local phase="Waiting"
local votes,active,voteRate,profiles={},{},{},{}
local function status(p,t,detail)
 phase=p
 state:SetAttribute("Phase",p)
 state:SetAttribute("Seconds",t)
 state:SetAttribute("Detail",detail or "")
end
local function counts()
 local c={0,0,0}
 for player,v in pairs(votes) do if player.Parent==Players then c[v]+=1 end end
 for i=1,3 do state:SetAttribute("Votes"..i,c[i]) end
 return c
end
voteEvent.OnServerEvent:Connect(function(p,i)
 if phase~="Voting" or type(i)~="number" or i%1~=0 or i<1 or i>3 then return end
 if votes[p]==i then return end
 local now=os.clock()
 if now-(voteRate[p] or -100)<.3 then return end
 voteRate[p]=now
 votes[p]=i
 p:SetAttribute("MapVote",i)
 counts()
end)
local function lobbyReturn(p)
 local c=p.Character
 local root=c and c:FindFirstChild("HumanoidRootPart")
 local h=c and c:FindFirstChildOfClass("Humanoid")
 if root and h and h.Health>0 then
  c:PivotTo(spawn.CFrame+Vector3.new(0,4,0))
  root.AssemblyLinearVelocity=Vector3.zero
  root.AssemblyAngularVelocity=Vector3.zero
 end
end
local function updateStats(p,profile)
 local stats=p:FindFirstChild("leaderstats")
 if not stats then return end
 stats["Moedas"].Value=profile.coins
 stats["Vitórias"].Value=profile.wins
 p:SetAttribute("BestHeight",profile.height)
 p:SetAttribute("BestSurvival",profile.time)
 p:SetAttribute("TotalHeight",profile.totalHeight)
 p:SetAttribute("TotalSurvival",profile.totalTime)
end
local function number(v) return math.max(0,math.floor(tonumber(v) or 0)) end
-- Each completed attempt has one idempotent journal entry. Only wins grant coins.
local function pendingTotals(profile)
 local wins,height,seconds,payout=0,0,0,0
 for _,event in ipairs(profile.pending) do
  if event.win then wins+=1;payout+=number(event.coins) end
  height+=event.height;seconds+=event.seconds
 end
 return wins,height,seconds,payout
end
local function historicalTotals(data)
 data=type(data)=="table" and data or {}
 -- Older builds only saved personal maxima. Use those known lower bounds once,
 -- rather than inventing lifetime history or discarding established records.
 return data.totalHeight~=nil and number(data.totalHeight) or number(data.height),
  data.totalTime~=nil and number(data.totalTime) or number(data.time60)
end
local syncShop
local function load(p,profile)
 if profile.loaded or profile.loading then return end
 profile.loading=true
 local ok,data=pcall(function() return store:GetAsync(tostring(p.UserId)) end)
 if ok then
  profile.loaded=true
  if type(data)=="table" then
   profile.coins+=number(data.coins);profile.wins+=number(data.wins)
   profile.height=math.max(profile.height,number(data.height))
   profile.time=math.max(profile.time,number(data.time60))
  end
  local oldH,oldT=historicalTotals(data)
  local _,pendingH,pendingT=pendingTotals(profile)
  profile.savedTotalHeight=oldH;profile.savedTotalTime=oldT
  profile.totalHeight=oldH+pendingH;profile.totalTime=oldT+pendingT
  profile.migrate=type(data)~="table" or data.totalHeight==nil or data.totalTime==nil
  profile.indexDirty=true
  if p.Parent==Players then updateStats(p,profile);if syncShop then syncShop(p,profile,data) end end
 else warn("Progress load failed; retry scheduled") end
 profile.loading=false
end
local function flush(p,profile)
 if profile.saving or profile.loading then return end
 if not profile.loaded then load(p,profile) end
 if not profile.loaded then return end
 profile.saving=true
 local batch=table.clone(profile.pending)
 local height,time=profile.height,profile.time
 local saved=nil
 if #batch>0 or height>profile.savedHeight or time>profile.savedTime or profile.migrate then
  local ok,result=pcall(function()
   return store:UpdateAsync(tostring(p.UserId),function(old)
    old=type(old)=="table" and old or {}
    local coins,wins=number(old.coins),number(old.wins)
    local receipts=type(old.receipts)=="table" and old.receipts or {}
    local seen={}
    for _,id in ipairs(receipts) do seen[id]=true end
    local totalHeight,totalTime=historicalTotals(old)
    for _,event in ipairs(batch) do
     local id=event.id
     if not seen[id] then
      if event.win then coins+=number(event.coins);wins+=1 end
      totalHeight+=event.height;totalTime+=event.seconds
      table.insert(receipts,id);seen[id]=true
     end
    end
    old.totalHeight=totalHeight;old.totalTime=totalTime
    while #receipts>80 do table.remove(receipts,1) end
    old.coins=coins;old.wins=wins;old.height=math.max(number(old.height),height);old.time60=math.max(number(old.time60),time);old.receipts=receipts;return old
   end)
  end)
  if ok and type(result)=="table" then
   saved=result
   for _=1,#batch do table.remove(profile.pending,1) end
   profile.savedHeight=number(saved.height);profile.savedTime=number(saved.time60)
   profile.height=math.max(profile.height,profile.savedHeight);profile.time=math.max(profile.time,profile.savedTime)
   local pendingWins,pendingH,pendingT,pendingCoins=pendingTotals(profile)
   profile.coins=number(saved.coins)+pendingCoins;profile.wins=number(saved.wins)+pendingWins
   profile.savedTotalHeight,profile.savedTotalTime=historicalTotals(saved)
   profile.totalHeight=profile.savedTotalHeight+pendingH;profile.totalTime=profile.savedTotalTime+pendingT
   profile.migrate=false
   profile.indexDirty=true
   if p.Parent==Players then updateStats(p,profile) end
  else warn("Progress save failed",result);profile.saving=false;return end
 end
 if profile.indexDirty then
  local pendingWins=pendingTotals(profile)
  local values={Wins=profile.wins-pendingWins,Height=profile.savedTotalHeight,Time=profile.savedTotalTime}
  local allOK=true
  for kind,value in pairs(values) do
   if value>0 and value>(profile.indexed[kind] or 0) then
    local ok=pcall(function()
     rankStores[kind]:UpdateAsync(tostring(p.UserId),function(old) return math.max(number(old),value) end)
    end)
    if ok then profile.indexed[kind]=value else allOK=false end
   end
  end
  profile.indexDirty=not allOK
 end
 profile.saving=false
end
-- SHOP v0.8. All purchases and item effects are controlled by the server.
local Market=game:GetService("MarketplaceService")
local RunService=game:GetService("RunService")
local SSS=game:GetService("ServerScriptService")
local shop=Instance.new("RemoteEvent");shop.Name="LavaShop";shop.Parent=RS
local grant=Instance.new("BindableFunction");grant.Name="GrantLavaRental";grant.Parent=SSS
-- Fill these with the real game pass IDs after creating them in Creator Dashboard.
local passes={Jetpack=2113839697,Carpet=2113905688}
local costs={Red=150,Blue=150,Green=150,Yellow=150,Purple=250,Rainbow=500,Slapper=750}
local colors={Red=Color3.fromRGB(255,63,70),Blue=Color3.fromRGB(58,145,255),Green=Color3.fromRGB(72,240,117),Yellow=Color3.fromRGB(255,218,63),Purple=Color3.fromRGB(177,85,255)}
-- Earned-coin-only cosmetic inventory; duplicates are retained for a future trade system.
local effects={
 {id="Confetti",weight=3000,color=Color3.fromRGB(255,211,65)},
 {id="Smoke",weight=2500,color=Color3.fromRGB(190,205,225)},
 {id="Sparks",weight=1800,color=Color3.fromRGB(255,153,45)},
 {id="Explosion",weight=1200,color=Color3.fromRGB(255,90,35)},
 {id="Laser",weight=800,color=Color3.fromRGB(40,220,255)},
 {id="Lightning",weight=500,color=Color3.fromRGB(150,120,255)},
 {id="Galaxy",weight=150,color=Color3.fromRGB(190,65,255)},
 {id="Solar",weight=50,color=Color3.fromRGB(255,220,90)}
}
local effectById={}
for _,e in ipairs(effects) do effectById[e.id]=e end
effectById.Champion={id="Champion",color=Color3.fromRGB(255,218,65)}
local function drawEffect()
 local roll=math.random(1,10000)
 for _,e in ipairs(effects) do roll-=e.weight;if roll<=0 then return e.id end end
 return "Solar"
end
local Debris=game:GetService("Debris")
local Tween=game:GetService("TweenService")
local function jumpBurst(p,c)
 local profile=profiles[p]
 local key=profile and profile.jumpEquipped
 local effect=key and effectById[key]
 local root=c:FindFirstChild("HumanoidRootPart")
 if not effect or not root or p.Character~=c then return end
 local point=root.Position-Vector3.new(0,2.4,0)
 local holder=Instance.new("Part");holder.Name="JumpFX";holder.Size=Vector3.one*.1;holder.Transparency=1;holder.Anchored=true;holder.CanCollide=false;holder.CanTouch=false;holder.CanQuery=false;holder.Position=point;holder.Parent=workspace
 local emit=Instance.new("ParticleEmitter");emit.Texture="rbxasset://textures/particles/sparkles_main.dds";emit.Rate=0;emit.Lifetime=NumberRange.new(.25,.65);emit.Speed=NumberRange.new(5,11);emit.SpreadAngle=Vector2.new(180,180);emit.LightEmission=.7
 emit.Color=ColorSequence.new(effect.color);emit.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.45),NumberSequenceKeypoint.new(1,0)})
 if key=="Confetti" then emit.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,65,95)),ColorSequenceKeypoint.new(.5,Color3.fromRGB(255,225,65)),ColorSequenceKeypoint.new(1,Color3.fromRGB(75,190,255))});emit.LightEmission=.25;emit.RotSpeed=NumberRange.new(-150,150)
 elseif key=="Smoke" then emit.Texture="rbxasset://textures/particles/smoke_main.dds";emit.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.9),NumberSequenceKeypoint.new(1,2.1)});emit.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.4),NumberSequenceKeypoint.new(1,1)});emit.Speed=NumberRange.new(2,5);emit.LightEmission=0
 end
 emit.Parent=holder;emit:Emit(key=="Smoke" and 12 or 24)
 if key=="Explosion" or key=="Solar" or key=="Champion" or key=="Galaxy" then
  local ring=Instance.new("Part");ring.Shape=Enum.PartType.Cylinder;ring.Material=Enum.Material.Neon;ring.Color=effect.color;ring.Size=Vector3.new(.12,1,1);ring.CFrame=CFrame.new(point)*CFrame.Angles(0,0,math.pi/2);ring.Anchored=true;ring.CanCollide=false;ring.CanQuery=false;ring.CanTouch=false;ring.Parent=holder
  Tween:Create(ring,TweenInfo.new(.42),{Size=Vector3.new(.08,8,8),Transparency=1}):Play()
 end
 if key=="Laser" or key=="Lightning" or key=="Solar" then
  for i=1,key=="Laser" and 3 or 6 do
   local angle=i*math.pi*2/(key=="Laser" and 3 or 6)
   local ray=Instance.new("Part");ray.Material=Enum.Material.Neon;ray.Color=effect.color;ray.Size=Vector3.new(.13,.13,4);ray.Anchored=true;ray.CanCollide=false;ray.CanTouch=false;ray.CanQuery=false
   local dir=Vector3.new(math.cos(angle),.5,math.sin(angle));ray.CFrame=CFrame.lookAt(point+dir*2,point+dir*3);ray.Parent=holder
   Tween:Create(ray,TweenInfo.new(.35),{Transparency=1,Size=Vector3.new(.03,.03,7)}):Play()
  end
 end
 Debris:AddItem(holder,1.3)
end

local function shopData(data)
 data=type(data)=="table" and data or {}
 data.owned=type(data.owned)=="table" and data.owned or {}
 data.rentals=type(data.rentals)=="table" and data.rentals or {}
 data.paidReceipts=type(data.paidReceipts)=="table" and data.paidReceipts or {}
 data.jumpInventory=type(data.jumpInventory)=="table" and data.jumpInventory or {}
 return data
end
local function applyTrail(p)
 local c=p.Character;local root=c and c:FindFirstChild("HumanoidRootPart")
 if not root then return end
 for _,name in ipairs({"LavaTrail","LavaTrailA","LavaTrailB"}) do local old=root:FindFirstChild(name);if old then old:Destroy() end end
 local profile=profiles[p];local key=profile and profile.equipped
 if not key or (not colors[key] and key~="Rainbow") then return end
 local a=Instance.new("Attachment");a.Name="LavaTrailA";a.Position=Vector3.new(0,1,0);a.Parent=root
 local b=Instance.new("Attachment");b.Name="LavaTrailB";b.Position=Vector3.new(0,-1,0);b.Parent=root
 local t=Instance.new("Trail");t.Name="LavaTrail";t.Attachment0=a;t.Attachment1=b;t.Lifetime=.55;t.LightEmission=.7;t.FaceCamera=true
 t.Color=key=="Rainbow" and ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,65,65)),ColorSequenceKeypoint.new(.25,Color3.fromRGB(255,220,50)),ColorSequenceKeypoint.new(.5,Color3.fromRGB(55,240,125)),ColorSequenceKeypoint.new(.75,Color3.fromRGB(65,145,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(195,70,255))}) or ColorSequence.new(colors[key])
 t.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.08),NumberSequenceKeypoint.new(1,1)});t.Parent=root
end
syncShop=function(p,profile,data)
 data=shopData(data)
 profile.owned=data.owned;profile.equipped=data.equipped;profile.rentals=data.rentals
 profile.jumpEquipped=data.jumpEquipped
 for id in pairs(effectById) do p:SetAttribute("JumpCount_"..id,number(data.jumpInventory[id])) end
 p:SetAttribute("EquippedJump",data.jumpEquipped or "")
 for key in pairs(costs) do p:SetAttribute("Own_"..key,data.owned[key]==true) end
 p:SetAttribute("EquippedTrail",data.equipped or "")
 for _,key in ipairs({"Jetpack","Carpet"}) do p:SetAttribute("Rental_"..key,number(data.rentals[key])) end
 applyTrail(p)
end
-- Atomic updates share the existing currency store; pending wins are applied by flush separately.
local function transact(p,mutate)
 local profile=profiles[p]
 if not profile or not profile.loaded then return false,"Progress not loaded" end
 local untilTime=os.clock()+8
 while profile.saving and os.clock()<untilTime do task.wait(.1) end
 if profile.saving or profiles[p]~=profile then return false,"Try again" end
 profile.saving=true
 local message="Done"
 local ok,data=pcall(function()
  return store:UpdateAsync(tostring(p.UserId),function(old)
   old=shopData(old)
   message=mutate(old)
   return old
  end)
 end)
 if ok and type(data)=="table" then
  local _,_,_,pendingCoins=pendingTotals(profile)
  profile.coins=number(data.coins)+pendingCoins
  syncShop(p,profile,data);updateStats(p,profile)
 end
 profile.saving=false
 if not ok or type(data)~="table" then return false,"Save failed; try again" end
 return true,message
end
grant.OnInvoke=function(p,key,receipt)
 if key~="Jetpack" and key~="Carpet" then return false end
 local ok=transact(p,function(data)
  if not data.paidReceipts[receipt] then
   data.rentals[key]=number(data.rentals[key])+1
   data.paidReceipts[receipt]=true
  end
  return "Rental added for next round"
 end)
 return ok
end
local function checkPass(p,key)
 local id=passes[key]
 if id>0 then
  local ok,owns=pcall(function() return Market:UserOwnsGamePassAsync(p.UserId,id) end)
  if ok then p:SetAttribute("Pass_"..key,owns) end
 end
end
for key,id in pairs(passes) do
 shop:SetAttribute("PassId_"..key,id)
 shop:SetAttribute("PassReady_"..key,false)
 if id>0 then task.spawn(function()
  local ok,info=pcall(function() return Market:GetProductInfoAsync(id,Enum.InfoType.GamePass) end)
  shop:SetAttribute("PassReady_"..key,ok and info.IsForSale==true and info.PriceInRobux==(key=="Jetpack" and 80 or 110))
 end) end
end
Market.PromptGamePassPurchaseFinished:Connect(function(p,id,purchased)
 if purchased then for key,passId in pairs(passes) do if id==passId and id>0 then p:SetAttribute("Pass_"..key,true) end end end
end)
local flight={}
local slaps={}
local dropCrown
local usePower
-- Import only geometry into unparented containers; third-party scripts never run.
local InsertService=game:GetService("InsertService")
local AssetService=game:GetService("AssetService")
local importedGear={}
local gearAssets={Slapper=130073515387561,Carpet=6830417572}
for key,id in pairs(gearAssets) do
 task.spawn(function()
  local ok,asset=pcall(function() return AssetService:LoadAssetAsync(id) end)
  if not ok or not asset then ok,asset=pcall(function() return InsertService:LoadAsset(id) end) end
  if (not ok or not asset) and key=="Carpet" then ok,asset=pcall(function() return InsertService:LoadAsset(225921000) end) end
  if not ok or not asset then warn("Creator Store model unavailable",key);return end
  local original=asset:FindFirstChildWhichIsA("Tool",true)
  local handle=original and original:FindFirstChild("Handle")
  if not handle or not handle:IsA("BasePart") then asset:Destroy();return end
  local visual=Instance.new("Model")
  local allowed={SpecialMesh=true,BlockMesh=true,CylinderMesh=true,SurfaceAppearance=true,Decal=true,Texture=true}
  for _,part in ipairs(original:GetDescendants()) do
   if part:IsA("BasePart") then
    local copy=part:Clone()
    for _,child in ipairs(copy:GetChildren()) do if not allowed[child.ClassName] then child:Destroy() end end
    copy.CFrame=handle.CFrame:ToObjectSpace(part.CFrame)
    copy.Anchored=false;copy.CanCollide=false;copy.CanTouch=false;copy.CanQuery=false;copy.Massless=true
    copy.Parent=visual
    if part==handle then visual.PrimaryPart=copy end
   end
  end
  asset:Destroy()
  if visual.PrimaryPart then importedGear[key]=visual;shop:SetAttribute("Imported_"..key,true) else visual:Destroy() end
 end)
end
local function gearVisual(key,parent,root,offset,targetSize)
 local src=importedGear[key]
 if not src then return false end
 local copy=src:Clone()
 if not copy.PrimaryPart then copy:Destroy();return false end
 local size=copy:GetExtentsSize()
 local span=math.max(size.X,size.Y,size.Z)
 if span>.01 then copy:ScaleTo(targetSize/span) end
 copy:PivotTo(root.CFrame*offset)
 for _,part in ipairs(copy:GetChildren()) do
  if part:IsA("BasePart") then
   part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.Massless=true
   local weld=Instance.new("WeldConstraint");weld.Part0=root;weld.Part1=part;weld.Parent=part
  end
 end
 copy.Parent=parent
 return true
end
local function stopFlight(p)
 local f=flight[p];flight[p]=nil
 if f then
  if f.visual then f.visual:Destroy() end
  if f.root and f.root.Parent then pcall(function() f.root:SetNetworkOwnershipAuto() end) end
 end
end
local function clearGear(p)
 stopFlight(p)
 for _,container in pairs({p:FindFirstChildOfClass("Backpack"),p.Character}) do
  if container then for _,obj in ipairs(container:GetChildren()) do if obj:IsA("Tool") and obj:GetAttribute("LavaGear") then obj:Destroy() end end end
 end
end
local function toolFor(p,key)
 local backpack=p:FindFirstChildOfClass("Backpack")
 if not backpack then return end
 local tool=Instance.new("Tool");tool.Name=key=="Carpet" and "Tapete mágico" or key=="Slapper" and "Mão de tapa" or "Mochila a jato"
 tool.RequiresHandle=true;tool.CanBeDropped=false;tool:SetAttribute("LavaGear",key)
 local handle=Instance.new("Part");handle.Name="Handle";handle.Size=key=="Carpet" and Vector3.new(3,.25,2) or key=="Slapper" and Vector3.new(1.3,1.5,.4) or Vector3.new(1,1.5,.65)
 handle.Color=key=="Carpet" and Color3.fromRGB(133,58,213) or key=="Slapper" and Color3.fromRGB(255,193,94) or Color3.fromRGB(83,156,230)
 handle.Material=Enum.Material.SmoothPlastic;handle.CanCollide=false;handle.CanTouch=false;handle.Massless=true;handle.Parent=tool
 if key=="Slapper" then
  tool.TextureId="rbxthumb://type=Asset&id=130073515387561&w=150&h=150"
  if gearVisual("Slapper",tool,handle,CFrame.new(0,.3,0),2.6) then handle.Transparency=1 else
  for i=1,4 do
   local finger=Instance.new("Part");finger.Size=Vector3.new(.23,.65,.32);finger.Color=handle.Color;finger.Massless=true;finger.CanCollide=false;finger.CanTouch=false;finger.CFrame=handle.CFrame*CFrame.new(-.48+(i-1)*.31,1,0);finger.Parent=tool
   local weld=Instance.new("WeldConstraint");weld.Part0=handle;weld.Part1=finger;weld.Parent=finger
  end end
  tool.Activated:Connect(function()
   if not active[p] or phase~="SURVIVE!" or tool.Parent~=p.Character or os.clock()-(slaps[p] or -100)<3 then return end
   local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart");if not root then return end
   slaps[p]=os.clock()
   for target,entry in pairs(active) do
    local tr=entry.character:FindFirstChild("HumanoidRootPart")
    if target~=p and tr and (tr.Position-root.Position).Magnitude<=7 then
     local delta=tr.Position-root.Position
     local horizontal=Vector3.new(delta.X,0,delta.Z)
     if horizontal.Magnitude>.1 then
      tr:ApplyImpulse((horizontal.Unit*27+Vector3.new(0,9,0))*tr.AssemblyMass)
      tr:SetAttribute("LavaImpactUntil",workspace:GetServerTimeNow()+.4)
      entry.lastImpactAt=os.clock();entry.lastImpactKind="Slapper"
      if dropCrown then dropCrown(target) end
      shop:FireClient(target,"ObstacleHit","Slapper")
     end
    end
   end
  end)
 else
  tool.TextureId=key=="Jetpack" and "rbxthumb://type=Asset&id=3127909729&w=150&h=150" or "rbxthumb://type=Asset&id=6830417572&w=150&h=150"
  tool.ToolTip="Equipe para voar | mover + subir/descer"
  handle.Transparency=1
  local function attachPart(model,root,size,color,offset)
   local part=Instance.new("Part");part.Size=size;part.Color=color;part.Material=Enum.Material.SmoothPlastic
   part.CanCollide=false;part.CanTouch=false;part.CanQuery=false;part.Massless=true;part.CFrame=root.CFrame*offset;part.Parent=model
   local weld=Instance.new("WeldConstraint");weld.Part0=root;weld.Part1=part;weld.Parent=part
   return part
  end
  tool.Equipped:Connect(function()
   if active[p] and tool.Parent==p.Character then
    local root=p.Character:FindFirstChild("HumanoidRootPart");if not root then return end
    stopFlight(p)
    local visual=Instance.new("Model");visual.Name="LavaFlightVisual";visual.Parent=p.Character
    if key=="Jetpack" then
     attachPart(visual,root,Vector3.new(1.7,1.45,.35),Color3.fromRGB(49,57,73),CFrame.new(0,.25,.65))
     for _,x in ipairs({-.55,.55}) do
      attachPart(visual,root,Vector3.new(.62,1.7,.62),Color3.fromRGB(88,169,241),CFrame.new(x,.18,.96))
      local nozzle=attachPart(visual,root,Vector3.new(.46,.35,.46),Color3.fromRGB(38,45,60),CFrame.new(x,-.85,.96))
      local fire=Instance.new("Fire");fire.Size=2;fire.Heat=3;fire.Parent=nozzle
     end
    elseif not gearVisual("Carpet",visual,root,CFrame.new(0,-2.9,0),5) then
     attachPart(visual,root,Vector3.new(4,.22,3),Color3.fromRGB(122,50,198),CFrame.new(0,-2.9,0))
     for _,x in ipairs({-1.88,1.88}) do attachPart(visual,root,Vector3.new(.2,.25,3),Color3.fromRGB(245,192,66),CFrame.new(x,-2.9,0)) end
     for _,z in ipairs({-1.4,1.4}) do attachPart(visual,root,Vector3.new(4,.25,.18),Color3.fromRGB(245,192,66),CFrame.new(0,-2.9,z)) end
    end
    pcall(function() root:SetNetworkOwner(nil) end)
    flight[p]={tool=tool,key=key,direction=Vector3.zero,vertical=0,last=os.clock(),root=root,visual=visual}
   end
  end)
  tool.Unequipped:Connect(function() if flight[p] and flight[p].tool==tool then stopFlight(p) end end)
 end
 tool.Parent=backpack
end
local function roundGear(p)
 clearGear(p)
 local profile=profiles[p];if not profile or not profile.loaded then return end
 if profile.owned and profile.owned.Slapper then toolFor(p,"Slapper") end
 for _,key in ipairs({"Jetpack","Carpet"}) do
  if p:GetAttribute("Pass_"..key)==true then toolFor(p,key)
  elseif number((profile.rentals or {})[key])>0 then
   local ok,msg=transact(p,function(data)
    if number(data.rentals[key])<1 then return "No rental" end
    data.rentals[key]=number(data.rentals[key])-1
    return "Used"
   end)
   if ok and msg=="Used" then toolFor(p,key) end
  end
 end
end
local rate={}
shop.OnServerEvent:Connect(function(p,action,key,value)
 if action=="usePower" then if usePower then usePower(p) end;return end
 if action=="fly" then
  local f=flight[p]
  if f and active[p] and f.tool.Parent==p.Character and typeof(key)=="Vector3" and type(value)=="number" and os.clock()-f.last>.05 then
   if key.Magnitude<=1.05 and value==value then f.direction=Vector3.new(key.X,0,key.Z);f.vertical=math.clamp(value,-1,1);f.last=os.clock() end
  end
  return
 end
 if action=="openJumpBox" then
  if os.clock()-(rate[p] or -100)<2.5 then shop:FireClient(p,"JumpBoxError","Please try again in a moment");return end
  rate[p]=os.clock()
  local selected=drawEffect()
  local ok,msg=transact(p,function(data)
   if number(data.coins)<500 then return "Not enough coins" end
   data.coins=number(data.coins)-500
   data.jumpInventory[selected]=number(data.jumpInventory[selected])+1
   return "Opened"
  end)
  if ok and msg=="Opened" then shop:FireClient(p,"JumpBoxResult",selected) else shop:FireClient(p,"JumpBoxError",msg) end
  return
 end
 if action=="equipJump" then
  if type(key)~="string" or not effectById[key] or os.clock()-(rate[p] or -100)<.5 then return end
  rate[p]=os.clock()
  local ok,msg=transact(p,function(data)
   if number(data.jumpInventory[key])<1 then return "Effect not owned" end
   if data.jumpEquipped==key then data.jumpEquipped=nil else data.jumpEquipped=key end
   return "Jump effect updated"
  end)
  shop:FireClient(p,msg)
  return
 end
 if type(key)~="string" or not costs[key] or os.clock()-(rate[p] or -100)<.5 then return end
 rate[p]=os.clock()
 if action~="buy" and action~="equip" then return end
 local ok,msg=transact(p,function(data)
  if action=="buy" and not data.owned[key] then
   if number(data.coins)<costs[key] then return "Not enough coins" end
   data.coins=number(data.coins)-costs[key];data.owned[key]=true
  elseif not data.owned[key] then return "Buy this item first" end
  if key~="Slapper" then
   if action=="equip" and data.equipped==key then data.equipped=nil else data.equipped=key end
  end
  return key=="Slapper" and "Owned - available next round" or "Trail updated"
 end)
 shop:FireClient(p,ok and msg or ("Shop: "..msg))
end)
RunService.Heartbeat:Connect(function()
 for p,f in pairs(flight) do
  local c=p.Character;local root=c and c:FindFirstChild("HumanoidRootPart")
  if not active[p] or not root or f.tool.Parent~=c then stopFlight(p)
  else
   local fresh=os.clock()-f.last<.4
   local dir=fresh and f.direction or Vector3.zero
   local vertical=fresh and f.vertical or 0
   local speed=f.key=="Jetpack" and 36 or 43
   local arenaId=state:GetAttribute("HazardMap");local arena=type(arenaId)=="string" and maps:FindFirstChild(arenaId)
   if arena and root.Position.Y>arena.Finish.Position.Y+(arena.Name=="City" and 22 or 5) then vertical=math.min(vertical,-.2) end
   if workspace:GetServerTimeNow()>=(root:GetAttribute("LavaImpactUntil") or 0) then root.AssemblyLinearVelocity=dir*speed+Vector3.new(0,vertical*24,0) end
  end
 end
end)

-- Round-only, physical pickups. No random disaster modifiers.
local powerColors={Speed=Color3.fromRGB(85,245,108),Jump=Color3.fromRGB(65,185,255),Shockwave=Color3.fromRGB(255,155,45)}
local powerFolder=nil
local crown=nil
local crownHolder=nil
local crownOrigin=nil
local crownUnlock=0
local crownVisual=nil
local crownDeck=nil
local function resetBoost(entry)
 if not entry then return end
 local h=entry.character and entry.character:FindFirstChildOfClass("Humanoid")
 if h and entry.boostOriginal then
  h.WalkSpeed=entry.boostOriginal.speed;h.JumpPower=entry.boostOriginal.power;h.JumpHeight=entry.boostOriginal.height
 end
 entry.boostOriginal=nil;entry.speedUntil=nil;entry.jumpUntil=nil
end
local function burst(pos,color,radius)
 local ring=Instance.new("Part");ring.Name="PowerPulse";ring.Shape=Enum.PartType.Cylinder;ring.Material=Enum.Material.Neon;ring.Color=color;ring.Size=Vector3.new(.12,1,1);ring.CFrame=CFrame.new(pos)*CFrame.Angles(0,0,math.pi/2);ring.Transparency=.28;ring.Anchored=true;ring.CanCollide=false;ring.CanTouch=false;ring.CanQuery=false;ring.Parent=workspace
 Tween:Create(ring,TweenInfo.new(.43,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=Vector3.new(.10,radius*2,radius*2),Transparency=1}):Play();Debris:AddItem(ring,.55)
 local a=Instance.new("Attachment");a.Parent=ring
 local particles=Instance.new("ParticleEmitter");particles.Texture="rbxasset://textures/particles/sparkles_main.dds";particles.Rate=0;particles.Speed=NumberRange.new(8,16);particles.Lifetime=NumberRange.new(.2,.45);particles.Color=ColorSequence.new(color);particles.LightEmission=1;particles.SpreadAngle=Vector2.new(180,180);particles.Parent=a;particles:Emit(32)
end
local function crownShape(parent,pos,root)
 local imported=WorldAssets.crown(parent,pos,root)
 if imported then return imported end
 local model=Instance.new("Model");model.Name="GoldenCrown"
 local function piece(size,offset,color)
  local part=Instance.new("Part");part.Size=size;part.Color=color;part.Material=Enum.Material.Neon;part.CanCollide=false;part.CanQuery=false;part.CanTouch=false;part.Massless=true;part.Anchored=not root;part.CFrame=CFrame.new(pos+offset);part.Parent=model
  if root then local w=Instance.new("WeldConstraint");w.Part0=root;w.Part1=part;w.Parent=part end
  return part
 end
 local gold=Color3.fromRGB(255,201,42)
 local base=piece(Vector3.new(2.5,.3,2.1),Vector3.zero,gold);model.PrimaryPart=base
 for _,x in ipairs({-1,0,1}) do for _,z in ipairs({-.84,.84}) do piece(Vector3.new(.36,x==0 and 1 or .65,.36),Vector3.new(x,.45,z),gold) end end
 piece(Vector3.new(.38,.36,.13),Vector3.new(0,.17,-1.1),Color3.fromRGB(255,75,92))
 model.Parent=parent;return model
end
local function clearCrown()
 if crown then crown:Destroy();crown=nil end
 if crownVisual then crownVisual:Destroy();crownVisual=nil end
 if crownHolder then crownHolder:SetAttribute("HasCrown",false) end
 crownHolder=nil;crownOrigin=nil;crownDeck=nil
end
dropCrown=function(p)
 if crownHolder~=p or not crownOrigin then return end
 local c=p.Character;local root=c and c:FindFirstChild("HumanoidRootPart")
 if crownVisual then crownVisual:Destroy();crownVisual=nil end
 p:SetAttribute("HasCrown",false);crownHolder=nil;crownDeck=nil
 local pos=crownOrigin
 if root and powerFolder then
  local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={c,powerFolder};params.RespectCanCollide=true
  local hit=workspace:Raycast(root.Position+Vector3.new(0,2,0),Vector3.new(0,-18,0),params)
  if hit then
   if hit.Instance.Name=="Deck" and hit.Instance.Parent.Name:match("^Summit") then crownDeck=hit.Instance;pos=hit.Instance.Position+Vector3.new(0,hit.Instance.Size.Y/2+2,0)
   elseif hit.Instance.Anchored then pos=hit.Position+Vector3.new(0,2,0) end
  end
 end
 if crown then crown:Destroy() end
 crown=crownShape(powerFolder or workspace,pos,nil);crownUnlock=os.clock()+1.4
 if p.Parent==Players then shop:FireClient(p,"CrownLost") end
end
local function tickCrown(lavaTop)
 if not crownOrigin or not powerFolder then return end
 if crownHolder then return end
 if crownDeck and crownDeck.Parent and crown then
  crown:PivotTo(CFrame.new(crownDeck.Position+Vector3.new(0,crownDeck.Size.Y/2+2,0)))
 end
 if not crown or not crown.PrimaryPart or crown.PrimaryPart.Position.Y<lavaTop+2.1 then
  if crown then crown:Destroy();crown=nil end
  crownDeck=nil
  local pos=crownOrigin
  if pos.Y<lavaTop+2.1 then
   local motion=powerFolder.Parent:FindFirstChild("CityMotion")
   local lifts=motion and motion:FindFirstChild("Lifts")
   local highest= lavaTop+2
   local safe=nil
   for _,part in ipairs(powerFolder.Parent:GetDescendants()) do
    if part:IsA("BasePart") and part.Name=="SafeRoof" and part.Position.Y+part.Size.Y/2>highest then safe=part;highest=part.Position.Y+part.Size.Y/2 end
   end
   if lifts then
    for _,rig in ipairs(lifts:GetChildren()) do
     local deck=rig:FindFirstChild("Deck")
     if rig.Name:match("^Summit") and deck and deck.Position.Y+deck.Size.Y/2>highest then
      highest=deck.Position.Y+deck.Size.Y/2;crownDeck=deck
     end
    end
   end
   local refuge=crownDeck or safe
   if not refuge then return end
   pos=refuge.Position+Vector3.new(0,refuge.Size.Y/2+2,0)
  end
  crown=crownShape(powerFolder,pos,nil);crownUnlock=os.clock()+.5
 end
 if os.clock()<crownUnlock then return end
 local pos=crown.PrimaryPart.Position
 for p,entry in pairs(active) do
  local root=entry.character:FindFirstChild("HumanoidRootPart");local h=entry.character:FindFirstChildOfClass("Humanoid")
  if root and h and h.Health>0 and (root.Position-pos).Magnitude<4 then
   crown:Destroy();crown=nil;crownDeck=nil;crownHolder=p;p:SetAttribute("HasCrown",true)
   crownVisual=crownShape(entry.character,root.Position+Vector3.new(0,3.1,0),root)
   burst(root.Position-Vector3.new(0,2.4,0),Color3.fromRGB(255,215,60),5)
   shop:FireClient(p,"CrownTaken")
   break
  end
 end
end
usePower=function(p)
 local entry=active[p]
 if not entry or phase~="SURVIVE!" or not entry.power then return end
 local c=entry.character;local h=c:FindFirstChildOfClass("Humanoid");local root=c:FindFirstChild("HumanoidRootPart")
 if not h or not root or h.Health<=0 then return end
 local key=entry.power;entry.power=nil;p:SetAttribute("HeldPower","")
 local hitCount=0
 burst(root.Position-Vector3.new(0,2.2,0),powerColors[key],key=="Shockwave" and 13 or 5)
 if key=="Speed" or key=="Jump" then
  entry.boostOriginal=entry.boostOriginal or {speed=h.WalkSpeed,power=h.JumpPower,height=h.JumpHeight}
  if key=="Speed" then h.WalkSpeed=math.max(28,entry.boostOriginal.speed);entry.speedUntil=os.clock()+9
  else h.JumpPower=math.max(77,entry.boostOriginal.power);h.JumpHeight=math.max(13,entry.boostOriginal.height);entry.jumpUntil=os.clock()+9 end
 else
  for target,other in pairs(active) do
   if target~=p then
    local r=other.character:FindFirstChild("HumanoidRootPart");local th=other.character:FindFirstChildOfClass("Humanoid")
    if r and th and th.Health>0 then
     local delta=r.Position-root.Position;local horizontal=Vector3.new(delta.X,0,delta.Z)
     if delta.Magnitude<=13 and horizontal.Magnitude>.1 then
      local ray=RaycastParams.new();ray.FilterType=Enum.RaycastFilterType.Exclude;ray.FilterDescendantsInstances={c,other.character,powerFolder};ray.RespectCanCollide=true
      local blocked=workspace:Raycast(root.Position,delta,ray)
      if blocked then continue end
      r:SetAttribute("LavaImpactUntil",workspace:GetServerTimeNow()+.4)
      r:ApplyImpulse((horizontal.Unit*30+Vector3.new(0,12,0))*r.AssemblyMass)
      other.lastImpactAt=os.clock();other.lastImpactKind="Shockwave"
      dropCrown(target);hitCount+=1
      shop:FireClient(target,"ObstacleHit","Shockwave")
     end
    end
   end
  end
 end
 shop:FireClient(p,"PowerUsed",key,hitCount)
end
local function spawnPowers(arena)
 clearCrown()
 if powerFolder then powerFolder:Destroy() end
 powerFolder=Instance.new("Folder");powerFolder.Name="RoundPowerUps";powerFolder.Parent=arena
 crownOrigin=arena.Finish.Position+Vector3.new(0,arena.Finish.Size.Y/2+2.1,0)
 crown=crownShape(powerFolder,crownOrigin,nil);crownUnlock=os.clock()
 local candidates={}
 local hazard=arena:FindFirstChild("MovingHazards")
 local ground=arena.Ground.Position.Y
 local spots=arena:FindFirstChild("CityPowerSpots")
 for _,part in ipairs(spots and spots:GetChildren() or arena:GetDescendants()) do
  if part:IsA("BasePart") and (spots or (part.Anchored and part.CanCollide and part.Transparency<.6 and part.Size.X>=5 and part.Size.Z>=5 and part.CFrame.UpVector.Y>.94 and part.Position.Y>ground+12 and part.Position.Y<arena.Finish.Position.Y-8 and (not hazard or not part:IsDescendantOf(hazard)))) then
   table.insert(candidates,part)
  end
 end
 -- One pickup per separated position, distributed across height bands.
 table.sort(candidates,function(a,b) return a.Position.Y<b.Position.Y end)
 local placed={}
 local keys={"Speed","Jump","Shockwave"}
 for i=1,math.min(12,#candidates) do
  local slots=math.min(12,#candidates)
  local first=math.floor((i-1)*#candidates/slots)+1
  local last=math.max(first,math.floor(i*#candidates/slots))
  for attempt=1,8 do
   local part=candidates[math.random(first,last)]
   local pos=spots and part.Position or part.Position+Vector3.new(0,part.Size.Y/2+2,0)
   local free=true
   for _,old in ipairs(placed) do if (pos-old).Magnitude<13 then free=false;break end end
   if free then
    table.insert(placed,pos)
    local key=keys[(i-1)%3+1]
    local orb=Instance.new("Part");orb.Name=key;orb.Shape=Enum.PartType.Ball;orb.Size=Vector3.one*2.2;orb.Anchored=true;orb.CanCollide=false;orb.CanTouch=false;orb.CanQuery=false;orb.Material=Enum.Material.Neon;orb.Color=powerColors[key];orb.Position=pos;orb.Parent=powerFolder
    local light=Instance.new("PointLight");light.Color=orb.Color;light.Range=9;light.Brightness=1.5;light.Parent=orb
    local tag=Instance.new("BillboardGui");tag.Size=UDim2.fromOffset(110,32);tag.StudsOffset=Vector3.new(0,2,0);tag.AlwaysOnTop=false;tag.MaxDistance=18;tag.Parent=orb
    local text=Instance.new("TextLabel");text.Size=UDim2.fromScale(1,1);text.BackgroundTransparency=1;text.Text=key=="Speed" and "VELOCIDADE" or key=="Jump" and "SUPERPULO" or "ONDA";text.TextColor3=orb.Color;text.TextStrokeTransparency=.4;text.Font=Enum.Font.GothamBold;text.TextScaled=false;text.TextSize=12;text.Parent=tag
    break
   end
  end
 end
end
local function tickPowers(lavaTop)
 if not powerFolder then return end
 local now=os.clock()
 tickCrown(lavaTop)
 for p,entry in pairs(active) do
  local root=entry.character:FindFirstChild("HumanoidRootPart")
  local h=entry.character:FindFirstChildOfClass("Humanoid")
  if root and h and h.Health>0 then
   if entry.boostOriginal then
    if entry.speedUntil and now>=entry.speedUntil then h.WalkSpeed=entry.boostOriginal.speed;entry.speedUntil=nil end
    if entry.jumpUntil and now>=entry.jumpUntil then h.JumpPower=entry.boostOriginal.power;h.JumpHeight=entry.boostOriginal.height;entry.jumpUntil=nil end
    if not entry.speedUntil and not entry.jumpUntil then entry.boostOriginal=nil end
   end
   for _,orb in ipairs(powerFolder:GetChildren()) do
    if orb:IsA("BasePart") and not entry.power and orb.Parent and orb.Position.Y>lavaTop and (root.Position-orb.Position).Magnitude<=3.4 then local key=orb.Name;orb:Destroy();entry.power=key;p:SetAttribute("HeldPower",key);shop:FireClient(p,"PowerCollected",key);break end
   end
  end
 end
 for _,orb in ipairs(powerFolder:GetChildren()) do if orb:IsA("BasePart") and orb.Position.Y<lavaTop then orb:Destroy() end end
end
-- A separate fixed obby next to the lobby, with ordered physical checkpoints.
local obbyFolder=Instance.new("Folder");obbyFolder.Name="LobbyChallenge";obbyFolder.Parent=workspace:WaitForChild("Lobby")
local checkpoints={}
local obbyProgress={}
local obbyClaiming={}
local lobbyAction=Instance.new("RemoteEvent");lobbyAction.Name="LavaLobbyAction";lobbyAction.Parent=RS
local lobbyRate={}
local function practiceState(p,index)
 obbyProgress[p]=index
 p:SetAttribute("InLobbyObby",index~=nil)
end
local function block(name,pos,size,color)
 local b=Instance.new("Part");b.Name=name;b.Position=pos;b.Size=size;b.Anchored=true;b.Color=color;b.Material=Enum.Material.SmoothPlastic;b.TopSurface=Enum.SurfaceType.Smooth;b.Parent=obbyFolder;return b
end
local function sign(b,title)
 local g=Instance.new("BillboardGui");g.Size=UDim2.fromOffset(240,55);g.StudsOffset=Vector3.new(0,4,0);g.AlwaysOnTop=false;g.MaxDistance=26;g.Parent=b
 local l=Instance.new("TextLabel");l.Size=UDim2.fromScale(1,1);l.BackgroundTransparency=1;l.Text=title;l.TextColor3=Color3.new(1,1,1);l.TextStrokeTransparency=0;l.Font=Enum.Font.GothamBold;l.TextScaled=false;l.TextSize=14;l.Parent=g
end
local bridge=block("ChallengeBridge",Vector3.new(62,80.5,34),Vector3.new(22,1,10),Color3.fromRGB(68,79,105))
local startPad=block("ChallengeStart",Vector3.new(77,81,34),Vector3.new(8,1,8),Color3.fromRGB(55,210,125));sign(startPad,"DESAFIO DE PARKOUR\nEFEITO EXCLUSIVO GRÁTIS")
table.insert(checkpoints,startPad)
local spots={{85,81.7,34},{93,82.5,34},{101,83.4,35},{109,84.4,34},{117,85.5,32},{125,86.6,34},{134,88,30},{143,89.5,34},{152,91,38},{161,92.5,34},{170,94,30},{179,95.5,34}}
for i,v in ipairs(spots) do
 local pad=block("Stage"..i,Vector3.new(v[1],v[2],v[3]),Vector3.new(i<=6 and 7 or (i%3==0 and 5 or 6),1.2,i<=6 and 7 or 5.5),Color3.fromHSV(i/#spots,.7,.95))
 table.insert(checkpoints,pad)
end
local finish=block("ChallengeFinish",Vector3.new(188,97,34),Vector3.new(8,1.5,8),Color3.fromRGB(255,204,52));sign(finish,"CAMPEÃO\nEFEITO EXCLUSIVO DE PULO");table.insert(checkpoints,finish)
bridge.Touched:Connect(function(part)
 local c=part:FindFirstAncestorOfClass("Model");local p=c and Players:GetPlayerFromCharacter(c)
 if p and not obbyClaiming[p] then practiceState(p,nil) end
end)
local catch=block("ChallengeReturn",Vector3.new(137,67,34),Vector3.new(130,1,43),Color3.fromRGB(48,55,70));catch.Transparency=.65
local function characterPlayer(part)
 local c=part:FindFirstAncestorOfClass("Model");return c and Players:GetPlayerFromCharacter(c)
end
catch.Touched:Connect(function(part)
 local p=characterPlayer(part)
 if p and not active[p] and not obbyClaiming[p] then
  local checkpoint=checkpoints[obbyProgress[p] or 1]
  local c=p.Character
  if c and checkpoint then
   practiceState(p,obbyProgress[p] or 1)
   c:PivotTo(checkpoint.CFrame+Vector3.new(0,4,0))
   local root=c:FindFirstChild("HumanoidRootPart");if root then root.AssemblyLinearVelocity=Vector3.zero end
  end
 end
end)
for i,pad in ipairs(checkpoints) do
 pad.Touched:Connect(function(part)
  local p=characterPlayer(part)
  if not p or active[p] or obbyClaiming[p] then return end
  local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  if not root or (root.Position-pad.Position).Magnitude>7 then return end
  if i==1 then if not obbyProgress[p] then practiceState(p,1) end;return end
  if obbyProgress[p]~=i-1 then return end
  practiceState(p,i)
  if i==#checkpoints then
   obbyClaiming[p]=true
   task.spawn(function()
    local ok,msg=transact(p,function(data)
     if number(data.jumpInventory.Champion)<1 then data.jumpInventory.Champion=1;return "Champion unlocked!" end
     return "Challenge complete!"
    end)
    shop:FireClient(p,msg)
    practiceState(p,nil);obbyClaiming[p]=nil
    if p.Parent==Players and not active[p] then lobbyReturn(p) end
   end)
  end
 end)
end

lobbyAction.OnServerEvent:Connect(function(p,action)
 if active[p] or obbyClaiming[p] or os.clock()-(lobbyRate[p] or -100)<.65 then return end
 lobbyRate[p]=os.clock()
 if action=="practice" then
  local c=p.Character;local h=c and c:FindFirstChildOfClass("Humanoid")
  if not h or h.Health<=0 then return end
  local pad=checkpoints[obbyProgress[p] or 1]
  if not pad then return end
  practiceState(p,obbyProgress[p] or 1)
  c:PivotTo(pad.CFrame+Vector3.new(0,4,0))
  local root=c:FindFirstChild("HumanoidRootPart");if root then root.AssemblyLinearVelocity=Vector3.zero end
 elseif action=="join" then
  practiceState(p,nil);lobbyReturn(p)
 end
end)
local function record(p,entry,won,payout)
 local profile=profiles[p]
 if not profile or not entry or entry.recorded then return end
 entry.recorded=true
 local height=number(entry.peak)
 local seconds=math.clamp(number(entry.seconds),0,ROUND)
 profile.height=math.max(profile.height,height)
 profile.time=math.max(profile.time,seconds)
 profile.totalHeight+=height;profile.totalTime+=seconds
 payout=won and number(payout) or 0
 if won then profile.coins+=payout;profile.wins+=1 end
 table.insert(profile.pending,{id=Http:GenerateGUID(false),height=height,seconds=seconds,win=won==true,coins=payout})
 updateStats(p,profile)
end
local function removeActive(p,reason)
 local entry=active[p]
 if not entry then return end
 active[p]=nil
 dropCrown(p);p:SetAttribute("HeldPower","")
 p:SetAttribute("RoundActive",false)
 p:SetAttribute("LastSurvival",entry.seconds or 0)
 if reason and p.Parent==Players then
  local impact=entry.lastImpactAt and os.clock()-entry.lastImpactAt<5 and entry.lastImpactKind or nil
  shop:FireClient(p,"Eliminated",reason,entry.seconds or 0,impact)
 end
 resetBoost(entry)
 clearGear(p)
 record(p,entry)
 local profile=profiles[p]
 if profile then task.spawn(flush,p,profile) end
end
local function setup(p)
 if profiles[p] then return end
 local profile={coins=0,wins=0,height=0,time=0,totalHeight=0,totalTime=0,savedTotalHeight=0,savedTotalTime=0,migrate=false,loaded=false,loading=false,pending={},saving=false,savedHeight=0,savedTime=0,indexDirty=false,indexed={}}
 profiles[p]=profile
 local stats=Instance.new("Folder")
 stats.Name="leaderstats"
 for _,name in ipairs({"Moedas","Vitórias"}) do
  local value=Instance.new("IntValue");value.Name=name;value.Parent=stats
 end
 stats.Parent=p
 p:SetAttribute("MapVote",0)
 p:SetAttribute("RoundActive",false)
 p:SetAttribute("InLobbyObby",false)
 p:SetAttribute("LastSurvival",0)
 p:SetAttribute("HeldPower","");p:SetAttribute("HasCrown",false)
 p:SetAttribute("BestHeight",0)
 p:SetAttribute("BestSurvival",0)
 p:SetAttribute("TotalHeight",0)
 p:SetAttribute("TotalSurvival",0)
 local function onCharacter(c)
  local hum=c:WaitForChild("Humanoid",10)
  if hum then
   local lastJump=-100
   hum.StateChanged:Connect(function(_,newState)
    if newState==Enum.HumanoidStateType.Jumping and os.clock()-lastJump>.35 then lastJump=os.clock();jumpBurst(p,c) end
   end)
   task.defer(applyTrail,p)
   task.defer(function() if p.Character==c and not active[p] then lobbyReturn(p) end end)
   hum.Died:Connect(function()
    practiceState(p,nil)
    if active[p] and active[p].character==c then removeActive(p,"Character lost") end
   end)
  end
 end
 p.CharacterAdded:Connect(onCharacter)
 if p.Character then task.spawn(onCharacter,p.Character) end
 task.spawn(function()
  load(p,profile)
  for _,key in ipairs({"Jetpack","Carpet"}) do checkPass(p,key) end
  if profile.loaded then flush(p,profile) end
 end)
end
local function award(p,entry,payout,winnerCount,bonus)
 local profile=profiles[p]
 if not profile then return end
 record(p,entry,true,payout)
 lobbyReturn(p)
 reward:FireClient(p,payout,profile.wins,entry.peak or 0,entry.seconds or 60,profile.coins,state:GetAttribute("HazardMap"),winnerCount,bonus or 0)
 task.spawn(flush,p,profile)
end
Players.PlayerAdded:Connect(setup)
Players.PlayerRemoving:Connect(function(p)
 votes[p]=nil;voteRate[p]=nil;rate[p]=nil;slaps[p]=nil;obbyProgress[p]=nil;obbyClaiming[p]=nil;lobbyRate[p]=nil;clearGear(p)
 removeActive(p)
 if phase=="Voting" then counts() end
 local profile=profiles[p]
 if profile then
  task.spawn(function()
   for _=1,5 do
    if profile.saving or profile.loading then task.wait(1) else flush(p,profile) end
    if #profile.pending==0 and profile.height<=profile.savedHeight and profile.time<=profile.savedTime and not profile.indexDirty and not profile.migrate then break end
    task.wait(.5)
   end
   profiles[p]=nil
  end)
 end
end)
for _,p in ipairs(Players:GetPlayers()) do setup(p) end
task.spawn(function()
 while true do
  task.wait(45)
  for p,profile in pairs(profiles) do task.spawn(flush,p,profile) end
 end
end)
game:BindToClose(function()
 for p,profile in pairs(profiles) do task.spawn(flush,p,profile) end
 local stop=os.clock()+20
 repeat
  local busy=false
  for p,profile in pairs(profiles) do
   if profile.saving or profile.loading then busy=true
   elseif #profile.pending>0 or profile.height>profile.savedHeight or profile.time>profile.savedTime or profile.indexDirty or profile.migrate then busy=true;task.spawn(flush,p,profile) end
  end
  if not busy then break end
  task.wait(1)
 until os.clock()>=stop
end)
-- Global top ten; keep the last valid page if the datastore is temporarily unavailable.
local boards=workspace:WaitForChild("Lobby"):WaitForChild("Leaderboards")
local nameCache={}
local function username(key)
 local uid=tonumber(key)
 if not uid then return "Unknown" end
 if nameCache[uid] then return nameCache[uid] end
 local ok,n=pcall(function() return Players:GetNameFromUserIdAsync(uid) end)
 if ok then nameCache[uid]=n;return n end
 return "Player "..key
end
local function formatted(kind,value)
 if kind=="Height" then return tostring(value).." studs" end
 if kind=="Time" then return string.format("%dh %02dm %02ds",math.floor(value/3600),math.floor(value/60)%60,value%60) end
 return tostring(value)
end
local function refreshBoard(kind)
 local board=boards:FindFirstChild(kind)
 if not board then return end
 local gui=board:FindFirstChild("RankGui")
 if not gui then return end
 if kind=="Height" then gui.Header.Text="ALTURA TOTAL SUBIDA" elseif kind=="Time" then gui.Header.Text="TEMPO TOTAL SOBREVIVIDO" else gui.Header.Text="MAIS VITÓRIAS" end
 local ok,pages=pcall(function() return rankStores[kind]:GetSortedAsync(false,10,1) end)
 if not ok then gui.Status.Text="Ranking temporariamente indisponível";return end
 local page=pages:GetCurrentPage()
 for i=1,10 do
  local row=gui:FindFirstChild("Row"..i)
  local item=page[i]
  if item then row.Text=string.format("%02d   %s   |   %s",i,username(item.key),formatted(kind,item.value))
  else row.Text=string.format("%02d   —",i) end
 end
 gui.Status.Text="10 MELHORES • Atualiza a cada 60s"
end
task.spawn(function()
 while true do
  for _,kind in ipairs({"Wins","Height","Time"}) do
   local ok,err=pcall(refreshBoard,kind)
   if not ok then warn("Rank board",kind,err) end
  end
  task.wait(60)
 end
end)
local function countdown(p,n,detail)
 for t=n,1,-1 do status(p,t,detail);task.wait(1);if #Players:GetPlayers()==0 then return false end end
 return true
end
local function aliveCount()
 local n=0
 for p,entry in pairs(active) do
  local c=entry.character
  local h=c and c:FindFirstChildOfClass("Humanoid")
  if p.Parent~=Players or p.Character~=c or not h or h.Health<=0 then removeActive(p) else n+=1 end
 end
 return n
end
local function round(index)
 local arena=maps[ids[index]]
 local lava=arena.Lava
 local initial=lava.Position
 local initialSize=lava.Size
 local bottom=initial.Y-initialSize.Y/2
 local platform,offset=entryPlatform(arena)
 local center=platform.Position
 local baseY=arena.Ground.Position.Y+arena.Ground.Size.Y/2
 local maxHeight=arena:FindFirstChild("Finish").Position.Y+(arena.Name=="City" and 30 or 10)
 local hazardContext=Hazards.new(arena)
 local isCity=arena.Name=="City"
 local isPirates=arena.Name=="Pirates"
 local exits={}
 for _,folder in ipairs(arena:GetChildren()) do
  if string.sub(folder.Name,1,14)=="LadderDismount" then
   local t=folder:FindFirstChild("Trigger");local l=folder:FindFirstChild("Landing")
   if t and l then table.insert(exits,{trigger=t,landing=l}) end
  end
 end
 active={}
 for i,p in ipairs(Players:GetPlayers()) do
  local c=p.Character
  local h=c and c:FindFirstChildOfClass("Humanoid")
  local root=c and c:FindFirstChild("HumanoidRootPart")
  if h and h.Health>0 and root and not obbyProgress[p] and not obbyClaiming[p] then
   active[p]={character=c,peak=0,seconds=0}
   p:SetAttribute("HeldPower","");p:SetAttribute("HasCrown",false)
   p:SetAttribute("RoundActive",true)
   local dx=math.clamp(offset+((i-1)%5-2)*2.8,-platform.Size.X/2+1.5,platform.Size.X/2-1.5)
   local dz=math.clamp(1.8-math.floor((i-1)/5)%3*1.7,-platform.Size.Z/2+1.3,platform.Size.Z/2-1.3)
   if isCity or isPirates then dx=((i-1)%7-3)*3.6;dz=(math.floor((i-1)/7)%7-3)*3.6 end
   local pos=center+Vector3.new(dx,platform.Size.Y/2+3.4,dz)
   c:PivotTo(CFrame.lookAt(pos,pos+Vector3.new(0,0,-1)));root.AssemblyLinearVelocity=Vector3.zero
  end
 end
 for p in pairs(active) do roundGear(p) end
 local cityContext=isCity and CityMotion.start(arena,active) or nil
 local pirateContext=isPirates and PirateMotion.start(arena,active,function(p,kind) dropCrown(p);shop:FireClient(p,"ObstacleHit",kind) end,PREP) or nil
 local epoch=workspace:GetServerTimeNow()
 state:SetAttribute("HazardMap",ids[index])
 state:SetAttribute("HazardEpoch",epoch)
 local hazardsStarted=false
 local function trackHeight(entry)
  local c=entry.character
  local root=c and c:FindFirstChild("HumanoidRootPart")
  local hum=c and c:FindFirstChildOfClass("Humanoid")
  if not root or not hum or hum.Health<=0 then return end
  local pos=root.Position
  local inside=math.abs(pos.X-initial.X)<=initialSize.X/2+2 and math.abs(pos.Z-initial.Z)<=initialSize.Z/2+2
  if inside and pos.Y<=maxHeight+12 and (hum.FloorMaterial~=Enum.Material.Air or hum:GetState()==Enum.HumanoidStateType.Climbing) then
   entry.peak=math.max(entry.peak,math.floor(math.max(0,pos.Y-2.5-baseY)))
  end
 end
 for t=PREP,1,-1 do
  if aliveCount()==0 then break end
  status("Get ready",t,isPirates and "Navio: equilíbrio • Penhasco: canhões • Forte: lâminas" or isCity and "Escolha uma das quatro torres! Coroa no centro." or "Suba a rampa! Coroa no topo: +50 moedas.")
  local deadline=os.clock()+1
  repeat
   for _,entry in pairs(active) do trackHeight(entry) end
   task.wait(.1)
  until os.clock()>=deadline
 end
 spawnPowers(arena)
 local start=os.clock()
 local last=-1
 local survivors={}
 local winners=0
 while aliveCount()>0 do
  local elapsed=math.min(ROUND,os.clock()-start)
  if not hazardsStarted and elapsed>=8 then
   hazardsStarted=true
   local hazardEpoch=workspace:GetServerTimeNow()
   state:SetAttribute("HazardEpoch",hazardEpoch)
   Hazards.start(hazardContext,hazardEpoch,active,function(p,kind) dropCrown(p);shop:FireClient(p,"ObstacleHit",kind) end)
  end
  local lavaTop=initial.Y+initialSize.Y/2+lavaRise(elapsed,isCity,isPirates)
  lava.Size=Vector3.new(initialSize.X,lavaTop-bottom,initialSize.Z)
  lava.Position=Vector3.new(initial.X,(lavaTop+bottom)/2,initial.Z)
  local remaining=math.ceil(ROUND-elapsed)
  tickPowers(lavaTop)
  for p,entry in pairs(active) do
   local c=entry.character
   local root=c:FindFirstChild("HumanoidRootPart")
   local hum=c:FindFirstChildOfClass("Humanoid")
   if not root or not hum or hum.Health<=0 then removeActive(p,"Character lost")
   else
    local pos=root.Position
    for _,exit in ipairs(exits) do
     local t,l=exit.trigger,exit.landing
     if math.abs(pos.X-t.Position.X)<=3.8 and math.abs(pos.Z-t.Position.Z)<=3.8 and pos.Y>=t.Position.Y-1.5 and pos.Y<=t.Position.Y+7 and pos.Y-2.5>lavaTop then
      local dest=l.Position+Vector3.new(0,3.6,0)
      c:PivotTo(CFrame.lookAt(dest,dest+Vector3.new(0,0,-1)))
      root.AssemblyLinearVelocity=Vector3.zero;root.AssemblyAngularVelocity=Vector3.zero
      pos=dest;break
     end
    end
    entry.seconds=math.floor(elapsed)
    local outside=math.abs(pos.X-initial.X)>initialSize.X/2+2 or math.abs(pos.Z-initial.Z)>initialSize.Z/2+2
    trackHeight(entry)
    local footY=pos.Y-2.5
    local left=c:FindFirstChild("LeftFoot") or c:FindFirstChild("Left Leg")
    local right=c:FindFirstChild("RightFoot") or c:FindFirstChild("Right Leg")
    if left and right then footY=math.min(left.Position.Y-left.Size.Y*.5,right.Position.Y-right.Size.Y*.5) end
    local danger=footY<lavaTop-.35 and "Touched the lava" or outside and "Fell outside the arena" or nil
    if danger then
     if entry.danger~=danger then entry.danger=danger;entry.dangerSince=os.clock() end
    else entry.danger=nil;entry.dangerSince=nil end
    -- A tiny grace interval prevents elimination from a single transient physics sample.
    if danger and os.clock()-entry.dangerSince>=.22 then
     removeActive(p,danger);hum.Health=0
    elseif elapsed>=ROUND then
     active[p]=nil;p:SetAttribute("RoundActive",false);p:SetAttribute("HeldPower","");resetBoost(entry);clearGear(p);table.insert(survivors,{player=p,entry=entry,bonus=crownHolder==p and 50 or 0})
    end
   end
  end
  if remaining~=last then
   last=remaining
   status("SURVIVE!",remaining,isPirates and elapsed>=45 and "Alcance um dos três refúgios acima da lava!" or isCity and elapsed>=45 and "Suba aos refúgios com o símbolo H!" or elapsed<8 and "Continue subindo! Obstáculos em breve." or string.format("%d vivos | Prêmio: 100 | Coroa: +50",aliveCount()))
  end
  if elapsed>=ROUND then break end
  task.wait(.05)
 end
 winners=#survivors
 -- Shuffle who receives the integer rounding remainder, then allocate exactly 100 coins.
 for i=winners,2,-1 do local j=math.random(i);survivors[i],survivors[j]=survivors[j],survivors[i] end
 if winners>0 then
  local share=math.floor(PRIZE_POOL/winners)
  local remainder=PRIZE_POOL%winners
  for i,item in ipairs(survivors) do award(item.player,item.entry,share+(i<=remainder and 1 or 0)+item.bonus,winners,item.bonus) end
 end
 for p in pairs(active) do removeActive(p) end
 clearCrown()
 if powerFolder then powerFolder:Destroy();powerFolder=nil end
 PirateMotion.stop(pirateContext)
 CityMotion.stop(cityContext)
 Hazards.reset(hazardContext)
 state:SetAttribute("HazardMap","")
 lava.Size=initialSize;lava.Position=initial
 for _,p in ipairs(Players:GetPlayers()) do clearGear(p);if not obbyProgress[p] and not obbyClaiming[p] then lobbyReturn(p) end end
 countdown("Round over",6,winners>0 and (winners.." sobreviveram!") or "Ninguém sobreviveu!")
end
status("Waiting",0,"Aguardando jogadores")
while true do
 if #Players:GetPlayers()==0 then status("Waiting",0,"Aguardando jogadores");task.wait(1)
 else
  votes={}
  for _,p in ipairs(Players:GetPlayers()) do p:SetAttribute("MapVote",0) end
  counts()
  if countdown("Intermission",5,"Próxima rodada em breve") and countdown("Voting",8,"Escolha um mapa!") then
   local c=counts()
   local best=math.max(c[1],c[2],c[3])
   local tied={}
   for i=1,3 do if c[i]==best then table.insert(tied,i) end end
   round(tied[math.random(1,#tied)])
  end
 end
end
