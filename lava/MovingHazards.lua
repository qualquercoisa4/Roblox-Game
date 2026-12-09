-- Editable hazard rigs: each has Home, End, Head and Warning parts.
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
  for i,rig in ipairs(folder:GetChildren()) do
   local home=rig:FindFirstChild("Home")
   local dest=rig:FindFirstChild("End")
   local head=rig:FindFirstChild("Head")
   local warning=rig:FindFirstChild("Warning")
   if home and dest and head and warning then
    local travel=dest.Position-home.Position
    if travel.Magnitude>0.1 then
     local kind=string.match(rig.Name,"^[^_]+")
     table.insert(rigs,{head=head,warning=warning,home=home.Position,dest=dest.Position,rot=head.CFrame.Rotation,dir=travel.Unit,kind=kind,period=3.1+(i%5)*.43,phase=(i*.79)%4,last=home.Position,live=false})
    end
   end
  end
 end
 return {rigs=rigs,hits={}}
end
function H.reset(ctx)
 for _,r in ipairs(ctx.rigs) do
  r.head.CFrame=CFrame.new(r.home)*r.rot
  r.warning.Color=Color3.fromRGB(82,89,95)
  r.last=r.home
 end
end
function H.step(ctx,elapsed,active)
 local now=os.clock()
 for _,r in ipairs(ctx.rigs) do
  local cycle=(elapsed+r.phase)%r.period
  local progress=0
  local armed=false
  local warn=false
  if r.kind=="Punch" then
   local idle=r.period-1.55
   if cycle>=idle-.65 and cycle<idle then warn=true end
   if cycle>=idle then
    local t=cycle-idle
    if t<.22 then progress=ease(t/.22);armed=true
    elseif t<.55 then progress=1;armed=true
    elseif t<1.15 then progress=1-ease((t-.55)/.6) end
   end
  else
   -- Sweeping weights, barrels and industrial pistons have a readable continuous rhythm.
   progress=(1-math.cos(cycle/r.period*math.pi*2))*.5
   armed=math.abs(math.sin(cycle/r.period*math.pi*2))>.18
   warn=armed
  end
  local pos=r.home:Lerp(r.dest,progress)
  r.head.CFrame=CFrame.new(pos)*r.rot
  r.warning.Color=warn and Color3.fromRGB(255,175,35) or armed and Color3.fromRGB(220,55,35) or Color3.fromRGB(82,89,95)
  if armed then
   local radius=math.max(r.head.Size.X,r.head.Size.Z)*.5+1.6
   local delta=pos-r.last
   local dir=delta.Magnitude>.05 and delta.Unit or r.dir
   for player,entry in pairs(active) do
    if now-(ctx.hits[player] or -100)>.85 then
     local c=entry.character
     local root=c and c:FindFirstChild("HumanoidRootPart")
     local hum=c and c:FindFirstChildOfClass("Humanoid")
     if root and hum and hum.Health>0 and nearSegment(root.Position,r.last,pos)<=radius then
      ctx.hits[player]=now
      local horizontal=Vector3.new(dir.X,0,dir.Z)
      if horizontal.Magnitude<.05 then horizontal=Vector3.new(r.dir.X,0,r.dir.Z) end
      if horizontal.Magnitude>.05 then
       horizontal=horizontal.Unit
       pcall(function() root:SetNetworkOwner(nil) end)
       hum:ChangeState(Enum.HumanoidStateType.Freefall)
       root.AssemblyLinearVelocity=horizontal*(r.kind=="Punch" and 42 or 32)+Vector3.new(0,13,0)
       task.delay(.55,function()
        if root.Parent and player.Character==c then pcall(function() root:SetNetworkOwnershipAuto() end) end
       end)
      end
     end
    end
   end
  end
  r.last=pos
 end
end
return H
