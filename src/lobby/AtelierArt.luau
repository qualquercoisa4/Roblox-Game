-- Local-space shape recipes. Z faces the viewer. Each call feeds either one
-- rigid part or a low-poly tapered solid to the viewport renderer.
local Art={}
local sets={
 {"976143 F4B871 87C066","4B825C D8D07A 8CFFB2","922339 F4C462 45DDC9","B93E41 FFF4CB FFAD65","275047 E0AF59 59FBC1","633E32 B0DB71 7CFFB2",
 "A84F3B E0AB7F FFE6B7","D09458 743939 73DFCE","59ACD3 D9FCFF 89FFFF","474059 F6DBB6 D8FF85","163570 438DD8 FF68CD","261E47 8D52E1 EB85FF",
 "DBDEE4 B09769 6CD6F8","393044 B68452 FFAB6B","B77B28 FFDB76 90E7FF","992B4F F5AF69 FF3765","34564A F2C05A A1FB78","CFECFF FFD27A 53CFFF"},
 {"79422C C68551 FFBA63","5F735E B98956 FFE6A3","BD8A53 F4D988 4BE7CE","3861AB B9EFFF 65FFFF","333449 FFE2BB A1FF73","241A42 D0AAF9 E83BFB",
 "303849 8894A4 FFB354","94482E FCA759 A4E2D4","241E3F 6650A2 D36BFF","3C2934 98534A FF5720","244943 F4AF54 83FF94","211C39 B83D58 FF4A99",
 "BDDBE7 5784A4 B7FFFF","5A6577 E8B464 A6E6FF","9B2141 F4B259 FF7266","174054 54CDCC 96FFF3","7F1534 F9B65B FF385C","D2E5FA FFCF64 67CEFF"},
 {"A65535 D89A61 EAC987","54845C DEDD74 B4FB91","52AED3 D5F9FF 79FFFF","603390 F0AF57 EC82FF","159778 F2CF78 70FFBE","351C45 C35270 FF4259",
 "BE6541 FECA70 7AA7B4","495364 C38748 FFC95D","9E173B E79B60 FF4B5C","362438 9D4C3A FF6027","17477D B4E8FB 43FBFF","5D2137 FFA044 FF443C",
 "B9712A FFE099 5DE5FF","A44268 FFCEC9 FF7AAF","295C4D C99854 BFE04E","326899 C4F7FF 5DF7FF","E2EFFF FFD26A 40CCFF","352059 FDC159 EF69FF"},
 {"92593E F3C496 45242B","E88E27 FFE785 FFF3A0","557452 E1D8A2 C6FF51","4C5268 FBC147 87EEFF","3776A6 92EBFF ECFFFF","753454 F998B9 FFE3CA",
 "E3CEAE 704637 322433","373243 74656D FF8754","452E35 C06C43 FF5923","115477 62F9BE FF72CF","991635 FF5F75 FFDACE","271747 9858FF EB9AFF",
 "F3DFD0 FFAD9F A8425D","057B68 69E998 FFFCAA","4266AE 8FD8FF F2FFFF","246563 91F9D7 CAFFFB","213E57 40C9CB A5FFF1","463780 FECB6A E0EEFF"},
}
local colors={"CC956A","8FE154","70E8FF","E87CFF","FF8AAC","68FFC9","CCDDF1","FF8235","7DB3FF","FF6224","5DEBFF","C379FF","FFDA64","FF92AD","FFF199","56FACC","FFE6AB","E559F3"}
local dark,white,gold="192033","FFF3D2","FFBC46"
local sin,cos,pi=math.sin,math.cos,math.pi
function Art.palette(item)
 local c,i=item.category,item.index
 if sets[c] then return sets[c][i]:match("(%x+) (%x+) (%x+)") end
 return dark,white,colors[i]
end
function Art.draw(item,emit)
 local c,t,r=item.category,item.tier,item.rank
 local i=item.index or 1
 local a,b,e=dark,white,colors[i]
 if sets[c] then a,b,e=sets[c][i]:match("(%x+) (%x+) (%x+)") end
 local group=0
 local function block(x,y,z,w,h,d,col,angle)
  emit(group,x,y,z,w,h,d,col,angle or 0,0,1,1)
 end
 local function cut(x,y,z,w,h,d,col,angle,low,high,sides)
  emit(group,x,y,z,w,h,d,col,angle or 0,sides or 5,low or 0,high or 0)
 end
 local function beam(x,y,u,v,z,w,d,col)
  block((x+u)/2,(y+v)/2,z,w,math.sqrt((u-x)^2+(v-y)^2),d,col,math.atan2(x-u,v-y))
 end
 local function jewel(x,y,z,w,h,col,angle)
  cut(x,y,z,w,h,w*.64,col,angle,0,0,4)
 end
 local function ring(x,y,z,rad,width,col,n)
  for j=1,n do
   local ang=j*2*pi/n
   block(x+cos(ang)*rad,y+sin(ang)*rad,z,width,2*rad*math.tan(pi/n),width,col,ang)
  end
 end
 local function pair(fn) fn(-1); fn(1) end
 if not r then
  -- Lid, trim and crest rotate together about the rear hinge.
  a=({"86442B","405575","A65B22"})[t]
  b=({"D9944A","BDD7EE","FFCF54"})[t]
  e=({"77FFB3","69DFFF","FF727D","B6FF69","C78CFF"})[c]
  block(0,-.54,0,3.6,1.7,2.3,dark)
  for row=0,2 do
   block(0,-1+row*.46,0,3.65,.415,2.34,a)
  end
  for _,y in ipairs({-1.34,.19}) do block(0,y,0,3.88,.19,2.51,b) end
  pair(function(s)
   block(1.41*s,-.58,0,.34,1.48,2.53,b)
   for _,y in ipairs({-1.08,-.07}) do jewel(1.41*s,y,1.29,.13,.13,dark) end
   block(1.88*s,-.56,0,.12,.43,.94,dark)
   block(1.98*s,-.55,0,.11,.14,.81,b)
   if t>=2 then
    block(1.7*s,-1.44,0,.42,.3,2.3,dark)
    beam(.6*s,-.62,1.24*s,-.13,1.21,.125,.12,b)
   end
  end)
  block(0,.294,0,3.33,.04,2.12,e)
  group=1
  for j=0,3 do
   local depth=2.46-.123*j*j
   block(0,.44+j*.245,0,3.75,.25,depth,a)
   pair(function(s) block(1.41*s,.44+j*.245,0,.34,.263,depth+.09,b) end)
  end
  block(0,.355,0,3.88,.12,2.55,b)
  if t==3 then
   for j=-1,1 do cut(j*.62,1.34,0,.52,.95-.3*math.abs(j),.65,b,-j*.32,.65,0) end
   jewel(0,1.43,.28,.33,.52,e)
   pair(function(s)
    for j=1,3 do jewel(s*(1.62+j*.14),.38+j*.14,1.28,.25,.65,b,-s*.81) end
   end)
  end
  block(0,.19,1.38,1.14,1.14,.27,b,pi/4)
  block(0,.19,1.54,.94,.94,.11,dark,pi/4)
  if c==1 then
   block(0,.15,1.63,.12,.74,.08,e,-.55); block(.12,.42,1.63,.6,.23,.09,e,-.55)
  elseif c==2 then
   cut(0,.22,1.64,.73,.79,.2,e,0,0,.85,4)
  elseif c==3 then
   pair(function(s) block(0,.2,1.63,.12,.91,.085,e,s*.78); block(.18*s,.02,1.68,.37,.08,.06,b,s*.78) end)
  elseif c==4 then
   for j=-1,1 do jewel(j*.21,.16+j*.06,1.65,.16,.68,e,-.28) end
  else
   jewel(0,.19,1.65,.3,1,e); jewel(0,.19,1.66,.24,.87,white,pi/2)
  end
  return
 end
end
return Art
