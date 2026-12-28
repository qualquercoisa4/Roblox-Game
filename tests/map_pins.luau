local fs=require("@lune/fs")
local M=require("@lune/luau").load(fs.readFile("src/world/MapIcons.luau"),{environment={
 game={ReplicatedStorage={Language={}}},require=function(m) return m end
}})()
local function pin(u,v,priority)
 return {kind="chest",u=u,v=v,priority=priority}
end
local a,b,c=pin(.43,.5,5),pin(.44,.5,2),pin(.8,.76,7)
for _,pins in ipairs({{a,b,c},{b,c,a},{c,b,a}}) do
 local visible,size=M.layout(pins,600,420,true,6000)
 assert(#visible==2 and visible[1]==b and b.cluster and not c.cluster)
 assert(a.u==.43 and b.u==.44 and b.v==.5 and c.u==.8 and size==15)
end
local near,size=M.layout({pin(.38,.5,5),pin(.46,.5,2),c},600,420,true,750)
assert(#near==3 and size==22 and not near[1].cluster)
local pins={}
for i=1,100 do pins[i]=pin((i%10)/10,math.floor((i-1)/10)/10,4) end
assert(#M.layout(pins,900,800,true,1300)==80 and #M.layout(pins,400,400,false,220)==16)
print("Stable map pin positions, clustering, zoom and limits passed")
return true
