-- Lobby-only visual playback. Shared clock and one server-validated clip selection;
-- every client animates cached anchored geometry locally, never replicating per-frame CFrames.
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local Players=game:GetService("Players")
local Motion=require(RS:WaitForChild("ForestKingMotion"))
local player=Players.LocalPlayer
local exhibit=workspace:WaitForChild("Lobby"):WaitForChild("ForestKingExhibit")
local king=exhibit:WaitForChild("ForestKing")
local board=exhibit:WaitForChild("AnimationBoard")
local remote=RS:WaitForChild("ForestKingPreview")
local V=Vector3.new
local base=king:GetPivot()
local torso=king:WaitForChild("Torso")
local jaw=torso:WaitForChild("Face"):WaitForChild("JawHinge")
local function localPosition(m) return base:PointToObjectSpace(m:GetPivot().Position) end
local bodyPivot=localPosition(torso)
local jawPivot=localPosition(jaw)
-- Each BasePart belongs to exactly one rigid region, including nested decorative models.
local parts,original,region,frames={},{},{},{}
local function add(m,skip,id)
 for _,p in ipairs(m:GetDescendants()) do
  if p:IsA("BasePart") and not (skip and p:IsDescendantOf(skip)) then
   table.insert(parts,p); table.insert(original,base:ToObjectSpace(p.CFrame)); table.insert(region,id); table.insert(frames,p.CFrame)
  end
 end
end
add(torso,jaw,1); add(jaw,nil,2)
local arms={}
for i,suffix in ipairs({"Left","Right"}) do
 local upper=king:WaitForChild("Shoulder"..suffix)
 local lower=upper:WaitForChild("Elbow"..suffix)
 local hand=lower:WaitForChild("Wrist"..suffix)
 local a,b,c=localPosition(upper),localPosition(lower),localPosition(hand)
 local id=3+(i-1)*3
 add(upper,lower,id); add(lower,hand,id+1); add(hand,nil,id+2)
 arms[i]={a=a,b=b,c=c,l1=(b-a).Magnitude,l2=(c-b).Magnitude,id=id}
end
local function rotateFrom(a,b)
 local u,v=a.Unit,b.Unit; local d=math.clamp(u:Dot(v),-1,1)
 if d>.999999 then return CFrame.identity end
 local axis=u:Cross(v)
 if axis.Magnitude<.00001 then axis=u:Cross(if math.abs(u.Y)<.9 then Vector3.yAxis else Vector3.xAxis) end
 return CFrame.fromAxisAngle(axis.Unit,math.acos(d))
end
local function about(point,rotation)
 return CFrame.new(point)*rotation*CFrame.new(-point)
end
local function segment(a,b,at,to)
 return CFrame.new(at)*rotateFrom(b-a,to-at)*CFrame.new(-a)
end
local function elbowFor(arm,a,c,pole)
 local d=c-a; local len=d.Magnitude
 local u=if len>.00001 then d.Unit else (arm.c-arm.a).Unit
 len=math.clamp(len,math.abs(arm.l1-arm.l2)+.02,arm.l1+arm.l2-.02)
 c=a+u*len
 local x=(arm.l1^2-arm.l2^2+len^2)/(2*len)
 local r=math.sqrt(math.max(0,arm.l1^2-x*x))
 local v=pole-a; v-=u*v:Dot(u)
 if v.Magnitude<.001 then v=Vector3.yAxis-u*u.Y end
 if v.Magnitude<.001 then v=Vector3.xAxis-u*u.X end
 return a+u*x+v.Unit*r,c
end
local function transform(p)
 local root=base*CFrame.new(p.root)
 local body=CFrame.new(p.body)*about(bodyPivot,CFrame.Angles(p.pitch,0,p.roll))
 local joints={root*body,root*body*about(jawPivot,CFrame.Angles(p.jaw,0,0))}
 local wrists={}
 for i,arm in ipairs(arms) do
  local separate=p.independentArms or p.arm[i].Magnitude>.0001 or math.abs(p.armRoll[i])>.0001
  if separate then
   local free=CFrame.new(p.arm[i])*about(arm.a,CFrame.Angles(0,0,p.armRoll[i]))
   joints[arm.id]=root*free; joints[arm.id+1]=root*free; joints[arm.id+2]=root*free
  else
   local a=body:PointToWorldSpace(arm.a)
   local b,c=elbowFor(arm,a,arm.c+p.hand[i],body:PointToWorldSpace(arm.b))
   joints[arm.id]=root*segment(arm.a,arm.b,a,b)
   joints[arm.id+1]=root*segment(arm.b,arm.c,b,c)
   joints[arm.id+2]=root*CFrame.new(c)*CFrame.Angles(p.wrist[i],0,0)*CFrame.new(-arm.c)
  end
  wrists[i]=joints[arm.id+2]*CFrame.new(arm.c)
 end
 for i=1,#parts do frames[i]=joints[region[i]]*original[i] end
 workspace:BulkMoveTo(parts,frames,Enum.BulkMoveMode.FireCFrameChanged)
 return wrists,root*body
end
local effects=Instance.new("Folder"); effects.Name="LocalForestKingPreview"; effects.Parent=workspace
local wood=Color3.fromRGB(91,68,45)
local green=Color3.fromRGB(54,94,49)
local function piece(parent,name,size,cf,col,mat,shape)
 local p=Instance.new("Part"); p.Name=name; p.Size=size; p.CFrame=cf; p.Color=col; p.Material=mat or Enum.Material.Wood
 p.Shape=shape or Enum.PartType.Block; p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; p.Parent=parent; return p
end
local function model(name)
 local m=Instance.new("Model"); m.Name=name
 local root=piece(m,"Pivot",V(.1,.1,.1),CFrame.identity,wood); root.Transparency=1; m.PrimaryPart=root; m.Parent=effects; return m
end
local tree=model("PreviewTree")
piece(tree,"Trunk",V(12,1.65,1.65),CFrame.new(0,-1,0)*CFrame.Angles(0,0,math.pi/2),wood,Enum.Material.Wood,Enum.PartType.Cylinder)
for i=0,2 do
 local pos=V((i-1)*2.5,4.6+i*.7,0)
 piece(tree,"Crown",V(4.8,3.2,4.8),CFrame.new(pos),green,Enum.Material.LeafyGrass)
 for j=0,3 do
  local w=Instance.new("WedgePart"); w.Name="CanopySlope"; w.Size=V(5,3,2.5); w.CFrame=CFrame.new(pos)*CFrame.Angles(0,j*math.pi/2,0)*CFrame.new(0,.4,-1.25)
  w.Color=green:Lerp(Color3.fromRGB(76,119,62),j*.1); w.Material=Enum.Material.LeafyGrass; w.Anchored=true; w.CanCollide=false; w.CanTouch=false; w.CanQuery=false; w.CastShadow=false; w.Parent=tree
 end
end
local dummy=model("WoodenPracticeDummy")
piece(dummy,"Body",V(1.8,2.2,1),CFrame.new(0,.1,0),wood)
piece(dummy,"Head",V(1.35,1.35,1.35),CFrame.new(0,1.85,0),wood)
for _,s in ipairs({-1,1}) do
 piece(dummy,"Arm",V(.65,2,.75),CFrame.new(s*1.3,.15,0),wood)
 piece(dummy,"Leg",V(.75,1.9,.8),CFrame.new(s*.5,-1.85,0),wood)
end
local function show(m,visible)
 if m.Parent~=(if visible then effects else nil) then m.Parent=if visible then effects else nil end
end
show(tree,false); show(dummy,false)
local marker=piece(effects,"LandingMarker",V(.06,20,20),base*CFrame.new(0,.04,0)*CFrame.Angles(0,0,math.pi/2),Color3.fromRGB(230,116,45),Enum.Material.Neon,Enum.PartType.Cylinder); marker.Transparency=1
local dustRoot=piece(effects,"DustOrigin",V(.1,.1,.1),base,wood); dustRoot.Transparency=1
local dust=Instance.new("ParticleEmitter"); dust.Texture="rbxasset://textures/particles/smoke_main.dds"; dust.Rate=0; dust.Enabled=false; dust.Lifetime=NumberRange.new(.3,.7); dust.Speed=NumberRange.new(8,16); dust.SpreadAngle=Vector2.new(180,30); dust.Acceleration=V(0,-18,0); dust.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,1.1),NumberSequenceKeypoint.new(1,3.8)}); dust.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.35),NumberSequenceKeypoint.new(1,1)}); dust.Color=ColorSequence.new(Color3.fromRGB(157,122,81)); dust.Parent=dustRoot
local chips={}
local function chip(index)
 local q=chips[index]
 if q then return q end
 q=piece(effects,"WoodProjectile",V(.72,.68,1.15),base,wood,Enum.Material.Wood); chips[index]=q; return q
end
local lastDust=0
local lastToken=""
local clipId,started="idle",0
local finish=false
local function clearEffects()
 show(tree,false); show(dummy,false); marker.Transparency=1; lastDust=0
 for _,q in pairs(chips) do q.Transparency=1 end
end
local function updateToken()
 local token=king:GetAttribute("PreviewToken") or "idle:0"
 if token==lastToken then return end
 local id,t=token:match("^([%a_]+):([%d%.]+)$")
 if not Motion.ById[id] or not tonumber(t) then return end
 lastToken=token; clipId=id; started=tonumber(t); finish=false; clearEffects()
end
king:GetAttributeChangedSignal("PreviewToken"):Connect(updateToken)
updateToken()
-- SurfaceGui lives in PlayerGui so its TextButtons work on mouse and touch.
local gui=Instance.new("SurfaceGui"); gui.Name="ForestKingAnimationPanel"; gui.Adornee=board; gui.Face=Enum.NormalId.Front; gui.Active=true; gui.LightInfluence=0; gui.MaxDistance=55; gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize; gui.CanvasSize=Vector2.new(1200,800); gui.Parent=player:WaitForChild("PlayerGui")
local bg=Instance.new("Frame"); bg.Size=UDim2.fromScale(1,1); bg.BackgroundColor3=Color3.fromRGB(25,42,36); bg.BorderSizePixel=0; bg.Parent=gui
local function label(text,pos,size,fontSize,color)
 local l=Instance.new("TextLabel"); l.Text=text; l.Position=pos; l.Size=size; l.BackgroundTransparency=1; l.Font=Enum.Font.GothamBold; l.TextSize=fontSize; l.TextColor3=color; l.Parent=bg; return l
end
local cream=Color3.fromRGB(245,236,211)
label("FOREST KING — ANIMAÇÕES",UDim2.fromOffset(15,8),UDim2.fromOffset(1170,77),49,cream)
local status=label("Selecione uma animação",UDim2.fromOffset(15,79),UDim2.fromOffset(1170,52),34,Color3.fromRGB(177,202,164))
local buttons={}
for i,clip in ipairs(Motion.Clips) do
 local col=(i-1)%3; local row=math.floor((i-1)/3)
 local b=Instance.new("TextButton"); b.Name=clip.id; b.Text=clip.label; b.Font=Enum.Font.GothamBold; b.TextSize=34; b.TextColor3=cream
 b.Size=UDim2.fromOffset(375,118); b.Position=UDim2.fromOffset(20+col*395,142+row*129); b.BackgroundColor3=Color3.fromRGB(56,78,60); b.BorderSizePixel=0; b.AutoButtonColor=true; b.Parent=bg
 local corner=Instance.new("UICorner"); corner.CornerRadius=UDim.new(0,15); corner.Parent=b
 buttons[clip.id]=b
 b.Activated:Connect(function() remote:FireServer(clip.id) end)
end
local last=0
local previousActive
local function props(p,t,wrists,body)
 local mode=p.prop
 local treeMode=mode=="planted" or mode=="held" or mode=="rolling" or mode=="airborne" or mode=="swallow"
 show(tree,treeMode)
 if treeMode then
  if mode=="planted" then tree:ScaleTo(1); tree:PivotTo(base*CFrame.new(12,5,-2))
  elseif mode=="held" or mode=="swallow" then
   local s=if mode=="swallow" then math.max(.015,p.propT) else 1
   if math.abs(tree:GetScale()-s)>.015 then tree:ScaleTo(s) end
   tree:PivotTo(wrists[2]*CFrame.new(0,0,-1.8)*CFrame.Angles(0,0,math.pi/2))
  else
   if tree:GetScale()~=1 then tree:ScaleTo(1) end
   local q=p.propT
   if mode=="rolling" then
    local drop=math.clamp(q/.30,0,1)
    tree:PivotTo(base*CFrame.new(2*(1-drop),5.8*(1-drop)+2.8,-7-8*drop-17*math.max(0,q-.3))*CFrame.Angles(q*10,0,math.pi/2))
   else
    local u=math.clamp(q/1.35,0,1)
    tree:PivotTo(base*CFrame.new(2*(1-u),5+15*math.sin(u*math.pi),-8-24*u)*CFrame.Angles(q*5.5,0,math.pi/2))
   end
  end
 end
 show(dummy,mode=="dummy" or mode=="dummyFlight")
 if mode=="dummy" then
  dummy:PivotTo(CFrame.new((wrists[1].Position+wrists[2].Position)*.5+base.LookVector*2)*base.Rotation)
 elseif mode=="dummyFlight" then
  local q=math.clamp(p.propT/1.15,0,1)
  dummy:PivotTo(base*CFrame.new(0,9+10*math.sin(q*math.pi)-6*q,-7-21*q)*CFrame.Angles(-q*math.pi,0,0))
 end
 marker.Transparency=if p.marker then .79 else 1
 if p.dust>0 and p.dust~=lastDust then
  dustRoot.CFrame=base*CFrame.new(0,.5,0); dust:Emit(if clipId=="death" then 55 else 24); lastDust=p.dust
 end
 for i=1,5 do
  local age=t-(2+.25+(i-1)*.43)
  local visible=clipId=="spit" and i<=p.shots and age>=0 and age<.8
  if visible then
   local q=chip(i); q.Transparency=0; q.CFrame=base*CFrame.new(0,8.4-age*4,-4.8-age*38)*CFrame.Angles(age*8,0,0)
  elseif chips[i] then chips[i].Transparency=1 end
 end
end
Run.RenderStepped:Connect(function()
 local cam=workspace.CurrentCamera; if not cam then return end
 local now=workspace:GetServerTimeNow(); local elapsed=math.max(0,now-started)
 local clip=Motion.ById[clipId] or Motion.ById.idle
 local playing=clipId~="idle" and elapsed<clip.duration
 local deathHold=clipId=="death" and elapsed<clip.duration+1.25
 local active=if playing or deathHold then clipId else "idle"
 if active~=previousActive then
  previousActive=active
  status.Text=if active=="idle" then "Selecione uma animação" else clip.label
  for id,b in pairs(buttons) do b.BackgroundColor3=if id==active then Color3.fromRGB(103,129,67) else Color3.fromRGB(56,78,60) end
 end
 local distance=(cam.CFrame.Position-base.Position).Magnitude
 if distance>150 then if not finish then clearEffects(); finish=true end; return end
 if now-last<(if active=="idle" or distance>85 then 1/18 else 1/30) then return end
 last=now
 local t=if active=="idle" then now%120 else math.min(elapsed,clip.duration)
 local p=Motion.sample(active,t)
 local wrists,body=transform(p)
 if active~="idle" then props(p,elapsed,wrists,body); finish=false
 elseif not finish then clearEffects(); finish=true end
end)
