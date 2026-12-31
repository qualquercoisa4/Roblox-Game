local function noop()end
local buttons={}
local function obj()return {Activated={Connect=function(self,f)self.fire=f end}}end
Instance={new=obj}
Enum={TextXAlignment={},ScaleType={},Font={}}
UDim2={new=noop,fromOffset=noop,fromScale=noop}
Vector2={new=noop}
Color3={fromHex=function(x)return x end}
local function button()
 local o=obj()
 buttons[#buttons+1]=o
 return o
end
for _,pt in ipairs({true,false}) do
 buttons={}
 local s=dofile("src/client/Lagoon.lua").new(1)
 s.divisions=1 s.points=20 s.group=true
 local names,shade,open,resize=dofile("src/client/Traits.lua").new({AbsoluteSize={X=420,Y=900}},s,pt,button,noop)
 resize() open()
 for i=3,6 do
   buttons[i].Activated.fire()
   for j=7,9 do buttons[j].Activated.fire() end
 end
 buttons[2].Activated.fire()
 assert(not s.pending and shade.Visible)
 buttons[4].Activated.fire()
 buttons[2].Activated.fire()
 assert(s.pending==7 and s.points==10 and not shade.Visible)
 print('menu ok',pt)
end
