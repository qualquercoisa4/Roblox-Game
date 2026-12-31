math.clamp=function(x,a,b)return math.max(a,math.min(b,x)) end
local obj={X=1,Y=1,Z=1,Stop=function()end,Play=function()end,Destroy=function()end}
obj.Position=obj obj.Unit=obj
setmetatable(obj,{__mul=function()return obj end,__add=function()return obj end,__sub=function()return obj end})
local function new()return obj end
obj.Lerp=new
Vector3={new=new} CFrame={new=new,lookAt=new,Angles=new}
Vector2=Vector3 UDim2={fromScale=new,fromOffset=new} UDim=Vector3 Color3={fromHex=new}
Enum={Font={}}
local btn,labels={},{}
Instance={new=function(t)
 local b=setmetatable({Activated={Connect=function(self,f)self.f=f end}},{__index=obj})
 if t=="TextButton" then table.insert(btn,b) elseif t=="TextLabel" then table.insert(labels,b) end
 return b
end}
script={Parent=setmetatable({},{__index=function(_,k)return k end})}
require=function(k)
 if k=="Set" then return {part=new} elseif k=="Wing" then return function()return new end
 elseif k=="Print" then return new end
 return dofile("src/client/"..k..".lua")
end
local a={pose=new,model={Head={Position=obj}}}
local update=require("Interview")({}, {}, {a,a,a}, function(x,y)return x end)
local camera={ViewportSize={X=390,Y=844},WorldToViewportPoint=new}
local function frames(n)for i=1,n do update(1/30,camera,i/30,new,false) end end
local function click(i)assert(btn[i].Visible,i) btn[i].Activated.f() frames(2) end
frames(1) click(1) frames(185)
for i=1,3 do
 click(i+3) frames(14) click(2) click(i+3) frames(14) click(3) frames(320)
 for j=7,10 do click(j) frames(140) assert(labels[1].Text~="") end
 click(2)
end
click(2) assert(btn[1].Visible)
print("3 interviews, 12 answers, cancel and return OK")
