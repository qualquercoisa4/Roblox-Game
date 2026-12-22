local fs=require("@lune/fs")
local luau=require("@lune/luau")
local roblox=require("@lune/roblox")
local atelier=require("../src/shared/Atelier")
local art=require("../src/lobby/AtelierArt")
local F,V=roblox.CFrame,roblox.Vector3
local world=roblox.Instance.new("Model")
local effects=luau.load(fs.readFile("src/shared/CosmeticEffects.luau"),{
 environment={
  game={GetService=function() return {} end},
  workspace=world,
  script={Parent={WaitForChild=function(_,name) return name end}},
  require=function(name) assert(name=="AtelierArt"); return art end,
  Vector3=V,CFrame=F,Color3=roblox.Color3,Enum=roblox.Enum,Instance=roblox.Instance,
 },
})()

local preview=roblox.Instance.new("WorldModel")
local live=effects.renderer(world,52)
local demo=effects.renderer(preview,52)
local origin=F.new(30,6,18)*F.Angles(.2,1,0)
local signatures,items={},{}
for _,item in pairs(atelier.items) do
 if item.category~=5 or item.legacy then continue end
 items[item.index]=item
 assert(live:emit(item,origin) and demo:emit(item,F.identity),item.name)
 local signature={}
 for _,dt in ipairs({.14,.13,.15}) do
  live:update(dt)
  demo:update(dt)
  local a,b=world:GetChildren(),preview:GetChildren()
  assert(#a==#b,item.name)
  local visible=0
  for i,p in ipairs(a) do
   local q=b[i]
   assert(p.Shape==q.Shape and p.Material==q.Material and p.Color==q.Color,item.name)
   assert(p.Transparency==q.Transparency,item.name)
   if p.Transparency<1 then
    visible+=1
    assert((p.CFrame.Position-(origin*q.CFrame).Position).Magnitude<.0001,item.name)
    assert((p.CFrame.LookVector-origin:VectorToWorldSpace(q.CFrame.LookVector)).Magnitude<.0001,item.name)
    assert(p.Size==q.Size and math.min(p.Size.X,p.Size.Y,p.Size.Z)>0,item.name)
    table.insert(signature,tostring(q.Shape)..tostring(q.CFrame)..tostring(q.Size))
   end
  end
  if dt==.14 then assert(visible>=5,item.name) end
 end
 local key=table.concat(signature,"|")
 assert(not signatures[key],item.name)
 signatures[key]=true
 assert(not live:update(2) and not demo:update(2),item.name)
 assert(#world:GetChildren()==0 and #preview:GetChildren()==0,item.name)
end
assert(#items==18)
live:destroy()
demo:destroy()

-- Movement takes up to 72% of the budget. A major event reclaims a complete
-- movement burst if needed, keeping its own whole design under pressure.
local parent=roblox.Instance.new("Model")
local crowded=effects.renderer(parent,25)
for _=1,3 do assert(crowded:emit(items[1],F.identity)) end
assert(not crowded:emit(items[1],F.identity))
assert(crowded:emit(items[18],F.identity))
assert(#parent:GetChildren()==21)
crowded:destroy()
assert(#parent:GetChildren()==0)
print("18 cosmetic designs: distinct geometry, preview/world parity, duration and burst budget OK")
