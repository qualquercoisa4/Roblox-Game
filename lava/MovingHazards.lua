local H={}
local function ease(x) return x*x*(3-2*x) end
local function nearSegment(p,a,b)
 local v=b-a
 local t=math.clamp((p-a):Dot(v)/math.max(v:Dot(v),.001),0,1)
 return (p-(a+v*t)).Magnitude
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
 end
end
function H.step(ctx,elapsed,active)
 local now=os.clock()
 local targets={}
 for player,entry in pairs(active) do
  local c=entry.character
  local root=c and c:FindFirstChild("HumanoidRootPart")
  local hum=c and c:FindFirstChildOfClass("Humanoid")
  if root and hum and hum.Health>0 and now-(ctx.hits[player] or -100)>.75 then
   table.insert(targets,{p=player,c=c,root=root,hum=hum,pos=root.Position})
  end
 end
 for _,r in ipairs(ctx.rigs) do
  local pos,armed=H.sample(r,elapsed)
  local last=r.last or pos
  if armed then
   local delta=pos-last
   local direction=delta.Magnitude>.03 and delta.Unit or r.dir
   if r.kind=="Punch" then direction=r.dir end
   for _,t in ipairs(targets) do
    if now-(ctx.hits[t.p] or -100)>.75 and math.abs(t.pos.Y-pos.Y)<r.radius+1 and nearSegment(t.pos,last,pos)<=r.radius then
     ctx.hits[t.p]=now
     local h=Vector3.new(direction.X,0,direction.Z)
     if h.Magnitude>.05 then
      pcall(function() t.root:SetNetworkOwner(nil) end)
      t.hum:ChangeState(Enum.HumanoidStateType.Freefall)
      t.root.AssemblyLinearVelocity=h.Unit*(r.kind=="Punch" and 49 or 40)+Vector3.new(0,15,0)
      local root,player,c=t.root,t.p,t.c
      task.delay(.4,function() if root.Parent and player.Character==c then pcall(function() root:SetNetworkOwnershipAuto() end) end end)
     end
    end
   end
  end
  r.last=pos
 end
end
return H
