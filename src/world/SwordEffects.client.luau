local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local RS=game:GetService("ReplicatedStorage")
local Content=game:GetService("ContentProvider")
local Shards=require(RS:WaitForChild("LocalShards"))
local Gait=require(RS:WaitForChild("CharacterGait"))
local Food=require(RS:WaitForChild("FoodRules"))
local Gui=game:GetService("GuiService")
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local touch=game:GetService("UserInputService").TouchEnabled
local C,V=Color3.fromRGB,Vector3.new
local Items=require(RS:WaitForChild("Items"))
local event=RS:WaitForChild("SurvivalEvent")
local player=Players.LocalPlayer
local folder=Instance.new("Folder"); folder.Name="LocalCombatFX"; folder.Parent=workspace
local arcs,impacts,seen,tinted={},{},{},{}
local sounds={}
local function sound(id,volume,pitch)
 local s=Instance.new("Sound"); s.SoundId=id; s.Volume=volume; s.PlaybackSpeed=pitch; s.Parent=game:GetService("SoundService")
 table.insert(sounds,s); return s
end
local swish=sound("rbxassetid://7118966167",.21,1.22)
-- Owner-selected Creator Store impact, shared across all confirmed hits.
local slimeImpact=sound("rbxassetid://139520673393967",.42,1.08)
local bodyImpact=sound("rbxassetid://139520673393967",.40,1.06)
local heavyImpact=sound("rbxassetid://139520673393967",.42,1.12)
task.spawn(function() pcall(function() Content:PreloadAsync(sounds) end) end)
local function play(s) s.TimePosition=0; s:Play() end

local function part(name,isWedge)
 local p=Instance.new(if isWedge then "WedgePart" else "Part")
 p.Name=name
 p.Size=V(.1,.1,.1)
 p.Anchored=true
 p.CanCollide=false
 p.CanQuery=false
 p.CanTouch=false
 p.CastShadow=false
 p.Transparency=1
 p.Material=Enum.Material.Neon
 p.Parent=folder
 return p
end

-- All lists are bounded by concurrent visible actions. No waiting tasks
-- can turn a recycled effect off after a new swing or hit has taken its place.
local function acquire(list,limit,make)
 for _,e in ipairs(list) do if not e.active then return e end end
 if #list>=limit then return end
 local e=make()
 table.insert(list,e)
 return e
end

local ivory={C(186,219,168),C(255,246,218)}
local iron={C(119,178,218),C(234,252,255)}
local crystal={C(234,93,218),C(113,228,255)}
local sap={C(107,200,111),C(255,226,137)}
local frost={C(75,171,255),C(212,254,255)}
local lagoon={C(37,219,197),C(204,255,237)}
local amber={C(202,119,55),C(255,222,145)}
local palettes={
 piranha_daggers={C(232,50,62),C(255,201,159)},
 angler_spear=amber,tide_trident=frost,vine_trident={C(56,198,121),C(221,255,157)},
 sword=ivory, stone_sword={C(175,188,168),C(255,229,192)}, iron_sword=iron, iron_daggers=iron, bone_daggers=iron, ruby_daggers={C(255,78,116),C(255,190,206)},
 abissalite_sword=crystal, ancestral_sword=sap, wooden_stakes=sap,
}

-- Two untextured strokes share a cubic arc. The lead follows the timed
-- contact, and the tail samples the same curve a fraction of a second later.
local function makeArc()
 local node=part("Sweep")
 local a,b=Instance.new("Attachment"),Instance.new("Attachment")
 a.Parent=node
 b.Parent=node
 local function stroke(soft)
  local beam=Instance.new("Beam")
  beam.Attachment0=a
  beam.Attachment1=b
  beam.Enabled=false
  beam.FaceCamera=true
  beam.LightEmission=if soft then .55 else .85
  beam.LightInfluence=0
  beam.Segments=if touch then 8 else 12
  beam.ZOffset=if soft then 0 else .012
  beam.Transparency=NumberSequence.new({
   NumberSequenceKeypoint.new(0,1),
   NumberSequenceKeypoint.new(.35,if soft then .78 else .35),
   NumberSequenceKeypoint.new(.82,if soft then .49 else .08),
   NumberSequenceKeypoint.new(1,1),
  })
  beam.Parent=node
  return beam
 end
 local forks={}
 for _,side in ipairs({-1,1}) do
  local beam=stroke(false)
  local from,to=Instance.new("Attachment",node),Instance.new("Attachment",node)
  beam.Attachment0=from; beam.Attachment1=to
  table.insert(forks,{beam=beam,from=from,to=to,side=side})
 end
 return {node=node,a=a,b=b,wash=stroke(true),edge=stroke(false),forks=forks}
end

local function rubySparks(hr,direction,side)
 -- Local cosmetics on every swing, including misses. No damage or remotes.
 local dir=Vector3.new(direction.X,0,direction.Z)
 if dir.Magnitude<.01 then return end
 dir=dir.Unit
 local across=Vector3.new(-dir.Z,0,dir.X)
 local center=hr.Position+V(0,1.15,0)+dir*1.45+across*(side or 1)*.35
 for i=1,5 do
  local spark=part("RubySwingSpark",true)
  local position=center+across*(i-3)*.20+V(0,math.sin(i*1.8)*.24,0)
  spark.CFrame=CFrame.lookAt(position,position+dir)*CFrame.Angles(0,0,i*.45)
  spark.Color=if i%2==0 then C(255,92,139) else C(255,190,218)
  spark.Size=V(.12,.19,.39); spark.Transparency=.12
  local goal=spark.CFrame+dir*.65+across*((i-3)*.20)+V(0,.12,0)
  Tween:Create(spark,TweenInfo.new(.22,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{CFrame=goal,Size=V(.04,.06,.09),Transparency=1}):Play()
  Debris:AddItem(spark,.27)
 end
end
local function slash(c,hr,held,def,start,aim,side,distance)
 local own=c==player.Character
 if own then play(swish) end
 if c:GetAttribute("WildsStealth") then return end
 local e=acquire(arcs,5,makeArc)
 if not e then return end
 local flat=if typeof(aim)=="Vector3" then aim else hr.CFrame.LookVector
 flat=V(flat.X,0,flat.Z)
 if flat.Magnitude<.01 then return end
 e.root=hr
 e.held=held
 e.dir=flat.Unit
 e.side=side or 1
 e.first=own and distance<5.5
 e.dual=def.dual
 e.thrustReach=def.reach or 7.7
 e.thrust=def.model=="angler_spear" or def.model=="tide_trident" or def.model=="vine_trident"
 e.fork=e.thrust and def.model~="angler_spear"
 e.piranha=def.model=="piranha_daggers"
 e.dagger=e.piranha or def.model=="iron_daggers" or def.model=="bone_daggers" or def.model=="ruby_daggers"
 e.impact=def.impact or .12
 e.duration=math.max(e.impact+.06,Items.meleeInterval(def)*.92)
 e.contact=start+e.impact
 e.pre=e.impact*.57
 e.post=math.min(e.duration-e.impact,e.pre*.70)
 e.mid=Gait.cut(e.impact,e.impact,e.duration)
 e.tail=if e.piranha then .145 elseif def.model=="ruby_daggers" then .13 elseif e.dagger then .105 elseif def.dual then .08 elseif def.model=="abissalite_sword" then .105 else .135
 e.radius=(if e.first then 1.65 elseif def.dual then 3.15 else 4.5)
 e.width=(if e.piranha then .48 elseif def.model=="ruby_daggers" then .52 elseif def.dual then .32 else .66)*(if e.first then .55 else 1)
 local palette=palettes[def.model]
 e.wash.Color=ColorSequence.new(palette[1],palette[2])
 e.edge.Color=ColorSequence.new(palette[2],C(255,255,242))
 for _,f in ipairs(e.forks) do
  f.beam.Color=if e.piranha then ColorSequence.new(palette[1],palette[2]) else e.edge.Color
  f.beam.CurveSize0=0; f.beam.CurveSize1=0
 end
 if def.model=="ruby_daggers" then rubySparks(hr,e.dir,e.side) end
 e.active=true
end

local function positionOnArc(e,t)
 return Gait.cut(e.impact+t,e.impact,e.duration)
end

local function sweepPoint(angle,radius,side)
 local sin,cos=math.sin(angle),math.cos(angle)
 return CFrame.fromMatrix(V(sin*radius,0,-cos*radius),V(-side*cos,0,-side*sin),Vector3.yAxis)
end

local function updateArc(e,now,camera)
 local t=now-e.contact
 local c=e.root.Parent
 if t>=e.post+e.tail or not camera or not c or e.held.Parent~=c or c:GetAttribute("WildsStealth") then
  e.wash.Enabled=false
  e.edge.Enabled=false
  for _,f in ipairs(e.forks) do f.beam.Enabled=false end
  e.root,e.held,e.active=nil,nil,false
  return
 end
 if t<=-e.pre then return end
 local front=positionOnArc(e,t)
 local back=positionOnArc(e,t-e.tail)
 local span=if e.dagger then 2.50 elseif e.dual then 1.76 else 2.72
 local a,b=(e.mid-back)*span*e.side,(e.mid-front)*span*e.side
 if e.first then
  e.node.CFrame=camera.CFrame*CFrame.new(.12*e.side,-.68,-1.8)*CFrame.Angles(.19,0,.40*e.side)
 else
  local at=e.root.Position+V(0,if e.dagger then .88 elseif e.dual then .53 else 1.23,0)+e.dir*.55
  e.node.CFrame=CFrame.lookAt(at,at+e.dir)*CFrame.Angles(.14,0,(if e.dagger then .29 elseif e.dual then .48 elseif e.side==1 then .38 else .13)*e.side)
 end
 local curve=0
 if e.thrust then
  -- Follow the forward thrust. Only tridents leave a pair of shorter outside streaks.
  local length=if e.first then 2.9 else e.thrustReach
  e.node.CFrame=if e.first then camera.CFrame*CFrame.new(.3,-.42,-1)
   else CFrame.lookAt(e.root.Position+V(0,.33,0),e.root.Position+V(0,.33,0)+e.dir)
  local function point(progress,x)
   return CFrame.new(x,.22*(1-progress),-length*(.24+.76*progress))
  end
  e.a.CFrame=point(back,0); e.b.CFrame=point(front,0)
  if e.fork and not Gui.ReducedMotionEnabled then
   for _,f in ipairs(e.forks) do
    local x=f.side*(if e.first then .19 else .47)
    f.from.CFrame=point(back,x*.55); f.to.CFrame=point(front*.94,x)
    f.beam.Width0=.014; f.beam.Width1=.135*(front-back)
    f.beam.Enabled=true
   end
  end
 else
  e.a.CFrame=sweepPoint(a,e.radius,e.side)
  e.b.CFrame=sweepPoint(b,e.radius,e.side)
  curve=(4/3)*e.radius*math.tan(math.abs(a-b)*.25)
  -- A shorter inner cut follows the piranha blade like a second tooth.
  if e.piranha and not Gui.ReducedMotionEnabled then
   local f=e.forks[1]
   local radius=e.radius*.83
   f.from.CFrame=sweepPoint(a,radius,e.side)
   f.to.CFrame=sweepPoint(a+(b-a)*.72,radius,e.side)
   local bend=(4/3)*radius*math.tan(math.abs(a-b)*.18)
   f.beam.CurveSize0=bend; f.beam.CurveSize1=bend
   f.beam.Width0=.01; f.beam.Width1=.1*(front-back)
   f.beam.Enabled=true
  end
 end
 local width=e.width*math.min(1,(front-back)*1.75)
 e.wash.CurveSize0=curve
 e.wash.CurveSize1=curve
 e.edge.CurveSize0=curve
 e.edge.CurveSize1=curve
 e.wash.Width0=width*.09
 e.wash.Width1=if e.thrust then width*.62 else width
 e.edge.Width0=width*.02
 e.edge.Width1=width*.24
 e.wash.Enabled=not Gui.ReducedMotionEnabled
 e.edge.Enabled=true
end

local goldBurst={colors={C(255,240,174),C(255,162,67)},size=V(.06,.22,1.12),speed=24,life=.19,rays=true,neon=true}
local silverBurst={colors={C(255,249,214),C(255,222,155)},size=V(.06,.16,.87),speed=21,life=.16,rays=true,neon=true}
local splashes={
 slime={C(192,255,136),C(94,198,111)}, cave_slime={C(140,209,255),C(139,154,248)},
 abyss_slime=crystal, forest_king=sap, frozen_skeleton=iron,
}
local function makeImpact()
 local node=part("Contact")
 local bill=Instance.new("BillboardGui")
 bill.Size=UDim2.fromOffset(110,42)
 bill.AlwaysOnTop=true
 bill.Adornee=node
 bill.MaxDistance=100
 bill.Enabled=false
 bill.Parent=node
 local label=Instance.new("TextLabel")
 label.Size=UDim2.fromScale(1,1)
 label.BackgroundTransparency=1
 label.TextStrokeColor3=C(44,32,22)
 label.Font=Enum.Font.GothamBold
 label.Parent=bill
 return {node=node,bill=bill,label=label}
end

local function hitFeedback(hit,own)
 local camera=workspace.CurrentCamera
 local at,amount,dead=hit.at,hit.amount,hit.dead
 if typeof(at)~="Vector3" or type(amount)~="number" or not camera or (camera.CFrame.Position-at).Magnitude>100 then return end
 local palette=splashes[hit.kind] or ivory
 Shards.emit(at,if dead then goldBurst else silverBurst,if dead then 9 else 6)
 Shards.emit(at,{colors=palette,size=V(.12,.16,.38),speed=9,gravity=35,life=.38,neon=true},if dead then 6 else 3)
 if not own then return end
 local e=acquire(impacts,12,makeImpact)
 if not e then return end
 e.active=true
 e.start=os.clock()
 e.node.Position=at
 e.label.Text="−"..string.format("%g",math.floor(amount*10+.5)/10)
 e.label.TextColor3=if dead then C(255,205,113) else C(255,245,223)
 e.size=if dead then 26 else 22
 e.life=if dead then .82 else .67
 e.slide=0
 -- Successive hits at one point rise in alternating lanes.
 for _,other in ipairs(impacts) do
  if other~=e and other.active and (other.node.Position-at).Magnitude<2.5 then
   e.slide=if other.slide>0 then -.88 else .88
   break
  end
 end
 e.bill.Enabled=true
end

local function updateImpact(e,clock)
 local t=(clock-e.start)/e.life
 if t>=1 then e.active=false; e.bill.Enabled=false; return end
 local rise=if Gui.ReducedMotionEnabled then 0 else 1-(1-t)^3
 local fade=math.clamp((t-.50)*2,0,1)
 local pop=if Gui.ReducedMotionEnabled then 0 else math.max(0,1-t*4)^2
 e.bill.StudsOffset=V(e.slide*(.55+.45*rise),1.45+rise*1.7,0)
 e.label.TextSize=math.round(e.size*(1+.29*pop))
 e.label.TextTransparency=fade
 e.label.TextStrokeTransparency=.08+.92*fade
end

-- The server broadcasts the center and start time. The rim follows the
-- expanding damage radius exactly. Secondary folds and dust are local only.
local waves={}
local segments=if touch then 12 else 18
local edgeFraction=math.sin(math.pi/segments)
local apothem=math.cos(math.pi/segments)
local function makeWave()
 local e={parts={},directions={},folds={},frames={}}
 for i=1,segments do
  local angle=i*math.pi*2/segments
  local normal=V(math.cos(angle),0,math.sin(angle))
  local function segment(fold)
   table.insert(e.parts,part(if fold then "PressureFold" else "PressureRim",fold))
   table.insert(e.directions,normal)
   table.insert(e.folds,fold)
  end
  segment(false)
  if i%2==0 then segment(true) end
 end
 return e
end

local function shockwave(center,stamp,ancestral,weapon)
 local camera=workspace.CurrentCamera
 if typeof(center)~="Vector3" or not camera or (center-camera.CFrame.Position).Magnitude>110 then return end
 local e=acquire(waves,5,makeWave)
 if not e then return end
 e.center=center
 e.start=if type(stamp)=="number" then stamp else workspace:GetServerTimeNow()
 e.active=true
 local palette=if weapon=="fossil_maul" then amber elseif ancestral then sap else crystal
 for i,p in ipairs(e.parts) do p.Color=palette[if e.folds[i] then 1 else 2] end
 Shards.emit(center,{colors=palette,size=V(.22,.44,1.04),neon=true,life=.58,gravity=70,speed=14},15,V(0,7,0))
end

local function updateWave(e,now)
 local t=math.max(0,(now-e.start)/Items.Maul.WaveTime)
 if t>=1.18 then
  for _,p in ipairs(e.parts) do p.Transparency=1 end
  e.active=false
  return
 end
 local radius=Items.Maul.DirectRadius+(Items.Maul.Radius-Items.Maul.DirectRadius)*math.min(t,1)
 local length=radius*edgeFraction*2
 local fade=math.max(0,(t-1)/.18)
 for i,p in ipairs(e.parts) do
  local dir=e.directions[i]
  local fold=e.folds[i]
  local at=e.center+dir*(radius*apothem-(if fold then .58 else 0))+V(0,.12,0)
  if fold then
   p.Size=V(.14,1.45-.62*t,length*.96)
   e.frames[i]=CFrame.fromMatrix(at,Vector3.yAxis,dir)
  else
   p.Size=V(.42-.19*t,.28-.1*t,length)
   e.frames[i]=CFrame.fromMatrix(at,dir,Vector3.yAxis)
  end
  local alpha=if fold then (if Gui.ReducedMotionEnabled then 1 else .26+.42*t) else .09+.30*t
  p.Transparency=alpha+(1-alpha)*fade
 end
 workspace:BulkMoveTo(e.parts,e.frames,Enum.BulkMoveMode.FireCFrameChanged)
end

local gui=Instance.new("ScreenGui")
gui.Name="CombatFeedback"
gui.ResetOnSpawn=false
gui.DisplayOrder=20
gui.Parent=player:WaitForChild("PlayerGui")
local marker=Instance.new("Frame")
marker.AnchorPoint=Vector2.new(.5,.5)
marker.Position=UDim2.fromScale(.5,.5)
marker.BackgroundTransparency=1
marker.Visible=false
marker.Parent=gui
local marks={}
for i=0,3 do
 local p=Instance.new("Frame")
 local a=math.pi*.25+i*math.pi*.5
 p.Size=UDim2.fromOffset(8,2)
 p.AnchorPoint=Vector2.new(.5,.5)
 p.Position=UDim2.fromScale(.5+math.cos(a)*.31,.5+math.sin(a)*.31)
 p.Rotation=math.deg(a)
 p.BorderSizePixel=0
 p.Parent=marker
 marks[i+1]=p
end
local markerAt=-10
event.OnClientEvent:Connect(function(kind,hits,attackerId,stamp,ancestral,weapon)
 if kind=="sfx" and hits=="heavy" then shockwave(attackerId,stamp,ancestral,weapon); return end
 if kind~="combatHits" or type(hits)~="table" then return end
 local own=attackerId==player.UserId
 local killed=false
 local primary=nil
 for _,h in ipairs(hits) do
  if h.dead then killed=true end
  if not primary or (h.dead and not primary.dead) or (h.dead==primary.dead and h.amount>primary.amount) then primary=h end
  hitFeedback(h,own)
 end
 if own and primary then
  -- One impact sound per confirmed sweep, even for multi-target damage.
  local impact=if primary.kind=="slime" then slimeImpact elseif killed then heavyImpact else bodyImpact
  impact.PlaybackSpeed=(if killed then .96 else 1.06)+math.random()*.10
  play(impact)
  markerAt=os.clock()
  for _,p in ipairs(marks) do
   p.BackgroundColor3=if killed then C(255,194,91) else C(255,247,220)
   p.Size=UDim2.fromOffset(if killed then 11 else 8,2)
  end
 end
end)

local function updateMarker(clock)
 local age=clock-markerAt
 marker.Visible=age<.21 and not player:GetAttribute("WildsMenuOpen") and not player:GetAttribute("WildsInventoryOpen") and not player:GetAttribute("WildsAchievementsOpen")
 if not marker.Visible then return end
 local size=if Gui.ReducedMotionEnabled then 30 else 27+18*math.max(0,1-age/.16)^2
 marker.Size=UDim2.fromOffset(size,size)
 for _,p in ipairs(marks) do p.BackgroundTransparency=math.clamp((age-.07)/.14,0,1) end
end

-- Flash at the moving visual socket, once per authored release. These are
-- casting cues only, independent from the server-confirmed hit effects.
local casts={
 glacial_bow={stamp="WildsBowAt",socket="NockedTip",colors=frost,small=true},
 glow_staff={stamp="WildsMagicAt",socket="RubyCore",delay=.1,colors=lagoon},
 fossil_maul={stamp="WildsMaulAt",socket="PressureCore",colors=amber},
 bee_scroll={stamp="WildsBeeCastAt",socket="AmberSeal",delay=.15,colors={C(255,176,42),C(255,247,152)}},
 autoseeder={stamp="WildsBeeCastAt",socket="SeedGem",delay=.15,colors=sap},
 ruby_staff={stamp="WildsMagicAt",socket="RubyCore",delay=.085,colors={C(255,85,143),C(255,212,220)}},
 rooter={stamp="WildsMagicAt",socket="ForestCrystal",delay=.085,colors=sap},
 tree_launcher={stamp="WildsCrossbowFireAt",socket="MuzzleRim",colors=sap},
 wood_crossbow={stamp="WildsCrossbowFireAt",socket="LoadedTip",colors=iron,small=true},
 wood_bow={stamp="WildsBowAt",socket="NockedTip",colors=ivory,small=true},
 abissalite_maul={stamp="WildsMaulAt",socket="PressureCore",colors=crystal},
}
local function cast(c,held,kind,state,now)
 local cue=casts[kind]
 if not cue then return end
 local stamp=c:GetAttribute(cue.stamp)
 if type(stamp)~="number" or state[cue.stamp]==stamp then return end
 local delay=cue.delay or 0
 if kind=="wood_bow" or kind=="glacial_bow" then delay=c:GetAttribute("WildsBowDuration") or Items.Bow.Draw
 elseif kind=="abissalite_maul" or kind=="fossil_maul" then delay=(c:GetAttribute("WildsMaulDuration") or Items.Maul.Windup)*.68 end
 local age=now-stamp-delay
 if age<0 then return end
 state[cue.stamp]=stamp
 if age>.24 or c:GetAttribute("WildsStealth") then return end
 local socket=held:FindFirstChild(cue.socket)
 local pos=if socket and socket:IsA("BasePart") then socket.Position else held:GetPivot().Position
 local colors=if kind~="glacial_bow" and cue.small and c:GetAttribute("WildsBowAmmo")=="arrow_abissalite" then crystal else cue.colors
 Shards.emit(pos,{colors=colors,size=V(.05,.12,.59),life=.21,speed=10,neon=true,rays=true},if cue.small then 4 else 7,nil,if cue.small then .62 else 1)
 if not cue.small then
  Shards.emit(pos,{colors=colors,size=V(.12,.15,.30),life=.48,speed=3,neon=true},5,V(0,2.5,0))
 end
end

local roasted,burnt=C(121,66,35),C(45,31,23)
local function cooking(held,elapsed,now)
 local meat=held:FindFirstChild("Meat") or held:FindFirstChild("Spine")
 if not meat or not meat:IsA("BasePart") then return end
 local e=tinted[meat]
 if not e then
  local steam=Instance.new("ParticleEmitter")
  steam.Name="CookingSteam"
  steam.Texture="rbxasset://textures/particles/smoke_main.dds"
  steam.Color=ColorSequence.new(C(255,238,202),C(163,156,144))
  steam.Lifetime=NumberRange.new(.42,.68)
  steam.Speed=NumberRange.new(.85,1.3)
  steam.Acceleration=V(.12,1.6,0)
  steam.SpreadAngle=Vector2.new(12,12)
  steam.RotSpeed=NumberRange.new(-40,40)
  steam.Size=NumberSequence.new(.14,.55)
  steam.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.29,.66),NumberSequenceKeypoint.new(1,1)})
  steam.Rate=0
  steam.Parent=meat
  e={original=meat.Color,steam=steam}
  tinted[meat]=e
 end
 e.updated=now
 local heat=math.clamp(elapsed/Food.Cook,0,1)
 local char=math.clamp((elapsed-Food.Cook)/(Food.Burn-Food.Cook),0,1)
 meat.Color=e.original:Lerp(roasted,heat):Lerp(burnt,char)
 e.steam.Rate=if Gui.ReducedMotionEnabled then 0 else 2+heat*3+char*6
end

local function observe(p,c,hr,held,now,distance)
 local own=p==player
 local state=seen[c]
 if not state then state={}; seen[c]=state end
 local kind=held:GetAttribute("Kind")
 if palettes[kind] then
  -- Local prediction owns its swing. A replicated timestamp must never
  -- restart it. Wait for the matching held model when characters stream in.
  local at=if own then c:GetAttribute("LocalSwordStart") else c:GetAttribute("WildsSwingAt")
  if type(at)=="number" and state.swing~=at and now-at>=0 and now-at<.30 and (own or c:GetAttribute("WildsSwingKind")=="sword") then
   local item=if own then c:GetAttribute("LocalSwordItem") else c:GetAttribute("WildsSwingItem")
   local def=item and Items.Definitions[item]
   if def and def.model==kind then
    state.swing=at
    local aim=if own then c:GetAttribute("LocalSwordAim") else c:GetAttribute("WildsSwingAim")
    local side=if own then c:GetAttribute("LocalSwordSide") else c:GetAttribute("WildsSwingSide")
    local activeHeld=if def.dual and side==-1 then c:FindFirstChild("WildsHeldLeft") or held else held
    slash(c,hr,activeHeld,def,at,aim,side,distance)
   end
  end
 elseif c:GetAttribute("WildsCooking") and not c:GetAttribute("WildsStealth") then
  local start=c:GetAttribute("WildsCookingAt")
  if type(start)=="number" then cooking(held,now-start,now) end
 else cast(c,held,kind,state,now) end
end

Run.RenderStepped:Connect(function()
 local now=workspace:GetServerTimeNow()
 local clock=os.clock()
 local camera=workspace.CurrentCamera
 if camera then
  for _,p in ipairs(Players:GetPlayers()) do
   local c=p.Character
   local hr=c and c:FindFirstChild("HumanoidRootPart")
   local held=c and c:FindFirstChild("WildsHeld")
   if hr and held then
    local distance=(hr.Position-camera.CFrame.Position).Magnitude
    if distance<90 then observe(p,c,hr,held,now,distance) end
   end
  end
 end
 for _,e in ipairs(arcs) do if e.active then updateArc(e,now,camera) end end
 for _,e in ipairs(waves) do if e.active then updateWave(e,now) end end
 for _,e in ipairs(impacts) do if e.active then updateImpact(e,clock) end end
 updateMarker(clock)
 for c in pairs(seen) do if not c.Parent then seen[c]=nil end end
 for meat,e in pairs(tinted) do
  if e.updated~=now then
   if meat.Parent then meat.Color=e.original end
   e.steam:Destroy()
   tinted[meat]=nil
  end
 end
end)

