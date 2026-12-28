-- One additional move per difficulty above Explorer, newest first. All
-- distances are in studs. A salvo is one hit even where its shapes intersect.
local P={}
local function kit(range,cooldown,base,windup,style,a,b,c)
 return {range=range,cooldown=cooldown,base=base,windup=windup,style=style,moves={a,b,c}}
end
P.kits={
 slime=kit(18,8,4,.95,"sap","spot","row","bloom"),
 cave_slime=kit(15,9,3,.9,"ore","line","trail","fork"),
 abyss_slime=kit(48,11,16,1.25,"abyss","cross","crown","star"),
 boar=kit(22,8,8,1,"sand","line","tusks","fan"),
 skeleton=kit(22,8,7,.95,"bone","cut","cross","fan"),
 frozen_skeleton=kit(44,10,8,1.1,"ice","spot","trail","crown"),
 carnivore=kit(22,8,11,1.05,"vine","trail","fork","bloom"),
 mirmex=kit(17,8,6,.9,"amber","cut","tusks","cross"),
 nicteris=kit(26,9,5,.95,"echo","spot","fan","star"),
 soliscorpius=kit(21,9,8,1,"venom","line","row","crown"),
 bee=kit(23,9,3,.9,"honey","spot","row","fan"),
 mummy=kit(52,9,15,1.2,"sun","row","cross","crown"),
 forest_king=kit(70,11,28,1.35,"bark","trail","fan","bloom"),
}
function P.next(kind,rank,previous)
 local k=P.kits[kind]
 if not k or rank<=1 then return end
 local tier=if previous and previous>1 then previous-1 else rank-1
 return k.moves[tier],tier
end
-- Ground coordinates are fixed before sending the warning. Both the
-- renderer and hit test consume the exact same discs and oriented strips.
function P.zones(move,from,target,scale)
 local flat=(target-from)*Vector3.new(1,0,1)
 local dir=if flat.Magnitude>.01 then flat.Unit else Vector3.zAxis
 local side=Vector3.new(-dir.Z,0,dir.X)
 local result={}
 local function disc(x,z,r)
  table.insert(result,{at=target+(side*x+dir*z)*scale,radius=r*scale})
 end
 local function strip(center,heading,length,width)
  table.insert(result,{at=center,dir=heading,length=length,width=width*scale})
 end
 local function radial(i,n)
  local a=i*2*math.pi/n
  return dir*math.cos(a)+side*math.sin(a)
 end
 if move=="spot" then disc(0,0,3.7)
 elseif move=="row" or move=="trail" then
  for i=-1,1 do
   if move=="row" then disc(i*6,0,2.65) else disc(0,i*6,2.65) end
  end
 elseif move=="cut" then strip(target,side,14*scale,4)
 elseif move=="line" then strip(target-flat*.5,dir,flat.Magnitude+6*scale,3.8)
 elseif move=="tusks" then
  for _,sign in ipairs({-1,1}) do
   local d=flat+side*(sign*5*scale)
   strip(target-d*.5,d.Unit,d.Magnitude+4*scale,3)
  end
 elseif move=="fork" or move=="fan" then
  local base=target-dir*math.max(flat.Magnitude,7*scale)
  for i=-1,1 do
   local d=target-base+side*(i*6*scale)
   strip(base+d*.5,d.Unit,d.Magnitude+3*scale,2.6)
  end
  if move=="fork" then disc(0,4,2.6) end
 elseif move=="cross" or move=="star" then
  local n=if move=="cross" then 2 else 3
  for i=1,n do strip(target,radial(i,n*2),18*scale,2.8) end
 elseif move=="bloom" or move=="crown" then
  disc(0,0,3)
  local n=if move=="bloom" then 4 else 6
  for i=1,n do
   local d=radial(i,n)*7.5
   disc(d:Dot(side),d:Dot(dir),2.45)
  end
 else error("Unknown attack pattern "..tostring(move)) end
 return result
end
function P.contains(zone,pos)
 local d=pos-zone.at
 if d.Y< -1 or d.Y>6 then return false end
 local xz=Vector3.new(d.X,0,d.Z)
 if zone.radius then return xz:Dot(xz)<=zone.radius^2 end
 return math.abs(xz:Dot(zone.dir))<=zone.length/2 and math.abs(xz:Cross(zone.dir).Y)<=zone.width/2
end
return P
