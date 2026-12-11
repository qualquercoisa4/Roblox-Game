local RS=game:GetService("ReplicatedStorage")
local Http=game:GetService("HttpService")
local Tween=game:GetService("TweenService")
local Shapes=require(RS:WaitForChild("BuildModels"))
local Rules=require(RS:WaitForChild("BuildRules"))
local Items=require(RS:WaitForChild("Items"))
local Inv=require(RS:WaitForChild("Inventory"))
local Chunk=require(script.Parent:WaitForChild("Chunks"))
local Caves=require(script.Parent:WaitForChild("Caves"))
local B={}
local records,folder,player,allowed,dirty,notify
local live,index={},{}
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
 p.Triggered:Connect(function(who) if who==player and allowed() then fn() end end)
end
local function door(m,e,animate)
 local leaf=m:FindFirstChild("DoorLeaf"); if not leaf then return end
 local closed=CFrame.new(pos(e))*CFrame.Angles(0,e.angle,0)*CFrame.new(-.715*4,0,0)
 local target=closed*CFrame.Angles(0,if e.open then math.pi/2 else 0,0)
 -- Independent anchored leaf with hinge pivot. No background loops.
 leaf:PivotTo(target)
 for _,p in ipairs(leaf:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=true end end
end
local function spawn(id,e)
 if live[id] then return end
 local m=Shapes.make(e.kind); m.Name=id
 local center=e.center and Vector3.new(table.unpack(e.center)) or pos(e)
 local c={p=pos(e),angle=e.angle,inverted=e.inverted}
 Rules.apply(m,c)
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
  if part then prompt(part,"Abrir / fechar","Porta",function() if near(e,24) then e.open=not e.open; door(m,e,true); dirty() end end) end
 elseif e.kind=="chest" then
  prompt(m.PrimaryPart,"Abrir","Baú",function() if near(e,20) then notify("chestOpen",id,e.slots) end end)
 end
end
function B.init(record,p,canEdit,onDirty,send)
 records=record.buildings or {}; record.buildings=records; player=p; allowed=canEdit; dirty=onDirty; notify=send
 folder=Instance.new("Folder"); folder.Name="PlacedBuildings"; folder.Parent=workspace
 for id,e in pairs(records) do if type(e)=="table" and Shapes.isPiece(e.kind) and type(e.p)=="table" and #e.p==3 then indexAdd(id,e); count+=1 end end
end
local lastCell,lastLayer,lastTick
function B.tick(root)
 local now=os.clock(); if lastTick and now-lastTick<.35 then return end; lastTick=now
 local c=cell(root.Position); local layer=player:GetAttribute("WildsLayer") or "surface"
 if c==lastCell and layer==lastLayer then return end; lastCell,lastLayer=c,layer
 local cx,cz=math.floor(root.Position.X/64),math.floor(root.Position.Z/64)
 local wanted={}
 for dx=-3,3 do for dz=-3,3 do for id in pairs(index[(cx+dx)..":"..(cz+dz)] or {}) do
  local e=records[id]; if e.layer==layer then wanted[id]=true end
 end end end
 for id,m in pairs(live) do if not wanted[id] then m:Destroy(); live[id]=nil end end
 for id in pairs(wanted) do if not live[id] then spawn(id,records[id]) end end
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
function B.demolish(point,canDrop)
 local hit=aim(point); local m=hit and Rules.owner(hit.Instance); local id=m and m.Name; local e=id and records[id]
 if not e or not near(e,30) then return nil end
 for childId,other in pairs(records) do
  if childId~=id and other.support==id and ((e.kind=="chest" and other.kind=="chest") or other.mount=="wall") then return nil end
 end
 local loot={{id=e.kind,n=1}}
 if e.slots then for _,s in ipairs(e.slots) do if s then table.insert(loot,{id=s.id,n=s.n}) end end end
 if not canDrop(#loot) then return nil end
 for _,other in pairs(records) do if other.support==id then other.support=nil; end end
 indexRemove(id,e); records[id]=nil; count-=1; m:Destroy(); live[id]=nil
 return loot,pos(e)+Vector3.new(0,1.4,0)
end
local function chest(id)
 local e=type(id)=="string" and records[id]
 if e and e.kind=="chest" and near(e,20) and live[id] then return e end
end
function B.chestState(id)
 local e=chest(id); return e and e.slots
end
function B.transfer(id,bag,options)
 local e=chest(id)
 if not e or type(options)~="table" then return false end
 local from,to,deposit,half=options.from,options.to,options.deposit==true,options.half==true
 local origin,dest=if deposit then bag.slots else e.slots,if deposit then e.slots else bag.slots
 local limitFrom,limitTo=if deposit then 18 else 27,if deposit then 27 else 18
 if type(from)~="number" or from%1~=0 or from<1 or from>limitFrom then return false end
 if to~=nil and (type(to)~="number" or to%1~=0 or to<1 or to>limitTo) then return false end
 local s=origin[from]; if not s then return false end
 local remaining=if half then math.floor(s.n/2) else s.n
 local initial=remaining; if remaining<=0 then return false end
 local function move(i)
  local d=dest[i]; if d and d.id~=s.id then return end
  local n=math.min(remaining,Items.Definitions[s.id].max-(d and d.n or 0))
  if n<=0 then return end
  if d then d.n+=n else dest[i]={id=s.id,n=n} end
  remaining-=n; s.n-=n
 end
 if to then move(to) else
  for _,empty in ipairs({false,true}) do for i=1,limitTo do if remaining>0 and (not dest[i])==empty then move(i) end end end
 end
 if s.n==0 then origin[from]=false end
 if remaining==initial then return false end
 bag.revision+=1; return true
end
return B
