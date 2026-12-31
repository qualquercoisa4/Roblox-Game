math.atan2=math.atan2 or math.atan
local m=dofile('src/client/Lagoon.lua')
local function arena()
 local s=m.new()
 for i=2,#s.cells do s.cells[i].wait=100 end
 for _,f in ipairs(s.food) do f.wait=100 end
 s.player.guard=0
 return s,s.player,s.cells[2]
end
local s,p,b=arena()
s.food[1].x,s.food[1].y,s.food[1].wait=10,0,0
s.step(1/60,0,0)
assert(p.mass>1 and p.energy>83)
for i=1,60 do s.step(1/60,1,0) end
assert(p.vx>200)
for i=1,60 do s.step(1/60,0,0) end
assert(p.vx<1)
s,p=arena()
p.mass=1.93
s.food[1].x,s.food[1].y,s.food[1].wait=10,0,0
s.step(1/60,0,0)
local daughter=s.cells[#s.cells]
assert(s.divisions==1 and daughter.family==p.family and math.abs(p.mass+daughter.mass-2.06)<.0001)
daughter.x,daughter.y=126,0
s.food[2].x,s.food[2].y,s.food[2].wait=128,0,0
s.step(1/60,0,0)
assert(s.lastMeal==daughter and math.abs(p.mass-1.095)<.001 and p.mass==daughter.mass)
for _,big in ipairs({true,false}) do
 s,p,b=arena()
 for i=1,1050 do s.step(1/60,0,0) end
 s.divisions=1
 b.wait,b.guard,b.x,b.y,b.angle=0,0,43,0,math.pi
 b.family.style=3
 b.mass=big and 2 or .4
 p.angle=0
 for i=1,50 do s.step(1/60,0,0) end
 assert((big and p.wait>0) or (not big and b.wait>0))
end
for seed=1,4 do
 s=m.new(seed)
 local shapes={}
 for _,a in ipairs(s.cells) do assert(not shapes[a.family.shape]) shapes[a.family.shape]=true end
 for i=1,3600 do
    s.step(1/60,1,0)
    if i==240 then print("straight",seed,s.meals,s.divisions) assert(s.divisions>0) end
    if i%120==0 then
        local counts={}
        for _,a in ipairs(s.cells) do
            if a.wait<=0 then counts[a.family]=(counts[a.family] or 0)+1 end
        end
        for f,n in pairs(counts) do assert(f.count==n and n<=6) end
    end
 end
 print("minute",seed,s.meals,s.divisions,#s.cells)
end
-- A daughter is the next playable body. Siblings never consume each other.
s,p,b=arena()
for i=1,1050 do s.step(1/60,0,0) end
p.mass=1.92
s.food[1].x,s.food[1].y,s.food[1].wait=0,0,0
s.step(1/60,0,0)
daughter=s.cells[#s.cells]
daughter.x,daughter.y=0,200
p.guard=0
b.wait,b.guard,b.x,b.y,b.angle,b.mass=0,0,45,0,math.pi,2
b.family.style=3
for i=1,50 do s.step(1/60,0,0) end
assert(s.inherit>0 and p.wait==0 and p.family.count==1 and (daughter.retired or daughter.family~=p.family) and p.y>100)
print("Succession OK")
