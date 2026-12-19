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
-- Revision 7: four large connected regions. Two low-frequency warped
-- cuts have bounded slopes; rank the cut coordinates to retain equal quotas.
-- No high-frequency field can create isolated biome islands.
local function regionalClimate(seed,bounds)
 local r=rng(seed+781933)
 local x0,z0=bounds.minX*64,bounds.minZ*64
 local width,depth=(bounds.maxX-bounds.minX+1)*64,(bounds.maxZ-bounds.minZ+1)*64
 local sx,sz=r(-1,1),r(-1,1)
 local flip=r(0,1)<.5 and -1 or 1
 local mirrorX,mirrorZ=r(0,1)<.5,r(0,1)<.5
 local function fields(x,z)
  local u,v=(x-x0)/width,(z-z0)/depth
  if mirrorX then u=1-u end
  if mirrorZ then v=1-v end
  -- Broad cuts with slopes below one. Keep the central starter reserve within
  -- the forest without a disconnected artificial island.
  local a=u-.145*math.cos((v-.5)*math.pi*2+sx*.10)-.003*math.sin(v*math.pi*3+sz)
  local b=v-.145*math.cos((u-.5)*math.pi*2+sz*.10)-.003*math.sin(u*math.pi*3+sx)
  return a+v*1e-10,b+u*1e-10
 end
 local cells={}
 for z=bounds.minZ,bounds.maxZ do for x=bounds.minX,bounds.maxX do
  local a,b=fields(x*64+32,z*64+32); cells[#cells+1]={a=a,b=b}
 end end
 local half,quarter=math.floor(#cells/2),math.floor(#cells/4)
 table.sort(cells,function(a,b) return a.a<b.a end)
 local cut=(cells[half].a+cells[half+1].a)*.5
 local left,right={},{}
 for i,c in ipairs(cells) do
  local group=if i<=half then left else right
  group[#group+1]=c.b
 end
 table.sort(left); table.sort(right)
 local lc=(left[quarter]+left[quarter+1])*.5
 local rc=(right[quarter]+right[quarter+1])*.5
 local function region(x,z)
  local a,b=fields(x,z)
  if a<=cut then return if b<=lc then 1 else 2 end
  return if b<=rc then 3 else 4
 end
 local names={}
 local home=region(0,0)
 names[home]="forest"
 local others={"desert","snow","jungle"}
 if flip<0 then others[1],others[3]=others[3],others[1] end
 local offset=math.floor(r(0,3))
 local j=0
 for i=1,4 do if i~=home then names[i]=others[(j+offset)%3+1]; j+=1 end end
 local desertRegion=table.find(names,"desert")
 local function biome(x,z) return names[region(x,z)] end
 local function aridity(x,z)
  local a,b=fields(x,z)
  local rightWeight=smooth(cut-.045,cut+.045,a)
  local topL=smooth(lc-.045,lc+.045,b)
  local topR=smooth(rc-.045,rc+.045,b)
  return if desertRegion==1 then (1-rightWeight)*(1-topL) elseif desertRegion==2 then (1-rightWeight)*topL elseif desertRegion==3 then rightWeight*(1-topR) else rightWeight*topR
 end
 return biome,aridity
end
-- Revision 8: macro-climate provinces with controlled repetition, not a
-- four-way partition or pixelwise climate noise. Seeded well-spaced centres
-- guarantee broad interior areas; continuous two-scale warping shapes borders.
local function provinceClimate(seed,bounds)
 local r=rng(seed+5931749)
 local x0,z0=bounds.minX*64,bounds.minZ*64
 local width,depth=(bounds.maxX-bounds.minX+1)*64,(bounds.maxZ-bounds.minZ+1)*64
 local span=math.min(width,depth)
 local target=if span<=4096 then 8 elseif span<=8192 then 10 else 13
 local sx,sz=r(-900,900),r(-900,900)
 local angle=r(0,math.pi*2)
 local sites={{u=.5,v=.5,w=1.12,biome="forest",area=0}}
 -- Best-candidate sampling avoids both a regular grid and tightly clustered seeds.
 for i=2,target do
  local best,score
  for _=1,48 do
   local u,v=r(.075,.925),r(.075,.925)
   local nearest=math.huge
   for _,p in ipairs(sites) do nearest=math.min(nearest,(u-p.u)^2+(v-p.v)^2) end
   local merit=nearest*r(.82,1.18)
   if not score or merit>score then best={u=u,v=v,w=r(.91,1.10),area=0}; score=merit end
  end
  sites[i]=best
 end
 local function warped(u,v)
  local d=math.sqrt((u-.5)^2+(v-.5)^2)
  local fade=smooth(.045,.14,d)
  local a=math.noise(u*3.1+sx,v*3.1+sz,17.3)*.112+math.noise(u*8.4+sx,v*8.4+sz,7.7)*.024
  local b=math.noise(u*3.1+sz,v*3.1-sx,31.2)*.112+math.noise(u*8.4+sz,v*8.4-sx,9.1)*.024
  return u+a*fade,v+b*fade
 end
 local function nearest(u,v)
  local a,b=warped(u,v)
  local winner,dist=1,math.huge
  for i,p in ipairs(sites) do
   local d=((a-p.u)^2+(b-p.v)^2)/p.w
   if d<dist then winner,dist=i,d end
  end
  return winner
 end
 -- Estimate province areas once on a small stratified grid. All four biomes
 -- get a principal province, then remaining provinces favour underrepresented
 -- climates. Relax quotas to retain natural shapes and different world layouts.
 local samples=48
 local grid={}; local adjacent={}
 for i=1,#sites do adjacent[i]={} end
 for z=0,samples-1 do for x=0,samples-1 do
  local id=nearest((x+.5)/samples,(z+.5)/samples)
  local p=sites[id]; p.area+=1/(samples*samples)
  local k=z*samples+x+1; grid[k]=id
  local function edge(other)
   if other and other~=id then adjacent[id][other]=true; adjacent[other][id]=true end
  end
  if x>0 then edge(grid[k-1]) end
  if z>0 then edge(grid[k-samples]) end
 end end
 local totals={forest=sites[1].area,snow=0,desert=0,jungle=0}
 local function preference(p,name)
  local heat=((p.u-.5)*math.cos(angle)+(p.v-.5)*math.sin(angle))*.95
       +math.noise(p.u*2+sx,p.v*2+sz,50)*.22
  local moisture=math.noise(p.u*2.5+sz,p.v*2.5-sx,60)
  if name=="snow" then return -heat
  elseif name=="desert" then return heat-moisture*.24
  elseif name=="jungle" then return heat+moisture*.24
  else return .22-math.abs(heat) end
 end
 local order={"snow","desert","jungle"}
 if r(0,1)<.5 then order[2],order[3]=order[3],order[2] end
 for _,name in ipairs(order) do
  local best,value
  for i,p in ipairs(sites) do
   if not p.biome then
    local score=p.area*3+preference(p,name)*.38
    if not value or score>value then best=i; value=score end
   end
  end
  sites[best].biome=name; totals[name]+=sites[best].area
 end
 local remaining={}
 for i,p in ipairs(sites) do if not p.biome then remaining[#remaining+1]=i end end
 table.sort(remaining,function(a,b) if sites[a].area==sites[b].area then return a<b end; return sites[a].area>sites[b].area end)
 local names={"forest","snow","desert","jungle"}
 for _,i in ipairs(remaining) do
  local p=sites[i]; local best,value
  for _,name in ipairs(names) do
   local joins=false
   for j in pairs(adjacent[i]) do if sites[j].biome==name then joins=true; break end end
   -- Prefer a separated repeat when the area budgets are close, but still
   -- permit neighbouring provinces to merge into a larger main biome.
   local score=totals[name]-preference(p,name)*.07+(if joins then .035 else 0)
   if not value or score<value then best=name; value=score end
  end
  p.biome=best; totals[best]+=p.area
 end
 local function biome(x,z)
  return sites[nearest((x-x0)/width,(z-z0)/depth)].biome
 end
 local function aridity(x,z)
  local u,v=warped((x-x0)/width,(z-z0)/depth)
  local desert,other=math.huge,math.huge
  for _,p in ipairs(sites) do
   local d=((u-p.u)^2+(v-p.v)^2)/p.w
   if p.biome=="desert" then desert=math.min(desert,d) else other=math.min(other,d) end
  end
  return 1-smooth(-.018,.018,desert-other)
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
 if revision==5 or revision==6 then balancedBiome,balancedAridity=balancedClimate(seed,bounds)
 elseif revision==7 then balancedBiome,balancedAridity=regionalClimate(seed,bounds)
 elseif revision==8 then balancedBiome,balancedAridity=provinceClimate(seed,bounds) end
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
 local courses={}
 -- Independent local noise per course; no fixed repeated sine wave or shared phase.
 -- The longitudinal coordinate remains monotonic, so a branch cannot loop over itself.
 local organic=revision==6 or revision==7 or revision==8
 local stronger=revision==7 or revision==8
 local function organicCourse(ax,az,bx,bz,cx,cz,width,phase)
  local dx,dz=cx-ax,cz-az
  local length=math.max(1,math.sqrt(dx*dx+dz*dz))
  local nx,nz=-dz/length,dx/length
  local bend=(bx-(ax+cx)*.5)*nx+(bz-(az+cz)*.5)*nz
  local salt=phase*19.7+shift
  local steps=math.max(24,math.ceil(length/16))
  local broad=if stronger then math.clamp(length*.18,100,345) else math.clamp(length*.13,70,230)
  local result={{x=ax,z=az}}
  local function halfWidth(t)
   local d=t*length
   local variation=math.noise(d/310,salt,8.3)*.38+math.noise(d/115,salt,13.1)*.18
   return width*math.clamp(.85+.27*t+variation,.65,1.55)
  end
  local px,pz,pw=ax,az,halfWidth(0)
  for i=1,steps do
   local t=i/steps
   local d=t*length
   -- Variable local wavelength, bend strength and asymmetry across the entire river.
   local warped=d+math.noise(d/460,salt,3.2)*165
   local envelope=smooth(0,135,d)*smooth(0,180,length-d)
   local amplitude=.85+math.noise(d/570,salt,27.1)*.55
   local sway=(math.noise(warped/205,salt,2.7)*broad*1.8
      +math.noise(warped/83,salt,15.2)*52
      +math.noise(d/420,salt,32.8)*95)*amplitude*envelope
   if stronger then
    -- Longer, visible bends survive the full-map zoom, with smaller irregular curves on top.
    sway=sway*1.22+math.noise(d/680,salt,44.3)*broad*1.6*envelope
   end
   local lateral=2*t*(1-t)*bend+sway
   local x,z=ax+dx*t+nx*lateral,az+dz*t+nz*lateral
   local w=halfWidth(t)
   local vx,vz=x-px,z-pz
   table.insert(segments,{ax=px,az=pz,dx=vx,dz=vz,len=math.max(.001,vx*vx+vz*vz),w=pw,wEnd=w,minX=math.min(px,x)-240,maxX=math.max(px,x)+240,minZ=math.min(pz,z)-240,maxZ=math.max(pz,z)+240})
   result[#result+1]={x=x,z=z}
   px,pz,pw=x,z,w
  end
  courses[#courses+1]=result
  return result
 end
 local function course(ax,az,bx,bz,cx,cz,width,phase)
  if organic then return organicCourse(ax,az,bx,bz,cx,cz,width,phase) end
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
  local hasBranch=if organic then r(0,1)<.70 else i%2==0
  if hasBranch then
   local joinFraction=if organic then r(.25,.72) else .42
   local join=trunk[math.max(2,math.floor(#trunk*joinFraction))]
   local ax=math.clamp(join.x-b.dx*span*.13-b.dz*span*.12,minX+128,maxX-128)
   local az=math.clamp(join.z-b.dz*span*.13+b.dx*span*.12,minZ+128,maxZ-128)
   if ax*ax+az*az>340^2 then course(ax,az,(ax+join.x)*.5-b.dz*60,(az+join.z)*.5+b.dx*60,join.x,join.z,w*.67,r(0,math.pi*2)) end
  end
 end
 -- Coarse spatial index keeps the denser paths from increasing the work of
 -- every new chunk or reveal pixel. Legacy revisions retain their exact scan.
 local coarse={}
 if organic then
  for _,s in ipairs(segments) do
   for iz=math.floor(s.minZ/256),math.floor(s.maxZ/256) do
    for ix=math.floor(s.minX/256),math.floor(s.maxX/256) do
     local k=key(ix,iz)
     local bucket=coarse[k]
     if not bucket then bucket={}; coarse[k]=bucket end
     bucket[#bucket+1]=s
    end
   end
  end
 end
 local riverBins={}; local riverBinCount=0
 local function river(x,z)
  local cx,cz=math.floor(x/64),math.floor(z/64); local k=key(cx,cz)
  local list=riverBins[k]
  if not list then
   if riverBinCount>=4096 then table.clear(riverBins); riverBinCount=0 end
   list={}
   local candidates=if organic then (coarse[key(math.floor(cx/4),math.floor(cz/4))] or {}) else segments
   for _,s in ipairs(candidates) do
    if cx*64<=s.maxX and (cx+1)*64>=s.minX and cz*64<=s.maxZ and (cz+1)*64>=s.minZ then table.insert(list,s) end
   end
   riverBins[k]=list; riverBinCount+=1
  end
  local d,w=math.huge,20
  for _,s in ipairs(list) do
   local t=math.clamp(((x-s.ax)*s.dx+(z-s.az)*s.dz)/s.len,0,1)
   local ds=(x-s.ax-s.dx*t)^2+(z-s.az-s.dz*t)^2
   if ds<d then d=ds; w=if s.wEnd then mix(s.w,s.wEnd,t) else s.w end
  end
  w=w+math.noise(x/170+shift,z/170,7.4)*7
  if organic then w=math.max(8,w) end
  local level=12+16*smooth(0,280,coastDistance(x,z))
  return math.sqrt(d),w,level
 end
 local model={sources=sources,segments=segments,protect=protect,climate=climate,river=river,courses=courses}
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
-- Stable mixed surface: old chunks are byte-for-byte sampled through their
-- historical model. Only the new side of a seam receives the height blend.
function M.mixed(seed,bounds,frozen,versionAt,oldRevision,newRevision,previousModel)
 local revision=newRevision or 7
 local function prior(x,z)
  local v=versionAt(x,z); return if v>=revision then oldRevision else v
 end
 local function inside(x,z) return x>=bounds.minX and x<=bounds.maxX and z>=bounds.minZ and z<=bounds.maxZ end
 local old=previousModel or M.new(seed,bounds,frozen,function(x,z) return inside(x,z) and prior(x,z)>=3 end,function(x,z) return inside(x,z) and prior(x,z)>=4 end,if oldRevision>=5 then oldRevision else nil)
 local fresh=M.new(seed,bounds,frozen,nil,nil,revision)
 local cache={}; local count=0
 local function weight(x,z)
  local cx,cz=math.floor(x/64),math.floor(z/64)
  if versionAt(cx,cz)<revision then return 0 end
  local k=key(cx,cz); local near=cache[k]
  if near==nil then
   if count>=4096 then table.clear(cache); count=0 end
   near={}
   for dx=-3,3 do for dz=-3,3 do
    if versionAt(cx+dx,cz+dz)<revision then near[#near+1]={cx+dx,cz+dz} end
   end end
   if #near==0 then near=false end
   cache[k]=near; count+=1
  end
  if near==false then return 1 end
  local d=math.huge
  for _,p in ipairs(near) do
   local dx=math.max(p[1]*64-x,0,x-(p[1]+1)*64)
   local dz=math.max(p[2]*64-z,0,z-(p[2]+1)*64)
   d=math.min(d,dx*dx+dz*dz)
  end
  return smooth(0,192,math.sqrt(d))
 end
 local model={protect=old.protect,weight=weight}
 function model.height(x,z,base,isCoast)
  local t=weight(x,z)
  if t==0 then return old.height(x,z,base,isCoast) end
  if t==1 then return fresh.height(x,z,base,isCoast) end
  return mix(old.height(x,z,base,isCoast),fresh.height(x,z,base,isCoast),t)
 end
 function model.biome(x,z)
  return if weight(x,z)<.5 then old.biome(x,z) else fresh.biome(x,z)
 end
 function model.snow(x,z) return model.biome(x,z)=="snow" end
 function model.river(x,z)
  local t=weight(x,z)
  if t==0 then return old.river(x,z) end
  if t==1 then return fresh.river(x,z) end
  local d,w,l=old.river(x,z); local nd,nw,nl=fresh.river(x,z)
  -- Gradually narrow old channels and open new ones in the unprotected strip.
  d+=t*math.max(w+8,38); nd+=(1-t)*math.max(nw+8,38)
  if d-w<=nd-nw then return d,w,l end
  return nd,nw,nl
 end
 function model.wet(x,z,height)
  local t=weight(x,z)
  if t==0 then return old.wet(x,z,height) end
  if t==1 then return fresh.wet(x,z,height) end
  if model.protect(x,z)<.90 then return nil end
  local d,w,l=model.river(x,z)
  if d<w+5 and height<l-.15 then return math.floor(l*4+.5)/4 end
 end
 return model
end
-- Reconstruct the actual revision-7 mixed surface before applying revision 8.
-- Merely choosing a raw revision-7 model would erase older blended seams.
function M.mixed8(seed,bounds,frozen,versionAt,baseRevision)
 local function version7(x,z) return math.min(7,versionAt(x,z)) end
 local previous=if baseRevision then M.mixed(seed,bounds,frozen,version7,baseRevision) else M.new(seed,bounds,frozen,nil,nil,7)
 return M.mixed(seed,bounds,frozen,versionAt,7,8,previous)
end
-- Revision 9: forest meadow subregions, retaining the exact revision-8
-- climate, river routes, and earlier mixed surface. Blend only new land.
function M.plains(seed,bounds,old,versionAt)
 local cache={}; local count=0
 local shift=seed%8191*.137
 local function weight(x,z)
  local cx,cz=math.floor(x/64),math.floor(z/64)
  if versionAt(cx,cz)<9 then return 0 end
  local k=key(cx,cz); local near=cache[k]
  if near==nil then
   if count>=4096 then table.clear(cache); count=0 end
   near={}
   for dx=-3,3 do for dz=-3,3 do
    if versionAt(cx+dx,cz+dz)<9 then near[#near+1]={cx+dx,cz+dz} end
   end end
   if #near==0 then near=false end
   cache[k]=near; count+=1
  end
  if not near then return 1 end
  local d=math.huge
  for _,p in ipairs(near) do
   local dx=math.max(p[1]*64-x,0,x-(p[1]+1)*64)
   local dz=math.max(p[2]*64-z,0,z-(p[2]+1)*64)
   d=math.min(d,dx*dx+dz*dz)
  end
  return smooth(0,192,math.sqrt(d))
 end
 local model=table.clone(old)
 function model.plain(x,z)
  local t=weight(x,z)
  if t<=0 or old.biome(x,z)~="forest" then return 0 end
  local coast=math.min(x-bounds.minX*64,(bounds.maxX+1)*64-x,z-bounds.minZ*64,(bounds.maxZ+1)*64-z)
  if coast<180 or old.protect(x,z)<.95 then return 0 end
  local d,w=old.river(x,z)
  -- Stay outside river banks, including the widest possible bed blend.
  local water=smooth(w+176,w+240,d)
  if water<=0 then return 0 end
  local field=math.noise(x/420+shift,z/420-shift,83)*.78+math.noise(x/190+shift,z/190,91)*.22
  local meadow=smooth(-.18,.10,field)
  if meadow<=0 then return 0 end
  -- Fade near nonforest edges to avoid an abrupt plateau on biome boundaries.
  local forest=0
  for dx=-1,1 do for dz=-1,1 do if old.biome(x+dx*64,z+dz*64)=="forest" then forest+=1 end end end
  return t*old.protect(x,z)*water*smooth(180,300,coast)*meadow*(forest/9)^3
 end
 function model.height(x,z,base,isCoast)
  local h=old.height(x,z,base,isCoast)
  if isCoast then return h end
  local t=model.plain(x,z)
  if t==0 then return h end
  local gentle=42+math.noise(x/700+shift,z/700,99)*8
  return mix(h,gentle,t*.96)
 end
 return model
end
return M
