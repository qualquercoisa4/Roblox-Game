local H={}
local function ease(x) return x*x*(3-2*x) end
-- Swept oriented box: segment against the obstacle's local AABB, expanded for the avatar.
local function sweptHit(p,a,b,r,root)
 local cf=CFrame.new(a)*r.rot
 local q=cf:PointToObjectSpace(p)
 local v=-cf:VectorToObjectSpace(b-a)
 local half=r.head.Size*.5+Vector3.new(1.6,math.max(2.5,root.Size.Y*.5),1.6)
 local lo,hi=0,1
 for _,axis in ipairs({"X","Y","Z"}) do
  local x,d,m=q[axis],v[axis],half[axis]
  if math.abs(d)<.0001 then
   if math.abs(x)>m then return false end
  else
   local t1,t2=(-m-x)/d,(m-x)/d
   lo=math.max(lo,math.min(t1,t2));hi=math.min(hi,math.max(t1,t2))
   if lo>hi then return false end
  end
 end
 return true
end
function H.new(arena)
 local rigs={}
 local folder=arena:FindFirstChild("MovingHazards")
 if folder then
  local children=folder:GetChildren()
  table.sort(children,function(a,b) return a.Name<b.Name end)
  for i,rig in ipairs(children) do
   local home,dest,head,warning=rig:FindFirstChild("Home"),rig:FindFirstChild("End"),rig:FindFirstChild("Head"),rig:FindFirstChild("Warning")
   if home and dest and head and warning then
    local travel=dest.Position-home.Position
    if travel.Magnitude>.1 then
     local kind=string.match(rig.Name,"^[^_]+")
     table.insert(rigs,{head=head,warning=warning,home=home.Position,dest=dest.Position,rot=head.CFrame.Rotation,dir=travel.Unit,kind=kind,period=2.05+(i%7)*.19,phase=(i*.73)%4,last=nil,radius=math.max(head.Size.X,head.Size.Z)*.5+1.35})
    end
   end
  end
 end
 return {rigs=rigs,hits={}}
end
function H.sample(r,elapsed)
 local cycle=(elapsed+r.phase)%r.period/r.period
 local progress,armed,warn
 if r.kind=="Punch" then
  -- 18% anticipation, fast punch, then immediate retraction.
  if cycle<.18 then progress=0;armed=false;warn=true
  elseif cycle<.37 then progress=ease((cycle-.18)/.19);armed=true
  elseif cycle<.48 then progress=1;armed=true
  else progress=1-ease((cycle-.48)/.52);armed=progress>.15 end
 else
  progress=(1-math.cos(cycle*math.pi*2))*.5
  armed=true;warn=false
 end
 return r.home:Lerp(r.dest,progress),armed,warn
end
function H.render(ctx,elapsed)
 for _,r in ipairs(ctx.rigs) do
  local pos,armed,warn=H.sample(r,elapsed)
  r.head.CFrame=CFrame.new(pos)*r.rot
  local color=warn and Color3.fromRGB(255,175,35) or armed and Color3.fromRGB(220,55,35) or Color3.fromRGB(82,89,95)
  if r.warning.Color~=color then r.warning.Color=color end
 end
end
function H.reset(ctx)
 for _,r in ipairs(ctx.rigs) do
  r.head.CFrame=CFrame.new(r.home)*r.rot
  r.warning.Color=Color3.fromRGB(82,89,95)
  r.last=nil
  r.head.CanCollide=false
 end
end
function H.step(ctx,elapsed,active)
 local now=os.clock()
 local targets={}
 for player,entry in pairs(active) do
  local c=entry.character
  local root=c and c:FindFirstChild("HumanoidRootPart")
  local hum=c and c:FindFirstChildOfClass("Humanoid")
  if root and hum and hum.Health>0 and now-(ctx.hits[player] or -100)>.28 then
   table.insert(targets,{p=player,c=c,root=root,hum=hum,pos=root.Position})
  end
 end
 for _,r in ipairs(ctx.rigs) do
  local pos,armed=H.sample(r,elapsed)
  local last=r.last or r.home
  r.head.CFrame=CFrame.new(pos)*r.rot
  r.head.CanCollide=true
  if armed or (pos-last).Magnitude>.05 then
   local delta=pos-last
   local direction=delta.Magnitude>.03 and delta.Unit or r.dir
   if r.kind=="Punch" and delta:Dot(r.dir)>0 then direction=r.dir end
   for _,t in ipairs(targets) do
    if now-(ctx.hits[t.p] or -100)>.28 and sweptHit(t.root.Position,last,pos,r,t.root) then
     ctx.hits[t.p]=now
     local h=Vector3.new(direction.X,0,direction.Z)
     if h.Magnitude>.05 then
      pcall(function() t.root:SetNetworkOwner(nil) end)
      t.hum:ChangeState(Enum.HumanoidStateType.Freefall)
      t.root.AssemblyLinearVelocity=h.Unit*(r.kind=="Punch" and 56 or 46)+Vector3.new(0,18,0)
      local root,player,c=t.root,t.p,t.c
      local stamp=now
      task.delay(.35,function() if root.Parent and player.Character==c and ctx.hits[player]==stamp then pcall(function() root:SetNetworkOwnershipAuto() end) end end)
     end
    end
   end
  end
  r.last=pos
 end
end
return H
