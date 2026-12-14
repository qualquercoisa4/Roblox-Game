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
 local e=visuals[marker]; if e then if e.art then e.art:Destroy() end; visuals[marker]=nil end
end
local function build(e)
 local m=Art.sacredTree(CFrame.identity)
 local groups={}
 for _,g in ipairs(m:GetChildren()) do
  if g:IsA("Model") then
   local at=g:GetPivot(); local parts={}
   for _,p in ipairs(g:GetDescendants()) do
    if p:IsA("BasePart") then table.insert(parts,{part=p,cf=at:ToObjectSpace(p.CFrame),size=p.Size}) end
   end
   table.insert(groups,{model=g,name=g.Name,at=at,scale=-1,parts=parts})
  end
 end
 e.art=m; e.groups=groups; e.aura=m:FindFirstChild("Aura")
 e.parts={}; e.frames={}; e.last=-1; e.grown=false; e.halo=nil
 for _,g in ipairs(groups) do if g.name=="SacredHalo" then e.halo=g end end
 -- Never insert a full-size tree and then shrink it in the following frame.
 m:PivotTo(e.at); m.Parent=folder
end
local function animate(e,t,age)
 local parts,frames=e.parts,e.frames
 table.clear(parts); table.clear(frames)
 local rise=smooth(.02,.76,t); local unfold=smooth(.23,.95,t); local rootGrow=smooth(0,.4,t)
 for _,g in ipairs(e.groups) do
  local at=g.at; local name=g.name; local pos=at.Position; local scale=1; local turn=CFrame.identity
  if name=="SacredTrunk" then scale=lerp(.10,1,rise)
  elseif name=="SacredRoots" then scale=lerp(.095,1,rootGrow)
  elseif name:sub(1,12)=="SacredBranch" then
   scale=lerp(.055,1,unfold); pos=V(pos.X*rise,pos.Y*rise,pos.Z*rise)
  elseif name:sub(1,11)=="SacredCrown" then
   local i=tonumber(name:sub(12)) or 0
   scale=lerp(.035,1,smooth(.42+i*.035,.98,t))
   -- Branch tips rise and spread before the leaves unfold.
   pos=V(pos.X*lerp(.055,1,unfold),pos.Y*lerp(.12,1,rise),pos.Z*lerp(.055,1,unfold))
   turn=CFrame.Angles(0,0,math.sin(i*math.pi*2/5)*lerp(.85,0,unfold))
  elseif name=="SacredHalo" then
   scale=math.max(.012,smooth(.55,1,t)); pos=V(pos.X,pos.Y*rise,pos.Z); turn=CFrame.Angles(0,age*.13,0)
  end
  local changed=math.abs(g.scale-scale)>.012 or (t>=1 and g.scale~=1)
  if changed then g.scale=scale else scale=g.scale end
  local cf=e.at*CFrame.new(pos)*at.Rotation*turn
  for _,info in ipairs(g.parts) do
   if changed then
    local s=info.size*scale; info.part.Size=V(math.max(.001,s.X),math.max(.001,s.Y),math.max(.001,s.Z))
   end
   table.insert(parts,info.part); table.insert(frames,cf*CFrame.new(info.cf.Position*scale)*info.cf.Rotation)
  end
 end
 if #parts>0 then workspace:BulkMoveTo(parts,frames,Enum.BulkMoveMode.FireCFrameChanged) end
 if e.aura then
  e.aura.CFrame=e.at*CFrame.new(0,13*rise,0)
  local light=e.aura:FindFirstChildOfClass("PointLight"); if light then light.Brightness=2*smooth(.10,.92,t) end
  local motes=e.aura:FindFirstChildOfClass("ParticleEmitter"); if motes then motes.Rate=8*smooth(0,1,t) end
 end
 e.grown=t>=1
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
   if e.art then e.art:Destroy(); e.art=nil; e.fruit=nil; e.fallBase=nil; e.fallParts=nil; e.fallFrames=nil; e.groups=nil; e.halo=nil; e.parts=nil; e.frames=nil; e.aura=nil end
   continue
  end
  if not e.art then
   if distance>195 or built then continue end
   build(e); built=true
  end
  local age=math.max(0,now-e.born); local t=math.clamp(age/7,0,1)
  local ripe=not m:GetAttribute("FruitTaken") and (workspace:GetAttribute("WildsElapsed") or 0)>=(m:GetAttribute("FruitAt") or math.huge)
  if ripe and not e.fruit then
   e.fruit=Models.make("sacred_fruit"); e.fruit:ScaleTo(1.9); e.fruit:PivotTo(e.at*CFrame.new(-.95,10.9,-2.0)); e.fruit.Parent=e.art
   local glow=Instance.new("PointLight"); glow.Color=Color3.fromRGB(255,229,111); glow.Range=8; glow.Brightness=1.2; glow.Parent=e.fruit.PrimaryPart
  elseif not ripe and e.fruit then e.fruit:Destroy(); e.fruit=nil end
  local falling=m:GetAttribute("FellingAt")
  if falling then
   if not e.fallBase then
    e.fallBase=e.art:GetPivot(); e.fallParts={}; e.fallFrames={}
    for _,p in ipairs(e.art:GetDescendants()) do if p:IsA("BasePart") then table.insert(e.fallParts,p); table.insert(e.fallFrames,e.at:ToObjectSpace(p.CFrame)) end end
   end
   local direction=m:GetAttribute("FallDirection") or Vector3.xAxis
   local axis=Vector3.yAxis:Cross(direction); local u=math.clamp((now-falling)/2.65,0,1)
   local cf=e.at*CFrame.fromAxisAngle(axis,math.pi*.49*u*u)
   local frames={}; for i,frame in ipairs(e.fallFrames) do frames[i]=cf*frame end
   workspace:BulkMoveTo(e.fallParts,frames,Enum.BulkMoveMode.FireCFrameChanged)
   continue
  end
  if not e.grown then animate(e,t,age)
  elseif e.halo and distance<135 and now-(e.lastHalo or 0)>.20 then
   e.lastHalo=now
   -- No updates to the mature tree geometry. Only the small halo rotates nearby.
   local g=e.halo; local cf=e.at*g.at*CFrame.Angles(0,age*.13,0)
   local parts,frames=e.parts,e.frames; table.clear(parts); table.clear(frames)
   for _,info in ipairs(g.parts) do table.insert(parts,info.part); table.insert(frames,cf*info.cf) end
   workspace:BulkMoveTo(parts,frames,Enum.BulkMoveMode.FireCFrameChanged)
  end
 end
end)
