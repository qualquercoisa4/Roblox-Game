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
 mage={C(66,62,57),C(101,96,85),C(143,125,99),C(111,167,188)},
 hunter={C(51,67,43),C(91,106,59),C(151,125,80),C(65,43,30)},
 necro={C(56,47,39),C(91,76,60),C(204,190,158),C(111,158,172)},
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
   -- A small scrap-fabric hat, not a ceremonial wizard's hat.
   local brim=ring(.44,.74,.70,0,0,8); local inner=ring(.48,.49,.48,0,0,8)
   for j=1,#brim do
    local v=brim[j]; brim[j]=V(v.X,v.Y+.055*math.sin(j*2.3),v.Z)
   end
   band("UnevenBrim",brim,inner,dark,fabric)
   local low=ring(.48,.50,.49,0,0,8); local mid=ring(.76,.35,.34,-.045,.03,8)
   local tip=ring(.96,.17,.15,-.16,.075,8)
   band("FeltHat",low,mid,base,fabric); band("FoldedFelt",mid,tip,dark,fabric); cap("SlouchedTip",tip,V(-.29,1.06,.13),base,fabric)
   local cordLow=ring(.51,.51,.50,0,0,8); local cordHigh=ring(.575,.48,.48,-.012,.005,8); band("TwineHatband",cordLow,cordHigh,trim,fabric)
   cloth("SewnPatch",-.25,.73,-.33,.25,.22,.055,trim,13,0,-14)
   for j=1,3 do rod("PatchStitch",V(-.34+j*.057,.79,-.367),V(-.32+j*.057,.74,-.373),.023,dark,fabric) end
   p("RawManekita",.35,.55,-.36,.12,.18,.13,accent,Enum.Material.Glass,15,25,-18,"WedgePart")
   rod("CrystalBinding",V(.27,.51,-.41),V(.40,.59,-.41),.035,trim,fabric)
  elseif set=="necro" then
   -- Hand-built half mask. A dark backing is recessed behind actual open
   -- sockets; brow, cheeks, nasal bone and teeth form separate ivory facets.
   -- No full spherical skull or large solid block over the player's face.
   local ivory=trim; local shade=C(165,149,118); local pale=C(222,209,180); local cord=C(105,79,52)
   local function face(x,y,z) return V(x,y,z) end
   local function boneQuad(n,a,b,c,d,col) quad(n,a,b,c,d,col,matte) end
   local function boneTri(n,a,b,c,col) tri(n,a,b,c,col,matte) end
   -- Close-to-head leather backing and fastening straps.
   cloth("MaskLiner",0,.04,-.525,.92,.83,.07,dark)
   for _,q in ipairs({-1,1}) do
    cloth("TempleStrap",q*.53,.07,.03,.09,.18,.98,cord)
    cloth("LowerStrap",q*.52,-.24,-.04,.085,.10,.82,cord,0,0,q*8)
   end
   cloth("RearTie",0,.07,.53,.96,.18,.09,cord)
   cloth("Knot",.31,.07,.59,.18,.20,.13,cord,0,0,-17)
   -- Split forehead, with a raised central keel and sloping outer facets.
   boneQuad("ForeheadCenter",face(-.16,.43,-.55),face(.16,.43,-.55),face(.22,.21,-.70),face(-.22,.21,-.70),ivory)
   for _,q in ipairs({-1,1}) do
    boneQuad("ForeheadWing",face(q*.16,.43,-.55),face(q*.39,.33,-.52),face(q*.48,.14,-.57),face(q*.22,.21,-.70),pale)
    boneQuad("BrowArch",face(q*.045,.20,-.69),face(q*.25,.24,-.71),face(q*.44,.12,-.62),face(q*.34,.075,-.71),ivory)
    boneTri("BrowInner",face(q*.045,.20,-.69),face(q*.34,.075,-.71),face(q*.13,.085,-.76),pale)
    -- The socket itself is dark fabric; the bone edges are raised around it.
    boneQuad("OuterSocketRim",face(q*.44,.12,-.62),face(q*.49,-.10,-.54),face(q*.38,-.18,-.67),face(q*.34,.075,-.71),shade)
    boneQuad("Cheekbone",face(q*.38,-.18,-.67),face(q*.49,-.10,-.54),face(q*.39,-.32,-.61),face(q*.19,-.29,-.73),ivory)
    boneTri("CheekFacet",face(q*.19,-.29,-.73),face(q*.39,-.32,-.61),face(q*.27,-.39,-.64),shade)
    rod("Lashing",face(q*.43,.20,-.57),face(q*.52,.13,-.44),.045,cord,fabric)
    rod("Lashing",face(q*.42,-.23,-.61),face(q*.52,-.18,-.43),.04,cord,fabric)
    o("Peg",q*.42,.21,-.605,.065,.067,.045,shade,matte)
   end
   -- Nasal bridge protrudes but the lower triangular nasal opening remains dark.
   boneTri("NasalLeft",face(0,.19,-.76),face(-.135,-.16,-.72),face(0,-.045,-.86),pale)
   boneTri("NasalRight",face(0,.19,-.76),face(.135,-.16,-.72),face(0,-.045,-.86),ivory)
   boneQuad("UpperMaxilla",face(-.14,-.19,-.72),face(.14,-.19,-.72),face(.25,-.31,-.70),face(-.25,-.31,-.70),shade)
   for j=0,5 do
    local x=-.205+j*.082
    p("CarvedTooth",x,-.345-(if j==0 or j==5 then .015 else 0),-.735,.070,if j==0 or j==5 then .13 else .10,.115,ivory,matte,7,0,(j-2.5)*3)
   end
   -- Short separate pointed fragments at the outer lower edge, no oversized jaw.
   for _,q in ipairs({-1,1}) do
    boneTri("LowerBoneShard",face(q*.30,-.30,-.66),face(q*.41,-.31,-.57),face(q*.34,-.46,-.60),pale)
    rod("LowerBinding",face(q*.31,-.35,-.65),face(q*.46,-.27,-.48),.035,cord,fabric)
   end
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
   -- Plain wool vest, rough short shoulder mantle and a knotted string.
   cloth("WornFront",0,.02,-.55,.91,.86,.09,base)
   quad("ScrapCape",V(-.50,.43,.54),V(.49,.40,.54),V(.38,-.45,.64),V(-.43,-.55,.63),dark,fabric)
   rod("RoughHem",V(-.43,-.55,.63),V(.38,-.45,.64),.035,trim,fabric)
   cloth("ClothCollar",0,.41,0,1.06,.15,1.09,base)
   rod("TiedString",V(-.27,.38,-.59),V(.02,.15,-.63),.045,trim,fabric)
   rod("TiedString",V(.24,.36,-.59),V(.02,.15,-.63),.045,trim,fabric)
   p("RawCrystalPendant",.02,.08,-.66,.13,.20,.11,accent,Enum.Material.Glass,11,18,-13,"WedgePart")
   cloth("Patch",-.29,-.17,-.61,.25,.24,.05,trim,0,0,12)
   for j=1,3 do rod("Stitch",V(-.39+j*.06,-.065,-.65),V(-.37+j*.06,-.12,-.65),.025,dark,fabric) end
   cloth("RopeBelt",0,-.33,0,1.08,.10,1.10,trim)
   cloth("BeltKnot",.25,-.34,-.62,.16,.12,.10,trim,0,0,22)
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
   cloth("ScrapShoulder",side*.025,.34,0,1.09,.19,1.09,base,0,0,-side*9)
   rod("ShoulderStitch",V(-.32,.25,-.56),V(.32,.25,-.56),.032,trim,fabric)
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
  if set=="necro" then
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
  elseif set=="mage" then cloth("KneePatch",0,-.12,-.55,.47,.34,.08,base,0,0,side*7)
  else cloth("TatteredPanel",0,.03,-.55,.81,.74,.11,base) end
 elseif style=="boot" then
  cloth("BootLeather",0,0,0,1.10,1.07,1.11,if set=="hunter" then accent else dark)
  o("RoundedToe",0,-.10,-.25,1.14,.72,.90,if set=="hunter" then accent else base,fabric)
  cloth("Sole",0,-.47,-.04,1.15,.13,1.18,dark)
  cloth("AnkleStrap",0,.28,0,1.14,.12,1.14,trim)
  if set=="necro" then p("BoneToePlate",0,-.04,-.58,.57,.23,.10,trim,matte) end
 end
end
-- Thin, rounded, faceted garment surfaces in the local coordinates of
-- the animated avatar limbs. No bulky front/back slabs or rigid shoulder blocks.
local contourPoints={{0,-1},{.62,-1},{1,-.58},{1,.58},{.62,1},{0,1},{-.62,1},{-1,.58},{-1,-.58},{-.62,-1}}
local function contour(y,rx,rz,edge)
 local out={}
 for i,v in ipairs(contourPoints) do
  local x,z=v[1]*rx,v[2]*rz
  out[i]=V(x,if edge then edge(x,z) else y,z)
 end
 return out
end
local function desertShell(parent,limb,size,style,id)
 local p,_,rod,_,quad,_,band=sculpt(parent,limb,size)
 local black=C(24,28,32); local lens=C(39,53,59); local blue=C(45,101,125); local trim=C(30,75,97)
 local function v(x,y,z) return V(x,y,z) end
 if id=="sunglasses" and style=="head" then
  for _,side in ipairs({-1,1}) do
   p("LensFrame",side*.263,.065,-.52,.50,.275,.13,black,matte,0,side*5,side*-3)
   p("TintedLens",side*.263,.065,-.595,.405,.196,.035,lens,matte,0,side*5,side*-3)
   p("TempleArm",side*.51,.095,-.13,.065,.075,.77,black,matte)
   p("LensGlint",side*.263-.07,.12,-.62,.10,.022,.012,C(90,112,119),matte,0,0,18)
  end
  p("Bridge",0,.095,-.59,.12,.065,.065,black,matte)
 elseif id=="tank_top" and style=="chest" then
  -- Rounded body profile, narrower waist, low front neckline, higher back.
  local bottom=contour(-.53,.48,.515)
  local mid=contour(-.12,.51,.527)
  local upper=contour(0,.515,.527,function(x,z)
   if math.abs(x)>.44 then return .07 end
   if z<0 then return .13+.18*(math.abs(x)/.515)^2 end
   return .28
  end)
  band("JerseyLower",bottom,mid,blue,matte,false)
  band("JerseyChest",mid,upper,blue,matte,false)
  -- Narrow shoulder straps follow the shoulder curve and leave the chest
  -- neckline and armholes open. Four thin panels per strap, not solid boxes.
  for _,side in ipairs({-1,1}) do
   local function S(x,y,z) return v(x*side,y,z) end
   local a,b=S(.23,.15,-.532),S(.395,.22,-.515)
   local c,d=S(.37,.42,-.30),S(.23,.44,-.33)
   local e,f=S(.35,.515,-.08),S(.22,.515,-.10)
   local g,h=S(.35,.51,.15),S(.22,.51,.15)
   local i,j=S(.375,.40,.34),S(.23,.42,.36)
   local k,l=S(.395,.28,.525),S(.23,.28,.532)
   quad("FrontStrap",a,b,c,d,blue,matte)
   quad("StrapCurve",d,c,e,f,blue,matte)
   quad("StrapTop",f,e,g,h,blue,matte)
   quad("BackStrapCurve",h,g,i,j,blue,matte)
   quad("BackStrap",j,i,k,l,blue,matte)
  end
 elseif id=="tank_top" and style=="waist" then
  -- Fitted extension over the moving lower torso: maintain coverage
  -- while running/crouching without blocking leg joints.
  band("JerseyWaist",contour(-.18,.55,.57),contour(.51,.52,.54),blue,matte,false)
 elseif id=="flip_flops" and style=="boot" then
  local side=if limb and limb.Name:find("Left") then -1 else 1
  local sole=C(45,44,42); local footbed=C(156,112,62)
  -- Tapered segmented outsole to avoid the rectangular plank silhouette.
  for _,row in ipairs({{0,.73,1.08},{-.47,.23,.91},{.43,.24,.86}}) do
   p("RubberSole",0,-.585,row[1],row[3],.17,row[2],sole,matte)
   p("Footbed",0,-.49,row[1],row[3],.07,row[2],footbed,matte)
  end
  local toe=V(-side*.17,.05,-.44)
  rod("ToePost",V(toe.X,-.43,toe.Z),toe,.085,trim,matte)
  for _,s in ipairs({-1,1}) do rod("VStrap",toe,V(s*.51,-.21,.10),.105,blue,matte) end
 elseif id=="flip_flops" and style=="leg" and limb and (limb.Name=="Left Leg" or limb.Name=="Right Leg") then
  p("RubberSole",0,-.54,-.07,1.1,.08,1.20,black,matte)
  for _,s in ipairs({-1,1}) do rod("VStrap",V(0,-.39,-.55),V(s*.52,-.47,.14),.10,blue,matte) end
 end
end
-- The sandal slot does not replace the player's existing shorts/pants.
-- Bare default avatars and the gallery mannequin receive lightweight
-- sand-coloured shorts so the desert outfit is always a complete outfit.
local function desertShorts(parent,limb)
 local name=limb.Name
 local _,_,_,_,_,_,band=sculpt(parent,limb,limb.Size)
 local color=C(116,105,84); local seam=C(91,81,65)
 if name=="LowerTorso" then
  band("ShortsWaist",contour(-.51,.525,.545),contour(.20,.52,.54),color,matte,false)
  band("Waistband",contour(.17,.53,.55),contour(.26,.53,.55),seam,matte,false)
 elseif name=="LeftUpperLeg" or name=="RightUpperLeg" then
  band("ShortsLeg",contour(-.41,.51,.515),contour(.51,.535,.535),color,matte,false)
  band("ShortsHem",contour(-.45,.52,.525),contour(-.37,.52,.525),seam,matte,false)
 elseif name=="Left Leg" or name=="Right Leg" then
  band("ShortsLeg",contour(-.04,.515,.525),contour(.51,.52,.53),color,matte,false)
 end
end
local function bronze(parent,limb,size)
 local p,_,_,_,_,ring,band=sculpt(parent,limb,size)
 local copper=C(166,101,54); local gold=C(216,155,84)
 band("BronzeBand",ring(-.43,.57,.57,0,0,8),ring(-.19,.57,.57,0,0,8),copper,metal,false)
 for _,y in ipairs({-.43,-.20}) do band("Rim",ring(y,.59,.59,0,0,8),ring(y+.045,.59,.59,0,0,8),gold,metal,false) end
 p("Clasp",0,-.31,-.61,.24,.22,.10,gold,metal)
end
function A.braceletIcon()
 local m=Instance.new("Model"); m.Name="bronze_bracelet"
 bronze(m,nil,V(1.1,1.4,1.1))
 m.PrimaryPart=m:FindFirstChildWhichIsA("BasePart",true); m.PrimaryPart.PivotOffset=m.PrimaryPart.CFrame:ToObjectSpace(CFrame.identity); return m
end
function A.applyBracelet(c,worn)
 local old=c:FindFirstChild("WildsBronzeBracelet"); local limb=c:FindFirstChild("LeftLowerArm") or c:FindFirstChild("Left Arm")
 if not worn or not limb then if old then old:Destroy() end; return end
 local fit=tostring(limb.Size); if old and old:GetAttribute("Fit")==fit then return end
 if old then old:Destroy() end
 local m=Instance.new("Model"); m.Name="WildsBronzeBracelet"; m:SetAttribute("Fit",fit); bronze(m,limb,limb.Size); m.Parent=c
end
local function relic(m,limb,size,id)
 local p,_,rod,_,_,ring,band=sculpt(m,limb,size)
 local gold,bone,coal,jade=C(229,163,45),C(225,205,163),C(41,32,28),C(31,128,125)
 if id=="ancient_skull" then
  local a,b,c=ring(-.28,.58,.59,0,0,10),ring(.32,.59,.61,0,0,10),ring(.57,.38,.41,0,0,10)
  band("Cranium",a,b,bone,matte);band("Dome",b,c,bone,matte)
  band("Seal",c,ring(.62,.02,.02,0,0,10),gold,metal)
  for _,s in ipairs({-1,1}) do
   p("Orbit",s*.225,0,-.543,.36,.32,.16,coal,matte,0,-s*14,s*9)
   p("Ember",s*.225,0,-.64,.14,.07,.04,jade,Enum.Material.Neon)
   p("Brow",s*.24,.21,-.54,.47,.13,.21,bone,matte,0,-s*14,s*12)
  end
  for i=-2,2 do p("Tooth",i*.132,-.36,-.51,.115,.23,.16,bone,matte) end
  p("Scarab",0,.39,-.56,.2,.2,.13,gold,metal,0,0,45)
 elseif id=="thorn_crown" then
  band("Diadem",ring(.23,.59,.62,0,0,10),ring(.38,.59,.62,0,0,10),gold,metal)
  for i=0,9 do
   local t=i*math.pi/5
   p("Thorn",math.sin(t)*.59,.51,math.cos(t)*.62,.15,if i%2==0 then .43 else .29,.18,gold,metal,0,math.deg(t),0,"WedgePart")
  end
 elseif id=="cursed_necklace" then
  for _,s in ipairs({-1,1}) do rod("Chain",V(s*.33,.48,-.38),V(0,-.08,-.64),.07,gold,metal) end
  p("Pendant",0,-.1,-.67,.23,.29,.1,coal,metal,0,0,45)
  p("Jewel",0,-.1,-.74,.14,.18,.07,jade,Enum.Material.Neon,0,0,45)
 else
  p("Leaves",0,0,0,.84,1.05,.25,bone,matte)
  for _,s in ipairs({-1,1}) do p("Cover",0,0,s*.16,.94,1.1,.07,C(87,52,58),fabric) end
  p("Spine",-.42,0,0,.16,1.13,.42,coal,matte)
  p("Sigil",0,0,-.22,.3,.3,.06,gold,metal,0,0,45)
  for i=0,3 do p("Tear",.12+i*.085,-.55,-.08,.07,.12+i%2*.16,.12,bone,matte,0,0,-12) end
 end
end
function A.relicIcon(id)
 local m=Instance.new("Model");m.Name=id;relic(m,nil,V(1.8,1.8,1.45),id)
 m.PrimaryPart=m:FindFirstChildWhichIsA("BasePart",true);m.PrimaryPart.PivotOffset=m.PrimaryPart.CFrame:Inverse();return m
end
function A.relics(c,crown,curse)
 local old=c:FindFirstChild("CryptRelics")
 local head=c:FindFirstChild("Head");local torso=c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso")
 local fit=tostring(crown)..tostring(curse)..tostring(head and head.Size)..tostring(torso and torso.Size)
 if old and old:GetAttribute("Fit")==fit then return end
 if old then old:Destroy() end
 if not crown and not curse then return end
 local m=Instance.new("Model");m.Name="CryptRelics";m:SetAttribute("Fit",fit)
 if crown and head then
  relic(m,head,head.Size,"thorn_crown")
  local peak=m:FindFirstChild("Thorn")
  local a,b=Instance.new("Attachment"),Instance.new("Attachment")
  a.Position=V(-.52,0,0);b.Position=V(.52,0,0);a.Parent=peak;b.Parent=peak
  local trail=Instance.new("Trail");trail.Attachment0=a;trail.Attachment1=b;trail.Enabled=false;trail.Lifetime=.23;trail.LightEmission=.9;trail.FaceCamera=true
  trail.Color=ColorSequence.new(C(255,249,127),C(255,181,22));trail.Transparency=NumberSequence.new(.12,1);trail.Parent=peak
 end
 if curse and torso then relic(m,torso,torso.Size,"cursed_necklace") end
 m.Parent=c
end
local function fisherShell(parent,limb,size,style)
 local box,_,rod,tri,_,ring,band,cap=sculpt(parent,limb,size)
 local navy,teal,ochre,rope,brass=C(29,49,61),C(40,107,110),C(226,143,48),C(246,218,161),C(207,163,77)
 if style=="head" then
  local brim=ring(.18,.78,.81,0,-.04,10)
  local crown=ring(.35,.56,.6,0,0,10)
  local top=ring(.61,.44,.47,0,0,10)
  band("OilskinBrim",brim,crown,ochre,fabric)
  band("Hat",crown,top,teal,fabric)
  cap("Crown",top,V(0,.66,0),teal,fabric)
  band("Ribbon",ring(.33,.58,.62,0,0,10),ring(.42,.54,.58,0,0,10),navy,fabric)
  for j,a in ipairs(brim) do rod("BrimCord",a,brim[j%10+1],.026,rope,fabric) end
  rod("Hook",V(.4,.48,-.4),V(.4,.31,-.51),.034,brass,metal)
  rod("Barb",V(.4,.31,-.51),V(.32,.37,-.56),.034,brass,metal)
  tri("Fly",V(.39,.43,-.45),V(.49,.71,-.39),V(.53,.54,-.34),ochre,fabric)
 elseif style=="chest" then
  box("Smock",0,0,0,1.045,1.01,1.07,navy)
  for _,side in ipairs({-1,1}) do
   box("Vest",side*.285,.02,-.53,.43,.93,.18,teal)
   box("Binding",side*.076,.02,-.64,.035,.92,.045,rope)
   box("Strap",side*.34,.28,-.65,.12,.43,.065,ochre,fabric,0,0,side*9)
   box("TacklePocket",side*.286,-.21,-.68,.35,.29,.22,navy)
   box("Flap",side*.286,-.13,-.795,.36,.12,.04,ochre,fabric,-8)
   box("Snap",side*.286,-.15,-.826,.045,.045,.04,brass,metal)
   box("Shoulder",side*.34,.49,0,.25,.09,1.14,teal)
  end
  for i=-1,1 do box("Clasp",0,i*.18,-.67,.17,.044,.055,brass,metal) end
  rod("FloatStem",V(-.19,.12,-.77),V(-.19,.38,-.77),.04,rope,fabric)
  box("Cork",-.19,.22,-.77,.065,.095,.13,C(243,81,54),matte)
 elseif style=="shoulder" then
  box("Sleeve",0,.18,0,1.07,.59,1.09,teal)
  box("Cuff",0,-.11,0,1.09,.09,1.11,ochre)
 elseif style=="leg" and (not limb or not limb.Name:find("Upper")) then
  local r6=limb and not limb.Name:find("Lower")
  box("Wader",0,if r6 then -.26 else -.04,0,1.06,if r6 then .46 else .91,1.08,teal)
  box("BootRim",0,if r6 then -.06 else .37,0,1.14,.11,1.15,ochre)
  box("Buckle",0,if r6 then -.1 else .31,-.59,.26,.105,.06,brass,metal)
  if r6 then box("Sole",0,-.46,-.1,1.12,.11,1.34,navy,matte) end
 elseif style=="boot" then
  box("Shoe",0,0,-.025,1.09,1.04,1.12,teal)
  box("Toe",0,-.09,-.44,1.1,.8,.38,navy,matte,7)
  box("Tread",0,-.47,-.045,1.13,.24,1.22,navy,matte)
  box("Welt",0,-.35,-.045,1.14,.08,1.23,ochre)
 end
end
local function shell(parent,limb,size,style,id)
 local set=Items.armorSet(id)
 if id=="ancient_skull" then relic(parent,limb,size,id)
 elseif set=="fisher" then fisherShell(parent,limb,size,style)
 elseif set=="desert" then desertShell(parent,limb,size,style,id)
 elseif set=="iron" then ironShell(parent,limb,size,style,false)
 elseif palettes[set] then customShell(parent,limb,size,style,set) end
end
function A.icon(kind)
 local m=Instance.new("Model"); m.Name=kind
 local d=Items.Definitions[kind]; if not d or d.kind~="armor" then return m end
 if d.slot=="head" then shell(m,nil,Vector3.new(1.7,1.65,1.45),"head",kind)
 elseif d.slot=="chest" then shell(m,nil,Vector3.new(2.0,2.1,.85),"chest",kind)
 elseif kind=="flip_flops" then
  for _,x in ipairs({-.48,.48}) do
   local temp=Instance.new("Model"); temp.Parent=m; shell(temp,nil,V(.83,.70,1.18),"boot",kind)
   for _,part in ipairs(temp:GetDescendants()) do if part:IsA("BasePart") then part.CFrame+=V(x,.38,0) end end
  end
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
local function hidesCosmetic(item,character,gear,slot)
 slot=slot or cosmeticSlot(item,character)
 local id=slot and gear[slot]
 if not id then return false end
 if id=="tank_top" then
  if item:IsA("Shirt") or item:IsA("ShirtGraphic") then return true end
  if not item:IsA("Accessory") then return false end
  local kind=item.AccessoryType.Name
  return kind=="Shirt" or kind=="TShirt" or kind=="Jacket" or kind=="Sweater"
 elseif id=="flip_flops" then
  if not item:IsA("Accessory") then return false end
  local kind=item.AccessoryType.Name
  if kind=="LeftShoe" or kind=="RightShoe" then return true end
  local handle=item:FindFirstChild("Handle")
  return handle~=nil and (handle:FindFirstChild("LeftFootAttachment")~=nil or handle:FindFirstChild("RightFootAttachment")~=nil)
 elseif id=="sunglasses" then
  if not item:IsA("Accessory") then return false end
  local kind=item.AccessoryType.Name
  if kind=="Face" then return true end
  if kind~="Unknown" then return false end
  local handle=item:FindFirstChild("Handle")
  return handle~=nil and (handle:FindFirstChild("FaceFrontAttachment")~=nil or handle:FindFirstChild("FaceCenterAttachment")~=nil)
 end
 return true
end
local function hasBottoms(character)
 for _,item in ipairs(character:GetChildren()) do
  if item:IsA("Pants") and item.PantsTemplate~="" and not item.PantsTemplate:match("://0$") then return true end
  if item:IsA("Accessory") then
   local kind=item.AccessoryType.Name
   if kind=="Pants" or kind=="Shorts" or kind=="DressSkirt" then return true end
  end
 end
 return false
end
local function syncCosmetics(character,gear)
 local state=cosmetics[character]
 -- Restore each newly uncovered region even if another armor slot remains occupied.
 if state then
  for _,item in ipairs(state.folder:GetChildren()) do
   local slot=state.slots[item] or cosmeticSlot(item,character)
   if not hidesCosmetic(item,character,gear,slot) then
    restore(item,character); state.slots[item]=nil
   end
  end
 end
 if not (gear.head or gear.chest or gear.legs) then return end
 for _,item in ipairs(character:GetChildren()) do
  local slot=cosmeticSlot(item,character)
  if hidesCosmetic(item,character,gear,slot) then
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
function A.apply(character,gear,skin)
 if not character then return end
 -- Run even on cached armor fits: avatar appearance can finish loading after equipment.
 syncCosmetics(character,gear)
 local old=character:FindFirstChild("WildsArmor")
 local shorts=(gear.legs=="flip_flops" or (not gear.legs and gear.chest=="tank_top")) and not hasBottoms(character)
 local signature={"wrap-v6",tostring(shorts),skin and skin.id or ""}
 if shorts then
  for _,name in ipairs({"LowerTorso","LeftUpperLeg","RightUpperLeg","Left Leg","Right Leg"}) do
   local limb=character:FindFirstChild(name)
   if limb and limb:IsA("BasePart") then table.insert(signature,name..tostring(limb.Size)) end
  end
 end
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
    if limb and limb:IsA("BasePart") then
     local before=#m:GetChildren()
     shell(m,limb,limb.Size,entry[2],gear[slot])
     if Items.armorSet(gear[slot])=="iron" then for i,part in ipairs(m:GetChildren()) do if i>before and part:IsA("BasePart") then part:SetAttribute("AtelierIron",true) end end end
    end
   end
  end
 end
 if gear.chest and (not gear.legs or (gear.chest=="tank_top" and gear.legs=="flip_flops")) then
  local lower=character:FindFirstChild("LowerTorso")
  if lower and lower:IsA("BasePart") then
   local before=#m:GetChildren(); shell(m,lower,lower.Size,"waist",gear.chest)
   if Items.armorSet(gear.chest)=="iron" then for i,part in ipairs(m:GetChildren()) do if i>before and part:IsA("BasePart") then part:SetAttribute("AtelierIron",true) end end end
  end
 end
 if shorts then
  for _,name in ipairs({"LowerTorso","LeftUpperLeg","RightUpperLeg","Left Leg","Right Leg"}) do
   local limb=character:FindFirstChild(name)
   if limb and limb:IsA("BasePart") then desertShorts(m,limb) end
  end
 end
 if skin then require(game:GetService("ReplicatedStorage"):WaitForChild("CosmeticVisuals")).armor(m,skin,Items.armorSet(gear.head)=="iron" or Items.armorSet(gear.chest)=="iron" or Items.armorSet(gear.legs)=="iron") end
 m.Parent=character
end
return A

