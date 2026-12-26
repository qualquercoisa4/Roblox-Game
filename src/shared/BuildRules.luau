-- Shared snapping, terrain and collision rules; all distances in Roblox studs.
local RS=game:GetService("ReplicatedStorage")
local Shapes=require(RS:WaitForChild("BuildModels"))
local Water=require(RS:WaitForChild("WaterSurface"))
local Fence=require(RS:WaitForChild("FenceRules"))
local R={}
local M,H,B,D,T=12.8,11.2,2.8,.72,.8
local V=Vector3.new
local dirs={V(1,0,0),V(0,0,1),V(-1,0,0),V(0,0,-1)}
local function floor(k) return k=="wood_foundation" or k=="wood_roof" end
local function wall(k) return k=="wood_wall" or k=="wood_door" or k=="wood_window" end
local function panel(k) return wall(k) or k=="wood_triangle" end
local function ramp(k) return k=="wood_ramp" or k=="wood_stairs" end
local function edge(v) if math.abs(v.X)>=math.abs(v.Z) then return if v.X>=0 then 1 else 3 end; return if v.Z>=0 then 2 else 4 end
local function base(m) return m:GetAttribute("BuildOrigin") end
local function yaw(m) return m:GetAttribute("BuildAngle") or 0 end
local function kind(m) return Shapes.canonical(m:GetAttribute("BuildKind")) end
local function basis(a) return CFrame.Angles(0,a,0) end
local function top(m) return base(m).Y+Shapes.sizes[kind(m)].Y end
local function y(p,h) return V(p.X,h,p.Z) end
local function owner(part)
 local p=part
 while p and p~=workspace do if p:IsA("Model") and p:GetAttribute("BuildKind") then return p end; p=p.Parent end
end
R.owner=owner
local function nearby(p,radius)
 local folder=workspace:FindFirstChild("PlacedBuildings")
 if not folder then return {} end
 local q=OverlapParams.new(); q.FilterType=Enum.RaycastFilterType.Include; q.FilterDescendantsInstances={folder}
 local out,seen={},{}
 for _,part in ipairs(workspace:GetPartBoundsInRadius(p,radius,q)) do local m=owner(part); if m and not seen[m] then seen[m]=true; table.insert(out,m) end end
 return out
end
local function module(m)
 return m:GetAttribute("ModuleCenter") or base(m)
end
local function half(k,a)
 local s=Shapes.sizes[k]; local c,n=math.abs(math.cos(a)),math.abs(math.sin(a))
 return V((s.X*c+s.Z*n)/2,s.Y/2,(s.X*n+s.Z*c)/2)
end
local function intersects(p,k,a,o,ok,oa,eps,h1,h2)
 local s,t=Shapes.sizes[k],Shapes.sizes[ok]
 if p.Y+(h1 or s.Y)<=o.Y+eps or o.Y+(h2 or t.Y)<=p.Y+eps then return false end
 local A,C=basis(a),basis(oa); local delta=o-p
 for _,axis in ipairs({A.RightVector,A.LookVector,C.RightVector,C.LookVector}) do
  local x=(s.X*math.abs(axis:Dot(A.RightVector))+s.Z*math.abs(axis:Dot(A.LookVector)))/2
  local z=(t.X*math.abs(axis:Dot(C.RightVector))+t.Z*math.abs(axis:Dot(C.LookVector)))/2
  if math.abs(delta:Dot(axis))>=x+z-eps then return false end
 end
 return true
end
-- A floor can sit flush inside the upper edge of a wall. It must never
-- intersect a wall at arbitrary heights or allow duplicate floors.
local function flushFloor(p,k,a,o,ok,oa)
 if not floor(k) or not wall(ok) or math.abs(p.Y+Shapes.sizes[k].Y-(o.Y+Shapes.sizes[ok].Y))>=.06 then return false end
 local q=basis(a):VectorToObjectSpace(o-p)
 local edge=M/2-D/2
 -- Only permit the intentional rim join, never a wall cutting through a floor.
 return (math.abs(math.abs(q.X)-edge)<.10 and math.abs(q.Z)<.10 and math.abs(math.cos(a-oa))<.01)
     or (math.abs(math.abs(q.Z)-edge)<.10 and math.abs(q.X)<.10 and math.abs(math.sin(a-oa))<.01)
end
local function conflict(p,k,a,o,ok,oa,inv,oinv)
 if flushFloor(p,k,a,o,ok,oa) or flushFloor(o,ok,oa,p,k,a) then return false end
 if k=="wood_triangle" and ok==k and inv~=oinv and (p-o).Magnitude<.06 and math.abs(math.sin((a-oa)/2))<.001 then return false end
 if panel(k) and panel(ok) then
  if p.Y+H<=o.Y+.1 or o.Y+H<=p.Y+.1 then return false end
  local localP=basis(a):VectorToObjectSpace(o-p)
  if math.abs(math.sin(a-oa))<.001 then return math.abs(localP.Z)<=D+.24 and math.abs(localP.X)<M-.4 end
  if not intersects(p,k,a,o,ok,oa,.12) then return false end
  local localO=basis(oa):VectorToObjectSpace(p-o)
  return not (math.abs(localP.X)>M/2-1 and math.abs(localO.X)>M/2-1)
 end
 if (panel(k) and ramp(ok)) or (panel(ok) and ramp(k)) then return false end
 if ramp(k) and floor(ok) then return intersects(p,k,a,o,ok,oa,.4) and o.Y+Shapes.sizes[ok].Y>p.Y+.4 and o.Y+Shapes.sizes[ok].Y<p.Y+H-.4 end
 if floor(k) and ramp(ok) then return conflict(o,ok,oa,p,k,a,oinv,inv) end
 return intersects(p,k,a,o,ok,oa,.10)
end
local function clear(character,p,k,a,support,inverted,height)
 local hr=character and character:FindFirstChild("HumanoidRootPart")
 if not hr or (hr.Position-p).Magnitude>32 then return false end
 local size=Shapes.sizes[k]
 if height then size=V(size.X,height,size.Z) end
 for _,m in ipairs(nearby(p,38)) do
  local other=m:GetAttribute("PillarHeight")
  if height or other then
   if m~=support and intersects(p,k,a,base(m),kind(m),yaw(m),.14,height,other) then return false end
   continue
  end
  if m~=support and conflict(p,k,a,base(m),kind(m),yaw(m),inverted,m:GetAttribute("BuildInverted")==true) then return false end
  if m==support and conflict(p,k,a,base(m),kind(m),yaw(m),inverted,m:GetAttribute("BuildInverted")==true) and not (k=="wood_pillar" or Shapes.isTorch(k) or Shapes.isPainting(k)) then return false end
 end
 local query=OverlapParams.new(); query.FilterType=Enum.RaycastFilterType.Exclude
 local exclude={workspace.Terrain}; local folder=workspace:FindFirstChild("PlacedBuildings"); if folder then table.insert(exclude,folder) end
 query.FilterDescendantsInstances=exclude; query.MaxParts=60
 for _,part in ipairs(workspace:GetPartBoundsInBox(CFrame.new(p)*basis(a)*CFrame.new(0,size.Y/2,0),size-Vector3.one*.14,query)) do
  if part.CanCollide or part:IsDescendantOf(character) then return false end
 end
 return true
end
local function terrain(character,p,k,a,layer,snapped)
 local size=Shapes.sizes[k]; local hi,lo=-math.huge,math.huge
 local ray=RaycastParams.new(); ray.FilterType=Enum.RaycastFilterType.Include; ray.FilterDescendantsInstances={workspace.Terrain}; ray.IgnoreWater=true
 local isFoundation=k=="wood_foundation"
 local steps=if isFoundation then {-1,0,1} else {-1,1}
 for _,x in ipairs(steps) do for _,z in ipairs(steps) do
  local q=p+basis(a):VectorToWorldSpace(V(x*math.max(.12,size.X/2-.24),0,z*math.max(.12,size.Z/2-.24)))
  local up=if layer~="surface" then 4.4 else 16
  if not isFoundation then up=2.6 end
  if isFoundation and snapped then up=if layer~="surface" then B+.3 else math.max(16,120-q.Y) end
  local down=if isFoundation then (if snapped then (if layer=="deep" then math.max(0,q.Y+640) elseif layer=="cave" then math.max(0,q.Y+320) else math.max(0,q.Y+25)) else 20) else 2.6
  local hit=workspace:Raycast(q+V(0,up,0),V(0,-(up+down),0),ray)
  if not hit or (not isFoundation and hit.Normal.Y<.78) then return nil end
  local sea=if layer=="surface" then Water.surfaceAt(q) else nil
  if sea and sea>hit.Position.Y then return nil end
  hi=math.max(hi,hit.Position.Y); lo=math.min(lo,hit.Position.Y)
 end end
 if isFoundation then
  if not snapped then p=y(p,hi+.8-B) end
  if p.Y+B<hi+.2 then return nil end
 else
  if hi-lo>1 then return nil end
  p=y(p,hi+.06)
 end
 return p
end
R.minPillar=1
R.maxPillar=2*H
function R.candidate(character,k,hit,step,inverted,layer,requested)
 k=Shapes.canonical(k)
 if not Shapes.sizes[k] or not hit or type(step)~="number" or step%1~=0 or step<0 or step>23 then return nil end
 local hr=character and character:FindFirstChild("HumanoidRootPart")
 if not hr or (hr.Position-hit.Position).Magnitude>26 then return nil end
 local p,n=hit.Position,hit.Normal; local target=owner(hit.Instance); local tk=target and kind(target)
 local turn=step*math.pi/12; local a=turn; local support=target; local center; local flushFallback; local mount="floor"
 -- The module grid angle is not the individual wall's angle (perpendicular
 -- walls belong to the same square). Reuse it for both floors and walls.
 local function onWallFloor(m)
  a=(m:GetAttribute("ModuleAngle") or yaw(m))+turn
  p=y(module(m),top(m)-Shapes.sizes[k].Y); flushFallback=p
  -- Respect a neighbouring legacy floor already placed on top of its wall.
  -- New work is flush by default; existing construction is never moved.
  local best=B+.1
  for _,f in ipairs(nearby(p,24)) do if floor(kind(f)) then
   local q=basis(a):VectorToObjectSpace(base(f)-p)
   local delta=top(f)-top(m)
   local adjacent=(math.abs(math.abs(q.X)-M)<.12 and math.abs(q.Z)<.12) or (math.abs(math.abs(q.Z)-M)<.12 and math.abs(q.X)<.12)
   if adjacent and math.abs(delta)<best and delta>=-.06 then
    best=math.abs(delta); p=y(p,top(f)-Shapes.sizes[k].Y)
   end
  end end
 end
 local function onFloor(m)
  local o=base(m); local rot=basis(yaw(m)); local localP=rot:VectorToObjectSpace(p-o); local e=edge(localP)
  center=y(o,top(m)); a=yaw(m)+(if e%2==1 then math.pi/2 else 0)+turn
  p=center+rot:VectorToWorldSpace(dirs[e]*(M/2-D/2)); support=m
 end
 if k=="chandelier" then
  if n.Y>-.9 or not ((target and floor(tk)) or hit.Instance==workspace.Terrain) then return nil end
  if target then
   local q=basis(yaw(target)):VectorToObjectSpace(p-base(target))
   if math.max(math.abs(q.X),math.abs(q.Z))>M/2-.65 then return nil end
   p=y(p,base(target).Y)
  end
  p=y(p,p.Y-Shapes.sizes[k].Y); mount="ceiling"
 elseif Shapes.isPainting(k) then
  if not target or tk~="wood_wall" or math.abs(n.Y)>.15 then return nil end
  local o=base(target); local rot=basis(yaw(target)); local q=rot:VectorToObjectSpace(p-o)
  if math.abs(n:Dot(rot.LookVector))<.98 then return nil end
  local size=Shapes.sizes[k]; local normal=rot:VectorToWorldSpace(V(0,0,if n:Dot(rot.LookVector)>0 then -1 else 1))
  p=o+rot:VectorToWorldSpace(V(math.clamp(q.X,-M/2+size.X/2,M/2-size.X/2),math.clamp(q.Y-size.Y/2,.3,H-size.Y-.3),0))+normal*(D/2+size.Z/2+.06)
  a=math.atan2(normal.X,normal.Z); mount="wall"
 elseif Shapes.isFence(k) and target and Shapes.isFence(tk) then
  local o=base(target); local d=V(p.X-o.X,0,p.Z-o.Z)
  if d.Magnitude<.25 then d=V(hr.Position.X-o.X,0,hr.Position.Z-o.Z) end
  if d.Magnitude<.01 then d=V(1,0,0) end
  local source=o
  if tk=="wood_gate" then
   local u=basis(yaw(target)).RightVector
   d=u*(if d:Dot(u)>=0 then 1 else -1); source=o+d*Fence.GateHalf
  else
   local heading=math.floor(math.atan2(d.Z,d.X)/(math.pi/12)+.5)*math.pi/12
   d=V(math.cos(heading),0,math.sin(heading))
  end
  a=math.atan2(-d.Z,d.X)
  p=source+d*(if k=="wood_gate" then Fence.GateHalf+1.1 else 4)
  local ray=RaycastParams.new(); ray.FilterType=Enum.RaycastFilterType.Exclude; ray.FilterDescendantsInstances={character,target}; ray.IgnoreWater=true
  local ground=workspace:Raycast(p+V(0,2,0),V(0,-5,0),ray)
  if not ground or ground.Normal.Y<.78 then return nil end
  local groundModel=owner(ground.Instance)
  if groundModel and not floor(kind(groundModel)) then return nil end
  if ground.Instance~=workspace.Terrain and not groundModel then return nil end
  p=y(p,ground.Position.Y+.06)
  support=groundModel
  if math.abs(p.Y-source.Y)>1.5 then return nil end
 elseif k=="wood_foundation" then
  if target and floor(tk) then
   local o=base(target); local rot=basis(yaw(target)); local q=rot:VectorToObjectSpace(p-o); a=yaw(target)+turn
   if n.Y>.72 and math.max(math.abs(q.X),math.abs(q.Z))<M*.3 then p=y(o,top(target))
   else
    p=o+rot:VectorToWorldSpace(dirs[edge(q)]*M)
    if tk=="wood_roof" then p=y(p,top(target)-B)
    elseif target:GetAttribute("BuildSupport") then p=y(p,top(target)-B)
    else p=terrain(character,p,k,a,layer,true); support=nil end
   end
  elseif target and wall(tk) then onWallFloor(target)
  elseif hit.Instance==workspace.Terrain then
   local best=5.4; local snap
   for _,m in ipairs(nearby(p,64)) do if kind(m)=="wood_foundation" then
    for _,d in ipairs(dirs) do local q=base(m)+basis(yaw(m)):VectorToWorldSpace(d*M); local dist=(y(q,p.Y)-p).Magnitude
     if dist<best then best=dist; snap=q; a=yaw(m)+turn end
    end
   end end
   p=terrain(character,snap or p,k,a,layer,snap~=nil); support=nil
  else return nil end
 elseif wall(k) or k=="wood_triangle" then
  if target and floor(tk) then onFloor(target)
  elseif target and tk=="wood_triangle" and k==tk and inverted~=(target:GetAttribute("BuildInverted")==true) then p=base(target); a=yaw(target); center=module(target)
  elseif target and wall(tk) then
   if n.Y>.65 or p.Y-base(target).Y>=H-1.68 or k=="wood_triangle" then
    p=base(target)+V(0,if k=="wood_triangle" and inverted and n.Y<-.65 then -H else H,0); a=yaw(target)+turn; center=y(module(target),p.Y)
    if wall(k) then
     -- A pre-existing raised (legacy) floor takes priority over the direct
     -- wall stack. Match its walkable surface, regardless of click order.
     local original=p; local best=B+.07
     for _,f in ipairs(nearby(p,19)) do if floor(kind(f)) then
      local q=basis(yaw(f)):VectorToObjectSpace(original-base(f))
      local delta=top(f)-original.Y
      if delta>.06 and delta<best and math.abs(q.X)<=M/2+.06 and math.abs(q.Z)<=M/2+.06 then
       best=delta; p=y(original,top(f)); center=y(center,p.Y); support=f
      end
     end end
    end
   else
    local f=target:GetAttribute("BuildSupport")
    local folder=workspace:FindFirstChild("PlacedBuildings"); local m=f and folder and folder:FindFirstChild(f)
    if m and floor(kind(m)) then onFloor(m) else return nil end
   end
  elseif target and ramp(tk) and k=="wood_triangle" then
   local rot=basis(yaw(target)); local q=rot:VectorToObjectSpace(p-base(target)); local sign=if q.X>=0 then 1 else -1
   p=base(target)+rot:VectorToWorldSpace(V(sign*(M/2-D/2),0,0)); a=yaw(target)-math.pi/2+turn; center=base(target)
  elseif hit.Instance==workspace.Terrain and wall(k) then
   local best=2.6; local m
   for _,f in ipairs(nearby(p,22)) do if floor(kind(f)) then
    local q=basis(yaw(f)):VectorToObjectSpace(p-y(base(f),top(f)))
    local dist=math.abs(math.max(math.abs(q.X),math.abs(q.Z))-M/2)
    if math.abs(q.Y)<=4 and dist<best then best=dist; m=f end
   end end
   if not m then return nil end; onFloor(m)
  else return nil end
 elseif k=="wood_roof" or ramp(k) then
  if not target then return nil end
  local o=base(target); local rot=basis(yaw(target)); local q=rot:VectorToObjectSpace(p-o); a=yaw(target)+turn
  if wall(tk) then
   if k=="wood_roof" then onWallFloor(target)
   else
    a=(target:GetAttribute("ModuleAngle") or yaw(target))+turn
    p=y(module(target),if n.Y<.65 and q.Y<H*.7 then o.Y else top(target))
   end
  elseif tk=="wood_roof" then p=if k=="wood_roof" then o+rot:VectorToWorldSpace(dirs[edge(q)]*M) else y(o,top(target))
  elseif tk=="wood_foundation" and ramp(k) then p=y(o,top(target))
  elseif ramp(tk) then
   if ramp(k) and math.abs(q.X)>math.abs(q.Z) and math.abs(q.X)>M*.25 then p=o+rot:VectorToWorldSpace(V(if q.X>0 then M else -M,0,0))
   elseif ramp(k) and q.Z< -M*.25 then p=o+rot:VectorToWorldSpace(V(0,-H,-M))
   elseif q.Z>=M*.15 then p=o+rot:VectorToWorldSpace(V(0,H-(if k=="wood_roof" then T else 0),M))
   else return nil end
  else return nil end
 else
  local dir=hr.Position-p; a=math.floor(math.atan2(dir.X,dir.Z)/(math.pi/2)+.5)*math.pi/2+turn
  if target and k=="chest" and tk=="chest" and n.Y>.85 then p=y(base(target),top(target)+.06); a=yaw(target)+turn
  elseif target and (k=="wood_pillar" or Shapes.isTorch(k)) and wall(tk) and math.abs(n.Y)<.15 then
   local o=base(target); local rot=basis(yaw(target)); local q=rot:VectorToObjectSpace(p-o)
   if math.abs(n:Dot(rot.LookVector))<.98 then return nil end
   local sx=Shapes.sizes[k].X/2
   local x=math.clamp(q.X,-M/2+sx,M/2-sx)
   local height=if k=="wood_pillar" then 0 else math.clamp(q.Y,2.2,8.2)
   if tk=="wood_door" and math.abs(x)<(1.48*4/2+sx) then return nil end
   if tk=="wood_window" and math.abs(x)<(1.5*4/2+sx) then return nil end
   local normal=rot:VectorToWorldSpace(V(0,0,if n:Dot(rot.LookVector)>0 then -1 else 1))
   p=o+rot:VectorToWorldSpace(V(x,height,0))+normal*(D/2+Shapes.sizes[k].Z/2+.06)
   a=math.atan2(normal.X,normal.Z); mount="wall"
  elseif target and (floor(tk) or (tk=="rug" and k~="rug") or (tk=="wood_table" and Shapes.isTorch(k))) and n.Y>.9 then
   local o=base(target); local rot=basis(yaw(target)); local q=rot:VectorToObjectSpace(p-o); local h=half(k,a-yaw(target)); local size=Shapes.sizes[tk]
   if h.X>size.X/2 or h.Z>size.Z/2 then return nil end
   p=y(o+rot:VectorToWorldSpace(V(math.clamp(q.X,-size.X/2+h.X,size.X/2-h.X),0,math.clamp(q.Z,-size.Z/2+h.Z,size.Z/2-h.Z))),top(target)+.06)
  elseif hit.Instance==workspace.Terrain and n.Y>.78 then p=terrain(character,p,k,a,layer,false); support=nil
  else return nil end
 end
 local height
 if p and k=="wood_pillar" then
  if mount=="floor" then p=y(p,p.Y-.06) end
  height=requested or H
  if type(height)~="number" or not (height>=R.minPillar and height<=R.maxPillar) then return nil end
  -- Stop at the underside of the lowest overlapping deck, even during preview.
  for _,m in ipairs(nearby(p,38)) do
   local o,ok=base(m),kind(m)
   if floor(ok) and o.Y>p.Y and o.Y-p.Y<=R.maxPillar and intersects(p,k,a,o,ok,yaw(m),.01,height+.36) then
    height=o.Y-p.Y
   end
  end
  if height<R.minPillar then return nil end
 end
 if not p or not clear(character,p,k,a,support,inverted,height) then
  if flushFallback and clear(character,flushFallback,k,a,support,inverted) then p=flushFallback else return nil end
 end
 return {height=height,p=p,angle=a,center=center or p,support=support, mount=mount,inverted=k=="wood_triangle" and inverted==true,moduleAngle=if center and support then (support:GetAttribute("ModuleAngle") or yaw(support)) else a}
end
function R.fencePreview(m,c,k)
 for _,p in ipairs(m:GetChildren()) do if p.Name=="FencePreviewRail" or (k=="wood_fence" and p.Name=="Rail") then p:Destroy() end end
 if not c then return end
 local a=Fence.ends(k,c.p.X,c.p.Y,c.p.Z,c.angle)
 for _,other in ipairs(nearby(c.p,13)) do
  if Fence.is(kind(other)) then
   local q=base(other); local u,v=Fence.best(a,Fence.ends(kind(other),q.X,q.Y,q.Z,yaw(other)))
   if u then for _,h in ipairs({1.68,3.64}) do
    local p1,p2=V(u.x,u.y+h,u.z),V(v.x,v.y+h,v.z)
    local rail=Instance.new("Part"); rail.Name="FencePreviewRail"; rail.Size=V(.40,.48,(p2-p1).Magnitude); rail.CFrame=CFrame.lookAt((p1+p2)/2,p2); rail.Anchored=true; rail.CanCollide=false; rail.CanQuery=false; rail.CanTouch=false; rail.Parent=m
   end end
  end
 end
end
function R.frame(c) return CFrame.new(c.p)*basis(c.angle) end
function R.extendFoundation(m,c,layer)
 local ray=RaycastParams.new(); ray.FilterType=Enum.RaycastFilterType.Include; ray.FilterDescendantsInstances={workspace.Terrain}; ray.IgnoreWater=true
 local cf=R.frame(c)
 for _,p in ipairs(m:GetChildren()) do if p.Name=="FoundationExtension" then p:Destroy() end end
 for _,x in ipairs({-5.36,5.36}) do for _,z in ipairs({-5.36,5.36}) do
  local q=cf:PointToWorldSpace(Vector3.new(x,0,z))
  local bottom=if layer=="deep" then -640 elseif layer=="cave" then -320 else -24
  local depth=math.max(.2,q.Y-bottom)
  local hit=workspace:Raycast(q+Vector3.new(0,.15,0),Vector3.new(0,-depth-.15,0),ray)
  if hit and q.Y-hit.Position.Y>.16 then
   local extension=q.Y-hit.Position.Y+.1
   local foot=Instance.new("Part"); foot.Name="FoundationExtension"; foot.Anchored=true; foot.Size=Vector3.new(1.12,extension,1.12); foot.CFrame=cf*CFrame.new(x,-extension/2,z); foot.Color=if m.Name=="stone_foundation" or m:GetAttribute("BuildKind")=="stone_foundation" then Color3.fromRGB(111,119,125) else Color3.fromHex("#65452e"); foot.Material=if m.Name=="stone_foundation" or m:GetAttribute("BuildKind")=="stone_foundation" then Enum.Material.Slate else Enum.Material.Wood; foot.CanCollide=false; foot.CanQuery=false; foot.CanTouch=false; foot.Parent=m
  end
 end end
end
function R.apply(m,c)
 m:PivotTo(R.frame(c))
 if c.inverted then
  local pivot=R.frame(c)*CFrame.new(0,H/2,0)
  for _,part in ipairs(m:GetDescendants()) do if part:IsA("BasePart") then part.CFrame=pivot*CFrame.Angles(0,0,math.pi)*pivot:ToObjectSpace(part.CFrame) end end
  if m.PrimaryPart then m.PrimaryPart.PivotOffset=m.PrimaryPart.CFrame:ToObjectSpace(R.frame(c)) end
 end
end
return R
