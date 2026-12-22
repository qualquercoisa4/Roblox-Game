-- World sandstone masonry, cloned from the authored LAB ruin.
local D={}
local V,C=Vector3.new,Color3.fromRGB
local stone={C(210,172,113),C(197,153,93),C(222,187,132),C(184,142,88),C(231,199,147)}
function D.build(parent,site)
 local baseY=site.y
 local ox,oz=site.x-65,site.z+79
 local model=Instance.new("Model"); model.Name="SandstoneRuins"; model.Parent=parent
 local rng=Random.new((site.cx*73856093+site.cz*19349663+1936)%2147483647)
 local function block(name,x,y,z,w,h,d,angle,col,material,collision)
  local p=Instance.new("Part"); p.Name=name; p.Size=V(w,h,d); p.CFrame=CFrame.new(x+ox,baseY+y,z+oz)*CFrame.Angles(0,math.rad(angle or 0),0)
  p.Color=col or stone[rng:NextInteger(1,#stone)]; p.Material=material or Enum.Material.Sandstone
  p.Anchored=true; p.CanCollide=collision~=false; p.CanTouch=false; p.CanQuery=collision~=false; p.CastShadow=true; p.Parent=model
  return p
 end
 local depth=site.depth or 6
 block("RaisedCourt",65,-depth/2-.25,-79,49,depth-.5,48,0,stone[2])
 block("StoneCoping",65,-.25,-79,50,.5,49,0,stone[3])
 for i=1,5 do
  block("Approach",65,-.9*i,-55.5+i*2,24,1.8,2,0,stone[3])
 end
 local function pillar(x,z,courses)
  block("WeatheredPlinth",x,.65,z,5.6,1.3,5.6,0,stone[2])
  for n=1,courses do
   local width=4.05-n*.07
   block("PillarCourse",x,1.3+(n-.5)*2.05,z,width,2.01,width,rng:NextNumber(-2,2))
  end
  if courses>=5 then
   block("Capital",x,1.3+courses*2.05+.42,z,5.15,.84,5.15,0,stone[5])
   block("CapitalBand",x,1.3+courses*2.05-.40,z,4.55,.42,4.55,0,stone[3])
  end
 end
 -- Open courtyard with uneven masonry, a partly surviving portico at its rear,
 -- and broken corners. Entrance is on the south (toward the centre of the lab).
 for _,p in ipairs({{49,-62,4},{81,-62,2},{49,-91,5},{81,-91,5},{49,-76,2},{81,-76,3}}) do pillar(p[1],p[2],p[3]) end
 block("Lintel",65,12.55,-91,36.2,1.65,4.7,0,stone[3])
 block("CrownFrieze",65,13.7,-91,37,.65,5.1,0,stone[5])
 for i=0,5 do block("FriezeCarving",53+i*4.8,12.55,-88.6,1.9,.65,.25,0,stone[4],nil,false) end
 for _,s in ipairs({-1,1}) do
  local x=65+s*16
  for i=0,3 do
   local z=-67-i*5.9
   for row=0,(if (i+s)%3==0 then 0 else 1) do
    block("BrokenSideWall",x,1.08+row*2.1,z,2.7,2.06,5.8,0)
   end
  end
 end
 for i=0,5 do
  local x=53+i*4.8
  block("BackWall",x,1.1,-96,4.75,2.2,2.8,0)
  if i%3~=1 then block("BackWallUpper",x,3.25,-96,4.75,2.06,2.8,0) end
 end
 for i=0,5 do for j=0,4 do
  local x,z=53+i*4.7,-65-j*5.7
  if rng:NextNumber()>.25 and (math.abs(x-66)>5 or math.abs(z+88)>5) then
   block("WeatheredPaving",x,.14,z,4.48,.22,5.48,rng:NextNumber(-1,1),stone[3],nil,true)
  end
 end end
 for i=1,18 do
  local x,z=65+rng:NextNumber(-23,23),-78+rng:NextNumber(-24,20)
  if z<=-55 and math.abs(x-66)>5 and (math.abs(x-65)>12 or z<-96 or z>-60) then
   local h=rng:NextNumber(.55,1.5)
   block("FallenFragment",x,if z> -54.5 then h*.42-4.5 else h*.42,z,rng:NextNumber(1.4,3.7),h,rng:NextNumber(1.4,3.1),rng:NextNumber(-35,35))
  end
 end
 -- Low-poly, terracotta storage jars, assembled from straight faceted rings.
 local function jar(x,z,scale)
  local function ring(y,h,r,color)
   for j=0,7 do
    local a=j*math.pi/4; local rad=r*scale
    block("Terracotta",x+math.sin(a)*rad,y*scale,z+math.cos(a)*rad,rad*.84,(h-.04*(j%2))*scale,.16*scale,math.deg(a),color,Enum.Material.SmoothPlastic,false)
   end
  end
  block("JarBase",x,.14*scale,z,.95*scale,.28*scale,.95*scale,45,C(130,73,45),Enum.Material.SmoothPlastic,false)
  ring(.48,.63,.63,C(168,94,59)); ring(1.09,.61,.77,C(186,111,69)); ring(1.57,.34,.56,C(170,97,59)); ring(1.83,.22,.39,C(112,67,46))
 end
 jar(54,-85,1.1); jar(77,-83,.85); jar(55,-69,.8)
 -- A short visible sandstone platform ensures that both chest models have
 -- their entire base and opening accessible above the ground.
 block("RuinChestSlab",66,.14,-88,6,.28,5.3,0,stone[3])
 return model
end
function D.cache(parent,site)
 local model=Instance.new("Model");model.Name="SandstoneCache";model.Parent=parent
 local function block(name,x,y,z,w,h,d,angle,color)
  local p=Instance.new("Part");p.Name=name;p.Size=V(w,h,d);p.CFrame=CFrame.new(site.x+x,site.y+y,site.z+z)*CFrame.Angles(0,math.rad(angle or 0),0)
  p.Color=color;p.Material=Enum.Material.Sandstone;p.Anchored=true;p.CanTouch=false;p.Parent=model;return p
 end
 local depth=site.depth or 4
 block("CacheFooting",0,-depth/2,0,16,depth,11,0,stone[2])
 block("CacheChestSlab",0,.14,0,6,.28,5.3,0,stone[3])
 for i=0,3 do block("CacheWall",-6+i*3.4,1.6,-4,3.35,3.2,2.6,0,stone[1+i%3]) end
 block("CachePillar",-7,3,-1,2.8,6,2.8,8,stone[2])
 for i=1,3 do block("CacheStep",0,-.6*i,5.4+i*1.9,9,1.2,1.9,0,stone[3]) end
 return model
end
return D
