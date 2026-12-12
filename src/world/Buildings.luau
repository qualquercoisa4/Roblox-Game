local RS=game:GetService("ReplicatedStorage")
local Http=game:GetService("HttpService")
local Tween=game:GetService("TweenService")
local Shapes=require(RS:WaitForChild("BuildModels"))
local Rules=require(RS:WaitForChild("BuildRules"))
local Items=require(RS:WaitForChild("Items"))
local ChestRules=require(RS:WaitForChild("ChestRules"))
local Chunk=require(script.Parent:WaitForChild("Chunks"))
local Caves=require(script.Parent:WaitForChild("Caves"))
local B={}
local records,folder,player,allowed,dirty,notify
local live,index={},{}
local doorTweens={}
local openChests={}
function B.setPlayer(p) player=p end
function B.removePlayer(p) openChests[p]=nil end
local count=0
local MAX=2500
local function pos(e) return Vector3.new(e.p[1],e.p[2],e.p[3]) end
local function cell(p) return math.floor(p.X/64)..":"..math.floor(p.Z/64) end
local function indexAdd(id,e) local k=cell(pos(e)); index[k]=index[k] or {}; index[k][id]=true end
local function indexRemove(id,e) local k=cell(pos(e)); if index[k] then index[k][id]=nil end end
local function near(e,reach)
 local h=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 return h and e.layer==(player:GetAttribute("WildsLayer") or "surface") and (pos(e)-h.Position).Magnitude<=reach
end
local function prompt(part,action,object,fn)
 local p=Instance.new("ProximityPrompt"); p.ActionText=action; p.ObjectText=object; p.MaxActivationDistance=18; p.RequiresLineOfSight=true; p.Parent=part
 p.Triggered:Connect(function(who) if allowed(who) then local previous=player; player=who; fn(); player=previous end end)
end
local function door(m,e,animate)
 local leaf=m:FindFirstChild("DoorLeaf"); if not leaf then return end
 local closed=CFrame.new(pos(e))*CFrame.Angles(0,e.angle,0)*CFrame.new(-.715*4,0,0)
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
local function spawn(id,e)
 if live[id] then return end
 local m=Shapes.make(e.kind); m.Name=id
 local center=e.center and Vector3.new(table.unpack(e.center)) or pos(e)
 local c={p=pos(e),angle=e.angle,inverted=e.inverted}
 Rules.apply(m,c)
 if e.kind=="wood_foundation" and not e.support then
  local ray=RaycastParams.new(); ray.FilterType=Enum.RaycastFilterType.Include; ray.FilterDescendantsInstances={workspace.Terrain}; ray.IgnoreWater=true
  local cf=Rules.frame(c)
  for _,x in ipairs({-5.36,5.36}) do for _,z in ipairs({-5.36,5.36}) do
   local q=cf:PointToWorldSpace(Vector3.new(x,0,z)); local hit=workspace:Raycast(q+Vector3.new(0,.2,0),Vector3.new(0,-11.4,0),ray)
   if hit and q.Y-hit.Position.Y>.16 then
    local extension=math.min(11.2,q.Y-hit.Position.Y); local foot=Instance.new("Part"); foot.Name="FoundationExtension"; foot.Anchored=true; foot.Size=Vector3.new(1.12,extension,1.12); foot.CFrame=cf*CFrame.new(x,-extension/2,z); foot.Color=Color3.fromHex("#65452e"); foot.Material=Enum.Material.Wood; foot.Parent=m
   end
  end end
 end
 m:SetAttribute("BuildKind",e.kind); m:SetAttribute("BuildOrigin",pos(e)); m:SetAttribute("BuildAngle",e.angle)
 m:SetAttribute("BuildInverted",e.inverted==true); m:SetAttribute("ModuleCenter",center); m:SetAttribute("ModuleAngle",e.moduleAngle or e.angle)
 if e.support and records[e.support] then m:SetAttribute("BuildSupport",e.support) end
 for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then
  p.CanCollide=not p:GetAttribute("Decor") and not p:IsA("Seat"); p.CanQuery=true; p.CastShadow=not p:GetAttribute("Invisible")
  if p:IsA("Seat") then p.CanTouch=true; p.Disabled=false end
 end end
 m.Parent=folder; live[id]=m
 if e.kind=="wood_door" then
  door(m,e,false); local leaf=m:FindFirstChild("DoorLeaf"); local part=leaf and leaf:FindFirstChildWhichIsA("BasePart")
  if part then prompt(part,"Abrir / fechar","Porta",function()
   if not near(e,24) then return end
   if e.open then
    local chars={}; for _,p in ipairs(game:GetService("Players"):GetPlayers()) do if p.Character then table.insert(chars,p.Character) end end
    if #chars>0 then
     local query=OverlapParams.new(); query.FilterType=Enum.RaycastFilterType.Include; query.FilterDescendantsInstances=chars
     if #workspace:GetPartBoundsInBox(CFrame.new(pos(e))*CFrame.Angles(0,e.angle,0)*CFrame.new(0,4.44,0),Vector3.new(5.92,8.88,4.8),query)>0 then return end
    end
   end
   e.open=not e.open; door(m,e,true); dirty()
  end) end
 elseif e.kind=="chest" then
  prompt(m.PrimaryPart,"Abrir","Baú",function()
   if near(e,18) and live[id] then openChests[player]=id; notify(player,"chestOpen",id,e.slots) end
  end)
 end
end
function B.init(record,p,canEdit,onDirty,send)
 records=record.buildings or {}; record.buildings=records; player=p; allowed=canEdit; dirty=onDirty; notify=send
 folder=Instance.new("Folder"); folder.Name="PlacedBuildings"; folder.Parent=workspace
 for id,e in pairs(records) do if type(e)=="table" and Shapes.isPiece(e.kind) and type(e.p)=="table" and #e.p==3 then indexAdd(id,e); count+=1 end end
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
function B.prepare(position,layer)
 -- Materialize immediate floors before choosing a restored spawn height.
 local ids=nearbyIds(position,layer,1)
 for id in pairs(ids) do if (pos(records[id])-position).Magnitude<=32 then spawn(id,records[id]) end end
 local ray=RaycastParams.new(); ray.FilterType=Enum.RaycastFilterType.Include; ray.FilterDescendantsInstances={folder}
 local hit=workspace:Raycast(position+Vector3.new(0,.5,0),Vector3.new(0,-24,0),ray)
 if hit and hit.Normal.Y>.55 then return hit.Position.Y end
end
function B.tickAll(contexts)
 local sig={}; local all={}; local roots={}
 for p in pairs(contexts) do
  local hr=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  if hr then
   local layer=p:GetAttribute("WildsLayer") or "surface"; table.insert(sig,tostring(p.UserId)..":"..cell(hr.Position)..":"..layer); table.insert(roots,hr.Position)
   for id in pairs(nearbyIds(hr.Position,layer,3)) do all[id]=true end
  end
 end
 table.sort(sig); local signature=table.concat(sig,"|")
 if signature~=lastSignature then
  lastSignature=signature; wanted=all; queue={}
  for id,m in pairs(live) do if not wanted[id] then m:Destroy(); live[id]=nil end end
  for id in pairs(wanted) do if not live[id] then table.insert(queue,id) end end
  local function distance(id) local d=math.huge; for _,p in ipairs(roots) do d=math.min(d,(pos(records[id])-p).Magnitude) end; return d end
  table.sort(queue,function(a,b) return distance(a)>distance(b) end)
 end
 for _=1,6 do local id=table.remove(queue); if not id then break end; if wanted[id] and records[id] and not live[id] then spawn(id,records[id]) end end
end
function B.tick(root)
 local id=openChests[player]
 if not id then return end
 local e=records[id]
 if not e or not live[id] or not near(e,20) then
  openChests[player]=nil; notify(player,"chestState",id,nil)
 end
end
function B.closeChest()
 openChests[player]=nil
end
local function aim(point)
 if typeof(point)~="Vector3" or point.X~=point.X or point.Y~=point.Y or point.Z~=point.Z then return nil end
 local char=player.Character; local head=char and (char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart"))
 if not head or (head.Position-point).Magnitude>27 then return nil end
 local delta=point-head.Position; if delta.Magnitude<.05 then return nil end
 local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={char}; q.IgnoreWater=true
 local hit=workspace:Raycast(head.Position,delta.Unit*(delta.Magnitude+.65),q)
 if hit and (hit.Position-point).Magnitude<=2 then return hit end
end
function B.openChest(point)
 local hit=aim(point); local m=hit and Rules.owner(hit.Instance)
 local id=m and m.Name; local e=id and records[id]
 if not e or e.kind~="chest" or live[id]~=m or not near(e,18) then return false end
 openChests[player]=id; notify(player,"chestOpen",id,e.slots); return true
end
function B.place(k,point,options)
 if count>=MAX or not Shapes.isPiece(k) or type(options)~="table" then return false end
 local hit=aim(point); if not hit then return false end
 local layer=player:GetAttribute("WildsLayer") or "surface"
 local c=Rules.candidate(player.Character,k,hit,options.step,options.inverted==true,layer)
 if not c then return false end
 local x,z=math.floor(c.p.X/64),math.floor(c.p.Z/64)
 if layer=="cave" then
  if not Caves.has(x,z) then return false end
  local f,h=Caves.height(c.p.X,c.p.Z)
  if c.p.Y+Shapes.sizes[k].Y>f+h-.25 then return false end
 elseif not Chunk.has(x,z) or not Chunk.land(x,z) then return false end
 local half=Shapes.sizes[k]*.5
 local rot=CFrame.Angles(0,c.angle,0)
 for _,dx in ipairs({-1,1}) do for _,dz in ipairs({-1,1}) do
  local q=c.p+rot:VectorToWorldSpace(Vector3.new(half.X*dx,0,half.Z*dz)); local cx,cz=math.floor(q.X/64),math.floor(q.Z/64)
  if layer=="surface" and (not Chunk.land(cx,cz) or not Chunk.has(cx,cz)) then return false end
  if layer=="cave" and not Caves.has(cx,cz) then return false end
 end end
 local id=Http:GenerateGUID(false)
 local e={kind=k,p={c.p.X,c.p.Y,c.p.Z},angle=c.angle,center={c.center.X,c.center.Y,c.center.Z},moduleAngle=c.moduleAngle,layer=layer,mount=c.mount,inverted=c.inverted,support=c.support and c.support.Name or nil}
 if k=="chest" then e.slots=table.create(27,false) end
 records[id]=e; indexAdd(id,e); count+=1; spawn(id,e)
 return true
end
function B.stationCandidate(k,point,options)
 local hit=aim(point); if not hit or type(options)~="table" then return nil end
 return Rules.candidate(player.Character,k,hit,options.step,options.inverted==true,player:GetAttribute("WildsLayer") or "surface")
end
function B.demolitionTarget(point,expected)
 if typeof(expected)~="Instance" or not expected:IsA("Model") then return nil end
 local hit=aim(point); local m=hit and Rules.owner(hit.Instance); local id=m and m.Name; local e=id and records[id]
 if m~=expected or not e or live[id]~=m or not near(e,30) then return nil end
 return e.kind
end
function B.demolish(point,canDrop,expected)
 if not B.demolitionTarget(point,expected) then return nil end
 local m=expected; local id=m.Name; local e=records[id]
 for childId,other in pairs(records) do
  if childId~=id and other.support==id and ((e.kind=="chest" and other.kind=="chest") or other.mount=="wall") then return nil end
 end
 local loot={{id=e.kind,n=1}}
 if e.slots then for _,s in ipairs(e.slots) do if s then table.insert(loot,{id=s.id,n=s.n}) end end end
 if not canDrop(#loot) then return nil end
 for childId,other in pairs(records) do if other.support==id then other.support=nil; if live[childId] then live[childId]:SetAttribute("BuildSupport",nil) end end end
 for who,openedId in pairs(openChests) do if openedId==id then openChests[who]=nil; notify(who,"chestState",id,nil) end end
 indexRemove(id,e); records[id]=nil; count-=1; m:Destroy(); live[id]=nil
 return loot,pos(e)+Vector3.new(0,1.4,0)
end
local function chest(id)
 local e=type(id)=="string" and records[id]
 if e and openChests[player]==id and e.kind=="chest" and near(e,20) and live[id] then return e end
end
function B.chestState(id)
 local e=chest(id); return e and e.slots
end
function B.transfer(id,bag,options)
 local e=chest(id)
 if not e or not ChestRules.transfer(Items,bag,e.slots,options) then return false end
 for who,openedId in pairs(openChests) do if openedId==id and who~=player and who.Parent then local hr=who.Character and who.Character:FindFirstChild("HumanoidRootPart"); if hr and (hr.Position-pos(e)).Magnitude<=20 and e.layer==(who:GetAttribute("WildsLayer") or "surface") then notify(who,"chestState",id,e.slots) end end end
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
 for id in pairs(nearbyIds(at,"surface",1)) do
  local e=records[id]
  if (e.kind=="torch" or e.kind=="campfire") and (pos(e)-at).Magnitude<(if e.kind=="campfire" then 35 else 26) then return true end
 end
 return false
end
return B
