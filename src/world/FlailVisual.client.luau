-- One local render loop for all equipped flails; no replicated link physics.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local Items=require(RS:WaitForChild("Items"))
local Models=require(RS:WaitForChild("ItemModels"))
local f=Items.Flail
local folder=Instance.new("Folder"); folder.Name="LocalFlailVisuals"; folder.Parent=workspace
local cache={}
local function piece(parent,size,col)
 local p=Instance.new("Part"); p.Size=size; p.Color=col; p.Material=Enum.Material.Metal; p.Anchored=true; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.CastShadow=false; p.Parent=parent; return p
end
local function create(c)
 local m=Instance.new("Model"); m.Name="IronFlailVisual"; m.Parent=folder
 local head=Models.flailHead(); head.Parent=m
 for _,p in ipairs(head:GetDescendants()) do if p:IsA("BasePart") then p.Anchored=true; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.CastShadow=false end end
 local links={}
 local iron=Color3.fromRGB(124,136,142); local light=Color3.fromRGB(181,190,194)
 for i=1,32 do
  local parts={piece(m,Vector3.new(.055,.24,.055),iron),piece(m,Vector3.new(.055,.24,.055),iron),piece(m,Vector3.new(.19,.055,.055),light),piece(m,Vector3.new(.19,.055,.055),light)}
  links[i]=parts
 end
 local core=head.PrimaryPart
 local a=Instance.new("Attachment"); a.Position=Vector3.new(0,.35,0); a.Parent=core
 local b=Instance.new("Attachment"); b.Position=Vector3.new(0,-.35,0); b.Parent=core
 local trail=Instance.new("Trail"); trail.Attachment0=a; trail.Attachment1=b; trail.Color=ColorSequence.new(Color3.fromRGB(210,219,224)); trail.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.35),NumberSequenceKeypoint.new(1,1)}); trail.Lifetime=.11; trail.MinLength=.10; trail.FaceCamera=true; trail.Enabled=false; trail.Parent=core
 local e={model=m,head=head,links=links,trail=trail}; cache[c]=e; return e
end
local function forget(c) local e=cache[c]; if e then e.model:Destroy(); cache[c]=nil end end
local function draw(e,a,b,sag,spin)
 local delta=b-a; local length=delta.Magnitude
 local n=math.clamp(math.ceil(length/.62),1,#e.links)
 local function at(t) return a+delta*t-Vector3.yAxis*(math.sin(t*math.pi)*sag) end
 for i,parts in ipairs(e.links) do
  local shown=i<=n
  for _,p in ipairs(parts) do p.Transparency=if shown then 0 else 1 end
  if shown then
   local t=(i-.5)/n; local pos=at(t); local v=at(math.min(1,t+.02))-at(math.max(0,t-.02)); if v.Magnitude<.001 then v=Vector3.yAxis end
   local up=if math.abs(v.Unit:Dot(Vector3.yAxis))>.95 then Vector3.xAxis else Vector3.yAxis
   local cf=CFrame.lookAt(pos,pos+v,up)*CFrame.Angles(math.pi/2,i%2*math.pi/2,0)
   local h=math.max(.17,length/n+.035)
   parts[1].Size=Vector3.new(.055,h,.055); parts[2].Size=parts[1].Size
   parts[1].CFrame=cf*CFrame.new(-.075,0,0); parts[2].CFrame=cf*CFrame.new(.075,0,0)
   parts[3].CFrame=cf*CFrame.new(0,-h*.5,0); parts[4].CFrame=cf*CFrame.new(0,h*.5,0)
  end
 end
 e.head:PivotTo(CFrame.new(b)*CFrame.Angles(spin,spin*.72,spin*.3))
end
-- Short, neutral iron-impact dust ring. No neon, crystal shards or maul effects.
local function splashRing(at)
 local ring=Instance.new("Model"); ring.Name="FlailImpact"; ring.Parent=folder
 local segments={}
 for i=1,16 do
  local part=piece(ring,Vector3.new(.09,.09,.1),if i%2==0 then Color3.fromRGB(173,162,148) else Color3.fromRGB(206,200,190))
  part.Material=Enum.Material.SmoothPlastic; segments[i]=part
 end
 local born=os.clock(); local connection
 connection=Run.RenderStepped:Connect(function()
  local t=(os.clock()-born)/.18
  if t>=1 then connection:Disconnect(); ring:Destroy(); return end
  local radius=f.SplashRadius*(.20+.80*(1-(1-t)^2))
  local length=2*math.pi*radius/#segments*.79
  for i,p in ipairs(segments) do
   local angle=(i-1)*math.pi*2/#segments
   p.Size=Vector3.new(.07,.055,length*.86)
   p.CFrame=CFrame.new(at+Vector3.new(math.cos(angle)*radius,.08,math.sin(angle)*radius))*CFrame.Angles(0,-angle,0)
   p.Transparency=.25+.75*t
  end
 end)
end
local function orbit(r,a,held)
 local angle=Items.flailAngle(held)
 local radius=2.55+.55*Items.flailProgress(held)
 local ring=r.CFrame.RightVector*math.cos(angle)*radius+r.CFrame.LookVector*math.sin(angle)*radius
 return a+ring+Vector3.yAxis*(.38+.22*math.sin(angle)),angle
end
local function smooth(t) t=math.clamp(t,0,1); return t*t*(3-2*t) end
Run:BindToRenderStep("WildsFlailVisuals",Enum.RenderPriority.Character.Value+2,function(dt)
 local now=workspace:GetServerTimeNow()
 local seen={}
 for _,p in ipairs(Players:GetPlayers()) do
  local c=p.Character; local r=c and c:FindFirstChild("HumanoidRootPart"); local held=c and c:FindFirstChild("WildsHeld")
  local socket=held and held:FindFirstChild("FlailSocket",true)
  if not r or not socket or held:GetAttribute("Kind")~="iron_flail" or (workspace.CurrentCamera and (r.Position-workspace.CurrentCamera.CFrame.Position).Magnitude>180) then continue end
  seen[c]=true
  local e=cache[c] or create(c); local a=socket.WorldPosition
  local idle=a+Vector3.new(0,-1.8,0)
  local splashAt=c:GetAttribute("WildsFlailSplashAt")
  local splashPoint=c:GetAttribute("WildsFlailSplashPoint")
  if type(splashAt)=="number" and splashAt~=e.lastSplash and typeof(splashPoint)=="Vector3" then
   e.lastSplash=splashAt
   if now-splashAt<.35 then splashRing(splashPoint) end
  end
  local phase=c:GetAttribute("WildsFlailPhase")
  local start=c:GetAttribute("WildsFlailChargeAt")
  local release=c:GetAttribute("WildsFlailReleaseAt")
  local origin=c:GetAttribute("WildsFlailOrigin")
  local dir=c:GetAttribute("WildsFlailDirection")
  local range=c:GetAttribute("WildsFlailRange")
  local b=idle; local sag=.15; local spin=0; local active=false
  local heldTime=if type(start)=="number" then math.max(0,(if type(release)=="number" then release else now)-start) else 0
  local useFactor=c:GetAttribute("WildsFlailUseFactor") or 1
  heldTime*=useFactor
  if phase=="charge" then
   local target,angle=orbit(r,a,heldTime)
   local u=smooth(heldTime/.24)
   b=idle:Lerp(target,u); spin=angle; active=Items.flailProgress(heldTime)>.35; sag=.12
  elseif phase=="cast" then
   local target,angle=orbit(r,a,heldTime)
   local t=if type(release)=="number" then now-release else 0
   local u=smooth(t*useFactor/f.CastTime)
   local aim=if typeof(dir)=="Vector3" then dir else r.CFrame.LookVector
   local launch=r.Position+Vector3.new(0,-.35,0)
   b=target:Lerp(launch,u)+aim*(math.sin(u*math.pi)*.7)
   spin=angle+t*10; active=true; sag=.08
  elseif phase=="out" and typeof(origin)=="Vector3" and typeof(dir)=="Vector3" and type(range)=="number" then
   local outAt=c:GetAttribute("WildsFlailOutAt") or now
   local duration=c:GetAttribute("WildsFlailOutDuration") or Items.flailOutTime(range)
   local t=math.max(0,now-outAt)
   b=origin+dir*range*math.clamp(t/duration,0,1); spin=Items.flailAngle(heldTime)+t*16; sag=.08; active=true
  elseif phase=="return" then
   local point=c:GetAttribute("WildsFlailImpactPoint")
   local impact=c:GetAttribute("WildsFlailImpactAt")
   local duration=c:GetAttribute("WildsFlailReturnDuration") or f.MinReturnTime
   if typeof(point)=="Vector3" and type(impact)=="number" then
    local u=math.clamp((now-impact)/duration,0,1)
    b=point:Lerp(idle,u); spin=Items.flailAngle(heldTime)+u*5; sag=.15; active=u<.85
   end
  end
  -- Blend replication transitions without snapping the weight back to the grip.
  if e.phase~=phase then
   e.phase=phase; e.transitionAt=now; e.transitionFrom=e.lastHead or b
  end
  local blendTime=if phase=="out" or phase=="return" then .055 elseif phase=="cast" then .07 else .12
  local transition=smooth((now-(e.transitionAt or now))/blendTime)
  if e.transitionFrom then b=e.transitionFrom:Lerp(b,transition) end
  e.lastHead=b; e.trail.Enabled=active; draw(e,a,b,sag,spin)
 end
 for c in pairs(cache) do if not seen[c] then forget(c) end end
end)

