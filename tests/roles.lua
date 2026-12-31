math.atan2=math.atan2 or math.atan
local M=dofile("src/client/Lagoon.lua")
local s=M.new(27)
local p=s.player
for i=2,#s.cells do s.cells[i].wait=600 end
for _,f in ipairs(s.food) do f.wait=600 end
local function run(n,x)
    for i=1,n do s.step(1/60,x or 0,0) end
end
local function division()
    local g=s.generation
    for i=1,150 do
        local f=s.food[1]
        f.wait,f.x,f.y=0,p.x,p.y
        run(1)
        if s.generation>g then return end
    end
    error("generation stalled")
end
division()
run(120)
for _,id in ipairs({7,8,9,7,7}) do
    assert(s.select(id))
    division()
    run(85)
    assert(s.applied==id)
end
assert(s.capacity==12)
while p.family.count<12 do division() run(20) end
local tally={filter=0,hunter=0,scout=0}
for _,a in ipairs(s.cells) do if a.role then tally[a.role]=tally[a.role]+1 end end
print(tally.filter,tally.hunter,tally.scout,s.group,s.near,p.family.count)
assert(tally.filter==1 and tally.hunter==1 and tally.scout==9)
print("12 cells and three roles OK")
local q=M.new(17)
s,p=q,q.player
for i=2,#s.cells do s.cells[i].wait=600 end
for _,f in ipairs(s.food) do f.wait=600 end
p.energy=50
s.genes[10]=1
for _,l in ipairs(s.lights) do l.x,l.y=800,800 end
run(60)
assert(not s.light and math.abs(p.energy-49.18)<.001)
s.lights[1].x,s.lights[1].y=0,0
run(60)
assert(s.light and math.abs(p.energy-51.74)<.001)
s.genes[11]=1
run(43)
assert(s.charge==1)
run(1,1)
assert(s.burst>0 and p.energy<48)
print("light, shade and sprint OK")
