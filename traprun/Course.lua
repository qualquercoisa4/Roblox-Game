
-- Trap Run 0.2.1 | visible contact and directional impacts
local M={}
local V=Vector3.new
local C=Color3.fromRGB
local TOP=24
local WIDTH=18
local points={V(0,TOP,0),V(240,TOP,0),V(240,TOP,84),V(0,TOP,84),V(0,TOP,168),V(240,TOP,168)}
local segs={}
local length=0
for i=1,#points-1 do
 local d=points[i+1]-points[i]
 local dir=d.Unit
 segs[i]={a=points[i],b=points[i+1],dir=dir,right=V(-dir.Z,0,dir.X),start=length,len=d.Magnitude}
 length+=d.Magnitude
end
M.length=length; M.top=TOP; M.count=15
M.lobby=V(-100,TOP+4,-60)
local stone=C(218,208,183)
local trim=C(89,114,121)
local green=C(68,192,113)
local dark=C(62,70,81)
local red=C(235,70,64)
local dangerRed=C(255,35,45)
local impactBlue=C(43,157,236)
local lethal={spikes=true,saw=true,press=true,laser=true,fire=true,electric=true,doors=true}
local yellow=C(255,198,71)
local aqua=C(58,160,193)
local wood=C(151,105,66)
local steel=C(139,158,171)
local white=C(250,247,232)
local function part(parent,name,cf,size,color,mat,solid,shape)
 local p=Instance.new("Part")
 p.Name=name; p.Size=size; p.CFrame=cf; p.Anchored=true
 p.Color=color; p.Material=mat or Enum.Material.SmoothPlastic
 p.CanCollide=solid==true; p.CanTouch=false; p.CanQuery=solid==true
 p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
 if shape then p.Shape=shape end
 p.Parent=parent; return p
end
local function floor(parent,name,cf,len,width,color)
 return part(parent,name,cf*CFrame.new(0,-1,0),V(len,2,width),color or stone,Enum.Material.SmoothPlastic,true)
end
local function block(parent,name,cf,size,col,solid,mat,shape)
 return part(parent,name,cf,size,col,mat,solid,shape)
end
local function basis(pos,dir)
 return CFrame.fromMatrix(pos,dir,V(0,1,0),V(-dir.Z,0,dir.X))
end
function M.at(d)
 d=math.clamp(d,0,length)
 for i,s in ipairs(segs) do
  if d<=s.start+s.len or i==#segs then
   return basis(s.a+s.dir*(d-s.start),s.dir)
  end
 end
end
function M.project(pos)
 local best,dist=0,math.huge
 local flat=V(pos.X,TOP,pos.Z)
 for _,s in ipairs(segs) do
  local along=math.clamp((flat-s.a):Dot(s.dir),0,s.len)
  local gap=(flat-(s.a+s.dir*along)).Magnitude
  if gap<dist then best=s.start+along; dist=gap end
 end
 return best,dist
end
local offset=23
local side={}
for i,p in ipairs(points) do
 local a=segs[i-1] and segs[i-1].right or V(0,0,0)
 local b=segs[i] and segs[i].right or V(0,0,0)
 side[i]=p+(a+b)*offset
end
function M.controlDistance(pos)
 local flat=V(pos.X,TOP,pos.Z)
 local best=math.huge
 for i=1,#side-1 do
  local a,b=side[i],side[i+1]
  local delta=b-a
  local v=delta.Unit
  local along=math.clamp((flat-a):Dot(v),0,delta.Magnitude)
  best=math.min(best,(flat-a-v*along).Magnitude)
 end
 return best
end
local function arrow(parent,cf)
 block(parent,"Arrow shaft",cf*CFrame.new(-1,.045,0),V(3,.08,.55),white,false)
 for _,sgn in {-1,1} do
  block(parent,"Arrow head",cf*CFrame.new(.7,.045,sgn*.55)*CFrame.Angles(0,sgn*math.rad(45),0),V(1.8,.08,.55),white,false)
 end
end
local function rail(parent,cf,len,z,h)
 block(parent,"Guard rail",cf*CFrame.new(0,h/2,z),V(len,h,.38),trim,true)
end
local function arch(parent,cf,col)
 for _,z in {-9,9} do block(parent,"Arch pillar",cf*CFrame.new(0,5,z),V(2,10,2),col,true) end
 block(parent,"Arch beam",cf*CFrame.new(0,10,0),V(2,2,20),col,true)
end
local function sign(parent,cf,txt)
 local p=block(parent,"Sign",cf,V(.4,3,11),dark,false)
 for _,face in {Enum.NormalId.Right,Enum.NormalId.Left} do
  local g=Instance.new("SurfaceGui"); g.Face=face; g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud=32; g.Parent=p
  local l=Instance.new("TextLabel"); l.Size=UDim2.fromScale(1,1); l.BackgroundTransparency=1; l.Text=txt; l.TextScaled=true; l.TextColor3=white; l.Font=Enum.Font.GothamBold; l.Parent=g
 end
end
function M.buildLobby(parent)
 local f=Instance.new("Folder"); f.Name="Lobby"; f.Parent=parent
 local cf=CFrame.new(M.lobby-V(0,4,0))
 floor(f,"Lobby",cf,48,36,stone)
 for _,z in {-18,18} do rail(f,cf,48,z,3) end
 for _,x in {-24,24} do block(f,"Rail",cf*CFrame.new(x,1.5,0),V(.5,3,36),trim,true) end
 local sp=Instance.new("SpawnLocation"); sp.Name="LobbySpawn"; sp.Anchored=true; sp.Neutral=true; sp.Duration=0; sp.Size=V(8,1,8); sp.CFrame=cf*CFrame.new(0,.5,0); sp.Color=aqua; sp.Parent=f
 sign(f,cf*CFrame.new(15,6,0),"TRAP RUN")
 return f
end
local pool={
 {"Alçapão","drop",10,2.5},{"Espinhos","spikes",8,2.2},{"Canhão","cannon",9,2.3},
 {"Serra circular","saw",9,2.4},{"Prensa","press",10,2.4},{"Ponte quebradiça","bridge",11,3},
 {"Luva de boxe","glove",8,2},{"Laser","laser",9,2.3},{"Pedra gigante","boulder",11,2.6},
 {"Ventilador","fan",9,2.6},{"Pêndulo","pendulum",9,2.6},{"Lança-chamas","fire",10,2.5},
 {"Caixas cadentes","crates",10,2.6},{"Piso elétrico","electric",9,2.2},{"Barra giratória","spin",9,2.8},
 {"Onda de água","wave",10,2.5},{"Portas esmagadoras","doors",9,2.5}
}
local function shuffled(rng)
 local a=table.clone(pool)
 for i=#a,2,-1 do local j=rng:NextInteger(1,i); a[i],a[j]=a[j],a[i] end
 return a
end
local function deco(t,name,x,y,z,sx,sy,sz,col,mat,shape,rot)
 return block(t.folder,name,t.cf*CFrame.new(x,y,z)*(rot or CFrame.identity),V(sx,sy,sz),col,false,mat,shape)
end
local function hit(t,size,base,visuals,fn,showIdle)
 local h={size=size,base=base,cf=t.cf*base,visuals=visuals,move=fn,showIdle=showIdle}
 table.insert(t.hits,h)
 return h
end
local function v(p,relative) return {p=p,rel=relative or CFrame.identity,alpha=p.Transparency} end
local function visual(t,name,size,col,mat,shape)
 return deco(t,name,0,-30,0,size.X,size.Y,size.Z,col,mat,shape)
end
local function drawHit(t,h,localCF,visible)
 h.cf=t.cf*localCF
 for _,a in h.visuals do
  a.p.CFrame=h.cf*a.rel; a.p.Transparency=visible and a.alpha or 1
  if a.danger then a.p.Color=t.active and dangerRed or a.idleColor end
 end
end
local function mover(t,name,size,col,base,fn,mat,shape,idle)
 local p=visual(t,name,size,col,mat,shape)
 return hit(t,size,base,{v(p)},fn,idle)
end
local function platform(t,x,len,z,w,col)
 local p=floor(t.folder,"Trap platform",t.cf*CFrame.new(x,0,z),len,w,col)
 table.insert(t.floors,{p=p,color=col,home=p.CFrame})
 return p
end
local function warningBorder(t)
 for _,x in {-13.4,13.4} do
  for i=0,5 do
   deco(t,"Caution stripe",x,.055,-7.5+i*3,.65,.1,1.5,i%2==0 and yellow or dark)
  end
 end
 t.lamp=deco(t,"Trap status", -14,.14,-9,1.6,.28,1.6,green,Enum.Material.Neon)
end
local function setup(t)
 local k=t.kind
 warningBorder(t)
 if k=="drop" or k=="bridge" then
  local col=k=="bridge" and wood or steel
  for i=-2,2 do platform(t,i*5.6,5.5,0,18,col) end
  for _,z in {-8.7,8.7} do
   for i=-2,2 do deco(t,"Hinge",i*5.6,.24,z,1.2,.4,.5,dark,Enum.Material.Metal) end
  end
  if k=="bridge" then
   for _,x in {-13,13} do for _,z in {-9,9} do deco(t,"Bridge post",x,2,z,1,4,1,wood,Enum.Material.Wood) end end
  end
 else
  platform(t,0,28,0,18,stone)
  if k~="fan" and k~="wave" then for _,z in {-9,9} do rail(t.folder,t.cf,28,z,2.4) end end
 end
 if k=="spikes" then
  for _,x in {-8,-3,3,8} do
   for _,z in {-6,-2,2,6} do
    deco(t,"Spike socket",x,.06,z,2.6,.12,2.6,dark,Enum.Material.Metal)
      local a=Instance.new("WedgePart"); a.Size=V(1.7,3.6,.85); a.Anchored=true; a.CanCollide=false; a.CanTouch=false; a.Color=steel; a.Material=Enum.Material.Metal; a.Parent=t.folder
    local b=a:Clone(); b.Parent=t.folder
    local base=CFrame.new(x,-1.7,z)
    hit(t,V(1.7,3.6,1.7),base,{v(a,CFrame.new(0,0,-.425)),v(b,CFrame.new(0,0,.425)*CFrame.Angles(0,math.pi,0))},function(e) return CFrame.new(x, -1.7+3.2*math.min(1,e/.32),z) end,true)
   end
  end
 elseif k=="cannon" then
  deco(t,"Cannon carriage",0,1.2,-12,7,2.4,5,wood,Enum.Material.Wood)
  deco(t,"Cannon barrel",0,3.5,-11,6,4,4,dark,Enum.Material.Metal,Enum.PartType.Cylinder,CFrame.Angles(0,math.pi/2,0))
  deco(t,"Cannon muzzle",0,3.5,-8,1,4.7,4.7,steel,Enum.Material.Metal,Enum.PartType.Cylinder,CFrame.Angles(0,math.pi/2,0))
  deco(t,"Muzzle opening",0,3.5,-7.4,.3,2.8,2.8,dark,Enum.Material.Metal,Enum.PartType.Cylinder,CFrame.Angles(0,math.pi/2,0))
  for _,x in {-3.5,3.5} do deco(t,"Wheel",x,1,-12,.8,3.5,3.5,dark,Enum.Material.Wood,Enum.PartType.Cylinder) end
  mover(t,"Cannonball",V(5,5,5),dark,CFrame.new(0,3.5,-8),function(e) return CFrame.new(0,3.5,-8+e*15) end,Enum.Material.Metal,Enum.PartType.Ball,false)
 elseif k=="saw" then
  deco(t,"Saw guide rail",0,.1,0,25,.2,1.2,dark,Enum.Material.Metal)
  local blade=visual(t,"Circular saw",V(.8,7,7),steel,Enum.Material.Metal,Enum.PartType.Cylinder)
  local visuals={v(blade,CFrame.Angles(0,math.pi/2,0))}
  for i=1,12 do
   local theta=i*math.pi/6
   local tooth=visual(t,"Saw tooth",V(1.1,1.1,.85),white,Enum.Material.Metal)
   table.insert(visuals,v(tooth,CFrame.Angles(0,0,theta)*CFrame.new(0,3.7,0)*CFrame.Angles(0,0,.45)))
  end
  hit(t,V(7,7,1),CFrame.new(-11,-2,0),visuals,function(e) return CFrame.new(-11+22*math.min(1,e/2.1),2.1,0)*CFrame.Angles(0,0,e*10) end,true)
 elseif k=="press" then
  arch(t.folder,t.cf,steel)
  for _,z in {-7,7} do deco(t,"Hydraulic column",0,6,z,1.4,10,1.4,dark,Enum.Material.Metal) end
  local slab=visual(t,"Press head",V(11,2.5,16),yellow,Enum.Material.Metal)
  local visuals={v(slab)}
  for i=-2,2 do local stripe=visual(t,"Press stripe",V(1,2.55,16.05),dark); table.insert(visuals,v(stripe,CFrame.new(i*2,0,0))) end
  hit(t,V(11,2.5,16),CFrame.new(0,9,0),visuals,function(e) return CFrame.new(0,9-7.8*math.min(1,e/.45),0) end,true)
 elseif k=="glove" then
  deco(t,"Boxing machine",0,3,-12,7,6,5,yellow,Enum.Material.Metal)
  deco(t,"Spring opening",0,3,-9.3,4,4,.4,dark)
  local fist=visual(t,"Glove",V(5,5,5),impactBlue,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
  local thumb=visual(t,"Thumb",V(2.6,3.4,3.1),impactBlue,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
  local cuff=visual(t,"Cuff",V(3.4,3.4,2),white)
  local shaft=visual(t,"Piston",V(1.1,1.1,15),steel,Enum.Material.Metal)
  hit(t,V(5.5,5,5),CFrame.new(0,3,-9),{v(fist),v(thumb,CFrame.new(2,-1,0)),v(cuff,CFrame.new(0,0,-2.4)),v(shaft,CFrame.new(0,0,-9))},function(e) return CFrame.new(0,3,-9+16*math.min(1,e/.35)) end,true)
 elseif k=="laser" then
  for _,z in {-9.4,9.4} do
   deco(t,"Laser pillar",0,2.6,z,2,5.2,2,dark,Enum.Material.Metal)
   for _,y in {1.1,3,4.8} do deco(t,"Laser lens",0,y,z*.91,.9,.9,.55,red,Enum.Material.Neon) end
  end
  for _,y in {1.1,3,4.8} do mover(t,"Laser beam",V(.65,.45,18),red,CFrame.new(0,y,0),function() return CFrame.new(0,y,0) end,Enum.Material.Neon,nil,false) end
 elseif k=="boulder" then
  deco(t,"Stone chute",12,5,0,4,10,10,trim,Enum.Material.Slate)
  mover(t,"Boulder",V(9,9,9),C(108,104,100),CFrame.new(12,6,0),function(e) return CFrame.new(12-e*10,4.5,0)*CFrame.Angles(0,0,e*3) end,Enum.Material.Slate,Enum.PartType.Ball,true)
 elseif k=="fan" then
  deco(t,"Fan housing",0,4.5,-11,2,9,9,steel,Enum.Material.Metal,Enum.PartType.Cylinder,CFrame.Angles(0,math.pi/2,0))
  local hub=visual(t,"Fan hub",V(2.2,2.2,2.2),dark,Enum.Material.Metal,Enum.PartType.Ball)
  local blades={v(hub)}
  for i=1,4 do local p=visual(t,"Fan blade",V(3.5,1.15,.45),aqua,Enum.Material.Metal); table.insert(blades,v(p,CFrame.Angles(0,0,i*math.pi/2)*CFrame.new(2.3,0,0))) end
  local base=CFrame.new(0,4.5,-9.7)
  t.rotor=hit(t,V(0,0,0),base,blades,function(e) return base*CFrame.Angles(0,0,e*14) end,true)
  t.wind={}
  for i=1,9 do
   local p=deco(t,"Wind streak",(i%3-1)*5,1.5+math.floor((i-1)/3)*2,0,.22,.22,7,white,Enum.Material.Neon)
   p.Transparency=1; table.insert(t.wind,p)
  end
 elseif k=="pendulum" then
  arch(t.folder,t.cf*CFrame.new(0,4,0),trim)
  local ball=visual(t,"Wrecking ball",V(5.5,5.5,5.5),dark,Enum.Material.Metal,Enum.PartType.Ball)
  local chain=visual(t,"Chain",V(.45,10,.45),steel,Enum.Material.Metal)
  local base=CFrame.new(0,14,0)*CFrame.Angles(1.05,0,0)*CFrame.new(0,-10,0)
  hit(t,V(5.5,5.5,5.5),base,{v(ball),v(chain,CFrame.new(0,5,0))},function(e)
   local a=math.cos(e*2.6)*1.05
   return CFrame.new(0,14,0)*CFrame.Angles(a,0,0)*CFrame.new(0,-10,0)
  end,true)
 elseif k=="fire" then
  for _,x in {-6,6} do
   deco(t,"Flame tank",x,2,-11,4,4,4,red,Enum.Material.Metal,Enum.PartType.Cylinder,CFrame.Angles(0,0,math.pi/2))
   deco(t,"Flame nozzle",x,2.5,-8.6,3,2.8,2.8,dark,Enum.Material.Metal,Enum.PartType.Cylinder,CFrame.Angles(0,math.pi/2,0))
   local flame=visual(t,"Flame core",V(3.5,4,17),dangerRed,Enum.Material.Neon)
   flame.Transparency=.22
   local visuals={v(flame)}
   for j=1,4 do local p=visual(t,"Flame glow",V(4,4,4),yellow,Enum.Material.Neon,Enum.PartType.Ball); p.Transparency=.28; table.insert(visuals,v(p,CFrame.new(0,0,-7+j*3.4))) end
   hit(t,V(4,4,17),CFrame.new(x,2.5,0),visuals,function(e) return CFrame.new(x,2.5+math.sin(e*10)*.2,0) end,false)
  end
 elseif k=="crates" then
  arch(t.folder,t.cf,wood)
  for i=1,3 do
   local x=(i-2)*7; local z=i%2==0 and 4 or -4
   local box=visual(t,"Falling crate",V(6,6,6),wood,Enum.Material.WoodPlanks)
   local visuals={v(box)}
   for _,a in {-1,1} do local p=visual(t,"Crate brace",V(6.2,.5,6.2),dark,Enum.Material.Wood); table.insert(visuals,v(p,CFrame.new(0,a*2.4,0))) end
   hit(t,V(6,6,6),CFrame.new(x,13,z),visuals,function(e) return CFrame.new(x,math.max(3,13-18*math.max(0,e-(i-1)*.24)),z) end,true)
  end
 elseif k=="electric" then
  for _,x in {-8,0,8} do
   for _,z in {-6,0,6} do deco(t,"Electric plate",x,.13,z,7,.24,5.5,steel,Enum.Material.Metal) end
  end
  for _,z in {-10,10} do
   deco(t,"Power coil",0,2,z,3,4,3,aqua,Enum.Material.Metal,Enum.PartType.Cylinder,CFrame.Angles(0,0,math.pi/2))
   for i=1,3 do deco(t,"Coil ring",0,i,z,3.7,.3,3.7,aqua,Enum.Material.Neon) end
  end
  local visuals={}
  local field=visual(t,"Electric field",V(24,.32,17),dangerRed,Enum.Material.Neon)
  field.Transparency=.35
  table.insert(visuals,v(field))
  for i=1,8 do
   local p=visual(t,"Electric arc",V(1,.3,17),dangerRed,Enum.Material.Neon)
   table.insert(visuals,v(p,CFrame.new(-12+i*3,.1,0)*CFrame.Angles(0,i%2==0 and .15 or -.15,0)))
  end
  hit(t,V(25,2.8,17),CFrame.new(0,1.4,0),visuals,function() return CFrame.new(0,.18,0) end,false)
 elseif k=="spin" then
  deco(t,"Rotating hub",0,1,0,3,2,3,dark,Enum.Material.Metal)
  local beam=visual(t,"Sweeper",V(22,1.1,1.5),yellow,Enum.Material.Metal)
  local visuals={v(beam)}
  for _,x in {-8,8} do local p=visual(t,"Padded end",V(4,1.5,1.8),impactBlue); table.insert(visuals,v(p,CFrame.new(x,0,0))) end
  hit(t,V(22,1.5,1.8),CFrame.new(0,1.5,0),visuals,function(e) return CFrame.new(0,1.5,0)*CFrame.Angles(0,e*4.5,0) end,true)
 elseif k=="wave" then
  deco(t,"Water tank",12,4,0,4,8,18,aqua,Enum.Material.Glass)
  for _,z in {-8,8} do deco(t,"Tank frame",12,4,z,4.4,8.2,.65,trim,Enum.Material.Metal) end
  local wave=visual(t,"Water wave",V(4,5,18),C(45,181,235),Enum.Material.Glass); wave.Transparency=.22
  local foam=visual(t,"Foam",V(4.3,.7,18),white,Enum.Material.SmoothPlastic); foam.Transparency=.15
  hit(t,V(4,5,18),CFrame.new(12,2.5,0),{v(wave),v(foam,CFrame.new(0,2.5,0))},function(e) return CFrame.new(12-e*11,2.5,0) end,false)
 elseif k=="doors" then
  for _,z in {-11,11} do
   deco(t,"Door housing",0,4,z,8,8,4,steel,Enum.Material.Metal)
   mover(t,"Closing wall",V(7,7,7),red,CFrame.new(0,3.5,z),function(e) return CFrame.new(0,3.5,z-math.sign(z)*8.3*math.min(1,e/.5)) end,Enum.Material.Metal,nil,true)
  end
 end
 -- A single visual language: dangerous visible contact surfaces become red only while live.
 -- The moving blue/neutral objects are physical impacts, never instant resets.
 for _,h in t.hits do
  for _,a in h.visuals do
   local name=a.p.Name
   if lethal[k] then
    a.danger = k~="press" or name=="Press head" or name=="Press stripe"
    a.idleColor = (k=="laser" or k=="fire" or k=="electric") and a.p.Color or steel
    if k=="saw" and name=="Saw tooth" then a.idleColor=C(156,88,87) end
    if k=="press" then a.idleColor=name=="Press head" and yellow or dark end
    if k=="doors" then a.idleColor=steel end
   end
  end
  drawHit(t,h,h.base,h.showIdle)
 end
 if k=="drop" or k=="bridge" then
  t.dropMarks={}
  for _,x in {-13.7,13.7} do
   local p=deco(t,"Open pit edge",x,.09,0,.55,.17,18,dangerRed,Enum.Material.Neon)
   p.Transparency=1; table.insert(t.dropMarks,p)
  end
 end
end
function M.build(parent,rng)
 local map=Instance.new("Folder"); map.Name="Trap Park"; map.Parent=parent
 local all=shuffled(rng)
 local traps={}
 -- Ground and water are far below the walkways; not a playable shortcut.
 block(map,"Water",CFrame.new(120,TOP-13,84),V(310,1,230),C(64,184,205),false,Enum.Material.Glass)
 for _,x in {-30,270} do
  for _,z in {-25,48,120,193} do
   block(map,"Island",CFrame.new(x,TOP-11,z),V(25,6,25),C(109,181,100),false,Enum.Material.Grass)
   local trunk=block(map,"Tree trunk",CFrame.new(x,TOP-3,z),V(2,10,2),wood,false,Enum.Material.Wood)
   block(map,"Tree canopy",CFrame.new(x,TOP+4,z),V(11,12,11),green,false,Enum.Material.Grass,Enum.PartType.Ball)
  end
 end
 local stationDistances={}
 for _,si in {1,3,5} do
  local s=segs[si]
  for j=1,5 do table.insert(stationDistances,s.start+j*40) end
 end
 for i,d in ipairs(stationDistances) do
  local spec=all[i]; local cf=M.at(d)
  local f=Instance.new("Folder"); f.Name=string.format("%02d %s",i,spec[1]); f.Parent=map
  local t={i=i,d=d,cf=cf,folder=f,name=spec[1],kind=spec[2],cooldown=spec[3],duration=spec[4],ready=0,hits={},floors={},active=false}
  t.control=cf*CFrame.new(0,0,offset)
  t.panel=block(f,"Controller button",t.control*CFrame.new(0,.14,0),V(5,.28,5),green,false,Enum.Material.Neon)
  setup(t); traps[i]=t
 end
 -- Safe sections with wide turns, no trap at a corner.
 for i,s in ipairs(segs) do
  local from=0
  local function safe(a,b)
   if b<=a then return end
   local cf=basis(s.a+s.dir*((a+b)/2),s.dir)
   floor(map,"Safe walkway",cf,b-a,WIDTH,stone)
   local ra=a+(a==0 and i>1 and 10 or 0); local rb=b-(b==s.len and i<#segs and 10 or 0)
   if rb>ra then local rcf=basis(s.a+s.dir*((ra+rb)/2),s.dir); for _,z in {-9,9} do rail(map,rcf,rb-ra,z,2.4) end end
   if b-a>9 then arrow(map,cf) end
  end
  if i%2==1 then
   for j=1,5 do safe(from,j*40-14); from=j*40+14 end
  end
  safe(from,s.len)
  -- Continuous side lane, with mitred corner squares.
  local a,b=side[i],side[i+1]
  local delta=b-a
  local cf=basis((a+b)/2,delta.Unit)
  floor(map,"Blue controller path",cf,delta.Magnitude+8,8,aqua)
  for _,z in {-4,4} do rail(map,cf,math.max(1,delta.Magnitude-10),z,3) end
 end
 for i=2,#points-1 do floor(map,"Wide corner",CFrame.new(points[i]),18,18,stone) end
 for i=2,#side-1 do floor(map,"Control corner",CFrame.new(side[i]),8,8,aqua) end
 floor(map,"Start",M.at(0),22,22,green); arch(map,M.at(0),green); sign(map,M.at(0)*CFrame.new(0,12,0),"LARGADA")
 floor(map,"Finish",M.at(length),22,22,green); arch(map,M.at(length),green); sign(map,M.at(length)*CFrame.new(0,12,0),"CHEGADA")
 for i,t in ipairs(traps) do
  if i%3==0 then
   local cf=M.at(t.d+19)
   block(map,"Checkpoint",cf*CFrame.new(0,.075,0),V(3,.15,17),green,false,Enum.Material.Neon)
  end
 end
 return map,traps
end
function M.reset(t)
 t.active=false; t.pending=false
 for _,h in t.hits do drawHit(t,h,h.base,h.showIdle) end
 for _,f in t.floors do f.p.CFrame=f.home; f.p.CanCollide=true; f.p.Transparency=0; f.p.Color=f.color end
 if t.dropMarks then for _,p in t.dropMarks do p.Transparency=1 end end
 if t.wind then for _,p in t.wind do p.Transparency=1 end end
end
function M.trigger(t,now)
 if now<t.ready then return false end
 t.ready=now+t.cooldown; t.pending=true; t.start=now+.65; t.active=false
 return true
end
function M.update(t,now,live)
 if t.pending and now>=t.start then
  t.pending=false; t.active=true
  if t.kind=="drop" or t.kind=="bridge" then
   for _,f in t.floors do f.p.CanCollide=false; f.p.Transparency=0 end
   if t.dropMarks then for _,p in t.dropMarks do p.Transparency=0 end end
  end
 end
 if t.active then
  local e=now-t.start
  if e>=t.duration or not live then M.reset(t)
  else
   for _,h in t.hits do drawHit(t,h,h.move(e),true) end
   if t.dropMarks then
    for i,f in ipairs(t.floors) do
     local fall=math.min(1,e/.65)
     f.p.CFrame=f.home*CFrame.new(0,-12*fall*fall,0)*CFrame.Angles(0,0,(i%2==0 and 1 or -1)*fall*.9)
     f.p.Transparency=math.max(0,(fall-.65)*2.7)
    end
   end
   if t.wind then
    for i,p in ipairs(t.wind) do
     local x=(i%3-1)*5; local y=1.5+math.floor((i-1)/3)*2
     p.Transparency=.18; p.CFrame=t.cf*CFrame.new(x,y,-9+(e*23+i*2)%18)
    end
   end
  end
 end
 local activeColor=lethal[t.kind] and dangerRed or (t.dropMarks and dangerRed or impactBlue)
 local color=not live and dark or (t.active and activeColor or (t.pending or now<t.ready) and yellow or green)
 t.panel.Color=color
 t.lamp.Color=t.active and activeColor or t.pending and yellow or green
end
-- Contact is measured against the visible pieces, not an oversized generic box.
local function touches(p,pos)
 if p.Transparency>=.95 then return false end
 local half=p.Size*.5
 for _,dy in {-2.6,-2.1,-1.05,0,1.05,1.65} do
  local q=p.CFrame:PointToObjectSpace(pos+V(0,dy,0))
  local pad=.48
  if p:IsA("Part") and p.Shape==Enum.PartType.Ball then
   local n=V(q.X/(half.X+pad),q.Y/(half.Y+pad),q.Z/(half.Z+pad))
   if n.Magnitude<=1 then return true end
  elseif p:IsA("Part") and p.Shape==Enum.PartType.Cylinder then
   if math.abs(q.X)<=half.X+pad and (q.Y/(half.Y+pad))^2+(q.Z/(half.Z+pad))^2<=1 then return true end
  elseif math.abs(q.X)<=half.X+pad and math.abs(q.Y)<=half.Y+pad and math.abs(q.Z)<=half.Z+pad then
   return true
  end
 end
 return false
end
local impactParts={Cannonball=true,Boulder=true,Glove=true,Thumb=true,["Wrecking ball"]=true,["Falling crate"]=true,Sweeper=true,["Padded end"]=true,["Water wave"]=true, Foam=true}
function M.contact(t,pos)
 if not t.active then return nil end
 local q=t.cf:PointToObjectSpace(pos)
 if math.abs(q.X)>23 or math.abs(q.Z)>13 or q.Y>15 or q.Y<-.5 then return nil end
 if t.kind=="fan" then
  if math.abs(q.X)<9 and q.Y<7 and q.Z>=-10 and q.Z<=10 then return "push",t.cf.ZVector,47,11 end
  return nil
 end
 for _,h in ipairs(t.hits) do
  for _,a in ipairs(h.visuals) do
   if (a.danger or impactParts[a.p.Name]) and touches(a.p,pos) then
    if a.danger then return "danger" end
    local dir=t.cf.ZVector
    local strength,lift=49,27
    if t.kind=="cannon" or t.kind=="glove" then strength=62; lift=29
    elseif t.kind=="boulder" or t.kind=="wave" then dir=-t.cf.XVector; strength=49; lift=23
    elseif t.kind=="pendulum" then
     dir=t.cf.ZVector*(math.sin((os.clock()-t.start)*2.6)>=0 and 1 or -1); strength=57
    elseif t.kind=="spin" then
     local relative=pos-h.cf.Position; local flat=V(relative.X,0,relative.Z)
     if flat.Magnitude>.1 then dir=V(flat.Z,0,-flat.X).Unit end
     strength=54
    elseif t.kind=="crates" then
     local relative=pos-h.cf.Position; local flat=V(relative.X,0,relative.Z)
     if flat.Magnitude>.1 then dir=flat.Unit end
     strength=38; lift=18
    end
    return "push",dir,strength,lift
   end
  end
 end
 return nil
end
function M.floorMissing(t,pos)
 if not t.active or not t.dropMarks then return false end
 for _,f in t.floors do
  if not f.p.CanCollide then
   local q=f.home:PointToObjectSpace(pos)
   if math.abs(q.X)<f.p.Size.X/2 and math.abs(q.Z)<f.p.Size.Z/2 then return true end
  end
 end
 return false
end
return M
