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
Run:BindToRenderStep("WildsFlailVisuals",Enum.RenderPriority.Character.Value+2,function()
 local now=workspace:GetServerTimeNow()
 local seen={}
 for _,p in ipairs(Players:GetPlayers()) do
  local c=p.Character; local r=c and c:FindFirstChild("HumanoidRootPart"); local held=c and c:FindFirstChild("WildsHeld")
  local socket=held and held:FindFirstChild("FlailSocket",true)
  if not r or not socket or held:GetAttribute("Kind")~="iron_flail" or (workspace.CurrentCamera and (r.Position-workspace.CurrentCamera.CFrame.Position).Magnitude>180) then continue end
  seen[c]=true
  local e=cache[c] or create(c); local a=socket.WorldPosition
  local start=c:GetAttribute("WildsFlailChargeAt"); local release=c:GetAttribute("WildsFlailReleaseAt")
  local b=a+Vector3.new(0,-1.8,0); local sag=.15; local spin=0; local active=false
  if type(release)=="number" then
   local origin=c:GetAttribute("WildsFlailOrigin"); local dir=c:GetAttribute("WildsFlailDirection"); local range=c:GetAttribute("WildsFlailRange")
   local impact=c:GetAttribute("WildsFlailImpactAt"); local point=c:GetAttribute("WildsFlailImpactPoint")
   if typeof(origin)=="Vector3" and typeof(dir)=="Vector3" and type(range)=="number" then
    local t=math.max(0,now-release)
    if type(impact)=="number" and typeof(point)=="Vector3" then
     local duration=math.max(.075,(point-a).Magnitude/f.ReturnSpeed); local u=math.clamp((now-impact)/duration,0,1)
     b=point:Lerp(a+Vector3.new(0,-1.8,0),u); active=u<1; sag=.12
    else
     b=origin+dir*math.min(range,t*f.OutSpeed); active=true; sag=.10
    if e.release~=release then e.release=release; e.releaseFrom=e.lastHead or b end
    if t<.075 then b=e.releaseFrom:Lerp(b,math.clamp(t/.075,0,1)) end
    end
    spin=t*18
   end
  elseif type(start)=="number" then
   local t=math.max(0,now-start); local u=math.clamp(t/.22,0,1)
   local angle=t*12; local radius=2.6+.6*math.clamp(t/f.ChargeTime,0,1)
   local orbit=r.CFrame.RightVector*math.cos(angle)*radius+r.CFrame.LookVector*math.sin(angle)*radius
   b=b:Lerp(a+orbit+Vector3.yAxis*(.35+math.sin(angle)*.33),u); sag=.12; spin=angle; active=u>.6
  end
  e.lastHead=b; e.trail.Enabled=active; draw(e,a,b,sag,spin)
 end
 for c in pairs(cache) do if not seen[c] then forget(c) end end
end)
