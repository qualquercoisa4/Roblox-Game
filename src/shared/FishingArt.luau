local RS=game.ReplicatedStorage
local G=require(RS:WaitForChild("FacetedGeometry"))
local Items=require(RS:WaitForChild("Items"))
local Rules=require(RS:WaitForChild("FishingRules"))
local Art={}
local V,C,hex=Vector3.new,CFrame.new,Color3.fromHex
local gold,ink,pearl=hex("F6BD59"),hex("202336"),hex("E5FAFF")
local function piece(m,name,size,cf,color,mat)
 local p=Instance.new("Part")
 p.Name=name; p.Size=size; p.CFrame=cf; p.Color=color; p.Material=mat or Enum.Material.SmoothPlastic
 p.Anchored=true; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.CastShadow=false
 p.Parent=m
 return p
end
local function link(m,a,b,r,color)
 return piece(m,"Binding",V(r,r,(a-b).Magnitude+.015),CFrame.lookAt((a+b)*.5,b),color)
end

-- Longitudinal sections: half length, back, belly, beam, shoulder X,
-- muzzle height, caudal fin reach/spread/notch, anatomical feature.
local profiles={
 forest={
  {.69,.22,.18,.15,-.12,.04,.44,.29,.16,"flash"},
  {.78,.48,.34,.29,-.22,-.14,.43,.36,.33,"barbel"},
  {.85,.34,.28,.24,-.13,.03,.53,.43,.21,"razor"},
  {.88,.37,.24,.23,-.34,.10,.72,.40,.34,"dragon"}},
 beach={
  {.81,.17,.15,.13,.04,0,.36,.22,.18,"shoal"},
  {.88,.36,.33,.27,-.22,0,.34,.54,.11,"finlets"},
  {.82,.23,.19,.16,-.19,.04,.49,.44,.13,"sword"},
  {.61,.52,.44,.18,-.15,0,.84,.54,.64,"royal"}},
 desert={
  {.55,.32,.27,.22,.04,.05,.38,.27,.32,"sail"},
  {.84,.22,.27,.32,-.42,-.04,.44,.24,.41,"sand"},
  {.63,.45,.43,.33,-.04,.09,.69,.38,.46,"veil"},
  {.59,.49,.45,.19,0,0,.45,.39,.25,"sun"}},
 snow={
  {.82,.26,.24,.21,-.08,0,.34,.27,.29,"freckle"},
  {.86,.41,.24,.23,-.11,-.08,.43,.28,.22,"hook"},
  {.71,.35,.27,.19,.02,.04,.58,.42,.25,"quartz"},
  {.80,.43,.31,.28,-.31,-.03,.63,.50,.12,"glacier"}},
 jungle={
  {.57,.44,.37,.24,-.21,.01,.38,.33,.23,"fang"},
  {.79,.37,.29,.24,-.28,.08,.42,.31,.37,"perch"},
  {1.19,.16,.14,.15,-.61,.02,.34,.13,.30,"volt"},
  {.87,.29,.24,.36,-.47,.01,.57,.34,.43,"mantis"}},
 cave={
  {.66,.25,.24,.18,-.07,-.03,.41,.26,.24,"blind"},
  {.82,.29,.17,.30,-.43,-.08,.49,.35,.21,"pale"},
  {.64,.36,.38,.26,-.32,.10,.40,.27,.34,"lure"},
  {.78,.31,.21,.14,-.33,.09,.87,.34,.68,"phantom"}},
 grotto={
  {.54,.33,.22,.14,-.03,.01,.45,.36,.14,"leaf"},
  {.76,.28,.24,.28,-.29,-.10,.55,.39,.27,"jade"},
  {1.12,.21,.13,.13,-.63,.04,.42,.21,.23,"ribbon"},
  {.73,.45,.34,.33,-.34,.02,.56,.45,.36,"guardian"}},
}
local function fish(m,d,mounted)
 -- The plaque is the XY midplane. Keep only the exposed (+Z) flank.
 local flanks=if mounted then {1} else {-1,1}
 local tier=d.tierFish
 local raw=d.cooksTo~=nil
 local zone=d.model:match("^fish_(%a+)_")
 local l,back,belly,w,shoulder,jaw,reach,spread,notch,k=table.unpack(profiles[zone][tier])
 local body,fin=hex(d.fish[2]),hex(d.fish[3])
 if not raw then body=body:Lerp(hex("C76B32"),.74); fin=fin:Lerp(hex("813517"),.79) end
 local pale=body:Lerp(if raw then pearl else gold,.64)
 local bright=fin:Lerp(pearl,.39)
 local glow=if raw and tier>=3 then Enum.Material.Neon else Enum.Material.SmoothPlastic
 local root=piece(m,"Spine",V(.05,.05,.05),C(),body)
 root.Transparency=1; m.PrimaryPart=root
 local eel=k=="volt" or k=="ribbon"
 local tailY=if k=="ribbon" then .21 elseif k=="volt" then -.14 else 0
 local prev
 local function ring(x,y,u,b,z)
  local nextRing={V(x,y+u,0),V(x,y,z),V(x,y-b,0),V(x,y,-z)}
  if prev then
   for i=1,(if mounted then 2 else 4) do
    local j=i%4+1
    local shade=if i==2 or i==3 then pale else body
    G.triangle(m,prev[i],prev[j],nextRing[i],shade)
    G.triangle(m,prev[j],nextRing[j],nextRing[i],shade:Lerp(body,.32))
   end
  end
  prev=nextRing
 end
 ring(-l,jaw,0,0,0)
 local snout=({barbel=.53,sand=.62,pale=.49,jade=.66,fang=.86,hook=.48,lure=.82,glacier=.6,
  mantis=.59,guardian=.76,dragon=.41,veil=.6,volt=.69,ribbon=.46,blind=.52,perch=.51})[k]
 if snout then
  ring(-l+(l+shoulder)*.23,jaw*.62,back*snout,belly*snout,w*.64)
 end
 ring(shoulder,0,back,belly,w)
 ring(.18*l,if eel then -tailY*.38 else 0,back*.87,belly*.86,w*.94)
 ring(l*.78,tailY,.09,.08,w*.36)
 ring(l*.92,tailY,0,0,0)
 local fan=Instance.new("Model"); fan.Name="Tail"; fan.Parent=m
 local pivot=V(l*.78,tailY,0)
 fan.WorldPivot=C(pivot)
 local function ray(a,b,r,col)
  local p=link(m,a,b,r,col)
  if col==bright then p.Material=glow end
 end
 local function blade(x,y,tx,ty,width)
  local a,b,c=V(x,y,0),V(tx,ty,0),V(x+width,y,0)
  local mid=(a+c)*.5+V(0,0,.024)
  G.triangle(m,a,b,mid,fin); G.triangle(m,mid,b,c,bright)
 end
 for _,side in ipairs({-1,1}) do
  local round=k=="sand" or k=="barbel" or k=="perch" or k=="volt" or k=="lure"
  local tip=pivot+V(if round then reach*.68 else reach,side*spread,0)
  if round then
   G.triangle(fan,tip,pivot+V(notch,0,0),pivot+V(reach,side*spread*.57,0),fin)
  end
  local inner=pivot+V(notch,0,0)
  local ridge=pivot+V(reach*.64,side*spread*.25,if mounted then .035 else .035*side)
  G.triangle(fan,pivot,tip,ridge,fin); G.triangle(fan,ridge,tip,inner,bright)
  G.triangle(fan,pivot,ridge,inner,body)
  -- Both lobes of the tail belong to the silhouette.
  if mounted and side<0 then continue end
  local z=side*w
  local eye=V(shoulder-(l+shoulder)*.23,back*.17,z*(if snout then .74 else .63))
  if k~="blind" then
   piece(m,"Iris",V(.128,.121,.06),C(eye),if tier==4 then gold else pearl)
   piece(m,"Pupil",V(.073,.082,.045),C(eye+V(-.013,.005,.028*side)),ink)
  end
  local wide=k=="mantis" or k=="phantom"
  G.triangle(m,V(shoulder,0,z),V(if wide then .65 else .18,-belly*1.12,z*(if wide then 3 else 1.4)),V(.08,0,z*.94),fin)
  if k=="sand" or k=="pale" or k=="jade" or k=="barbel" or k=="dragon" then
   local a=V(-l+.04,jaw,.036*side)
   local b=a+V(-.24,if k=="dragon" then .16 else -.09,z)
   ray(a,b,.027,bright)
   if k~="barbel" then ray(b,b+V(if k=="sand" then -.23 else .31,if k=="dragon" then .23 else -.23,z),.023,bright) end
  end
  if snout then
   ray(V(-l,jaw,0),V(-l+(l+shoulder)*.27,jaw*.6-.025,z*.63),.026,ink)
  end
  if k=="fang" or k=="hook" then
   ray(V(-l,jaw,0),V(-l-.09,jaw+.11,z*.24),.066,pale)
   if k=="fang" then
    for i=0,2 do blade(-l+i*.055,.014,-l+i*.055,-.124,.055) end
   end
  end
  if k=="phantom" or k=="veil" or k=="royal" then
   local drop=if k=="phantom" then -.65 else -.48
   G.triangle(fan,pivot,pivot+V(reach*.64,drop,z),pivot+V(reach*1.26,drop*.7,z),pale)
   G.triangle(m,V(shoulder,0,z),V(.38,drop,z*1.44),V(.67,drop*.79,z),bright)
  end
  local count=if k=="freckle" then 7 elseif k=="perch" then 4 else tier+1
  for i=1,count do
   local u=(i-1)/count
   local x=shoulder+u*(l*.47-shoulder)
   local y=if k=="freckle" then .07*(i%2) else 0
   local stripe=k=="perch" or k=="jade" or k=="sail" or not raw
   local pos=C(x,y,z*(.98-.4*math.max(0,x/l-.18)*2-y/back))
   piece(m,"Mark",V(if stripe then .068 else .052,if stripe then back*.9 else .052,.036),pos*CFrame.Angles(0,0,if stripe then -.35 else .78),if raw then bright else hex("70331E"),glow)
  end
 end
 if k=="sun" then
  for i=0,13 do
   local a=i*math.pi/7
   local v=V(math.cos(a),math.sin(a),0)
   G.triangle(m,v*.32,v*(.64+.17*(i%2)),v*.34+V(-v.Y,v.X,0)*.18,if i%2==0 then bright else fin)
  end
 elseif k=="glacier" or k=="quartz" then
  for i=0,4 do
   local x=-.46+i*.19
   blade(x,.17,x+.15,(if k=="glacier" then .88 else .63)-.12*(i%2)-i*.046,.23)
   if k=="glacier" then blade(x,-.14,x+.24,-.47+i*.04,.18) end
  end
 elseif k=="dragon" or k=="guardian" then
  for _,s in ipairs(flanks) do
   local a=V(shoulder,back*.58,s*w*.35)
   local b=a+V(-.16,.24,s*.19)
   ray(a,b,.068,fin); ray(b,b+V(.27,.23,s*.07),.048,bright)
   if k=="dragon" then ray(b,b+V(-.14,.16,0),.04,bright)
   else G.triangle(m,a,b,V(.29,.19,s*.52),bright) end
  end
  for i=0,3 do blade(-.31+i*.19,.14,.1+i*.18,back+.24-.06*i,.22) end
 elseif k=="lure" then
  ray(V(-.31,.29,0),V(-.56,.64,0),.037,fin)
  ray(V(-.56,.64,0),V(-.89,.37,0),.034,bright)
  piece(m,"Beacon",V(.16,.17,.16),C(-.89,.37,0)*CFrame.Angles(0,0,.78),bright,glow)
 elseif k=="royal" then
  for i=-2,2 do blade(i*.14-.11,.29,i*.22,.92-.13*math.abs(i),.18) end
  blade(-.21,-.23,.42,-.86,.43)
 elseif k=="mantis" then
  for _,s in ipairs(flanks) do
   for i=0,3 do
    G.triangle(m,V(-.46+i*.18,.08,s*.21),V(.05+i*.25,.48-i*.1,s*(.76-i*.07)),V(-.25+i*.18,0,s*.27),if i%2==0 then bright else fin)
   end
  end
 elseif eel then
  for i=0,6 do
   local x=-.68+i*.21
   local y=if k=="volt" then .04 else -.02
   blade(x,y,x+.24,y+(if k=="volt" then .33-.14*(i%2) else .29+.12*math.cos(i)),.23)
  end
 elseif k=="phantom" then
  blade(-.39,.18,.88,.54,.53); blade(-.29,.12,.98,.32,.41)
 elseif k=="finlets" or k=="razor" or k=="perch" then
  blade(-.31,.19,.06,back+.29,.36)
  for i=0,3 do
   local x=.04+i*.13
   blade(x,.10,x+.16,back+.09-i*.05,.14)
   if k=="finlets" then blade(x,-.09,x+.16,-.39+i*.059,.13) end
  end
 else
  if k=="sword" then ray(V(-l+.05,jaw,0),V(-l-.73,jaw+.06,0),.058,bright) end
  local peak=({sword=.71,sail=.64,leaf=.56,pale=.54,hook=.49,veil=.61})[k] or back+.15
  blade(shoulder,.12,if k=="leaf" then .51 else .19,peak,.53)
  if k=="leaf" or k=="shoal" then blade(-.13,-.09,.37,-peak*.83,.29) end
 end
end

-- Keep the display silhouette and palm anchors in the same coordinate system.
local scales={1,1.95,2.75,4.15}
function Art.scale(d)
 local form=d.fish[4]
 return scales[d.tierFish]*(if form=="eel" then .85 elseif form=="sword" then .78 else 1)
end
local function trophy(m,d)
 local tier=d.tierFish
 local s=Art.scale(d)
 local zone=d.model:match("^fish_(%a+)_")
 local h=profiles[zone][tier][3]*2
 local fin=hex(d.fish[3])
 local shine=fin:Lerp(pearl,.45)
 m:ScaleTo(s)
 local span=math.min(1.16,.41*s)
 for _,side in ipairs({-1,1}) do
  local a=Instance.new("Attachment")
  a.Name=if side==1 then "PalmR" else "PalmL"
  a.Position=V(side*span,-h*s*.38,-.07*s)
  a.Parent=m.PrimaryPart
 end
 if not d.cooksTo then return end
 local glints=Instance.new("ParticleEmitter")
 glints.Name="PearlDust"; glints.Texture="rbxasset://textures/particles/sparkles_main.dds"
 glints.Color=ColorSequence.new(shine,fin)
 glints.LightEmission=.85; glints.Rate=({0,2,6,12})[tier]
 glints.Lifetime=NumberRange.new(.55,1.15); glints.Speed=NumberRange.new(.35,1)
 glints.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.42,.12*tier),NumberSequenceKeypoint.new(1,0)})
 glints.RotSpeed=NumberRange.new(-55,55)
 local volume=m.PrimaryPart
 volume.Size=V(s*1.5,h*s*.8,s*.51)
 glints.Parent=volume
 if tier==4 then
  local light=Instance.new("PointLight")
  light.Color=fin; light.Range=6; light.Brightness=.48; light.Parent=volume
 end
end
Art.trophy=trophy

local variants={
 vine_trident={"bee_scroll","163A61","59E2FA"},
 fossil_maul={"abissalite_maul","805338","E7D3A4"},
 piranha_daggers={"iron_daggers","9B3038","F9E9D5"},
 glacial_bow={"wood_bow","2865AD","93F8FF"},
 glow_staff={"ruby_staff","3F499C","4BFFEC"},
}
function Art.make(kind,icon,make)
 local d=Items.Definitions[kind]
 if not d or not (d.rod or d.fish or d.bait or Rules.weapons[kind]) then return end
 local variant=variants[kind]
 if variant then
  local m=make(variant[1],icon); m.Name=kind
  for _,p in ipairs(m:GetDescendants()) do
   if p:IsA("BasePart") then
    local bright=p.Material==Enum.Material.Neon or p.Color.G>.56 or p.Name=="ReinforcedTip"
    p.Color=hex(variant[if bright then 3 else 2])
    if kind=="vine_trident" then
     if p.Name=="Pages" then p.Color=hex("E4C994")
     elseif p.Name=="Binding" then p.Color=hex("B68943")
     elseif p.Name=="Rune" then p.Size*=V(.86,.98,1); p.CFrame*=CFrame.Angles(0,0,math.sign(p.Position.X)*.32) end
    end
    if p.Name=="BowLimb" then p.Material=Enum.Material.Glass end
    if p.Name=="DaggerBlade" then
     for i=1,3 do piece(m,"Fang",V(.21,.21,.09),p.CFrame*C(.15,.47-i*.23,0)*CFrame.Angles(0,0,.78),pearl) end
    end
   end
  end
  return m
 end
 local m=Instance.new("Model"); m.Name=kind
 if d.fish then fish(m,d)
 elseif d.bait then
  local col=hex(({"EF6358","85DF43","BE69FF"})[d.bait])
  for i=0,7 do
   local p=piece(m,"Bait",V(.24,.23,.24),C((i-3)*.18,math.sin(i*.94)*.24,0)*CFrame.Angles(0,0,.7*math.cos(i*.94)),col:Lerp(pearl,i%2*.26))
   if i==3 then m.PrimaryPart=p end
  end
 elseif d.rod then
  local col=hex(({wood_rod="C38645",iron_rod="AEC4D5",abissalite_rod="9243EA"})[kind])
  local grip=piece(m,"Grip",V(.21,1.15,.21),C(),hex("523337"))
  m.PrimaryPart=grip
  for i=-2,2 do piece(m,"Wrap",V(.23,.045,.23),C(0,i*.22,0),gold) end
  local a=V(0,.54,0)
  for i=1,6 do
   local b=V(0,.54+i*.69,-.022*i*i)
   local r=.18-i*.019
   local shaft=link(m,a,b,r,col)
   local guide=piece(m,"Guide",V(r+.06,.085,r+.06),C(b),if i%2==0 then gold else ink)
   shaft:SetAttribute("RodJoint",i)
   guide:SetAttribute("RodJoint",i)
   if i==6 then
    local tip=Instance.new("Attachment"); tip.Name="LineTip"; tip.Parent=guide
   end
   a=b
  end
  for i=-1,1 do
   local p=piece(m,"Reel",V(.12,.43,.43),C(i*.11,.26,-.24),if i==0 then pearl else col,Enum.Material.Metal)
   p.Shape=Enum.PartType.Cylinder
  end
  local crank=link(m,V(.18,.26,-.24),V(.36,.41,-.24),.09,gold)
  crank.Name="ReelCrank"
  piece(m,"ReelCrank",V(.145,.12,.12),C(.4,.41,-.24),ink)
  if icon then link(m,a,a-V(0,1.7,0),.039,pearl); link(m,a-V(0,1.7,0),a-V(.22,1.51,0),.085,gold) end
 else
  local col=if kind=="vine_trident" then hex("42D381") elseif kind=="tide_trident" then hex("43BFFF") else pearl
  m.PrimaryPart=piece(m,"Haft",V(.16,5,.16),C(),hex("784637"))
  m.PrimaryPart.PivotOffset=C(0,-1.47,0)
  for i=1,4 do piece(m,"Collar",V(.23,.085,.23),C(0,1.5+i*.17,0),gold) end
  for i=-1,1 do
   if i~=0 and kind=="angler_spear" then continue end
   local b=V(i*.5,2.46,0)
   link(m,V(0,1.94,0),b,.16,col)
   link(m,b,b+V(0,.66,0),.14,col)
   piece(m,"Barb",V(.32,.32,.16),C(b+V(0,.74,0))*CFrame.Angles(0,0,.785),col,Enum.Material.Metal)
  end
 end
 return m
end
-- Fit the complete side profile, including asymmetric bills and tail streamers.
function Art.mount(parent,kind,origin)
 local def=Items.Definitions[kind]
 if not def or not def.mountedFish then return end
 local model=Instance.new("Model")
 model.Name=def.mountedFish
 fish(model,Items.Definitions[def.mountedFish],true)
 local size=require(RS:WaitForChild("BuildModels")).sizes[kind]
 local center,extent=model:GetBoundingBox()
 local scale=math.min((size.X-1.36)/extent.X,(size.Y-1)/extent.Y)
 model:ScaleTo(scale)
 -- Center only in the plane of the board. Z=0 must meet the wood.
 local face=parent:GetAttribute("PlaqueFace")
 model:PivotTo(origin*C(-center.X*scale,size.Y*.53-center.Y*scale,face))
 model.Parent=parent
 return model
end
return Art
