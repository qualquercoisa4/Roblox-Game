-- Only the site, heat and rescue timestamp are replicated. Pose the local R15
-- before simulation so that shoulder, elbow and waist pivots follow the body.
local RS=game:GetService("ReplicatedStorage")
local Tags=game:GetService("CollectionService")
local Run=game:GetService("RunService")
local G=require(RS:WaitForChild("FacetedGeometry"))
local view=RS:WaitForChild("MerchantView")
task.spawn(function()
 local player=game.Players.LocalPlayer
 while task.wait(.3) do
  local cam=workspace.CurrentCamera
  if cam and player:GetAttribute("FrozenCave") then view:FireServer(cam.CFrame,cam.DiagonalFieldOfView) end
 end
end)
local template=RS:WaitForChild("MerchantR15")
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local rgb=Color3.fromRGB
local olive,fold,trim=rgb(76,80,56),rgb(57,61,44),rgb(109,109,78)
local hide,strap,wood=rgb(78,51,38),rgb(121,81,55),rgb(150,105,68)
local gold,ink,skin=rgb(205,155,80),rgb(32,25,27),rgb(244,195,148)
local amber,cyan=rgb(255,209,115),rgb(95,239,241)
local function piece(model,size,cf,color)
 local p=Instance.new("Part")
 p.Size=size; p.CFrame=cf; p.Color=color; p.Material=Enum.Material.SmoothPlastic
 p.CanTouch=false; p.CanQuery=false; p.CanCollide=false; p.CastShadow=false
 p.Anchored=true; p.Massless=true; p.Parent=model
 return p
end
local function bind(limb,p,cf)
 p.CFrame=limb.CFrame*cf; p.Anchored=false; p.Massless=true
 local w=Instance.new("Weld"); w.Part0=limb; w.Part1=p; w.C0=cf; w.Parent=p
end
local function detail(limb,size,cf,color)
 local p=piece(limb,size,cf,color); bind(limb,p,cf); return p
end
local function facet(limb,a,b,c,col)
 local t=G.triangle(limb,a,b,c,col)
 if t then for i=4,5 do bind(limb,t[i],t[i].CFrame) end end
end
local function rod(limb,a,b,r,col)
 return detail(limb,V(r,r,(b-a).Magnitude),CFrame.lookAt((a+b)/2,b),col)
end
local function lamp(limb,x,y,z,r)
 detail(limb,V(.34,.5,.34)*r,C(x,y,z),amber).Material=Enum.Material.Neon
 for _,s in ipairs({-1,1}) do
  detail(limb,V(.45,.07,.45)*r,C(x,y+s*.27*r,z),hide)
  for _,d in ipairs({-1,1}) do detail(limb,V(.04,.5,.04)*r,C(x+s*.18*r,y,z+d*.18*r),hide) end
 end
end
local function face(head)
 local panel=detail(head,V(1.25,1.1,.02),C(0,0,-head.Size.Z*.5-.015),skin)
 panel.Transparency=1
 local gui=Instance.new("SurfaceGui"); gui.Face=Enum.NormalId.Front; gui.CanvasSize=Vector2.new(250,220); gui.LightInfluence=.35; gui.Parent=panel
 local function mark(parent,x,y,w,h,r,color,angle)
  local f=Instance.new("Frame"); f.AnchorPoint=Vector2.new(.5,.5); f.Position=UDim2.fromOffset(x,y); f.Size=UDim2.fromOffset(w,h)
  f.Rotation=angle or 0; f.BorderSizePixel=0; f.BackgroundColor3=color
  local corner=Instance.new("UICorner"); corner.CornerRadius=UDim.new(0,r); corner.Parent=f; f.Parent=parent
  return f
 end
 local function layer()
  local f=Instance.new("Frame"); f.BackgroundTransparency=1; f.Size=UDim2.fromScale(1,1); f.Parent=gui; return f
 end
 local scared,happy=layer(),layer()
 for _,s in ipairs({-1,1}) do
  mark(gui,125+32*s,89,20,29,12,ink)
  mark(scared,125+34*s,58,33,7,4,ink,24*s)
 end
 mark(scared,125,150,104,49,17,ink)
 mark(scared,125,150,92,36,13,rgb(253,247,226))
 for i=-2,2 do mark(scared,125+16*i,150,4,36,1,ink) end
 mark(scared,125,150,94,5,1,ink)
 mark(happy,143,152,45,51,20,ink)
 mark(happy,143,150,29,38,14,rgb(245,160,153))
 mark(happy,124,131,84,10,4,ink)
 return function(frozen) scared.Visible=frozen; happy.Visible=not frozen end
end
local function dress(rig,staff)
 local head,body,belt=rig.Head,rig.UpperTorso,rig.LowerTorso
 for _,p in ipairs(rig:GetChildren()) do
  if p:IsA("BasePart") and p.Name~="Part" then
   p.Color=if p==head or p.Name:find("Hand") then skin elseif p.Name:find("Leg") or p.Name:find("Foot") then hide else olive
   if p:IsA("MeshPart") then p.TextureID="" end
  end
 end
 -- Open hood with a pointed brow, stitched rim, side folds and a nape.
 local front={V(-.77,-.54,-.58),V(-.84,.02,-.69),V(-.59,.58,-.73),V(0,.81,-.84),V(.59,.58,-.73),V(.84,.02,-.69),V(.77,-.54,-.58)}
 for i=1,#front-1 do
  local a,b=front[i],front[i+1]
  local c,d=V(a.X*1.16,a.Y*1.2,.36),V(b.X*1.16,b.Y*1.2,.36)
  facet(head,a,b,c,olive); facet(head,b,d,c,if i%2==0 then fold else olive)
  facet(head,c,d,V(0,-.46,.89),fold)
  rod(head,a,b,.09,trim)
 end
 for _,s in ipairs({-1,1}) do
  local side=if s==1 then "Right" else "Left"
  local arm=rig[side.."UpperArm"]
  detail(arm,V(1.05,.42,1.11),C(0,.2,0)*A(0,0,-s*.18),fold)
  detail(arm,V(1.08,.13,1.14),C(0,.44,0)*A(0,0,-s*.18),trim)
  detail(rig[side.."LowerArm"],V(.93,.17,.98),C(0,-.26,0),hide)
  detail(rig[side.."Foot"],V(.94,.42,1.15),C(0,0,-.07),hide)
  detail(rig[side.."LowerLeg"],V(.96,.19,1),C(0,.16,0),strap)
  rod(body,V(0,.22,-.74),V(s*1.15,.66,-.38),.32,trim)
  rod(body,V(s*.7,.69,-.45),V(s*.79,-.38,-.47),.14,strap)
  facet(body,V(0,.6,.56),V(s*1.14,.66,.48),V(s*1.67,-2.38,1.05),olive)
  facet(body,V(0,.6,.56),V(s*1.67,-2.38,1.05),V(0,-2.16,1.29),fold)
 end
 rod(body,V(.74,.65,-.58),V(-.84,-.62,-.59),.17,hide)
 detail(belt,V(2.08,.24,1.09),C(),hide)
 detail(belt,V(.49,.45,.3),C(-.7,-.11,-.58),strap)
 detail(belt,V(.12,.13,.06),C(-.7,-.07,-.75),gold)
 detail(belt,V(.29,.29,.29),C(.39,-.26,-.66)*A(.65,.67,.4),cyan).Material=Enum.Material.Neon
 detail(belt,V(.12,.2,.12),C(.39,-.05,-.66),gold)
 lamp(belt,.88,-.39,-.58,.69)
 detail(body,V(2.18,2.15,1.02),C(0,.46,1.05),strap)
 for _,y in ipairs({-.29,1.28}) do detail(body,V(2.23,.15,1.1),C(0,y,1.05),hide) end
 rod(body,V(.28,.48,1.05),V(.98,2.68,1.04),.16,wood)
 for _,s in ipairs({-1,1}) do
  local a,b=V(.93,2.54,1.04),V(.93+s*.88,2.43-s*.22,1.04)
  facet(body,a+V(0,.15,0),a-V(0,.13,0),b,rgb(145,149,144))
 end
 for i=1,2 do
  local cf=C(1.08+i*.21,.91,1)*A(.12,0,-.19*i)
  detail(body,V(1.76,.3,.3),cf*A(0,0,math.pi/2),rgb(229,205,153)).Shape=Enum.PartType.Cylinder
  detail(body,V(.12,.33,.33),cf*A(0,0,math.pi/2),hide).Shape=Enum.PartType.Cylinder
 end
 if staff then
  local hand=rig.RightHand
  rod(hand,V(0,-1.91,-.3),V(0,2.47,-.3),.14,wood)
  rod(hand,V(0,2.47,-.3),V(.68,2.32,-.3),.16,wood)
  rod(hand,V(.65,2.32,-.3),V(.65,1.99,-.3),.05,hide)
  lamp(hand,.65,1.73,-.3,1)
 end
 return face(head)
end
local function smoke(at)
 local anchor=piece(workspace,V(.1,.1,.1),C(at),ink); anchor.Transparency=1
 local cloud=Instance.new("ParticleEmitter")
 cloud.Texture="rbxasset://textures/particles/smoke_main.dds"; cloud.Rate=0
 cloud.Color=ColorSequence.new(rgb(241,224,190),rgb(114,127,142))
 cloud.Size=NumberSequence.new(2.6,6.5); cloud.Transparency=NumberSequence.new(.08,1)
 cloud.Lifetime=NumberRange.new(.68,1.24); cloud.Speed=NumberRange.new(4,10)
 cloud.SpreadAngle=Vector2.new(68,68); cloud.Rotation=NumberRange.new(-180,180)
 cloud.RotSpeed=NumberRange.new(-90,90); cloud.Parent=anchor; cloud:Emit(52)
 game:GetService("Debris"):AddItem(anchor,1.5)
end
local function smooth(t)
 t=math.clamp(t,0,1); return t*t*(3-2*t)
end
local function frost(rig,origin)
 local cold=rgb(185,238,255)
 local flecks={}
 for i=1,14 do
  local p=piece(rig,V(.07,.18+(i%4)*.1,.05),origin,cold)
  p.Material=Enum.Material.Glass
  table.insert(flecks,p)
 end
 local puddle=piece(rig,V(.04,5.4,7.9),origin*A(0,0,math.pi/2),rgb(95,187,219))
 puddle.Shape=Enum.PartType.Cylinder; puddle.Material=Enum.Material.Glass
 local mist=Instance.new("ParticleEmitter")
 mist.Texture="rbxasset://textures/particles/smoke_main.dds"; mist.Rate=0; mist.Lifetime=NumberRange.new(.3,.8)
 mist.Color=ColorSequence.new(cold); mist.Speed=NumberRange.new(1,3); mist.Transparency=NumberSequence.new(.55,1)
 mist.Size=NumberSequence.new(1.1,2.5); mist.Parent=puddle
 local prev=0
 return function(h)
  puddle.Transparency=1-.46*h
  if h-prev>.018 then mist:Emit(3); prev=h end
  for i,p in ipairs(flecks) do
   local x=(i*37%17/17-.5)*(7.8-h*1.6)
   local y=(i*23%13/13+.04)*7.6*(1-h*h)
   p.CFrame=origin*C(x,y,-2.91+h*.5)*A(0,0,math.sin(i))
   p.Transparency=.24+.76*h
  end
 end
end
local function create(marker)
 local origin=marker:GetAttribute("Origin")
 local frozen=marker.Name=="FrozenMerchant"
 local rig=template:Clone()
 rig.PrimaryPart=rig.HumanoidRootPart
 rig:PivotTo(origin*C(0,rig.Humanoid.HipHeight+rig.HumanoidRootPart.Size.Y*.5,0))
 if frozen then
  local glow=Instance.new("PointLight"); glow.Color=cyan; glow.Range=17; glow.Brightness=1.45; glow.Parent=rig.HumanoidRootPart
  local clue=Instance.new("BillboardGui"); clue.Size=UDim2.fromOffset(44,42); clue.StudsOffsetWorldSpace=V(0,5,0)
  clue.MaxDistance=86; clue.Parent=rig.HumanoidRootPart
  local sign=Instance.new("TextLabel"); sign.BackgroundTransparency=1; sign.Font=Enum.Font.Garamond; sign.TextSize=38
  sign.Size=UDim2.fromScale(1,1); sign.TextColor3=amber; sign.TextStrokeTransparency=.25; sign.Text="!"; sign.Parent=clue
  marker:GetAttributeChangedSignal("Rescue"):Once(function() clue:Destroy() end)
 end
 local thaw=frozen and frost(rig,origin)
 local expression=dress(rig,not frozen)
 local joints={}
 for _,m in ipairs(rig:GetDescendants()) do if m:IsA("Motor6D") then joints[m.Name]=m end end
 local function pose(name,x,y,z)
  if joints[name] then joints[name].Transform=A(x,y,z) end
 end
 if frozen then
  local base=origin*C(2.75,0,-1.35)
  local function shaft(a,b,r)
   piece(rig,V(r,r,(b-a).Magnitude),base*CFrame.lookAt((a+b)/2,b),wood)
  end
  shaft(V(-.45,0,0),V(.15,5.7,0),.16)
  shaft(V(.15,5.7,0),V(.8,5.48,0),.16)
  shaft(V(.78,5.5,0),V(.78,5.17,0),.06)
  piece(rig,V(.4,.52,.4),base*C(.78,4.91,0),amber).Material=Enum.Material.Neon
  for _,y in ipairs({4.62,5.2}) do piece(rig,V(.5,.09,.5),base*C(.78,y,0),hide) end
 end
 rig.Parent=workspace
 local arrival=marker:GetAttribute("Arrival")
 if arrival and workspace:GetServerTimeNow()-arrival<1.2 then
  smoke(origin.Position)
  for _,p in ipairs(rig:GetDescendants()) do
   if p:IsA("BasePart") then
    p.LocalTransparencyModifier=1
    game:GetService("TweenService"):Create(p,TweenInfo.new(.48,Enum.EasingStyle.Quad),{LocalTransparencyModifier=0}):Play()
   end
  end
 end
 local bomb,thrown,heat=nil,false,marker:GetAttribute("Heat") or 0
 return function(now,dt)
  local stamp=marker:GetAttribute("Rescue")
  local t=if stamp then now-stamp else -10
  if frozen then
   heat+=((marker:GetAttribute("Heat") or 0)-heat)*math.min(1,dt*14)
   thaw(heat)
   marker.LocalTransparencyModifier=heat^2
  end
  local fear=if frozen then 1-smooth(t/.38) else 0
  expression(fear>.5)
  local bow=smooth((t-.34)/.47)-smooth((t-.88)/.47)
  local wave=smooth((t-1.22)/.32)-smooth((t-1.96)/.28)
  local toss=smooth((t-2.08)/.24)-smooth((t-2.34)/.2)
  local hello=if arrival then 1-smooth((now-arrival-.65)/.45) else 0
  local shake=.027*math.sin(now*28)*fear
  pose("Waist",-.56*bow+.026*math.sin(now*2),0,shake)
  pose("Neck",-.36*bow+.08*math.sin(now*1.7),.17*math.sin(now*.85),-.1*wave)
  pose("RightShoulder",.21+fear*.65+bow*.93,0,.12+fear*1.55-bow*.43)
  pose("RightElbow",bow*.85+.16,0,0)
  pose("LeftShoulder",fear*.77+wave*.5+toss*1.36+hello*.6,0,-.14-fear*1.52-2.1*(wave+hello))
  pose("LeftElbow",.17+.53*wave,0,.32*math.sin(now*17)*(wave+hello))
  pose("LeftHip",.21*fear,0,-.22*fear); pose("RightHip",-.24*fear,0,.24*fear)
  if t>=2.3 and t<2.8 then
   if not bomb then bomb=piece(rig,V(.35,.35,.35),rig.LeftHand.CFrame,ink); bomb.Shape=Enum.PartType.Ball; bomb:SetAttribute("Start",bomb.Position) end
   local u=(t-2.3)*2
   bomb.Position=bomb:GetAttribute("Start"):Lerp(origin:PointToWorldSpace(V(0,.2,-1)),u)+V(0,4*u*(1-u),0)
  elseif t>=2.8 and not thrown then
   thrown=true; smoke(origin:PointToWorldSpace(V(0,.2,-1)))
   if bomb then bomb:Destroy() end
  end
  if t>=2.97 and rig.Parent then rig.Parent=nil end
 end,function() rig:Destroy() end
end
local active={}
local nextCheck=0
Run.PreSimulation:Connect(function(dt)
 local now=workspace:GetServerTimeNow()
 if now>=nextCheck and workspace.CurrentCamera then
  nextCheck=now+.25
  local pos=workspace.CurrentCamera.CFrame.Position
  for _,p in ipairs(Tags:GetTagged("WildsMerchant")) do
   if not active[p] and p:GetAttribute("Origin") and p:IsDescendantOf(workspace) and (p.Position-pos).Magnitude<135 then active[p]={create(p)} end
  end
  for p,e in pairs(active) do
   if not p:IsDescendantOf(workspace) or (p.Position-pos).Magnitude>155 then e[2](); active[p]=nil end
  end
 end
 for _,e in pairs(active) do e[1](now,dt) end
end)
