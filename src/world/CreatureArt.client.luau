-- Client-side original-style creature art. No replicated decorative parts or physics joints on server.
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local G=require(RS:WaitForChild("FacetedGeometry"))
local Shards=require(RS:WaitForChild("LocalShards"))
local folder=workspace:WaitForChild("WildsCreatures")
local localFolder=Instance.new("Folder"); localFolder.Name="LocalCreatureArt"; localFolder.Parent=workspace
local states={}
local Selection=require(RS:WaitForChild("CosmeticSelection"))
local Cosmetics=require(RS:WaitForChild("CreatureCosmetics"))
local Models=require(RS:WaitForChild("CreatureModels"))
local Baked=require(RS:WaitForChild("BakedCreatureRig"))
local Bank=require(RS:WaitForChild("MeshBank"))
local part=Models.part
local makeHare=Models.makeHare
local makePenguin=Models.makePenguin
local makeBoar=Models.makeBoar
local makeSlime=Models.makeSlime
local makeUndergroundSlime=Models.makeUndergroundSlime
local makeCarnivore=Models.makeCarnivore
local makeSkeleton=Models.makeSkeleton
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
local player=game:GetService("Players").LocalPlayer
local lowBudget=player:GetAttribute("WildsLowBudget")==true
player:GetAttributeChangedSignal("WildsLowBudget"):Connect(function()
 lowBudget=player:GetAttribute("WildsLowBudget")==true
end)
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
 if motion=="tusk" then
  nose=-.5+1.13*smooth((e.motionAge-.26)/.16)-.68*smooth((e.motionAge-.47)/.2)
 end
 e.nose=ease(e.nose or 0,nose,if motion=="tusk" then 28 else 12,dt)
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
 local moving=motion=="walk" or motion=="sidestep" or motion=="gather" or motion=="throw"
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
 elseif motion=="sidestep" then
  local brace=math.sin(math.pi*math.clamp(e.motionAge/.58,0,1))
  lean-=.32*brace; twist+=.18*brace
  arm+=.8*brace; offhand-=.5*brace; raise=.48*brace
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
 elseif motion=="emerge" or motion=="rise" or motion=="burrow" then
  local reach=1-smooth((now-(e.model:GetAttribute("EmergeAt") or e.motionAt))/1.15)
  if motion=="burrow" then reach=1-reach end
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
local function animateCarnivore(e,rig,motion,dt,now)
 local pos=e.pose.Position; local dir=e.pose.LookVector
 local anchor=if e.model:GetAttribute("SoulAlly") then pos-Vector3.new(0,2.5,0)-dir*2 else e.model:GetAttribute("PlantAnchor") or pos+Vector3.new(0,8,0)
 local dead=motion=="death"
 local clock=now+e.seed
 local winding=motion=="windup"
 local biting=motion=="bite"
 local wanted=if winding then .27+.77*smooth(e.motionAge/.62) elseif (motion=="lunge" or motion=="chase") then .94
  elseif biting then .015 elseif motion=="retract" then .18 else .13+math.sin(clock*2)*.053
 rig.open=ease(rig.open,wanted,if biting then 38 else 12,dt)
 local toss=if biting then math.sin(math.min(e.motionAge/.18,1)*math.pi) else 0
 local tilt=if dead then .95 elseif winding then .17 elseif (motion=="lunge" or motion=="chase") then -.34 else -.15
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
local native={mirmex=true,nicteris=true,soliscorpius=true}
local function fauna(model,kind,high)
 local V,C,A,H=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromHex
 local bat=kind=="nicteris"
 local ant=kind=="mirmex"
 local parts,rest,frames,bones={},{},{},{}
 local bone=0
 local function capture()
  for _,p in ipairs(model:GetChildren()) do
   if not rest[p] then
    table.insert(parts,p); rest[p]=p.CFrame; bones[p]=bone
   end
  end
 end
 local function shell(center,size,color)
  if high then
   G.ellipsoid(model,C(center),size,H(color),6,3,.05)
  else
   local p=Instance.new("Part")
   p.Shape=Enum.PartType.Ball; p.Size=size; p.CFrame=C(center); p.Color=H(color)
   p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; p.Parent=model
  end
 end
 local function piece(cf,size,color,glow,wedge)
  local p=Instance.new(wedge and "WedgePart" or "Part")
  p.Size=size; p.CFrame=cf; p.Color=H(color)
  p.Material=glow and Enum.Material.Neon or Enum.Material.SmoothPlastic
  p.Anchored=true; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.CastShadow=false; p.Parent=model
 end
 local function bar(a,b,w,col,tip,light)
  piece(CFrame.lookAt((a+b)*.5,b),V(w,w,(a-b).Magnitude+.04),col,light,tip)
 end
 if bat then
  shell(V(0,1.03,.24),V(2.2,2.08,2.5),"357399")
  shell(V(0,1.5,-.84),V(2.38,1.96,1.85),"66b6da")
  piece(C(0,1.16,-1.63),V(.69,.35,.37),"285877")
  piece(C(0,.96,-1.47),V(.87,.31,.36),"163550")
 elseif ant then
  shell(V(0,1.6,1.67),V(2.55,2.5,2.94),"268655")
  shell(V(0,1.59,0),V(2.09,1.84,2.34),"5caa39")
  shell(V(0,1.67,-1.56),V(2.52,2.16,2.22),"409c47")
  bar(V(0,2.23,0),V(0,3,.4),.47,"9cd954",true)
 else
  shell(V(0,1,.52),V(2.69,1.81,4.8),"995326")
  shell(V(0,1.07,-1.12),V(2.68,1.66,2.33),"ce8334")
  for i=0,2 do
   piece(C(0,1.54-i*.07,.02+i*.62),V(1.86-i*.17,.42,.55),i==1 and "ad6027" or "d99042")
  end
 end
 capture()
 for _,s in ipairs({-1,1}) do
  local function v(x,y,z) return V(s*x,y,z) end
  local function rod(a,b,w,col,tip) bar(a,b,w,col,tip) end
  bone=0
  local eye=C(bat and v(.47,1.54,-1.57) or ant and v(.62,1.8,-2.36) or v(.5,1.17,-1.98))*A(0,-s*.45,s*.32)
  piece(eye,V(.61,.38,.21),bat and "245678" or ant and "174737" or "67311e")
  piece(eye*C(0,0,-.09),V(.46,ant and .3 or .19,.13),bat and "9fffff" or "ffbd32",true)
  if bat then
   piece(C(v(.72,2.36,-.81))*A(0,0,-s*.31),V(.59,1.41,.8),"81d5f3",false,true)
   rod(v(.3,1.13,-1.72),v(.28,.7,-1.68),.15,"d9ffff",true)
   rod(v(.46,.66,.48),v(.54,.06,.94),.24,"306284")
   capture()
   bone=s
   local shoulder,wrist,tip=v(.61,1.45,0),v(2.75,3.06,-.34),v(5.9,3.89,.25)
   local edge={shoulder,v(1.38,.79,1.02),v(3.17,.31,1.16),v(3.62,1.26,.82),v(4.94,1.53,.97),v(4.87,2.55,.64),tip,v(4.12,3.79,-.15)}
   for i=1,#edge do
    G.triangle(model,wrist,edge[i],edge[i%#edge+1],H(({"317da6","419bc5","58b9dc","62c1e1","76d4ec","90def3","65c0df","4298c0"})[i]))
   end
   for _,i in ipairs({1,3,5,8}) do rod(wrist,edge[i],i==1 and .26 or .13,"337aa6") end
   rod(edge[8],tip,.13,"91e5ff")
   rod(wrist,v(2.8,3.65,-.4),.23,"a0eeff",true)
  else
   if ant then
    rod(v(.45,2.35,-1.86),v(.75,3.26,-2.22),.15,"408035")
    rod(v(.75,3.26,-2.22),v(.88,3,-3.01),.14,"86c743")
    rod(v(.88,3,-3.01),v(.93,2.59,-3.31),.13,"297747")
    rod(v(.58,1.4,-2.15),v(.71,1.13,-2.97),.39,"176665")
    rod(v(.71,1.13,-2.97),v(.27,1,-3.42),.28,"bde797",true)
    if high then rod(v(.53,2.08,.24),v(.88,2.7,.7),.31,"83c84a",true) end
   else
    rod(v(.32,.87,-1.91),v(.17,.62,-2.53),.23,"723619",true)
    capture()
    bone=2*s
    rod(v(.9,1,-1.21),v(2.24,1.13,-1.68),.42,"a35925")
    rod(v(2.24,1.13,-1.68),v(2.07,.94,-2.6),.5,"bf712e")
    shell(v(2,.95,-2.89),V(1.52,1.45,2.11),"de8928")
    rod(v(2,1.23,-3.35),v(1.81,1.07,-4.41),.44,"8c481b",true)
    rod(v(2,.68,-3.35),v(1.81,.53,-4.42),.39,"733916",true)
   end
   capture()
   for i=1,(ant and 3 or 4) do
    bone=s*(i%2==0 and 1 or -1)
    local z=(i-(ant and 2 or 2.5))*.75
    local knee=v(1.91,ant and 1.73 or 1.36,z*1.85)
    local ankle=v(2.43,.12,z*2.16)
    rod(v(.67,ant and 1.41 or .82,z),knee,.26,ant and "347337" or "89441f")
    rod(knee,ankle,.23,ant and "61aa3b" or "c67a32")
    if high then rod(ankle,ankle+v(.34,-.04,-.17),.16,ant and "206c46" or "7f401d") end
    capture()
   end
  end
  capture()
 end
 local links
 if not ant and not bat then
  links={V(0,1,1.85),V(0,1.69,2.71),V(0,2.53,3),V(0,3.4,2.94),V(0,4.09,2.36),V(0,4.34,1.46),V(0,4.06,.58)}
  links[8]=V(0,3.41,.16)
  for i=1,7 do
   bone=4+i
   if i==7 then bar(links[i],links[i+1],.43,"ffa324",true,true)
   else bar(links[i],links[i+1],.83-i*.04,i%2==0 and "a35728" or "c77833") end
   capture()
  end
  bone=4
  for i=1,7 do piece(A(0,i*.9,0)*C(1,.01,0)*A(.22,0,.31),V(.6,.36,.77),"d6a257") end
  capture()
 end
 return {draw=function(e,base,motion,now)
  local t=now+e.seed
  local hidden=motion=="hidden"
  local rise=motion=="rise" and math.clamp((now-(e.model:GetAttribute("RiseAt") or now))/.85,0,1) or 1
  local snap=motion=="snap" and math.clamp((now-(e.model:GetAttribute("SnapAt") or now))/.95,0,1) or 1
  local lunge=math.max(0,1-math.abs(snap-.55)*5)
  local stride=motion=="walk" and math.sin(t*14) or 0
  local body=base*C(0,.045*math.sin(t*4)-(hidden and 6 or 5*(1-rise)^2),0)
  if motion=="hang" then body=base*C(0,2.65,0)*A(0,0,math.pi) end
  if motion=="dive" then body*=C(0,1,0)*A(-.36,0,0)*C(0,-1,0)
  elseif motion=="bank" then body*=C(0,1,0)*A(.24,0,.2*math.sin(t*9))*C(0,-1,0) end
  local age=if motion=="sting" then now-(e.model:GetAttribute("StingAt") or now) else 2
  local draw=smooth(age/.33)-smooth((age-.33)/.17)
  local jab=smooth((age-.32)/.22)-smooth((age-.58)/.39)
  if links then body*=C(0,0,-1.25*jab) end
  local poses={[0]=body,[4]=base*C(0,(hidden or rise<.6) and .04 or -3,0)}
  if links then
   -- Rotate each link around the end of the last one, keeping the tail attached.
   local joint=links[1]
   for i=1,7 do
    local d=links[i+1]-links[i]
    local restAngle=math.atan2(d.Y,-d.Z)
    local angle=restAngle+draw*.31+(1.07-.225*i-restAngle)*jab
    local heading=V(0,math.sin(angle),-math.cos(angle))
    local rotation=A(angle-restAngle,0,0)
    poses[4+i]=body*C(joint)*rotation*C(-links[i])
    joint+=heading*d.Magnitude
   end
  end
  for _,s in ipairs({-1,1}) do
   local pivot=C(s*.61,1.45,0)
   local flap=if motion=="hang" then 1.26 elseif motion=="dive" then .49 else .49*math.sin(t*13)-.3
   poses[s]=bat and body*pivot*A(0,0,s*flap)*pivot:Inverse() or body*C(0,math.max(0,s*stride)*.21,s*stride*.29)
   poses[2*s]=body*C(0,.44*math.sin(snap*math.pi),-lunge)*A(0,s*(lunge*.42-.19*math.sin(snap*math.pi*2)),0)
  end
  for i,p in ipairs(parts) do
   local mound=bones[p]==4
   local invisible=(mound and not hidden and rise>=.6) or (not mound and hidden)
   local alpha=invisible and 1 or 0
   if p.Transparency~=alpha then p.Transparency=alpha end
   frames[i]=poses[bones[p]]*rest[p]
  end
  workspace:BulkMoveTo(parts,frames,Enum.BulkMoveMode.FireCFrameChanged)
 end}
end

local function build(state,high)
 destroy(state)
 local m=Instance.new("Model"); m.Name=state.kind.."Art"; m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
 state.art=m
 state.detail=high; state.step=0; state.fresh=true
 local item=Selection.creature(state.model,state.kind); state.skin=item and item.id
 local useMesh=not item and not state.model:GetAttribute("SoulAlly") and (state.model:GetAttribute("AllyScale") or 1)==1
 state.rig=nil
 if native[state.kind] then state.rig=fauna(m,state.kind,high)
 elseif useMesh then
  local suffix=if high then "_high" else "_low"
  if state.kind=="carnivore" and Bank.available("minor","Carnivore"..suffix) then
   state.rig=makeCarnivore(m,high,function(name,parent) return Bank.clone("minor","Carnivore"..suffix,name,CFrame.identity,parent,false) end)
  elseif state.kind=="slime" and Bank.available("minor","Slime"..suffix) then
   local p,offset=Bank.clone("minor","Slime"..suffix,"Root",CFrame.identity,m,false)
   if p then
    p.Color=Color3.fromHex("#75a84b"):Lerp(Color3.fromHex("#98bc5d"),state.variant*.65)
    state.rig={baked=true,gel=p,restSize=p.Size,offset=offset}
   end
  else state.rig=Baked.make(m,state.kind,state.variant,high,part) end
 end
 if not state.rig then
 state.rig=if state.kind=="carnivore" then makeCarnivore(m,high) elseif state.kind=="cave_slime" or state.kind=="abyss_slime" then makeUndergroundSlime(m,state.kind,state.model:GetAttribute("ContainedOre")) elseif state.kind=="slime" then makeSlime(m,state.variant,high) elseif state.kind=="boar" then makeBoar(m,state.variant,high) elseif state.kind=="skeleton" or state.kind=="frozen_skeleton" then makeSkeleton(m,state.kind=="frozen_skeleton",skeletonTemplate) elseif state.kind=="penguin" then makePenguin(m,state.variant,high) else makeHare(m,state.variant,high)
 end
 if item then Cosmetics.paint(m,item); Cosmetics.decorate(m,item,state.rig) end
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
 if root and (native[kind] or kind=="carnivore" or kind=="cave_slime" or kind=="abyss_slime" or kind=="slime" or kind=="hare" or kind=="boar" or kind=="skeleton" or kind=="frozen_skeleton" or kind=="penguin") then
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
 burstBudget=if lowBudget then 2 else 5
 -- Only nearest visible creatures get full original tessellation. Remote creatures keep simplified facets.
 if os.clock()-lastLOD>.3 then
  lastLOD=os.clock()
  if lastLOD-lastScan>1 then lastScan=lastLOD; for _,m in ipairs(folder:GetChildren()) do add(m) end end
  local ranked={}
  for _,e in pairs(states) do if e.root.Parent then table.insert(ranked,{e=e,d=(e.root.Position-camera.CFrame.Position).Magnitude}) end end
  table.sort(ranked,function(a,b) return a.d<b.d end)
  local made,hareRank=0,0
  for i,r in ipairs(ranked) do
   local high=i<=(if lowBudget then 3 else 4) and r.d<55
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
   local bakedUpgrade=r.e.rig and not r.e.rig.baked and not r.e.skin and not r.e.model:GetAttribute("SoulAlly") and (r.e.model:GetAttribute("AllyScale") or 1)==1 and (Baked.available(r.e.kind,r.e.variant,high) or (r.e.kind=="slime" and Bank.available("minor","Slime"..(if high then "_high" else "_low"))) or (r.e.kind=="carnivore" and Bank.available("minor","Carnivore"..(if high then "_high" else "_low"))))
   local upgrade=bakedUpgrade or (r.e.kind=="skeleton" or r.e.kind=="frozen_skeleton") and r.e.rig and not r.e.rig.official and skeletonTemplate~=nil
   if r.d>145 then if r.e.art then destroy(r.e) end
   elseif made<2 and (not r.e.art or upgrade or changeLOD or (function() local item=Selection.creature(r.e.model,r.e.kind); return r.e.skin~=(item and item.id) end)()) then build(r.e,high); made+=1 end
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
  local period=if behind then (if lowBudget then .14 else .1) elseif not e.near then (if lowBudget then .1 else .065) elseif e.distance>40 then .032 else 0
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
  if rig.draw then rig.draw(e,base,motion,now)
  elseif e.kind=="carnivore" then animateCarnivore(e,rig,motion,dt,now); if rig.baked then Baked.pose(rig) end
  elseif e.kind=="cave_slime" or e.kind=="abyss_slime" then animateUnderground(e,rig,base,motion,dt,now)
  elseif e.kind=="slime" then
   local scale=gelScale(e,base,motion,dt,now)*(e.visualScale or 1)
   if rig.gel then
    local rot=rig.offset.Rotation
    rig.gel.Size=rig.restSize*Vector3.new((rot.RightVector*scale).Magnitude,(rot.UpVector*scale).Magnitude,(rot.LookVector*scale).Magnitude)
    rig.gel.CFrame=base*CFrame.new(rig.offset.Position*scale)*rot
   else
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
   end
  elseif e.kind=="boar" then animateBoar(e,rig,base,motion,dt,now); if rig.baked then Baked.pose(rig) end
  elseif e.kind=="skeleton" or e.kind=="frozen_skeleton" then animateSkeleton(e,rig,base,motion,dt,now)
  elseif e.kind=="penguin" then animatePenguin(e,rig,base,motion,dt,now); if rig.baked then Baked.pose(rig) end
  else animateHare(e,rig,base,motion,dt,now) end
  if e.visualScale and e.visualScale~=1 and e.kind~="slime" and e.kind~="cave_slime" and e.kind~="abyss_slime" then
   -- Group roots use the original animation poses; the model scale handles welded geometry.
   for _,part in ipairs(e.art:GetDescendants()) do if part:IsA("BasePart") and part.Anchored then local localPose=base:ToObjectSpace(part.CFrame); part.CFrame=base*CFrame.new(localPose.Position*e.visualScale)*localPose.Rotation end end
  end
 end
end)



