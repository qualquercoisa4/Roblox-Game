-- Authored in each builder's own upright rest space, before camera rotation.
local G=require(script.Parent:WaitForChild("FacetedGeometry"))
local V,F,R=Vector3.new,CFrame.new,CFrame.Angles
local pi,sin,cos=math.pi,math.sin,math.cos
local metal,light,wood=Enum.Material.Metal,Enum.Material.Neon,Enum.Material.Wood
return function(m,item,a,b,e)
 local i,c=item.index,item.category
 local function box(cf,x,y,z,col,mat,wedge)
  local p=Instance.new(if wedge then "WedgePart" else "Part")
  p.Name="AtelierDetail"; p.Size=V(x,y,z); p.CFrame=cf
  p.Color=col; p.Material=mat or metal
  p.Anchored=true; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.CastShadow=false
  p.Parent=m
 end
 local function rod(u,v,w,col,mat)
  box(CFrame.lookAt((u+v)/2,v),w,w,(u-v).Magnitude,col,mat)
 end
 local function gem(cf,w,h,col)
  local top,low=cf*V(0,h*.72,0),cf*V(0,-h*.28,0)
  for k=1,5 do
   local function point(j) return cf*V(w*cos(j*pi*.4),0,w*sin(j*pi*.4)) end
   local u,v=point(k),point(k+1)
   G.triangle(m,u,v,top,col:Lerp(Color3.new(1,1,1),k*.065))
   G.triangle(m,u,v,low,col:Lerp(Color3.new(),.27))
  end
 end
 local function ring(cf,r,w,col,n)
  for j=1,n do
   box(cf*R(0,0,j*pi*2/n)*F(0,r,0),2*r*math.tan(pi/n)+.01,w,w,col,light)
  end
 end
 local function flower(cf,r)
  for j=1,5 do
   box(cf*R(0,0,j*1.257)*F(0,r*.54,0),r*.57,r*.91,r*.23,b,Enum.Material.SmoothPlastic)
  end
  box(cf*F(0,0,-r*.16),r*.47,r*.47,r*.37,e,light)
 end
 local function wings(cf,s,n,w)
  for j=1,n do
   box(cf*F(s*w*j*.5,-j*w*.26,0)*R(0,s*pi/2,s*(.38+j*.08)),w*.48,w*(n-j+1.8),w*.76,if j%2==0 then b else e,metal,true)
  end
 end
 if c==1 then
  for _,s in ipairs({-1,1}) do
   local x=s*5.65
   if i==4 then -- clusters of overhanging mushroom caps
    for k=0,2 do
     local f=F(x-s*k*1.14,12.4+k*.24,4-k*1.4)
     box(f,.66,2,.66,b,wood)
     G.ellipsoid(m,f*F(0,1,0),V(3.7,1.94,3.3),a,7,3)
     for j=-1,1 do box(f*F(j*.86,1.74,.66),.43,.21,.44,b) end
    end
   elseif i==5 or i==6 or i==17 then
    local u=V(x,0,6.5)
    for j=1,6 do
     local v=V(x+s*sin(j*1.9)*.72,j*2.18,6.6)
     rod(u,v,if i==6 then 1.35 else .62,a,wood)
     if j>2 then
      local tip=v+V(-s*(j-2),1,0)
      rod(v,tip,.45,b,wood)
      gem(F(tip)*R(0,0,s*.68),.68,2.2,e)
     end
     u=v
    end
    if i==6 then G.ellipsoid(m,F(s*3.4,14,0),V(10,6,14),b,8,4)
    elseif i==17 and s==1 then ring(F(0,12.7,6.7),2.3,.26,b,12)
    elseif i==5 then flower(F(x,7.7,7.2),1.25) end
   elseif i==9 then
    for j=0,5 do gem(F(s*(.55+j*1.09),11,6.65)*R(pi,0,0),.42,1.1+j%3,e) end
   elseif i==10 then
    for j=1,5 do
     local v=V(x,j*1.95,6.64)
     rod(v,v+V(-s*1.5,.55,0),.51,b)
     rod(v+V(-s*1.5,.55,0),v+V(-s*2.2,.3,0),.39,b)
    end
   elseif i==11 or i==16 then
    for j=-1,1 do gem(F(x+j*.83,12,5.6)*R(0,0,-j*.31),.94,if j==0 then 5 else 3,e) end
    if i==11 then
     for j=0,4 do rod(V(x,2*j,6.56),V(x-s*1.24,2*j+1,6.56),.18,e,light) end
    elseif s==1 then gem(F(0,10,6.85),1.22,2.76,a) end
   elseif i==12 then
    box(F(x,7,5.6),2,15,2,a)
    gem(F(x,15,5.6),1.5,4,e)
    for k=1,3 do box(F(s*(k*1.56-.72),12.6,6),1.1,1.65,1.2,b) end
   elseif i==13 then
    box(F(x,5.6,6.59),1.1,11.2,1.1,a,Enum.Material.Marble)
    for y=0,10,10 do box(F(x,y+.55,6.6),1.84,1.1,1.55,b,Enum.Material.Marble) end
    rod(V(0,15,6),V(s*7,11.9,6),.79,b)
   elseif i==14 then
    box(F(s*3.5,13.62,0)*R(0,0,-s*.5),8.6,.8,15,a,wood)
    for j=1,3 do box(F(s*6,12+j*.61,6),.41,.5,2.9-j*.55,b,wood) end
   elseif i==15 then
    for j=1,5 do box(F(s*3,11.5+j*.63,0),6,.65,14-2*j,b) end
    gem(F(x,12.7,6),.84,2.8,b)
   elseif i==18 then
    wings(F(x,12,5),s,5,1.25)
    gem(F(x,13,5),1,5,b)
   end
  end
  if i==18 then ring(F(0,14,0),4,.35,e,18); gem(F(0,14,0),1.9,6,b) end
 elseif c==2 then
  for _,s in ipairs({-1,1}) do
   local shoulder=F(s*1.48,1.25,0)
   if i==4 or i==15 or i==18 then
    for k=1,3 do gem(shoulder*F(s*k*.14,0,k*.29-.57)*R(0,0,-s*k*.26),.16,k*.38,e) end
    if i==15 then box(F(.42*s,-.64,.63)*R(-.22,0,s*.13),1,3.8,.14,a,Enum.Material.Fabric)
    elseif i==18 then wings(shoulder*F(0,0,.47),s,5,.41)
    else gem(F(.6*s,2.69,0)*R(0,0,-s*.44),.23,.84,b) end
   elseif i==5 or i==6 then
    rod(V(s*.46,2.3,0),V(s*1,2.94,0),.22,b)
    gem(F(s,3,0)*R(0,0,s*.4),.18,1.1,b)
    for k=1,4 do box(F(s*.29*k,-.8,.65)*R(-.18,0,s*.09),.36,4-k*.32,.13,a,Enum.Material.Fabric) end
    if i==6 then wings(shoulder,s,4,.37) end
   elseif i==9 then
    for j=1,3 do box(shoulder*F(s*.16*j,-.16*j,0)*R(0,0,-s*.51),.65,.23,1.27,b) end
    box(F(s*.56,1.26,.58)*R(-.4,0,s*.54),.35,2.1,.1,a,Enum.Material.Fabric)
   elseif i==10 or i==12 or i==17 then
    for k=1,3 do gem(shoulder*F(s*k*.21,.05,0)*R(0,0,-s*.25*k),.26,1.34-.21*k,if i==17 then a else e) end
    if i==12 then ring(F(s*1.7,1,-.63),.49,.1,e,10)
    elseif i==17 then gem(F(.38*s,1,-.73),.28,.91,e)
    else rod(V(0,.3,-.71),V(s*.77,1.24,-.71),.09,e,light) end
   elseif i==11 or i==13 or i==16 then
    for k=1,3 do
     local v=V(s*(.46+k*.21),2.17+k*.37,.09)
     rod(v-V(.21*s,.37,0),v,.14,b,wood)
     rod(v,v+V(s*.27,.18,0),.09,b,wood)
    end
    if i==13 then G.ellipsoid(m,shoulder,V(1.39,.88,1.38),a,7,3)
    elseif i==16 then wings(shoulder,s,3,.4)
    else flower(shoulder*F(0,0,-.64),.43) end
   elseif i==14 then
    wings(F(.56*s,2.57,0),s,3,.24)
    for j=1,3 do rod(V(0,.95-j*.25,-.65),V(s*.85,1.38-j*.25,-.65),.09,b) end
   end
  end
  if i==18 or i==12 then ring(F(0,2.54,.81),1.56,.092,e,18) end
 elseif c==3 then
  if i==4 or i==17 then
   ring(F(0,4,0),1.13,.105,b,12)
   for k=1,6 do gem(F(0,4,0)*R(0,0,k*pi/3)*F(0,1.2,0),.17,if i==17 then .84 else .56,e) end
   if i==17 then ring(F(0,4,0)*R(0,1.2,0),1.43,.08,e,14) end
  elseif i==9 then
   for _,p in ipairs(m:GetDescendants()) do
    if p.Name=="DaggerBlade" then
     for j=1,4 do gem(p.CFrame*F(.17,j*.24-.64,0)*R(0,0,-.92),.085,.36,e) end
    end
   end
  else
   for _,s in ipairs({-1,1}) do
    if i==5 then wings(F(.36*s,.71,0),s,3,.22)
    elseif i==6 then
     for j=1,5 do gem(F(.34*s,.75+j*.54,0)*R(0,0,-s*1.11),.15,.68,e) end
    elseif i==10 then
     for j=-1,1 do gem(F(1.37*s,3.15+j*.41,0)*R(0,0,-s*pi/2),.26,1.12,e) end
    elseif i==11 then
     ring(F(.68*s,.62,0),.39,.083,b,10)
     rod(V(.59*s,.96,0),V(.48*s,3.56,0),.105,b)
     for j=1,4 do box(F(s*.63,.85+j*.14,0),.25,.06,.25,e) end
    elseif i==12 or i==16 then
     for j=-1,1 do gem(F(s*.67+j*.29,.56,-.29)*R(-.49,0,-j*.19),.18,if i==12 then 1.12 else .76,e) end
     if i==12 then ring(F(s*.67,0,-.58),.43,.08,b,9) end
    elseif i==13 then
     for k=1,4 do gem(F(0,s*(.64+.24*k),-.23)*R(-1.18*s,0,0),.118,.8,b) end
    elseif i==14 then
     for j=1,3 do flower(F(.44*s,.57+j*.78,.17),.26) end
    elseif i==15 then
     for j=1,4 do gem(F(.51*s,.46,-.3-j*.35)*R(0,0,-s*1.23),.16,.69,e) end
    elseif i==18 then wings(F(.36*s,.68,0),s,4,.27) end
   end
   if i==18 then ring(F(0,3.4,.21),.91,.092,e,14) end
  end
 elseif c==4 then
  if i==4 then
   for _,s in ipairs({-1,1}) do
    ring(F(s*.46,.18,-1.65),.29,.07,b,8)
    for j=1,3 do box(F(s*.84,.12,.53*j-.43)*R(.26,0,0),.19,.96,.44,b) end
    rod(V(s*.46,.69,-.42),V(s*2.36,1.55,-.66),.12,b)
   end
  elseif i==5 or i==13 then
   for _,s in ipairs({-1,1}) do
    gem(F(s*.92,2.34,-3.64)*R(-.32,0,-s*.34),.25,1.98,if i==5 then e else b)
    if i==5 then
     for k=1,5 do gem(F(s*.82,3.85,k*.73-2.18)*R(.37,0,-s*.46),.47,1.29+.45*sin(k),b) end
    else
     for k=1,4 do gem(F(s*1.3,3.27,k*.56-2)*R(.86,0,-s*.8),.39,1.36,a) end
    end
   end
  elseif i==6 or i==17 or i==18 then
   for _,s in ipairs({-1,1}) do
    local tip=V(s*8,18,-2)
    rod(V(s*3,13,-2),tip,.87,b,wood)
    for k=1,4 do
     local v=tip+V(-s*k,1-k,-.47)
     rod(v,v+V(0,2.5,0),.55,b,wood)
     if i==6 then flower(F(v+V(0,1.98,-.6)),1.67)
     else gem(F(v+V(0,2.2,0)),.69,3,e) end
    end
    if i==18 then wings(F(s*7,12,1),s,5,1.64)
    elseif i==17 and s==1 then ring(F(s*6,3,-6),2.64,.25,e,14) end
   end
   if i==18 then ring(F(0,14,4),8.72,.42,b,22) end
  elseif i==9 or i==15 then
   for _,s in ipairs({-1,1}) do
    for k=1,3 do gem(F(s*(1.4+.27*k),4.88,.11)*R(0,0,-s*k*.34),.29,1.56-k*.18,e) end
    if i==15 then gem(F(s*.78,6.27,0)*R(0,0,-s*.41),.36,1.58,b)
    else rod(V(0,3.3,-.67),V(s*.88,4.42,-.67),.16,e,light) end
   end
  elseif i==10 then
   for j=1,12 do gem(R(0,0,j*pi/6)*F(0,2,.42)*R(-.56,0,0),.38,1.56,e) end
  elseif i==11 or i==12 then
   for j=1,10 do
    local f=R(0,j*pi/5,0)*F(0,4.85,4.76)*R(.82,0,0)
    gem(f,.83,if i==11 then 2.86 else 1.63,b)
   end
   if i==11 then gem(F(0,4.18,-6.16)*R(0,0,.21),1.1,2.62,a)
   else ring(F(0,4,-6.23),2.28,.23,e,15); ring(F(0,7,0)*R(pi/2,.44,0),6.95,.18,b,20) end
  elseif i==14 then
   for _,s in ipairs({-1,1}) do
    for k=1,3 do gem(F(s*.79,.52,k*.55-.69)*R(.35,0,-s*.87),.23,1.21,e) end
   end
   gem(F(0,.42,-1.51),.28,.93,b)
  elseif i==16 then
   for _,s in ipairs({-1,1}) do
    rod(V(s*.4,2.5,0),V(s*.98,3.37,0),.21,b,wood)
    gem(F(s,3.42,0),.27,1,e)
    ring(F(s*1.06,1.04,-.51),.43,.08,e,9)
   end
  end
 end
end
