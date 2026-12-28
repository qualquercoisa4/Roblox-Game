local RS=game:GetService("ReplicatedStorage")
local Http=game:GetService("HttpService")
local Tween=game:GetService("TweenService")
local Bank=require(RS:WaitForChild("MeshBank"))
local compact=require(RS:WaitForChild("ConstructionColliders"))
local Shapes=require(RS:WaitForChild("BuildModels"))
local Skins=require(RS:WaitForChild("CosmeticVisuals"))
local Atelier=require(RS:WaitForChild("Atelier"))
local Kit=require(RS:WaitForChild("ConstructionCatalog"))
local Fence=require(RS:WaitForChild("FenceRules"))
local Painting=require(RS:WaitForChild("PaintingArt"))
local Rules=require(RS:WaitForChild("BuildRules"))
local Items=require(RS:WaitForChild("Items"))
local ChestRules=require(RS:WaitForChild("ChestRules"))
local Chunk=require(script.Parent:WaitForChild("Chunks"))
local Caves=require(script.Parent:WaitForChild("Caves"))
local Deep=require(script.Parent:WaitForChild("DeepCaves"))
local Layers=require(RS:WaitForChild("LayerRules"))
local Achievements=require(script.Parent:WaitForChild("Achievements"))
local Relics=require(script.Parent.Relics)
local collected,players
local covers={
 frozen={"Segure uma tocha por 5 s","Baú Congelado"},
 rooted={"Cortar com machado de ferro","Baú Enraizado"},
 petrified={"Quebrar com picareta","Baú Fossilizado"},
}
local function chestMilestones(p,e)
 if e.variant then Achievements.record(p,"find_"..e.variant); return end
 if e.mine then Achievements.record(p,if e.camp then "camp_mine" else "mine_chest"); return end
 if e.camp then Achievements.record(p,"camp_visit"); Achievements.record(p,"camp_chest") end
 if e.ruin and not e.mine then
  Achievements.record(p,"snow_ruin")
  Achievements.record(p,"ruin_chest")
  if require(script.Parent.Cartography).marked(p,e.ruin) then Achievements.record(p,"marked_treasure") end
 end
end
local B={}
local records,folder,allowed,dirty,notify
local worldSeed,landscapePixels
local live,index={},{}
local doorTweens={}
local openChests={}
local sleepers,occupied={},{}
local actors=setmetatable({}, {__mode="kv"})
function B.setPlayer(p) actors[coroutine.running()]=p end
local function currentActor()
 return assert(actors[coroutine.running()],"Missing building actor")
end
function B.removePlayer(p) B.wake(p); openChests[p]=nil end
local count=0
local MAX=2500
local function pos(e) return Vector3.new(e.p[1],e.p[2],e.p[3]) end
local function cell(p) return math.floor(p.X/64)..":"..math.floor(p.Z/64) end
local Sites=require(script.Parent.MapSites)
local function indexAdd(id,e) Sites.building(id,e); local k=cell(pos(e)); index[k]=index[k] or {}; index[k][id]=true end
local function indexRemove(id,e) Sites.building(id,e,true); local k=cell(pos(e)); if index[k] then index[k][id]=nil end end
local function near(e,reach)
 local h=currentActor().Character and currentActor().Character:FindFirstChild("HumanoidRootPart")
 return h and e.layer==(currentActor():GetAttribute("WildsLayer") or "surface") and (pos(e)-h.Position).Magnitude<=reach
end
local function prompt(part,action,object,fn,covered)
 local p=Instance.new("ProximityPrompt"); p.ActionText=action; p.ObjectText=object; p.MaxActivationDistance=18; p.RequiresLineOfSight=not covered; p.Parent=part
 p.Triggered:Connect(function(who) if allowed(who) then B.setPlayer(who); fn() end end)
end
local function door(m,e,animate)
 local leaf=m:FindFirstChild("DoorLeaf"); if not leaf then return end
 local closed=CFrame.new(pos(e))*CFrame.Angles(0,e.angle,0)*CFrame.new(if e.kind=="wood_gate" then -.55*4 else -.715*4,0,0)
 local target=closed*CFrame.Angles(0,if e.open then math.pi/2 else 0,0)
 -- Smooth hinge rotation; no permanent frame update.
 local old=doorTweens[m]; if old then old:Cancel(); doorTweens[m]=nil end
 if not animate then leaf:PivotTo(target); return end
 local value=Instance.new("CFrameValue"); value.Value=leaf:GetPivot()
 local connection=value:GetPropertyChangedSignal("Value"):Connect(function() if leaf.Parent then leaf:PivotTo(value.Value) end end)
 local tween=Tween:Create(value,TweenInfo.new(.32,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{Value=target})
 doorTweens[m]=tween
 tween.Completed:Once(function() connection:Disconnect(); value:Destroy(); if doorTweens[m]==tween then doorTweens[m]=nil end end)
 tween:Play()
end
local function addGlass(m,e)
 if m:FindFirstChild("WindowGlass") then return end
 local pane=Instance.new("Part"); pane.Name="WindowGlass"; pane.Size=Vector3.new(6.04,5.08,.24)
 pane.CFrame=CFrame.new(pos(e))*CFrame.Angles(0,e.angle,0)*CFrame.new(0,6.2,0)
 pane.Color=Color3.fromRGB(173,225,237); pane.Material=Enum.Material.Glass; pane.Transparency=.48; pane.Reflectance=.04
 pane.Anchored=true; pane.CanCollide=true; pane.CanTouch=false; pane.CanQuery=true; pane.CastShadow=false; pane.Parent=m
 m:SetAttribute("Glazed",true)
end
-- Links are derived from saved post positions, never saved as duplicate constructions.
local function fenceNeighbors(e)
 local p=pos(e); local cx,cz=math.floor(p.X/64),math.floor(p.Z/64); local out={}
 for dx=-1,1 do for dz=-1,1 do
  for id in pairs(index[(cx+dx)..":"..(cz+dz)] or {}) do
   local other=records[id]
   if other and other~=e and other.layer==e.layer and Fence.is(other.kind) and (pos(other)-p).Magnitude<11 then out[id]=other end
  end
 end end
 return out
end
local function ends(e) return Fence.ends(e.kind,e.p[1],e.p[2],e.p[3],e.angle) end
local function rebuildFence(id,e)
 local m=live[id]; if not m or not Fence.is(e.kind) then return end
 local old=m:FindFirstChild("FenceLinks"); if old then old:Destroy() end
 local links=Instance.new("Folder"); links.Name="FenceLinks"; links.Parent=m
 for _,other in pairs(fenceNeighbors(e)) do
  local a,b=Fence.best(ends(e),ends(other))
  if a then
   for _,height in ipairs({1.68,3.64}) do
    local start=Vector3.new(a.x,a.y+height,a.z); local finish=Vector3.new((a.x+b.x)/2,(a.y+b.y)/2+height,(a.z+b.z)/2)
    local length=(finish-start).Magnitude
    local rail=Instance.new("Part"); rail.Name="FenceRail"; rail.Size=Vector3.new(.40,.48,length+.03); rail.CFrame=CFrame.lookAt((start+finish)/2,finish); rail.Color=Color3.fromRGB(158,113,65); rail.Material=Enum.Material.WoodPlanks; rail.Anchored=true; rail.CanCollide=true; rail.CanQuery=true; rail.CanTouch=false; rail.Parent=links
    Skins.paintBuildPart(rail,Atelier.items[e.skin])
   end
  end
 end
end
local function refreshFences(id,e)
 rebuildFence(id,e)
 for otherId,other in pairs(fenceNeighbors(e)) do rebuildFence(otherId,other) end
end
-- Flat walls use one invisible broad-phase collider. Preserve the visual
-- boards/masonry and all saved identifiers; openings, slopes and moving
-- structures deliberately retain their original collision shapes.
local function wallCollider(m)
 local root=m:GetPivot()
 local lo=Vector3.new(math.huge,math.huge,math.huge)
 local hi=-lo; local solids={}
 for _,p in ipairs(m:GetDescendants()) do
  if p:IsA("BasePart") and p.CanCollide and not p:GetAttribute("Decor") then
   -- Restrict to solid parts; visual decoration must not expand the hitbox.
   local rel=root:ToObjectSpace(p.CFrame)
   local h=p.Size/2
   for x=-1,1,2 do for y=-1,1,2 do for z=-1,1,2 do
    local v=rel:PointToWorldSpace(Vector3.new(h.X*x,h.Y*y,h.Z*z))
    lo=Vector3.new(math.min(lo.X,v.X),math.min(lo.Y,v.Y),math.min(lo.Z,v.Z))
    hi=Vector3.new(math.max(hi.X,v.X),math.max(hi.Y,v.Y),math.max(hi.Z,v.Z))
   end end end
   table.insert(solids,p)
  end
 end
 if #solids==0 then return end
 local box=Instance.new("Part"); box.Name="WallCollision"; box.Size=hi-lo
 box.CFrame=root*CFrame.new((lo+hi)/2); box.Transparency=1; box.Anchored=true
 box.CanCollide=true; box.CanQuery=true; box.CanTouch=false; box.CastShadow=false
 box:SetAttribute("Invisible",true); box.Parent=m
 for _,p in ipairs(solids) do p.CanCollide=false; p.CanQuery=false; p.CanTouch=false end
end
local function held(p)
 local c=players[p]
 local inv=c and c.inventory
 local s=inv and inv.slots[inv.selected]
 return s and s.id
end
local function clearPath(p,e,m,reach)
 local hr=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
 if not h or h.Health<=0 or not hr or (hr.Position-pos(e)).Magnitude>(reach or 18) or (p:GetAttribute("WildsLayer") or "surface")~=e.layer then return false end
 local q=RaycastParams.new()
 q.FilterDescendantsInstances={p.Character,m}
 q.RespectCanCollide=true
 q.IgnoreWater=true
 local lid=pos(e)+Vector3.yAxis*1.5
 if not workspace:Raycast(hr.Position,lid-hr.Position,q) then return true end
 local head=p.Character:FindFirstChild("Head")
 return head and not workspace:Raycast(head.Position,lid-head.Position,q)
end
local function uncover(e,m)
 Relics.fx(e.variant,pos(e)+Vector3.yAxis*1.5)
 e.locked=nil
 m:SetAttribute("ChestCover",nil)
 local prompt=m.PrimaryPart:FindFirstChildOfClass("ProximityPrompt")
 if prompt then prompt.ActionText="Abrir" end
 dirty()
end
local function interact(id,e,m)
 local p=currentActor()
 if not allowed(p) or live[id]~=m or not near(e,18) then return false end
 if e.variant and not clearPath(p,e,m) then return false end
 if e.locked then
  local tool=held(p)
  if not ChestRules.cuts(e.variant,tool,Items.Definitions[tool]) then
   notify(p,"notice",covers[e.variant][1]); return true
  end
  p.Character:SetAttribute("WildsSwingKind","tool")
  p.Character:SetAttribute("WildsSwingAt",workspace:GetServerTimeNow())
  uncover(e,m)
 end
 if openChests[p]~=id then
  openChests[p]=id
  chestMilestones(p,e)
 end
 notify(p,"chestOpen",id,ChestRules.copy(ChestRules.contents(e,p)))
 return true
end
local heat=setmetatable({},{__mode="k"})
local function thaw(contexts)
 for id,m in pairs(live) do
  local e=records[id]
  if not e or not e.locked or e.variant~="frozen" then continue end
  local times=heat[m] or {}
  heat[m]=times
  local now=os.clock()
  for p in pairs(times) do if not contexts[p] then times[p]=nil end end
  for p in pairs(contexts) do
   local tool=held(p)
   if (tool=="torch" or tool=="colored_torch") and allowed(p) and clearPath(p,e,m) then
    times[p]=times[p] or now
    if now-times[p]>=5 then uncover(e,m); heat[m]=nil; break end
   else times[p]=nil end
  end
 end
end
local function spawn(id,e,placed)
 if live[id] then return end
 local ruinWall=e.ruin and (e.kind=="stone_wall" or e.kind=="stone_doorframe")
 local m=Shapes.make(e.kind,nil,if ruinWall then e.angle or 0 else nil,e.height); m.Name=id
 local skin=Skins.buildKind(e.kind) and Atelier.items[e.skin]
 -- Only compress validated catalog poses. Retain custom repaints and
 -- inverted saves verbatim. Clients reconstruct the original on load failure.
 if e.height then m:SetAttribute("PillarHeight",e.height) end
 if Shapes.canonical(e.kind)~="wood_roof" and not e.height and not ruinWall and not e.inverted and (not skin or m:GetAttribute("AtelierSkin")==skin.id)
  and Bank.available("construction","build_"..e.kind) then
  m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
  compact(m)
  m:SetAttribute("ConstructionBank",true)
 end
 if skin then m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic; Skins.build(m,skin,e.kind) end
 local center=e.center and Vector3.new(table.unpack(e.center)) or pos(e)
 local c={p=pos(e),angle=e.angle,inverted=e.inverted}
 Rules.apply(m,c)
 if Shapes.canonical(e.kind)=="wood_foundation" and not e.support then m:SetAttribute("BuildKind",e.kind); Rules.extendFoundation(m,c,e.layer) end
 m:SetAttribute("BuildKind",e.kind); if e.ruin then m:SetAttribute("WildsRuin",e.ruin) end; m:SetAttribute("BuildOrigin",pos(e)); m:SetAttribute("BuildAngle",e.angle)
 m:SetAttribute("BuildInverted",e.inverted==true); m:SetAttribute("ModuleCenter",center); m:SetAttribute("ModuleAngle",e.moduleAngle or e.angle)
 if e.support and records[e.support] then m:SetAttribute("BuildSupport",e.support) end
 if skin then for _,part in ipairs(m:GetChildren()) do if part.Name=="FoundationExtension" then Skins.paintBuildPart(part,skin) end end end
 for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then
  p.CanCollide=not p:GetAttribute("Decor") and not p:IsA("Seat"); p.CanQuery=not p:GetAttribute("AtelierInlay"); p.CastShadow=not p:GetAttribute("Invisible")
  if p:IsA("Seat") then p.CanTouch=true; p.Disabled=false end
 end end
 if Shapes.canonical(e.kind)=="wood_wall" then wallCollider(m) end
 if e.kind=="painting_landscape" and e.paintingPixels then local canvas=m:FindFirstChild("Canvas"); if canvas then canvas:SetAttribute("PaintingPixels",e.paintingPixels) end end
 if e.kind:match("^trophy_fish_") then
  m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
  m:AddTag("FishPlaque")
 end
 if e.kind=="antique_clock" then
  m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
  m:AddTag("WildsClock")
 end
 m.Parent=folder; live[id]=m
 if e.kind=="cooking_pot" then B.showDish(id,e.dish) end
 if e.kind=="merchant_station" then
  m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
  local counter=m.PrimaryPart
  counter:SetAttribute("Origin",m:GetPivot()*CFrame.new(0,0,.75))
  if placed then counter:SetAttribute("Arrival",workspace:GetServerTimeNow()) end
  counter:AddTag("WildsMerchant")
  local q=Instance.new("ProximityPrompt")
  q.ObjectText="Mercador"; q.ActionText="Negociar"; q.KeyboardKeyCode=Enum.KeyCode.F
  q.RequiresLineOfSight=false; q.MaxActivationDistance=11; q.Parent=counter
  q.Triggered:Connect(function(who)
   if not allowed(who) or live[id]~=m then return end
   B.setPlayer(who)
   if near(e,14) then notify(who,"merchantOpen",id) end
  end)
 end
 if e.kind=="campfire" and m.PrimaryPart then
  local s=Instance.new("Sound"); s.Name="WildsCampfireSFX"; s.SoundId="rbxassetid://9112780462"; s.PlaybackSpeed=1; s.Volume=.19; s.Looped=true; s.RollOffMode=Enum.RollOffMode.InverseTapered; s.RollOffMinDistance=5; s.RollOffMaxDistance=36; s.Parent=m.PrimaryPart; s:Play()
 end
 if Fence.is(e.kind) then rebuildFence(id,e) end
 if e.kind=="wood_window" and e.glazed then addGlass(m,e) end
 if e.ruin and e.kind=="torch" then local flame=m:FindFirstChild("Flame"); local light=flame and flame:FindFirstChildWhichIsA("PointLight"); if light then game:GetService("CollectionService"):RemoveTag(light,"WildsManagedLight"); light.Brightness=1.25; light.Range=23; light.Shadows=true end end
 if e.kind=="colored_torch" then
  e.torchColor=e.torchColor or 1; Shapes.colorTorch(m,e.torchColor)
  local flame=m:FindFirstChild("Flame"); local last=0
  if flame then prompt(flame,"Mudar cor","Tocha colorida",function()
   if not near(e,18) or os.clock()-last<.5 then return end
   last=os.clock(); e.torchColor=(e.torchColor-1+Random.new():NextInteger(1,#Shapes.TorchColors-1))%#Shapes.TorchColors+1
   Shapes.colorTorch(m,e.torchColor); dirty()
  end) end
 end
 if e.kind=="wood_door" or e.kind=="stone_door" or e.kind=="wood_gate" then
  door(m,e,false); local leaf=m:FindFirstChild("DoorLeaf"); local part=leaf and leaf:FindFirstChildWhichIsA("BasePart")
  if part then prompt(part,"Abrir / fechar",if e.kind=="wood_gate" then "Portão" else "Porta",function()
   if not near(e,24) then return end
   if e.open then
    local chars={}; for _,p in ipairs(game:GetService("Players"):GetPlayers()) do if p.Character then table.insert(chars,p.Character) end end
    if #chars>0 then
     local query=OverlapParams.new(); query.FilterType=Enum.RaycastFilterType.Include; query.FilterDescendantsInstances=chars
     if #workspace:GetPartBoundsInBox(CFrame.new(pos(e))*CFrame.Angles(0,e.angle,0)*CFrame.new(0,if e.kind=="wood_gate" then 2.5 else 4.44,0),if e.kind=="wood_gate" then Vector3.new(5.2,5,4.8) else Vector3.new(5.92,8.88,4.8),query)>0 then return end
    end
   end
   e.open=not e.open; door(m,e,true); dirty()
   local audio=RS:FindFirstChild("SurvivalEvent"); if audio then audio:FireAllClients("sfx",if e.kind=="wood_gate" then "gate" else "door",pos(e)) end
  end) end
 elseif e.kind=="chest" then
  local cover=covers[e.variant]
  if e.locked then
   m:SetAttribute("ChestCover",e.variant)
   m:SetAttribute("CoverFrame",CFrame.new(pos(e))*CFrame.Angles(0,e.angle,0))
   m:AddTag("CoveredChest")
  end
  prompt(m.PrimaryPart,if e.locked then cover[1] else "Abrir",if cover then cover[2] else "Baú",function() interact(id,e,m) end,e.variant~=nil)
 end
end
function B.init(record,p,canEdit,onDirty,send,contexts)
 players=contexts
 collected=record.layout.collected or {}
 record.layout.collected=collected
 for id,e in pairs(record.buildings or {}) do
  if type(e)=="table" and (collected[id] or ChestRules.depleted(e)) then
   collected[id]=1; record.buildings[id]=nil; onDirty()
  end
 end
 records=record.buildings or {}; record.buildings=records; B.setPlayer(p); allowed=canEdit; dirty=onDirty; notify=send; worldSeed=record.seed
 for _,e in pairs(records) do if e.kind=="painting_landscape" and type(e.paintingPixels)=="string" and #e.paintingPixels==1040 then landscapePixels=e.paintingPixels; break end end
 folder=Instance.new("Folder"); folder.Name="PlacedBuildings"; folder.Parent=workspace
 for id,e in pairs(records) do if type(e)=="table" and Shapes.isPiece(e.kind) and type(e.p)=="table" and #e.p==3 then indexAdd(id,e); if not e.ruin and not e.variant then count+=1 end end end
end
local lastSignature
local wanted,queue={},{}
local function nearbyIds(position,layer,radius)
 local cx,cz=math.floor(position.X/64),math.floor(position.Z/64); local out={}
 for dx=-radius,radius do for dz=-radius,radius do for id in pairs(index[(cx+dx)..":"..(cz+dz)] or {}) do
  local e=records[id]; if e and e.layer==layer then out[id]=true end
 end end end
 return out
end
function B.addGenerated(id,e)
 if records[id] or collected[id] then return false end
 if e.kind=="chest" and not e.fished then e.generated=true end
 records[id]=e; indexAdd(id,e); lastSignature=nil; if not e.ruin and not e.variant then count+=1 end; return true
end
function B.landChest(hr,slots)
 local ray=RaycastParams.new()
 ray.FilterDescendantsInstances={hr.Parent}
 ray.RespectCanCollide=true
 local p=hr.Position-Vector3.yAxis*3
 for _,offset in ipairs({hr.CFrame.RightVector*4,-hr.CFrame.RightVector*4,-hr.CFrame.LookVector*4,Vector3.zero}) do
  local hit=workspace:Raycast(hr.Position+offset,-Vector3.yAxis*9,ray)
  if hit and hit.Normal.Y>.65 and not workspace:Raycast(hr.Position,offset,ray) then p=hit.Position; break end
 end
 local id=Http:GenerateGUID(false)
 local e={kind="chest",p={p.X,p.Y,p.Z},angle=0,layer=currentActor():GetAttribute("WildsLayer") or "surface",slots=slots,fished=true}
 B.addGenerated(id,e)
 spawn(id,e,true)
end
function B.removeGenerated(id,ruin)
 local e=records[id]; if not e or e.ruin~=ruin then return false end
 indexRemove(id,e); records[id]=nil; if not e.ruin and not e.variant then count-=1 end
 if live[id] then live[id]:Destroy(); live[id]=nil end
 return true
end
function B.relocateGenerated(id,ruin,p)
 local e=records[id]; if not e or e.ruin~=ruin then return false end
 indexRemove(id,e); e.p=p; indexAdd(id,e); lastSignature=nil
 if live[id] then live[id]:Destroy(); live[id]=nil end
 return true
end
function B.prepare(position,layer)
 -- Materialize immediate floors before choosing a restored spawn height.
 local ids=nearbyIds(position,layer,1)
 for id in pairs(ids) do local e=records[id]; local d=pos(e)-position; if d.Magnitude<=32 or (e.ruin and Vector3.new(d.X,0,d.Z).Magnitude<=76) then spawn(id,e) end end
 local ray=RaycastParams.new(); ray.FilterType=Enum.RaycastFilterType.Include; ray.FilterDescendantsInstances={folder}
 local hit=workspace:Raycast(position+Vector3.new(0,.5,0),Vector3.new(0,-24,0),ray)
 if hit and hit.Normal.Y>.55 then return hit.Position.Y end
end
function B.tickAll(contexts)
 thaw(contexts)
 local sig={}; local roots={}; local active={}
 for p in pairs(contexts) do
  local hr=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  if hr then
   local layer=p:GetAttribute("WildsLayer") or "surface"; table.insert(sig,tostring(p.UserId)..":"..cell(hr.Position)..":"..layer); table.insert(roots,hr.Position)
   table.insert(active,{position=hr.Position,layer=layer})
  end
 end
 table.sort(sig); local signature=table.concat(sig,"|")
 if signature~=lastSignature then
  local all={}; for _,p in ipairs(active) do for id in pairs(nearbyIds(p.position,p.layer,3)) do all[id]=true end end
  lastSignature=signature; wanted=all; queue={}; local distances={}
  for id,m in pairs(live) do if not wanted[id] then m:Destroy(); live[id]=nil end end
  for id in pairs(wanted) do if not live[id] then table.insert(queue,id) end end
  for _,id in ipairs(queue) do local d=math.huge; local at=pos(records[id]); for _,p in ipairs(roots) do d=math.min(d,(at-p).Magnitude) end; distances[id]=d end
  table.sort(queue,function(a,b) return distances[a]>distances[b] end)
 end
 for _=1,6 do local id=table.remove(queue); if not id then break end; if wanted[id] and records[id] and not live[id] then spawn(id,records[id]) end end
end
function B.showDish(id,dish)
 local pot=live[id]
 if not pot then return end
 if dish and Items.Definitions[dish.output] then
  local cost=dish.cost
  if not cost then
   for _,r in ipairs(require(RS:WaitForChild("FoodRules")).dishes) do
    if r.output==dish.output then cost=r.cost; break end
   end
  end
  local ids={}
  for item in pairs(cost or {}) do table.insert(ids,item) end
  table.sort(ids)
  pot:SetAttribute("Ingredients",table.concat(ids,","))
  pot:SetAttribute("CookSeconds",dish.seconds)
  pot:SetAttribute("RoastAt",dish.finish)
  pot:SetAttribute("Roast",dish.output)
  pot:AddTag("ActivePot")
 else
  pot:RemoveTag("ActivePot")
  for _,key in ipairs({"Ingredients","CookSeconds","Roast","RoastAt"}) do pot:SetAttribute(key,nil) end
 end
end
function B.pot(id)
 local e=type(id)=="string" and records[id]
 if e and e.kind=="cooking_pot" and live[id] and near(e,20) then return e end
end
function B.merchantNear(id)
 local e=type(id)=="string" and records[id]
 return e and e.kind=="merchant_station" and live[id] and near(e,14)
end
local function accessible(e,m)
 if not e or not m or e.kind~="chest" or e.locked then return false end
 if e.variant then return clearPath(currentActor(),e,m,20) end
 return near(e,20)
end
function B.tick(root)
 local id=openChests[currentActor()]
 if not id then return end
 local e=records[id]
 if not accessible(e,live[id]) then
  openChests[currentActor()]=nil; notify(currentActor(),"chestState",id,nil)
 end
end
function B.closeChest()
 openChests[currentActor()]=nil
end
local function aim(point)
 if typeof(point)~="Vector3" or point.X~=point.X or point.Y~=point.Y or point.Z~=point.Z then return nil end
 local char=currentActor().Character; local head=char and (char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart"))
 if not head or (head.Position-point).Magnitude>27 then return nil end
 local delta=point-head.Position; if delta.Magnitude<.05 then return nil end
 local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={char}; q.IgnoreWater=true
 local hit=workspace:Raycast(head.Position,delta.Unit*(delta.Magnitude+.65),q)
 if hit and (hit.Position-point).Magnitude<=2 then return hit end
end
function B.crusherTarget(point,expected)
 if typeof(expected)~="Instance" or not expected:IsA("Model") then return nil end
 local hit=aim(point); local m=hit and Rules.owner(hit.Instance); local id=m and m.Name; local e=id and records[id]
 if m==expected and e and e.kind=="crusher" and live[id]==m and near(e,12) then return m end
end
function B.bedSpawn(id)
 local e=id and records[id]
 if e and e.kind=="bed" then return pos(e)+Vector3.new(0,2.25,0),e.layer end
end
function B.wake(p)
 local s=sleepers[p]
 if not s then return end
 sleepers[p]=nil; occupied[s.id]=nil
 s.health:Disconnect()
 p:SetAttribute("WildsSleeping",false)
 local h,r=s.hum,s.root
 if r.Parent then
  if h.Health>0 and p.Character==r.Parent then
   r.CFrame=s.stand; r.AssemblyLinearVelocity=Vector3.zero; r.AssemblyAngularVelocity=Vector3.zero
  end
  r.Anchored=false
 end
 if h.Parent then h.PlatformStand=false; h.AutoRotate=s.rotate end
end
function B.sleep(point)
 local p=currentActor()
 local hit=aim(point); local m=hit and Rules.owner(hit.Instance)
 local id=m and m.Name; local e=id and records[id]
 if not e or e.kind~="bed" or live[id]~=m or not near(e,14) then return nil,"Aproxime-se da cama." end
 if occupied[id] then return nil,"Cama ocupada." end
 local c=p.Character; local h=c:FindFirstChildOfClass("Humanoid"); local r=c:FindFirstChild("HumanoidRootPart")
 if sleepers[p] or not h or h.Health<=0 or h.Sit or h.PlatformStand or not r or r.Anchored
  or p:GetAttribute("WildsFlying") or c:GetAttribute("WildsKingGrabbed") then return nil end
 local frame=CFrame.new(pos(e))*CFrame.Angles(0,e.angle,0)
 local s={id=id,root=r,hum=h,rotate=h.AutoRotate,stand=frame*CFrame.new(0,2.25+math.max(3,h.HipHeight+r.Size.Y/2),0)}
 sleepers[p]=s; occupied[id]=p
 h.AutoRotate=false; h.PlatformStand=true
 r.AssemblyLinearVelocity=Vector3.zero; r.AssemblyAngularVelocity=Vector3.zero; r.Anchored=true
 -- Local +Z is the foot of the bed. Turn the face up and the head toward the pillow.
 r.CFrame=frame*CFrame.new(0,2.25+r.Size.Z/2,0)*CFrame.Angles(0,math.pi,0)*CFrame.Angles(math.pi/2,0,0)
 local last=h.Health
 s.health=h.HealthChanged:Connect(function(hp)
  if hp<last then B.wake(p) end
  last=hp
 end)
 p:SetAttribute("WildsSleeping",true)
 return id
end
function B.sleeping(p)
 local s=sleepers[p]
 if not s then return false end
 if not live[s.id] or not s.root.Anchored or s.root.Parent~=p.Character or s.hum.Health<=0 then B.wake(p); return false end
 return true
end
function B.openPot(point)
 local hit=aim(point); local m=hit and Rules.owner(hit.Instance)
 local id=m and m.Name
 local e=id and B.pot(id)
 if not e or live[id]~=m or not near(e,18) then return false end
 notify(currentActor(),"potOpen",id,e.dish or false)
 return true
end
function B.openChest(point,expected)
 -- The server knows the streamed model. Avoid a second precision ray through the cover.
 if typeof(expected)=="Instance" and live[expected.Name]==expected then
  local e=records[expected.Name]
  if e and e.kind=="chest" and e.variant then
   return interact(expected.Name,e,expected)
  end
 end
 local hit=aim(point); local m=hit and Rules.owner(hit.Instance)
 local id=m and m.Name; local e=id and records[id]
 if not e or e.kind~="chest" or live[id]~=m or not near(e,18) then return false end
 return interact(id,e,m)
end
function B.glaze(point,expected)
 local hit=aim(point); local m=hit and Rules.owner(hit.Instance); local id=m and m.Name; local e=id and records[id]
 if m~=expected or not e or e.kind~="wood_window" or live[id]~=m or not near(e,22) then return false,"Selecione uma parede com janela." end
 if e.glazed then return false,"Esta janela já possui vidro." end
 -- The new collision pane cannot trap a player standing in the opening.
 local q=OverlapParams.new(); q.FilterType=Enum.RaycastFilterType.Include; local chars={}
 for _,p in ipairs(game:GetService("Players"):GetPlayers()) do if p.Character then table.insert(chars,p.Character) end end
 q.FilterDescendantsInstances=chars
 if #chars>0 and #workspace:GetPartBoundsInBox(CFrame.new(pos(e))*CFrame.Angles(0,e.angle,0)*CFrame.new(0,6.2,0),Vector3.new(6.04,5.08,.6),q)>0 then return false,"A janela está ocupada." end
 e.glazed=true; addGlass(m,e); dirty(); return true,"Vidro instalado."
end
function B.place(k,point,options)
 local variant=Kit.items[k]; if variant then k=variant.base end
 if count>=MAX or not Shapes.isPiece(k) or type(options)~="table" then return false end
 local hit=aim(point); if not hit then return false end
 local layer=currentActor():GetAttribute("WildsLayer") or "surface"
 local c=Rules.candidate(currentActor().Character,k,hit,options.step,options.inverted==true,layer,options.height)
 if not c then return false end
 if c.support and records[c.support.Name] and ChestRules.natural(records[c.support.Name]) then return false end
 local x,z=math.floor(c.p.X/64),math.floor(c.p.Z/64)
 if Layers.underground(layer) then
  local gen=if layer=="deep" then Deep else Caves
  if not gen.has(x,z) then return false end
  local f,h=gen.height(c.p.X,c.p.Z)
  if c.p.Y+(c.height or Shapes.sizes[k].Y)>f+h-.25 then return false end
 elseif not Chunk.has(x,z) or not Chunk.land(x,z) then return false end
 local half=Shapes.sizes[k]*.5
 local rot=CFrame.Angles(0,c.angle,0)
 for _,dx in ipairs({-1,1}) do for _,dz in ipairs({-1,1}) do
  local q=c.p+rot:VectorToWorldSpace(Vector3.new(half.X*dx,0,half.Z*dz)); local cx,cz=math.floor(q.X/64),math.floor(q.Z/64)
  if layer=="surface" and (not Chunk.land(cx,cz) or not Chunk.has(cx,cz)) then return false end
  if Layers.underground(layer) and not (if layer=="deep" then Deep else Caves).has(cx,cz) then return false end
 end end
 local id=Http:GenerateGUID(false)
 local e={kind=k,height=c.height,p={c.p.X,c.p.Y,c.p.Z},angle=c.angle,center={c.center.X,c.center.Y,c.center.Z},moduleAngle=c.moduleAngle,layer=layer,mount=c.mount,inverted=c.inverted,support=c.support and c.support.Name or nil}
 if variant then e.skin=variant.skin end
 if k=="chest" then e.slots=table.create(27,false) end
 if k=="painting_landscape" then
  if not landscapePixels then local ok,pixels=pcall(Painting.capture,Chunk.paintSample,worldSeed); if ok then landscapePixels=pixels else warn("Landscape render:",pixels) end end
  e.paintingPixels=landscapePixels
 end
 if k=="colored_torch" then e.torchColor=Random.new():NextInteger(1,#Shapes.TorchColors) end
 records[id]=e; indexAdd(id,e); count+=1; spawn(id,e,true)
 if e.support and records[e.support] and records[e.support].kind=="rug" then Achievements.record(currentActor(),"on_rug") end
 if Fence.is(e.kind) then refreshFences(id,e) end
 return true,c.p
end
function B.stationCandidate(k,point,options)
 local hit=aim(point); if not hit or type(options)~="table" then return nil end
 return Rules.candidate(currentActor().Character,k,hit,options.step,options.inverted==true,currentActor():GetAttribute("WildsLayer") or "surface")
end
function B.demolitionTarget(point,expected)
 if typeof(expected)~="Instance" or not expected:IsA("Model") then return nil end
 local hit=aim(point); local m=hit and Rules.owner(hit.Instance); local id=m and m.Name; local e=id and records[id]
 if m~=expected or not e or ChestRules.natural(e) or e.fished or e.dish or (e.rewards and next(e.rewards)) or live[id]~=m or not near(e,30) then return nil end
 return Kit.id(e.skin,e.kind) or e.kind
end
function B.demolish(point,canDrop,expected)
 if not B.demolitionTarget(point,expected) then return nil end
 local m=expected; local id=m.Name; local e=records[id]
 if occupied[id] then return nil end
 for childId,other in pairs(records) do
  if childId~=id and other.support==id and ((e.kind=="chest" and other.kind=="chest") or other.mount=="wall" or other.mount=="ceiling" or e.kind=="rug" or other.kind=="bed" or other.kind=="rug") then return nil end
 end
 local loot={{id=Kit.id(e.skin,e.kind) or e.kind,n=1}}
 if e.glazed then table.insert(loot,{id="glass",n=1}) end
 if e.slots then for _,s in ipairs(e.slots) do if s then table.insert(loot,{id=s.id,n=s.n}) end end end
 if not canDrop(#loot) then return nil end
 for childId,other in pairs(records) do if other.support==id then other.support=nil; if live[childId] then live[childId]:SetAttribute("BuildSupport",nil) end end end
 for who,openedId in pairs(openChests) do if openedId==id then openChests[who]=nil; notify(who,"chestState",id,nil) end end
 indexRemove(id,e); records[id]=nil; if not e.ruin and not e.variant then count-=1 end; m:Destroy(); live[id]=nil
 if Fence.is(e.kind) then for otherId,other in pairs(fenceNeighbors(e)) do rebuildFence(otherId,other) end end
 return loot,pos(e)+Vector3.new(0,1.4,0)
end
local function chest(id)
 local e=type(id)=="string" and records[id]
 if e and openChests[currentActor()]==id and accessible(e,live[id]) then return e end
end
-- Use the saved spatial index, including chests outside the render radius.
-- Reward containers have private contents and must never participate.
local reach=2*require(RS:WaitForChild("WorldScale")).ChunkStuds
function B.supplies()
 local player=currentActor()
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 local totals,list={},{}
 if not root then return totals,list end
 local at=root.Position
 for id in pairs(nearbyIds(at,player:GetAttribute("WildsLayer") or "surface",2)) do
  local e=records[id]
  if e.kind~="chest" or e.locked or e.fished or e.rewards or not e.slots then continue end
  local distance=(pos(e)-at).Magnitude
  if distance>reach then continue end
  table.insert(list,{id=id,distance=distance,slots=e.slots})
  for _,s in ipairs(e.slots) do if s then totals[s.id]=(totals[s.id] or 0)+s.n end end
 end
 table.sort(list,function(a,b) if a.distance==b.distance then return a.id<b.id end; return a.distance<b.distance end)
 return totals,list
end
local function retire(id,e)
 if not ChestRules.depleted(e) then return false end
 collected[id]=1
 for p,k in pairs(openChests) do
  if k==id then openChests[p]=nil; notify(p,"chestSpent",id) end
 end
 local m=live[id]
 if m then
  live[id]=nil
  for _,v in ipairs(m:GetDescendants()) do
   if v:IsA("BasePart") then v.CanCollide=false; v.CanQuery=false
   elseif v:IsA("ProximityPrompt") then v.Enabled=false end
  end
  m:SetAttribute("FadeStart",workspace:GetServerTimeNow())
  m:AddTag("SpentChest")
  game:GetService("Debris"):AddItem(m,1.2)
 end
 B.removeGenerated(id,e.ruin)
 dirty()
 return true
end
local function broadcast(id)
 for who,k in pairs(openChests) do
  if k==id and who.Parent then notify(who,"chestState",id,records[id].slots) end
 end
end
function B.sortChest(id)
 local e=chest(id)
 if not e or e.rewards then return false end
 ChestRules.sort(Items,e.slots,1); broadcast(id); return true
end
function B.quickStack(bag)
 local _,list=B.supplies()
 local changed=false
 for _,e in ipairs(list) do
  if ChestRules.depositMatching(Items,bag,e.slots) then broadcast(e.id); changed=true end
 end
 return changed
end
function B.withdraw(list,needed)
 if not next(needed) then return end
 for _,e in ipairs(list) do
  if ChestRules.withdraw(e.slots,needed) and not retire(e.id,records[e.id]) then broadcast(e.id) end
 end
end
function B.chestState(id)
 local e=chest(id); return e and ChestRules.contents(e,currentActor())
end
function B.transfer(id,bag,options)
 local e=chest(id)
 if not e then return false end
 if e.rewards then
  local who=currentActor()
  local moved,claimed=ChestRules.claim(Items,bag,e,who,options)
  local stored=e.rewards[tostring(who.UserId)]
  if not moved then
   if stored and type(options)=="table" and options.from==1 and not options.to and not options.deposit and not options.internal and not options.half and not table.find(bag.slots,false) then
    notify(who,"notice","Mochila cheia. Arraste o item do baú sobre um da mochila para trocar.")
   end
   return false
  end
  if claimed then Achievements.record(who,"ruin_accessory") end
  if stored and options.to and (options.deposit or bag.slots[options.to].id~=stored.id) then notify(who,"notice","Seu item ficou guardado no baú da catacumba.") end
  retire(id,e)
  return true
 end
 local item=type(options)=="table" and type(options.from)=="number" and e.slots[options.from]
 local accessory=e.ruin and not e.mine and type(options)=="table" and not options.deposit and not options.internal and item and Items.Definitions[item.id] and Items.Definitions[item.id].kind=="accessory"
 if not ChestRules.transfer(Items,bag,e.slots,options) then return false end
 if item and not options.deposit and not options.internal then Relics.obtain(currentActor(),item.id) end
 if accessory then Achievements.record(currentActor(),"ruin_accessory") end
 if retire(id,e) then return true end
 if e.fished then
  local empty=true
  for _,s in pairs(e.slots) do if s then empty=false; break end end
  if empty then
   for who,k in pairs(openChests) do
    if k==id then openChests[who]=nil; notify(who,"chestState",id,nil) end
   end
   B.removeGenerated(id,nil)
   return true
  end
 end
 for who,openedId in pairs(openChests) do if openedId==id and who~=currentActor() and who.Parent then local hr=who.Character and who.Character:FindFirstChild("HumanoidRootPart"); if hr and (hr.Position-pos(e)).Magnitude<=20 and e.layer==(who:GetAttribute("WildsLayer") or "surface") then notify(who,"chestState",id,e.slots) end end end
 return true
end
function B.fireFor(who,id)
 local ch=who.Character; local hr=ch and ch:FindFirstChild("HumanoidRootPart")
 local head=ch and ch:FindFirstChild("Head")
 if not hr or not head then return nil end
 local best,dist=nil,13
 for key in pairs(nearbyIds(hr.Position,who:GetAttribute("WildsLayer") or "surface",1)) do
  local e=records[key]; local m=live[key]
  if e and m and e.kind=="campfire" and (not id or id==key) then
   local at=pos(e)+Vector3.new(0,1.15,0); local d=(at-hr.Position).Magnitude
   if d<=dist then
    local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={ch}; q.IgnoreWater=true
    local hit=workspace:Raycast(head.Position,at-head.Position,q)
    if not hit or hit.Instance:IsDescendantOf(m) then best,dist={id=key,at=at},d end
   end
  end
 end
 return best
end
function B.lit(at)
 for id in pairs(nearbyIds(at,Layers.fromY(at.Y),1)) do
  local e=records[id]
  if (Shapes.isTorch(e.kind) or e.kind=="campfire" or e.kind=="chandelier") and (pos(e)-at).Magnitude<(if e.kind=="campfire" then 35 elseif e.kind=="chandelier" then 34 else 26) then return true end
 end
 return false
end
return B




