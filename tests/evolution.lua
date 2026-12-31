math.atan2=math.atan2 or math.atan
local M=dofile("src/client/Lagoon.lua")
local s=M.new(17)
local p=s.player
local function run(n,x,y)
    for i=1,n do s.step(1/60,x,y) end
end
for i=2,#s.cells do s.cells[i].wait=300 end
for _,f in ipairs(s.food) do f.wait=300 end
local function feed()
    local f=s.food[1]
    f.wait,f.x,f.y=0,p.x,p.y
    run(1,0,0)
end
for i=1,8 do feed() end
assert(s.divisions==1 and s.generation==2)
run(120,0,0)
assert(s.group and not s.select(4))
local before=s.points
assert(s.select(1) and s.points==before-10 and not s.select(2))
assert(s.genes[1]==0)
for i=1,16 do feed() end
assert(s.genes[1]==1 and not s.pending)
run(360,1,0)
print("separation",s.near,s.group)
assert(not s.group and s.near==0)
assert(s.select(4))
run(350,0,0)
print("rejoin",s.near,s.group)
assert(s.group)
for i=1,175 do feed() end
print("capacity",s.generation,p.family.count,s.points)
assert(s.generation>7 and p.family.count==6 and s.genes[4]==1)
run(1100,0,0)
assert(s.season~=1)
print("Evolution OK")
assert(s.goal>=1 and s.goal<=3)
local old=s.goal
s.deadline=.001
run(1,0,0)
assert(s.goal~=old)
s.goal,s.done,s.limit,s.deadline=2,7,8,35
s.group,s.bias=false,0
local score=s.points
feed()
assert(s.goals>=1 and s.points>=score+9 and s.reward>0)
print("Bonus and expiry OK")
