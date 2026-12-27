local RS=game:GetService("ReplicatedStorage")
local Http=game:GetService("HttpService")
local Tween=game:GetService("TweenService")
local Run=game:GetService("RunService")
local Tags=game:GetService("CollectionService")
local Items=require(RS:WaitForChild("Items"))
local ChestRules=require(game.ReplicatedStorage:WaitForChild("ChestRules"))
local Inv=require(RS:WaitForChild("Inventory"))
local Models=require(RS:WaitForChild("ItemModels"))
local Account=require(script.Parent:WaitForChild("AccountRewards"))
local Water=require(RS:WaitForChild("WaterSurface"))
local ArmorModels=require(RS:WaitForChild("ArmorModels"))
local Chunk=require(script.Parent:WaitForChild("Chunks"))
local Edits=require(script.Parent:WaitForChild("Edits"))
local Caves=require(script.Parent:WaitForChild("Caves"))
local Deep=require(script.Parent:WaitForChild("DeepCaves"))
local Layers=require(RS:WaitForChild("LayerRules"))
local Survival={}
local Fishing=require(script.Parent:WaitForChild("Fishing"))
local Minerals=require(script.Parent:WaitForChild("Minerals"))
local Ore=require(RS:WaitForChild("OreRules"))
local Recipes=require(RS:WaitForChild("Recipes"))
local Benches=require(script.Parent:WaitForChild("Benches"))
local Buildings=require(script.Parent:WaitForChild("Buildings"))
local Achievements=require(script.Parent:WaitForChild("Achievements"))
local BuildModels=require(RS:WaitForChild("BuildModels"))
local Furnace=require(RS:WaitForChild("FurnaceRules"))
local Food=require(RS:WaitForChild("FoodRules"))
local Combat=require(RS:WaitForChild("CombatRules"))
local Creatures=require(script.Parent:WaitForChild("Creatures"))
local King=require(script.Parent:WaitForChild("ForestKing"))
local Flail=require(script.Parent:WaitForChild("IronFlail"))
local Proto=require(script.Parent:WaitForChild("ProgressionPrototypes"))
local Dead=require(script.Parent:WaitForChild("Necromancy"))
local Progress=require(script.Parent:WaitForChild("ForestProgress"))
local SacredRewards=require(RS:WaitForChild("SacredRewards"))
local Rewards=require(script.Parent:WaitForChild("AncestralCombat"))
local Forest=require(script.Parent:WaitForChild("ForestV1"))
local Bees=require(script.Parent:WaitForChild("Bees"))
local CatalogAssets=require(script.Parent:WaitForChild("CatalogAssets"))
CatalogAssets.start()
local remote=Instance.new("RemoteEvent"); remote.Name="SurvivalEvent"; remote.Parent=RS
local drops,allowed,onDirty,dropFolder,fallFolder
local visuals,damage={},{}
local magnets={}
local throws={}
local EFFECT_TAG="WildsResourceMotion"
local lastStation=0
local dropCount=0
local MAX_DROPS=3500
local started=false
local Graves=require(script.Parent.Graves)
local Relics=require(script.Parent.Relics)
local contexts={}
-- Roblox dispatches events in separate coroutines. Never copy mutable state
-- into a shared player slot across a yield or a delayed combat callback.
local selectedContexts=setmetatable({}, {__mode="k"})
local function currentContext()
 local c=selectedContexts[coroutine.running()]
 assert(c and contexts[c.player]==c,"Inactive survival context")
 return c
end
local function selectPlayer(p)
 local c=contexts[p]
 selectedContexts[coroutine.running()]=c
 if not c then return false end
 Buildings.setPlayer(p)
 return true
end
local function send(ack)
 local ctx=currentContext()
 if ctx.inventory and not Achievements.hasProgress(ctx.player,"angler_fisher_book") and Inv.amount(ctx.inventory,"fisher_book")>0 then Achievements.claimBook(ctx.player) end
 if currentContext().player and currentContext().player.Parent and currentContext().inventory then remote:FireClient(currentContext().player,"state",currentContext().inventory.slots,currentContext().inventory.selected,currentContext().inventory.revision,ack,currentContext().inventory.gear) end
end
local function message(text,id)
 if currentContext().player and currentContext().player.Parent then remote:FireClient(currentContext().player,"notice",text,id) end
end
local function root()
 local c=currentContext().player and currentContext().player.Character
 local h=c and c:FindFirstChildOfClass("Humanoid")
 if h and h.Health>0 then return c:FindFirstChild("HumanoidRootPart") end
end
local function usable()
 return started and allowed and allowed(currentContext().player) and root()~=nil
end
local function selected()
 local s=currentContext().inventory and currentContext().inventory.slots[currentContext().inventory.selected]
 return s and Items.Definitions[s.id],s
end
local function equipped(id)
 local gear=currentContext().inventory.gear
 for i=1,4 do if gear["accessory"..i]==id then return true end end
 return false
end
local function equipUnsafe()
 local c=currentContext().player.Character
 local d=selected()
 local worn=equipped("abissalite_lantern") or equipped("old_lantern")
 local kind=d and (d.kind=="tool" or d.kind=="weapon" or d.model=="torch" or d.model=="colored_torch" or d.model=="fossil" or d.model=="glass" or d.model=="abissalite_lantern" or d.model=="old_lantern" or d.kind=="food" or d.kind=="seed" or d.kind=="usable") and d.model or nil
 if worn and (kind=="abissalite_lantern" or kind=="old_lantern") then kind=nil end
 local ctx=contexts[currentContext().player]
 if not ctx then return end
 if ctx.crossbow and (kind~="wood_crossbow" or ctx.crossbow.char~=c or ctx.crossbow.layer~=(currentContext().player:GetAttribute("WildsLayer") or "surface")) then ctx.crossbow=nil; if c then c:SetAttribute("WildsCrossbowReadyAt",nil); c:SetAttribute("WildsCrossbowLoadAt",nil) end end
 local left=c and (c:FindFirstChild("LeftHand") or c:FindFirstChild("Left Arm"))
 local secondary=c and c:FindFirstChild("WildsHeldLeft")
 local dual=kind=="piranha_daggers" or kind=="bone_daggers" or kind=="ruby_daggers" or kind=="iron_daggers" or kind=="wooden_stakes" or kind=="ancestral_fists"
 local skin=kind and Account.selected(currentContext().player,3,kind)
 local skinId=skin and skin.id or nil
 if secondary and (not dual or secondary:GetAttribute("Kind")~=kind or secondary:GetAttribute("AtelierSkin")~=skinId or not Models.healthy(secondary,left,kind)) then secondary:Destroy(); secondary=nil end
 if dual and left and not secondary then
  secondary=Models.attach(kind,left,if kind=="ancestral_fists" then CFrame.identity else CFrame.new(0,-left.Size.Y*.36,-.18)*CFrame.Angles(math.rad(-78),0,math.rad(8)),"WildsHeldLeft",skin)
  secondary:SetAttribute("Kind",kind)
 end
 local hand=c and (if kind=="wood_bow" or kind=="glacial_bow" then c:FindFirstChild("LeftHand") or c:FindFirstChild("Left Arm") else c:FindFirstChild("RightHand") or c:FindFirstChild("Right Arm"))
 local trophy=c and kind and d.fish and d.tierFish>=2
 if trophy then hand=c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso") end
 if kind and currentContext().equipped and currentContext().equipped:GetAttribute("Kind")==kind and currentContext().equipped:GetAttribute("AtelierSkin")==skinId and currentContext().rig==c and Models.healthy(currentContext().equipped,hand,kind) then return end
 if currentContext().equipped then currentContext().equipped:Destroy(); currentContext().equipped=nil end
 if not kind or not hand then return end
 currentContext().equipped=Models.attach(kind,hand,if trophy then CFrame.new(-.05*d.tierFish,-.14,-.74-.2*d.tierFish)*CFrame.Angles(0,0,-.055) elseif kind=="wood_bow" or kind=="glacial_bow" then CFrame.new(0,-hand.Size.Y*.32,-.12)*CFrame.Angles(math.rad(-78),0,0) elseif kind=="wood_crossbow" or kind=="tree_launcher" then CFrame.new(0,-hand.Size.Y*.32,-.12) elseif kind=="ancestral_fists" then CFrame.identity else CFrame.new(0,-hand.Size.Y*.36,-.18)*CFrame.Angles(math.rad(-78),0,math.rad(-8)),"WildsHeld",skin)
 currentContext().equipped:SetAttribute("Kind",kind); currentContext().rig=c
end
local function equip()
 local ok,err=pcall(equipUnsafe)
 if not ok then warn("Held item visual:",err) end
end
local function repairBackpack(c)
 if not c or currentContext().player.Character~=c or not c.Parent then return end
 local torso=c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso")
 if not torso then return end
 local bagKind=if currentContext().inventory.upgraded then "improved_backpack" else "backpack"
 if currentContext().bag and currentContext().bag:GetAttribute("BagKind")==bagKind and Models.healthy(currentContext().bag,torso,bagKind) then return end
 if currentContext().bag then currentContext().bag:Destroy(); currentContext().bag=nil end
 local stale=c:FindFirstChild("WildsBackpack")
 if stale then stale:Destroy() end
 local ok,model=pcall(Models.attach,bagKind,torso,CFrame.new(0,.04,torso.Size.Z/2+.42),"WildsBackpack")
 if ok then currentContext().bag=model; currentContext().bag:SetAttribute("BagKind",bagKind) else warn("Backpack visual:",model) end
end
local AccessoryModels=require(RS:WaitForChild("AccessoryModels"))
local function clearStealth(c)
 if not c then return end
 c:SetAttribute("WildsStealth",false); AccessoryModels.clear(c)
end
local function mealFactor(c)
 if c.meal and c.mealUntil>workspace:GetServerTimeNow() then return 1+Food.meals[c.meal].percent/100 end
 return 1
end
local function useFactor(p)
 local c=p.Character
 return if c then c:GetAttribute("WildsUseFactor") or 1 else 1
end
local function attackFactor(p)
 return Food.attackFactor(contexts[p].hunger)*useFactor(p)*mealFactor(contexts[p])
end
local function armor()
 local c=currentContext().player.Character; if not c then return end
 Achievements.outfit(currentContext().player,currentContext().inventory.gear)
 if currentContext().inventory.upgraded then Achievements.record(currentContext().player,"bag_upgrade") end
 local stats=Items.gearStats(currentContext().inventory.gear)
 c:SetAttribute("WildsUseFactor",stats.use); c:SetAttribute("WildsGearMove",stats.move); c:SetAttribute("WildsSandMove",stats.sand)
 currentContext().player:SetAttribute("WildsAttackFactor",attackFactor(currentContext().player)); ArmorModels.applyBracelet(c,stats.bracelet)
 c:SetAttribute("WildsMonsterRate",stats.monsterRate)
 c:SetAttribute("WildsDefense",stats.defense); c:SetAttribute("WildsArmorSet",stats.set or "")
 c:SetAttribute("WildsSmasherFactor",stats.smasher); c:SetAttribute("WildsDetectionFactor",stats.detection)
 c:SetAttribute("WildsManaRegenFactor",stats.mana); c:SetAttribute("WildsBowRate",stats.cadence); c:SetAttribute("WildsAmmoSave",stats.ammo); c:SetAttribute("WildsExtraMinions",stats.minions)
 local boots,gloves,cloak=false,false,false
 for _,key in ipairs({"accessory1","accessory2","accessory3","accessory4"}) do local id=currentContext().inventory.gear[key]; boots=boots or id=="trail_boots"; gloves=gloves or id=="excavation_gloves"; cloak=cloak or id=="old_cloak" end
 if boots or gloves or cloak or currentContext().inventory.gear.accessory1 or currentContext().inventory.gear.accessory2 or currentContext().inventory.gear.accessory3 or currentContext().inventory.gear.accessory4 then Achievements.record(currentContext().player,"accessory_wear") end
 c:SetAttribute("AncientSkull",currentContext().inventory.gear.head=="ancient_skull")
 c:SetAttribute("CursedNecklace",stats.curse)
 c:SetAttribute("ThornCrown",stats.crown)
 c:SetAttribute("WildsTrailBoots",boots or stats.crown); c:SetAttribute("WildsExcavationGloves",gloves); c:SetAttribute("WildsOldCloak",cloak)
 AccessoryModels.apply(c,boots,gloves,cloak)
 ArmorModels.relics(c,stats.crown,stats.curse)
 if not cloak then clearStealth(c); if contexts[currentContext().player] then contexts[currentContext().player].cloakTime=0 end end
 local ok,err=pcall(function() ArmorModels.apply(c,currentContext().inventory.gear,Account.selected(currentContext().player,2,stats.set)) end); if not ok then warn("Armor fit:",err) end
 for i=1,4 do
  local id=currentContext().inventory.gear["accessory"..i]
  c:SetAttribute("Charm"..i,if Items.Definitions[id] and Items.Definitions[id].relic then id else nil)
 end
 c:SetAttribute("StrongBoots",equipped("strong_boots"))
 c:SetAttribute("HeartNecklace",equipped("heart_necklace"))
 c:SetAttribute("SandJump",equipped("sand_bag"))
 c:SetAttribute("IceSkates",equipped("ice_skates"))
 c:SetAttribute("FrogAmulet",equipped("frog_amulet"))
 if c:GetAttribute("FrogAmulet") then c:SetAttribute("WildsPoisonUntil",nil) end
 local worn=if equipped("abissalite_lantern") then "abissalite_lantern" elseif equipped("old_lantern") then "old_lantern" else nil

 local waist=c:FindFirstChild("LowerTorso") or c:FindFirstChild("Torso")
 local old=c:FindFirstChild("WildsLantern")
 if old and (not worn or old:GetAttribute("Kind")~=worn or not Models.healthy(old,waist,worn)) then old:Destroy(); old=nil end
 if worn and waist and not old then
  Models.attach(worn,waist,CFrame.new(waist.Size.X*.5+.24,-waist.Size.Y*.5+.18,waist.Size.Z*.5+.18),"WildsLantern"):SetAttribute("Kind",worn)
 end
end
local function attachCharacter(c)
 if currentContext().player.Character~=c then return end
 repairBackpack(c); armor(); equip(); send()
end
local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Include; params.FilterDescendantsInstances={workspace.Terrain}; params.IgnoreWater=true
local function ground(x,z)
 if currentContext().player and Layers.underground(currentContext().player:GetAttribute("WildsLayer")) then
  local f,h=(if currentContext().player:GetAttribute("WildsLayer")=="deep" then Deep.height else Caves.height)(x,z)
  local hit=workspace:Raycast(Vector3.new(x,f+math.min(7,h*.5),z),Vector3.new(0,-18,0),params)
  return if hit then hit.Position.Y else f
 end
 local hit=workspace:Raycast(Vector3.new(x,120,z),Vector3.new(0,-155,0),params)
 local floor=if hit then hit.Position.Y else Chunk.height(x,z)
 return math.max(floor,Water.iceAt(Vector3.new(x,floor,z)) or floor)
end
local function capacity(id,inv)
 local d=Items.Definitions[id]
 if not d then return 0 end
 local n=0
 for i=1,#inv.slots do
  local s=inv.slots[i]
  if not s then n+=d.max elseif s.id==id then n+=d.max-s.n end
 end
 return n
end
local function addDrop(id,item,n,pos,available,owner)
 if not drops[id] then dropCount+=1 end
 drops[id]={id=item,n=n,p={pos.X,pos.Y,pos.Z},available=available or os.time(),rewardOwner=owner}
end
local function spawnDrop(id,d)
 local kind=Items.Definitions[d.id].model
 local m=Models.make(kind); m.Name="Drop_"..id
 m:PivotTo(CFrame.new(d.p[1],d.p[2],d.p[3])*CFrame.Angles(0,math.rad((#id*29)%360),if kind=="wood" or kind=="stone" or kind=="coal" or kind=="iron_ore" or kind=="bench" then 0 else math.pi/2))
 if kind=="bench" or kind=="furnace" or kind=="loom" then m:ScaleTo(.3) elseif BuildModels.isPiece(kind) then m:ScaleTo(.12) end
 if d.sacred then
  -- The weapon may be much longer than its pivot; keep every visible part
  -- above its own terrain surface, even on a crater slope.
  local bottom=math.huge
  for _,part in ipairs(m:GetDescendants()) do if part:IsA("BasePart") and part.Transparency<1 then
   local cf=part.CFrame; local half=part.Size*.5
   local extent=math.abs(cf.RightVector.Y)*half.X+math.abs(cf.UpVector.Y)*half.Y+math.abs(cf.LookVector.Y)*half.Z
   bottom=math.min(bottom,part.Position.Y-extent)
  end end
  if bottom<math.huge and bottom<d.p[2]-.35 then m:PivotTo(m:GetPivot()+Vector3.new(0,d.p[2]-.35-bottom,0)) end
 end
 m:SetAttribute("RewardOwner",d.rewardOwner or 0)
 m:SetAttribute("MotionKind","drop")
 m:SetAttribute("MotionBase",m:GetPivot())

 m:SetAttribute("MagnetUser",0)
 local thrown=throws[id]
 if thrown then
  m:SetAttribute("ThrowStart",thrown.start)
  m:SetAttribute("ThrowOrigin",thrown.origin)
  m:SetAttribute("ThrowDuration",thrown.duration)
 end
 for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.Anchored=true; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false end end
 Tags:AddTag(m,EFFECT_TAG)
 m.Parent=dropFolder
 visuals[id]=m
 return m
end
local function deleteVisual(id)
 if visuals[id] then visuals[id]:Destroy(); visuals[id]=nil end
end
-- Single authoritative attraction per drop, regardless of player iteration order.
-- The server never moves the replicated model every tick; only target changes replicate.
local function pickupTick()
 -- Cache capacity only for this tick and inventory revision; pickup invalidates it immediately.
 local memo={}
 local function cachedCapacity(id,inv)
  local entry=memo[inv]; if not entry or entry.revision~=inv.revision then entry={revision=inv.revision,values={}}; memo[inv]=entry end
  if entry.values[id]==nil then entry.values[id]=capacity(id,inv) end
  return entry.values[id]
 end
 local now=workspace:GetServerTimeNow()
 local unix=os.time()
 local active={}
 for p,c in pairs(contexts) do
  local char=p.Character
  local h=char and char:FindFirstChildOfClass("Humanoid")
  local hr=char and char:FindFirstChild("HumanoidRootPart")
  if p.Parent and h and h.Health>0 and hr and allowed(p) then
   active[p]={char=char,range=if Relics.worn(c,"rusty_magnet") then 36 else 12,pos=hr.Position,inv=c.inventory,layer=p:GetAttribute("WildsLayer") or "surface"}
  end
 end
 local changed={}
 local spawned=0
 for id,d in pairs(drops) do
  local origin=Vector3.new(d.p[1],d.p[2],d.p[3])
  local layer=Layers.fromY(origin.Y)
  local visible=false

  local target,dist=nil,36
  local thrown=throws[id]
  local flying=thrown and now<thrown.start+thrown.duration
  if thrown and not flying then throws[id]=nil end
  for p,c in pairs(active) do
   local eligible,unlocked=Inv.discardEligible(d,p.UserId,(origin-c.pos).Magnitude,c.layer==layer)
   if unlocked then onDirty() end
   if c.layer==layer then
    local offset=origin-c.pos; local squared=offset:Dot(offset)
    if squared<=96*96 and Inv.rewardEligible(d,p.UserId) then visible=true end
    local distance=if squared<=c.range*c.range then math.sqrt(squared) else math.huge
    if eligible and not flying and distance<=c.range and Relics.reaches(c,origin) and cachedCapacity(d.id,c.inv)>0 and (not target or distance<dist or (distance==dist and p.UserId<target.UserId)) then target,dist=p,distance end
   end
  end
  local current=magnets[id]
  if current then
   local c=active[current.player]
   if c and not flying and Inv.rewardEligible(d,current.player.UserId) and d.discardOwner~=current.player.UserId and c.layer==layer and Relics.reaches(c,origin) and cachedCapacity(d.id,c.inv)>0 then
    target=current.player; dist=(origin-c.pos).Magnitude
   else
    magnets[id]=nil; current=nil
    if visuals[id] then visuals[id]:SetAttribute("MagnetUser",0) end
   end
  end
  if not visible or unix<d.available then
   magnets[id]=nil; deleteVisual(id)
  else
   local model=visuals[id]
   if not model and spawned<12 then model=spawnDrop(id,d); spawned+=1 end
   if model then
    if target and not current then
     -- Set the timing first, then publish the target as the final change.
     local duration=math.clamp(dist/30,.12,.40)
     current={player=target,start=now,duration=duration}
     magnets[id]=current
     model:SetAttribute("MagnetStart",now)
     model:SetAttribute("MagnetDuration",duration)
     model:SetAttribute("MagnetUser",target.UserId)
    end
    if current and target and now>=current.start+current.duration then
     local c=active[target]
     if c and Inv.rewardEligible(d,target.UserId) and d.discardOwner~=target.UserId and c.layer==layer and Relics.reaches(c,origin) then
      local n=Inv.add(Items,c.inv,d.id,d.n)
      if n>0 then
       Relics.obtain(target,d.id)
       if c.range==36 then Relics.fx("rusty_magnet",c.pos) end
       if d.id=="fisher_book" then Achievements.claimBook(target) end
       d.n-=n; onDirty()
       changed[target]=changed[target] or {}
       changed[target][d.id]=(changed[target][d.id] or 0)+n
       local achievement=({wood="wood",stone="rock",coal="coal",red_berry="berry_collect",pressure_core="pressure_core",boar_tusk="tusk_collect",bee_stinger="stinger_collect",forest_core="forest_core",forest_heart="forest_heart",sacred_fruit="sacred_fruit_collect",ancestral_sword="ancestral_sword",ancestral_fists="ancestral_fists",tree_launcher="tree_launcher",wooden_stakes="wooden_stakes",rooter="rooter",autoseeder="autoseeder"})[d.id]; if achievement then Achievements.record(target,achievement,n) end
      end
      magnets[id]=nil
      if d.n==0 then drops[id]=nil; dropCount-=1; deleteVisual(id)
      else model:SetAttribute("MagnetUser",0) end
     end
    end
   end
  end
 end
 -- One inventory snapshot and one notice per player per tick, not per item.
 for p,loot in pairs(changed) do
  local inv=active[p].inv
  if p.Parent then
   remote:FireClient(p,"state",inv.slots,inv.selected,inv.revision,nil,inv.gear)
   remote:FireClient(p,"sfx","pickup")
   remote:FireClient(p,"pickupNames",loot)
  end
 end
end
local function motion(model,kind,base,axis,duration)
 local start=workspace:GetServerTimeNow()
 model:SetAttribute("MotionBase",base)
 model:SetAttribute("MotionAxis",axis)
 model:SetAttribute("MotionDuration",duration)
 model:SetAttribute("MotionStart",start)
 model:SetAttribute("MotionKind",kind)
 Tags:AddTag(model,EFFECT_TAG)
 if kind~="fall" then
  task.delay(duration+.1,function()
   if model.Parent and model:GetAttribute("MotionStart")==start and model:GetAttribute("MotionKind")==kind then Tags:RemoveTag(model,EFFECT_TAG) end
  end)
 end
end
local function findTree(hr,target)
 local p=hr.Position
 local forward=Vector3.new(hr.CFrame.LookVector.X,0,hr.CFrame.LookVector.Z)
 local best,bestScore,bestEntry
 local cx,cz=math.floor(p.X/64),math.floor(p.Z/64)
 local layer=currentContext().player:GetAttribute("WildsLayer"); local entries=if layer=="deep" then Deep.entries() elseif layer=="cave" then Caves.entries() else nil
 for x=cx-1,cx+1 do for z=cz-1,cz+1 do
  local entry=if entries then entries[x..":"..z] else Chunk.entry(x,z)
  if entry then
   for _,m in ipairs(entry.folder:GetChildren()) do
    if m:IsA("Model") and m.Name:sub(1,5)=="Tree_" and not m:GetAttribute("Falling") then
     local q=m:GetPivot().Position
     local delta=Vector3.new(q.X-p.X,0,q.Z-p.Z)
     local facing=if delta.Magnitude>.01 then forward:Dot(delta.Unit) else 1
     if delta.Magnitude<=(if m:GetAttribute("AncestralTree") then 13 else 9) and math.abs(q.Y-p.Y)<=9 and facing>-.15 then
      local score=delta.Magnitude+(1-facing)*3
      if m==target then score-=30 end
      if not bestScore or score<bestScore then best,bestScore,bestEntry=m,score,entry end
     end
    end
   end
  end
 end end
 if not best then return end
 local trunk=best:FindFirstChild("TrunkCollider") or best:FindFirstChild("Trunk") or best.PrimaryPart
 if not trunk then return end
 local ray=RaycastParams.new(); ray.FilterType=Enum.RaycastFilterType.Exclude; ray.FilterDescendantsInstances={currentContext().player.Character,dropFolder,fallFolder}; ray.IgnoreWater=true
 local aim=if best:GetAttribute("JungleTree") or best:GetAttribute("AncestralTree") then best:GetPivot().Position+Vector3.new(0,3,0) else trunk.Position
 local hit=workspace:Raycast(p,aim-p,ray)
 if hit and not hit.Instance:IsDescendantOf(best) then return end
 return best,bestEntry
end
local function alertHive(hive,entry,attacker)
 if not hive or not hive.Parent or not hive.PrimaryPart then return end
 local key="HiveSpent_"..hive.Name
 if Edits.resourceRemoved(entry.x,entry.z,key) then return end
 local cx,cz=entry.x,entry.z
 Bees.swarm(attacker,hive.PrimaryPart.Position,key,function()
  if Edits.removeResource(cx,cz,key) then onDirty() end
 end)
end
local function breakHive(hive,entry,attacker)
 if not hive or not hive.Parent or not hive.PrimaryPart or dropCount+1>MAX_DROPS then return false end
 if not Edits.removeResource(entry.x,entry.z,hive.Name) then return false end
 local at=hive.PrimaryPart.Position
 alertHive(hive,entry,attacker)
 hive:Destroy(); addDrop(Http:GenerateGUID(false),"honey",Random.new():NextInteger(3,5),Vector3.new(at.X,ground(at.X,at.Z)+.7,at.Z),os.time())
 Achievements.record(attacker,"hive_break"); onDirty(); return true
end
local function impact(tree,entry,hr)
 if not tree.Parent or tree:GetAttribute("Falling") then return end
 local id=tree.Name
 local stage=tree:GetAttribute("PlantedStage")
 if stage and stage<20 then message("A árvore ainda está crescendo."); return end
 local def=selected()
 local ancestral=tree:GetAttribute("AncestralTree")==true
 local jungle=tree:GetAttribute("JungleTree")==true; local hp=tree:GetAttribute("TreeHealth") or 10
 if jungle then alertHive(entry.folder:FindFirstChild("Hive_"..id),entry,currentContext().player) end
 if ancestral and (not def or def.model~="iron_axe") then message("Árvore Ancestral: exige machado de ferro."); return end
 if jungle and (not def or def.model~="iron_axe") then message("Árvore da Selva: exige machado de ferro."); return end
 local n=(damage[id] or 0)+(def and def.power or 1)
 damage[id]=n; tree:SetAttribute("HitsRemaining",math.max(0,hp-n))
 remote:FireClient(currentContext().player,"hit",tree,math.max(0,hp-n))
 remote:FireAllClients("sfx","woodHit",tree:GetPivot().Position,nil,hr.Position)
 if n<hp then
  local original=tree:GetPivot()
  local p=original.Position
  local d=Vector3.new(p.X-hr.Position.X,0,p.Z-hr.Position.Z)
  local dir=if d.Magnitude>.01 then d.Unit else Vector3.xAxis
  motion(tree,"shake",original,Vector3.yAxis:Cross(dir),.32)
  return
 end
 if dropCount+(if jungle then 5 else 3)>MAX_DROPS then
  damage[id]=hp-1; tree:SetAttribute("HitsRemaining",1)
  message("Há muitos itens no chão. Recolha os recursos antes de continuar."); return
 end
 local base=tree:GetPivot()
 local q=base.Position
 local delta=Vector3.new(q.X-hr.Position.X,0,q.Z-hr.Position.Z)
 local dir=if delta.Magnitude>.1 then delta.Unit else Vector3.new(1,0,0)
 local dropsTotal=if jungle then Random.new():NextInteger(18,28) else Random.new():NextInteger(5,10)
 if tree:GetAttribute("GroveTree") then
  if not Minerals.mine(tree) then return end
  damage[id]=nil
  addDrop(id.."_wood","wood",dropsTotal+Relics.bonus(currentContext(),q),q+Vector3.yAxis,os.time())
  tree:Destroy(); onDirty()
  remote:FireAllClients("sfx","woodBreak",q)
  return
 end
 if ancestral then
  if not Edits.removeResource(entry.x,entry.z,id) then return end
  require(script.Parent.MapSites).ancestral(id,nil)
  Achievements.record(currentContext().player,"ancestral_fell")
  local at=q+dir*6
  local floor=Vector3.new(at.X,ground(at.X,at.Z)+.7,at.Z)
  addDrop(id.."_ancestral","ancestral_wood",Random.new():NextInteger(16,24),floor,os.time()+3)
  addDrop(id.."_core","forest_core",1,floor+Vector3.new(1.4,0,0),os.time()+3)
  damage[id]=nil; tree:SetAttribute("Falling",true); tree.Parent=fallFolder
  for _,part in ipairs(tree:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide=false; part.CanQuery=false end end
  onDirty(); motion(tree,"fall",base,Vector3.yAxis:Cross(dir),4.8)
 remote:FireAllClients("sfx","woodBreak",base.Position)
 task.delay(.55,function() remote:FireAllClients("sfx","treeFall",base.Position) end)
  task.delay(5,function() if tree.Parent then tree:Destroy() end end)
  return -- no stump or seed, even after reloading
 end
 -- Record felling and all drops before any yielding, so shutdown cannot duplicate the tree.
 if not Edits.fell(entry.x,entry.z,id,{q.X,q.Y,q.Z}) then return end
 if not stage and not tree:GetAttribute("PlantedTree") and not id:lower():find("tree_p_",1,true) then dropsTotal+=Relics.bonus(currentContext(),q) end
 Edits.stump(entry.folder,id,{q.X,q.Y,q.Z})
 for i=1,3 do
  local amount=math.floor(dropsTotal/3)+(if i<=dropsTotal%3 then 1 else 0)
  local x,z=q.X+dir.X*(2+i*2)+(-dir.Z)*(i-2)*1.8,q.Z+dir.Z*(2+i*2)+dir.X*(i-2)*1.8
  addDrop(id.."_wood_"..i,"wood",amount,Vector3.new(x,ground(x,z)+.6,z),os.time()+5)
 end
 damage[id]=nil
 tree:SetAttribute("Falling",true); tree.Parent=fallFolder
 for _,part in ipairs(tree:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide=false; part.CanQuery=false end end
 onDirty()
 motion(tree,"fall",base,Vector3.yAxis:Cross(dir),4.8)
 remote:FireAllClients("sfx","woodBreak",base.Position)
 task.delay(.55,function() remote:FireAllClients("sfx","treeFall",base.Position) end)
 task.delay(5,function() if tree.Parent then tree:Destroy() end end)
 Achievements.record(currentContext().player,"tree")
 if jungle then
  Achievements.record(currentContext().player,"jungle_tree")
  Creatures.hostFelled(tree,entry.x,entry.z,currentContext().player)
  local hive=entry.folder:FindFirstChild("Hive_"..id); if hive then breakHive(hive,entry,currentContext().player) end
 end
end
local function findOre(hr,target)
 local p=hr.Position; local best,score,bestAim
 local cx,cz=math.floor(p.X/64),math.floor(p.Z/64)
 local layer=currentContext().player:GetAttribute("WildsLayer"); local entries=if layer=="deep" then Deep.entries() elseif layer=="cave" then Caves.entries() else nil
 for x=cx-1,cx+1 do for z=cz-1,cz+1 do
  local e=if entries then entries[x..":"..z] else Chunk.entry(x,z)
  if e then for _,m in ipairs(e.folder:GetChildren()) do
   if m:IsA("Model") and Ore.Defs[m:GetAttribute("OreKind") or ""] and m.PrimaryPart then
    local aim=m.PrimaryPart.Position
    if m:GetAttribute("OreKind")=="abissalite" or m:GetAttribute("OreKind")=="ruby" then
     local bestDist=(aim-p).Magnitude
     for _,part in ipairs(m:GetChildren()) do if part:IsA("BasePart") then
      local q=part.CFrame:PointToObjectSpace(p); local half=part.Size*.5
      local at=part.CFrame:PointToWorldSpace(Vector3.new(math.clamp(q.X,-half.X,half.X),math.clamp(q.Y,-half.Y,half.Y),math.clamp(q.Z,-half.Z,half.Z)))
      local dist=(at-p).Magnitude; if dist<bestDist then aim=at; bestDist=dist end
     end end
    end
    local delta=aim-p
    local d=delta.Magnitude
    if d<=10 and (m==target or (d>.01 and hr.CFrame.LookVector:Dot(delta.Unit)>-.15)) then
     local v=d-(if m==target then 20 else 0)
     if not score or v<score then best,score,bestAim=m,v,aim end
    end
   end
  end end
 end end
 if not best then return end
 local ray=RaycastParams.new(); ray.FilterType=Enum.RaycastFilterType.Exclude; ray.FilterDescendantsInstances={currentContext().player.Character,dropFolder,fallFolder}; ray.IgnoreWater=true
 local hit=workspace:Raycast(p,bestAim-p,ray)
 if hit and not hit.Instance:IsDescendantOf(best) then return nil end
 return best
end
local function mine(m,def)
 local kind=m:GetAttribute("OreKind")
 local rule=Ore.Defs[kind]
 if not rule then return end
 if (kind=="abissalite" or kind=="ruby") and (def.power or 0)<3 then message(Items.Definitions[kind].name..": necessita de uma picareta de força 30% ou superior."); return end
 if kind=="deep_gate" and (def.power or 0)<3 then message("Rocha resistente: necessita de uma picareta de força 30% ou superior."); return end
 if kind~="deep_gate" and kind~="abissalite" and kind~="ruby" and (def.tier or 0)<rule.tier then message("Necessita de uma picareta de pedra ou superior."); return end
 local id=m.Name
 local left=math.max(0,rule.hp-(damage[id] or 0)-(def.power or 1))
 if kind~="deep_gate" and left==0 and dropCount+2>MAX_DROPS then message("Recolha os recursos no chão."); return end
 damage[id]=rule.hp-left
 m:SetAttribute("HitsRemaining",left)
 remote:FireClient(currentContext().player,"hit",m,left)
 local soundAt=m:GetPivot().Position
 local miner=root()
 local crystal=kind=="abissalite" or kind=="ruby" or kind=="manekita"
 local metal=kind=="iron_ore"
 if left>0 or not crystal then remote:FireAllClients("sfx",if crystal then "crystalHit" elseif metal then "oreHit" else "stoneHit",soundAt,kind,miner and miner.Position) end
 if left==0 then remote:FireAllClients("sfx",if crystal then "crystalBreak" elseif metal then "oreBreak" else "stoneBreak",soundAt,kind,miner and miner.Position) end
 if left>0 then
  motion(m,"ore",m:GetPivot(),Vector3.xAxis,.18)
  return
 end
 if kind=="deep_gate" then
  if Deep.breakGate(m,def.power) then damage[id]=nil; Achievements.record(currentContext().player,"deep_break"); message("Passagem profunda liberada!"); onDirty() end
  return
 end
 if kind=="abissalite" or kind=="ruby" then
  local at=Deep.mineCrystal(m,def.power)
  if at then damage[id]=nil; addDrop(id.."_crystal",kind,Random.new():NextInteger(rule.min,rule.max)+Relics.bonus(currentContext(),at),at,os.time()); Achievements.record(currentContext().player,if kind=="ruby" then "ruby_mine" else "abissalite_mine"); if kind=="abissalite" then Achievements.record(currentContext().player,"deep_crystal") end; onDirty() end
  return
 end
 if not Minerals.mine(m) then return end
 if kind=="iron_ore" then Achievements.record(currentContext().player,"iron") end
 local p=m:GetPivot().Position+Vector3.new(0,1,0)
 local rng=Random.new()
 addDrop(id.."_ore",kind,rng:NextInteger(rule.min,rule.max)+(if kind=="fossil" then 0 else Relics.bonus(currentContext(),p)),p,os.time())
 if kind~="stone" and kind~="fossil" then addDrop(id.."_stone","stone",1,p+Vector3.new(.5,0,0),os.time()) end
 damage[id]=nil; m:Destroy(); onDirty()
end
local arrows={}
local function tickArrows(dt)
 for i=#arrows,1,-1 do
  local a=arrows[i]; a.life-=dt
  local delta=a.v*dt+Vector3.new(0,-a.gravity*.5*dt*dt,0)
  local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={a.char,a.model}; q.IgnoreWater=true
  local hit=workspace:Spherecast(a.pos,.38,delta,q)
  if hit then
   local node=hit.Instance; local mob,other
   while node and node~=workspace do if node:IsA("Model") then if Creatures.targets()[node] then mob=node; break end; other=game:GetService("Players"):GetPlayerFromCharacter(node); if other then break end end; node=node.Parent end
   if a.p.Parent then
    if mob then local e=Creatures.targets()[mob]; if e and e.layer==a.layer and e.hp>0 then local before=e.hp; if Creatures.hit(mob,a.damage,a.origin,a.p,a.weapon) then Achievements.record(a.p,"bow_hit"); if a.ammo=="arrow_abissalite" then Achievements.record(a.p,"abissalite_arrow_hit") end; remote:FireAllClients("combatHits",{{at=hit.Position,amount=math.min(before,a.damage),dead=before<=a.damage,kind=e.kind}},a.p.UserId) end end
    elseif other and other~=a.p and workspace:GetAttribute("WorldMode")=="PvP" and other:GetAttribute("WildsLayer")==a.layer and not other:GetAttribute("WildsTransition") then
     local ch=other.Character; local hum=ch and ch:FindFirstChildOfClass("Humanoid"); if hum and hum.Health>0 and other:GetAttribute("WildsGameMode")~="free" then local before=hum.Health; Combat.profileImpact(hum,a.damage,a.pos,"arrow",a.v); if hum.Health<before then if a.weapon=="glacial_bow" then ch:SetAttribute("WildsFrostUntil",workspace:GetServerTimeNow()+.5) end; Achievements.record(a.p,"bow_hit"); if a.ammo=="arrow_abissalite" then Achievements.record(a.p,"abissalite_arrow_hit") end; remote:FireAllClients("combatHits",{{at=hit.Position,amount=before-hum.Health,dead=hum.Health<=0,kind="player"}},a.p.UserId) end; if hum.Health<=0 then Achievements.record(a.p,"pvp") end end
    end
   end
  end
  if hit or a.life<=0 then a.model:Destroy(); table.remove(arrows,i) else a.pos+=delta; a.v+=Vector3.new(0,-a.gravity*dt,0); if a.v.Magnitude>.01 then a.model:PivotTo(CFrame.lookAt(a.pos,a.pos+a.v)) end end
 end
end
local function consumeAmmo(p,id)
 if Inv.amount(currentContext().inventory,id)<1 then return false end
 local c=p.Character; local chance=c and c:GetAttribute("WildsAmmoSave") or 0
 if Items.sparesAmmo(chance,math.random()) then return true end
 return Inv.consume(currentContext().inventory,id,1)
end
-- Select once on release. Never redirect a projectile after launch.
local function rangerAim(p,start,dir,target,speed,gravity)
 local layer=p:GetAttribute("WildsLayer") or "surface"
 local q=RaycastParams.new()
 q.FilterDescendantsInstances={p.Character,workspace:FindFirstChild("WildsCreatures")}
 q.IgnoreWater=true; q.RespectCanCollide=true
 local best,score=dir,math.huge
 for model,e in pairs(Creatures.targets()) do
  if e.layer~=layer or e.hp<=0 or e.invulnerable or not e.root or not e.root.Parent or not e.root.CanQuery then continue end
  local delta=Creatures.aimPoint(e,start)-start
  local d=delta.Magnitude
  if d<.1 or d>170 then continue end
  local dot=delta.Unit:Dot(dir)
  local direct=model==target
  if dot<(if direct then .88 elseif d<15 then .955 else .992) then continue end
  local cost=if direct then -1 else (1-dot)*100+d*.001
  if cost>=score or workspace:Raycast(start,delta,q) then continue end
  local t=Combat.flightTime(d,delta.Y,speed,gravity)
  if t then best=(delta+Vector3.yAxis*(.5*gravity*t*t)).Unit; score=cost end
 end
 return best
end
local function fireBow(target,aim,preferred)
 local p=currentContext().player; local c=p.Character; local hr=root(); local def,slot=selected(); if not hr or not c or not def or not def.ranged or #arrows>=100 then return end
 local factor=attackFactor(p)*(c:GetAttribute("WildsBowRate") or 1)
 local ammo=if type(preferred)=="string" and Items.bowDamage(slot.id,preferred) and Inv.amount(currentContext().inventory,preferred)>0 then preferred else nil
 if not ammo then for _,id in ipairs(Items.Arrows) do if Inv.amount(currentContext().inventory,id)>0 then ammo=id; break end end end
 if not ammo then message("Sem flechas."); return end
 local cfg=Items.bowConfig(ammo,slot.id); if os.clock()-currentContext().lastAttack<cfg.Cooldown/factor then return end
 if typeof(aim)~="Vector3" or aim.X~=aim.X or aim.Y~=aim.Y or aim.Z~=aim.Z or aim.Magnitude<.1 or aim.Magnitude>2 then return end
 local dir=aim.Unit; local layer=p:GetAttribute("WildsLayer") or "surface"; local bow=slot.id; local delayTime=cfg.Draw/factor
 local ctx=contexts[p]
 if def.crossbow then
  local loaded=ctx.crossbow
  if loaded and (loaded.char~=c or loaded.layer~=layer or Inv.amount(currentContext().inventory,loaded.ammo)<1) then ctx.crossbow=nil; loaded=nil; c:SetAttribute("WildsCrossbowReadyAt",nil); c:SetAttribute("WildsCrossbowLoadAt",nil) end
  if not loaded then
   local stamp=workspace:GetServerTimeNow(); ctx.crossbow={char=c,layer=layer,ammo=ammo,ready=stamp+delayTime}
   c:SetAttribute("WildsBowAmmo",ammo); c:SetAttribute("WildsCrossbowLoadAt",stamp); c:SetAttribute("WildsCrossbowReadyAt",stamp+delayTime); currentContext().lastAttack=os.clock(); return
  end
  if workspace:GetServerTimeNow()<loaded.ready then return end
  ammo=loaded.ammo; cfg=Items.bowConfig(ammo,bow); delayTime=0; ctx.crossbow=nil
  c:SetAttribute("WildsCrossbowReadyAt",nil); c:SetAttribute("WildsCrossbowLoadAt",nil); c:SetAttribute("WildsCrossbowAim",dir); c:SetAttribute("WildsCrossbowFireAt",workspace:GetServerTimeNow())
 else
  c:SetAttribute("WildsBowAmmo",ammo); c:SetAttribute("WildsBowDuration",delayTime); c:SetAttribute("WildsBowAim",dir); c:SetAttribute("WildsBowAt",workspace:GetServerTimeNow())
 end
 currentContext().lastAttack=os.clock()
 task.delay(delayTime,function()
  if not selectPlayer(p) or not usable() or p.Character~=c or p:GetAttribute("WildsTransition") or (p:GetAttribute("WildsLayer") or "surface")~=layer then return end
  local _,current=selected(); local now=root(); if not now or not current or current.id~=bow or #arrows+(if bow=="glacial_bow" then 3 else 1)>100 or not consumeAmmo(p,ammo) then return end
  local start=now.Position+Vector3.new(0,1.1,0)
  remote:FireAllClients("sfx","bow",start)
  local shoot=rangerAim(p,start,dir,target,cfg.Speed,cfg.Gravity)
  if typeof(target)=="Instance" and target:IsA("Model") and game:GetService("Players"):GetPlayerFromCharacter(target) then
   local part=target:FindFirstChild("HumanoidRootPart")
   if part then
    local delta=part.Position-start
    if delta.Magnitude>1 and delta.Magnitude<=170 and delta.Unit:Dot(dir)>.88 then shoot=delta.Unit end
   end
  end
  local count=if bow=="glacial_bow" then 3 else 1
  local axis=shoot
  for i=1,count do
   shoot=CFrame.Angles(0,math.rad(3.5*(i-(count+1)/2)),0)*axis
   local model=Models.make(ammo); model.Name="FlyingArrow"; model:PivotTo(CFrame.lookAt(start,start+shoot)); model.Parent=workspace
   if bow=="glacial_bow" then
    local pp=model.PrimaryPart
    local a,b=Instance.new("Attachment",pp),Instance.new("Attachment",pp)
    a.Position=Vector3.new(0,.11,0); b.Position=-a.Position
    local trail=Instance.new("Trail")
    trail.Attachment0=a; trail.Attachment1=b; trail.FaceCamera=true
    trail.Color=ColorSequence.new(Color3.fromHex("EAFFFF"),Color3.fromHex("4596F9"))
    trail.WidthScale=NumberSequence.new(1,0); trail.Transparency=NumberSequence.new(.07,1)
    trail.LightEmission=.82; trail.Lifetime=.16; trail.Parent=pp
   elseif ammo=="arrow_abissalite" then local pp=model.PrimaryPart; local a=Instance.new("Attachment"); a.Position=Vector3.new(0,.12,0); a.Parent=pp; local b=Instance.new("Attachment"); b.Position=Vector3.new(0,-.12,0); b.Parent=pp; local t=Instance.new("Trail"); t.Attachment0=a; t.Attachment1=b; t.Color=ColorSequence.new(Color3.fromRGB(92,223,255),Color3.fromRGB(244,90,220)); t.LightEmission=1; t.Lifetime=.24; t.FaceCamera=true; t.WidthScale=NumberSequence.new(1,0); t.Transparency=NumberSequence.new(0,1); t.Parent=pp end
   table.insert(arrows,{p=p,char=c,layer=layer,model=model,origin=start,pos=start,v=shoot*cfg.Speed,life=cfg.Life,gravity=cfg.Gravity,ammo=ammo,weapon=bow,damage=Items.bowDamage(bow,ammo)/count})
  end
  Achievements.record(p,"bow_shot"); if bow=="wood_crossbow" then Achievements.record(p,"crossbow_shot") end; onDirty(); send()
 end)
end
local orbs={}
local function manaUpdate(p,ctx)
 local amount=math.floor((ctx.mana or Items.Magic.Max)*10+.5)/10
 if p:GetAttribute("WildsMana")~=amount then p:SetAttribute("WildsMana",amount) end
 if p:GetAttribute("WildsManaUnlocked")~= (ctx.manaUnlocked==true) then p:SetAttribute("WildsManaUnlocked",ctx.manaUnlocked==true) end
end
local function magicBurst(at,crystal,unstable,luminous)
 local p=Instance.new("Part"); p.Name=if crystal then "CrystalSlashBurst" else "RubyBurst"; p.Shape=Enum.PartType.Ball; p.Size=Vector3.one*.75; p.Position=at; p.Material=Enum.Material.Neon; p.Color=if luminous then Color3.fromRGB(91,205,255) elseif unstable then Color3.fromRGB(145,208,239) elseif crystal then Color3.fromRGB(128,225,255) else Color3.fromRGB(255,82,146); p.Anchored=true; p.CanQuery=false; p.CanCollide=false; p.CanTouch=false; p.CastShadow=false; p.Parent=workspace
 game:GetService("TweenService"):Create(p,TweenInfo.new(.24),{Size=Vector3.one*(if luminous then 3.4 elseif unstable then 2.1 elseif crystal then 2.4 else 6),Transparency=1}):Play(); game:GetService("Debris"):AddItem(p,.27)
end
-- Unstable mana follows a smooth irregular curve; acquire only forward, visible monsters.
local function steerMana(a,dt,cfg)
 a.age+=dt
 if a.age>=(a.scanAt or 0) then
  a.scanAt=a.age+.15; local best,score=nil,math.huge
  for model,e in pairs(Creatures.targets()) do
   if e.hp<=0 or e.invulnerable or e.layer~=a.layer or e.kind=="hare" or e.kind=="penguin" then continue end
   local delta=Creatures.aimPoint(e,a.pos)-a.pos; local dist=delta.Magnitude
   if dist>.1 and dist<=math.min(cfg.Search,a.remaining+2) and delta.Unit:Dot(a.heading)>=cfg.Cone then
    local value=dist+(1-delta.Unit:Dot(a.heading))*14
    if value<score then
     local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={a.char,a.model,workspace:FindFirstChild("WildsCreatures")}; q.RespectCanCollide=true; q.IgnoreWater=true
     if not workspace:Raycast(a.pos,delta,q) then best,score=model,value end
    end
   end
  end
  a.lock=best
 end
 local target=a.lock and Creatures.targets()[a.lock]
 if target and target.hp>0 and target.root.Parent then
  local delta=Creatures.aimPoint(target,a.pos)-a.pos
  if delta.Magnitude>.1 then
   local desired=delta.Unit
   local alpha=math.min(1,cfg.Turn*dt)
   local next=a.heading:Lerp(desired,alpha)
   if next.Magnitude>.01 then a.heading=next.Unit end
  end
 end
 local right=a.heading:Cross(Vector3.yAxis); if right.Magnitude<.01 then right=Vector3.xAxis else right=right.Unit end
 local up=right:Cross(a.heading).Unit
 local near=if target then math.clamp((target.root.Position-a.pos).Magnitude/8,.22,1) else 1
 local t=a.age; local k=a.seed
 local wiggle=right*(math.sin(t*12+k)+.42*math.sin(t*23+k*2))+up*(.72*math.sin(t*16+k*.7)+.25*math.cos(t*27+k))
 a.dir=(a.heading+wiggle*cfg.Wobble*near).Unit
end
local function tickOrbs(dt)
 for i=#orbs,1,-1 do
  local a=orbs[i]; local crystal=a.weapon=="abissalite_sword"; local unstable=a.weapon=="improvised_staff"; local cfg=if crystal then Items.CrystalSlash else Items.magicConfig(a.weapon); if unstable then steerMana(a,dt,cfg) end; local step=math.min(a.remaining,cfg.Speed*dt); local finish=false
  local pos=a.pos; local left=step
  if not a.p.Parent or a.p.Character~=a.char or (a.p:GetAttribute("WildsLayer") or "surface")~=a.layer or a.p:GetAttribute("WildsTransition") then finish=true end
  for cast=1,4 do
   if finish or left<=.001 then break end
   local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances=a.exclude; q.IgnoreWater=true
   local hit=workspace:Spherecast(pos,if crystal or unstable then cfg.Radius else .52,a.dir*left,q)
   if not hit then pos+=a.dir*left; left=0; break end
   local node=hit.Instance; local mob,other
   while node and node~=workspace do
    if node:IsA("Model") then if Creatures.targets()[node] then mob=node; break end; other=game:GetService("Players"):GetPlayerFromCharacter(node); if other then break end end
    node=node.Parent
   end
   local model=mob or (other and other.Character); local amount,dead,kind=0,false,nil
   if mob then
    local e=Creatures.targets()[mob]
    if e and e.layer==a.layer and e.hp>0 then local before=e.hp; if Creatures.hit(mob,a.damage,a.origin,a.p,a.weapon) then amount=math.min(before,a.damage); dead=before<=a.damage; kind=e.kind end end
   elseif other and other~=a.p and workspace:GetAttribute("WorldMode")=="PvP" and other:GetAttribute("WildsLayer")==a.layer and other:GetAttribute("WildsGameMode")~="free" and not other:GetAttribute("WildsTransition") then
    local h=model and model:FindFirstChildOfClass("Humanoid")
    if h and h.Health>0 then local before=h.Health; Combat.profileImpact(h,a.damage,pos,if crystal then "slash" else "magic",a.dir); amount=before-h.Health; dead=h.Health<=0; kind="player"; if dead and amount>0 then Achievements.record(a.p,"pvp") end end
   end
   pos=hit.Position
   if amount>0 then
    a.hits+=1; if not crystal and a.weapon~="abyss_staff" then Achievements.record(a.p,"magic_hit"); if a.hits>=2 then Achievements.record(a.p,"magic_pierce") end end
    remote:FireAllClients("combatHits",{{at=hit.Position,amount=amount,dead=dead,kind=kind}},a.p.UserId)
    if a.weapon=="glow_staff" or a.hits>=cfg.Pierce then finish=true; break end
   end
   if model then table.insert(a.exclude,model); left=math.max(0,left-hit.Distance-.08); pos+=a.dir*.08
   else finish=true; break end
  end
  a.remaining-=step; a.pos=pos
  if crystal then a.model:PivotTo(CFrame.lookAt(pos,pos+a.dir)*CFrame.Angles(0,0,a.tilt)) else a.model:PivotTo(CFrame.new(pos)) end
  if finish or a.remaining<=.001 then
   if a.weapon~="frost_staff" and a.weapon~="abyss_staff" and (not crystal or a.hits>0) then magicBurst(pos,crystal,unstable,a.weapon=="glow_staff") end
   a.model:Destroy(); table.remove(orbs,i)
  end
 end
end
-- Compact crystal crescent using the existing swept projectile solver.
local function castCrystalSlash(p,c,origin,dir,side)
 if #orbs>=60 then return end
 local cfg=Items.CrystalSlash
 local tilt=if side==1 then .38 else -.38
 local m=Instance.new("Model"); m.Name="AbissaliteSlash"
 local pivot=Instance.new("Part"); pivot.Name="Pivot"; pivot.Size=Vector3.one*.1; pivot.Transparency=1; pivot.Anchored=true; pivot.CanCollide=false; pivot.CanQuery=false; pivot.CanTouch=false; pivot.CastShadow=false; pivot.Parent=m; m.PrimaryPart=pivot
 local function attachment(x,z,angle)
  local a=Instance.new("Attachment"); a.CFrame=CFrame.new(x,0,z)*CFrame.Angles(0,angle,0); a.Parent=pivot; return a
 end
 local left=attachment(-1.7,.65,.52)
 local mid=attachment(0,-.34,0)
 local right=attachment(1.7,.65,-.52)
 local function stroke(a,b,w0,w1,glow)
  local beam=Instance.new("Beam"); beam.Attachment0=a; beam.Attachment1=b; beam.FaceCamera=true; beam.Segments=7; beam.LightEmission=1
  beam.CurveSize0=.65; beam.CurveSize1=.65
  beam.Width0=w0; beam.Width1=w1
  beam.Color=if glow then ColorSequence.new(Color3.fromRGB(185,91,255),Color3.fromRGB(93,225,255)) else ColorSequence.new(Color3.fromRGB(242,216,255),Color3.fromRGB(178,246,255))
  beam.Transparency=NumberSequence.new(if glow then .34 else .07); beam.Parent=pivot
 end
 for _,glow in ipairs({true,false}) do
  local width=if glow then .65 else .20
  stroke(left,mid,.04,width,glow); stroke(mid,right,width,.04,glow)
 end
 m:PivotTo(CFrame.lookAt(origin,origin+dir)*CFrame.Angles(0,0,tilt)); m.Parent=workspace
 table.insert(orbs,{p=p,char=c,layer=p:GetAttribute("WildsLayer") or "surface",model=m,origin=origin,pos=origin,dir=dir,remaining=cfg.Range,hits=0,damage=cfg.Damage,weapon="abissalite_sword",exclude={c,m},tilt=tilt})
 remote:FireAllClients("sfx","crystalSlash",origin)
end
local function castMagic(aim)
 local p=currentContext().player; local ctx=contexts[p]; local hr=root(); local c=p.Character; local def,slot=selected()
 if not hr or not c or not def or not def.magic or #orbs+(if slot.id=="glow_staff" then 3 else 1)>60 then return end
 if typeof(aim)~="Vector3" or aim.X~=aim.X or aim.Y~=aim.Y or aim.Z~=aim.Z or aim.Magnitude<.1 or aim.Magnitude>2 then return end
 local weapon=slot.id; local unstable=weapon=="improvised_staff"; local cfg=Items.magicConfig(weapon)
 if os.clock()-currentContext().lastAttack<(if weapon=="frost_staff" then (cfg.Interval/useFactor(p)-.025)/mealFactor(contexts[p]) else cfg.Interval/attackFactor(currentContext().player)) then return end
 ctx.mana=ctx.mana or Items.Magic.Max; ctx.manaUnlocked=true
 if ctx.mana<cfg.Cost then message("Mana insuficiente."); return end
 ctx.mana-=cfg.Cost; ctx.manaSpent=os.clock(); currentContext().lastAttack=os.clock(); manaUpdate(p,ctx)
 local dir=aim.Unit; local pos=hr.Position+Vector3.new(0,1.1,0)
 if weapon=="frost_staff" then
  Proto.projectile(orbs,p,c,pos,dir,weapon,def.damage); c:SetAttribute("WildsMagicAim",dir); c:SetAttribute("WildsMagicAt",workspace:GetServerTimeNow()); return
 end
 remote:FireAllClients("sfx","magic",pos)
 local m=Instance.new("Model"); m.Name=if unstable then "UnstableMana" else "RubyOrb"
 local core=Instance.new("Part"); core.Name="Core"; core.Shape=Enum.PartType.Ball; core.Size=Vector3.one*(if unstable then .54 else 1); core.Color=if unstable then Color3.fromRGB(179,225,247) else Color3.fromRGB(255,178,219); core.Material=Enum.Material.Neon; core.Anchored=true; core.CanCollide=false; core.CanTouch=false; core.CanQuery=false; core.CastShadow=false; core.Parent=m; m.PrimaryPart=core
 local shell=core:Clone(); shell.Name="RubyAura"; shell.Size=Vector3.one*(if unstable then .90 else 1.55); shell.Color=if unstable then Color3.fromRGB(73,150,199) else Color3.fromRGB(238,42,101); shell.Transparency=.50; shell.Parent=m
 local a=Instance.new("Attachment"); a.Position=Vector3.new(0,.45,0); a.Parent=core; local b=Instance.new("Attachment"); b.Position=Vector3.new(0,-.45,0); b.Parent=core
 local trail=Instance.new("Trail"); trail.Attachment0=a; trail.Attachment1=b; trail.Color=if unstable then ColorSequence.new(Color3.fromRGB(187,232,250),Color3.fromRGB(73,150,199)) else ColorSequence.new(Color3.fromRGB(255,175,216),Color3.fromRGB(222,40,108)); trail.Lifetime=if unstable then .23 else .32; trail.FaceCamera=true; trail.LightEmission=1; trail.WidthScale=NumberSequence.new(1,0); trail.Transparency=NumberSequence.new(.1,1); trail.Parent=core
 local light=Instance.new("PointLight"); light.Color=if unstable then Color3.fromRGB(117,185,225) else Color3.fromRGB(255,74,134); light.Range=if unstable then 5 else 12; light.Brightness=if unstable then .45 else 1.5; light.Parent=core
 if weapon=="glow_staff" then
  m.Name="LagoonPearl"; core.Size=Vector3.one*.68
  shell.Transparency=.58; shell.Size=Vector3.one*1.18
  trail.Lifetime=.19
  core.Color=Color3.fromHex("DDFBFF"); shell.Color=Color3.fromHex("268AFF")
  trail.Color=ColorSequence.new(core.Color,shell.Color)
  a.Position=Vector3.xAxis*.34; b.Position=-a.Position
  light.Color=shell.Color; light.Brightness=.83; light.Range=8
  local q=RaycastParams.new(); q.FilterDescendantsInstances={c}; q.IgnoreWater=true
  local hit=workspace:Raycast(pos,dir*cfg.Range,q)
  local target=if hit then hit.Position else pos+dir*cfg.Range
  local node=hit and hit.Instance:FindFirstAncestorOfClass("Model")
  if node and (Creatures.targets()[node] or game.Players:GetPlayerFromCharacter(node)) then
   target=node:GetPivot().Position
  else node=nil end
  q.RespectCanCollide=true
  q.FilterDescendantsInstances={c,workspace:FindFirstChild("WildsCreatures") or c,node or c}
  for i=1,3 do
   local theta=i*math.pi*2/3
   local up=Vector3.new(math.cos(theta)*3,18+3*i,math.sin(theta)*3)
   local roof=workspace:Raycast(target,up,q)
   local start=target+up.Unit*(if roof then math.max(.1,roof.Distance-.65) else up.Magnitude)
   local orb=if i<3 then m:Clone() else m
   orb:PivotTo(CFrame.new(start)); orb.Parent=workspace
   table.insert(orbs,{p=p,char=c,layer=p:GetAttribute("WildsLayer") or "surface",model=orb,origin=pos,pos=start,dir=-up.Unit,remaining=(target-start).Magnitude+3,hits=0,damage=def.damage*1.5/3,weapon=weapon,exclude={c,orb}})
  end
  c:SetAttribute("WildsMagicAim",dir); c:SetAttribute("WildsMagicAt",workspace:GetServerTimeNow())
  return
 end
 m:PivotTo(CFrame.new(pos)); m.Parent=workspace
 c:SetAttribute("WildsMagicAim",dir); c:SetAttribute("WildsMagicAt",workspace:GetServerTimeNow())
 table.insert(orbs,{p=p,char=c,layer=p:GetAttribute("WildsLayer") or "surface",model=m,origin=pos,pos=pos,dir=dir,remaining=cfg.Range,hits=0,damage=def.damage,weapon=weapon,exclude={c,m},heading=dir,age=0,seed=Random.new():NextNumber(0,6.28)})
end
local waves={}
-- Ship only the contact time and origin. Nearby clients draw the wave while
-- the server continues to resolve the original wave at its original speed.
local function groundEffect(center,ancestral,weapon)
 remote:FireAllClients("sfx","heavy",center,workspace:GetServerTimeNow(),ancestral==true,weapon)
end
local function waveVisible(w,at,target)
 local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={w.char,workspace:FindFirstChild("WildsCreatures") or w.char}; q.IgnoreWater=true; q.RespectCanCollide=true
 local from=w.center+Vector3.new(0,1.8,0)
 local hit=workspace:Raycast(from,at-from,q)
 return not hit or (target and hit.Instance:IsDescendantOf(target))
end
local function tickWaves(dt)
 for i=#waves,1,-1 do
  local w=waves[i]; w.age+=dt
  local cfg=Items.maulConfig(w.weapon); local radius=cfg.DirectRadius+(cfg.Radius-cfg.DirectRadius)*math.clamp(w.age/cfg.WaveTime,0,1)
  local hits={}
  local function eligible(at,key,target,extent)
   if w.hit[key] or math.abs(at.Y-w.center.Y)>9 then return nil end
   local dist=math.max(0,Vector3.new(at.X-w.center.X,0,at.Z-w.center.Z).Magnitude-(extent or 0))
   if dist>radius or not waveVisible(w,at,target) then return nil end
   w.hit[key]=true; return Items.smasherDamage(Items.maulDamage(dist,cfg),w.weapon,w.factor)
  end
  if w.p.Parent then
   for m,e in pairs(Creatures.targets()) do
    if e.hp>0 and e.layer==w.layer then
     local at=Creatures.aimPoint(e,w.center); local damage=eligible(at,m,m,if e.kind=="forest_king" then 0 else math.min(e.root.Size.X,e.root.Size.Z)*.35)
     if damage==0 and w.weapon=="stone_maul" then Creatures.repel(m,w.center) elseif damage and damage>0 then local before=e.hp; if Creatures.hit(m,damage,w.center,w.p,w.weapon or "abissalite_maul") then table.insert(hits,{at=at,amount=math.min(before,damage),dead=before<=damage,kind=e.kind}); if w.weapon=="abissalite_maul" and math.abs(damage-Items.Maul.WaveDamage*(w.factor or 1))<.001 then Achievements.record(w.p,"maul_wave") end end end
    end
   end
   if workspace:GetAttribute("WorldMode")=="PvP" then
    for other in pairs(contexts) do
     local ch=other.Character; local hr=ch and ch:FindFirstChild("HumanoidRootPart"); local hum=ch and ch:FindFirstChildOfClass("Humanoid")
     if other~=w.p and hr and hum and hum.Health>0 and other:GetAttribute("WildsLayer")==w.layer and other:GetAttribute("WildsGameMode")~="free" and not other:GetAttribute("WildsTransition") then
      local damage=eligible(hr.Position,other,ch,0)
      if damage then local before=hum.Health; Combat.profileImpact(hum,damage,w.center,"maul"); if hum.Health<before then table.insert(hits,{at=hr.Position,amount=before-hum.Health,dead=hum.Health<=0,kind="player"}); if w.weapon=="abissalite_maul" and math.abs(damage-Items.Maul.WaveDamage*(w.factor or 1))<.001 then Achievements.record(w.p,"maul_wave") end; if hum.Health<=0 then Achievements.record(w.p,"pvp") end end end
     end
    end
   end
   if #hits>0 then remote:FireAllClients("combatHits",hits,w.p.UserId) end
  end
  if w.age>=cfg.WaveTime or not w.p.Parent then table.remove(waves,i) end
 end
end
-- The client only animates trajectories. Resolve each impact against live targets.
local Angler={}
function Angler.targets(p,layer)
 local out={}
 for model,e in pairs(Creatures.targets()) do
  if e.layer==layer and e.hp>0 and not e.invulnerable then out[model]=e.root.Position end
 end
 if workspace:GetAttribute("WorldMode")=="PvP" then
  for other in pairs(contexts) do
   local char=other.Character
   local root=char and char:FindFirstChild("HumanoidRootPart")
   local hum=char and char:FindFirstChildOfClass("Humanoid")
   if other~=p and root and hum and hum.Health>0 and other:GetAttribute("WildsGameMode")~="free" and not other:GetAttribute("WildsTransition") and other:GetAttribute("WildsLayer")==layer then out[char]=root.Position end
  end
 end
 return out
end
function Angler.hit(p,model,from,at,damage,item)
 local e=Creatures.targets()[model]
 local amount,dead,kind
 if e then
  amount=math.min(e.hp,damage); dead=e.hp<=damage; kind=e.kind
  if not Creatures.hit(model,damage,from,p,item) then return end
 else
  local h=model:FindFirstChildOfClass("Humanoid"); if not h then return end
  local before=h.Health
  Combat.profileImpact(h,damage,from,if item=="fossil_maul" then "maul" else "melee")
  amount=before-h.Health; dead=h.Health<=0; kind="player"
  if dead then Achievements.record(p,"pvp") end
 end
 if amount>0 then remote:FireAllClients("combatHits",{{at=at,amount=amount,dead=dead,kind=kind}},p.UserId) end
end
function Angler.fish(p,layer,q,origin,forward,victim,damage)
 local char=p.Character
 local bite=victim~=nil
 local goal,best=origin+forward*34,35
 local targets=Angler.targets(p,layer)
 if bite then goal=targets[victim] or origin
 else
  for model,at in pairs(targets) do
   local d=at-origin
   if d.Magnitude<best and d:Dot(forward)>d.Magnitude*.76 and not workspace:Raycast(origin,d,q) then
    goal=at; best=d.Magnitude; victim=model
   end
  end
  if not victim then
   local wall=workspace:Raycast(origin,goal-origin,q)
   if wall then goal=wall.Position end
  end
 end
 local side=forward:Cross(Vector3.yAxis)
 for _,sign in ipairs({-1,1}) do
  local start=if bite then goal+side*sign*1.25-Vector3.yAxis*1.7 else origin+side*sign*.65
  local duration=if bite then .18+sign*.035 else math.max(.11,(goal-start).Magnitude/85)
  remote:FireAllClients("anglerFish",if bite then "fish_jungle_1" else "fish_beach_2",start,goal,duration,sign)
  if victim then
   task.delay(duration,function()
    if not p.Parent or p.Character~=char or p:GetAttribute("WildsLayer")~=layer or p:GetAttribute("WildsTransition") then return end
    local at=Angler.targets(p,layer)[victim]
    if at and (at-goal).Magnitude<4 and not workspace:Raycast(origin,at-origin,q) then
     Angler.hit(p,victim,origin,at,damage/2,if bite then "piranha_daggers" else "tide_trident")
    end
   end)
  end
 end
end
function Angler.rocks(p,char,layer,center,dir,q)
 local struck={}
 local damage=Items.Definitions.fossil_maul.damage*(char:GetAttribute("WildsSmasherFactor") or 1)
 remote:FireAllClients("sfx","stoneHit",center)
 for i=1,7 do
  if i>1 then
   task.wait(.066)
   if not p.Parent or p.Character~=char or p:GetAttribute("WildsLayer")~=layer or p:GetAttribute("WildsTransition") then break end
   local up=center+Vector3.yAxis*2
   if workspace:Raycast(up,dir*2.8,q) then break end
   local ground=workspace:Raycast(up+dir*2.8,-Vector3.yAxis*5,q)
   if not ground or ground.Normal.Y<.55 then break end
   center=ground.Position+Vector3.yAxis*.14
  end
  remote:FireAllClients("fossilSpire",center,dir,i)
  for model,at in pairs(Angler.targets(p,layer)) do
   local delta=at-center
   if not struck[model] and math.abs(delta.Y)<5 and Vector3.new(delta.X,0,delta.Z).Magnitude<2.7 then
    local obstruction=workspace:Raycast(center,delta,q)
    if not obstruction or obstruction.Instance:IsDescendantOf(model) then
     struck[model]=true; Angler.hit(p,model,center,at,damage,"fossil_maul")
    end
   end
  end
 end
end
local function slam(weapon)
 local p=currentContext().player; local c=p.Character; local hr=root(); if not c or not hr or #waves>=20 then return end
 local cfg=Items.maulConfig(weapon); local factor=attackFactor(p)
 if os.clock()-currentContext().lastAttack<cfg.Cooldown/factor then return end
 local dir=hr.CFrame.LookVector
 dir=Vector3.new(dir.X,0,dir.Z); if dir.Magnitude<.1 then return end; dir=dir.Unit
 local layer=p:GetAttribute("WildsLayer") or "surface"; local delayTime=cfg.Windup/factor
 currentContext().lastAttack=os.clock(); contexts[p].heavyUntil=currentContext().lastAttack+cfg.Cooldown/factor; c:SetAttribute("WildsMaulAt",workspace:GetServerTimeNow()); c:SetAttribute("WildsMaulDuration",delayTime); c:SetAttribute("WildsMaulAim",dir)
 task.delay(delayTime,function()
  if not selectPlayer(p) or not usable() or p.Character~=c or p:GetAttribute("WildsTransition") or (p:GetAttribute("WildsLayer") or "surface")~=layer then return end
  local _,slot=selected(); local now=root(); if not now or not slot or slot.id~=weapon then return end
  local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={c,workspace:FindFirstChild("WildsCreatures") or c}; q.RespectCanCollide=true; q.IgnoreWater=true
  local facing=now.CFrame.LookVector; local impactDir=Vector3.new(facing.X,0,facing.Z)
  if impactDir.Magnitude<.1 then impactDir=dir else impactDir=impactDir.Unit end
  local offset=impactDir*cfg.Reach; local wall=workspace:Raycast(now.Position,offset,q); if wall then offset=impactDir*math.max(.3,wall.Distance-.4) end
  local point=now.Position+offset
  local hit=workspace:Raycast(point+Vector3.new(0,1,0),Vector3.new(0,-12,0),q)
  if not hit or hit.Normal.Y<.5 then return end
  local center=hit.Position+Vector3.new(0,.14,0)
  if weapon=="fossil_maul" then Angler.rocks(p,c,layer,center,impactDir,q); return end
  if weapon=="stone_maul" then remote:FireAllClients("stoneMaulImpact",center); remote:FireAllClients("sfx","stoneHit",center) else groundEffect(center,false,weapon) end; table.insert(waves,{p=p,char=c,layer=layer,center=center,age=0,hit={},weapon=weapon,factor=c:GetAttribute("WildsSmasherFactor") or 1})
  tickWaves(0)
 end)
end
local function sacredAction(target)
 local rec,id=Progress.lookup(target); local hr=root()
 if not rec or not hr or currentContext().player:GetAttribute("WildsLayer")~="surface" or os.clock()-currentContext().lastAttack<.65/useFactor(currentContext().player) then return end
 local at=target:GetPivot().Position
 if (hr.Position-(at+Vector3.new(0,3,0))).Magnitude>13 or workspace:GetServerTimeNow()<(rec.born or 0)+7 then return end
 local entry=Chunk.entry(math.floor(at.X/64),math.floor(at.Z/64)); if not entry or target.Parent~=entry.folder then return end
 local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={currentContext().player.Character,dropFolder,fallFolder}; q.IgnoreWater=true
 local hit=workspace:Raycast(hr.Position,at+Vector3.new(0,3,0)-hr.Position,q)
 if hit and not hit.Instance:IsDescendantOf(target) then return end
 currentContext().lastAttack=os.clock()
 local def=selected()
 if not def or def.model~="iron_axe" then
  if currentContext().inventory.gear.accessory4~=nil then message("Você já desbloqueou seu quarto acessório."); return end
   local uid=tostring(currentContext().player.UserId)
   if next(rec.rewards or {}) and (not rec.rewards[uid] or (rec.fruitClaims or {})[uid]) then message("Sem fruta disponível para você."); return end
  if not Progress.ripe(rec) then message(if rec.fruitTaken then "A fruta já foi colhida." else "A fruta ainda está amadurecendo."); return end
  if capacity("sacred_fruit",currentContext().inventory)<1 then message("Inventário cheio."); return end
  if Progress.harvest(target,currentContext().player) then Inv.add(Items,currentContext().inventory,"sacred_fruit",1); Achievements.record(currentContext().player,"sacred_fruit_collect"); onDirty(); send() end
  return
 end
 local hp=target:GetAttribute("HitsRemaining") or 72
 hp=math.max(0,hp-(def.power or 1)); target:SetAttribute("HitsRemaining",hp)
 remote:FireClient(currentContext().player,"hit",target,hp)
 remote:FireAllClients("sfx","woodHit",at,nil,hr.Position)
 local c=currentContext().player.Character; c:SetAttribute("WildsSwingKind","tool"); c:SetAttribute("WildsSwingAt",workspace:GetServerTimeNow())
 if hp>0 then return end
 local ripe=Progress.ripe(rec)
 local rewards=SacredRewards.plan(Items,rec,ripe)
 local needed=0
 for _,reward in ipairs(rewards) do if not drops["sacred_"..id.."_"..reward.key] then needed+=1 end end
 if dropCount+needed>MAX_DROPS then target:SetAttribute("HitsRemaining",1); message("Recolha os itens no chão."); return end
 local r,key=Progress.fell(target); if not r then return end
 remote:FireAllClients("sfx","woodBreak",at)
 task.delay(.55,function() remote:FireAllClients("sfx","treeFall",at) end)
 local dir=Vector3.new(at.X-hr.Position.X,0,at.Z-hr.Position.Z); dir=if dir.Magnitude>.1 then dir.Unit else Vector3.xAxis
 local side=Vector3.new(-dir.Z,0,dir.X)
 -- Individual terrain queries, distinct stable keys and owner-locked weapons.
 -- Offline participants keep their rewards in the saved world until returning.
 for i,reward in ipairs(rewards) do
  local angle=(i-1)*2.39996323; local radius=math.min(8,2.1+math.sqrt(i)*1.05)
  local point=at+dir*(4+math.cos(angle)*radius)+side*(math.sin(angle)*radius)
  local floor=Vector3.new(point.X,ground(point.X,point.Z)+1.4,point.Z)
  local dropId="sacred_"..key.."_"..reward.key
  local existing=drops[dropId]
  if existing then
   -- Do not overwrite or duplicate a legacy drop that was never collected.
   existing.p={floor.X,floor.Y,floor.Z}; existing.available=os.time()+3; existing.sacred=true; existing.rewardOwner=reward.owner
   magnets[dropId]=nil; deleteVisual(dropId)
  else
   addDrop(dropId,reward.item,reward.n,floor,os.time()+3,reward.owner); drops[dropId].sacred=true
  end
 end
 if ripe then r.fruitTaken=true end
 Achievements.record(currentContext().player,"sacred_fell")
 target:SetAttribute("FallDirection",dir)
 target.PrimaryPart.CanCollide=false; target.PrimaryPart.CanQuery=false
 onDirty(); task.delay(5,function() if target.Parent then target:Destroy() end end)
end
local function attack(target,aim,ammo)
 if target and target:IsA("Model") and target:GetAttribute("SacredTree") then sacredAction(target); return end
 local def,slot=selected()
 if not def or not slot or def.flail or Flail.busy(currentContext().player) or os.clock()<(contexts[currentContext().player].heavyUntil or 0) then return end
 if slot.id=="tree_launcher" or slot.id=="rooter" or slot.id=="autoseeder" or slot.id=="ancestral_fists" then
  if typeof(aim)~="Vector3" or aim.X~=aim.X or aim.Y~=aim.Y or aim.Z~=aim.Z or aim.Magnitude<.1 or aim.Magnitude>2 then return end
  local ctx=contexts[currentContext().player]; local dir=aim.Unit
  local delay=(def.interval or .8)/attackFactor(currentContext().player)
  if os.clock()-currentContext().lastAttack<delay then return end
  local ok=false
  if slot.id=="tree_launcher" then
   if Inv.amount(currentContext().inventory,"wood")<1 then message("Sem madeira para munição."); return end
   dir=rangerAim(currentContext().player,hr.Position+Vector3.yAxis*1.1,dir,target,92,24)
   ok=Rewards.launcher(currentContext().player,dir)
   if ok then consumeAmmo(currentContext().player,"wood"); onDirty(); send() end
  elseif slot.id=="rooter" then
   ctx.mana=ctx.mana or Items.Magic.Max; ctx.manaUnlocked=true
   if ctx.mana<10 then message("Mana insuficiente."); return end
   ok=Rewards.rooter(currentContext().player,dir)
   if ok then
    ctx.mana-=10; ctx.manaSpent=os.clock(); manaUpdate(currentContext().player,ctx)
    currentContext().player.Character:SetAttribute("WildsMagicAim",dir); currentContext().player.Character:SetAttribute("WildsMagicAt",workspace:GetServerTimeNow())
   end
  elseif slot.id=="autoseeder" then
   ok=Rewards.summon(currentContext().player,target,dir)
   if ok then remote:FireAllClients("sfx","summon",root().Position) end
  else ok=Rewards.fists(currentContext().player,dir); if ok then ctx.heavyUntil=os.clock()+delay end end
  if ok then currentContext().lastAttack=os.clock() end
  return
 end
 if slot.id=="climbing_hook" then if os.clock()-currentContext().lastAttack>=.18/useFactor(currentContext().player) and Proto.grapple(currentContext().player,aim) then currentContext().lastAttack=os.clock() end; return end
 if slot.id=="abyss_staff" then if os.clock()-currentContext().lastAttack>=.45/useFactor(currentContext().player) and Proto.summon(currentContext().player) then currentContext().lastAttack=os.clock() end; return end
 if def.ranged then fireBow(target,aim,ammo); return end
 if def.magic then castMagic(aim); return end
 if slot.id=="dead_grimoire" then
  if os.clock()-currentContext().lastAttack<.7/useFactor(currentContext().player) then return end
  if Dead.cast(currentContext().player) then currentContext().lastAttack=os.clock() end; return
 end
 if def.summon then
  if typeof(aim)~="Vector3" or aim.X~=aim.X or aim.Y~=aim.Y or aim.Z~=aim.Z or aim.Magnitude<.1 or aim.Magnitude>2 or os.clock()-currentContext().lastAttack<Items.Bee.Interval/useFactor(currentContext().player) then return end
  if Bees.cast(currentContext().player,target,aim.Unit,slot.id) then currentContext().lastAttack=os.clock(); remote:FireAllClients("sfx","summon",root().Position) end; return
 end
 if def.slam then slam(slot.id); return end
 local isPick=def.tier~=nil
 local isAxe=def.model=="axe" or def.model=="stone_axe" or def.model=="iron_axe"
 local isSword=def.kind=="weapon"
 local toolFactor=if not isSword and currentContext().player.Character:GetAttribute("WildsExcavationGloves") then Items.Accessory.ToolMultiplier else 1
 if os.clock()-currentContext().lastAttack<(if isSword then Items.meleeInterval(def) else .75)/attackFactor(currentContext().player)/toolFactor/(if slot.id=="ruby_daggers" then Proto.rubyFactor(contexts[currentContext().player],currentContext().player.Character) else 1) then return end
 local bush=target and target:IsA("Model") and target:GetAttribute("BerryBush")==true
 local hive=target and target:IsA("Model") and target:GetAttribute("BeeHive")==true
 if hive then
  local hr=root(); if not hr or currentContext().player:GetAttribute("WildsLayer")~="surface" or not target.PrimaryPart or (def.kind~="weapon" and def.kind~="tool") then return end
  local at=target.PrimaryPart.Position; local e=Chunk.entry(math.floor(at.X/64),math.floor(at.Z/64)); if not e or target.Parent~=e.folder or (at-hr.Position).Magnitude>11 then return end
  local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={currentContext().player.Character,dropFolder,fallFolder}; q.IgnoreWater=true
  local hit=workspace:Raycast(hr.Position,at-hr.Position,q); if hit and not hit.Instance:IsDescendantOf(target) then return end
  currentContext().lastAttack=os.clock(); local c=currentContext().player.Character; c:SetAttribute("WildsSwingKind","tool"); c:SetAttribute("WildsSwingAt",workspace:GetServerTimeNow())
  alertHive(target,e,currentContext().player)
   local hp=math.max(0,(target:GetAttribute("HitsRemaining") or 6)-(def.power or 2)); target:SetAttribute("HitsRemaining",hp); remote:FireClient(currentContext().player,"hit",target,hp)
  if hp<=0 then if not breakHive(target,e,currentContext().player) then target:SetAttribute("HitsRemaining",1) end end; return
 end
 if not isPick and not isAxe and not isSword and not (bush and def.kind=="tool") then return end
 local hr=root(); if not hr then return end
 if bush then
  if currentContext().player:GetAttribute("WildsLayer")~="surface" or not target.PrimaryPart or not target:IsDescendantOf(workspace) then return end
  local at=target:GetPivot().Position; local cx,cz=math.floor(at.X/64),math.floor(at.Z/64); local e=Chunk.entry(cx,cz)
  if not e or target.Parent~=e.folder or (target.PrimaryPart.Position-hr.Position).Magnitude>11 then return end
  local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={currentContext().player.Character,dropFolder,fallFolder}; q.IgnoreWater=true
  local hit=workspace:Raycast(hr.Position,target.PrimaryPart.Position-hr.Position,q)
  if hit and not hit.Instance:IsDescendantOf(target) then return end
  currentContext().lastAttack=os.clock(); local c=currentContext().player.Character; c:SetAttribute("WildsSwingKind","tool"); c:SetAttribute("WildsSwingAt",workspace:GetServerTimeNow())
  motion(target,"shake",target:GetPivot(),Vector3.zAxis,.55)
  if dropCount<MAX_DROPS and Forest.harvestBerry(target) then addDrop(Http:GenerateGUID(false),"red_berry",Random.new():NextInteger(2,4),at+Vector3.new(0,1.4,0),os.time()); onDirty() end
  return
 end

 currentContext().lastAttack=os.clock()
 local tree,entry
 if isPick then tree=findOre(hr,target) elseif isAxe then tree,entry=findTree(hr,target) end
 local attacker=currentContext().player; local c=attacker.Character; local item=slot.id; local layer=attacker:GetAttribute("WildsLayer")
 local swingDir=hr.CFrame.LookVector
 if isSword then
  local flat=Vector3.new(swingDir.X,0,swingDir.Z); if flat.Magnitude>.01 then swingDir=flat.Unit end
  c:SetAttribute("WildsSwingAim",swingDir)
  c:SetAttribute("WildsSwingSide",if c:GetAttribute("WildsSwingSide")==1 then -1 else 1)
 end
 c:SetAttribute("WildsSwingItem",item); c:SetAttribute("WildsSwingKind",if isSword then "sword" else "tool"); c:SetAttribute("WildsToolFactor",toolFactor*useFactor(currentContext().player))
 c:SetAttribute("WildsSwingAt",workspace:GetServerTimeNow())
 task.delay((if isSword then (def.impact or .12) else .30/toolFactor)/useFactor(currentContext().player),function()
  if not selectPlayer(attacker) then return end
  if not usable() or currentContext().player.Character~=c or currentContext().player:GetAttribute("WildsLayer")~=layer then return end
  local d,current=selected()
  if not current or current.id~=item then return end
  local now=root()
  if not now then return end
  Bees.strike(attacker,now.Position,if isSword then swingDir else now.CFrame.LookVector,if isSword then d.reach else 9,if isSword then d.vertical else 8,item)
  if isSword then
   local targets={}
   local origin=now.Position
   local forward=swingDir
   local flatForward=Vector3.new(forward.X,0,forward.Z)
   if flatForward.Magnitude>.01 then flatForward=flatForward.Unit else flatForward=now.CFrame.LookVector end
   local excluded={c}; for model in pairs(Creatures.targets()) do table.insert(excluded,model) end
   for other in pairs(contexts) do if other.Character and other~=currentContext().player then table.insert(excluded,other.Character) end end
   local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances=excluded; q.IgnoreWater=true
   local function canHit(model,at)
    local delta=at-origin; local flat=Vector3.new(delta.X,0,delta.Z)
    local dot=if flat.Magnitude>.01 then flatForward:Dot(flat.Unit) else 1
    if (item=="angler_spear" or item=="tide_trident") and (flat:Dot(flatForward)<=0 or flat:Cross(flatForward).Magnitude>1.65) then return false end
    if item:match("_daggers$") then
     if not Combat.inReach(flat.Magnitude,delta.Y,d.reach,d.vertical) or (flat.Magnitude>3 and dot<.32) then return false end
    elseif not Combat.contains(flat.Magnitude,delta.Y,dot,d.reach,d.vertical) then return false end
    if delta.Magnitude<.01 then return true end
    local hit=workspace:Raycast(origin,delta,q)
    return not hit or hit.Instance:IsDescendantOf(model)
   end
   if layer then
    for model,e in pairs(Creatures.targets()) do if e.layer==layer and e.hp>0 and not e.invulnerable and canHit(model,Creatures.aimPoint(e,origin)) then table.insert(targets,{model=model}) end end
   end
   if workspace:GetAttribute("WorldMode")=="PvP" then
    for other in pairs(contexts) do
     if other~=currentContext().player and other.Parent and other:GetAttribute("WildsGameMode")~="free" and not other:GetAttribute("WildsTransition") and other:GetAttribute("WildsLayer")==layer then
      local ch=other.Character; local h=ch and ch:FindFirstChildOfClass("Humanoid"); local part=ch and ch:FindFirstChild("HumanoidRootPart")
      if h and h.Health>0 and part and canHit(ch,part.Position) then table.insert(targets,{hum=h,model=ch}) end
     end
    end
   end
   local share=Food.share(d.damage or 5,#targets)
   local hits={}
   local rubyTarget=nil
   if item=="tide_trident" then Angler.fish(attacker,layer,q,origin,flatForward,nil,8)
   elseif item=="ancestral_sword" then Rewards.sword(attacker,origin+Vector3.new(0,1,0),swingDir)
   elseif item=="abissalite_sword" then castCrystalSlash(attacker,c,origin+Vector3.new(0,.15,0),flatForward,c:GetAttribute("WildsSwingSide")) end
   for _,t in ipairs(targets) do
    if t.hum then
     local before=t.hum.Health; local at=t.model:GetPivot().Position; Combat.profileImpact(t.hum,share,origin,if string.find(item,"dagger",1,true) then "dagger" else "melee")
     if t.hum.Health<before then  if item=="piranha_daggers" then Angler.fish(attacker,layer,q,at,flatForward,t.model,share*.4) end; if item=="ruby_daggers" then rubyTarget=Proto.pickRubyTarget(contexts[attacker],rubyTarget,t.model) end; table.insert(hits,{at=at,amount=before-t.hum.Health,dead=t.hum.Health<=0,kind="player"}) end
     if before>0 and t.hum.Health<=0 then Achievements.record(currentContext().player,"pvp") end
    else
     local e=Creatures.targets()[t.model]
     if e then local at,before=e.root.Position,e.hp; if Creatures.hit(t.model,share,origin,attacker,item) then if item=="piranha_daggers" then Angler.fish(attacker,layer,q,at,flatForward,t.model,share*.4) end;
       if item=="wooden_stakes" then Rewards.stakes(attacker,at,t.model) elseif item=="ruby_daggers" then rubyTarget=Proto.pickRubyTarget(contexts[attacker],rubyTarget,t.model) end
       table.insert(hits,{at=at,amount=math.min(share,before),dead=before-share<=0,kind=e.kind}) end end
    end
   end
   if rubyTarget then Proto.rubyHit(contexts[attacker],c,rubyTarget) end
   if #hits>0 then remote:FireAllClients("combatHits",hits,attacker.UserId) end
   return
  end
  if not tree or not tree.Parent then return end
  if (isPick or isAxe) and c:GetAttribute("WildsExcavationGloves") then Achievements.record(attacker,"gloves_use") end
  if isPick then
   if findOre(now,tree)==tree then mine(tree,d) end
  else
   local actual,actualEntry=findTree(now,tree)
   if actual==tree and actualEntry==entry then impact(tree,entry,now) end
  end
 end)
end
local cooking={}
local eating={}
local function stopEat(p)
 local e=eating[p]; if not e then return end
 eating[p]=nil
 if e.meat and e.meat.Parent and e.originalSize then e.meat.Size=e.originalSize end
 if e.char then e.char:SetAttribute("WildsEatingAt",nil); e.char:SetAttribute("WildsEatDuration",nil) end
end
local function hungerChanged(p,c)
 local h=math.floor(c.hunger*10+.00001)/10
 if p:GetAttribute("WildsHunger")~=h then p:SetAttribute("WildsHunger",h) end
 local factor=attackFactor(p)
 if p:GetAttribute("WildsAttackFactor")~=factor then p:SetAttribute("WildsAttackFactor",factor) end
 local move=Food.moveFactor(c.hunger)*mealFactor(c)*(if c.chilled then .7 else 1)
 if p:GetAttribute("WildsMoveFactor")~=move then p:SetAttribute("WildsMoveFactor",move) end
end
local Difficulty=require(RS:WaitForChild("DifficultyRules"))
local function tickHunger(p)
 local c=contexts[p]; local hr=root(); local hum=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
 if not c or not hr or not hum then return end
 local now=os.clock(); local dt=math.clamp(now-(c.hungerTick or now),0,.5); c.hungerTick=now
 local factor=mealFactor(c)
 if c.meal and factor==1 then
  c.meal=nil; c.mealUntil=nil
  p:SetAttribute("Meal",nil); p:SetAttribute("MealUntil",nil)
 end
 if c.jumpHum~=hum then
  c.jumpHum=hum; c.jumpPower=hum.JumpPower; c.jumpHeight=hum.JumpHeight; c.jumpFactor=1
 end
 if c.jumpFactor~=factor then
  hum.JumpPower=c.jumpPower*math.sqrt(factor); hum.JumpHeight=c.jumpHeight*factor
  c.jumpFactor=factor
 end
 if not c.manaUnlocked and (Inv.amount(currentContext().inventory,"frost_staff")>0 or Inv.amount(currentContext().inventory,"improvised_staff")>0 or Inv.amount(currentContext().inventory,"glow_staff")>0 or Inv.amount(currentContext().inventory,"ruby_staff")>0 or Inv.amount(currentContext().inventory,"rooter")>0 or Achievements.hasProgress(p,"ruby_staff_craft")) then c.manaUnlocked=true; onDirty() end
 if c.manaUnlocked then if now-(c.manaSpent or -100)>=Items.Magic.RegenDelay then c.mana=math.min(c.limits.mana,(c.mana or Items.Magic.Max)+Items.Magic.Regen*factor*(hum.Parent:GetAttribute("WildsManaRegenFactor") or 1)*dt) end; manaUpdate(p,c) end
 if c.crossbow and (p:GetAttribute("WildsTransition") or c.crossbow.char~=p.Character or Inv.amount(currentContext().inventory,c.crossbow.ammo)<1) then c.crossbow=nil; if p.Character then p.Character:SetAttribute("WildsCrossbowReadyAt",nil); p.Character:SetAttribute("WildsCrossbowLoadAt",nil) end end
 local free=p:GetAttribute("WildsGameMode")=="free"
 if free then c.hunger=c.limits.hunger; hungerChanged(p,c); hum.Health=hum.MaxHealth end
 if c.hungerChar~=p.Character then c.hungerChar=p.Character; c.healDelay=now+8; c.lastHp=hum.Health; c.healTime=0; c.starveTime=0; c.lastState=nil end
 if hum.Health<(c.lastHp or hum.Health) then c.healDelay=now+8; c.healTime=0 end
 local sea,depth,_,pool=Water.sample(hr.Position)
 local stamp=workspace:GetServerTimeNow()
 if pool and hr.Position.Y<=sea+2.2 and (p:GetAttribute("ColdUntil") or 0)<stamp+9.5 then
  if (p:GetAttribute("ColdUntil") or 0)<=stamp then p:SetAttribute("ColdAt",stamp) end
  p:SetAttribute("ColdUntil",stamp+10)
 end
 c.chilled=(p:GetAttribute("ColdUntil") or 0)>stamp
 local swimming=sea~=nil and depth>=3 and hr.Position.Y<=sea+2
 local velocity=hr.AssemblyLinearVelocity; local moving=Vector3.new(velocity.X,0,velocity.Z).Magnitude>1
 local char=p.Character; local cfg=Items.Accessory
 local crouch=c.crouch==true and not swimming and not p:GetAttribute("WildsFlying") and not p:GetAttribute("WildsTransition")
 local sprinting=not Flail.charging(p) and not crouch and c.sprint==true and Food.canSprint(c.hunger) and not swimming and not eating[p] and not cooking[p]
 local walking=moving and not swimming and not crouch and not p:GetAttribute("WildsFlying")
 if char:GetAttribute("WildsTrailBoots") and walking then
  if hum.FloorMaterial~=Enum.Material.Air then c.trailTime=(c.trailTime or 0)+dt; c.lastGroundedTrail=now
  elseif now-(c.lastGroundedTrail or -100)>.35 then c.trailTime=0 end
 else c.trailTime=0; c.lastGroundedTrail=nil end
 if crouch and char:GetAttribute("WildsOldCloak") then c.cloakTime=(c.cloakTime or 0)+dt else c.cloakTime=0 end
 -- Preserve the two-second charge and maximum +30%, but ease in over the next second.
 local bootProgress=math.clamp(((c.trailTime or 0)-cfg.BootDelay)/1,0,1)
 local boost=c.trailTime>=cfg.BootDelay; local stealth=c.cloakTime>=cfg.CloakDelay
 local bootFactor=1+(cfg.BootMultiplier-1)*bootProgress*bootProgress*(3-2*bootProgress)
 char:SetAttribute("WildsCrouching",crouch); char:SetAttribute("WildsStealth",stealth); char:SetAttribute("WildsBootBoost",boost)
 AccessoryModels.effects(char,boost and not char:GetAttribute("ThornCrown"),stealth)
 local crown=char:FindFirstChild("CryptRelics")
 if crown and crown:GetAttribute("Boost")~=boost then
  crown:SetAttribute("Boost",boost)
  for _,t in ipairs(crown:GetDescendants()) do if t:IsA("Trail") then t.Enabled=boost end end
 end
 if boost then Achievements.record(p,"boots_run") end
 if stealth then Achievements.record(p,"cloak_hide") end
 local frost=(char:GetAttribute("WildsFrostUntil") or 0)>workspace:GetServerTimeNow()
 local sand=hum.FloorMaterial==Enum.Material.Sand and not swimming and not p:GetAttribute("WildsFlying")
 local gearSpeed=Items.moveSpeed({move=char:GetAttribute("WildsGearMove") or 1,sand=char:GetAttribute("WildsSandMove") or 0},sand)
 local speed=factor*gearSpeed*(if c.chilled then .7 else 1)*(if crouch then cfg.Crouch elseif sprinting then cfg.Run else cfg.Walk)*Food.moveFactor(c.hunger)*bootFactor*(if frost and not free then .65 else 1)*(if Flail.charging(p) then Items.Flail.MoveFactor else 1)
 if hum.WalkSpeed~=speed then hum.WalkSpeed=speed end
 if free then return end
 local state=hum:GetState()
 local spent=Food.drain(dt,moving,sprinting and moving,swimming)
 if state==Enum.HumanoidStateType.Jumping and c.lastState~=state and not swimming then spent+=.02 end
 c.lastState=state
 local difficulty=Difficulty.normalize(workspace:GetAttribute("WildsDifficulty"))
 c.hunger=math.max(0,c.hunger-spent*Difficulty.get(difficulty).hunger)
 if c.hunger<=0 then
  c.starveTime=(c.starveTime or 0)+dt; c.healTime=0
  if c.starveTime>=12 then c.starveTime=0; local amount=Difficulty.starvation(difficulty,hum.Health,hum.MaxHealth); if amount>0 then Combat.raw(hum,amount) end end
 else
  c.starveTime=0
  if now>=(c.healDelay or now) and hum.Health<hum.MaxHealth and hum.Health>0 then
   c.healTime=(c.healTime or 0)+dt*factor
   if c.healTime>=(if p.Character:GetAttribute("HeartNecklace") then 4 else 6) then
    c.healTime=0
    local restored=math.min(5,hum.MaxHealth-hum.Health,c.hunger*15)
    hum.Health+=restored; c.hunger=math.max(0,c.hunger-restored/15)
   end
  else c.healTime=0 end
 end
 c.lastHp=hum.Health
 hungerChanged(p,c)
end
local function tickEat(p)
 local e=eating[p]; if not e then return end
 local slot=currentContext().inventory.slots[e.index]
 if p.Character~=e.char or currentContext().inventory.selected~=e.index or slot~=e.slot or not slot or slot.id~=e.id then stopEat(p); return end
 local elapsed=os.clock()-e.started
 local duration=Food.eatTime(Items.Definitions[e.id]); local stage=math.min(3,math.floor(elapsed/(duration/4)))
 local held=e.char:FindFirstChild("WildsHeld")
 local meat=held and held:FindFirstChild("Meat",true)
 if meat and meat:IsA("BasePart") then
  if e.meat~=meat then e.meat=meat; e.originalSize=meat.Size; e.stage=-1 end
  if e.stage~=stage then
   e.stage=stage
   meat.Size=e.originalSize*(1-stage*.23)
  end
 end
 if elapsed<duration then return end
 local c=contexts[p]; if not c then stopEat(p); return end
 local potion=Items.Definitions[e.id].potion
 if potion then
  local h=e.char:FindFirstChildOfClass("Humanoid")
  local now=workspace:GetServerTimeNow()
  if not h or h.Health<=0 or Food.potionBlock(potion,h.Health,h.MaxHealth,c.mana,c.limits.mana,p:GetAttribute("PotionUntil"),now) then stopEat(p); return end
  p:SetAttribute("PotionAt",now); p:SetAttribute("PotionUntil",now+potion.seconds)
  slot.n-=1
  if slot.n==0 then c.inventory.slots[e.index]=false end
  c.inventory.revision+=1
  if potion.resource=="heal" then h.Health=math.min(h.MaxHealth,h.Health+potion.amount)
  else c.mana=math.min(c.limits.mana,c.mana+potion.amount); manaUpdate(p,c) end
  stopEat(p); onDirty(); equip(); send(); return
 end
 local amount=Items.Definitions[e.id].hunger
 local boost=Items.Boosts[e.id]
 if boost then
  local previous=c.limits[boost.key]
  if previous>=boost.max then stopEat(p); return end
  local value=math.min(previous+boost.step,boost.max)
  c.limits[boost.key]=value; Achievements.record(p,"eat_"..e.id)
  if boost.key=="hp" then
   local hum=e.char:FindFirstChildOfClass("Humanoid")
   hum.MaxHealth=value; hum.Health=math.min(value,hum.Health+value-previous)
  elseif boost.key=="mana" then
   c.manaUnlocked=true; c.mana=math.min(value,c.mana+value-previous); p:SetAttribute("MaxMana",value); manaUpdate(p,c)
  else p:SetAttribute("MaxHunger",value) end
 elseif e.id=="sacred_fruit" then
  if currentContext().inventory.gear.accessory4~=nil then message("O espaço adicional já foi liberado."); stopEat(p); return end
  Inv.unlockAccessory(currentContext().inventory)
  Achievements.record(p,"sacred_fruit_eat")
 elseif not amount or (not Food.meals[e.id] and c.hunger>=c.limits.hunger) then stopEat(p); return end
 if Food.meals[e.id] then
  if e.id=="meat_feast" then Achievements.record(p,"well_fed") end
  if not c.mealUntil or c.mealUntil<=workspace:GetServerTimeNow() then p:SetAttribute("MealAt",workspace:GetServerTimeNow()) end
  c.meal,c.mealUntil=Food.meal(c.meal,c.mealUntil,e.id,workspace:GetServerTimeNow())
  p:SetAttribute("Meal",c.meal); p:SetAttribute("MealUntil",c.mealUntil)
 end
 slot.n-=1; if slot.n==0 then currentContext().inventory.slots[e.index]=false end
 currentContext().inventory.revision+=1; c.hunger=math.min(c.limits.hunger,c.hunger+amount); c.healTime=0
 hungerChanged(p,c); if e.id=="red_berry" then Achievements.record(p,"berry_eat") else Achievements.record(p,"eat") end; Achievements.record(p,"hunger_meal"); stopEat(p); onDirty(); equip(); send()
end
local function stopCook(p)
 local state=cooking[p]; if not state then return end
 cooking[p]=nil
 local ch=state.char; if ch then ch:SetAttribute("WildsCooking",false); ch:SetAttribute("WildsCookingAt",nil); ch:SetAttribute("WildsCookingTarget",nil) end
 if p.Parent then remote:FireClient(p,"cookEnd") end
end
local function startCook()
 local d,slot=selected(); local hr=root()
 if not hr or not slot then return end
 if d.hunger or d.potion then
  if eating[currentContext().player] or cooking[currentContext().player] then return end
  if slot.id=="sacred_fruit" and currentContext().inventory.gear.accessory4~=nil then message("O espaço adicional já foi liberado."); return end
  local boost=Items.Boosts[slot.id]
  local ctx=contexts[currentContext().player]
  if boost and ctx.limits[boost.key]>=boost.max then message("Limite permanente atingido."); return end
  if d.potion then
   local h=ctx.player.Character:FindFirstChildOfClass("Humanoid")
   if not h or h.Health<=0 then return end
   local blocked=Food.potionBlock(d.potion,h.Health,h.MaxHealth,ctx.mana,ctx.limits.mana,ctx.player:GetAttribute("PotionUntil"),workspace:GetServerTimeNow())
   if blocked then message(blocked); return end
  end
  if not d.potion and not boost and not Food.meals[slot.id] and slot.id~="sacred_fruit" and ctx.hunger>=ctx.limits.hunger then message("Você não está com fome."); return end
  local c=currentContext().player.Character
  eating[currentContext().player]={char=c,index=currentContext().inventory.selected,slot=slot,id=slot.id,started=os.clock()}
  c:SetAttribute("WildsEatDuration",Food.eatTime(d)); c:SetAttribute("WildsEatingAt",workspace:GetServerTimeNow()); remote:FireClient(currentContext().player,"sfx","eat"); return
 end
 local cooked=d.cooksTo
 if not cooked or not Items.Definitions[cooked] or cooking[currentContext().player] then return end
 local fire=Buildings.fireFor(currentContext().player)
 if not fire then message("Aproxime-se de uma fogueira."); return end
 if slot.n>1 and capacity(cooked,currentContext().inventory)==0 then message("Sem espaço para a carne cozida."); return end
 local now=os.clock(); local ch=currentContext().player.Character
 cooking[currentContext().player]={char=ch,index=currentContext().inventory.selected,slot=slot,id=fire.id,raw=slot.id,cooked=cooked,start=now,position=hr.Position,stage=0}
 local at=Vector3.new(fire.at.X,hr.Position.Y,fire.at.Z)
 if (at-hr.Position).Magnitude>.1 then hr.CFrame=CFrame.lookAt(hr.Position,at) end
 ch:SetAttribute("WildsCookingAt",workspace:GetServerTimeNow()); ch:SetAttribute("WildsCooking",true)
 ch:SetAttribute("WildsCookingTarget",fire.at)
 remote:FireClient(currentContext().player,"cookStart")
end
local function tickCook(p)
 local state=cooking[p]; if not state then return end
 local now=os.clock()
 if p.Character~=state.char or currentContext().inventory.selected~=state.index then stopCook(p); return end
 local hr=root(); local at=state.char:GetAttribute("WildsCookingTarget")
 if not hr or typeof(at)~="Vector3" or (hr.Position-state.position).Magnitude>3.5 then stopCook(p); return end
 if not Buildings.fireFor(p,state.id) then
  state.lostFire=state.lostFire or now
  if now-state.lostFire>1.25 then stopCook(p) end
  return
 end
 if state.lostFire then state.start+=now-state.lostFire; state.lostFire=nil end
 local toward=Vector3.new(at.X,hr.Position.Y,at.Z)-hr.Position
 if toward.Magnitude>.1 and hr.CFrame.LookVector:Dot(toward.Unit)<.98 then hr.CFrame=CFrame.lookAt(hr.Position,hr.Position+toward) end
 local slot=currentContext().inventory.slots[if state.stage==0 then state.index else state.output]
 if slot~=state.slot or not slot or slot.id~=(if state.stage==0 then state.raw else state.cooked) then stopCook(p); return end
 if state.stage==0 and now-state.start>=Food.Cook then
  local index,ref=Food.replace(Items,currentContext().inventory,state.index,state.raw,state.cooked)
  if not index then message("Sem espaço para a carne cozida."); stopCook(p); return end
  state.output=index; state.slot=ref; state.stage=1; Achievements.record(p,"cook"); if Items.Definitions[state.raw].fish then Achievements.record(p,"fish_meal") end; onDirty(); equip(); send()
  remote:FireClient(p,"cookReady")
 elseif state.stage==1 and now-state.start>=Food.Burn then
  local index=Food.replace(Items,currentContext().inventory,state.output,state.cooked,"charcoal")
  if not index then
   if dropCount>=MAX_DROPS then stopCook(p); return end
   slot.n-=1; if slot.n==0 then currentContext().inventory.slots[state.output]=false end; currentContext().inventory.revision+=1
   addDrop(Http:GenerateGUID(false),"charcoal",1,root().Position,os.time())
  end
  onDirty(); equip(); send(); message("A carne queimou!"); stopCook(p)
 end
end
local function openFurnace(p,id)
 if not usable() then return false end
 local state=Benches.access(id,root().Position,p:GetAttribute("WildsLayer") or "surface")
 if not state then return false end
 Buildings.closeChest()
 contexts[p].furnaceSession=id
 currentContext().lastFurnaceId=nil; currentContext().lastFurnaceSignature=nil
 remote:FireClient(p,"furnaceOpen",id,state)
 return true
end
local demolitionRequests={}
local protectedDemolition={bed=true,cooking_pot=true,merchant_station=true,chest=true,furnace=true,bench=true,campfire=true,anvil=true,loom=true,crusher=true}
remote.OnServerEvent:Connect(function(p,action,a,b,c,ack)
 if not contexts[p] or not selectPlayer(p) or not currentContext().inventory then return end
 if type(ack)~="number" or ack%1~=0 or ack<1 or ack>2147483647 then ack=nil end
 if action=="sync" then
  if os.clock()-currentContext().lastSync>.25 then
   currentContext().lastSync=os.clock(); send(a)
   local hr=root(); local id=contexts[p].furnaceSession; if hr and id then remote:FireClient(currentContext().player,"furnace",id,Benches.access(id,hr.Position,p:GetAttribute("WildsLayer") or "surface")) end
  end
  return
 end
 if action=="wake" then Buildings.wake(p); return end
 if not started or not allowed or not allowed(p) or Buildings.sleeping(p) then if ack then send(ack) end; return end
 if action=="pullRod" then Fishing.pull(contexts[p],a,b); return end
 if action=="castRod" then
  local d,slot=selected()
  if d and d.rod and usable() and not eating[p] and not cooking[p] then Fishing.cast(contexts[p],root(),slot,a,message) end
  return
 end
 if action=="flailStart" or action=="flailRelease" or action=="flailCancel" then
  if action=="flailCancel" then Flail.cancelCharge(p); return end
  local d,slot=selected()
  if not usable() or not d or not d.flail or cooking[p] or eating[p] then Flail.cancelCharge(p); return end
  if action=="flailStart" then
   if os.clock()<(contexts[p].heavyUntil or 0) then return end
   Flail.begin(p)
  else
   if Flail.release(p,a) then currentContext().lastAttack=os.clock() end
  end
  return
 end
 if action=="sprint" then
  local c=contexts[p]; c.sprint=a==true
  if a==true then c.crouch=false; c.cloakTime=0; if p.Character then p.Character:SetAttribute("WildsCrouching",false); clearStealth(p.Character) end end
  return
 end
 if action=="crouch" then
  local c=contexts[p]; c.crouch=a==true
  if c.crouch then c.sprint=false else c.cloakTime=0; if p.Character then p.Character:SetAttribute("WildsCrouching",false); clearStealth(p.Character) end end
  return
 end
 if action=="freeGive" then if type(a)=="string" and Items.Definitions[a] and os.clock()-currentContext().lastAction>.15 and p:GetAttribute("WildsGameMode")=="free" then currentContext().lastAction=os.clock(); local n=Survival.give(p,a,Items.Definitions[a].max); if n>0 then message(Items.Definitions[a].name.." × "..n,a) else message("Inventário cheio.") end end; return end
 if action=="cancelFood" then stopEat(p); stopCook(p); return end
 if action=="cookStop" then stopCook(p); return end
 if action=="cookKeep" then return end
 if action=="sacred" then if usable() and typeof(a)=="Instance" and a:IsA("Model") then sacredAction(a) end; return end
 if action=="grappleRelease" then if type(a)=="number" then Proto.releaseGrapple(p,a) end; return end
 if action=="attack" then if contexts[p].fishing or cooking[p] or eating[p] then return end; if not usable() then return end; attack(if typeof(a)=="Instance" then a else nil,b,c); return end
 if action=="chestClose" then Buildings.closeChest(); return end
 if action=="furnaceClose" then if a==nil or contexts[p].furnaceSession==a then contexts[p].furnaceSession=nil end; return end
 local now=os.clock()
 currentContext().actionTokens=math.min(24,currentContext().actionTokens+(now-currentContext().lastAction)*24); currentContext().lastAction=now
 if currentContext().actionTokens<1 then send(ack); return end
 currentContext().actionTokens-=1
 if action=="reclaim" then
  if usable() and Graves.recover(contexts[p],a,root()) then
   send(); armor(); equip()
  end
  return
 end
 if action=="dash" then
  local hr=root(); local ctx=contexts[p]; local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
  if usable() and hr and h and not h.Sit and not hr.Anchored and not p:GetAttribute("WildsFlying") and not p.Character:GetAttribute("WildsKingGrabbed")
   and equipped("strong_boots") and now>=(ctx.nextDash or 0) and typeof(a)=="Vector3" and a.Magnitude<1.1 and Vector3.new(a.X,0,a.Z).Magnitude>.7 then
   ctx.nextDash=now+2
   local dir=Vector3.new(a.X,0,a.Z).Unit
   local ray=RaycastParams.new(); ray.FilterDescendantsInstances={p.Character}; ray.RespectCanCollide=true
   local hit=workspace:Blockcast(hr.CFrame,Vector3.new(2,3,1.6),dir*13,ray)
   local speed=if hit then math.max(0,hit.Distance-.4)/.16 else 80
   if speed>0 then
    Achievements.record(p,"dash")
    local att=Instance.new("Attachment"); att.Parent=hr
    local motor=Instance.new("LinearVelocity"); motor.Attachment0=att; motor.VelocityConstraintMode=Enum.VelocityConstraintMode.Line
    motor.LineDirection=dir; motor.LineVelocity=speed; motor.MaxForce=hr.AssemblyMass*2200; motor.Parent=att
    game:GetService("Debris"):AddItem(att,.16)
   end
  end
  return
 end
 if action=="supplies" then
  if usable() then remote:FireClient(p,"supplies",(Buildings.supplies())) end
  return
 end
 if action=="potRead" then
  local e=usable() and Buildings.pot(a)
  if e then
   remote:FireClient(p,"potState",a,e.dish or false)
   if not e.dish then remote:FireClient(p,"supplies",(Buildings.supplies())) end
  else remote:FireClient(p,"potClose",a) end
  return
 end
 if action=="pot" then
  local e=usable() and Buildings.pot(a)
  local inv=currentContext().inventory
  if not e then remote:FireClient(p,"potClose",a); send(ack); return end
  if inv.revision==c and not eating[p] and not cooking[p] then
   if b=="collect" and e.dish and workspace:GetServerTimeNow()>=e.dish.finish then
    local count=e.dish.count or 1
    if capacity(e.dish.output,inv)>=count then
     Inv.add(Items,inv,e.dish.output,count)
     Achievements.record(p,"dish_"..e.dish.output)
     if Items.Definitions[e.dish.output].fish then Achievements.record(p,"fish_meal",count) end
     if count==5 then Achievements.record(p,"batch") end
     e.dish=nil; Buildings.showDish(a,nil); onDirty(); equip()
    else message("Inventário cheio.") end
   elseif not e.dish and type(b)=="number" and b==b and Food.dishes[b] then
    local dish=Food.dishes[b]
    local totals,list=Buildings.supplies()
    local cost,count=Food.ingredients(Inv,inv,totals,dish)
    if cost then
     local ok,_,needed=Inv.craft(Items,inv,{cost=cost,output=dish.output},totals,true)
     if ok then
      e.dish={output=dish.output,cost=cost,count=count,finish=workspace:GetServerTimeNow()+dish.seconds,seconds=dish.seconds}
      Buildings.showDish(a,e.dish)
      Buildings.withdraw(list,needed); onDirty(); equip()
     else message("Materiais insuficientes.") end
    else message("Materiais insuficientes.") end
   end
  end
  remote:FireClient(p,"potState",a,e.dish or false); remote:FireClient(p,"supplies",(Buildings.supplies())); send(ack); return
 end
 if action=="barter" then
  local offer=type(b)=="number" and b==b and Items.MerchantOffers[b]
  local inv=currentContext().inventory
  if not usable() or not Buildings.merchantNear(a) then
   remote:FireClient(p,"merchantClose"); send(ack); return
  end
  if offer and inv.revision==c and not eating[p] and not cooking[p] then
   local ok,err=Inv.barter(Items,inv,offer)
   if ok then Achievements.record(p,"trade"); Achievements.record(p,"trade_ten"); onDirty(); equip(); message("Troca realizada!") else message(err) end
  end
  send(ack); return
 end
 if action=="useFood" then if usable() then startCook() end; return end
 if action=="useItem" then
  if not usable() or cooking[p] or eating[p] then return end
  local d,slot=selected()
  if not slot or not d or d.kind~="usable" then return end
  if d.potion then startCook(); return end
  if slot.id=="fisher_book" then if Achievements.claimBook(p) then onDirty() end; remote:FireClient(p,"anglerGuide",Achievements.journal(p)); return end
  if slot.id=="recipe_book" then Achievements.record(p,"read_book"); remote:FireClient(p,"recipeGuide",currentContext().inventory.slots); return end
  if slot.id=="improved_backpack" then
   if not Inv.upgradeBackpack(Items,currentContext().inventory,currentContext().inventory.selected) then message("Mochila já reforçada."); return end
   Achievements.record(p,"bag_upgrade"); onDirty(); repairBackpack(p.Character); equip(); send(); message("Mochila reforçada: +4 espaços!"); return
  end
  if slot.id=="treasure_map" then
   local map=require(script.Parent:WaitForChild("Cartography"))
   if not map.treasure(p) then message("Nenhum tesouro novo disponível."); return end
   slot.n-=1; if slot.n==0 then currentContext().inventory.slots[currentContext().inventory.selected]=false end
   Achievements.record(p,"map_used"); currentContext().inventory.revision+=1; onDirty(); equip(); send(); message("Um X foi marcado no mapa."); return
  end
  return
 end
 if cooking[p] then stopCook(p) end
 if eating[p] then stopEat(p) end
 if action=="favorite" or action=="sortBag" or action=="sortChest" or action=="quickStack" then
  local inv=currentContext().inventory
  if not usable() or inv.revision~=c then send(ack); return end
  local changed=false
  if action=="favorite" and Items.validIndex(a,inv) and inv.slots[a] and not inv.slots[a].temporary then
   inv.slots[a].favorite=if inv.slots[a].favorite then nil else true
   if inv.slots[a].favorite then Achievements.record(p,"favorite") end
   inv.revision+=1; changed=true
  elseif action=="sortBag" then
   ChestRules.sort(Items,inv.slots,10); inv.revision+=1; changed=true
  elseif action=="sortChest" then changed=Buildings.sortChest(a)
  elseif action=="quickStack" then
   changed=Buildings.quickStack(inv)
   if changed then Achievements.record(p,"quickStack") end
   message(if changed then "Itens guardados." else "Nenhum baú compatível com espaço.")
  end
  if changed then onDirty(); equip() end
  send(ack); return
 end
 if action=="crushFossil" then
  if not usable() or c~=currentContext().inventory.revision then send(ack); return end
  local crusher=Buildings.crusherTarget(a,b)
  if crusher then Minerals.crush(p,crusher) end
  send(ack); return
 end
 if action=="sleep" then
  if not usable() then return end
  local id,reason=Buildings.sleep(a)
  if id then
   Achievements.record(p,"sleep"); contexts[p].bed=id; onDirty(); message("Ponto de renascimento salvo.")
  elseif reason then message(reason) end
  return
 end
 if action=="potOpen" then
  if usable() and Buildings.openPot(a) then contexts[p].furnaceSession=nil else message("Aproxime-se da panela.") end
  return
 end
 if action=="chestOpen" then if root() and Buildings.openChest(a,b) then contexts[p].furnaceSession=nil else message("Aproxime-se do baú e tente novamente.") end; return end
 if action=="furnaceOpen" then local kind,id=Benches.demolitionTarget(p,a,b); if kind~="furnace" or not openFurnace(p,id) then message("Aproxime-se da fornalha.") end; return end
 if action=="chestRead" then remote:FireClient(currentContext().player,"chestState",a,Buildings.chestState(a)); return end
 if action=="select" then
  if Inv.select(currentContext().inventory,a) then onDirty() end
  send(ack); equip()
 elseif action=="move" or action=="split" then
  if c~=currentContext().inventory.revision then send(ack); return end
  if Inv.move(Items,currentContext().inventory,a,b,action=="split") then onDirty() end
  send(ack); equip()
 elseif action=="equipArmor" or action=="unequipArmor" then
  if not usable() or c~=currentContext().inventory.revision then send(ack); return end
  local changed=if action=="equipArmor" then Inv.equip(Items,currentContext().inventory,a,b) else Inv.unequip(Items,currentContext().inventory,a,b)
  if changed then
   if action=="equipArmor" then if b=="head" or b=="chest" or b=="legs" then Achievements.record(currentContext().player,"armor_wear") else Achievements.record(currentContext().player,"accessory_wear") end end
   onDirty(); armor(); equip()
  end; send(ack)
 elseif action=="craft" then
  if not root() or c~=currentContext().inventory.revision then send(ack); return end
  for _,recipe in ipairs(Recipes) do
   if recipe.id==a then
    if recipe.unlock and not Account.owns(currentContext().player,recipe.unlock) then message("Desbloqueie este conjunto no Ateliê."); send(ack); return end
    if recipe.station=="bench" and not Benches.near(root().Position) then message("Aproxime-se de uma bancada."); send(ack); return end
    if recipe.station=="anvil" and not Benches.near(root().Position,"anvil") then message("Aproxime-se de uma bigorna."); send(ack); return end
     if recipe.station=="loom" and not Benches.near(root().Position,"loom") then message("Aproxime-se de um tear."); send(ack); return end
    local totals,list=Buildings.supplies()
    local ok,err,needed=Inv.craft(Items,currentContext().inventory,recipe,totals)
    if ok then
     Buildings.withdraw(list,needed)
     Achievements.record(p,"make_"..recipe.output)
     if next(needed) then Achievements.record(p,"smart") end
     remote:FireClient(p,"supplies",(Buildings.supplies()))
     remote:FireClient(currentContext().player,"sfx",if recipe.station=="anvil" then "anvil" else "craft")
     remote:FireClient(currentContext().player,"crafted")
     local key=({strange_miniature="miniature_craft",bee_scroll="bee_scroll_craft",abissalite_sword="abissalite_blade",iron_daggers="daggers_craft",ruby_staff="ruby_staff_craft",wood_crossbow="crossbow_craft",arrow_abissalite="abissalite_arrows",abissalite_maul="maul_craft",wood_bow="bow_craft",arrow_stone="arrow_craft",arrow_iron="iron_arrows",arrow_tusk="tusk_arrows",loom="loom_craft",painting_landscape="painting",painting_sunset="painting",abissalite_lantern="abissalite_lantern",colored_torch="color_torch",bench="bench_craft",stone_pickaxe="stone",stone_axe="axe_craft",stone_sword="sword_craft",furnace="furnace_craft",torch="torch_craft",wood_hammer="hammer",stone_hammer="hammer",chest="chest_craft",campfire="fire_craft",anvil="anvil_craft",iron_pickaxe="iron_pick",iron_sword="iron_blade",iron_axe="iron_wood",iron_helmet="iron_armor",iron_chestplate="iron_armor",iron_leggings="iron_armor"})[recipe.output]
     if key then Achievements.record(currentContext().player,key,recipe.count or 1)
     elseif BuildModels.isPiece(recipe.output) then
      if BuildModels.canonical(recipe.output)=="wood_foundation" then Achievements.record(currentContext().player,"foundation_craft",recipe.count or 1) end
      if Items.recipeCategory(recipe.output)=="construction" then Achievements.record(currentContext().player,"pieces",recipe.count or 1); if (Items.Definitions[recipe.output].buildBase or recipe.output):sub(1,6)=="stone_" then Achievements.record(currentContext().player,"stone_build",recipe.count or 1) end end
     end
     onDirty(); equip(); message("Fabricado: "..Items.Definitions[recipe.output].name,recipe.output)
    else remote:FireClient(currentContext().player,"sfx","invalid"); message(err) end
    break
   end
  end
  send(ack)
 elseif action=="plantSeed" then
  if not usable() or c~=currentContext().inventory.revision or currentContext().player:GetAttribute("WildsLayer")~="surface" then send(ack); return end
  local _,slot=selected(); local hr=root(); local head=currentContext().player.Character:FindFirstChild("Head")
  if not slot or (slot.id~="tree_seed" and slot.id~="strange_miniature") or not head or typeof(a)~="Vector3" or not ((a-hr.Position).Magnitude<=22) then send(ack); return end
  local d=a-head.Position
  if d.Magnitude<.05 then send(ack); return end
  local ray=RaycastParams.new(); ray.FilterType=Enum.RaycastFilterType.Exclude; ray.FilterDescendantsInstances={currentContext().player.Character,dropFolder,fallFolder}; ray.IgnoreWater=false
  local hit=workspace:Raycast(head.Position,d.Unit*(d.Magnitude+.75),ray)
  if not hit or hit.Instance~=workspace.Terrain or (hit.Position-a).Magnitude>2 or hit.Normal.Y<.72 or (hit.Material~=Enum.Material.Grass and hit.Material~=Enum.Material.LeafyGrass and hit.Material~=Enum.Material.Ground) then message("Plante em terra firme."); send(ack); return end
  local pos=hit.Position; local cx,cz=math.floor(pos.X/64),math.floor(pos.Z/64)
  local entry=Chunk.entry(cx,cz)
  local sea=Water.surfaceAt(pos)
  if not entry or not Chunk.land(cx,cz) or (sea and sea>pos.Y) or math.abs(pos.Y-Chunk.height(pos.X,pos.Z))>5 then message("Plante em terra firme."); send(ack); return end
  local q=OverlapParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={currentContext().player.Character,workspace.Terrain,dropFolder,fallFolder}
  local blocked=false
  for _,part in ipairs(workspace:GetPartBoundsInBox(CFrame.new(pos+Vector3.new(0,3,0)),Vector3.new(11,6,11),q)) do
   if part.CanCollide then blocked=true; break end
  end
  if blocked then message("Não há espaço para plantar."); send(ack); return end
  if slot.id=="strange_miniature" then
   local ok,why=King.summon(currentContext().player,pos)
   if ok then
    slot.n-=1; if slot.n<=0 then currentContext().inventory.slots[currentContext().inventory.selected]=false end
    currentContext().inventory.revision+=1; Achievements.record(currentContext().player,"king_summon"); onDirty(); equip(); message("O Forest King está despertando...")
   else message(why) end
   send(ack); return
  end
  local rng=Random.new()
  if Edits.plant(cx,cz,"Tree_P_"..Http:GenerateGUID(false),{pos.X,pos.Y-.1,pos.Z},entry.folder,rng:NextInteger(1,4),rng:NextNumber(0,2*math.pi)) then
   slot.n-=1; if slot.n<=0 then currentContext().inventory.slots[currentContext().inventory.selected]=false end
   remote:FireAllClients("plant",nil,pos,slot.id,currentContext().player.UserId)
   currentContext().inventory.revision+=1; Achievements.record(currentContext().player,"plant_tree"); Achievements.record(currentContext().player,"grove_50"); Achievements.record(currentContext().player,"plant_ten"); onDirty(); equip(); message("Semente plantada.")
  else message("Limite de árvores plantadas atingido.") end
  send(ack)
 elseif action=="clearStump" then
  local _,slot=selected(); local hr=root(); local head=currentContext().player.Character and currentContext().player.Character:FindFirstChild("Head")
  if not usable() or not slot or not BuildModels.isHammer(slot.id) or not head or c~=currentContext().inventory.revision or dropCount>=MAX_DROPS or currentContext().player:GetAttribute("WildsLayer")~="surface" or typeof(a)~="Vector3" or not ((a-hr.Position).Magnitude<=22) or typeof(b)~="Instance" or not b:IsA("BasePart") then send(ack); return end
  local id=b:GetAttribute("WildsStumpId"); local d=a-head.Position
  if type(id)~="string" or d.Magnitude<.05 or not b.Parent then send(ack); return end
  local k=b.Parent.Name; local x,z=k:match("^(-?%d+):(-?%d+)$"); local cx,cz=tonumber(x),tonumber(z)
  if not cx or not cz then send(ack); return end
  local entry=Chunk.entry(cx,cz)
  if not entry or entry.folder~=b.Parent then send(ack); return end
  local ray=RaycastParams.new(); ray.FilterType=Enum.RaycastFilterType.Exclude; ray.FilterDescendantsInstances={currentContext().player.Character,dropFolder,fallFolder}
  local hit=workspace:Raycast(head.Position,d.Unit*(d.Magnitude+.65),ray)
  if hit and hit.Instance==b and (hit.Position-a).Magnitude<=2 and Edits.clearStump(cx,cz,id) then
   local pos=b.Position; b:Destroy(); addDrop(Http:GenerateGUID(false),"tree_seed",1,pos+Vector3.new(0,1,0),os.time()+1); onDirty(); message("Toco removido.")
  end
  send(ack)
 elseif action=="glaze" then
  if not usable() or c~=currentContext().inventory.revision then send(ack); return end
  local _,slot=selected()
  if not slot or slot.id~="glass" then send(ack); return end
  local ok,err=Buildings.glaze(a,b)
  if ok then
   if p:GetAttribute("WildsGameMode")~="free" then slot.n-=1; if slot.n==0 then currentContext().inventory.slots[currentContext().inventory.selected]=false end end
   currentContext().inventory.revision+=1; Achievements.record(currentContext().player,"glass_window"); onDirty(); equip()
  end
  message(err); send(ack)
 elseif action=="place" then
  if not root() or c~=currentContext().inventory.revision then send(ack); return end
  local _,slot=selected()
  if not slot then send(ack); return end
  local ok,err,contact
  if BuildModels.isPiece(slot.id) then
   ok,contact=Buildings.place(slot.id,a,b); err=if ok then "Construção posicionada." else "Encaixe inválido."
  elseif slot.id=="bench" or slot.id=="furnace" or slot.id=="anvil" or slot.id=="loom" then
   if type(b)=="table" then local candidate=Buildings.stationCandidate(slot.id,a,b); if candidate then ok,err,contact=Benches.place(currentContext().player,a,0,slot.id,candidate) end
   else ok,err,contact=Benches.place(currentContext().player,a,b,slot.id) end
  end
  if not err then err="Encaixe inválido." end
  if ok then
   remote:FireAllClients("sfx","build",contact,slot.id,currentContext().player.UserId)
   if slot.id=="bench" then Achievements.record(currentContext().player,"bench")
   elseif slot.id=="furnace" then Achievements.record(currentContext().player,"furnace")
   elseif slot.id=="anvil" then Achievements.record(currentContext().player,"anvil_place")
   elseif slot.id=="loom" then Achievements.record(currentContext().player,"loom_place")
   elseif slot.id=="torch" or slot.id=="colored_torch" then Achievements.record(currentContext().player,"torch")
   elseif slot.id=="campfire" then Achievements.record(currentContext().player,"fire_place")
   elseif BuildModels.isPiece(slot.id) then
    if slot.id=="wood_foundation" then Achievements.record(currentContext().player,"foundation") end
    if Items.recipeCategory(slot.id)=="construction" then Achievements.record(currentContext().player,"home"); Achievements.record(currentContext().player,"architect") end
    if slot.id:sub(1,6)=="stone_" then Achievements.record(currentContext().player,"stone_place") end
    if slot.id=="wood_fence" or slot.id=="wood_gate" then Achievements.record(currentContext().player,"fence_place") end
    if slot.id=="painting_landscape" or slot.id=="painting_sunset" then Achievements.record(currentContext().player,"painting_place") end
    Achievements.record(p,"place_"..slot.id)
    if slot.id=="chest" then Achievements.record(currentContext().player,"chest") end
   end
   if p:GetAttribute("WildsGameMode")~="free" then slot.n-=1; if slot.n==0 then currentContext().inventory.slots[currentContext().inventory.selected]=false end end
   currentContext().inventory.revision+=1; onDirty(); equip()
  end
  message(err); send(ack)
 elseif action=="demolishCancel" then
  demolitionRequests[p]=nil; send(ack)
 elseif action=="demolish" or action=="demolishConfirm" then
  local _,slot=selected()
  if not usable() or not slot or not BuildModels.isHammer(slot.id) then demolitionRequests[p]=nil; send(ack); return end
  local point,model
  if action=="demolishConfirm" then
   local ticket=demolitionRequests[p]; demolitionRequests[p]=nil
   if not ticket or ticket.token~=a or os.clock()>ticket.expires or ticket.char~=p.Character or ticket.layer~=p:GetAttribute("WildsLayer") then message("Confirmação expirada."); send(ack); return end
   point,model=ticket.point,ticket.model
  else
   demolitionRequests[p]=nil; point,model=a,b
  end
  local kind=Buildings.demolitionTarget(point,model)
  local building=kind~=nil
  if not kind then kind=Benches.demolitionTarget(p,point,model) end
  if not kind then message("Não foi possível alcançar essa construção."); send(ack); return end
  if action=="demolish" and protectedDemolition[kind] then
   local token=Http:GenerateGUID(false)
   demolitionRequests[p]={token=token,point=point,model=model,char=p.Character,layer=p:GetAttribute("WildsLayer"),expires=os.clock()+20}
   send(ack); remote:FireClient(p,"demolishConfirm",token,kind,model); return
  end
  local canDrop=function(n) return dropCount+n<=MAX_DROPS end
  local loot,at
  if building then loot,at=Buildings.demolish(point,canDrop,model) else loot,at=Benches.demolish(p,point,canDrop,model) end
  if loot then remote:FireAllClients("sfx","demolish",at); for _,item in ipairs(loot) do addDrop(Http:GenerateGUID(false),item.id,item.n,at,os.time()+1) end; onDirty(); message("Construção desmontada.")
  else message("Não foi possível desmontar essa construção.") end
  send(ack)
 elseif action=="chest" then
  if c==currentContext().inventory.revision and Buildings.transfer(a,currentContext().inventory,b) then onDirty(); equip() end
  remote:FireClient(currentContext().player,"chestState",a,Buildings.chestState(a)); send(ack)
 elseif action=="furnace" then
  local hr=root()
  if not hr or c~=currentContext().inventory.revision or type(b)~="table" or type(a)~="string" then send(ack); return end
  if b.role~="ore" and b.role~="fuel" and b.role~="output" then send(ack); return end
  local state=if contexts[p].furnaceSession==a then Benches.access(a,hr.Position,p:GetAttribute("WildsLayer") or "surface") else nil
  if not state then message("Aproxime-se da fornalha."); send(ack); return end
  local outputKind=Furnace.output(state)
  local n=Furnace.transfer(Items,currentContext().inventory,state,b.role,b.index,b.deposit==true,b.half==true,Inv.add)
  if n>0 then if b.role=="output" and b.deposit~=true then Achievements.record(currentContext().player,if outputKind=="iron_bar" then "bars" elseif outputKind=="glass" then "glass_make" else "charcoal",n) end; onDirty(); equip() else message("Item incompatível ou sem espaço.") end
  send(ack)
  remote:FireClient(currentContext().player,"furnace",a,state)
 elseif action=="discard" then
  if not root() or c~=currentContext().inventory.revision or dropCount>=MAX_DROPS then send(ack); return end

  local hr=root(); local which=currentContext().player:GetAttribute("WildsLayer") or "surface"
  local look=hr.CFrame.LookVector
  local flat=Vector3.new(look.X,0,look.Z)
  local direction=if flat.Magnitude>.01 then flat.Unit else Vector3.new(0,0,-1)
  local from=hr.Position+Vector3.new(0,.25,0)
  local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude
  q.FilterDescendantsInstances={currentContext().player.Character,dropFolder,fallFolder}; q.IgnoreWater=true; q.RespectCanCollide=true
  local hit=workspace:Raycast(from,direction*9,q)
  local reach=if hit then math.max(0,hit.Distance-1) else 9
  local p=hr.Position+direction*reach
  if Layers.underground(which) then
   local _,clearance=(if which=="deep" then Deep.height else Caves.height)(p.X,p.Z)
   if clearance<9 then p=hr.Position end
  end
  local floor=workspace:Raycast(Vector3.new(p.X,from.Y+.5,p.Z),Vector3.new(0,-20,0),q)
  local y=if floor and floor.Normal.Y>.35 then floor.Position.Y+.7 else ground(p.X,p.Z)+.7
  if Layers.fromY(y)~=which or math.abs(y-hr.Position.Y)>18 then
   p=hr.Position; y=ground(p.X,p.Z)+.7
  end
  if Layers.fromY(y)~=which or math.abs(y-hr.Position.Y)>18 then send(ack); return end
  local s=Inv.take(Items,currentContext().inventory,a)
  if s then
   local id=Http:GenerateGUID(false)
   addDrop(id,s.id,s.n,Vector3.new(p.X,y,p.Z),os.time())
   drops[id].discardOwner=currentContext().player.UserId
   throws[id]={origin=from,start=workspace:GetServerTimeNow(),duration=.46}
   spawnDrop(id,drops[id])
   remote:FireClient(currentContext().player,"sfx","drop")
   onDirty(); equip()
  end
  send(ack)
 end
end)
function Minerals.crush(p,m)
 if not selectPlayer(p) or not usable() then return end
 local ctx=contexts[p]
 local hr=root()
 local delta=m.PrimaryPart.Position-hr.Position
 if delta.Magnitude>12 or os.clock()<(ctx.nextCrush or 0) then return end
 ctx.nextCrush=os.clock()+.45
 local params=RaycastParams.new()
 params.FilterDescendantsInstances={p.Character,m}
 params.FilterType=Enum.RaycastFilterType.Exclude
 if workspace:Raycast(hr.Position,delta,params) then return end
 local _,slot=selected()
 if not slot or slot.id~="fossil" or slot.n<1 then message("Selecione um fóssil para usar o triturador."); return end
 local inv=ctx.inventory
 local roll=math.random(1,100)
 local id=if roll<=55 then "stone" elseif roll<=80 then "coal" elseif roll<=96 then "iron_ore" else "manekita"
 slot.n-=1
 if slot.n==0 then inv.slots[inv.selected]=false end
 if Inv.add(Items,inv,id,1)==0 then
  slot.n+=1; inv.slots[inv.selected]=slot
  message("Sem espaço no inventário."); return
 end
 onDirty(); equip()
 remote:FireAllClients("sfx","stoneBreak",m.PrimaryPart.Position,"stone",hr.Position)
 Achievements.record(p,"crush")
 message("Triturador +1 "..Items.Definitions[id].name,id)
end

function Survival.init(record,p,canEdit,dirty)
 allowed=canEdit; onDirty=dirty
 Benches.init(record,function(who,id) if selectPlayer(who) then openFurnace(who,id) end end)
 Graves.init(contexts,dirty,function(who,text) remote:FireClient(who,"notice",text) end)
 Relics.init(contexts,canEdit,dirty)
 Buildings.init(record,p,canEdit,dirty,function(who,...) if who and who.Parent then remote:FireClient(who,...) end end,contexts)
 drops=record.drops or {}
 for id,e in pairs(drops) do
  if type(e.id)=="string" then e.id=Items.resolve(e.id) end
  if type(id)=="string" and id:sub(1,7)=="sacred_" then e.sacred=true end
 end
 for _,e in pairs(record.buildings or {}) do if type(e.slots)=="table" then for _,slot in pairs(e.slots) do if type(slot)=="table" then slot.id=Items.resolve(slot.id) end end end end
 for _ in pairs(drops) do dropCount+=1 end
 dropFolder=Instance.new("Folder"); dropFolder.Name="WorldDrops"; dropFolder.Parent=workspace
 fallFolder=Instance.new("Folder"); fallFolder.Name="FallingTrees"; fallFolder.Parent=workspace
 local function creatureDrop(id,n,at) if dropCount<MAX_DROPS then addDrop(Http:GenerateGUID(false),id,n,at,os.time()); onDirty() end end
 Creatures.init(creatureDrop,dirty)
 King.init(record,dirty,Creatures.targets(),canEdit,creatureDrop)
 Rewards.init(function(p) return started and allowed and allowed(p) end,function(p,hits) remote:FireAllClients("combatHits",hits,p.UserId) end,function(center) groundEffect(center,true) end,function(key,at) remote:FireAllClients("sfx",key,at) end)
 Bees.init(creatureDrop,function(p,hits) remote:FireAllClients("combatHits",hits,p.UserId) end,function(p) return started and allowed and allowed(p) end)
 Dead.init(function(p) local ctx=contexts[p]; local slot=ctx and ctx.inventory.slots[ctx.inventory.selected]; return started and allowed and allowed(p) and slot and slot.id=="dead_grimoire" end,function(p,msg) remote:FireClient(p,"notice",msg) end,function(p,hits) remote:FireAllClients("combatHits",hits,p.UserId) end,function(kind,at,owner) remote:FireAllClients(kind,at,owner) end)
 Bees.setSoulCapture(Dead.capture,Dead.targets)
 Dead.setBeeHooks(Bees.soulTargets,Bees.soulHit)
 King.setAllyTargets(Dead.targets)
end
function Survival.add(p,saved,savedHunger)
 if contexts[p] then return end
 local limits=Items.limits(saved and saved.limits)
 p:SetAttribute("MaxHunger",limits.hunger); p:SetAttribute("MaxMana",limits.mana)
 contexts[p]={deadlines=saved and saved.deadlines or {},bed=saved and saved.bed,limits=limits,fruitSites=saved and saved.fruitSites or {},player=p,lastAttack=-10,lastAction=0,lastSync=0,actionTokens=24,lastRepair=0,inventory=Inv.new(Items,saved),hunger=math.clamp(tonumber(savedHunger) or limits.hunger,0,limits.hunger),mana=limits.mana,manaUnlocked=type(saved)=="table" and saved.manaUnlocked==true}
 Graves.join(contexts[p],saved)
 for id,t in pairs(contexts[p].deadlines) do p:SetAttribute(id.."Ready",t) end
 for id in pairs(contexts[p].fruitSites) do p:SetAttribute("PickedFruit_"..id,true) end
 hungerChanged(p,contexts[p])
 local function attached(c) if selectPlayer(p) then attachCharacter(c) end end
 p.CharacterAdded:Connect(function(c) task.defer(attached,c) end)
 p.CharacterAppearanceLoaded:Connect(function(c) task.defer(attached,c) end)
 p.CharacterRemoving:Connect(function(c) Buildings.wake(p); AccessoryModels.effects(c,false,false); local ctx=contexts[p]; if ctx then ctx.crossbow=nil; ctx.mana=ctx.limits.mana end end)
 if p.Character then task.defer(attached,p.Character) end
 selectPlayer(p); send()
end
function Survival.remove(p)
 Flail.clear(p); Dead.remove(p); Proto.remove(p)
 local c=contexts[p]; if not c then return nil end
 Fishing.stop(c)
 stopCook(p); stopEat(p); Bees.remove(p); Rewards.remove(p); demolitionRequests[p]=nil; contexts[p]=nil; Buildings.removePlayer(p)

 return {graves=if next(c.graves) then c.graves else nil,deadlines=c.deadlines,bed=c.bed,limits=c.limits,fruitSites=c.fruitSites,slots=c.inventory.slots,selected=c.inventory.selected,gear=c.inventory.gear,upgraded=c.inventory.upgraded==true,manaUnlocked=c.manaUnlocked==true}
end
function Survival.bedSpawn(p)
 local c=contexts[p]
 if c then return Buildings.bedSpawn(c.bed) end
end
Survival.sleeping=Buildings.sleeping
Survival.wake=Buildings.wake
function Survival.prepareBuildings(position,layer)
 return Buildings.prepare(position,layer)
end
function Survival.start()
 started=true
 Flail.init(function(p) local ctx=contexts[p]; local slot=ctx and ctx.inventory.slots[ctx.inventory.selected]; return started and allowed and allowed(p) and slot and slot.id=="iron_flail" end,function(p,at,amount,dead,kind) remote:FireAllClients("combatHits",{{at=at,amount=amount,dead=dead,kind=kind}},p.UserId) end,function(key,at) remote:FireAllClients("sfx",key,at) end)
 local accumulated=0
 Run.Heartbeat:Connect(function(dt) if not started then return end; Flail.tick(); Proto.tickGrapples(contexts); accumulated+=dt; if accumulated>=.05 then local elapsed=accumulated; accumulated=0; Dead.tick(math.min(elapsed,.12),contexts); Creatures.tick(contexts); King.tick(contexts,math.min(elapsed,.12)); tickArrows(math.min(elapsed,.12)); tickWaves(math.min(elapsed,.12)); tickOrbs(math.min(elapsed,.12)); Proto.tick(contexts,orbs,math.min(elapsed,.12)); Bees.tick(math.min(elapsed,.12),contexts); Rewards.tick(math.min(elapsed,.12),contexts) end end)
 task.spawn(function()
  while started do
   local stationTick=os.clock()-lastStation>=.18
   if stationTick then lastStation=os.clock(); Buildings.tickAll(contexts); if Benches.tickAll(contexts) then onDirty() end end
   pickupTick()
   for p,ctx in pairs(contexts) do
    if stationTick then Graves.tick(ctx,p.Parent and allowed(p)) end
    if p.Parent and selectPlayer(p) and usable() then
     tickHunger(p); tickEat(p); tickCook(p)
     if contexts[p].fishing then
      local _,slot=selected()
      Fishing.tick(contexts[p],not Buildings.sleeping(p) and root(),slot,function()
       onDirty(); send()
      end,function(item,zone,hr)
       if item=="chest" then
        Buildings.landChest(hr,require(RS.FishingRules).loot(zone,Random.new()))
       elseif Inv.add(Items,contexts[p].inventory,item,1)==0 then
        if dropCount<MAX_DROPS then
         addDrop(Http:GenerateGUID(false),item,1,hr.Position,os.time(),p.UserId)
        else
         local slots=table.create(27,false); slots[1]={id=item,n=1}
         Buildings.landChest(hr,slots)
        end
       end
       Achievements.catch(p,item,zone,Items.Definitions[item].tierFish)
       if not Achievements.hasProgress(p,"angler_fisher_book") and math.random(100)<=5 and Achievements.claimBook(p) and Inv.add(Items,contexts[p].inventory,"fisher_book",1)==0 then
        if dropCount<MAX_DROPS then addDrop(Http:GenerateGUID(false),"fisher_book",1,hr.Position,os.time(),p.UserId)
        else
         local slots=table.create(27,false); slots[1]={id="fisher_book",n=1}
         Buildings.landChest(hr,slots)
        end
       end
       onDirty(); equip(); send()
      end)
     end
     if os.clock()-currentContext().lastRepair>=.5 then
      currentContext().lastRepair=os.clock()
      local ok,err=pcall(function() repairBackpack(p.Character); armor(); equip() end)
      if not ok then warn("Survival equipment refresh:",err) end
     end
     if stationTick then
      Buildings.tick(root())
      local id=contexts[p].furnaceSession
      local state=if id then Benches.access(id,root().Position,p:GetAttribute("WildsLayer") or "surface") else nil
      if id and not state then contexts[p].furnaceSession=nil; remote:FireClient(p,"furnace",id,nil); id=nil end
      p:SetAttribute("NearWorkbench",Benches.near(root().Position))
      p:SetAttribute("NearAnvil",Benches.near(root().Position,"anvil"))
       p:SetAttribute("NearLoom",Benches.near(root().Position,"loom"))
      local signature=state and table.concat({Furnace.input(state),state.ore,state.output,state.wood,state.coal,state.charcoal,state.energy,math.floor(state.remaining*5)},":")
      if id and (id~=currentContext().lastFurnaceId or signature~=currentContext().lastFurnaceSignature) then currentContext().lastFurnaceId,currentContext().lastFurnaceSignature=id,signature; remote:FireClient(p,"furnace",id,state) end
     end
    else
     if contexts[p] then Fishing.stop(contexts[p]); contexts[p].hungerTick=os.clock(); if not root() or p:GetAttribute("WildsTransition") or not p:GetAttribute("WildsSpawnReady") then
      if cooking[p] then stopCook(p) end; if eating[p] then stopEat(p) end
      contexts[p].furnaceSession=nil
      local c=contexts[p]; c.sprint=false; c.crouch=false; c.cloakTime=0; c.trailTime=0
      if p.Character then p.Character:SetAttribute("WildsCrouching",false); p.Character:SetAttribute("WildsBootBoost",false); p.Character:SetAttribute("WildsStealth",false); AccessoryModels.effects(p.Character,false,false) end
     end end
    end
   end
   task.wait(.09)
  end
 end)
end
function Survival.merchantReward(p,at)
 if dropCount>=MAX_DROPS or not allowed(p) then return false end
 Achievements.record(p,"rescue")
 addDrop(Http:GenerateGUID(false),"merchant_station",1,at,os.time()+2,p.UserId)
 onDirty()
 return true
end
function Survival.give(p,id,n,admin)
 if not workspace:GetAttribute("WildsFreeWorld") or (not admin and p:GetAttribute("WildsGameMode")~="free") or not Items.Definitions[id] or not contexts[p] or not selectPlayer(p) or not usable() then return 0 end
 local added=Inv.add(Items,currentContext().inventory,id,math.clamp(math.floor(n),1,999)); onDirty(); equip(); send(); return added or 0
end
function Survival.maxHP(p) return contexts[p].limits.hp end
function Survival.pickFruit(p,key)
 if not contexts[p] or not selectPlayer(p) or not usable() then return end
 local ctx=contexts[p]
 if ctx.fruitSites[key] then message("Você já colheu esta fruta."); return end
 if Inv.add(Items,ctx.inventory,"primordial_fruit",1)==0 then message("Inventário cheio."); return end
 Achievements.record(p,"pick_fruit"); ctx.fruitSites[key]=true; p:SetAttribute("PickedFruit_"..key,true); onDirty(); equip(); send(); message("Fruta Primordial")
end
function Survival.hunger(p) local c=contexts[p]; return c and c.hunger end
function Survival.death(p,char,at,layer)
 if not selectPlayer(p) then return end
 local c=contexts[p]
 c.furnaceSession=nil; c.channel=nil; c.jump=false; c.shield=nil
 Buildings.closeChest(); Fishing.stop(c)
 Graves.death(c,char,at,layer)
 send()
end
function Survival.resetHunger(p)
 local c=contexts[p]; if not c then return end
 stopEat(p); stopCook(p); c.hunger=c.limits.hunger*.5; c.starveTime=0; c.healTime=0; c.sprint=false; c.crouch=false; c.trailTime=0; c.cloakTime=0; hungerChanged(p,c)
end
function Survival.hungerSnapshot()
 local out={}; for p,c in pairs(contexts) do out[tostring(p.UserId)]=c.hunger end; return out
end
function Survival.snapshot()
 local out={}
 for p,c in pairs(contexts) do out[tostring(p.UserId)]={graves=if next(c.graves) then c.graves else nil,deadlines=c.deadlines,bed=c.bed,limits=c.limits,fruitSites=c.fruitSites,slots=c.inventory.slots,selected=c.inventory.selected,gear=c.inventory.gear,upgraded=c.inventory.upgraded==true,manaUnlocked=c.manaUnlocked==true} end
 return out,drops
end
return Survival


