local A={}
local Items=require(game:GetService("ReplicatedStorage"):WaitForChild("Items"))
local steel=Color3.fromRGB(143,155,157)
local bright=Color3.fromRGB(194,205,203)
local shadow=Color3.fromRGB(82,94,97)
local leather=Color3.fromRGB(79,57,41)
local function component(parent,limb,name,size,offset,color,angle)
 local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Color=color; p.Material=if color==leather then Enum.Material.Fabric else Enum.Material.Metal
 p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.Massless=true; p.CastShadow=false; p.Anchored=limb==nil
 local cf=offset*(angle or CFrame.identity); p.CFrame=if limb then limb.CFrame*cf else cf
 p.Parent=parent
 if limb then local w=Instance.new("Weld"); w.Part0=limb; w.Part1=p; w.C0=cf; w.Parent=p end
 return p
end
-- Each section is measured independently, including R6, R15 and scaled bundles.
local function ironShell(parent,limb,size,style,heavy)
 local function p(name,x,y,z,w,h,d,col,rx,ry,rz)
  if heavy and col~=leather then local extra=if style=="shoulder" then 1.15 else 1.08; w*=extra; d*=extra; col=col:Lerp(Color3.fromRGB(57,67,78),.32) end
  return component(parent,limb,name,Vector3.new(math.max(.055,w*size.X),math.max(.055,h*size.Y),math.max(.055,d*size.Z)),CFrame.new(x*size.X,y*size.Y,z*size.Z),col,CFrame.Angles(math.rad(rx or 0),math.rad(ry or 0),math.rad(rz or 0)))
 end
 if style=="head" then
  p("Crown",0,.49,0,1.15,.18,1.14,steel)
  p("Crest",0,.59,0,.19,.12,1.05,bright)
  p("Brow",0,.30,-.53,1.12,.18,.16,bright)
  p("Nape",0,.03,.53,1.1,.76,.16,steel)
  for _,side in ipairs({-1,1}) do
   p("Temple",side*.54,.12,0,.16,.65,1.03,steel)
   p("Cheek",side*.39,-.24,-.53,.23,.45,.15,shadow,0,0,side*10)
   p("Rivet",side*.62,.22,-.26,.06,.09,.09,bright)
  end
 elseif style=="chest" then
  p("ChestLining",0,0,0,1.065,1.045,1.075,shadow)
  p("Breastplate",0,.12,-.55,.91,.72,.14,steel,-5)
  p("Backplate",0,.10,.55,.94,.72,.14,shadow,5)
  p("CentralRidge",0,.10,-.635,.095,.65,.07,bright,-5)
  for _,side in ipairs({-1,1}) do
   p("Flank",side*.52,.09,0,.14,.71,.91,steel)
   p("Collar",side*.26,.43,-.56,.48,.12,.15,bright,0,0,side*12)
   p("Rivet",side*.35,-.12,-.635,.08,.08,.055,bright)
  end
  p("LowerBand",0,-.33,-.53,.96,.18,.16,shadow)
  if heavy then for _,side in ipairs({-1,1}) do p("ReinforcedPlate",side*.22,.09,-.70,.40,.58,.20,steel,0,0,side*9) end end
 elseif style=="shoulder" then
  p("UpperArmLining",0,-.01,0,1.08,1.085,1.09,shadow)
  p("Pauldron",0,.34,0,1.23,.33,1.21,steel)
  if heavy then p("OverlappingPauldron",0,.13,0,1.28,.28,1.26,bright); p("RaisedRidge",0,.53,0,.25,.17,1.04,shadow) end
  p("ShoulderBand",0,.12,-.56,1.05,.22,.15,bright)
  p("UpperArmPlate",0,-.21,-.56,1.04,.54,.14,steel)
  p("RearArmPlate",0,-.20,.56,1.04,.56,.14,steel)
 elseif style=="forearm" then
  p("BracerLining",0,0,0,1.09,1.10,1.10,shadow)
  p("BracerFront",0,0,-.57,1.05,.85,.16,steel)
  p("BracerBack",0,0,.57,1.05,.85,.16,steel)
  p("BracerRidge",0,0,-.66,.17,.70,.06,bright)
  p("Cuff",0,-.42,0,1.17,.19,1.16,steel)
 elseif style=="glove" then
  p("GauntletLining",0,0,0,1.10,1.10,1.10,shadow)
  p("KnucklePlate",0,-.09,-.55,1.10,.66,.17,steel)
 elseif style=="waist" then
  p("HipLining",0,0,0,1.08,1.14,1.10,shadow)
  p("HipFront",0,-.15,-.57,1.02,.62,.15,steel)
  p("HipBack",0,-.15,.57,1.02,.62,.15,steel)
  p("Belt",0,.12,-.54,1.04,.23,.15,leather)
  p("Buckle",0,.12,-.65,.23,.19,.09,bright)
 elseif style=="leg" then
  p("LegLining",0,0,0,1.10,1.09,1.10,shadow)
  p("RearPlate",0,0,.57,.97,.90,.16,steel)
  p("Greave",0,.03,-.54,.91,.88,.15,steel)
  p("Ridge",0,.03,-.635,.13,.78,.05,bright)
  for _,side in ipairs({-1,1}) do p("SidePlate",side*.52,.03,0,.14,.85,.85,shadow) end
  p("UpperBand",0,.39,-.55,.98,.13,.17,bright)
 elseif style=="boot" then
  p("BootLining",0,0,0,1.10,1.08,1.10,shadow)
  p("Toe",0,.03,-.15,1.15,.82,1.12,steel)
  p("Heel",0,.0,.42,1.12,.87,.35,steel)
  p("Sole",0,-.48,0,1.17,.14,1.20,shadow)
 end
end
-- Original iron shell above is deliberately unchanged. These are five individually
-- authored low-poly outfits. All dimensions are normalized to the wearing limb.
local C=Color3.fromRGB
local V=Vector3.new
local metal=Enum.Material.Metal
local fabric=Enum.Material.Fabric
local matte=Enum.Material.SmoothPlastic
local palettes={
 heavy={C(54,61,67),C(104,116,122),C(172,182,179),C(111,82,53)},
 rogue={C(42,39,36),C(77,70,61),C(139,116,84),C(84,48,37)},
 mage={C(40,45,67),C(64,78,106),C(157,137,94),C(117,181,201)},
 hunter={C(51,67,43),C(91,106,59),C(151,125,80),C(65,43,30)},
 necro={C(37,32,39),C(69,58,70),C(193,180,151),C(96,144,160)},
}
-- Build small solid facets in the limb's local coordinates. Wedge pairs form
-- a triangular panel without meshes, external asset permissions or collisions.
local function sculpt(parent,limb,size)
 local function point(v) return V(v.X*size.X,v.Y*size.Y,v.Z*size.Z) end
 local function partAt(name,dimensions,cf,col,mat,shape)
  local p=Instance.new(shape or "Part"); p.Name=name; p.Size=V(math.max(.025,dimensions.X),math.max(.025,dimensions.Y),math.max(.025,dimensions.Z)); p.Color=col; p.Material=mat or fabric
  p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.Massless=true; p.CastShadow=false; p.Anchored=limb==nil
  p.CFrame=if limb then limb.CFrame*cf else cf; p.Parent=parent
  if limb then local w=Instance.new("Weld"); w.Part0=limb; w.Part1=p; w.C0=cf; w.Parent=p end
  return p
 end
 local function box(name,x,y,z,w,h,d,col,mat,rx,ry,rz,shape)
  return partAt(name,point(V(w,h,d)),CFrame.new(point(V(x,y,z)))*CFrame.Angles(math.rad(rx or 0),math.rad(ry or 0),math.rad(rz or 0)),col,mat,shape)
 end
 local function oval(name,x,y,z,w,h,d,col,mat,rx,ry,rz)
  local p=box(name,x,y,z,w,h,d,col,mat,rx,ry,rz)
  local mesh=Instance.new("SpecialMesh"); mesh.MeshType=Enum.MeshType.Sphere; mesh.Parent=p; return p
 end
 local function rod(name,a,b,width,col,mat)
  local x,y=point(a),point(b); local delta=y-x
  if delta.Magnitude<.001 then return end
  local w=width*math.min(size.X,size.Y,size.Z)
  return partAt(name,V(w,w,delta.Magnitude),CFrame.lookAt((x+y)*.5,y),col,mat)
 end
 local function tri(name,a,b,c,col,mat)
  a,b,c=point(a),point(b),point(c)
  local ab,ac,bc=b-a,c-a,c-b
  if ab:Dot(ab)>ac:Dot(ac) and ab:Dot(ab)>bc:Dot(bc) then c,a=a,c
  elseif ac:Dot(ac)>bc:Dot(bc) and ac:Dot(ac)>ab:Dot(ab) then a,b=b,a end
  ab,ac,bc=b-a,c-a,c-b
  if bc.Magnitude<.001 or ac:Cross(ab).Magnitude<.001 then return end
  local right=ac:Cross(ab).Unit; local back=bc.Unit; local up=bc:Cross(right).Unit
  local height=math.abs(ab:Dot(up)); local thick=math.max(.025,math.min(size.X,size.Y,size.Z)*.035)
  local z1=math.abs(ab:Dot(back)); local z2=math.abs(ac:Dot(back))
  if z1>.012 then partAt(name,V(thick,height,z1),CFrame.fromMatrix((a+b)*.5,right,up,back),col,mat,"WedgePart") end
  if z2>.012 then partAt(name,V(thick,height,z2),CFrame.fromMatrix((a+c)*.5,-right,up,-back),col,mat,"WedgePart") end
 end
 local function quad(name,a,b,c,d,col,mat)
  tri(name,a,b,c,col,mat); tri(name,a,c,d,col,mat)
 end
 -- Elliptical faceted rings; open front for cloth hoods, closed for helmets.
 local function ring(y,rx,rz,cx,cz,n)
  local out={}; for j=0,n-1 do local a=2*math.pi*j/n; out[j+1]=V((cx or 0)+math.sin(a)*rx,y,(cz or 0)+math.cos(a)*rz) end; return out
 end
 local function band(name,lower,upper,col,mat,openFront)
  local n=#lower
  for j=1,n do
   local k=j%n+1
   if not openFront or (lower[j].Z+lower[k].Z)*.5>-.32 then
    quad(name,lower[j],lower[k],upper[k],upper[j],if j%2==0 then col:Lerp(C(255,255,255),.035) else col,mat)
   end
  end
 end
 local function cap(name,r,tip,col,mat)
  for j=1,#r do tri(name,r[j],r[j%#r+1],tip,col,mat) end
 end
 return box,oval,rod,tri,quad,ring,band,cap
end
local function customShell(parent,limb,size,style,set)
 local dark,base,trim,accent=table.unpack(palettes[set])
 local p,o,rod,tri,quad,ring,band,cap=sculpt(parent,limb,size)
 local left=limb and limb.Name:find("Left")~=nil
 local side=if left then -1 else 1
 local function plate(n,x,y,z,w,h,d,col,rx,ry,rz) return p(n,x,y,z,w,h,d,col,metal,rx,ry,rz) end
 local function cloth(n,x,y,z,w,h,d,col,rx,ry,rz) return p(n,x,y,z,w,h,d,col,fabric,rx,ry,rz) end
 local function stud(n,x,y,z,col) return o(n,x,y,z,.075,.075,.055,col,metal) end
 if set=="heavy" then
  if style=="head" then
   local low=ring(-.38,.57,.57,0,0,8); local crown=ring(.39,.58,.58,0,0,8)
   band("HelmetShell",low,crown,base,metal,true)
   local dome=ring(.58,.37,.38,0,.02,8); band("SlopedCrown",crown,dome,base,metal); cap("HelmetTop",dome,V(0,.64,.04),trim,metal)
   plate("Brow",0,.22,-.60,1.10,.19,.18,dark)
   plate("Visor",0,-.19,-.63,.92,.43,.15,base,8)
   plate("NoseGuard",0,.02,-.73,.16,.52,.13,trim)
   for _,q in ipairs({-1,1}) do
    plate("CheekFlange",q*.43,-.27,-.48,.24,.44,.26,base,0,q*19,q*8)
    plate("EyeSlit",q*.23,.08,-.72,.28,.075,.045,dark)
    for j=1,3 do stud("AirVent",q*(.13+j*.09),-.24,-.72,dark) end
   end
   plate("HelmetRidge",0,.60,.02,.15,.13,.73,trim)
  elseif style=="chest" then
   plate("PaddedFoundation",0,0,0,1.10,1.055,1.12,dark)
   plate("UpperBreast",0,.23,-.62,.91,.40,.22,base,-11)
   for _,q in ipairs({-1,1}) do
    quad("HammeredBreast",V(q*.03,.38,-.76),V(q*.47,.30,-.62),V(q*.39,-.10,-.69),V(q*.03,-.16,-.82),base,metal)
    plate("FlankGuard",q*.49,.08,0,.24,.73,1.06,base,0,0,q*5)
    plate("Harness",q*.32,.25,-.77,.11,.40,.09,accent,0,0,q*13)
    stud("HarnessRivet",q*.34,.12,-.85,trim)
   end
   plate("Keel",0,.09,-.85,.12,.49,.10,trim,-8)
   for j=1,3 do plate("AbdominalLame",0,-.09-j*.12,-.65-j*.012,.90-j*.065,.17,.18,if j==1 then base else dark,-8) end
   plate("Backplate",0,.06,.63,.98,.86,.19,base,5)
   plate("Gorget",0,.47,-.01,.64,.19,1.16,trim)
  elseif style=="shoulder" then
   plate("ArmPadding",0,0,0,1.07,1.03,1.07,dark)
   plate("MassivePauldron",side*.12,.30,0,1.48,.35,1.39,base,0,0,-side*15)
   plate("ShoulderCap",side*.10,.47,0,1.13,.19,1.16,trim,0,0,-side*15)
   for j=1,2 do plate("OverlappingLame",side*.13,.18-j*.21,-.04,1.26-j*.10,.25,1.22-j*.07,base,0,0,-side*10) end
   for _,q in ipairs({-1,1}) do stud("ShoulderRivet",q*.39,.28,-.73,trim) end
  elseif style=="forearm" then
   plate("VambraceCore",0,0,0,1.10,1.10,1.10,dark)
   plate("VambraceShield",0,.03,-.60,1.17,.82,.25,base,-7)
   plate("VambraceRidge",0,.03,-.76,.19,.67,.09,trim,-7)
   plate("WristBand",0,-.40,0,1.20,.18,1.20,trim)
  elseif style=="glove" then
   plate("Gauntlet",0,0,0,1.12,1.09,1.12,dark)
   for j=1,3 do plate("Knuckle",-.36+j*.24,-.08,-.61,.20,.46,.21,base) end
  elseif style=="waist" then
   plate("WaistCore",0,0,0,1.10,1.12,1.10,dark)
   cloth("BroadBelt",0,.19,0,1.16,.27,1.17,accent)
   plate("Buckle",0,.19,-.63,.29,.22,.11,trim)
   for _,q in ipairs({-1,1}) do plate("HipTasset",q*.27,-.23,-.61,.52,.53,.21,base,-10,0,q*8) end
   plate("RearTasset",0,-.14,.59,1.02,.63,.22,base)
  elseif style=="leg" then
   plate("LegFoundation",0,0,0,1.11,1.06,1.10,dark)
   plate("Greave",0,-.05,-.60,1.02,.84,.24,base,-4)
   plate("GreaveKeel",0,-.06,-.76,.19,.75,.10,trim,-4)
   plate("KneeGuard",0,.40,-.66,.91,.28,.29,base,-12)
   for _,q in ipairs({-1,1}) do plate("SideGuard",q*.55,0,0,.18,.81,.91,base) end
  elseif style=="boot" then
   plate("BootCore",0,0,0,1.11,1.10,1.10,dark)
   plate("Sabatons",0,-.04,-.25,1.19,.78,.94,base)
   for j=1,3 do plate("ToeLame",0,.12,-.18-j*.17,1.17-j*.045,.18,.19,trim,-9) end
   plate("Sole",0,-.47,-.05,1.22,.15,1.24,dark)
  end
  return
 end
 -- Close-fitting cloth foundations leave the face and joints readable.
 if style=="head" then
  if set=="mage" then
   local brim=ring(.46,.94,.87,0,0,10); local inner=ring(.50,.52,.52,0,0,10)
   band("CurvedBrim",brim,inner,dark,fabric)
   local underside=ring(.42,.91,.85,0,0,10); band("BrimEdge",underside,brim,base,fabric)
   local lower=ring(.50,.53,.53,0,0,8); local middle=ring(.94,.35,.34,-.06,.03,8); local high=ring(1.29,.17,.16,-.20,.08,8)
   band("HatBody",lower,middle,base,fabric); band("BentCrown",middle,high,dark,fabric); cap("BentTip",high,V(-.39,1.49,.18),dark,fabric)
   local b0=ring(.53,.55,.55,0,0,8); local b1=ring(.68,.51,.51,-.02,0,8); band("LeatherHatband",b0,b1,accent,fabric)
   plate("HatBuckle",0,.60,-.56,.25,.17,.08,trim)
   p("ManaInset",0,.60,-.61,.10,.10,.06,accent,Enum.Material.Glass,0,0,45)
  elseif set=="necro" then
   -- Sculpted skull: actual open eye sockets, separate jaw and angular cheeks.
   o("Cowl",0,.07,.11,1.12,1.07,1.0,dark,fabric)
   local top=ring(.43,.43,.41,0,-.13,8); local brow=ring(.13,.48,.43,0,-.14,8)
   band("SkullCap",brow,top,trim,matte); cap("Cranium",top,V(0,.56,-.12),trim,matte)
   for _,q in ipairs({-1,1}) do
    p("SocketShadow",q*.23,.02,-.57,.32,.27,.08,dark,matte,0,0,q*12)
    p("BrowBone",q*.23,.19,-.60,.43,.14,.16,trim,matte,0,0,-q*10)
    quad("ZygomaticBone",V(q*.45,.15,-.51),V(q*.47,-.23,-.46),V(q*.27,-.30,-.64),V(q*.16,-.13,-.62),trim,matte)
    rod("SocketRim",V(q*.43,.12,-.61),V(q*.35,-.13,-.64),.08,trim,matte)
    p("JawHinge",q*.34,-.33,-.44,.17,.24,.20,trim,matte,0,0,q*18)
   end
   tri("NoseBone",V(-.11,.08,-.65),V(.11,.08,-.65),V(0,-.18,-.70),trim,matte)
   p("Jaw",0,-.40,-.56,.64,.15,.19,trim,matte)
   for j=0,5 do p("Tooth",-.25+j*.10,-.28,-.65,.075,.12,.10,trim,matte,0,0,(j%2-.5)*7) end
  else
   -- Hood with recessed face opening, swept back crown and triangular drape.
   local rim=ring(-.24,.59,.56,0,.06,8); local brow=ring(.37,.56,.59,0,.035,8); local crown=ring(.54,.34,.39,0,.12,8)
   band("HoodDrape",rim,brow,dark,fabric,true); band("HoodCrown",brow,crown,base,fabric); cap("HoodPeak",crown,V(0,.65,.21),dark,fabric)
   for _,q in ipairs({-1,1}) do
    quad("HoodCheekFold",V(q*.55,.34,-.30),V(q*.48,-.43,-.36),V(q*.35,-.37,-.55),V(q*.39,.24,-.57),base,fabric)
    rod("OpeningHem",V(q*.39,.24,-.57),V(q*.35,-.37,-.55),.055,trim,fabric)
   end
   if set=="rogue" then
    cloth("FaceScarf",0,-.32,-.59,.84,.30,.14,dark,9); cloth("ScarfFold",0,-.26,-.68,.77,.095,.065,base,-5)
    cloth("KnottedScarf",.48,-.39,.12,.24,.19,.28,accent,0,0,25)
   else
    for j=0,7 do
     local a=j*math.pi/4; local x,z=math.sin(a)*.49,math.cos(a)*.49
     local tip=V(x*1.30,.40+(j%3)*.10,z*1.28)
     local center=V(x,.37,z); local tangent=V(math.cos(a)*.17,0,-math.sin(a)*.17)
     tri("LeafBlade",center-tangent,center+tangent,tip,if j%3==0 then trim else base,Enum.Material.LeafyGrass)
     rod("LeafVein",center,tip,.025,dark,fabric)
    end
   end
  end
 elseif style=="chest" then
  cloth("FittedTunic",0,0,0,1.05,1.03,1.06,dark)
  if set=="rogue" then
   quad("CrossWrappedTunic",V(-.48,.43,-.57),V(.45,.29,-.57),V(.40,-.33,-.56),V(-.41,-.20,-.59),base,fabric)
   rod("DiagonalSeam",V(-.42,.39,-.64),V(.38,-.27,-.64),.045,trim,fabric)
   cloth("ScarfCollar",0,.42,0,1.11,.20,1.14,base)
   cloth("CrossHarness",-.08,.03,-.65,.15,.94,.08,accent,0,0,-35)
   cloth("SidePouch",.43,-.25,-.50,.23,.28,.24,accent); plate("PouchBuckle",.43,-.21,-.64,.10,.09,.04,trim)
   quad("ShortAsymmetricMantle",V(-.52,.42,.54),V(.29,.39,.55),V(.15,-.68,.70),V(-.59,-.44,.69),dark,fabric)
   rod("MantleHem",V(-.59,-.44,.69),V(.15,-.68,.70),.05,base,fabric)
  elseif set=="mage" then
   for _,q in ipairs({-1,1}) do
    quad("RobedLapel",V(q*.45,.48,-.55),V(q*.12,.30,-.67),V(q*.32,-.42,-.57),V(q*.48,-.31,-.55),base,fabric)
    rod("LapelTrim",V(q*.12,.30,-.67),V(q*.32,-.42,-.60),.045,trim,fabric)
    quad("MantleWing",V(q*.12,.45,.53),V(q*.53,.30,.55),V(q*.58,-.58,.69),V(q*.03,-.69,.67),base,fabric)
    rod("MantleEdge",V(q*.58,-.58,.69),V(q*.03,-.69,.67),.055,trim,fabric)
   end
   cloth("HighCollar",0,.44,.07,.81,.23,1.06,dark)
   plate("ClaspSetting",0,.27,-.68,.24,.23,.08,trim,0,0,45)
   p("ManekitaClasp",0,.27,-.74,.14,.14,.09,accent,Enum.Material.Glass,0,0,45)
   cloth("Sash",0,-.30,0,1.12,.23,1.13,base)
  elseif set=="hunter" then
   for _,q in ipairs({-1,1}) do
    cloth("LeatherVest",q*.25,.03,-.57,.49,.92,.14,accent)
    cloth("ScoutStrap",q*.29,.16,-.66,.13,.65,.08,trim,0,0,q*9)
    cloth("UtilityPocket",q*.25,-.23,-.71,.34,.29,.18,base)
    cloth("PocketFlap",q*.25,-.12,-.81,.36,.09,.06,trim)
   end
   cloth("BackVest",0,.01,.56,.96,.92,.14,accent)
   -- Compact quiver silhouette, deliberately empty of live ammo logic.
   cloth("Quiver",.33,.03,.71,.30,.86,.30,accent,0,0,-22)
   cloth("QuiverRim",.46,.40,.73,.33,.12,.34,trim,0,0,-22)
   for j=1,3 do rod("FletchingShaft",V(.32+j*.055,.25,.73),V(.43+j*.055,.68+(j%2)*.10,.73),.035,trim,matte); cloth("Fletching",.43+j*.055,.62+(j%2)*.10,.73,.10,.16,.055,base,0,0,-22) end
  else
   cloth("HighCowl",0,.43,.04,1.13,.24,1.14,base)
   for _,q in ipairs({-1,1}) do
    quad("TatteredMantle",V(q*.08,.44,.55),V(q*.53,.37,.58),V(q*.56,-.66,.72),V(q*.12,-.84,.70),base,fabric)
    tri("MantleTatter",V(q*.12,-.84,.70),V(q*.38,-.61,.72),V(q*.29,-.94,.72),base,fabric)
    rod("BoneRib",V(q*.12,.28,-.63),V(q*.38,.14,-.65),.08,trim,matte)
    rod("BoneRib",V(q*.12,.07,-.64),V(q*.32,-.04,-.65),.07,trim,matte)
   end
   rod("SpineClasp",V(0,.34,-.65),V(0,-.16,-.66),.09,trim,matte)
   p("SoulPendant",0,-.21,-.70,.16,.21,.10,accent,Enum.Material.Glass,0,0,15)
  end
  cloth("Belt",0,-.40,0,1.10,.14,1.12,if set=="hunter" then accent else dark)
  plate("BeltFastener",0,-.40,-.62,.20,.15,.07,trim)
 elseif style=="shoulder" then
  cloth("UpperSleeve",0,0,0,1.05,1.035,1.06,dark)
  if set=="hunter" then
   cloth("LeatherShoulder",side*.06,.30,0,1.15,.29,1.14,accent,0,0,-side*14)
   for j=1,3 do tri("LeafPatch",V(-.35+j*.16,.29,-.57),V(-.23+j*.16,.11,-.59),V(-.12+j*.16,.33,-.59),base,Enum.Material.LeafyGrass) end
  elseif set=="mage" then
   cloth("MantleShoulder",side*.07,.35,0,1.23,.26,1.18,base,0,0,-side*16)
   cloth("MantleTrim",side*.07,.24,0,1.16,.08,1.14,trim,0,0,-side*16)
  elseif set=="necro" then
   cloth("CowlShoulder",0,.34,0,1.17,.25,1.15,base)
   rod("BoneShoulder",V(-.41,.41,-.55),V(.39,.34,-.55),.12,trim,matte)
  else
   cloth("PatchShoulder",0,.30,0,1.11,.24,1.10,base)
   rod("Stitch",V(-.34,.29,-.57),V(.35,.19,-.57),.035,trim,fabric)
  end
 elseif style=="forearm" then
  cloth("LowerSleeve",0,0,0,1.05,1.04,1.05,dark)
  if set=="hunter" then cloth("ArcherBracer",0,.00,-.55,.83,.72,.14,accent)
  elseif set=="necro" then rod("BoneBracer",V(-.23,.34,-.57),V(-.28,-.32,-.57),.13,trim,matte); rod("BoneBracer",V(.23,.33,-.57),V(.28,-.32,-.57),.11,trim,matte)
  else cloth("WrappedBracer",0,-.05,-.54,.88,.67,.11,base) end
  for j=1,2 do cloth("Wrap",0,-.33+j*.22,0,1.12,.10,1.12,if set=="hunter" then trim else base,0,0,(j%2-.5)*13) end
  cloth("Cuff",0,-.43,0,1.14,.12,1.14,trim)
 elseif style=="glove" then
  cloth("FingerlessGlove",0,.15,0,1.06,.69,1.06,if set=="hunter" then accent else dark)
 elseif style=="waist" then
  cloth("Waist",0,0,0,1.07,1.06,1.08,dark)
  if set=="mage" or set=="necro" then
   for _,q in ipairs({-1,1}) do quad("SplitTabard",V(q*.04,.29,-.56),V(q*.48,.29,-.56),V(q*.43,-.46,-.66),V(q*.09,-.46,-.65),base,fabric) end
  else cloth("UtilityBelt",0,.22,0,1.13,.20,1.14,if set=="hunter" then accent else base) end
 elseif style=="leg" then
  cloth("Trousers",0,0,0,1.045,1.04,1.05,dark)
  local lower=not limb or limb.Name:find("Lower") or limb.Name:find(" Leg")
  if lower then
   cloth("BootShaft",0,-.16,0,1.10,.71,1.12,if set=="hunter" then accent else base)
   cloth("RolledBootTop",0,.20,0,1.15,.16,1.15,trim)
   if set=="necro" then rod("ShinBone",V(0,.15,-.60),V(0,-.39,-.60),.13,trim,matte)
   else for j=1,3 do rod("Lacing",V(-.23,.12-j*.15,-.60),V(.23,.04-j*.15,-.60),.042,trim,fabric) end end
  elseif set=="rogue" then cloth("ThighPatch",side*.22,-.04,-.55,.42,.55,.10,base,0,0,side*10)
  elseif set=="hunter" then cloth("ThighPouch",side*.42,-.02,-.36,.23,.41,.31,accent)
  elseif set=="mage" then cloth("RobePanel",0,.06,-.55,.92,.80,.10,base)
  else cloth("TatteredPanel",0,.03,-.55,.81,.74,.11,base) end
 elseif style=="boot" then
  cloth("BootLeather",0,0,0,1.10,1.07,1.11,if set=="hunter" then accent else dark)
  o("RoundedToe",0,-.10,-.25,1.14,.72,.90,if set=="hunter" then accent else base,fabric)
  cloth("Sole",0,-.47,-.04,1.15,.13,1.18,dark)
  cloth("AnkleStrap",0,.28,0,1.14,.12,1.14,trim)
  if set=="necro" then p("BoneToePlate",0,-.04,-.58,.57,.23,.10,trim,matte) end
 end
end
local function shell(parent,limb,size,style,id)
 local set=Items.armorSet(id)
 if set=="iron" then ironShell(parent,limb,size,style,false)
 elseif palettes[set] then customShell(parent,limb,size,style,set) end
end
function A.icon(kind)
 local m=Instance.new("Model"); m.Name=kind
 local d=Items.Definitions[kind]; if not d or d.kind~="armor" then return m end
 if d.slot=="head" then shell(m,nil,Vector3.new(1.7,1.65,1.45),"head",kind)
 elseif d.slot=="chest" then shell(m,nil,Vector3.new(2.0,2.1,.85),"chest",kind)
 else
  for _,x in ipairs({-.46,.46}) do
   local temp=Instance.new("Model"); temp.Parent=m
   if Items.armorSet(kind)=="iron" then shell(temp,nil,Vector3.new(.8,2.2,.8),"leg",kind)
   else
    shell(temp,nil,Vector3.new(.78,1.55,.78),"leg",kind)
    local boot=Instance.new("Model"); boot.Parent=temp; shell(boot,nil,Vector3.new(.83,.53,1.05),"boot",kind)
    for _,p in ipairs(boot:GetChildren()) do if p:IsA("BasePart") then p.CFrame+=Vector3.new(0,-.98,-.12) end end
   end
   for _,p in ipairs(temp:GetDescendants()) do if p:IsA("BasePart") then p.CFrame+=Vector3.new(x,0,0) end end
  end
 end
 m.PrimaryPart=m:FindFirstChildWhichIsA("BasePart",true); m.PrimaryPart.PivotOffset=m.PrimaryPart.CFrame:ToObjectSpace(CFrame.identity); return m
end
local groups={head={{"Head","head"}},chest={{"UpperTorso","chest"},{"LeftUpperArm","shoulder"},{"RightUpperArm","shoulder"},{"LeftLowerArm","forearm"},{"RightLowerArm","forearm"},{"LeftHand","glove"},{"RightHand","glove"},{"Torso","chest"},{"Left Arm","shoulder"},{"Right Arm","shoulder"}},legs={{"LowerTorso","waist"},{"LeftUpperLeg","leg"},{"RightUpperLeg","leg"},{"LeftLowerLeg","leg"},{"RightLowerLeg","leg"},{"LeftFoot","boot"},{"RightFoot","boot"},{"Left Leg","leg"},{"Right Leg","leg"}}}
local cosmetics=setmetatable({},{__mode="k"})
-- Classify cosmetics by body region, not by whether ANY armor is equipped.
local accessorySlots={
 Hat="head",Hair="head",Face="head",Eyebrow="head",Eyelash="head",
 Neck="chest",Shoulder="chest",Front="chest",Back="chest",
 TShirt="chest",Shirt="chest",Jacket="chest",Sweater="chest",
 Waist="legs",Pants="legs",Shorts="legs",DressSkirt="legs",LeftShoe="legs",RightShoe="legs",
}
local bodySlots={
 Head="head",UpperTorso="chest",Torso="chest",LeftUpperArm="chest",RightUpperArm="chest",
 LeftLowerArm="chest",RightLowerArm="chest",LeftHand="chest",RightHand="chest",
 ["Left Arm"]="chest",["Right Arm"]="chest",LowerTorso="legs",
 LeftUpperLeg="legs",RightUpperLeg="legs",LeftLowerLeg="legs",RightLowerLeg="legs",
 LeftFoot="legs",RightFoot="legs",["Left Leg"]="legs",["Right Leg"]="legs",
}
local attachmentSlots={
 HatAttachment="head",HairAttachment="head",FaceFrontAttachment="head",FaceCenterAttachment="head",
 NeckAttachment="chest",BodyFrontAttachment="chest",BodyBackAttachment="chest",
 LeftCollarAttachment="chest",RightCollarAttachment="chest",LeftShoulderAttachment="chest",RightShoulderAttachment="chest",
 WaistFrontAttachment="legs",WaistCenterAttachment="legs",WaistBackAttachment="legs",
 LeftFootAttachment="legs",RightFootAttachment="legs",
}
local function cosmeticSlot(item,character)
 if item:IsA("Shirt") or item:IsA("ShirtGraphic") then return "chest" end
 if item:IsA("Pants") then return "legs" end
 if not item:IsA("Accessory") then return nil end
 local slot=accessorySlots[item.AccessoryType.Name]
 if slot then return slot end
 -- Legacy and unknown UGC accessories can be identified by their attachment.
 local handle=item:FindFirstChild("Handle")
 if not handle then return nil end
 local weld=handle:FindFirstChild("AccessoryWeld")
 if weld and weld:IsA("JointInstance") then
  for _,part in ipairs({weld.Part0 or handle,weld.Part1 or handle}) do
   if part.Parent==character and bodySlots[part.Name] then return bodySlots[part.Name] end
  end
 end
 for _,attachment in ipairs(handle:GetChildren()) do
  if attachment:IsA("Attachment") then
   local known=attachmentSlots[attachment.Name]
   if known then return known end
   for name,region in pairs(bodySlots) do
    local limb=character:FindFirstChild(name)
    if limb and limb:FindFirstChild(attachment.Name) then return region end
   end
  end
 end
 return nil
end
local function restore(item,character)
 local humanoid=character:FindFirstChildOfClass("Humanoid")
 if item:IsA("Accessory") and humanoid then
  local handle=item:FindFirstChild("Handle")
  local weld=handle and handle:FindFirstChild("AccessoryWeld")
  if weld and weld:IsA("JointInstance") and weld.Part1 and weld.Part1:IsDescendantOf(character) then
   item.Parent=character
  else
   local ok=pcall(function() humanoid:AddAccessory(item) end)
   if not ok or item.Parent~=character then item.Parent=character end
  end
 else item.Parent=character end
end
local function syncCosmetics(character,gear)
 local state=cosmetics[character]
 -- Restore each newly uncovered region even if another armor slot remains occupied.
 if state then
  for _,item in ipairs(state.folder:GetChildren()) do
   local slot=state.slots[item] or cosmeticSlot(item,character)
   if not slot or not gear[slot] then
    restore(item,character); state.slots[item]=nil
   end
  end
 end
 if not (gear.head or gear.chest or gear.legs) then return end
 for _,item in ipairs(character:GetChildren()) do
  local slot=cosmeticSlot(item,character)
  if slot and gear[slot] then
   if not state then
    local folder=Instance.new("Folder"); folder.Name="WildsCosmeticsStash"
    state={folder=folder,slots={}}; cosmetics[character]=state
    character.Destroying:Once(function() cosmetics[character]=nil; folder:Destroy() end)
   end
   state.slots[item]=slot
   item.Parent=state.folder
  end
 end
end
function A.apply(character,gear)
 if not character then return end
 -- Run even on cached armor fits: avatar appearance can finish loading after equipment.
 syncCosmetics(character,gear)
 local old=character:FindFirstChild("WildsArmor")
 local signature={"wrap-v3"}
 for _,key in ipairs({"head","chest","legs"}) do
  table.insert(signature,tostring(gear[key]))
  if gear[key] then for _,entry in ipairs(groups[key]) do local limb=character:FindFirstChild(entry[1]); if limb and limb:IsA("BasePart") then table.insert(signature,limb.Name..tostring(limb.Size)) end end end
 end
 local key=table.concat(signature,"|")
 if old and old:GetAttribute("Fit")==key then return end
 if old then old:Destroy() end
 local m=Instance.new("Model"); m.Name="WildsArmor"; m:SetAttribute("Fit",key)
 for slot,entries in pairs(groups) do
  if gear[slot] then
   for _,entry in ipairs(entries) do
    local limb=character:FindFirstChild(entry[1])
    if limb and limb:IsA("BasePart") then shell(m,limb,limb.Size,entry[2],gear[slot]) end
   end
  end
 end
 if gear.chest and not gear.legs then
  local lower=character:FindFirstChild("LowerTorso")
  if lower and lower:IsA("BasePart") then shell(m,lower,lower.Size,"waist",gear.chest) end
 end
 m.Parent=character
end
return A
