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
for _,big in ipairs({true,false}) do
 s,p,b=arena()
 b.wait,b.guard,b.x,b.y,b.angle=0,0,43,0,math.pi
 b.mass=big and 2 or .4
 p.angle=0
 for i=1,22 do s.step(1/60,1,0) end
 print('contact',p.wait,b.wait)
 assert((big and p.wait>0) or (not big and b.wait>0))
end
s,p=arena()
p.mass=2.74
s.food[1].x,s.food[1].y,s.food[1].wait=10,0,0
s.step(1/60,0,0)
assert(s.divisions==1 and p.mass<1.5)
s=m.new()
for i=1,3600 do
 s.step(1/60,math.cos(i/180),math.sin(i/180))
 if i%600==0 then
 local live=0
 for _,a in ipairs(s.cells) do if a.wait<=0 then live=live+1 end end
 print(i,live,s.meals,s.player.mass)
 end
end
