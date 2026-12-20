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
 if c==3 then
  local function sword(x,h,w,tilt)
   local function at(y) return x-y*sin(tilt),y*cos(tilt) end
   local function bar(y,width,height,d,col,z)
    local u,v=at(y); block(u,v,z or 0,width,height,d,col,tilt)
   end
   bar(-1.42,.23,1.4,.24,dark)
   for j=1,6 do bar(-2+j*.18,.26,.057,.27,b) end
   local px,py=at(-2.08); jewel(px,py,0,.39,.53,b)
   local u,v=at(h*.5-.86)
   cut(u,v,0,w,h,.41,a,tilt,.63,.02,4)
   bar(-.78,w*1.98,.2,.48,b)
   local dx,dy=at(-.74); jewel(dx,dy,.26,w*.59,.8,dark,tilt); jewel(dx,dy,.39,w*.39,.58,e,tilt)
   local ux,uy=at(h*.41-.61); jewel(ux,uy,.185,.13,h*.75,e,tilt)
   pair(function(s)
    jewel(dx+s*w*.91,dy+.14,0,.28,.72,b,-s*.44)
    if r>=4 then
     for j=1,3 do
      local xx,yy=at(-.54+j*.37)
      jewel(xx+s*w*(.57-j*.055),yy,.06,.3,.97-j*.09,(j==1 and b or a),-s*.54)
     end
    end
   end)
  end
  if i==2 or i==8 or i==13 then
   block(0,0,0,.3,1.22,.34,dark)
   pair(function(s)
    beam(0,0,-.4,1.05*s,0,.28,.34,a); beam(-.4,1.05*s,.41,2.08*s,0,.21,.26,b)
    jewel(.41,2.08*s,0,.34,.74,e,-s*.69)
    beam(.41,2.08*s,1,0,0,.035,.035,white)
    jewel(-.38,.92*s,.19,.35,.72,e,-s*.38)
   end)
   block(.05,0,0,3.7,.095,.1,b); jewel(-1.77,0,0,.42,1,e,pi/2)
   if i==8 then block(.55,0,.1,2.61,.5,.47,a); block(1.3,-.26,.12,.35,.94,.32,dark,.42) end
  elseif i==3 or i==9 then
   sword(-.68,2.87,.82,.21); sword(.68,2.87,.82,-.21)
  elseif i==4 or i==17 then
   block(0,-.72,0,.19,3.55,.22,b)
   ring(0,1.28,0,.81,.14,b,10)
   jewel(0,1.28,0,.92,1.52,e)
   pair(function(s)
    for j=1,4 do jewel(s*(.6+j*.19),.63+j*.28,0,.29,.92,a,-s*.77) end
   end)
   for j=1,3 do jewel(0,.34-j*.36,.16,.34-j*.045,.51,e) end
  elseif i==10 then
   block(0,-.51,0,.29,3.54,.31,b)
   block(0,1.07,0,2.9,1.58,1.3,a)
   pair(function(s) block(s*1.41,1.07,0,.48,1.97,1.56,dark)
    block(s*1.15,1.07,0,.12,1.8,1.4,e) end)
   block(0,1.07,.69,1.13,1.13,.16,b,.785); jewel(0,1.07,.85,.83,1.29,e)
  elseif i==12 or i==16 then
   pair(function(s)
    cut(s*1.22,-.32,0,2.03,2.77,1.73,a,0,.76,.93,6)
    block(s*1.22,-1.18,0,1.88,.45,1.71,b)
    for j=-1,2 do
     block(s*(1+j*.48),.96,0,.45,1.16,.97,a)
     jewel(s*(1+j*.48),1.47,0,.45,1.16,e)
    end
    jewel(s*1.22,0,.84,.74,1.31,e); block(.36*s,.12,.6,.63,1.05,.73,b,.44*s)
   end)
  elseif i==15 then
   block(.59,-.64,0,2.5,.57,.54,b,.25)
   block(-.71,.25,0,2.5,1.13,1,a)
   block(.26,-.26,0,.28,.89,.33,b)
   for j=0,4 do jewel(-1.76+j*.43,1,0,.38,1.31,e,.5) end
   block(-1.97,.25,0,.31,1.33,1.26,b)
   block(.95,-1,0,.44,1.18,.42,dark,.31)
  else
   sword(0,3.6,(i==11 and 1.22 or .64+r*.07),0)
   if i==6 then
    pair(function(s)
     for k=1,4 do
      jewel(s*(.44-k*.055),.23+k*.47,.04,.23,.76,b,-s*.57)
     end
    end)
    block(0,.31,.3,.68,.43,.14,dark,.785)
    jewel(0,.32,.41,.54,.39,e)
    jewel(0,.32,.54,.09,.34,dark)
   end
   if i==18 then ring(0,1.51,-.28,1.18,.115,b,16); jewel(0,1.51,.21,.52,.68,dark) end
   if i==11 then
    pair(function(s) block(s*.59,.49,0,.13,2.39,.32,b); jewel(s*.59,1.76,0,.23,1.28,e) end)
   end
  end
 elseif c==1 then
  local fort=i==7 or i==8 or i==10 or i==12 or i==13 or i==15 or i==18
  block(0,-1.23,0,4,.32,3.1,dark)
  block(0,-.14,0,3.25,2.02,2.61,a)
  for j=1,4 do block(0,-1.05+j*.44,0,3.32,.067,2.68,b) end
  block(0,-.38,1.39,.88,1.44,.15,dark)
  block(0,-.45,1.486,.67,1.21,.07,a); jewel(.21,-.42,1.56,.1,.15,gold)
  for j=1,2 do block(0,-1.21-j*.14,1.51+j*.22,1.46,.28,.55,b) end
  pair(function(s)
   block(s*1.54,-.14,0,.23,2.1,2.8,b)
   block(s*.99,.05,1.41,.59,.82,.14,dark)
   block(s*.99,.05,1.5,.44,.66,.06,e)
   block(s*.99,.05,1.55,.06,.71,.06,dark)
   block(s*.99,.05,1.56,.5,.065,.06,dark)
   if fort then
    block(s*1.55,.22,.76,.74,2.86,1.51,a)
    block(s*1.55,1.5,.76,.88,.37,1.63,b)
    jewel(s*1.55,.62,1.56,.26,1,e)
    if r>=3 then cut(s*1.55,2,.76,1.2,1.35,1.84,b,0,1,0,4) end
   end
  end)
  if fort then
   block(0,.95,0,3.8,.29,2.95,b)
   for j=-2,2 do block(j*.49,1.19,1.26,.29,.44,.44,a) end
   if i==18 or i==8 then cut(0,1.43,-.12,2.28,1.8,2.32,b,0,.78,0,8); jewel(0,2.48,-.12,.44,.88,e) end
  elseif i==4 or i==6 then
   cut(0,1.49,0,5.55,2.05,4.65,i==4 and a or b,0,.91,.24,8)
   for j=1,9 do jewel(2.06*cos(j*2.1),1.31+.31*sin(j*4),1.85*sin(j*2.1),.53,.56,i==4 and white or e) end
   if i==6 then
    pair(function(s) cut(s*1.65,1.98,0,2.34,2.38,2.41,"659A4D",0,.38,0,7) end)
    cut(0,2.87,0,2.8,2.54,2.6,b,0,.4,0,7)
   end
  else
   pair(function(s)
    block(s*.99,1.27,0,2.44,.33,3.32,b,-s*.54)
    block(s*1.02,1.42,0,2.4,.17,3.4,a,-s*.54)
    if r>=3 then jewel(s*1.94,1,1.56,.29,1,e,-s*.33) end
   end)
   cut(0,1.18,0,3.46,1.24,3.02,a,0,1,0,4)
   block(0,1.94,0,.35,.31,3.65,b)
   if i==3 then block(0,2.11,0,2.61,.24,2.51,dark); cut(0,2.55,0,3.55,.88,3.39,b,0,1,0,4) end
   if i==11 or i==9 or i==16 then for j=-2,2 do jewel(j*.62,1.68-math.abs(j)*.32,1.72,.32,.9,e) end end
  end
  if i==12 or i==18 then
   pair(function(s)
    for k=1,3 do
     jewel(s*(1.51+k*.25),1.95-k*.37,1.23,.39,1.65-k*.22,b,-s*.49)
     jewel(s*(1.76+k*.25),2.25-k*.37,1.28,.16,.47,e,-s*.49)
    end
   end)
   if i==12 then
    ring(0,1.76,0,.69,.11,e,10)
    jewel(0,1.76,0,.55,1.21,b)
   end
  end
  if i==2 then
   for j=-3,3 do
    block(j*.415,-.1,1.36,.16,2,.13,"BAD976")
   end
  elseif i==5 or i==17 then
   pair(function(s)
    beam(1.68*s,-1.09,1.96*s,1.66,1.23,.22,.21,b)
    for k=1,4 do jewel((1.89+.22*(-1)^k)*s,.15+k*.4,1.28,.41,.88,e,s*(-1)^k*.79) end
   end)
  elseif i==11 then
   pair(function(s)
    for k=0,2 do beam(s*(.61+k*.46),-.71+k*.22,s*(1.07+k*.46),-.49+k*.22,1.54,.07,.08,e) end
   end)
  elseif i==4 then
   for j=-2,2 do cut(j*.78,1.61+(j%2)*.3,1.75-math.abs(j)*.23,.38,.37,.5,white) end
  elseif i==10 then
   for j=-1,1 do jewel(j*.37,1.5,1.23,.32,1.44,white,-j*.3) end
  end
 elseif c==2 then
  local hood=i==2 or i==4 or i==6 or i==9 or i==15 or i==18
  cut(0,.04,0,2.51,2.27,1.61,a,0,.67,1,6)
  block(0,-.93,0,1.94,.32,1.43,dark)
  block(0,-.92,.76,.47,.45,.18,b,.785)
  cut(0,1.86,0,1.83,1.79,1.73,a,0,.74,.54,7)
  block(0,1.82,.8,1.36,.53,.19,dark)
  pair(function(s)
   block(s*.34,1.82,.91,.47,.095,.05,e,s*.17)
   block(s*.75,1.56,.6,.24,1.17,.51,b,s*.23)
   block(s*.61,-1.62,0,.83,1.23,1.07,a)
   block(s*.61,-2.23,.13,.85,.59,1.39,dark)
   block(s*.61,-1.62,.58,.59,.57,.14,b,.785)
   block(s*1.47,.03,0,.61,1.82,.87,dark,s*.12)
   block(s*1.58,-.46,0,.74,.77,1,a,s*.12)
   cut(s*1.37,.85,0,1.35,1.23,1.72,b,-s*.18,.92,.24,5)
   for j=1,2 do beam(0,.43-j*.39,s*.97,.96-j*.39,.79,.15,.19,b) end
   if r>=4 then
    jewel(s*1.6,1.47,0,.53,1.39,e,-s*.44)
    block(s*.83,-.86,-.68,1.23,3.31,.17,a,s*.27)
    if i==18 or i==16 then for j=1,4 do jewel(s*(1.37+j*.28),1.58-j*.35,-.72,.59,2.52,white,-s*.67) end end
   end
   if not hood and r>=2 then
    beam(.56*s,2.35,1.22*s,2.68,0,.33,.49,b)
    jewel(1.2*s,2.93,0,.39,1.03,b,s*.19)
   end
  end)
  if hood then
   cut(0,2.78,0,2.42,1.4,2.23,a,.14,1,0,6)
   if i==4 or i==15 or i==18 then cut(0,2.32,0,3.07,.25,2.85,b,0,1,1,8) end
  else block(0,2.03,.91,.18,1.16,.19,b) end
  if i==12 then
   pair(function(s)
    for k=1,3 do
     jewel((1.1+k*.42)*s,1.48-k*.22,.35,.48,1.76,b,-s*.46)
     jewel((1.06+k*.42)*s,1.41-k*.22,.51,.23,1.56,e,-s*.46)
    end
   end)
   ring(0,1.6,-1.18,2.07,.135,e,14)
  elseif i==6 then
   block(1.71,.21,.79,.12,5.18,.14,dark,-.06)
   for j=0,5 do
    jewel(1.88-j*.48,2.95+sin(j*.76)*.34,.83,.76,.4,b,-.1+j*.08)
   end
  elseif i==18 then ring(0,2.57,-.78,1.69,.1,gold,16) end
  if i==5 or i==6 then
   block(0,1.41,.91,.77,.48,.34,white)
   for j=-1,1 do block(j*.21,1.26,1.1,.062,.24,.04,dark) end
  end
  jewel(0,.37,.93,.61,.97,e)
 elseif c==4 then
  local function eyes(x,y,z,w,col)
   pair(function(s)
    block(x+s*w,y,z,.14,.26,.1,col,-s*.15)
    block(x+s*w+.027,y+.06,z+.055,.052,.075,.026,white)
   end)
  end
  if i==1 or i==7 then
   cut(0,-.36,-.56,1.94,2.24,2.67,a,0,.29,.32,7)
   cut(0,.58,.69,1.82,1.69,1.88,a,0,.33,.38,7)
   cut(0,.29,1.46,1.14,.81,.83,b,0,.27,.2)
   eyes(0,.66,1.42,.43,dark)
   jewel(0,.38,1.91,.24,.2,dark)
   pair(function(s)
    cut(s*.46,1.96,.43,.61,2.31,.65,a,-s*.2,.46,.22)
    jewel(s*.46,2,.72,.29,1.57,"EBA39D",-s*.2)
    cut(s*.81,-.86,-.59,.98,1.49,1.58,b,0,.36,.19)
    cut(s*.38,-1.18,.73,.61,.58,1.35,b,0,.61,.23)
   end)
   cut(0,-.48,-1.78,.88,.94,.98,white)
  elseif i==5 or i==13 then
   cut(0,0,-.45,2.55,2.41,3.8,a,0,.52,.42,8)
   cut(0,.09,1.33,2.11,1.92,2.3,b,0,.51,.27,6)
   cut(0,-.21,2.33,1.32,.84,.79,a,0,.58,.5)
   eyes(0,.31,2.02,.56,dark)
   pair(function(s)
    jewel(s*.28,-.17,2.7,.14,.24,dark)
    jewel(s*.83,-.02,2.35,.26,1.03,white,-s*.3)
    jewel(s*.79,.98,1.35,.58,1.02,a,-s*.54)
    for _,z in ipairs({-1.43,.66}) do cut(.74*s,-1.08,z,.62,1.41,.8,dark,0,.63,.92) end
   end)
   for j=0,4 do jewel(0,1.15,-1.57+j*.5,.68,1+sin(j*.8),i==5 and e or b) end
  elseif i==4 or i==14 then
   cut(0,0,0,2.47,2.12,3.12,a,0,.43,.35,8)
   for j=-1,1 do block(0,j*.56,1.16,1.92,.25,.46,b) end
   eyes(0,.19,1.5,.51,dark)
   pair(function(s)
    cut(s*1.41,.89,-.1,1.21,2.25,.41,"C2F9FF",-s*.71,0,.34)
    jewel(s*.68,1.25,.6,.21,1.04,b,-.45*s)
   end)
  elseif i==10 then
   beam(0,-1.8,-.44,.58,0,.45,.58,b)
   for j=1,8 do local u=j*pi/4; jewel(1.27*cos(u),.78+1.27*sin(u),0,.82,1.88,e,u-pi/2) end
   cut(0,.8,.18,2.51,2.38,1.51,a,0,.36,.34,8)
   block(0,.8,.99,1.86,.78,.2,dark)
   for j=-2,2 do jewel(j*.35,.8+.28*(-1)^j,1.12,.26,.52,white) end
  elseif i==3 or i==9 or i==15 then
   cut(0,1.28,0,2.28,2.08,1.81,b,0,.55,.51,7)
   block(0,.56,.44,1.41,.54,.96,b)
   block(0,-.77,0,.38,2.36,.45,a)
   for j=1,3 do block(0,-.4*j,0,2.26-.21*j,.21,.83,b) end
   pair(function(s)
    block(s*.48,1.39,.76,.57,.56,.3,dark,-s*.23)
    jewel(s*.48,1.37,.96,.22,.31,e)
    block(1.21*s,-.77,0,.34,1.98,.48,b,.16*s)
    block(.54*s,-2.21,0,.41,1.43,.54,b,.12*s)
    jewel(s*.72,2.24,0,.53,1.27,a,-s*.45)
   end)
   for j=-2,2 do block(.25*j,.53,.94,.065,.26,.07,dark) end
  elseif i==6 or i>=16 then
   cut(0,-.52,0,2.9,3.32,2.04,a,0,.88,.83,6)
   cut(0,.96,0,2.31,2.09,2.14,a,0,.72,.55,6)
   jewel(0,-.38,1.03,.86,1.4,e)
   for j=-2,2 do jewel(j*.43,2.07,0,.58,1.68-.37*math.abs(j),i==18 and gold or b,-j*.23) end
   pair(function(s)
    beam(.67*s,1.48,1.94*s,2.11,0,.3,.43,b)
    jewel(1.74*s,2.22,0,.24,1.42,b,s*.12)
    cut(1.97*s,-.49,0,1.28,2.61,1.33,a,s*.32,.64,.55)
    cut(1.56*s,.57,0,1.81,1.5,1.86,b,-s*.29,.42,0,6)
    block(.44*s,1,1,.61,.19,.12,e,s*.31)
    jewel(s*.89,-2,0,.84,1.88,b,s*.29)
   end)
   if i==18 then ring(0,1.31,-1,2.01,.15,gold,14) end
  else
   cut(0,0,0,3.55,2.88,3.12,a,0,.77,.29,9)
   eyes(0,0,1.45,.52,dark)
   block(0,-.26,1.58,.4,.105,.08,dark)
   for j=-2,2 do jewel(j*.62,1.22-.15*math.abs(j),0,.55,1.39-.26*math.abs(j),b,-j*.24) end
   if r>=5 then ring(0,0,-.6,2.08,.13,e,12); jewel(0,.73,1.27,.56,.72,e) end
  end
 else
  if i==4 or i==5 or i==14 then
   for j=1,6 do
    local x,y=1.38*sin(j*1.06),1.38*cos(j*1.06)
    for k=1,(i==4 and 2 or 5) do
     local u=k*1.257
     jewel(x+sin(u)*.26,y+cos(u)*.26,0,.32,.65,k==2 and white or e,-u)
    end
    jewel(x,y,.15,.26,.35,gold)
   end
   return
  elseif i==9 or i==10 or i==15 then
   for j=1,9 do
    local u=j*pi/4.5
    local size=j%2==0 and 1.84 or 1.1
    jewel(1.28*sin(u),1.28*cos(u),0,.42,size,e,-u)
    jewel(1.9*sin(u),1.9*cos(u),.14,.19,.34,white)
   end
   if i==9 then
    beam(.5,1.6,-.36,0,.24,.35,.32,white); beam(.36,0,-.5,-1.6,.24,.35,.32,white)
    block(0,0,.24,1,.31,.35,white)
   else jewel(0,0,0,1.23,1.68,white) end
   return
  elseif i==16 or i==17 or i==6 then
   for k=-1,1 do for j=-6,6 do
    local y=sin(j*.48+k*.7)*.61+k*.74
    jewel(j*.33,y,k*.24,.31,.69+.26*cos(j*.53),k==0 and white or e,-.36)
   end end
   return
  end
  for j=1,14 do
   local u=j*.44
   local dist=.29+j*.106
   local x,y=cos(u)*dist,sin(u)*dist
   local size=.15+j*.028
   jewel(x,y,.6*cos(u),size,size*(1+i%3),j%3==0 and white or e,u)

  end
  if i==12 or i==18 then cut(0,0,0,1.64,1.64,1.64,dark,0,.46,.46,8); ring(0,0,0,.88,.1,e,12)
  elseif i<4 then pair(function(s) block(s*.37,s*.35,0,.47,.88,.22,e,-.21*s); block(.37*s,s*.35-.65,0,.39,.24,.22,white) end)
  else for j=1,4 do jewel(0,0,0,.21,2.25-j*.25,j==1 and white or e,j*pi/4) end end
 end
end
return Art
