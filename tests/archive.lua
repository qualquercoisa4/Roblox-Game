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
local function signal() return {Connect=function(self,f) self.fire=f return {Disconnect=new} end} end
local down,up=signal(),signal()
Enum.UserInputType={Touch=1,MouseButton1=2}
local gui={}
game={Players={LocalPlayer={PlayerGui=gui}},GetService=function()return {InputBegan=down,InputEnded=up,TouchTap=event}end}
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
local folders={}
local hit
for i=1,3 do
    folders[i]=setmetatable({Position={Y=3},PointToObjectSpace=function() return {X=hit==i and 0 or 3,Z=0} end},getmetatable(dummy))
end
local update,cleanup,busy,open=require("Archive")({}, folders,L,{{photo=1},{photo=2},{photo=3}},db)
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
local direction=setmetatable({Y=-1},{__mul=new})
cam.ViewportPointToRay=function() return {Origin=setmetatable({Y=7},{__add=new}),Direction=direction} end
db.deskInput=true
local function swipe(x,y,kind)
    local o={Position={X=100,Y=100},UserInputType=kind or 1}
    down.fire(o,false)
    o.Position={X=100+x,Y=100+y}
    up.fire(o)
    frames(45)
end
for i=1,3 do
    hit=i
    swipe(0,0,2) assert(db.paperFolder==i and db.paperIndex==1)
    swipe(-100,0) assert(db.paperIndex==2)
    swipe(100,0) assert(db.paperIndex==1)
    swipe(100,0) assert(db.paperIndex==#db.docs[i])
    swipe(0,i==2 and -90 or 90) assert(not busy())
end
assert(#db.notes[4]==4 and db.version==7)
for _,c in ipairs(require("Catalog")(L,db.docs,db.rows)) do
    if not c.tutorial then
        for i=1,4 do
            local img=require("Photos")({},i,c)
            assert(img.Image=="rbxassetid://102393214634201")
        end
    end
end
cleanup()
print("All 7 paper pages, atlas crops, folder transitions and return to desk OK")
