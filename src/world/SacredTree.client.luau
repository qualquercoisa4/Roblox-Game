-- Streamed sacred tree presentation. Original seven-second staged root/trunk/branch/crown/halo growth.
local RS=game:GetService("ReplicatedStorage")
local Tags=game:GetService("CollectionService")
local Run=game:GetService("RunService")
local Art=require(RS:WaitForChild("ForestKingArt"))
local Models=require(RS:WaitForChild("ItemModels"))
local V=Vector3.new
local visuals={}
local folder=Instance.new("Folder"); folder.Name="LocalSacredTrees"; folder.Parent=workspace
local function smooth(a,b,t) local q=math.clamp((t-a)/(b-a),0,1); return q*q*(3-2*q) end
local function lerp(a,b,t) return a+(b-a)*t end
local function add(marker)
 if visuals[marker] or not marker:IsA("Model") then return end
 if not marker.PrimaryPart then
  local root=marker:WaitForChild("SacredRoot",5)
  if not root or not marker.Parent or not Tags:HasTag(marker,"WildsSacredTree") then return end
  if not marker.PrimaryPart then marker.PrimaryPart=root end
 end
 if visuals[marker] then return end
 visuals[marker]={marker=marker,at=marker:GetPivot(),born=marker:GetAttribute("Born") or os.time()}
end
local function remove(marker)
 local e=visuals[marker]
 if e and e.art then e.art:Destroy() end
 visuals[marker]=nil
end
local function build(e)
 local m=Art.sacredTree(CFrame.identity)
 local groups,byName={},{}
 for _,g in ipairs(m:GetChildren()) do
  if g:IsA("Model") then
   local at=g:GetPivot(); local parts={}
   for _,p in ipairs(g:GetDescendants()) do
    if p:IsA("BasePart") then
     p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.CastShadow=false
     table.insert(parts,{part=p,cf=at:ToObjectSpace(p.CFrame),size=p.Size})
    end
   end
   local group={name=g.Name,at=at,scale=-1,parts=parts,index=tonumber(g.Name:match("(%d+)$"))}
   table.insert(groups,group); byName[g.Name]=group
  end
 end
 e.art=m; e.groups=groups; e.halo=byName.SacredHalo; e.trunk=byName.SacredTrunk
 e.parts={}; e.frames={}; e.grown=false
 for _,g in ipairs(groups) do
  if g.name:sub(1,11)=="SacredCrown" then g.branch=byName["SacredBranch"..g.index] end
 end
 local aura=m:FindFirstChild("Aura")
 e.aura=aura; e.light=aura:FindFirstChildOfClass("PointLight"); e.motes=aura:FindFirstChildOfClass("ParticleEmitter")
 e.motes.Color=ColorSequence.new(Color3.fromRGB(255,225,140),Color3.fromRGB(178,255,196))
 e.motes.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.05),NumberSequenceKeypoint.new(.18,.38),NumberSequenceKeypoint.new(1,.03)})
 e.motes.Transparency=NumberSequence.new(.12,1); e.motes.RotSpeed=NumberRange.new(-85,85)
 e.spark=Instance.new("Attachment"); e.spark.Parent=aura
 e.burst=e.motes:Clone(); e.burst.Enabled=false; e.burst.Rate=0; e.burst.Speed=NumberRange.new(3,9)
 e.burst.Lifetime=NumberRange.new(.6,1.25); e.burst.Acceleration=V(0,-6,0); e.burst.Parent=e.spark
 -- Never insert a full-size tree and then shrink it in the following frame.
 m:PivotTo(e.at); m.Parent=folder
end
local function scatter(e,at,count)
 e.spark.WorldPosition=at
 e.burst:Emit(count)
end
local function haloTurn(age)
 return CFrame.Angles(0,age*.17,0)*CFrame.Angles(.047*math.sin(age*1.3),0,.055*math.cos(age*1.3))
end
local function animate(e,t,age)
 local parts,frames=e.parts,e.frames
 table.clear(parts); table.clear(frames)
 local rise=smooth(.02,.76,t); local rootGrow=smooth(0,.4,t)
 -- Resolve scales first. Crown anchors follow their own branch tips instead
 -- of floating independently when the trunk or its branches are still small.
 for _,g in ipairs(e.groups) do
  local name=g.name; local scale=1
  if name=="SacredTrunk" then scale=lerp(.10,1,rise)
  elseif name=="SacredRoots" then scale=lerp(.095,1,rootGrow)
  elseif name:sub(1,12)=="SacredBranch" then
   scale=lerp(.055,1,smooth(.23+.025*g.index,.88,t))
  elseif g.branch then
   local bloom=smooth(.40+g.index*.036,.84+g.index*.022,t)
   scale=lerp(.035,1,bloom)+.048*math.sin(smooth(.70+.025*g.index,1,t)*math.pi)
  elseif name=="SacredHalo" then
   scale=math.max(.012,smooth(.55,1,t))
  end
  g.changed=math.abs(g.scale-scale)>.012 or (t>=1 and g.scale~=1)
  if g.changed then g.scale=if t>=1 then 1 else scale end
 end
 for _,g in ipairs(e.groups) do
  local at=g.at; local pos=at.Position; local scale=g.scale; local turn=CFrame.identity
  if g.branch then
   local hinge=g.branch.at.Position
   pos=hinge*e.trunk.scale+(pos-hinge)*g.branch.scale
   turn=CFrame.Angles(0,0,math.sin(g.index*math.pi*2/5)*.85*(1-g.branch.scale))
  elseif g.index then pos*=e.trunk.scale
  elseif g==e.halo then pos=V(pos.X,pos.Y*rise,pos.Z); turn=haloTurn(age) end
  local cf=e.at*CFrame.new(pos)*at.Rotation*turn
  for _,info in ipairs(g.parts) do
   if g.changed then
    local s=info.size*scale; info.part.Size=V(math.max(.001,s.X),math.max(.001,s.Y),math.max(.001,s.Z))
   end
   table.insert(parts,info.part); table.insert(frames,cf*CFrame.new(info.cf.Position*scale)*info.cf.Rotation)
  end
 end
 if #parts>0 then workspace:BulkMoveTo(parts,frames,Enum.BulkMoveMode.FireCFrameChanged) end
 e.aura.CFrame=e.at*CFrame.new(0,13*rise,0)
 e.light.Brightness=2*smooth(.10,.92,t)+.48*math.sin(math.pi*smooth(.69,1,t))
 e.motes.Rate=8*smooth(0,1,t)
 if e.growth and e.growth<.86 and t>=.86 then
  scatter(e,e.at:PointToWorldSpace(V(.4,21,0)),24)
 end
 e.growth=t; e.grown=t>=1
end
local function fruit(e,ripe,now,distance)
 if not e.owners then
  local ids=e.marker:GetAttribute("FruitOwners") or ""
  e.owners=if ids=="" then {"shared"} else string.split(ids,",")
  e.fruits={}
 end
 for i,uid in ipairs(e.owners) do
  local entry=e.fruits[i]
  local available=ripe and not e.marker:GetAttribute("Picked_"..uid)
  if available and not entry then
   local personal=uid=="shared" or uid==tostring(game.Players.LocalPlayer.UserId)
   local model=Models.make("sacred_fruit")
   model:ScaleTo(if personal then 1.9 else 1.45)
   local ring=math.floor((i-1)/8)
   local angle=(i-1)*2*math.pi/math.min(8,#e.owners)+ring*.4
   local stem=e.at*CFrame.Angles(0,angle,0)*CFrame.new(-.95,12+ring*1.6,-2.6)
   model:PivotTo(stem*CFrame.new(0,-1.1,0)); model.Parent=e.art
   entry={model=model,stem=stem}; e.fruits[i]=entry
   if personal then
    local glow=Instance.new("PointLight"); glow.Color=Color3.fromRGB(255,229,111); glow.Range=8
    glow.Brightness=1.2; glow.Parent=model.PrimaryPart; entry.glow=glow
   end
   if e.wasRipe==false then scatter(e,model:GetPivot().Position,8) end
  elseif not available and entry then
   scatter(e,entry.model:GetPivot().Position,17)
   entry.model:Destroy(); e.fruits[i]=nil; entry=nil
  end
  if entry and distance<95 then
   local wave=math.sin((now-e.born)*1.76+i)
   entry.model:PivotTo(entry.stem*CFrame.Angles(0,0,.095*wave)*CFrame.new(0,-1.1,0))
   if entry.glow then entry.glow.Brightness=1.17+.22*wave end
  end
 end
 e.wasRipe=ripe
end
for _,m in ipairs(Tags:GetTagged("WildsSacredTree")) do add(m) end
Tags:GetInstanceAddedSignal("WildsSacredTree"):Connect(function(m) task.defer(add,m) end)
Tags:GetInstanceRemovedSignal("WildsSacredTree"):Connect(remove)
local last=0
Run.Heartbeat:Connect(function()
 local now=workspace:GetServerTimeNow(); if now-last<1/12 then return end; last=now
 local camera=workspace.CurrentCamera; if not camera then return end
 local built=false
 for m,e in pairs(visuals) do
  if not m.Parent then remove(m); continue end
  local distance=(camera.CFrame.Position-e.at.Position).Magnitude
  if distance>250 then
   if e.art then
    e.art:Destroy()
    visuals[m]={marker=m,at=e.at,born=e.born}
   end
   continue
  end
  if not e.art then
   if distance>195 or built or now<e.born then continue end
   build(e); built=true
  end
  local age=math.max(0,now-e.born); local t=math.clamp(age/7,0,1)
  local ripe=not m:GetAttribute("FruitTaken") and (workspace:GetAttribute("WildsElapsed") or 0)>=(m:GetAttribute("FruitAt") or math.huge)
  local falling=m:GetAttribute("FellingAt")
  if not e.fallParts then fruit(e,ripe,now,distance) end
  if falling then
   if not e.fallParts then
    e.fallParts={}; e.fallFrames={}
    for _,p in ipairs(e.art:GetDescendants()) do if p:IsA("BasePart") then table.insert(e.fallParts,p); table.insert(e.fallFrames,e.at:ToObjectSpace(p.CFrame)) end end
   end
   local direction=m:GetAttribute("FallDirection") or Vector3.xAxis
   local axis=Vector3.yAxis:Cross(direction); local u=math.clamp((now-falling)/4.8,0,1)
   local strain=math.sin(math.pi*smooth(0,.20,u))
   local angle=math.pi*.49*u*u-.034*strain
   local cf=e.at*CFrame.fromAxisAngle(axis,angle)
   e.light.Brightness=2*(1-smooth(.42,1,u)); e.motes.Rate=8*(1-smooth(.12,.90,u))
   table.clear(e.frames)
   for i,frame in ipairs(e.fallFrames) do e.frames[i]=cf*frame end
   workspace:BulkMoveTo(e.fallParts,e.frames,Enum.BulkMoveMode.FireCFrameChanged)
   if u>.9 and not e.shed then
    e.shed=true; scatter(e,cf:PointToWorldSpace(V(0,20,0)),18)
   end
   continue
  end
  if not e.grown then animate(e,t,age)
  elseif e.halo and distance<135 and now-(e.lastHalo or 0)>.20 then
   e.lastHalo=now
   -- No updates to the mature tree geometry. Only the small halo rotates nearby.
   local g=e.halo; local cf=e.at*g.at*haloTurn(age)
   local parts,frames=e.parts,e.frames; table.clear(parts); table.clear(frames)
   for _,info in ipairs(g.parts) do table.insert(parts,info.part); table.insert(frames,cf*info.cf) end
   workspace:BulkMoveTo(parts,frames,Enum.BulkMoveMode.FireCFrameChanged)
  end
 end
end)

