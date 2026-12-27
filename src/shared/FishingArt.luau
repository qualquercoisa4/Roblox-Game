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

local function fish(m,d)
 local spec=d.fish
 local body=if d.cooksTo then hex(spec[2]) else hex("B95E2A")
 local fin=if d.cooksTo then hex(spec[3]) else hex("713720")
 local form=spec[4]
 local long=form=="eel"
 local h=if long then .37 elseif form=="tooth" then .95 else .69
 local length=if long then 2.3 else 1.6
 local tail=length*.44
 local nose=-length*.42
 local root=piece(m,"Spine",V(.05,.05,.05),C(),body)
 root.Transparency=1; m.PrimaryPart=root
 G.ellipsoid(m,C(),V(length,h,.52),body,6,3,.065)
 local fan=Instance.new("Model"); fan.Name="Tail"; fan.Parent=m
 for _,side in ipairs({-1,1}) do
  G.triangle(fan,V(tail-.18,0,0),V(tail+.56,side*h*.65,0),V(tail+.4,0,0),fin)
  G.triangle(fan,V(tail-.18,0,0),V(tail+.56,side*h*.65,0),V(tail+.4,0,.065*side),body)
  local z=side*.235
  G.triangle(m,V(-.25,-.03,z),V(.29,-h*.62,side*.36),V(.17,.04,z),fin)
  G.triangle(m,V(nose,.01,z*.56),V(.46,.02,z),V(0,-.11,z*1.08),body:Lerp(pearl,.56))
  if form~="blind" then
   piece(m,"Iris",V(.14,.14,.08),C(nose*.76,.07,z*.76),pearl)
   piece(m,"Eye",V(.085,.095,.085),C(nose*.78,.07,z*.84),ink)
  end
  if form=="cat" then link(m,V(nose,-.05,0),V(nose-.46,-.25,z*2),.028,pearl) end
  if form=="tooth" then G.triangle(m,V(nose,-.02,z*.53),V(nose+.09,-.02,z*.53),V(nose+.03,-.16,z*.57),pearl) end
  for i=1,3 do
   local x=(i-2)*.28
   local stripe=form=="bars" or not d.cooksTo
   piece(m,"Scale",V(.09,if stripe then h*.54 else .07,.05),C(x,.105,z)*CFrame.Angles(0,0,.29),fin,if form=="glow" or long then Enum.Material.Neon else nil)
  end
 end
 fan.WorldPivot=C(tail,0,0)
 if form=="sword" then link(m,V(nose,0,0),V(nose-.85,.03,0),.074,fin) end
 for i=1,if form=="crest" then 4 else 1 do
  local x=(i-1)*.20
  G.triangle(m,V(x-.32,h*.33,0),V(x+.09,h*(.87-i*.054),0),V(x+.28,h*.33,0),fin)
 end
end

-- Keep the display silhouette and palm anchors in the same coordinate system.
local scales={1,1.95,2.75,4.15}
local function trophy(m,d)
 local tier=d.tierFish
 local s=scales[tier]
 local zone=d.model:match("^fish_(%a+)_")
 local form=d.fish[4]
 local slim=form=="eel"
 if slim then s*=.85 elseif form=="sword" then s*=.78 end
 local h=if slim then .37 else .69
 local body,fin=hex(d.fish[2]),hex(d.fish[3])
 local shine=fin:Lerp(pearl,.45)
 local accent=if tier==4 then fin else body:Lerp(pearl,.66)
 local tail=m.Tail
 local base=if slim then 1.01 else .704
 for _,side in ipairs({-1,1}) do
  -- Forked tail with a contrasting leading edge.
  local tip=V(base+.58+.09*tier,side*h*(.58+.1*tier),0)
  G.triangle(tail,V(base-.06,0,0),tip,V(base+.47,side*.05,0),fin)
  G.triangle(tail,V(base-.06,0,0),tip,V(base+.37,side*h*.38,.018*side),shine)
  local z=.23*side
  local cheek=if slim then -.63 else -.43
  G.triangle(m,V(cheek,.11,z*.86),V(cheek+.11,-.04,z),V(cheek,-h*.27,z*.77),accent)
  G.triangle(m,V(-.23,0,z),V(.32,-h*.62,side*.36),V(.11,-.04,z*1.22),shine)
  for i=1,tier do
   local x=(i-1)*.15-.13
   local y=h*(.01-.08*math.sin(i*1.4))
   local p=C(x,y,z*(1.05-x*x))*CFrame.Angles(0,0,.785)
   piece(m,"Opal",V(.065,.065,.035),p,accent,if tier>=3 then Enum.Material.Neon else Enum.Material.Metal)
  end
 end
 if tier>=3 then
  -- Ice spires, sun rays, long spectral streamers and swept royal sails.
  local rays=({snow=5,desert=7,cave=3,beach=4,jungle=4,forest=3,grotto=5})[zone]
  local sweep=({snow=.09,desert=.02,cave=.69,beach=.39,jungle=.32,forest=.48,grotto=.19})[zone]
  for i=1,rays do
   local u=(i-1)/(rays-1)
   local x=-.39+.78*u
   local height=.56+.46*math.sin(math.pi*(u+.13))
   if zone=="snow" or zone=="grotto" then height+=.17*(i%2) end
   local a=V(x,h*.32,0)
   local tip=V(x+sweep+(u-.5)*.23,h*height,0)
   local mid=V(x+.15,h*.52,.015)
   G.triangle(m,a,tip,mid,fin)
   G.triangle(m,mid,tip,V(x+.27,h*.23,0),body:Lerp(fin,.51))
   link(m,a,tip,.018,shine).Material=Enum.Material.Neon
  end
 end
 m:ScaleTo(s)
 local span=math.min(1.16,.41*s)
 for _,side in ipairs({-1,1}) do
  local a=Instance.new("Attachment")
  a.Name=if side==1 then "PalmR" else "PalmL"
  a.Position=V(side*span,-h*s*.38,-.07*s)
  a.Parent=m.PrimaryPart
 end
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
return Art
