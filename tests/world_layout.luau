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
