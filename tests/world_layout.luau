local Layout=require("../src/shared/WorldLayout")
local function make(legacy)
	local r={width=4096,seed=12345,edits={["8:8"]={}},position={0,38,0}}
	r.layout=Layout.new(r.width,legacy)
	return r
end
local defs={{id="test",revision=1,side=8}}
local r=make(false)
Layout.mark(r.layout,-3,-7); Layout.mark(r.layout,20,20)
assert(Layout.seen(r.layout,-3,-7) and not Layout.seen(r.layout,-3,-8))
local l,changed=Layout.plan(r,defs)
assert(changed and #l.patches==1)
local p=l.patches[1]
for x=p.minX,p.maxX do for z=p.minZ,p.maxZ do
	assert(not Layout.seen(l,x,z))
	assert(math.max(math.abs(x-8),math.abs(z-8))>3)
	assert(math.max(math.abs(x),math.abs(z))>3)
end end
local _,again=Layout.plan(r,defs); assert(not again and #l.patches==1)
local legacy=make(true)
local before=legacy.layout.bounds
local result=Layout.plan(legacy,defs)
assert(#result.patches==1)
local patch=result.patches[1]
for x=patch.minX,patch.maxX do for z=patch.minZ,patch.maxZ do assert(not Layout.inside(before,x,z)) end end
local full=make(false)
for x=-32,31 do for z=-32,31 do Layout.mark(full.layout,x,z) end end
local extended=Layout.plan(full,defs)
assert(#extended.patches==1 and (extended.bounds.minX<-32 or extended.bounds.maxX>31 or extended.bounds.minZ<-32 or extended.bounds.maxZ>31))
local blocked=make(false)
for x=-60,60 do for z=-60,60 do Layout.mark(blocked.layout,x,z) end end
local none=Layout.plan(blocked,defs)
assert(#none.patches==0)
print("World layout tests passed")

local safe=make(false); safe.plantedTrees={["10:10"]={}}; safe.members={guest={position={-640,40,-640}}}; safe.drops={item={p={640,40,-640}}}
local nextLayout=Layout.plan(safe,{{id="desert",revision=1,side=14},{id="river_valley",revision=1,side=20}})
for _,p in ipairs(nextLayout.patches) do for _,pos in ipairs({{10,10},{-10,-10},{10,-10}}) do assert(not Layout.inside(p,pos[1],pos[2])) end end
assert(#nextLayout.patches==2)
print("Protected region migrations passed")

local Natural=require("../src/shared/NaturalWorld")
local migrated=make(false)
Layout.mark(migrated.layout,4,6); migrated.buildings={base={p={640,40,640},layer="surface"}}
local l,changed=Layout.enableNatural(migrated)
assert(changed and l.natural.version==1)
local frozen={explored=l.natural.protected}
assert(Layout.seen(frozen,4,6) and Layout.seen(frozen,10,10))
assert(not Layout.seen(frozen,-22,-22))
local m=Natural.new(migrated.seed,l.bounds,function(x,z) return Layout.seen(frozen,x,z) end)
assert(m.protect(4*64+32,6*64+32)==0)
assert(m.height(4*64+32,6*64+32,40,false)==40)
assert(m.biome(0,0)=="forest")
assert(#m.sources>=4)
local fresh=Natural.new(12345,l.bounds,function() return false end)
local nDesert,nForest=0,0
for x=-1900,1900,100 do for z=-1900,1900,100 do
 if fresh.biome(x,z)=="desert" then nDesert+=1 else nForest+=1 end
end end
assert(nDesert>100 and nForest>100)
for _,source in ipairs(fresh.sources) do
 assert(source.x^2+source.z^2<900^2)
 local d,w,level=fresh.river(source.x,source.z); assert(d<.01 and w>10)
 assert(fresh.height(source.x,source.z,40,false)<level-4)
 assert(fresh.wet(source.x,source.z,fresh.height(source.x,source.z,40,false)))
end
local _,again=Layout.enableNatural(migrated); assert(again==false)
print("Natural climate, nearby river sources, safe migration and persistence passed")

-- Survey several seeds and sizes, verify mouth levels and repeatability.
for _,width in ipairs({4096,8192,16384}) do
 local b=Layout.new(width,false).bounds
 for _,seed in ipairs({7,12345,983127}) do
  local a=Natural.new(seed,b,function() return false end)
  local again=Natural.new(seed,b,function() return false end)
  local near=math.huge
  for i,src in ipairs(a.sources) do
   near=math.min(near,math.sqrt(src.x^2+src.z^2))
   assert(src.x==again.sources[i].x and src.z==again.sources[i].z)
   local d,w,y=a.river(src.x,src.z)
   assert(d<.001 and w>10 and y>=12 and y<=28)
  end
  assert(near<800)
  local count=0
  for i=-4,4 do for j=-4,4 do
   local x,z=i*width/10,j*width/10
   local h=a.height(x,z,40,false)
   assert(h==h and h>-24 and h<112)
   if a.biome(x,z)=="desert" then count+=1 end
  end end
  assert(count>0 and count<81)
 end
end
print("Multi-seed natural world survey passed")

local V=require("../src/shared/VisibilityRules")
local all=function() return true end
local loaded=function(x,z) return math.abs(x)<=1 and math.abs(z)<=1 end
assert(V.clearance(32,32,64,all,all)==256)
assert(V.clearance(32,32,64,loaded,all)==96)
assert(V.clearance(63,32,64,function(x,z) return x<=0 end,all)==0)
local start,density=V.surface(256,32)
assert(start==112 and density==.58)
local near,dense=V.surface(0,32)
assert(near==88 and dense>density)
local a,b=V.cave(256,32); assert(a==55 and b==124)
local c,d=V.cave(0,32); assert(c<d and d>=76)
assert(V.CameraMax==32)
print("Atmosphere foreground protection and cave visibility passed")

local Map=require("../src/shared/MapRules")
local tiles={}
assert(Map.step(4096)==16 and Map.step(16384)==32)
assert(Map.put(tiles,-1,-17,"a"))
assert(Map.get(tiles,-1,-17)=="a" and Map.get(tiles,-2,-17)==".")
assert(not Map.put(tiles,-1,-17,"i") and Map.get(tiles,-1,-17)=="a")
assert(Map.put(tiles,16,16,"i") and Map.get(tiles,16,16)=="i")
for _,value in pairs(tiles) do assert(#value==256) end
assert(Map.color("desert",40,false)=="e" and Map.color("forest",40,true)=="i")
assert(Map.color(nil,nil,nil,2)=="j")
assert(Map.origin(0,400,-1000,1000)==-200)
assert(Map.origin(-999,400,-1000,1000)==-1000)
print("Persistent cartography tiles, palette and pan limits passed")

local HUD=require("../src/shared/HUDLayout")
for _,size in ipairs({{568,260},{640,300},{800,350},{960,380},{1280,520},{390,720}}) do
 for _,expanded in ipairs({true,false}) do for _,goals in ipairs({true,false}) do
  local h=HUD.metrics(size[1],size[2],true,expanded,goals)
  assert(h.top+h.height+5+h.goalHeight<=size[2]-(if size[2]>=500 then 184 else 145))
  assert(h.width<=size[1] and h.goalWidth<=size[1])
 end end
end
local sx,sz=HUD.spans(4096,4096,2.5,5)
assert(math.abs(sx/sz-2.5)<.001 and sz<4096)
print("Responsive HUD action reserve and rectangular map aspect passed")

local Commands=require("../src/shared/CommandRules")
local cmd,args=Commands.parse("/teleport ~10 ~ ~ superficie"); assert(cmd=="tp" and #args==4)
assert(Commands.coord("~10",100)==110 and Commands.coord("~",3)==3 and Commands.coord("nan",1)==nil)
assert(not Commands.canModify(false,"free") and Commands.canModify(true,"free") and not Commands.canModify(true,"survival"))
assert(Commands.item("14",{torch=true})=="torch")
print("Free mode command and authorization rules passed")

assert(Commands.mode("survival")=="survival" and Commands.mode("s")=="survival" and Commands.mode("1")=="survival")
assert(Commands.mode("free")=="free" and Commands.mode("f")=="free" and Commands.mode("0")=="free")
assert(Commands.mode("2")==nil)
assert(Commands.parse("/dar wood")=="give" and Commands.parse("/modo me s")=="mode")
local host={Name="Host"}; local guest={Name="Guest"}; local roster={host,guest}
assert(Commands.targets("@gUeSt",host,roster)[1]==guest and #Commands.targets("all",host,roster)==2)
assert(Commands.targets("me",host,roster)[1]==host and #Commands.targets("@Gu",host,roster)==0)
assert(Commands.memberMode(false,"free","free")=="survival" and Commands.memberMode(true,"survival","free")=="survival")
assert(not Commands.canTarget(true,true,"survival",false) and not Commands.canTarget(true,false,"free",false) and Commands.canTarget(true,false,"free",true) and not Commands.canTarget(false,true,"free",true))
print("Multiplayer modes, command aliases, exact targets and permissions passed")

local Deep=require("../src/shared/DeepLayout")
local Layers=require("../src/shared/LayerRules")
assert(Deep.canBreak(3) and Deep.canBreak(4) and not Deep.canBreak(2))
assert(Layers.fromY(-600)=="deep" and Layers.fromY(-260)=="cave" and Layers.fromY(60)=="surface")
for _,seed in ipairs({12345,42,90210}) do
 local d=Deep.new(seed,{minX=-32,maxX=31,minZ=-32,maxZ=31})
 local a=d:gate(2,2); assert(a and not d:gate(3,2))
 local floor,h=d:sample(a.x,a.z); assert(floor>Deep.MinY and h>=70 and floor+h<Deep.MaxY)
 local b=d:node(1,0)
 if d:linked(0,0,1,0) then
  -- Every vein's centreline must have usable clearance.
  local net=d:network(0,0); local count=0
  for _,e in ipairs(net.veins) do local x,z=(e.a.x+e.b.x)/2,(e.a.z+e.b.z)/2; if d:valid(math.floor(x/64),math.floor(z/64)) then local _,c=d:sample(x,z); assert(c>=16); count+=1 end end
  assert(count>0)
 end
end
print("Deep cave deterministic halls, veins, depth and tool strength passed")

assert(Layers.VoidY<Deep.MinY-50, "Engine void must be below deep cave terrain")

assert(Commands.canRestoreFree(true,true,"survival") and not Commands.canRestoreFree(false,true,"survival") and not Commands.canRestoreFree(true,false,"survival") and not Commands.canRestoreFree(true,true,"free"))

local snowBounds={minX=-32,maxX=31,minZ=-32,maxZ=31}
local SnowNatural=require("../src/shared/NaturalWorld")
local snowModel=SnowNatural.new(12345,snowBounds,function() return false end,function(x,z) return x~=0 end)
local oldSnowModel=SnowNatural.new(12345,snowBounds,function() return false end)
local snowy=0; local frozenWater=0
for x=-1900,1900,48 do for z=-1900,1900,48 do
 local h=snowModel.height(x,z,65,false); assert(h==oldSnowModel.height(x,z,65,false))
 if snowModel.biome(x,z)=="snow" then snowy+=1; assert(math.floor(x/64)~=0); if snowModel.wet(x,z,h) then frozenWater+=1 end end
end end
assert(snowy>0 and frozenWater>0 and snowModel.biome(0,0)=="forest")
print("Snow overlay and continuous river geometry passed")

local jungle=Natural.new(12345,snowBounds,function() return false end,function() return true end,function(x,z) return x~=0 end)
local noJungle=Natural.new(12345,snowBounds,function() return false end,function() return true end)
local jungleCount=0
for x=-1900,1900,64 do for z=-1900,1900,64 do
 assert(jungle.height(x,z,65,false)==noJungle.height(x,z,65,false))
 if jungle.biome(x,z)=="jungle" then jungleCount+=1; assert(noJungle.biome(x,z)=="forest" and math.floor(x/64)~=0) end
end end
assert(jungleCount>0)
print("Jungle overlay preserves terrain and protected chunks")


-- Equal biome budgets on new worlds; central beginner safety is included in
-- the forest quota. Sample the real classifier, not a separate preview map.
local History=require("../src/shared/GenerationHistory")
for _,width in ipairs({4096,8192,16384}) do
 for _,seed in ipairs({7,12345,983127}) do
  local record={seed=seed,width=width,layout=Layout.new(width,false)}
  record.layout.biomeRevision=5
  History.prepare(record); Layout.enableNatural(record); Layout.enableSnow(record)
  History.note(record.layout,"surface",0,0,0)
  assert(History.surface(record.layout))
  local b=record.layout.bounds
  local mask={explored=record.layout.natural.protected}
  local frozen=function(x,z) return Layout.seen(mask,x,z) end
  local model=Natural.new(seed,b,frozen,nil,nil,5)
  local legacy=Natural.new(seed,b,frozen,function() return true end,function() return true end)
  local counts={forest=0,desert=0,snow=0,jungle=0}
  for z=b.minZ,b.maxZ do for x=b.minX,b.maxX do
   local biome=model.biome(x*64+32,z*64+32)
   counts[biome]+=1
  end end
  local quota=(b.maxX-b.minX+1)*(b.maxZ-b.minZ+1)/4
  for name,count in pairs(counts) do assert(count==quota,name..": "..count.." vs "..quota) end
  assert(model.biome(0,0)=="forest" and model.biome(128,-128)=="forest")
  assert(model.biome((b.maxX+1)*64+32,0)=="forest")
  assert(History.versionAt(record.layout,"surface",0,0)==5)
  assert(not History.prepare(record) and not History.surface(record.layout))
  for i,p in ipairs(model.sources) do
   assert(p.x==legacy.sources[i].x and p.z==legacy.sources[i].z)
  end
  if width==4096 then
   local same=Natural.new(seed,b,frozen,nil,nil,5)
   for x=-1900,1900,137 do for z=-1900,1900,137 do
    assert(model.biome(x,z)==same.biome(x,z))
    local h=model.height(x,z,65,false)
    assert(h==h and h>-24 and h<112)
   end end
  end
 end
end
local oldRecord={seed=12345,width=4096,layout=Layout.new(4096,false)}
History.prepare(oldRecord); Layout.enableNatural(oldRecord); Layout.enableSnow(oldRecord); History.surface(oldRecord.layout)
assert(History.versionAt(oldRecord.layout,"surface",24,24)==10 and not History.surface(oldRecord.layout))
print("Balanced biome quotas, deterministic fields, river routes and legacy revision passed")

-- Organic river revision: retain quota fields and old worlds, and validate the
-- actual sampled centreline, variable banks, endpoints and deterministic shape.
for _,width in ipairs({4096,8192,16384}) do
 local b=Layout.new(width,false).bounds
 for _,seed in ipairs({7,12345,983127}) do
  local frozen=function() return false end
  local prev=Natural.new(seed,b,frozen,nil,nil,5)
  local river=Natural.new(seed,b,frozen,nil,nil,6)
  local same=Natural.new(seed,b,frozen,nil,nil,6)
  assert(#river.courses>=#river.sources and #same.courses==#river.courses)
  local curved=0
  for i,course in ipairs(river.courses) do
   local first,last=course[1],course[#course]
   local dx,dz=last.x-first.x,last.z-first.z
   local chord=math.sqrt(dx*dx+dz*dz)
   local length=0
   local lo,hi=math.huge,0
   for j,p in ipairs(course) do
    local q=same.courses[i][j]
    assert(p.x==q.x and p.z==q.z)
    if j>1 then
     local a=course[j-1]; length+=math.sqrt((a.x-p.x)^2+(a.z-p.z)^2)
    end
    local d,w,y=river.river(p.x,p.z)
    assert(d<.001 and w>=8 and y>=12 and y<=28)
    lo=math.min(lo,w); hi=math.max(hi,w)
   end
   assert(hi-lo>1)
   if length>chord*1.10 then curved+=1 end
  end
  assert(curved>=math.floor(#river.sources/2),"Too few winding courses")
  for x=b.minX,b.maxX,7 do for z=b.minZ,b.maxZ,7 do
   assert(river.biome(x*64+32,z*64+32)==prev.biome(x*64+32,z*64+32))
  end end
  for _,p in ipairs(river.sources) do
   local h=river.height(p.x,p.z,65,false)
   assert(river.wet(p.x,p.z,h))
  end
 end
end
for _,revision in ipairs({5,6}) do
 local r={width=4096,seed=12345,layout=Layout.new(4096,false)}
 r.layout.biomeRevision=revision
 History.prepare(r); Layout.enableNatural(r); Layout.enableSnow(r)
 History.note(r.layout,"surface",20,20,0)
 assert(History.surface(r.layout))
 assert(History.versionAt(r.layout,"surface",20,20)==revision)
 assert(History.versionAt(r.layout,"surface",24,24)==10)
 assert(not History.prepare(r) and not History.surface(r.layout))
end
print("Organic rivers: reproducibility, curvature, variable widths, water and old revisions passed")

-- Revision 7 uses four large regions, not independently scattered chunks.
for _,width in ipairs({4096,8192,16384}) do
 for _,seed in ipairs({7,12345,983127}) do
  local record={seed=seed,width=width,layout=Layout.new(width,false)}
  record.layout.biomeRevision=7
  History.prepare(record); Layout.enableNatural(record); Layout.enableSnow(record)
  History.upgrade(record.layout,"surface",7,7)
  assert(record.layout.surfaceBaseRevision==nil)
  local b=record.layout.bounds
  local mask={explored=record.layout.natural.protected}
  local frozen=function(x,z) return Layout.seen(mask,x,z) end
  local model=Natural.new(seed,b,frozen,nil,nil,7)
  local n=b.maxX-b.minX+1
  local grid,counts,first={},{forest=0,snow=0,desert=0,jungle=0},{}
  for z=0,n-1 do for x=0,n-1 do
   local i=z*n+x+1; local biome=model.biome((x+b.minX)*64+32,(z+b.minZ)*64+32)
   grid[i]=biome; counts[biome]+=1; first[biome]=i
  end end
  for name,count in pairs(counts) do
   assert(count==n*n/4,"Quota "..name.." "..count)
   local stack={first[name]}; local visited={[first[name]]=true}; local connected=0
   while #stack>0 do
    local i=table.remove(stack); connected+=1
    local x,z=(i-1)%n,math.floor((i-1)/n)
    for dx=-1,1 do for dz=-1,1 do
     local xx,zz=x+dx,z+dz; local j=zz*n+xx+1
     if xx>=0 and xx<n and zz>=0 and zz<n and not visited[j] and grid[j]==name then visited[j]=true; stack[#stack+1]=j end
    end end
   end
   assert(connected==count,"Fragmented "..name)
  end
  assert(model.biome(0,0)=="forest")
  for _,course in ipairs(model.courses) do
   for i=1,#course,17 do
    local p=course[i]; local d,w,l=model.river(p.x,p.z)
    assert(d<.001 and w>=8 and l>=12 and l<=28)
   end
  end
 end
end
-- Persisted revision-6 protection is immutable, including boss/ruin and edits.
local migrated={width=4096,seed=12345,layout=Layout.new(4096,false),edits={["-12:12"]={}},members={guest={position={640,50,640},cartography={step=16,surface={["2:2"]="a"..string.rep(".",255)}}}}}
migrated.layout.biomeRevision=6
History.prepare(migrated); Layout.enableNatural(migrated); Layout.enableSnow(migrated)
History.upgrade(migrated.layout,"surface",6,6)
History.note(migrated.layout,"surface",4,4,0)
assert(History.surface(migrated.layout))
assert(migrated.layout.surfaceBaseRevision==6)
assert(History.versionAt(migrated.layout,"surface",4,4)==6 and History.versionAt(migrated.layout,"surface",-12,12)==6)
assert(History.versionAt(migrated.layout,"surface",-24,-24)==10)
local b=migrated.layout.bounds
local frozen=function(x,z) return Layout.seen({explored=migrated.layout.natural.protected},x,z) end
local old=Natural.new(migrated.seed,b,frozen,nil,nil,6)
local new=Natural.new(migrated.seed,b,frozen,nil,nil,7)
local mixed=Natural.mixed(migrated.seed,b,frozen,function(x,z) return math.min(7,History.versionAt(migrated.layout,"surface",x,z)) end,6)
for dx=2,62,8 do for dz=2,62,8 do
 local x,z=4*64+dx,4*64+dz
 local height=old.height(x,z,65,false)
 assert(mixed.height(x,z,65,false)==height)
 assert(mixed.biome(x,z)==old.biome(x,z))
 local d,w,l=mixed.river(x,z); local od,ow,ol=old.river(x,z)
 assert(d==od and w==ow and l==ol and mixed.wet(x,z,height)==old.wet(x,z,height))
end end
assert(mixed.weight(-1500,-1500)==1)
assert(mixed.height(-1500,-1500,65,false)==new.height(-1500,-1500,65,false))
assert(mixed.biome(-1500,-1500)==new.biome(-1500,-1500))
assert(mixed.weight(320,288)==0 and mixed.weight(384,288)>0 and mixed.weight(384,288)<1)
assert(math.abs(mixed.height(319.99,288,65,false)-mixed.height(320.01,288,65,false))<.2)
History.note(migrated.layout,"surface",-24,-24,0)
assert(not History.surface(migrated.layout) and History.versionAt(migrated.layout,"surface",-24,-24)==10)
print("Connected regional biomes, legacy surface protection and new-side migration passed")

-- Macro-provinces: broad main areas and repeated regions, no tiny noise mosaic.
for _,width in ipairs({4096,8192,16384}) do
 for _,seed in ipairs({7,12345,983127,42,6789}) do
  local b=Layout.new(width,false).bounds
  local frozen=function() return false end
  local model=Natural.new(seed,b,frozen,nil,nil,8)
  local old=Natural.new(seed,b,frozen,nil,nil,7)
  local n=b.maxX-b.minX+1
  local grid,counts,seen={},{forest=0,snow=0,desert=0,jungle=0},{}
  for z=0,n-1 do for x=0,n-1 do
   local name=model.biome((x+b.minX)*64+32,(z+b.minZ)*64+32)
   grid[z*n+x+1]=name; counts[name]+=1
  end end
  local largest={forest=0,snow=0,desert=0,jungle=0}; local regions=0; local tiny=0
  for i,name in ipairs(grid) do
   if not seen[i] then
    local stack={i}; seen[i]=true; local count=0
    while #stack>0 do
     local k=table.remove(stack); count+=1
     local x,z=(k-1)%n,math.floor((k-1)/n)
     for dx=-1,1 do for dz=-1,1 do
      local xx,zz=x+dx,z+dz; local j=zz*n+xx+1
      if xx>=0 and xx<n and zz>=0 and zz<n and not seen[j] and grid[j]==name then seen[j]=true; stack[#stack+1]=j end
     end end
    end
    largest[name]=math.max(largest[name],count)
    if count>=n*n*.025 then regions+=1 elseif count<n*n*.005 then tiny+=count end
   end
  end
  for name,count in pairs(counts) do
   assert(count>=n*n*.10 and count<=n*n*.45,"Biome budget "..name.." "..count)
   assert(largest[name]>=n*n*.055,"No main region "..name)
  end
  assert(regions>=4 and regions<=16 and tiny<n*n*.02)
  assert(model.biome(0,0)=="forest")
  for i,p in ipairs(model.sources) do assert(p.x==old.sources[i].x and p.z==old.sources[i].z) end
  for _,p in ipairs(model.sources) do assert(model.wet(p.x,p.z,model.height(p.x,p.z,65,false))) end
 end
end
-- Migration from a mixed revision-7 world must retain the actual older seam.
local saved={width=4096,seed=12345,layout=Layout.new(4096,false)}
saved.layout.biomeRevision=6
History.prepare(saved); Layout.enableNatural(saved); Layout.enableSnow(saved)
History.upgrade(saved.layout,"surface",6,6)
History.note(saved.layout,"surface",4,4,0)
saved.layout.surfaceBaseRevision=6
History.upgrade(saved.layout,"surface",6,7)
History.note(saved.layout,"surface",5,4,0)
local sb=saved.layout.bounds
local frozen=function() return false end
local before=Natural.mixed(saved.seed,sb,frozen,function(x,z) return math.min(7,History.versionAt(saved.layout,"surface",x,z)) end,6)
local x,z=352,288
local height=before.height(x,z,65,false); local biome=before.biome(x,z)
local d,w,l=before.river(x,z); local wet=before.wet(x,z,height)
assert(History.surface(saved.layout) and saved.layout.surfaceBaseRevision==6 and saved.layout.surfaceMigrated8)
local after=Natural.mixed8(saved.seed,sb,frozen,function(x,z) return History.versionAt(saved.layout,"surface",x,z) end,6)
assert(History.versionAt(saved.layout,"surface",4,4)==6 and History.versionAt(saved.layout,"surface",5,4)==7)
assert(after.height(x,z,65,false)==height and after.biome(x,z)==biome and after.wet(x,z,height)==wet)
local ad,aw,al=after.river(x,z); assert(ad==d and aw==w and al==l)
local fresh=Natural.new(saved.seed,sb,frozen,nil,nil,8)
assert(after.weight(-1500,-1500)==1 and after.biome(-1500,-1500)==fresh.biome(-1500,-1500))
assert(not History.surface(saved.layout))
local newRecord={width=4096,seed=7,layout=Layout.new(4096,false)}
newRecord.layout.biomeRevision=8
History.prepare(newRecord); Layout.enableNatural(newRecord); Layout.enableSnow(newRecord)
assert(History.surface(newRecord.layout) and not newRecord.layout.surfaceMigrated8 and not History.surface(newRecord.layout))
print("Macro-climate provinces, main biome areas, retained rivers and nested surface migration passed")

-- Revision 9 is additive: old terrain and rivers are exactly unchanged,
-- while fresh forest clearings have a lower local relief and stay away from beds.
local rec={width=4096,seed=7,layout=Layout.new(4096,false)}
rec.layout.biomeRevision=8
History.prepare(rec); Layout.enableNatural(rec); Layout.enableSnow(rec)
History.upgrade(rec.layout,"surface",8,8)
History.note(rec.layout,"surface",0,0,1)
assert(History.surface(rec.layout) and History.versionAt(rec.layout,"surface",0,0)==8)
local bounds=rec.layout.bounds
local base=Natural.new(rec.seed,bounds,function() return false end,nil,nil,8)
local meadow=Natural.plains(rec.seed,bounds,base,function(cx,cz) return History.versionAt(rec.layout,"surface",cx,cz) end)
assert(meadow.height(32,32,53,false)==base.height(32,32,53,false))
assert(not History.surface(rec.layout))
local plains=0
for x=-1800,1800,32 do for z=-1800,1800,32 do
 local t=meadow.plain(x,z)
 assert(t>=0 and t<=1)
 if t>.75 then
  plains+=1
  assert(base.biome(x,z)=="forest")
  assert(math.abs(meadow.height(x,z,65,false)-meadow.height(x,z,35,false))<9)
 end
 local d,w=base.river(x,z)
 if d<w+176 then assert(t==0) end
end end
assert(plains>0,"No substantial flat clearings")
print("Revision 9 meadow protection, hydrology and relief passed")
