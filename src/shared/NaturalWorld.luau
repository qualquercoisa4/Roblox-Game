-- Continuous seeded climate and drainages, adapted from BPG7 forest.gd v17.
-- Pure numeric geometry; no Instances and no dependence on chunk load order.
local M={}
local function smooth(a,b,x) local t=math.clamp((x-a)/(b-a),0,1); return t*t*(3-2*t) end
local function mix(a,b,t) return a+(b-a)*t end
local function rng(seed)
 local n=seed%2147483647; if n==0 then n=1 end
 return function(a,b) n=n*48271%2147483647; return mix(a,b,n/2147483647) end
end
local function key(x,z) return x..":"..z end
-- Revision 5: quota-calibrated continuous noise fields. Only new worlds opt in.
-- Rank chunk centres once; the same continuous thresholds classify every voxel,
-- so terrain, vegetation, ice and cartography agree without chunk-shaped borders.
local function balancedClimate(seed,bounds)
 local sx=(seed%4093)*.173
 local sz=(math.floor(seed/4093)%4091)*.193
 local function fields(x,z)
  local reserve=3*(1-smooth(420,640,math.sqrt(x*x+z*z)))
  -- The tiny continuous tie breaker gives distinct ranks at lattice centres.
  local tie=(x*1024+z)*1e-12
  local a=math.noise(x/1050+sx,z/1050+sz,11.3)*.76
    +math.noise(x/380+sx,z/380+sz,24.7)*.24-reserve+tie
  local b=math.noise(x/920+sz,z/920-sx,38.4)*.73
    +math.noise(x/310+sz,z/310-sx,52.6)*.27-reserve+tie
  return a,b
 end
 local cells={}
 for z=bounds.minZ,bounds.maxZ do for x=bounds.minX,bounds.maxX do
  local a,b=fields(x*64+32,z*64+32)
  cells[#cells+1]={a=a,b=b}
 end end
 local half=math.floor(#cells/2)
 local quarter=math.floor(#cells/4)
 table.sort(cells,function(a,b) return a.a<b.a end)
 local split=(cells[half].a+cells[half+1].a)*.5
 local cool,warm={},{}
 for i,c in ipairs(cells) do
  if i<=half then cool[#cool+1]=c.b else warm[#warm+1]=c.b end
 end
 table.sort(cool); table.sort(warm)
 local low=(cool[quarter]+cool[quarter+1])*.5
 local high=(warm[quarter]+warm[quarter+1])*.5
 local function biome(x,z)
  local a,b=fields(x,z)
  if a<=split then return if b<=low then "forest" else "snow" end
  return if b<=high then "desert" else "jungle"
 end
 local function aridity(x,z)
  local a,b=fields(x,z)
  return smooth(split-.10,split+.10,a)*(1-smooth(high-.10,high+.10,b))
 end
 return biome,aridity
end
function M.new(seed,bounds,frozen,snowAllowed,jungleAllowed,revision)
 local r=rng(seed+2847021)
 local minX,maxX=bounds.minX*64,(bounds.maxX+1)*64
 local minZ,maxZ=bounds.minZ*64,(bounds.maxZ+1)*64
 local span=math.min(maxX-minX,maxZ-minZ)
 local shift=seed%8191*.137
 local angle=r(0,math.pi*2)
 local sites={{x=0,z=0,hot=false,w=1.15}}
 local count=8
 for i=1,count do
  local a=angle+i*math.pi*2/count+r(-.23,.23)
  local radius=span*r(.26,.43)
  table.insert(sites,{x=math.clamp(math.cos(a)*radius,minX+192,maxX-192),z=math.clamp(math.sin(a)*radius,minZ+192,maxZ-192),hot=i%3==1,w=r(.82,1.28)})
 end
 local bins={}; local binCount=0
 local function protect(x,z)
  local cx,cz=math.floor(x/64),math.floor(z/64); local k=key(cx,cz)
  local near=bins[k]
  if near==nil then
   if binCount>=4096 then table.clear(bins); binCount=0 end
   if frozen(cx,cz) then near=false
   else
    near={}
    for dx=-2,2 do for dz=-2,2 do if frozen(cx+dx,cz+dz) then table.insert(near,{cx+dx,cz+dz}) end end end
   end
   bins[k]=near; binCount+=1
  end
  if near==false then return 0 end
  if #near==0 then return 1 end
  local d=math.huge
  for _,p in ipairs(near) do
   local dx=math.max(p[1]*64-x,0,x-(p[1]+1)*64)
   local dz=math.max(p[2]*64-z,0,z-(p[2]+1)*64)
   d=math.min(d,math.sqrt(dx*dx+dz*dz))
  end
  return smooth(0,96,d)
 end
 local balancedBiome,balancedAridity
 if revision==5 then balancedBiome,balancedAridity=balancedClimate(seed,bounds) end
 local function climate(x,z)
  if balancedAridity then return balancedAridity(x,z) end
  local wx=x+math.noise(x/span*5+shift,z/span*5,1.4)*span*.20+math.noise(x/230,z/230+shift,2.1)*38
  local wz=z+math.noise(x/span*5,z/span*5+shift,8.8)*span*.20+math.noise(x/230+shift,z/230,7.1)*38
  local hot,cool=math.huge,math.huge
  for _,p in ipairs(sites) do
   local d=math.sqrt((wx-p.x)^2+(wz-p.z)^2)/p.w
   if p.hot then hot=math.min(hot,d) else cool=math.min(cool,d) end
  end
  return (1-smooth(-span*.065,span*.07,hot-cool))*smooth(220,420,math.sqrt(x*x+z*z))
 end
 local function coastDistance(x,z) return math.min(x-minX,maxX-x,z-minZ,maxZ-z) end
 local segments={}
 local function course(ax,az,bx,bz,cx,cz,width,phase)
  local dx,dz=cx-ax,cz-az; local length=math.max(1,math.sqrt(dx*dx+dz*dz))
  local nx,nz=-dz/length,dx/length
  local steps=math.max(24,math.ceil(length/44))
  local px,pz=ax,az
  local result={{x=ax,z=az}}
  for i=1,steps do
   local t=i/steps; local u=1-t
   local sway=math.sin(t*math.pi*4.4+phase)*math.sin(t*math.pi)*math.min(104,span*.055)
   local x=u*u*ax+2*u*t*bx+t*t*cx+nx*sway
   local z=u*u*az+2*u*t*bz+t*t*cz+nz*sway
   local sx,sz=x-px,z-pz
   table.insert(segments,{ax=px,az=pz,dx=sx,dz=sz,len=math.max(.001,sx*sx+sz*sz),w=width,minX=math.min(px,x)-240,maxX=math.max(px,x)+240,minZ=math.min(pz,z)-240,maxZ=math.max(pz,z)+240})
   table.insert(result,{x=x,z=z}); px,pz=x,z
  end
  return result
 end
 local mouths=math.clamp(4+math.floor(span/8192),4,7)
 local sources={}
 for i=1,mouths do
  local a=angle+i*math.pi*2/mouths+r(-.20,.20)
  local best
  -- Pick the closest viable source/route in each sector, preferring undisturbed ground.
  for attempt=1,12 do
   local aa=a+r(-.34,.34)
   local dx,dz=math.cos(aa),math.sin(aa)
   local dist=math.min(if dx>0 then maxX/math.max(dx,.0001) else minX/math.min(dx,-.0001),if dz>0 then maxZ/math.max(dz,.0001) else minZ/math.min(dz,-.0001))
   local sourceDist=math.min(dist*.55,360+(attempt-1)*48+r(0,50))
   local ax,az=dx*sourceDist,dz*sourceDist
   local cx,cz=dx*(dist+220),dz*(dist+220)
   local bend=r(-.13,.13)*span
   local bx,bz=(ax+cx)*.5-dz*bend,(az+cz)*.5+dx*bend
   local score=0
   for j=0,24 do
    local t=j/24; local u=1-t
    score+=protect(u*u*ax+2*u*t*bx+t*t*cx,u*u*az+2*u*t*bz+t*t*cz)
   end
   score+=protect(ax,az)*5-sourceDist/span
   if not best or score>best.score then best={ax=ax,az=az,bx=bx,bz=bz,cx=cx,cz=cz,score=score,dx=dx,dz=dz} end
  end
  local b=best; local w=r(16,26)
  table.insert(sources,{x=b.ax,z=b.az})
  local trunk=course(b.ax,b.az,b.bx,b.bz,b.cx,b.cz,w,r(0,math.pi*2))
  if i%2==0 then
   local join=trunk[math.max(2,math.floor(#trunk*.42))]
   local ax=math.clamp(join.x-b.dx*span*.13-b.dz*span*.12,minX+128,maxX-128)
   local az=math.clamp(join.z-b.dz*span*.13+b.dx*span*.12,minZ+128,maxZ-128)
   if ax*ax+az*az>340^2 then course(ax,az,(ax+join.x)*.5-b.dz*60,(az+join.z)*.5+b.dx*60,join.x,join.z,w*.67,r(0,math.pi*2)) end
  end
 end
 local riverBins={}; local riverBinCount=0
 local function river(x,z)
  local cx,cz=math.floor(x/64),math.floor(z/64); local k=key(cx,cz)
  local list=riverBins[k]
  if not list then
   if riverBinCount>=4096 then table.clear(riverBins); riverBinCount=0 end
   list={}
   for _,s in ipairs(segments) do
    if cx*64<=s.maxX and (cx+1)*64>=s.minX and cz*64<=s.maxZ and (cz+1)*64>=s.minZ then table.insert(list,s) end
   end
   riverBins[k]=list; riverBinCount+=1
  end
  local d,w=math.huge,20
  for _,s in ipairs(list) do
   local t=math.clamp(((x-s.ax)*s.dx+(z-s.az)*s.dz)/s.len,0,1)
   local ds=(x-s.ax-s.dx*t)^2+(z-s.az-s.dz*t)^2
   if ds<d then d=ds; w=s.w end
  end
  w=w+math.noise(x/170+shift,z/170,7.4)*7
  local level=12+16*smooth(0,280,coastDistance(x,z))
  return math.sqrt(d),w,level
 end
 local model={sources=sources,segments=segments,protect=protect,climate=climate,river=river}
 function model.height(x,z,base,isCoast)
  local factor=protect(x,z)
  if factor<=0 then return base end
  local h=base
  if not isCoast then
   local arid=smooth(.35,.78,climate(x,z))
   local dune=72+12.4*math.noise(x/140+shift,z/140+shift,5)+5.4*math.sin(x*.02625+z*.01125+math.noise(x/43,z/43,shift)*1.9)
   h=mix(h,dune,arid*.78)
  end
  local d,w,level=river(x,z)
  local bank=math.clamp(48+math.abs(h-level)*1.35,56,176)
  if d<w+bank then
   local bed=level+mix(-10,2.2,smooth(w*.18,w+5.2,d))
   h=mix(bed,h,smooth(w+5.2,w+bank,d))
  end
  return mix(base,h,factor)
 end
 function model.wet(x,z,height)
  if protect(x,z)<.90 then return nil end
  local d,w,level=river(x,z)
  if d<w+5 and height<level-.15 then return math.floor(level*4+.5)/4 end
 end
 function model.snow(x,z)
  if balancedBiome then return x>=minX and x<maxX and z>=minZ and z<maxZ and protect(x,z)>=.55 and balancedBiome(x,z)=="snow" end
  if not snowAllowed or not snowAllowed(math.floor(x/64),math.floor(z/64)) or protect(x,z)<.55 then return false end
  local dx,dz=x/span,z/span
  local bearing=angle+math.pi*.57
  local cold=dx*math.cos(bearing)+dz*math.sin(bearing)+math.noise(dx*5+shift,dz*5,32)*.085
  return cold>.145 and climate(x,z)*protect(x,z)<.47
 end
 function model.biome(x,z)
  if balancedBiome then
   if x<minX or x>=maxX or z<minZ or z>=maxZ or protect(x,z)<.55 then return "forest" end
   return balancedBiome(x,z)
  end
  if climate(x,z)*protect(x,z)>.57 then return "desert" end
  if model.snow(x,z) then return "snow" end
  -- No change to previous climate, elevation or river RNG.
  if jungleAllowed and jungleAllowed(math.floor(x/64),math.floor(z/64)) and protect(x,z)>=.55 then
   local bearing=angle+math.pi*1.55
   local dx,dz=x/span,z/span
   local warmth=dx*math.cos(bearing)+dz*math.sin(bearing)
   local moisture=math.noise(dx*4+shift,dz*4,57)*.105+math.noise(x/170+shift,z/170,79)*.025
   if warmth+moisture>.105 and x*x+z*z>260^2 then return "jungle" end
  end
  return "forest"
 end
 return model
end
return M
