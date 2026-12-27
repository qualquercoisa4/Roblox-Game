-- Stream small local habitats around the viewer. No terrain edits or server physics.
local RS=game.ReplicatedStorage
local Run=game:GetService("RunService")
local Players=game:GetService("Players")
local Lighting=game:GetService("Lighting")
local Water=require(RS:WaitForChild("WaterSurface"))
local G=require(RS:WaitForChild("FacetedGeometry"))
local V,C,A,hex=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromHex
local mobile=game:GetService("UserInputService").TouchEnabled
local budget=if mobile then 9 else 16
local patches={}
local palettes={
 forest={"226F50","9CCE62","92CFC2"},jungle={"13685B","70DD65","75CCA6"},
 desert={"617D37","D4D874","9EDCD0"},snow={"246E85","B4E2CF","83C9FE"},
 beach={"126765","79CE8F","75C5E6"},cave={"15435D","4FCEC9","619ED8"},
 grotto={"145964","67F6A9","64D4CE"},
}
local function stem(model,a,b,width,color)
 local p=Instance.new("Part")
 p.Name="Stem"; p.Color=color; p.Material=Enum.Material.SmoothPlastic
 p.Size=V(width,width,(a-b).Magnitude)
 p.CFrame=CFrame.lookAt((a+b)*.5,b,Vector3.xAxis)
 p.Anchored=true; p.CastShadow=false; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false
 p.Parent=model
end

-- A raised midrib splits each leaf into a shadow plane and a lit plane.
local function leaf(model,base,axis,tip,halfWidth,color)
 local fold=base:Lerp(tip,.52)+V(0,.085,0)
 local shoulder=fold-axis*.047
 local side=axis:Cross(Vector3.yAxis)*halfWidth
 local left,right=shoulder+side,shoulder-side
 local pale=color:Lerp(hex("DDDF87"),.18)
 G.triangle(model,base,left,fold,color)
 G.triangle(model,base,fold,right,pale)
 G.triangle(model,fold,left,tip,color:Lerp(pale,.43))
 G.triangle(model,fold,tip,right,pale)
end

local function meadow(zone,bed,depth,rng)
 local colors=palettes[zone] or palettes.forest
 local base,tip=hex(colors[1]),hex(colors[2])
 local model=Instance.new("Model")
 local shore=depth<1.65 and (zone=="forest" or zone=="jungle" or zone=="desert")
 model.Name=if shore then "Cattails" else "Ribbonweed"
 local spread=if shore then .8 else .55
 local blades=if mobile then 5 else 8
 local phase=rng:NextNumber(0,6.28)
 for i=1,blades do
  local angle=i*2.4+phase
  local axis=V(math.cos(angle),0,math.sin(angle))
  local start=axis*rng:NextNumber(.05,spread)-V(0,.13,0)
  local height=if shore then depth+rng:NextNumber(.38,1.38) else math.min(3.7,depth*.88)*rng:NextNumber(.54,1)
  local reach=axis*rng:NextNumber(.37,1.04)
  local bend=V(.36,0,.14)*(if shore then .32 else height*.72)
  local peak=start+V(0,height,0)+reach+bend
  local center=start+V(0,height*.63,0)+reach*.31+bend*.27
  local side=V(-axis.Z,0,axis.X)*(if shore then .081 else .148)
  local green=base:Lerp(tip,rng:NextNumber(.09,.42))
  local ridge=center+axis*.062
  G.triangle(model,start,center-side,ridge,base)
  G.triangle(model,start,ridge,center+side,green)
  G.triangle(model,center-side,peak,ridge,green)
  G.triangle(model,center+side,ridge,peak,green:Lerp(tip,.42))
 end
 if shore then
  for i=1,rng:NextInteger(2,4) do
   local p=V((i-2)*.34,-.14,rng:NextNumber(-.32,.32))
   local dir=V(rng:NextNumber(-.18,.18),1,rng:NextNumber(-.1,.1)).Unit
   local top=p+dir*(depth+rng:NextNumber(1.42,2.25))
   stem(model,p,top+dir*.58,.045,hex("91A45A"))
   stem(model,top,top+dir*.44,.14,hex("82482F"))
   stem(model,top+dir*.41,top+dir*.48,.125,hex("CE965B"))
  end
 end
 model.WorldPivot=C(); model:PivotTo(C(bed))
 return model
end

local function pad(model,center,radius,angle,color)
 local function rim(i)
  local t=angle+i*math.pi/5
  return center+V(math.cos(t)*radius,.02+.018*math.sin(3*t),math.sin(t)*radius*.87)
 end
 for j=1,9 do
  local a,b=rim(j),rim(j+1)
  G.triangle(model,center,a,b,color:Lerp(hex("B7D773"),.06*(j%3)))
  if j%3==1 then
   local vein=center:Lerp(a,.81)
   G.triangle(model,center+V(0,.015,0),vein+V(0,.016,0),vein:Lerp(b,.064)+V(0,.016,0),hex("97C575"))
  end
 end
end
local function lily(rng,at)
 local model=Instance.new("Model"); model.Name="WaterLily"
 local radius=rng:NextNumber(.62,.87)
 pad(model,V(0,0,0),radius,.14,hex("3C8055"))
 pad(model,V(-radius*1.43,.015,radius*.54),radius*.58,2.4,hex("639852"))
 if not mobile then pad(model,V(radius*1.14,.028,radius*.68),radius*.47,4.1,hex("417A52")) end
 if rng:NextNumber()<.68 then
  local center=V(-.13,.044,-.06)
  local petals=if mobile then 6 else 10
  for j=1,petals do
   local inner=j>petals*.6
   local angle=if inner then (j-1)*math.pi*.5+.46 else j*math.pi/(if mobile then 2 else 3)
   local axis=V(math.sin(angle),0,math.cos(angle))
   local peak=center+axis*(if inner then .25 else .445)+V(0,if inner then .31 else .16,0)
   leaf(model,center,axis,peak,.126,if inner then hex("FFF2DB") else hex("EF94AC"))
  end
  stem(model,center,center+V(0,.17,0),.094,hex("FFC64A"))
 end
 model.WorldPivot=C(); model:PivotTo(C(at))
 return model
end
local checked={}
local function probe(x,z,origin,now)
 local key=x..":"..z
 if checked[key] and checked[key]>now then return end
 checked[key]=now+5
 local rng=Random.new((x*73856093+z*19349663)%2147483647)
 local q=V(x*7+rng:NextNumber(.5,6.5),origin.Y,z*7+rng:NextNumber(.5,6.5))
 local y,depth,zone=Water.sample(q)
 if not y or depth<.62 or depth>26 then return end
 local top=V(q.X,y,q.Z)
 for _,p in ipairs(patches) do if (p.top-top).Magnitude<4 then return end end
 local flower=(zone=="forest" or zone=="jungle" or zone=="desert") and depth>1.65 and depth<5 and rng:NextNumber()<.44
 -- A floating rosette must fit in the water, even along a curved bank.
 if flower then
  for i=0,5 do
   local a=i*math.pi/3
   local y2=Water.sample(top+V(1.65*math.sin(a),0,1.65*math.cos(a)))
   if not y2 or math.abs(y-y2)>.04 then flower=false; break end
  end
 end
 local at=if flower then top+V(0,.062,0) else top-V(0,depth,0)
 local model=if flower then lily(rng,at) else meadow(zone,at,depth,rng)
 local parts=model:GetChildren()
 for _,p in ipairs(parts) do p.LocalTransparencyModifier=1 end
 model.Parent=workspace
 table.insert(patches,{model=model,parts=parts,at=at,top=top,flower=flower,born=now,phase=rng:NextNumber(0,6.28)})
end

local tint=Instance.new("ColorCorrectionEffect")
tint.Name="UnderwaterTint"; tint.Enabled=false; tint.Parent=Lighting
local blur=Instance.new("BlurEffect")
blur.Name="UnderwaterSoftness"; blur.Enabled=false; blur.Size=0; blur.Parent=Lighting
local mote=Instance.new("Part")
mote.Name="WaterMotes"; mote.Transparency=1; mote.Anchored=true
mote.CanQuery=false; mote.CanTouch=false; mote.CanCollide=false; mote.CastShadow=false
mote.Size=V(18,5,16); mote.Parent=workspace
local bubbles=Instance.new("ParticleEmitter")
bubbles.Texture="rbxasset://textures/particles/sparkles_main.dds"
bubbles.Rate=if mobile then 8 else 18
bubbles.Size=NumberSequence.new(.09,.025)
bubbles.Lifetime=NumberRange.new(1.4,2.8)
bubbles.Speed=NumberRange.new(.45,1.2)
bubbles.SpreadAngle=Vector2.new(24,24)
bubbles.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.25,.48),NumberSequenceKeypoint.new(1,1)})
bubbles.Color=ColorSequence.new(hex("D1FFFD"))
bubbles.Enabled=false; bubbles.Parent=mote

local blend,depth,nextCheck=0,0,0
local shade=Color3.new(1,1,1)
Run.RenderStepped:Connect(function(dt)
 local camera=workspace.CurrentCamera
 if not camera then return end
 local now=os.clock()
 local eye=camera.CFrame.Position
 if now>=nextCheck then
  nextCheck=now+.045
  local y,bed,zone=Water.sample(eye)
  depth=if y and eye.Y>y-bed then math.max(0,y-eye.Y) else 0
  if depth>.025 then shade=hex((palettes[zone] or palettes.beach)[3]) end
 end
 local underwater=depth>.025
 if underwater~=bubbles.Enabled then
  bubbles.Enabled=underwater
  if not underwater then bubbles:Clear() end
 end
 if not underwater and blend==0 then return end
 blend+=((if underwater then 1 else 0)-blend)*(1-math.exp(-dt*9))
 if blend<.003 and not underwater then blend=0 end
 local deep=math.clamp(depth/14,0,1)
 tint.Enabled=blend>0; blur.Enabled=tint.Enabled
 tint.TintColor=Color3.new(1,1,1):Lerp(shade,blend*(.73+.22*deep))
 tint.Brightness=blend*(.012*math.sin(now*2.2)-.03-.12*deep)
 tint.Saturation=-.16*blend; tint.Contrast=blend*(.045-.13*deep)
 blur.Size=blend*(1.25+deep*2.4)
 mote.CFrame=C(eye+camera.CFrame.LookVector*8-V(0,2,0))
end)

local cursor,elapsed,cleanup=0,0,0
local offsets={}
for x=-6,6 do for z=-6,6 do
 if x*x+z*z<=36 then table.insert(offsets,Vector2.new(x,z)) end
end end
table.sort(offsets,function(a,b) return a.Magnitude<b.Magnitude end)
Run.Heartbeat:Connect(function(dt)
 elapsed+=dt
 if elapsed<.083 then return end
 elapsed=0
 local char=Players.LocalPlayer.Character
 local root=char and char:FindFirstChild("HumanoidRootPart")
 if not root then return end
 local origin,now=root.Position,os.clock()
 for i=#patches,1,-1 do
  local p=patches[i]
  local distance=(p.top-origin).Magnitude
  if distance>48 or not Water.surfaceAt(p.top) then
   p.model:Destroy(); table.remove(patches,i); continue
  end
  local fade=math.clamp(math.max(1-(now-p.born)*2,(distance-37)/11),0,1)
  if p.fade~=fade then
   for _,piece in ipairs(p.parts) do piece.LocalTransparencyModifier=fade end
   p.fade=fade
  end
  if distance<34 then
   local wave=math.sin(now*1.46+p.phase)
   p.model:PivotTo(if p.flower then C(p.at+V(0,.012*wave,0))*A(0,p.phase,.012*wave)
    else C(p.at)*A(.023*wave,p.phase,.046*math.sin(now*1.35+p.phase)))
  end
 end
 if #patches<budget then
  for _=1,6 do
   cursor=cursor%#offsets+1
   local offset=offsets[cursor]
   local previous=#patches
   probe(math.floor(origin.X/7)+offset.X,math.floor(origin.Z/7)+offset.Y,origin,now)
   if #patches~=previous then break end
  end
 end
 if now>=cleanup then
  cleanup=now+5
  for key,expires in pairs(checked) do if expires<=now then checked[key]=nil end end
 end
end)

-- A curious harp seal surfaces on a shared clock. The rig is purely local.
local function sealPup()
 local m=Instance.new("Model"); m.Name="HarpSeal"
 local eyes={}
 local function oval(pos,size,tint,detail)
  G.ellipsoid(m,C(pos),size,hex(tint),detail or 6,if detail then 5 else 3,.045)
 end
 -- A continuous piebald coat, from the neck to the caudal peduncle.
 local last,limbs=nil,{}
 for _,ring in ipairs({{0,-.32,.68,.55},{.57,-.53,.94,.92},{1.35,-.65,1,.88},{2.12,-.72,.81,.71},{2.83,-.73,.43,.42},{3.18,-.69,.22,.22}}) do
  local row={}
  for i=0,9 do
   local angle=i*math.pi/5
   row[i]=V(math.sin(angle)*ring[3],ring[2]+math.cos(angle)*ring[4],ring[1])
  end
  if last then
   for i=0,9 do
    local j=(i+1)%10
    local col=hex(if i>=3 and i<=6 then "FFF3DB" elseif i==2 or i==7 then "C3D4DB" else "90AABD")
    G.triangle(m,last[i],row[i],row[j],col)
    G.triangle(m,last[i],row[j],last[j],col:Lerp(hex("647E95"),.08))
   end
  end
  last=row
 end
 for _,side in ipairs({-1,1}) do
  for i=1,3 do
   oval(V(side*(.39+.09*(i%2)),.31-.105*i,.45+i*.45),V(.19,.12,.32),"708BA3")
  end
  for _,rear in ipairs({false,true}) do
   local joint=if rear then V(.12*side,-.69,3) else V(.71*side,-.52,.64)
   local fin=Instance.new("Model"); fin.Parent=m
   local angle=side*(if rear then .52 else .83)
   G.ellipsoid(fin,C(joint)*A(0,angle,0)*C(0,0,.56),V(.63,.28,1.56),hex("68879E"),7,4,.04)
   fin.WorldPivot=C(joint); table.insert(limbs,{fin,joint,side,rear})
  end
 end
 oval(V(0,0,0),V(2.04,1.71,1.82),"D6E1DF",10)
 for _,s in ipairs({-1,1}) do
  oval(V(s*.215,-.19,-.77),V(.63,.48,.42),"FFF3DB")
  oval(V(s*.62,-.12,-.62),V(.32,.15,.12),"EFADA3")
  local eye=Instance.new("Model"); eye.Name="Eye"; eye.Parent=m
  local pos=V(s*.405,.085,-.794)
  G.ellipsoid(eye,C(pos),V(.30,.355,.22),hex("132235"),7,4,.02)
  G.ellipsoid(eye,C(pos+V(-.043,.065,-.098)),V(.096,.105,.05),hex("FFFFFF"),5,3,0)
  eye.WorldPivot=C(pos); table.insert(eyes,{model=eye,pos=pos})
  stem(m,pos-V(.101,0,0),pos+V(.101,.008,0),.04,hex("20323F"))
  for j=-1,1 do
   stem(m,V(s*.32,-.19+j*.052,-.96),V(s*(.96-.08*j*j),-.18+j*.18,-1.03),.016,hex("626777"))
  end
  stem(m,V(0,-.20,-1),V(.09*s,-.25,-.994),.026,hex("413E47"))
  stem(m,V(.09*s,-.25,-.994),V(.17*s,-.2,-.987),.023,hex("413E47"))
 end
 oval(V(0,-.092,-.987),V(.31,.19,.165),"263242")
 stem(m,V(0,-.12,-1),V(0,-.2,-1),.025,hex("413E47"))
 m.WorldPivot=C(); m.Parent=workspace
 return {model=m,eyes=eyes,limbs=limbs}
end
local seals={}
local scanAt=0
Run.Heartbeat:Connect(function(dt)
 local now=workspace:GetServerTimeNow()
 if now>=scanAt then
  scanAt=now+.3
  local char=Players.LocalPlayer.Character
  local root=char and char:FindFirstChild("HumanoidRootPart")
  local near={}
  if root then
   for _,pool in ipairs(game:GetService("CollectionService"):GetTagged("IcePool")) do
    local t=(now+(pool:GetAttribute("SealPhase") or 0))%32
    if t<9 and (root.Position-pool.Position).Magnitude<58 then
     local safe=true
     for _,p in ipairs(Players:GetPlayers()) do
      local hr=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
      if hr and (hr.Position-pool.Position).Magnitude<4.8 then safe=false; break end
     end
     if safe then near[pool]=true end
    end
   end
  end
  for pool in pairs(near) do
   if not seals[pool] then seals[pool]=sealPup() end
  end
  for pool,v in pairs(seals) do v.hide=not near[pool] end
 end
 for pool,v in pairs(seals) do
  local t=(now+(pool:GetAttribute("SealPhase") or 0))%32
  v.rise=math.clamp((v.rise or 0)+dt*(if v.hide then -2.6 else 1.45),0,1)
  if v.rise==0 or not pool.Parent then v.model:Destroy(); seals[pool]=nil; continue end
  local lift=v.rise*v.rise*(3-2*v.rise)
  local exit=pool:GetAttribute("IceExit")
  local at=pool.Position+exit*(1.12+.39*math.sin(t*1.3))+V(0,-2.8+lift*3.59+.083*math.sin(t*3),0)
  local frame=CFrame.lookAlong(at,exit)*A(-.015+.045*math.sin(t*3)-.38*(1-lift),.64*math.sin(t*1.1),.095*math.sin(t*2))
  v.model:PivotTo(frame)
  for _,limb in ipairs(v.limbs) do
   local beat=math.sin(t*4.2+limb[3]*.54)
   limb[1]:PivotTo(frame*C(limb[2])*A(.19*beat,if limb[4] then .26*beat else .32*beat*limb[3],0))
  end
  local blink=t%3.7<.14
  if v.blink~=blink then
   v.blink=blink
   for _,eye in ipairs(v.eyes) do
    for _,p in ipairs(eye.model:GetChildren()) do p.Transparency=if blink then 1 else 0 end
   end
  end
 end
end)
