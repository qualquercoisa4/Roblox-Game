-- Client-side original-style creature art. No replicated decorative parts or physics joints on server.
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local G=require(RS:WaitForChild("FacetedGeometry"))
local folder=workspace:WaitForChild("WildsCreatures")
local localFolder=Instance.new("Folder"); localFolder.Name="LocalCreatureArt"; localFolder.Parent=workspace
local states={}
local function part(parent,name)
 local p=Instance.new("Part"); p.Name=name; p.Size=Vector3.new(.05,.05,.05); p.Transparency=1
 p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; p.Parent=parent; return p
end
local function v(x,y,z) return Vector3.new(x,y,z)*4 end
local function cf(x,y,z,rx,ry,rz) return CFrame.new(v(x,y,z))*CFrame.Angles(math.rad(rx or 0),math.rad(ry or 0),math.rad(rz or 0)) end
local function group(model,name,offset)
 local p=part(model,name); p.CFrame=CFrame.identity
 return {root=p,offset=offset or CFrame.identity}
end
local function attach(group,at,size,col,detail,rx,ry,rz)
 local pose=CFrame.new(at)*CFrame.Angles(math.rad(rx or 0),math.rad(ry or 0),math.rad(rz or 0))
 local triangles=G.ellipsoid(group.root,pose,size,col,detail[1],detail[2])
 for _,t in ipairs(triangles) do
  for i=4,5 do
   local p=t[i]; local w=Instance.new("Weld"); w.Part0=group.root; w.Part1=p; w.C0=p.CFrame; w.Parent=p
   p.Massless=true; p.Anchored=false
  end
 end
end
local function hareAttach(g,at,size,col,detail,rx,ry,rz)
 local pose=CFrame.new(at)*CFrame.Angles(math.rad(rx or 0),math.rad(ry or 0),math.rad(rz or 0))
 local core=Instance.new("Part"); core.Name="SolidVolume"; core.Shape=Enum.PartType.Ball
 core.Size=size*(if g.high then .84 else 1); core.CFrame=pose; core.Color=col; core.Material=Enum.Material.SmoothPlastic
 core.Anchored=true; core.CanCollide=false; core.CanQuery=false; core.CanTouch=false; core.CastShadow=false; core.Parent=g.root
 if g.high then G.ellipsoid(g.root,pose,size,col,detail[1],detail[2]) end
end
local function makeHare(model,variant,high)
 local fur=if variant<.65 then Color3.fromHex("#95704d") else Color3.fromHex("#786657")
 local pale=Color3.fromHex("#dfc9a6"); local dark=fur:Lerp(Color3.new(0,0,0),.22)
 local detail=if high then {8,4} else {6,3}
 local small=if high then {6,3} else {4,2}
 local body=group(model,"Body",CFrame.identity); body.high=high
 hareAttach(body,v(0,.32,.08),v(.40,.50,.68),fur,detail,-12)
 hareAttach(body,v(0,.25,-.12),v(.30,.37,.42),pale,detail)
 hareAttach(body,v(0,.37,.40),v(.20,.21,.22),pale,small)
 local head=group(model,"Head",cf(0,.47,-.22)); head.high=high
 hareAttach(head,v(0,.035,-.065),v(.34,.32,.35),fur,detail,-10)
 hareAttach(head,v(0,-.035,-.22),v(.24,.17,.25),pale,small)
 hareAttach(head,v(0,.003,-.337),v(.085,.066,.058),Color3.fromHex("#423031"),small)
 local ears,legs={},{}
 for _,side in ipairs({-1,1}) do
  hareAttach(head,v(side*.145,.07,-.15),v(.072,.086,.078),Color3.fromHex("#231e1c"),small)
  if high then hareAttach(head,v(side*.176,.095,-.17),v(.024,.026,.026),Color3.fromHex("#fff4da"),{4,2}) end
  local ear=group(model,"Ear",cf(side*.103,.27,.025,-13,0,side*-13)); ear.high=high
  hareAttach(ear,Vector3.zero,v(.115,.46,.14),fur,small)
  hareAttach(ear,v(0,.01,-.053),v(.066,.34,.045),Color3.fromHex("#c79a92"),small)
  if high then hareAttach(ear,v(0,.18,.005),v(.097,.09,.12),dark,small) end
  table.insert(ears,ear)
  local rear=group(model,"RearLeg",cf(side*.15,.27,.22)); rear.high=high
  hareAttach(rear,v(0,-.015,0),v(.21,.31,.33),fur,detail,-22)
  hareAttach(rear,v(0,-.19,-.035),v(.13,.12,.28),dark,small)
  table.insert(legs,rear)
  local front=group(model,"FrontLeg",cf(side*.10,.24,-.22)); front.high=high
  hareAttach(front,v(0,-.09,0),v(.10,.21,.11),fur,small)
  hareAttach(front,v(0,-.19,-.048),v(.11,.10,.19),pale,small)
  table.insert(legs,front)
 end
 local groups={body,head}; for _,g in ipairs(ears) do table.insert(groups,g) end; for _,g in ipairs(legs) do table.insert(groups,g) end
 local parts,offsets,owners,frames={},{},{},{}
 for _,g in ipairs(groups) do
  for _,p in ipairs(g.root:GetChildren()) do if p:IsA("BasePart") then
   table.insert(parts,p); table.insert(offsets,g.root.CFrame:ToObjectSpace(p.CFrame)); table.insert(owners,g.root); table.insert(frames,p.CFrame)
  end end
 end
 return {body=body,head=head,ears=ears,legs=legs,parts=parts,offsets=offsets,owners=owners,frames=frames}
end
local function makePenguin(model,variant,high)
 local back=Color3.fromHex(if variant<.6 then "#263847" else "#314452")
 local belly=Color3.fromHex("#eef3fb"); local beak=Color3.fromHex("#f0ab46")
 local detail=if high then {8,4} else {6,3}; local small=if high then {6,3} else {4,2}
 local body=group(model,"Body")
 attach(body,v(0,.52,0),v(.72,1.02,.62),back,detail)
 attach(body,v(0,.45,-.13),v(.52,.72,.33),belly,detail)
 attach(body,v(0,.08,.05),v(.42,.16,.32),belly,small)
 local head=group(model,"Head",cf(0,.96,-.06))
 attach(head,v(0,.03,0),v(.45,.42,.42),back,detail)
 attach(head,v(0,-.04,-.11),v(.26,.19,.18),belly,small)
 attach(head,v(0,-.03,-.25),v(.13,.10,.18),beak,small,10)
 local wings,feet={},{}
 for _,side in ipairs({-1,1}) do
  attach(head,v(side*.11,.03,-.17),v(.06,.07,.07),Color3.fromHex("#121a22"),small)
  if high then attach(head,v(side*.12,.05,-.19),v(.02,.02,.02),Color3.new(1,1,1),{4,2}) end
  local wing=group(model,"Wing",cf(side*.33,.53,-.02))
  attach(wing,v(0,-.02,0),v(.14,.52,.31),back,small,10,0,side*14); table.insert(wings,wing)
  local foot=group(model,"Foot",cf(side*.13,.04,-.10))
  attach(foot,Vector3.zero,v(.12,.08,.23),beak,small)
  attach(foot,v(0,-.03,.10),v(.18,.04,.18),beak:Lerp(Color3.new(1,1,1),.08),small); table.insert(feet,foot)
 end
 return {body=body,head=head,wings=wings,feet=feet,slide=0,death=0}
end
local function animatePenguin(e,r,base,motion,dt,now)
 local moving=motion=="walk" or motion=="flee" or motion=="slide"
 if moving then e.phase+=dt*(if motion=="flee" then 13 elseif motion=="slide" then 10 else 7) end
 r.slide+=(if motion=="slide" then 1-r.slide else -r.slide)*math.min(1,dt*4)
 r.death=if motion=="death" then math.min(1,r.death+dt*3) else 0
 local angle=-math.pi*.5*r.slide
 local bob=if motion=="slide" then math.sin(e.phase*1.8)*.032 elseif moving then math.abs(math.sin(e.phase))*.18 else 0
 local rot=CFrame.Angles(angle+(1-r.slide)*.04*math.sin(e.phase*2),0,(if moving then math.sin(e.phase)*.09*(1-r.slide) else 0)+r.death*1.45)
 local pose=base*CFrame.new(0,4*(.52+(.35-.52)*r.slide)+bob-r.death*.65,-1.4*r.slide)*rot*CFrame.new(0,-2.08,0)
 r.body.root.CFrame=pose; r.head.root.CFrame=pose*r.head.offset*CFrame.Angles(r.slide*.35,if moving then math.sin(e.phase)*.10*(1-r.slide) else 0,0)
 for j,wing in ipairs(r.wings) do local side=if j==1 then -1 else 1; wing.root.CFrame=pose*wing.offset*CFrame.Angles(0,0,(-.32-.73*r.slide)*side+math.sin(now*3+j)*.035+(if moving then math.sin(e.phase+j*math.pi)*.12*(1-r.slide) else 0)) end
 for j,foot in ipairs(r.feet) do foot.root.CFrame=pose*foot.offset*CFrame.new(0,0,if moving then .24*math.sin(e.phase+j*math.pi)*(1-r.slide) else 0) end
end
local function makeSlime(model,variant,high)
 local color=Color3.fromHex("#75a84b"):Lerp(Color3.fromHex("#98bc5d"),variant*.65)
 -- One opaque low-poly body, no face, no sphere hidden inside.
 local triangles=G.ellipsoid(model,cf(0,.39,0),v(.94,.80,.94),color,if high then 10 else 6,if high then 5 else 3,0)
 return {triangles=triangles,squash=1,cf=nil}
end
local function makeUndergroundSlime(model,kind,ore)
 local abyss=kind=="abyss_slime"; local rig={parts={},squash=1}
 local function piece(name,size,pose,color,material,shape,alpha)
  local p=part(model,name); p.Size=size; p.CFrame=pose; p.Color=color; p.Material=material; p.Shape=shape or Enum.PartType.Block; p.Transparency=alpha or 0
  table.insert(rig.parts,{p=p,pose=pose,size=size}); return p
 end
 if abyss then
  local blue=Color3.fromRGB(76,207,255); local pink=Color3.fromRGB(246,92,218); local rock=Color3.fromRGB(37,43,61)
  piece("StoneBody",Vector3.new(11.2,8.0,11.2),CFrame.new(0,4,0),rock,Enum.Material.Slate,Enum.PartType.Ball)
  for j=1,12 do
   local a=j*math.pi*2/12; local r=4.1+math.sin(j*2)*.5; local col=if j%3==0 then pink else blue
   piece("BasaltArmor",Vector3.new(2.8,2.5,2.2),CFrame.new(math.cos(a)*r,2.4+math.sin(j)*.7,math.sin(a)*r)*CFrame.Angles(.25,a,.38),rock:Lerp(Color3.fromRGB(101,112,139),.22+j*.023),Enum.Material.Slate)
   piece("GlowingFissure",Vector3.new(.14,2.5,.16),CFrame.new(math.cos(a)*r*1.14,2.8,math.sin(a)*r*1.14)*CFrame.Angles(.38,a,.45),col,Enum.Material.Neon)
   local h=2.3+math.abs(math.sin(j*2.2))*2.0
   local pose=CFrame.new(math.cos(a)*r*.79,6.1+h*.25,math.sin(a)*r*.79)*CFrame.Angles(math.sin(a)*.48,a,math.cos(a)*.48)
   piece("CrystalBase",Vector3.new(1.0,h,1.0),pose,col,Enum.Material.Neon)
   piece("CrystalFacet",Vector3.new(.52,h*.82,.52),pose*CFrame.new(.28,0,.24)*CFrame.Angles(0,math.pi/4,0),col:Lerp(Color3.new(1,1,1),.35),Enum.Material.Glass,nil,.18)
   piece("CrystalTip",Vector3.new(.64,.68,.64),pose*CFrame.new(0,h*.5,0)*CFrame.Angles(0,0,math.pi/4),col,Enum.Material.Neon)
  end
  rig.core=piece("PressureCore",Vector3.new(2.2,2.2,2.2),CFrame.new(0,4.15,-5.0),pink,Enum.Material.Neon,Enum.PartType.Ball)
  piece("CoreInner",Vector3.new(1.25,1.25,.6),CFrame.new(0,4.15,-6.02),blue,Enum.Material.Neon,Enum.PartType.Ball)
  for j=1,8 do local a=j*math.pi/4
   piece("CoreCage",Vector3.new(.45,1.1,.62),CFrame.new(math.cos(a)*1.45,4.15+math.sin(a)*1.45,-5.25)*CFrame.Angles(0,0,a+math.pi/2),rock,Enum.Material.Slate)
   piece("CoreVein",Vector3.new(.10,.7,.13),CFrame.new(math.cos(a)*1.65,4.15+math.sin(a)*1.65,-5.65)*CFrame.Angles(0,0,a+math.pi/2),blue,Enum.Material.Neon)
  end
  for _,side in ipairs({-1,1}) do
   local p=piece("CrystalBeacon",Vector3.new(.35,.35,.35),CFrame.new(side*2.2,6.4,-2.8),if side==1 then blue else pink,Enum.Material.Neon,Enum.PartType.Ball,1)
   local light=Instance.new("PointLight"); light.Color=p.Color; light.Range=27; light.Brightness=2.0; light.Shadows=false; light.Parent=p
   local particles=Instance.new("ParticleEmitter"); particles.Color=ColorSequence.new(p.Color,Color3.fromRGB(235,224,255)); particles.LightEmission=1; particles.Rate=16; particles.Lifetime=NumberRange.new(.5,1.0); particles.Speed=NumberRange.new(2,4); particles.SpreadAngle=Vector2.new(50,50); particles.Size=NumberSequence.new(.22,0); particles.Transparency=NumberSequence.new(.1,1); particles.Parent=p
   rig.lights=rig.lights or {}; table.insert(rig.lights,light)
  end
 else
  if ore then
   local color=if ore=="coal" then Color3.fromRGB(35,34,35) elseif ore=="iron_ore" then Color3.fromRGB(173,113,82) else Color3.fromRGB(171,181,181)
   piece("ContainedOre",Vector3.new(.58,.54,.55),CFrame.new(0,.72,0)*CFrame.Angles(.4,.5,.3),color,Enum.Material.Slate)
  end
  piece("CaveGel",Vector3.new(1.9,1.65,1.9),CFrame.new(0,.825,0),Color3.fromRGB(92,119,183),Enum.Material.SmoothPlastic,Enum.PartType.Ball,if ore then .43 else .10)
 end
 return rig
end
local function animateUnderground(e,rig,base,motion,dt,now,age)
 local wanted=if age<.17 then .77 elseif motion=="heavy_crouch" then .52 elseif motion=="heavy_jump" then 1.36 elseif motion=="slam" then .50 elseif motion=="jump" then 1.19 elseif motion=="crouch" then .68 else 1
 if rig.lights then for _,light in ipairs(rig.lights) do light.Brightness=(if motion=="heavy_crouch" or motion=="slam" then 4.5 elseif motion=="crouch" then 3.6 else 2.1)+math.sin(now*(if motion=="heavy_crouch" then 10 else 4))*.45 end end
 rig.squash+=(wanted-rig.squash)*math.min(1,dt*12)
 local scale=Vector3.new(1/math.sqrt(rig.squash),rig.squash,1/math.sqrt(rig.squash))
 if not rig.bulkParts then rig.bulkParts={}; rig.bulkFrames={}; for i,v in ipairs(rig.parts) do rig.bulkParts[i]=v.p end end
 local pulse=1+math.sin(now*4)*.13
 for i,v in ipairs(rig.parts) do
  local size=v.size*scale*(if v.p==rig.core then pulse else 1)
  if v.p.Size~=size then v.p.Size=size end
  rig.bulkFrames[i]=base*CFrame.new(v.pose.Position*scale)*v.pose.Rotation
 end
 workspace:BulkMoveTo(rig.bulkParts,rig.bulkFrames,Enum.BulkMoveMode.FireCFrameChanged)
end
-- Compact, articulated shapes rather than hundreds of individual triangle wedges.
local function shape(g,name,at,size,color,kind,rx,ry,rz)
 local p=Instance.new("Part"); p.Name=name; p.Size=v(size[1],size[2],size[3]); p.Shape=kind or Enum.PartType.Ball
 local pose=cf(at[1],at[2],at[3],rx,ry,rz); p.CFrame=g.root.CFrame*pose
 p.Color=color; p.Material=Enum.Material.SmoothPlastic; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; p.Massless=true; p.Anchored=false; p.Parent=g.root
 local weld=Instance.new("Weld"); weld.Part0=g.root; weld.Part1=p; weld.C0=pose; weld.Parent=p
 return p
end
-- BPG7 boar.gd / NatureArt.part: same original flat-shaded ellipsoid construction
-- as makeHare. Keep the original silhouette, colors, joints and local dimensions.
-- Small features and distant models use fewer facets to bound mobile cost.
local function makeBoar(model,variant,high)
 local fur=Color3.fromHex("#956747"):Lerp(Color3.fromHex("#b18a62"),variant)
 local black=Color3.new(0,0,0)
 local mane=fur:Lerp(black,.35); local nose=Color3.fromHex("#b68d76")
 local ivory=Color3.fromHex("#f3e6c6")
 local detail=if high then {8,4} else {6,3}
 local small=if high then {6,3} else {5,3}
 local tiny={4,2}
 local body=group(model,"Body")
 attach(body,v(0,.62,.11),v(.78,.80,1.19),fur,detail)
 attach(body,v(0,.67,-.30),v(.74,.85,.62),fur:Lerp(black,.08),detail)
 attach(body,v(0,.49,.16),v(.59,.37,.88),fur:Lerp(Color3.new(1,1,1),.16),small)
 for i=0,4 do
  attach(body,v(0,1.01-.035*i,-.28+i*.16),v(.18,.19-.017*i,.23),mane,small,-18)
 end
 local head=group(model,"Head",cf(0,.69,-.46))
 attach(head,v(0,-.045,-.13),v(.58,.52,.66),fur,detail,-13)
 attach(head,v(0,-.14,-.44),v(.34,.25,.37),nose,small,-8)
 attach(head,v(0,-.13,-.59),v(.34,.22,.09),nose:Lerp(black,.16),small)
 local legs,ears={},{}
 for _,side in ipairs({-1,1}) do
  attach(head,v(side*.087,-.12,-.637),v(.052,.052,.023),Color3.fromHex("#493327"),tiny)
  attach(head,v(side*.236,.042,-.20),v(.086,.09,.08),Color3.fromHex("#211e19"),small)
  if high then attach(head,v(side*.263,.067,-.22),v(.025,.025,.025),Color3.fromHex("#fff4dc"),tiny) end
  local ear=group(model,"Ear",cf(side*.19,.23,.025,-17,0,-side*22))
  attach(ear,Vector3.zero,v(.15,.28,.15),fur:Lerp(black,.15),small)
  attach(ear,v(0,.012,-.062),v(.09,.17,.035),nose,tiny)
  table.insert(ears,ear)
  attach(head,v(side*.18,-.225,-.35),v(.10,.14,.24),Color3.fromHex("#eee0ba"),small,32,side*-12,side*12)
  attach(head,v(side*.20,-.15,-.43),v(.085,.19,.09),ivory,small,-16,0,side*-14)
  for _,z in ipairs({-.34,.43}) do
   local leg=group(model,"Leg",cf(side*.245,.46,z))
   attach(leg,v(0,-.12,0),v(.20,.35,.23),fur:Lerp(black,.07),small)
   attach(leg,v(0,-.32,-.02),v(.13,.24,.14),mane,small)
   attach(leg,v(0,-.42,-.055),v(.17,.12,.21),Color3.fromHex("#48372e"),small)
   table.insert(legs,leg)
  end
 end
 local tail=group(model,"Tail",cf(0,.73,.67))
 attach(tail,v(0,.10,.11),v(.09,.27,.10),fur,small,45)
 attach(tail,v(0,.18,.22),v(.12,.13,.13),mane,tiny)
 local dust={}
 for i=1,5 do
  local p=part(model,"Dust"); p.Size=v(.085,.085,.085); p.Color=Color3.fromHex("#d7b17a")
  -- Dust is a transient small particle, not a body volume.
  table.insert(dust,p)
 end
 return {body=body,head=head,legs=legs,ears=ears,tail=tail,dust=dust,rest=0,nose=0,swings={0,0,0,0}}
end
-- Do not show plain R6 blocks while skeletal meshes are downloading or inaccessible.
local skeletonTemplate
task.spawn(function()
 local assets=RS:WaitForChild("WildsAssetModels",20)
 local template=assets and assets:WaitForChild("skeleton",20)
 if not template or not template:GetAttribute("OfficialMeshes") then return end
 local content,seen={},{}
 for _,part in ipairs(template:GetChildren()) do
  local mesh=part:FindFirstChildWhichIsA("SpecialMesh")
  if not mesh or mesh.MeshId=="" or mesh.TextureId=="" then return end
  for _,id in ipairs({mesh.MeshId,mesh.TextureId}) do if not seen[id] then seen[id]=true; table.insert(content,id) end end
 end
 if #template:GetChildren()~=6 or #content~=8 then return end
 local failed=false; local count=0
 local ok=pcall(function()
  game:GetService("ContentProvider"):PreloadAsync(content,function(_,status)
   count+=1
   if status~=Enum.AssetFetchStatus.Success then failed=true end
  end)
 end)
 if ok and not failed and count>=#content then skeletonTemplate=template else warn("Skeleton meshes unavailable; using skeletal fallback") end
end)
local function makeSkeleton(model,frozen)
 local bone=if frozen then Color3.fromHex("#f1f7f9") else Color3.fromHex("#dcd3bd"); local dark=Color3.fromHex("#807765")
 local template=skeletonTemplate
 local groups={}
 local function limb(name,offset,center,scale)
  local g=group(model,name,offset); groups[name]=g
  local source=template and template:FindFirstChild(name)
  if source then
   local p=source:Clone(); if frozen then p.Color=bone; if p:IsA("MeshPart") then p.TextureID="" end; for _,child in ipairs(p:GetChildren()) do if child:IsA("SurfaceAppearance") or child:IsA("Decal") or child:IsA("Texture") then child:Destroy() elseif child:IsA("SpecialMesh") then child.TextureId=""; child.VertexColor=Vector3.one end end end; p.Size*=scale; p.CFrame=g.root.CFrame*center; p.Anchored=false; p.Massless=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.Parent=g.root
   for _,mesh in ipairs(p:GetChildren()) do if mesh:IsA("SpecialMesh") then mesh.Scale*=scale; mesh.Offset*=scale end end
   local w=Instance.new("Weld"); w.Part0=g.root; w.Part1=p; w.C0=center; w.Parent=p
  end
  return g
 end
 local scale=1.20
 local torso=limb("Torso",if template then cf(0,.60,0) else cf(0,.91,0),CFrame.new(0,1.2,0),scale)
 local head=limb("Head",if template then cf(0,1.20,0) else cf(0,1.38,0),CFrame.new(0,.6,0),scale)
 local ra=limb("Right Arm",if template then cf(.45,1.20,0) else cf(.31,1.32,0),CFrame.new(0,-1.2,0),scale)
 local la=limb("Left Arm",if template then cf(-.45,1.20,0) else cf(-.31,1.32,0),CFrame.new(0,-1.2,0),scale)
 local rl=limb("Right Leg",if template then cf(.15,.60,0) else cf(.15,.85,0),CFrame.new(0,-1.2,0),scale)
 local ll=limb("Left Leg",if template then cf(-.15,.60,0) else cf(-.15,.85,0),CFrame.new(0,-1.2,0),scale)
 if not template then
  shape(torso,"Spine",{0,.13,0},{.13,.60,.15},bone,Enum.PartType.Block)
  for i=1,4 do shape(torso,"Rib",{0,.05+i*.09,-.015},{.46-i*.025,.07,.28},bone,Enum.PartType.Block) end
  shape(torso,"Pelvis",{0,-.07,0},{.40,.18,.24},bone)
  shape(head,"Skull",{0,.10,0},{.42,.39,.36},bone)
  shape(head,"Jaw",{0,-.065,-.04},{.30,.12,.28},bone,Enum.PartType.Block)
  for _,side in ipairs({-1,1}) do shape(head,"EyeSocket",{side*.10,.13,-.167},{.12,.10,.045},dark) end
  for _,g in ipairs({ra,la,rl,ll}) do
   local length=if g==ra or g==la then .63 else .80
   shape(g,"Bone",{0,-length*.46,0},{.115,length,.115},bone)
   shape(g,"Joint",{0,-length*.5,0},{.16,.16,.16},bone)
   shape(g,"End",{0,-length+.055,-.035},{.17,.12,.23},bone)
  end
 end
 -- Blade local +Y must point toward character forward (-Z), not behind (+Z).
 local sword=group(model,"Sword",cf(0,if template then -.55 else -.66,0,-90))
 shape(sword,"Grip",{0,.06,0},{.09,.23,.09},Color3.fromHex("#57402b"),Enum.PartType.Block)
 shape(sword,"Guard",{0,.20,0},{.29,.07,.10},Color3.fromHex("#b59762"),Enum.PartType.Block)
 shape(sword,"Blade",{0,.59,0},{.14,.73,.055},Color3.fromHex("#9fa9a6"),Enum.PartType.Block)
 shape(sword,"Tip",{0,.97,0},{.10,.14,.05},Color3.fromHex("#c7ceca"),Enum.PartType.Block,0,0,45)
 if frozen then
  sword.root:Destroy(); sword=nil
  for _,side in ipairs({-1,1}) do
   local eye=shape(head,"GlowingPupil",{side*.10,if template then .19 else .13,if template then -.23 else -.195},{.07,.07,.045},Color3.fromRGB(49,193,255),Enum.PartType.Block)
   eye.Material=Enum.Material.Neon
  end
  for i=-1,1 do local ice=shape(head,"IceCrown",{i*.14,.36+math.abs(i)*.02,.015},{.14,.28+(.09*(1-math.abs(i))),.15},Color3.fromRGB(150,218,244),Enum.PartType.Block,0,i*22,i*18); ice.Material=Enum.Material.Ice end
 end
 local snow
 if frozen then snow=shape(ra,"HeldSnowball",{0,-.71,-.04},{.23,.23,.23},Color3.fromRGB(222,242,255)); snow.Transparency=1 end
 return {torso=torso,head=head,ra=ra,la=la,rl=rl,ll=ll,sword=sword,snow=snow,official=template~=nil}
end
local function animateBoar(e,rig,base,motion,dt)
 local moving=motion=="walk" or motion=="charge" or motion=="flee"
 local running=motion=="charge" or motion=="flee"
 local digging=motion=="dig" or motion=="windup"
 e.phase+=dt*(if running then 18 elseif moving then 9 else 4)
 local ph=e.phase; local k=math.min(1,dt*10)
 rig.rest+=( (if motion=="lie" then 1 else 0)-rig.rest)*math.min(1,dt*3)
 local bob=if moving then math.abs(math.sin(ph))*(if running then .34 else .14) else math.sin(ph*.5)*.035
 local nose=if digging then -.65+math.sin(ph*1.5)*.15 elseif motion=="sniff" then -.24+math.sin(ph*2)*.08 elseif motion=="lie" then .12 elseif moving then math.sin(ph)*.07 else 0
 rig.nose+=(nose-rig.nose)*k
 local death=if motion=="death" then math.min(1,(e.death or 0)+dt*3) else 0; e.death=death
 local cf0=base*CFrame.new(0,-1.24*rig.rest+bob-death*.6,0)*CFrame.Angles(if running then .10 else 0,0,.12*rig.rest+death*1.45)
 rig.body.root.CFrame=cf0
 local h=cf0*rig.head.offset*CFrame.Angles(rig.nose,if motion=="sniff" then math.sin(ph*.8)*.12 else 0,0)
 rig.head.root.CFrame=h
 for i,leg in ipairs(rig.legs) do
  local swing=if moving then math.sin(ph+(if i==2 or i==3 then math.pi else 0))*(if running then .75 else .4) else 0
  if digging and i==1 then swing=math.sin(ph*2.3)*.75 end
  rig.swings[i]+=(swing+rig.rest*(if i%2==1 then 1.15 else -1.15)-rig.swings[i])*k
  leg.root.CFrame=cf0*leg.offset*CFrame.Angles(rig.swings[i],0,0)
 end
 for i,ear in ipairs(rig.ears) do ear.root.CFrame=h*ear.offset*CFrame.Angles(math.sin(ph*.7+i)*.09+(if running then .24 else 0),0,0) end
 rig.tail.root.CFrame=cf0*rig.tail.offset*CFrame.Angles(0,math.sin(ph)*(if moving then .4 else .15),0)
 for i,p in ipairs(rig.dust) do
  local active=digging or motion=="charge"; p.Transparency=if active then .22 else 1
  if active then local t=(ph*.45+i/5)%1; p.CFrame=base*cf(math.sin(i*2.4)*t*.45,.04+math.sin(t*math.pi)*.24,if digging then -.85+t*.75 else .65+t*.7) end
 end
end
local function animateSkeleton(e,r,base,motion,dt,now)
 local walking=motion=="walk" or motion=="gather" or motion=="throw"; e.phase+=dt*(if walking then 8.8 else 2.2)
 local phase=e.phase; local swing=if walking then math.sin(phase)*.58 else 0
 local t=if motion=="swing" then math.clamp((now-(e.model:GetAttribute("AttackAt") or now))/(e.model:GetAttribute("AttackDuration") or .78),0,1) else 0
 local strike=if motion=="swing" then (if t<.52 then -1.7*math.sin(t/.52*math.pi*.5) else -1.7+3.0*math.sin((t-.52)/.48*math.pi*.5)) else -.32
 local death=if motion=="death" then math.min(1,(e.death or 0)+dt*3) else 0; e.death=death
 local cf0=base*CFrame.new(0,if walking then math.abs(math.sin(phase))*.12-death*2 else -death*2,0)*CFrame.Angles(.10+death*1.35,0,math.sin(phase)*.025)
 r.torso.root.CFrame=cf0*r.torso.offset*CFrame.Angles(0,if motion=="swing" then math.sin(t*math.pi)*.35 else 0,0)
 r.head.root.CFrame=cf0*r.head.offset*CFrame.Angles(-.10,math.sin(phase*.3)*.09,0)
 r.ra.root.CFrame=cf0*r.ra.offset*CFrame.Angles(strike+(if walking then swing*.35 else 0),0,.13)
 r.la.root.CFrame=cf0*r.la.offset*CFrame.Angles(-.45-swing*.6,0,-.18)
 r.rl.root.CFrame=cf0*r.rl.offset*CFrame.Angles(-swing,0,0)
 r.ll.root.CFrame=cf0*r.ll.offset*CFrame.Angles(swing,0,0)
 if r.sword then r.sword.root.CFrame=r.ra.root.CFrame*r.sword.offset end
 if r.snow then
  local age=now-(e.model:GetAttribute("AttackAt") or now)
  local gather=motion=="gather"; local throwing=motion=="throw"
  r.snow.Transparency=if gather or (throwing and age<.32) then 0 else 1
  if gather then
   r.torso.root.CFrame=cf0*r.torso.offset*CFrame.Angles(.65,0,0)
   r.ra.root.CFrame=cf0*r.ra.offset*CFrame.Angles(.7+math.sin(phase)*.25,0,.18)
   r.la.root.CFrame=cf0*r.la.offset*CFrame.Angles(.45,0,-.18)
  elseif throwing then
   local a=math.clamp(age/.7,0,1)
   r.ra.root.CFrame=cf0*r.ra.offset*CFrame.Angles(if a<.45 then -2.6*a/.45 else -2.6+3.0*(a-.45)/.55,0,.18)
  end
 end
end
-- Faceted jaw shells pivot independently; the stem is a flexible client rig.
local function makeCarnivore(model,high)
 local rig={head=group(model,"Head"),upper=group(model,"UpperJaw"),lower=group(model,"LowerJaw"),stem={},open=0}
 local green=Color3.fromRGB(57,121,49); local light=Color3.fromRGB(128,168,54); local red=Color3.fromRGB(145,47,77)
 local detail=if high then {7,4} else {5,3}
 local function facet(g,at,size,col,rx,ry,rz) attach(g,at,size,col,detail,rx,ry,rz) end
 facet(rig.head,Vector3.new(0,0,1.15),Vector3.new(4.5,4.25,3.7),green)
 -- Five pointed sepals give a readable silhouette with few facets.
 for i=1,5 do
  local theta=i*math.pi*2/5
  local at=Vector3.new(math.cos(theta)*1.55,math.sin(theta)*1.55,1.5)
  local p=Instance.new("WedgePart"); p.Name="Sepal"; p.Size=Vector3.new(1.5,1.0,3.1); p.Color=light; p.Material=Enum.Material.SmoothPlastic
  p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; p.Massless=true; p.Anchored=false
  local pose=CFrame.new(at)*CFrame.Angles(0,0,theta); p.CFrame=pose; p.Parent=rig.head.root
  local w=Instance.new("Weld"); w.Part0=rig.head.root; w.Part1=p; w.C0=pose; w.Parent=p
 end
 for _,jaw in ipairs({rig.upper,rig.lower}) do
  local sign=if jaw==rig.upper then 1 else -1
  facet(jaw,Vector3.new(0,sign*.65,-1.40),Vector3.new(5.0,2.0,4.65),green)
  facet(jaw,Vector3.new(0,sign*.13,-1.55),Vector3.new(4.30,.45,3.8),red)
  for i=1,5 do
   local angle=(i-3)*.52
   local x=math.sin(angle)*2.15; local z=-1.45-math.cos(angle)*1.85
   local tooth=Instance.new("WedgePart"); tooth.Name="Tooth"; tooth.Size=Vector3.new(.30,.79,.44); tooth.Color=Color3.fromRGB(246,233,170); tooth.Material=Enum.Material.SmoothPlastic
   tooth.CanCollide=false; tooth.CanTouch=false; tooth.CanQuery=false; tooth.CastShadow=false; tooth.Massless=true; tooth.Anchored=false
   local pose=CFrame.new(x,-sign*.30,z)*CFrame.Angles(if sign>0 then math.pi else 0,angle,0)
   tooth.CFrame=pose; tooth.Parent=jaw.root; local weld=Instance.new("Weld"); weld.Part0=jaw.root; weld.Part1=tooth; weld.C0=pose; weld.Parent=tooth
  end
 end
 for i=1,(if high then 8 else 5) do
  local p=Instance.new("Part"); p.Name="StemJoint"; p.Shape=Enum.PartType.Cylinder; p.Material=Enum.Material.SmoothPlastic; p.Color=if i%2==0 then green else Color3.fromRGB(39,99,47)
  p.Anchored=true; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.CastShadow=false; p.Parent=model
  local leaf=Instance.new("WedgePart"); leaf.Name="StemLeaf"; leaf.Color=light; leaf.Material=Enum.Material.SmoothPlastic; leaf.Size=Vector3.new(1.3,.42,2.7); leaf.Anchored=true; leaf.CanCollide=false; leaf.CanTouch=false; leaf.CanQuery=false; leaf.CastShadow=false; leaf.Parent=model
  rig.stem[i]={p=p,leaf=leaf}
 end
 return rig
end
local function animateCarnivore(e,rig,motion,dt,now)
 local pos=e.pose.Position; local dir=e.pose.LookVector
 local anchor=e.model:GetAttribute("PlantAnchor") or pos+Vector3.new(0,8,0)
 local dead=motion=="death"
 local wanted=if motion=="windup" then 1.03 elseif motion=="lunge" then .88 elseif motion=="bite" then .02 elseif motion=="retract" then .18 else .10+math.sin(now*2)*.035
 rig.open+=(wanted-rig.open)*math.min(1,dt*(if motion=="bite" then 24 else 10))
 local tilt=if dead then .95 else -.15
 local head=CFrame.lookAt(pos,pos+dir)*CFrame.Angles(tilt,0,if dead then .65 else 0)
 rig.head.root.CFrame=head
 rig.upper.root.CFrame=head*CFrame.new(0,.16,.85)*CFrame.Angles(rig.open,0,0)
 rig.lower.root.CFrame=head*CFrame.new(0,-.16,.85)*CFrame.Angles(-rig.open,0,0)
 if dead then anchor=pos+Vector3.new(0,4.3,0)-dir*2 end
 local endPoint=head:PointToWorldSpace(Vector3.new(0,1.1,1.8))
 local last=anchor
 local n=#rig.stem
 for i,g in ipairs(rig.stem) do
  local t=i/n
  local bend=math.sin(t*math.pi)*(if dead then .6 else 2.4)
  local nextPoint=anchor:Lerp(endPoint,t)+Vector3.new(math.sin(now*1.4+t*4)*bend,0,math.cos(now*1.4+t*4)*bend)
  local d=nextPoint-last; local axis=if d.Magnitude>.001 then d.Unit else Vector3.yAxis
  local up=if math.abs(axis.Y)>.94 then Vector3.zAxis else Vector3.yAxis
  local radius=.58-.26*t
  g.p.Size=Vector3.new(math.max(.05,d.Magnitude+.16),radius*2,radius*2)
  g.p.CFrame=CFrame.fromMatrix((last+nextPoint)*.5,axis,(up-axis*up:Dot(axis)).Unit)
  g.leaf.CFrame=CFrame.new(nextPoint)*CFrame.Angles(.45,now*.22+i*2.4,.35)*CFrame.new(0,0,-1.1)
  last=nextPoint
 end
end
local function destroy(state)
 if state.art then state.art:Destroy(); state.art=nil end
 state.rig=nil; state.flash=nil; state.fill=nil; state.label=nil
 if state.bar then state.bar:Destroy(); state.bar=nil end
end
local function build(state,high)
 destroy(state)
 local m=Instance.new("Model"); m.Name=state.kind.."Art"; m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
 state.art=m
 state.detail=high; state.step=1
 state.rig=if state.kind=="carnivore" then makeCarnivore(m,high) elseif state.kind=="cave_slime" or state.kind=="abyss_slime" then makeUndergroundSlime(m,state.kind,state.model:GetAttribute("ContainedOre")) elseif state.kind=="slime" then makeSlime(m,state.variant,high) elseif state.kind=="boar" then makeBoar(m,state.variant,high) elseif state.kind=="skeleton" or state.kind=="frozen_skeleton" then makeSkeleton(m,state.kind=="frozen_skeleton") elseif state.kind=="penguin" then makePenguin(m,state.variant,high) else makeHare(m,state.variant,high)
 local flash=Instance.new("Highlight"); flash.Name="HitFlash"; flash.Adornee=m; flash.DepthMode=Enum.HighlightDepthMode.Occluded; flash.FillColor=Color3.fromHex("#ffba93"); flash.FillTransparency=.27; flash.OutlineTransparency=1; flash.Enabled=false; flash.Parent=m; state.flash=flash
 m.Parent=localFolder
 local bar=Instance.new("BillboardGui"); bar.Name="CreatureHealth"; bar.Adornee=state.root; bar.Size=UDim2.fromOffset(68,15); bar.StudsOffsetWorldSpace=Vector3.new(0,if state.kind=="hare" then 3.1 elseif state.kind=="skeleton" or state.kind=="frozen_skeleton" then 4.3 elseif state.kind=="boar" then 3.2 elseif state.kind=="abyss_slime" then 7.8 else 2.2,0); bar.MaxDistance=55; bar.AlwaysOnTop=false; bar.Enabled=false; bar.Parent=m
 local bg=Instance.new("Frame"); bg.Size=UDim2.fromScale(1,.42); bg.BackgroundColor3=Color3.fromRGB(39,29,25); bg.BorderSizePixel=0; bg.Parent=bar
 local fill=Instance.new("Frame"); fill.BackgroundColor3=Color3.fromRGB(184,70,55); fill.BorderSizePixel=0; fill.Size=UDim2.fromScale(1,1); fill.Parent=bg
 local label=Instance.new("TextLabel"); label.Size=UDim2.fromScale(1,.58); label.Position=UDim2.fromScale(0,.42); label.BackgroundTransparency=1; label.TextColor3=Color3.fromRGB(250,240,220); label.TextStrokeTransparency=.3; label.Font=Enum.Font.GothamBold; label.TextSize=10; label.Parent=bar
 state.bar=bar; state.fill=fill; state.label=label
end
local function add(m)
 if not m:IsA("Model") or states[m] then return end
 local root=m:FindFirstChild("CreatureRoot")
 local kind=m:GetAttribute("CreatureKind")
 if root and (kind=="carnivore" or kind=="cave_slime" or kind=="abyss_slime" or kind=="slime" or kind=="hare" or kind=="boar" or kind=="skeleton" or kind=="frozen_skeleton" or kind=="penguin") then states[m]={model=m,root=root,kind=kind,variant=m:GetAttribute("FurVariant") or .4,pose=root.CFrame,phase=0,hop=0,pitch=0} end
end
for _,m in ipairs(folder:GetChildren()) do add(m) end
folder.ChildAdded:Connect(function(m) task.defer(add,m) end)
folder.DescendantAdded:Connect(function(p) if p.Name=="CreatureRoot" and p.Parent then add(p.Parent) end end)
folder.ChildRemoved:Connect(function(m) local e=states[m]; if e then destroy(e); states[m]=nil end end)
local lastLOD=0
local lastScan=0
Run.RenderStepped:Connect(function(dt)
 local camera=workspace.CurrentCamera; if not camera then return end
 local now=workspace:GetServerTimeNow()
 -- Only nearest visible creatures get full original tessellation. Remote creatures keep simplified facets.
 if os.clock()-lastLOD>.3 then
  lastLOD=os.clock()
  if lastLOD-lastScan>1 then lastScan=lastLOD; for _,m in ipairs(folder:GetChildren()) do add(m) end end
  local ranked={}
  for _,e in pairs(states) do if e.root.Parent then table.insert(ranked,{e=e,d=(e.root.Position-camera.CFrame.Position).Magnitude}) end end
  table.sort(ranked,function(a,b) return a.d<b.d end)
  local made,hareRank=0,0
  for i,r in ipairs(ranked) do
   local high=i<=4 and r.d<55
   local changeLOD
   if r.e.kind=="hare" then
    hareRank+=1
    -- Preserve the approved detailed silhouette much farther away.
    -- Independent hare budget avoids nearby skeletons/slimes stealing all detailed slots.
    -- Hysteresis: upgrade below 90, downgrade beyond 105; cap only exceptionally dense groups.
    local withinBudget=hareRank<=6 or (r.e.detail==true and hareRank<=7)
    high=withinBudget and r.d<(if r.e.detail==true then 105 else 90)
    changeLOD=r.e.detail~=high
   else
    changeLOD=r.e.detail~=high and (r.d<45 or r.d>65 or i>6)
   end
   local upgrade=(r.e.kind=="skeleton" or r.e.kind=="frozen_skeleton") and r.e.rig and not r.e.rig.official and skeletonTemplate~=nil
   if r.d>145 then if r.e.art then destroy(r.e) end
   elseif made<2 and (not r.e.art or upgrade or changeLOD) then build(r.e,high); made+=1 end
  end
 end
 for m,e in pairs(states) do
  if not e.root.Parent then destroy(e); states[m]=nil; continue end
  if not e.art then continue end
  local target=e.root.CFrame
  local far=(target.Position-camera.CFrame.Position).Magnitude>70
  e.step=(e.step or 0)+dt
  if far and e.step<.065 then continue end
  local dt=e.step; e.step=0
  if (target.Position-e.pose.Position).Magnitude>20 then e.pose=target else e.pose=e.pose:Lerp(target,1-math.exp(-dt*18)) end
  local base=e.pose*CFrame.new(0,-e.root.Size.Y*.5,0)
  local motion=m:GetAttribute("Motion") or "idle"
  if motion=="emerge" then local t=math.clamp((now-(m:GetAttribute("EmergeAt") or now))/1.15,0,1); base*=CFrame.new(0,-6*(1-t)^2,0) end
  local hit=m:GetAttribute("HitAt"); local age=if type(hit)=="number" then now-hit else 100
  e.flash.Enabled=age>=0 and age<.19
  local hp,max=m:GetAttribute("Health"),m:GetAttribute("MaxHealth")
  e.bar.Enabled=type(hp)=="number" and type(max)=="number" and hp<max and hp>0 and age<6
  if e.bar.Enabled then e.fill.Size=UDim2.fromScale(math.clamp(hp/max,0,1),1); e.label.Text=string.format("%g / %g",math.floor(hp*10+.5)/10,max) end
  local rig=e.rig
  if e.kind=="carnivore" then animateCarnivore(e,rig,motion,dt,now)
  elseif e.kind=="cave_slime" or e.kind=="abyss_slime" then animateUnderground(e,rig,base,motion,dt,now,age)
  elseif e.kind=="slime" then
   local wanted=if age>=0 and age<.16 then .72 elseif motion=="crouch" then .76 elseif motion=="jump" then 1.13 elseif motion=="hurt" then .90 else 1
   rig.squash+=(wanted-rig.squash)*math.min(1,dt*12)
   local scale=Vector3.new(1/math.sqrt(rig.squash),rig.squash,1/math.sqrt(rig.squash))
   -- Each original triangle is transformed relative to the ground, never the hitbox.
   -- Recompute wedge geometry only when the shape actually changes. Rigid transforms use BulkMoveTo.
   local changed=not rig.cachedScale or math.abs(rig.cachedScale-rig.squash)>.018
   if changed then
    rig.parts=rig.parts or {}; rig.poses=rig.poses or {}; rig.frames=rig.frames or {}; table.clear(rig.parts); table.clear(rig.poses)
    for _,t in ipairs(rig.triangles) do
     G.placeTriangle(t[1]*scale,t[2]*scale,t[3]*scale,t[4],t[5])
     for i=4,5 do table.insert(rig.parts,t[i]); table.insert(rig.poses,t[i].CFrame) end
    end
    rig.cachedScale=rig.squash
   end
   if changed or not rig.lastBase or (base.Position-rig.lastBase.Position).Magnitude>.01 or base.LookVector:Dot(rig.lastBase.LookVector)<.9998 then
    for i,pose in ipairs(rig.poses) do rig.frames[i]=base*pose end
    workspace:BulkMoveTo(rig.parts,rig.frames,Enum.BulkMoveMode.FireCFrameChanged); rig.lastBase=base
   end
  elseif e.kind=="boar" then animateBoar(e,rig,base,motion,dt)
  elseif e.kind=="skeleton" or e.kind=="frozen_skeleton" then animateSkeleton(e,rig,base,motion,dt,now)
  elseif e.kind=="penguin" then animatePenguin(e,rig,base,motion,dt,now)
  else
   local moving=motion=="walk" or motion=="flee"
   if moving then e.phase+=dt*(if motion=="flee" then 12.5 else 8) end
   local hop=if moving then math.max(0,math.sin(e.phase))*(if motion=="flee" then .22 else .12)*4 else 0
   e.hop+=(hop-e.hop)*math.min(1,dt*14)
   local pitch=if moving then math.sin(e.phase)*.12 else 0
   e.pitch+=(pitch-e.pitch)*math.min(1,dt*12)
   local rigCF=base*CFrame.new(0,e.hop,0)*CFrame.Angles(e.pitch,0,0)
   rig.body.root.CFrame=rigCF
   local headCF=rigCF*rig.head.offset*CFrame.Angles(if moving then math.sin(e.phase)*.10 else 0,0,0)
   rig.head.root.CFrame=headCF
   for i,ear in ipairs(rig.ears) do
    local angle=if moving then -.32+math.sin(e.phase+i)*.16 else -.13+math.sin(now*3+i)*.065
    ear.root.CFrame=headCF*ear.offset*CFrame.Angles(angle,0,0)
   end
   for i,leg in ipairs(rig.legs) do leg.root.CFrame=rigCF*leg.offset*CFrame.Angles(if moving then math.sin(e.phase+(if i%2==0 then math.pi else 0))*.62 else 0,0,0) end
   for i,offset in ipairs(rig.offsets) do rig.frames[i]=rig.owners[i].CFrame*offset end
   workspace:BulkMoveTo(rig.parts,rig.frames,Enum.BulkMoveMode.FireCFrameChanged)
  end
 end
end)
