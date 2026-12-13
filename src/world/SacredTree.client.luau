-- Streamed sacred tree presentation. Original seven-second staged root/trunk/branch/crown/halo growth.
local RS=game:GetService("ReplicatedStorage")
local Tags=game:GetService("CollectionService")
local Run=game:GetService("RunService")
local Art=require(RS:WaitForChild("ForestKingArt"))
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
  if g:IsA("Model") then table.insert(groups,{model=g,name=g.Name,at=g:GetPivot(),scale=1}) end
 end
 e.art=m; e.groups=groups; e.aura=m:FindFirstChild("Aura")
 m.Parent=folder; e.last=-1; e.grown=false
end
local function animate(e,t,age)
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
  if math.abs(g.scale-scale)>.004 or (t>=1 and g.scale~=1) then g.model:ScaleTo(scale); g.scale=scale end
  g.model:PivotTo(e.at*CFrame.new(pos)*at.Rotation*turn)
 end
 if e.aura then
  e.aura.CFrame=e.at*CFrame.new(0,13*rise,0)
  local light=e.aura:FindFirstChildOfClass("PointLight"); if light then light.Brightness=2*smooth(.10,.92,t) end
  local motes=e.aura:FindFirstChildOfClass("ParticleEmitter"); if motes then motes.Rate=12*smooth(0,1,t) end
 end
 e.grown=t>=1
end
for _,m in ipairs(Tags:GetTagged("WildsSacredTree")) do add(m) end
Tags:GetInstanceAddedSignal("WildsSacredTree"):Connect(function(m) task.defer(add,m) end)
Tags:GetInstanceRemovedSignal("WildsSacredTree"):Connect(remove)
local last=0
Run.Heartbeat:Connect(function()
 local now=workspace:GetServerTimeNow(); if now-last<.05 then return end; last=now
 local camera=workspace.CurrentCamera; if not camera then return end
 for m,e in pairs(visuals) do
  if not m.Parent then remove(m); continue end
  local distance=(camera.CFrame.Position-e.at.Position).Magnitude
  if distance>210 then if e.art then e.art:Destroy(); e.art=nil end; continue end
  if not e.art then build(e) end
  local age=math.max(0,now-e.born); local t=math.clamp(age/7,0,1)
  if not e.grown then animate(e,t,age)
  else
   for _,g in ipairs(e.groups) do if g.name=="SacredHalo" then g.model:PivotTo(e.at*g.at*CFrame.Angles(0,age*.13,0)); break end end
  end
 end
end)
