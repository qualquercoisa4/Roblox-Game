-- Client-side original-style creature art. No replicated decorative parts or physics joints on server.
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local G=require(RS:WaitForChild("FacetedGeometry"))
local Shards=require(RS:WaitForChild("LocalShards"))
local folder=workspace:WaitForChild("WildsCreatures")
local localFolder=Instance.new("Folder"); localFolder.Name="LocalCreatureArt"; localFolder.Parent=workspace
local states={}
local function part(parent,name)
 local p=Instance.new("Part"); p.Name=name; p.Size=Vector3.new(.05,.05,.05); p.Transparency=1
 p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; p.Parent=parent; return p
end
-- All pose state is client-side. Keep it across changes in tessellation.
local function ease(value,target,rate,dt)
 return value+(target-value)*(1-math.exp(-rate*dt))
end
local function smooth(x)
 x=math.clamp(x,0,1)
 return x*x*(3-2*x)
end
local function gait(e,moving,dt,rate)
 e.stride=ease(e.stride,if moving then 1 else 0,14,dt)
 e.phase=(e.phase+dt*rate*e.stride)%(2*math.pi)
 return e.phase,e.stride
end
-- Reserve the shared facet budget for brief impacts. Dust uses one
-- reusable emitter, destroyed with its local model.
local function sprayStyle(color,highlight,size)
 return {colors={Color3.fromHex(color),Color3.fromHex(highlight)},
  size=Vector3.new(.11,.19,.29)*size,speed=6,gravity=31,life=.32}
end
local snowStyle=sprayStyle("#c0e6ff","#f5fcff",.82)
local styles={
 penguin=snowStyle, frozen_skeleton=snowStyle, slime=sprayStyle("#90c45b","#cfed8b",1),
 cave_slime=sprayStyle("#7f93c6","#a8bcfd",.75), abyss_slime=sprayStyle("#6ce1ff","#e779ff",1.6),
 carnivore=sprayStyle("#88b743","#c1d658",1.25),
}
local burstBudget=0
local function spray(e,pose,count)
 if not e.near or burstBudget<=0 then return end
 burstBudget-=1
 if styles[e.kind] then
  Shards.emit(pose.Position,styles[e.kind],count,Vector3.yAxis*1.2)
  return
 end
 local rig=e.rig
 if not rig.spray then
  local holder=part(e.art,"Contact")
  local fx=Instance.new("ParticleEmitter")
  fx.Enabled=false; fx.Rate=0
  fx.Texture="rbxasset://textures/particles/smoke_main.dds"
  fx.Lifetime=NumberRange.new(.22,.43); fx.Speed=NumberRange.new(2,4)
  fx.SpreadAngle=Vector2.new(62,62); fx.Acceleration=Vector3.yAxis
  fx.Rotation=NumberRange.new(-90,90); fx.RotSpeed=NumberRange.new(-90,90)
  fx.Size=NumberSequence.new(.7,1.55); fx.Transparency=NumberSequence.new(.67,1)
  fx.Color=ColorSequence.new(if e.kind=="boar" then Color3.fromRGB(216,174,115) else Color3.fromRGB(195,173,125))
  fx.Parent=holder; rig.spray=fx
 end
 rig.spray.Parent.CFrame=pose
 rig.spray:Emit(count)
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
local function animateHare(e,r,base,motion,dt,now)
 local fleeing=motion=="flee"
 e.panic=ease(e.panic or 0,if fleeing then 1 else 0,12,dt)
 local phase,move=gait(e,fleeing or motion=="walk",dt,9+6*e.panic)
 -- One bound per cycle. Hind paws push off, forepaws reach ahead for
 -- contact, then all four compress briefly before the next push.
 local cycle=phase/(2*math.pi)
 local t=math.min(cycle/.66,1)
 local air=4*t*(1-t)*move
 local load=math.sin(math.max(0,cycle-.66)*math.pi/.34)*move
 if r.airborne and cycle>=.66 and move>.6 then spray(e,base*CFrame.new(0,.12,.72),if fleeing then 4 else 2) end
 r.airborne=cycle<.66
 local idle=now+e.seed
 local breath=math.sin(idle*3.6)*(1-move)
 local bob=air*(.52+.44*e.panic)-load*.16+.034*breath
 local pitch=.22*math.sin(t*2*math.pi)*move+.15*e.recoil
 local body=base*CFrame.new(0,1+bob,0)*CFrame.Angles(pitch,0,-.12*e.bank)*CFrame.new(0,-1,0)
 r.body.root.CFrame=body
 local listen=smooth((math.sin(idle*1.3)-.15)/.85)*(1-move)
 local head=body*r.head.offset*CFrame.Angles(-pitch*.55+.12*listen+.036*breath,listen*math.sin(idle*.73)*.4,.09*listen)
 r.head.root.CFrame=head
 for i,ear in ipairs(r.ears) do
  local twitch=math.max(0,math.sin(idle*2.1+i*1.2))^18*(1-move)
  local fold=.57*air+.16*move+.16*load+.24*e.recoil
  -- The original geometry is centred on the ear. Rotate at its base.
  ear.root.CFrame=head*ear.offset*CFrame.new(0,-.61,0)*CFrame.Angles(fold-.21*twitch+.04*breath,0,(i*2-3)*.12*twitch)*CFrame.new(0,.61,0)
 end
 for i,leg in ipairs(r.legs) do
  local front=i%2==0
  local swing=(if front then .68 else -.87)*math.sin(2*math.pi*(t-.5))*air
  leg.root.CFrame=body*leg.offset*CFrame.new(0,.16*load-.034*breath,0)*CFrame.Angles(swing+(if front then -.24 else .37)*load,0,0)
 end
 for i,offset in ipairs(r.offsets) do r.frames[i]=r.owners[i].CFrame*offset end
 workspace:BulkMoveTo(r.parts,r.frames,Enum.BulkMoveMode.FireCFrameChanged)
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
 return {body=body,head=head,wings=wings,feet=feet}
end
local function animatePenguin(e,r,base,motion,dt,now)
 local slide=motion=="slide"
 local phase,move=gait(e,motion=="walk" or motion=="flee" or slide,dt,if motion=="flee" then 14 else 8)
 e.slide=ease(e.slide or 0,if slide then 1 else 0,8,dt)
 local glide=e.slide
 local step=move*(1-glide)
 local lean=math.sin(phase)*step
 local breath=math.sin(now*2.7+e.seed)
 local bob=.15*step*math.sin(phase)^2+.03*breath
 local roll=.13*lean-.21*e.bank*glide+e.death*1.52+.19*e.recoil
 local pose=base*CFrame.new(-lean*.13,2.08-.71*glide+bob-e.death*.66,-.65*glide)
  *CFrame.Angles(-math.pi*.49*glide-.08*step,0,roll)*CFrame.new(0,-2.08,0)
 r.body.root.CFrame=pose
 r.head.root.CFrame=pose*r.head.offset*CFrame.Angles(.69*glide+.09*step+.052*breath,
  .18*math.sin(now*1.4+e.seed)*(1-move)+.11*lean,-.09*lean)
 for i,wing in ipairs(r.wings) do
  local side=2*i-3
  local spread=.11+.77*glide+.22*step+.09*breath+.45*e.recoil
  wing.root.CFrame=pose*wing.offset*CFrame.new(0,.77,0)*CFrame.Angles(.31*side*lean,0,side*spread)*CFrame.new(0,-.77,0)
  local lift=math.max(0,-side*math.cos(phase))*step
  local foot=r.feet[i]
  foot.root.CFrame=pose*foot.offset*CFrame.new(0,.28*lift,.36*side*lean)*CFrame.Angles(.18*lift+.32*glide*math.sin(phase*2+side),0,0)
 end
 if slide and glide>.4 and now>=(r.nextIce or 0) then
  r.nextIce=now+.14; spray(e,base*CFrame.new(.66*math.sin(phase),.16,1.4),2)
 end
end
local function makeSlime(model,variant,high)
 local color=Color3.fromHex("#75a84b"):Lerp(Color3.fromHex("#98bc5d"),variant*.65)
 -- One opaque low-poly body, no face, no sphere hidden inside.
 local triangles=G.ellipsoid(model,cf(0,.39,0),v(.94,.80,.94),color,if high then 10 else 6,if high then 5 else 3,0)
 return {triangles=triangles}
end
local function makeUndergroundSlime(model,kind,ore)
 local abyss=kind=="abyss_slime"; local rig={parts={}}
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
-- Shared, volume-preserving motion for all gel bodies. The root already
-- follows the server jump. Only the surface stretches and rebounds here.
local function gelScale(e,base,motion,dt,now)
 local air=motion=="jump" or motion=="heavy_jump"
 if e.air and not air and motion~="hurt" then
  e.landed=now
  spray(e,base*CFrame.new(0,.2,-e.root.Size.Z*.58),3)
 end
 e.air=air
 local wanted=1
 if motion=="heavy_crouch" then wanted=.55+.026*math.sin(now*16)
 elseif motion=="crouch" then wanted=.71
 elseif motion=="slam" then wanted=.54
 elseif air then wanted=1.04+math.abs(math.clamp(e.velocity.Y/30,-1,1))*(if motion=="heavy_jump" then .34 else .21)
 elseif motion=="hurt" then wanted=.9
 elseif e.landed then
  local t=now-e.landed
  if t<.52 then wanted=1-.37*math.exp(-6*t)*math.cos(t*19) end
 end
 e.squash=ease(e.squash or 1,math.clamp(wanted-e.recoil*.23,.52,1.38),19,dt)
 local spread=1/math.sqrt(e.squash)
 return Vector3.new(spread,e.squash,spread)
end
local function animateUnderground(e,rig,base,motion,dt,now)
 local scale=gelScale(e,base,motion,dt,now)*(e.visualScale or 1)
 if rig.lights then
  local charged=motion=="heavy_crouch" or motion=="slam"
  local intensity=(if charged then 4.5 elseif motion=="crouch" then 3.6 else 2.1)+math.sin(now*(if charged then 10 else 4))*.45
  for _,light in ipairs(rig.lights) do
   light.Enabled=e.distance<94; light.Brightness=intensity*(1-smooth((e.distance-70)/24))
  end
 end
 if not rig.bulkParts then rig.bulkParts={}; rig.bulkFrames={}; for i,v in ipairs(rig.parts) do rig.bulkParts[i]=v.p end end
 local pulse=1+math.sin(now*(if motion=="heavy_crouch" then 12 else 4))*.13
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
local function makeBoar(model,variant,high,meshOnly)
 local emit=if meshOnly then function() end else attach
 local fur=Color3.fromHex("#956747"):Lerp(Color3.fromHex("#b18a62"),variant)
 local black=Color3.new(0,0,0)
 local mane=fur:Lerp(black,.35); local nose=Color3.fromHex("#b68d76")
 local ivory=Color3.fromHex("#f3e6c6")
 local detail=if high then {8,4} else {6,3}
 local small=if high then {6,3} else {5,3}
 local tiny={4,2}
 local body=group(model,"Body")
 emit(body,v(0,.62,.11),v(.78,.80,1.19),fur,detail)
 emit(body,v(0,.67,-.30),v(.74,.85,.62),fur:Lerp(black,.08),detail)
 emit(body,v(0,.49,.16),v(.59,.37,.88),fur:Lerp(Color3.new(1,1,1),.16),small)
 for i=0,4 do
  emit(body,v(0,1.01-.035*i,-.28+i*.16),v(.18,.19-.017*i,.23),mane,small,-18)
 end
 local head=group(model,"Head",cf(0,.69,-.46))
 emit(head,v(0,-.045,-.13),v(.58,.52,.66),fur,detail,-13)
 emit(head,v(0,-.14,-.44),v(.34,.25,.37),nose,small,-8)
 emit(head,v(0,-.13,-.59),v(.34,.22,.09),nose:Lerp(black,.16),small)
 local legs,ears={},{}
 for _,side in ipairs({-1,1}) do
  emit(head,v(side*.087,-.12,-.637),v(.052,.052,.023),Color3.fromHex("#493327"),tiny)
  emit(head,v(side*.236,.042,-.20),v(.086,.09,.08),Color3.fromHex("#211e19"),small)
  if high then emit(head,v(side*.263,.067,-.22),v(.025,.025,.025),Color3.fromHex("#fff4dc"),tiny) end
  local ear=group(model,"Ear",cf(side*.19,.23,.025,-17,0,-side*22))
  emit(ear,Vector3.zero,v(.15,.28,.15),fur:Lerp(black,.15),small)
  emit(ear,v(0,.012,-.062),v(.09,.17,.035),nose,tiny)
  table.insert(ears,ear)
  emit(head,v(side*.18,-.225,-.35),v(.10,.14,.24),Color3.fromHex("#eee0ba"),small,32,side*-12,side*12)
  emit(head,v(side*.20,-.15,-.43),v(.085,.19,.09),ivory,small,-16,0,side*-14)
  for _,z in ipairs({-.34,.43}) do
   local leg=group(model,"Leg",cf(side*.245,.46,z))
   emit(leg,v(0,-.12,0),v(.20,.35,.23),fur:Lerp(black,.07),small)
   emit(leg,v(0,-.32,-.02),v(.13,.24,.14),mane,small)
   emit(leg,v(0,-.42,-.055),v(.17,.12,.21),Color3.fromHex("#48372e"),small)
   table.insert(legs,leg)
  end
 end
 local tail=group(model,"Tail",cf(0,.73,.67))
 emit(tail,v(0,.10,.11),v(.09,.27,.10),fur,small,45)
 emit(tail,v(0,.18,.22),v(.12,.13,.13),mane,tiny)
 return {body=body,head=head,legs=legs,ears=ears,tail=tail}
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
local function animateBoar(e,r,base,motion,dt,now)
 local running=motion=="charge" or motion=="flee"
 local digging=motion=="dig" or motion=="windup"
 local phase,move=gait(e,running or motion=="walk",dt,if running then 18 else 9)
 local clock=now+e.seed
 local breath=math.sin(clock*2.4)
 e.rest=ease(e.rest or 0,if motion=="lie" then 1 else 0,5,dt)
 e.paw=ease(e.paw or 0,if digging then 1 else 0,9,dt)
 e.gallop=ease(e.gallop or 0,if running then 1 else 0,10,dt)
 e.brace=ease(e.brace or 0,if motion=="windup" then 1 else 0,10,dt)
 local scrape=math.sin(clock*11)*e.paw
 local nose=if digging then -.53+.13*scrape elseif motion=="sniff" then -.21+math.sin(clock*8)*.1
  elseif motion=="charge" then -.31 elseif motion=="recover" then -.14+.06*math.sin(clock*6) else .065*breath
 e.nose=ease(e.nose or 0,nose,12,dt)
 local bob=.045*breath+move*(.12+.16*e.gallop)*math.sin(phase)^2
 local pitch=e.gallop*.095*math.sin(phase)-e.paw*.09-.072*e.brace+e.recoil*.15
 local body=base*CFrame.new(0,2.42-1.11*e.rest+bob-e.death*.83-.14*e.paw,.18*e.brace)
  *CFrame.Angles(pitch,0,.09*e.rest+e.death*1.5-.14*e.bank)*CFrame.new(0,-2.42,0)
 r.body.root.CFrame=body
 local head=body*r.head.offset*CFrame.Angles(e.nose+.08*math.sin(phase-.6)*move,
  if motion=="sniff" then .21*math.sin(clock*2.4) else -.06*scrape,.1*e.recoil)
 r.head.root.CFrame=head
 for i,leg in ipairs(r.legs) do
  -- Diagonal pairs at a walk, offset fore and hind beats at a gallop.
  local front=i%2==1
  local beat=phase+(if front then 0 else math.pi)+(if i>2 then math.pi-2.55*e.gallop else 0)
  local swing=move*(.42+.33*e.gallop)*math.sin(beat)
  if i==1 then swing+=.66*scrape elseif not front then swing-=.34*e.brace end
  swing+=e.rest*(if front then 1.18 else -1.18)
  local lift=math.max(0,math.cos(beat))*.12*move
  leg.root.CFrame=body*leg.offset*CFrame.new(0,lift,0)*CFrame.Angles(swing,0,0)
 end
 for i,ear in ipairs(r.ears) do
  local flick=math.max(0,math.sin(clock*2+i))^16
  ear.root.CFrame=head*ear.offset*CFrame.Angles(.15*move*math.sin(phase+i*.3)+.38*e.gallop,0,(2*i-3)*.27*flick)
 end
 r.tail.root.CFrame=body*r.tail.offset*CFrame.Angles(.12*breath,math.sin(clock*5)*.21+math.sin(phase-.5)*move*.34,0)
 if (digging and scrape<-.3 or motion=="charge") and now>=(r.nextDust or 0) then
  r.nextDust=now+.13
  spray(e,base*CFrame.new(if digging then -.86 else math.sin(phase)*.85,.15,if digging then -2.4 else 1.8),4)
 end
end
local function animateSkeleton(e,r,base,motion,dt,now)
 local moving=motion=="walk" or motion=="gather" or motion=="throw"
 -- The frozen skeleton can strafe or retreat while gathering. Match leg
 -- direction to visual root movement without affecting its server travel.
 local localSpeed=base:VectorToObjectSpace(e.velocity)
 local phase,move=gait(e,moving and e.velocity.Magnitude>1,dt,7+math.min(3,e.velocity.Magnitude*.3))
 local swing=math.sin(phase)*move
 local stride=swing*math.clamp(-localSpeed.Z/8,-1,1)*.52
 local side=swing*math.clamp(localSpeed.X/8,-1,1)*.29
 local idle=math.sin(now*2.4+e.seed)
 local arm=.18+.3*stride
 local offhand=-.17-.64*stride
 local twist=.1*swing
 local lean=-.1+.026*idle
 local raise,cradle=0,0
 local age=now-(e.model:GetAttribute("AttackAt") or now)
 if motion=="swing" then
  -- The server makes contact with 0.35 seconds left, even on Easy.
  local duration=e.model:GetAttribute("AttackDuration") or .78
  local contact=duration-.35
  local draw=smooth(age/math.max(.1,contact-.14))
  local arc=smooth((age-contact+.15)/.24)
  local finish=smooth((age-contact-.09)/.26)
  arm+=1.34*draw-1.83*arc+.49*finish
  twist+=.49*draw-.91*arc+.42*finish
  offhand+=.62*draw-.82*arc+.2*finish
  lean+=.14*draw-.38*arc+.24*finish
  raise=.16*(draw-finish)
 elseif motion=="gather" then
  local hold=smooth(e.motionAge/.37)
  cradle=hold
  arm+=(1.01+.08*idle)*hold; offhand+=1.16*hold
  lean-=.25*hold; twist+=.14*hold
 elseif motion=="throw" then
  local wind=smooth(age/.21)
  local cast=smooth((age-.21)/.18)
  cradle=1-wind
  local finish=smooth((age-.39)/.31)
  arm+=1.01+1.69*wind-1.96*cast-.74*finish
  offhand+=1.16-.48*wind-.92*cast+.24*finish
  twist+=.14+.43*wind-.91*cast+.34*finish
  lean+=-.25+.41*wind-.42*cast+.26*finish
 elseif motion=="emerge" then
  local reach=1-smooth((now-(e.model:GetAttribute("EmergeAt") or e.motionAt))/1.15)
  arm+=2.35*reach; offhand+=1.72*reach; lean-=.32*reach
 end
 local rise=move*.12*math.sin(phase)^2
 local center=r.torso.offset.Position.Y
 local hip=base*CFrame.new(-.08*swing,rise+center-(center-.86)*e.death,0)
  *CFrame.Angles(e.death*1.49,0,.034*swing+.13*e.recoil)*CFrame.new(0,-center,0)
 local torso=hip*r.torso.offset*CFrame.Angles(lean+.19*e.recoil,twist,.02*idle)
 local shoulders=torso*r.torso.offset:Inverse()
 r.torso.root.CFrame=torso
 r.head.root.CFrame=shoulders*r.head.offset*CFrame.Angles(-lean*.73+.16*e.recoil,-twist*.68+math.sin(now*1.3+e.seed)*.11,-.05*idle)
 -- Bring the hands together around the ball, then separate on the lift.
 r.ra.root.CFrame=shoulders*r.ra.offset*CFrame.Angles(0,.37*cradle,0)*CFrame.Angles(arm,0,.13+raise-.12*cradle)
 r.la.root.CFrame=shoulders*r.la.offset*CFrame.Angles(0,-.49*cradle,0)*CFrame.Angles(offhand,0,-.16-raise+.15*cradle)
 r.rl.root.CFrame=hip*r.rl.offset*CFrame.Angles(-stride,0,-side)
 r.ll.root.CFrame=hip*r.ll.offset*CFrame.Angles(stride,0,side)
 if r.sword then r.sword.root.CFrame=r.ra.root.CFrame*r.sword.offset end
 if r.snow then
  local throwing=motion=="throw"
  local holding=motion=="gather" or (throwing and age<.32)
  if throwing and age>=.32 and age<.47 and r.snow.Transparency==0 then
   spray(e,r.ra.root.CFrame*CFrame.new(0,-2.84,-.16),3)
  end
  r.snow.Transparency=if holding then 0 else 1
  if holding then r.snow.Size=Vector3.one*(if throwing then .92 else .19+.73*smooth(e.motionAge/.77))*(e.visualScale or 1) end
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
 local anchor=if e.model:GetAttribute("SoulAlly") then pos-Vector3.new(0,2.5,0)-dir*2 else e.model:GetAttribute("PlantAnchor") or pos+Vector3.new(0,8,0)
 local dead=motion=="death"
 local clock=now+e.seed
 local winding=motion=="windup"
 local biting=motion=="bite"
 local wanted=if winding then .27+.77*smooth(e.motionAge/.62) elseif motion=="lunge" then .94
  elseif biting then .015 elseif motion=="retract" then .18 else .13+math.sin(clock*2)*.053
 rig.open=ease(rig.open,wanted,if biting then 38 else 12,dt)
 local toss=if biting then math.sin(math.min(e.motionAge/.18,1)*math.pi) else 0
 local tilt=if dead then .95 elseif winding then .17 elseif motion=="lunge" then -.34 else -.15
 e.tilt=ease(e.tilt or -.15,tilt,10,dt)
 local head=e.pose*CFrame.Angles(e.tilt+.17*toss+.16*e.recoil,0,.65*e.death+.082*math.sin(clock*1.6))
 local snapped=biting and e.motionAge>=.04
 if snapped and not rig.snap then spray(e,head*CFrame.new(0,0,-3.12),3) end
 rig.snap=snapped
 rig.head.root.CFrame=head
 rig.upper.root.CFrame=head*CFrame.new(0,.16,.85)*CFrame.Angles(rig.open,0,0)
 rig.lower.root.CFrame=head*CFrame.new(0,-.16,.85)*CFrame.Angles(-rig.open,0,0)
 if dead then anchor=anchor:Lerp(pos+Vector3.new(0,4.3,0)-dir*2,e.death) end
 local endPoint=head:PointToWorldSpace(Vector3.new(0,1.1,1.8))
 local last=anchor
 local n=#rig.stem
 for i,g in ipairs(rig.stem) do
  local t=i/n
  local bend=math.sin(t*math.pi)*(2.3-1.5*rig.open-1.4*e.death)
  local nextPoint=anchor:Lerp(endPoint,t)+Vector3.new(math.sin(clock*1.4+t*4)*bend,0,math.cos(clock*1.4+t*4)*bend)
  local d=nextPoint-last; local axis=if d.Magnitude>.001 then d.Unit else Vector3.yAxis
  local up=if math.abs(axis.Y)>.94 then Vector3.zAxis else Vector3.yAxis
  local radius=.58-.26*t
  g.p.Size=Vector3.new(math.max(.05,d.Magnitude+.16),radius*2,radius*2)
  g.p.CFrame=CFrame.fromMatrix((last+nextPoint)*.5,axis,(up-axis*up:Dot(axis)).Unit)
  g.leaf.CFrame=CFrame.new(nextPoint)*CFrame.Angles(.45+.27*math.sin(clock*2.1-t*4),e.seed+i*2.4,.35+.33*rig.open)*CFrame.new(0,0,-1.1)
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
 state.detail=high; state.step=0; state.fresh=true
 state.rig=if state.kind=="carnivore" then makeCarnivore(m,high) elseif state.kind=="cave_slime" or state.kind=="abyss_slime" then makeUndergroundSlime(m,state.kind,state.model:GetAttribute("ContainedOre")) elseif state.kind=="slime" then makeSlime(m,state.variant,high) elseif state.kind=="boar" then makeBoar(m,state.variant,high) elseif state.kind=="skeleton" or state.kind=="frozen_skeleton" then makeSkeleton(m,state.kind=="frozen_skeleton") elseif state.kind=="penguin" then makePenguin(m,state.variant,high) else makeHare(m,state.variant,high)
 local ally=state.model:GetAttribute("SummonedAlly")==true; local spectral=state.model:GetAttribute("SoulAlly")==true; state.visualScale=state.model:GetAttribute("AllyScale") or 1
 if ally and state.kind~="slime" and state.kind~="cave_slime" and state.kind~="abyss_slime" then m:ScaleTo(state.visualScale) end
 if spectral then for _,p in ipairs(m:GetDescendants()) do
  if p:IsA("BasePart") and p.Transparency<.95 then p.Color=p.Color:Lerp(Color3.fromRGB(77,183,230),.72); p.Transparency=math.max(p.Transparency,.22); if p:IsA("MeshPart") then p.TextureID="" end; for _,c in ipairs(p:GetChildren()) do if c:IsA("SurfaceAppearance") or c:IsA("Decal") or c:IsA("Texture") then c:Destroy() elseif c:IsA("SpecialMesh") then c.TextureId="" end end
  elseif p:IsA("PointLight") then p.Color=Color3.fromRGB(114,209,255); p.Range=10 elseif p:IsA("ParticleEmitter") then p.Color=ColorSequence.new(Color3.fromRGB(101,204,255)); p.Rate=5 end
 end end
 local flash=Instance.new("Highlight"); flash.Name="HitFlash"; flash.Adornee=m; flash.DepthMode=Enum.HighlightDepthMode.Occluded; flash.FillColor=Color3.fromHex("#ffba93"); flash.FillTransparency=.27; flash.OutlineTransparency=1; flash.Enabled=false; flash.Parent=m; state.flash=flash
 m.Parent=localFolder
 local bar=Instance.new("BillboardGui"); bar.Name="CreatureHealth"; bar.Adornee=state.root; bar.Size=UDim2.fromOffset(68,15); bar.StudsOffsetWorldSpace=Vector3.new(0,if state.kind=="hare" then 3.1 elseif state.kind=="skeleton" or state.kind=="frozen_skeleton" then 4.3 elseif state.kind=="boar" then 3.2 elseif state.kind=="abyss_slime" then 7.8 else 2.2,0); bar.MaxDistance=55; bar.AlwaysOnTop=false; bar.Enabled=false; bar.Parent=m
 local bg=Instance.new("Frame"); bg.Size=UDim2.fromScale(1,.42); bg.BackgroundColor3=Color3.fromRGB(39,29,25); bg.BorderSizePixel=0; bg.Parent=bar
 local fill=Instance.new("Frame"); fill.BackgroundColor3=if ally then Color3.fromRGB(82,178,192) else Color3.fromRGB(184,70,55); fill.BorderSizePixel=0; fill.Size=UDim2.fromScale(1,1); fill.Parent=bg
 local label=Instance.new("TextLabel"); label.Size=UDim2.fromScale(1,.58); label.Position=UDim2.fromScale(0,.42); label.BackgroundTransparency=1; label.TextColor3=Color3.fromRGB(250,240,220); label.TextStrokeTransparency=.3; label.Font=Enum.Font.GothamBold; label.TextSize=10; label.Parent=bar
 state.bar=bar; state.fill=fill; state.label=label
end
local function add(m)
 if not m.Parent then return end
 if m:IsA("BasePart") and m.Name=="Snowball" and not m:FindFirstChild("SnowWake") then
  local cam=workspace.CurrentCamera
  if not cam or (cam.CFrame.Position-m.Position).Magnitude>90 then return end
  local a=Instance.new("Attachment"); a.Position=Vector3.new(-.27,0,0); a.Parent=m
  local b=Instance.new("Attachment"); b.Position=Vector3.new(.27,0,0); b.Parent=m
  local ribbon=Instance.new("Trail")
  ribbon.Name="SnowWake"; ribbon.Attachment0=a; ribbon.Attachment1=b; ribbon.FaceCamera=true
  ribbon.Color=ColorSequence.new(Color3.fromRGB(223,246,255),Color3.fromRGB(134,204,253))
  ribbon.Lifetime=.13; ribbon.WidthScale=NumberSequence.new(1,0); ribbon.Transparency=NumberSequence.new(.38,1)
  ribbon.LightEmission=.23; ribbon.Parent=m
  return
 end
 if not m:IsA("Model") or states[m] then return end
 local root=m:FindFirstChild("CreatureRoot")
 local kind=m:GetAttribute("CreatureKind")
 if root and (kind=="carnivore" or kind=="cave_slime" or kind=="abyss_slime" or kind=="slime" or kind=="hare" or kind=="boar" or kind=="skeleton" or kind=="frozen_skeleton" or kind=="penguin") then
  local variant=m:GetAttribute("FurVariant") or .4
  states[m]={model=m,root=root,kind=kind,variant=variant,pose=root.CFrame,phase=0,
   stride=0,bank=0,velocity=Vector3.zero,seed=2*math.pi*variant}
 end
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
 burstBudget=5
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
  local offset=target.Position-camera.CFrame.Position
  e.distance=offset.Magnitude
  e.step+=dt
  local behind=camera.CFrame.LookVector:Dot(offset)<-8
  e.near=e.distance<=70 and not behind
  local period=if behind then .1 elseif not e.near then .065 elseif e.distance>40 then .032 else 0
  if not e.fresh and e.step<period then continue end
  local dt=math.clamp(e.step,.001,.15); e.step=0
  local old=e.pose
  if e.fresh or (target.Position-old.Position).Magnitude>20 then
   e.pose=target; e.fresh=nil; e.velocity=Vector3.zero
  else
   e.pose=old:Lerp(target,1-math.exp(-dt*22))
   e.velocity=e.velocity:Lerp((e.pose.Position-old.Position)/dt,1-math.exp(-dt*14))
  end
  local steering=old.RightVector:Dot(e.pose.LookVector)
  e.bank=ease(e.bank,math.clamp(steering/(dt*5),-1,1),8,dt)
  local base=e.pose*CFrame.new(0,-e.root.Size.Y*.5,0)
  local motion=m:GetAttribute("Motion") or "idle"
  if e.motion~=motion then e.motion=motion; e.motionAt=now end
  e.motionAge=now-e.motionAt
  e.death=if motion=="death" then smooth(e.motionAge/.44) else 0
  if motion=="emerge" then local t=math.clamp((now-(m:GetAttribute("EmergeAt") or now))/1.15,0,1); base*=CFrame.new(0,-6*(1-t)^2,0) end
  local hit=m:GetAttribute("HitAt"); local age=if type(hit)=="number" then now-hit else 100
  e.recoil=if age>=0 and age<.3 then (1-smooth(age/.3))*smooth(age/.046) else 0
  e.flash.Enabled=age>=0 and age<.21
  if e.flash.Enabled then e.flash.FillTransparency=.29+.71*smooth(age/.21) end
  local hp,max=m:GetAttribute("Health"),m:GetAttribute("MaxHealth")
  e.bar.Enabled=type(hp)=="number" and type(max)=="number" and hp<max and hp>0 and age<6
  if e.bar.Enabled then e.fill.Size=UDim2.fromScale(math.clamp(hp/max,0,1),1); e.label.Text=string.format("%g / %g",math.floor(hp*10+.5)/10,max) end
  local rig=e.rig
  if e.kind=="carnivore" then animateCarnivore(e,rig,motion,dt,now)
  elseif e.kind=="cave_slime" or e.kind=="abyss_slime" then animateUnderground(e,rig,base,motion,dt,now)
  elseif e.kind=="slime" then
   local scale=gelScale(e,base,motion,dt,now)*(e.visualScale or 1)
   -- Each original triangle is transformed relative to the ground, never the hitbox.
   -- Recompute wedge geometry only when the shape actually changes. Rigid transforms use BulkMoveTo.
   local changed=not rig.cachedScale or math.abs(rig.cachedScale-e.squash)>.018
   if changed then
    rig.parts=rig.parts or {}; rig.poses=rig.poses or {}; rig.frames=rig.frames or {}; table.clear(rig.parts); table.clear(rig.poses)
    for _,t in ipairs(rig.triangles) do
     G.placeTriangle(t[1]*scale,t[2]*scale,t[3]*scale,t[4],t[5])
     for i=4,5 do table.insert(rig.parts,t[i]); table.insert(rig.poses,t[i].CFrame) end
    end
    rig.cachedScale=e.squash
   end
   if changed or not rig.lastBase or (base.Position-rig.lastBase.Position).Magnitude>.01 or base.LookVector:Dot(rig.lastBase.LookVector)<.9998 then
    for i,pose in ipairs(rig.poses) do rig.frames[i]=base*pose end
    workspace:BulkMoveTo(rig.parts,rig.frames,Enum.BulkMoveMode.FireCFrameChanged); rig.lastBase=base
   end
  elseif e.kind=="boar" then animateBoar(e,rig,base,motion,dt,now)
  elseif e.kind=="skeleton" or e.kind=="frozen_skeleton" then animateSkeleton(e,rig,base,motion,dt,now)
  elseif e.kind=="penguin" then animatePenguin(e,rig,base,motion,dt,now)
  else animateHare(e,rig,base,motion,dt,now) end
  if e.visualScale and e.visualScale~=1 and e.kind~="slime" and e.kind~="cave_slime" and e.kind~="abyss_slime" then
   -- Group roots use the original animation poses; the model scale handles welded geometry.
   for _,part in ipairs(e.art:GetDescendants()) do if part:IsA("BasePart") and part.Anchored then local localPose=base:ToObjectSpace(part.CFrame); part.CFrame=base*CFrame.new(localPose.Position*e.visualScale)*localPose.Rotation end end
  end
 end
end)


-- Synchronized comparison: this calls the original animator, not a copy.
task.spawn(function() require(RS:WaitForChild("MeshGalleryClient")).start(makeBoar,animateBoar) end)
