-- Stream small local habitats around the viewer. No terrain edits or server physics.
local RS=game.ReplicatedStorage
local Run=game:GetService("RunService")
local Players=game:GetService("Players")
local Lighting=game:GetService("Lighting")
local Water=require(RS:WaitForChild("WaterSurface"))
local G=require(RS:WaitForChild("FacetedGeometry"))
local V,C,A,hex=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromHex
local mobile=game:GetService("UserInputService").TouchEnabled
local budget=if mobile then 12 else 22
local patches={}
local palettes={
 forest={"226F50","9CCE62","92CFC2"},jungle={"13685B","70DD65","75CCA6"},
 desert={"617D37","D4D874","9EDCD0"},snow={"246E85","B4E2CF","83C9FE"},
 beach={"126765","79CE8F","75C5E6"},cave={"15435D","4FCEC9","619ED8"},
 grotto={"145964","67F6A9","64D4CE"},
}
local function meadow(zone,bed,depth,rng)
 local colors=palettes[zone] or palettes.forest
 local base,tip=hex(colors[1]),hex(colors[2])
 local model=Instance.new("Model")
 model.Name="RiverGrass"
 local cave=zone=="grotto" or zone=="cave"
 local reeds=depth<1.6 and not cave and zone~="beach"
 local blades=if mobile then 4 else 6
 for i=1,blades do
  local angle=i*2.4
  local cf=A(0,angle,0)*C(0,-.09,rng:NextNumber(.05,.45))
  local function point(x,y,z) return cf:PointToWorldSpace(V(x,y,z)) end
  local height=math.min(if reeds then 2.45 else depth*.93,3.9)*rng:NextNumber(.62,1)
  local width=if reeds then .078 else rng:NextNumber(.12,.23)
  local a,b=point(-width,0,0),point(width,0,0)
  local l,r=point(-width*.75,height*.6,.16),point(width*.75,height*.6,.16)
  local endPoint=point(.06,height,.35+.09*height)
  local green=base:Lerp(tip,rng:NextNumber(.06,.44))
  G.triangle(model,a,b,l,green)
  G.triangle(model,b,r,l,green:Lerp(tip,.22))
  local leaf=G.triangle(model,l,r,endPoint,tip:Lerp(green,.32))
  if cave and leaf and i%2==0 then
   leaf[4].Material=Enum.Material.Neon; leaf[5].Material=Enum.Material.Neon
  end
 end
 model.WorldPivot=C()
 model:PivotTo(C(bed))
 return model
end
local function lily(rng,at)
 local model=Instance.new("Model")
 model.Name="WaterLily"
 local radius=rng:NextNumber(.63,1.02)
 local center=V(0,.08,0)
 for j=1,9 do
  local a=j*math.pi/5
  local b=a+math.pi/5
  G.triangle(model,center,V(math.sin(a),0,math.cos(a))*radius,V(math.sin(b),0,math.cos(b))*radius,
   if j%2==1 then hex("508B51") else hex("63A563"))
 end
 for j=1,7 do
  local cf=A(0,j*math.pi*2/7,0)
  G.triangle(model,center,cf*V(-.13,.31,.22),cf*V(.14,.33,.24),if j%2==0 then hex("FFB0BF") else hex("FFE1D7"))
 end
 G.ellipsoid(model,C(0,.23,0),V(.24,.2,.24),hex("FFD566"),4,2)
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
 for _,p in ipairs(patches) do if (p.at-top).Magnitude<4 then return end end
 local flower=(zone=="forest" or zone=="jungle" or zone=="desert") and depth>1.25 and rng:NextNumber()<.27
 local at=if flower then top+V(0,.045,0) else top-V(0,depth,0)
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
   p.model:PivotTo(if p.flower then C(p.at+V(0,.024*wave,0))*A(0,p.phase,.025*wave)
    else C(p.at)*A(.055*wave,p.phase,.096*math.sin(now*1.82+p.phase)))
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
