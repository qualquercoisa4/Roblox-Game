-- Run the actual page and print code through a complete first visit.
task={spawn=function(f) f() end}
local dummy={Position={},Lerp=function(self)return self end}
setmetatable(dummy,{__mul=function()return dummy end})
local function new()return dummy end
local function scale(x,y)return {X=x,Y=y} end
CFrame={new=new,Angles=new}
Vector3={new=new} Vector2={new=scale}
UDim2={fromScale=scale,fromOffset=scale} UDim=Vector2
Color3={fromHex=new}
Enum={NormalId={},SurfaceGuiSizingMode={},TextXAlignment={},TextYAlignment={},Font={}}
math.clamp=function(x,a,b)return math.min(b,math.max(x,a))end
local event={Connect=function()return {Disconnect=new}end}
local gui={}
game={Players={LocalPlayer={PlayerGui=gui}},GetService=function()return {InputBegan=event,TouchTap=event}end}
local photos,portraits={},{}
Instance={new=function(k,parent)
    local o={Parent=parent}
    if k=="ImageLabel" then photos[#photos+1]=o end
    return o
end}
script={Parent=setmetatable({},{__index=function(_,k)return k end})}
require=function(k)
    if k=="Set" then return {part=function()return {Destroying=event}end} end
    if k=="Portrait" then return function(_,photo)portraits[#portraits+1]=photo end end
    return dofile("src/client/"..k..".lua")
end
local function L(a,b)return a end
local db=require("Investigation")(L,require("Lines")(L),require("Case")(L))
local update,cleanup,busy,open=require("Archive")({}, {dummy,dummy,dummy},L,{{photo=1},{photo=2},{photo=3}},db)
assert(#photos==4 and #portraits==3)
for i,o in ipairs(photos) do
    assert(o.Parent.ClipsDescendants and o.Image==(i<=2 and "rbxassetid://104638496852653" or "rbxassetid://138536784346020"))
    local x,y=(.5-o.Position.X)/o.Size.X,(.5-o.Position.Y)/o.Size.Y
    assert(math.abs(x-(i>2 and .5 or i==1 and .25 or .75))<.001)
    assert(math.abs(y-(i<=3 and .25 or .75))<.001)
end
local cam={ViewportSize={X=840,Y=380},FieldOfView=60,CFrame=dummy}
local function frames(n)for i=1,n do update(1/30,cam) end end
frames(1)
open(1,1)
for i,p in ipairs(db.photos) do
    assert(not db.known[p.id])
    frames(40)
    assert(db.known[p.id] and #db.notes[4]==i)
    if i<4 then assert(busy()=="next") open("next") end
end
assert(busy()=="last")
open("close") frames(20)
assert(not busy() and not db:nextPhoto())
open(3,1)
for i,name in ipairs({"bia","nilo","davi"}) do
    frames(40) assert(db.known[name])
    open("next")
end
frames(20) assert(not busy())
cleanup()
print("All 7 paper pages, atlas crops, folder transitions and return to desk OK")
