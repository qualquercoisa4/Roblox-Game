local function pair(x,y) return {x=x,y=y} end
Vector2={new=pair} UDim2={fromScale=pair,fromOffset=pair} UDim={new=pair}
Color3={fromHex=function(v)return v end}
Instance={new=function() return {} end}
local objects={}
local function widget(button,x,y,w,h,text)
    assert(not button,"academy must not create interactive buttons")
    local v={Text=text,Position=pair(x,y),Size=pair(w,h),FindFirstChildOfClass=function()return {} end}
    objects[#objects+1]=v return v
end
local guide=dofile("src/client/Academy.lua")({}, {}, function(a,b)return a end, {}, widget)
local target={Visible=true,Position=pair(250,710),Size=pair(200,40),Text="Caderno",BackgroundColor3="gold"}
local oldPos,oldSize=target.Position,target.Size
guide(target,"Abra o caderno","ignored","talk",{150,690,200,40},400,800,false)
assert(target.Position==oldPos and target.Size==oldSize and target.Text=="Caderno" and target.BackgroundColor3=="gold")
assert(objects[2].Visible and objects[2].Position.x==250)
guide(nil,nil,nil,nil,nil,400,800,false)
assert(target.Visible and not objects[2].Visible)
print("Tutorial overlay is passive and preserves existing controls")
