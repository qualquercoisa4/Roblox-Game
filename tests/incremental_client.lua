local function signal()
    local o={}
    function o:Connect(fn) self.fire=fn return {Disconnect=function()end} end
    return o
end
local E=dofile("src/shared/Economy.lua")
local function noop()end
local buttons={}
local function object(class)
    local o={AbsoluteSize={X=420,Y=900},Activated=signal(),InputBegan=signal(),Destroying=signal()}
    if class=="TextButton" then table.insert(buttons,o) end
    return o
end
Instance={new=object}
local function pair(x,y)return {X=x,Y=y} end
Vector2={new=pair}
UDim2={fromOffset=pair,fromScale=pair,new=pair}
UDim={new=pair}
Color3={fromHex=function(h)return h end,new=noop}
Enum={Font={},ApplyStrokeMode={},UserInputType={Touch=1},KeyCode={}}
math.clamp=function(x,a,b)return math.max(a,math.min(x,b))end
table.clone=function(s)local t={} for k,v in pairs(s) do t[k]=v end return t end
local rep={OnClientEvent=signal(),LocalPlayer={LocaleId="pt-br"},InputBegan=signal(),InputEnded=signal(),WindowFocusReleased=signal()}
function rep:WaitForChild(k) if k=="Economy" then return E end return self end
local action
function rep:FireServer(k) action=k end
game={GetService=function()return rep end}
script={Parent={Optics=dofile("src/client/Optics.lua")}}
require=function(m)return m end
local update=dofile("src/client/Incremental.lua").new(object())
update(.02)
assert(action=="sync")
local s=E.new()
local function send(n)rep.OnClientEvent.fire(table.clone(s),false,n or 0,0,0) end
send()
buttons[1].InputBegan.fire({UserInputType=1})
assert(action=="tap")
rep.WindowFocusReleased.fire()
for i=1,7 do
    s.total=E.threshold[i] s.bank=s.total
    send(1)
    update(.05)
end
buttons[3].Activated.fire()
assert(action=="buy")
s.total=E.limit send()
update(.05)
buttons[7].Activated.fire()
buttons[9].Activated.fire()
assert(action=="rebirth")
print("Client events OK")
