local rb=require("@lune/roblox")
local luau=require("@lune/luau")
local fs=require("@lune/fs")
local rules=require("../src/shared/RuinRules")
local env={game={GetService=function() return {WaitForChild=function() return {items={},ordered={}} end} end},require=function(v) return v end}
for _,k in ipairs({"Vector3","CFrame","Instance","Enum","Color3"}) do env[k]=rb[k] end
local models=luau.load(fs.readFile("src/shared/BuildModels.luau"),{environment=env})()
local planes={}
local conflicts={}
local function check(name,c,size)
 local axes={"X","Y","Z"}
 for i,a in ipairs(axes) do
  local b,d=axes[i%3+1],axes[(i+1)%3+1]
  for _,sign in ipairs({-1,1}) do
   local key=a..sign..":"..math.round((c[a]+sign*size[a]/2)*1000)
   local group=planes[key] or {}
   planes[key]=group
   for _,p in ipairs(group) do
    if math.abs(p.c[b]-c[b])<(p.size[b]+size[b])/2-.001 and math.abs(p.c[d]-c[d])<(p.size[d]+size[d])/2-.001 then
     conflicts[name.." "..p.name.." "..a]=true
    end
   end
   table.insert(group,{c=c,size=size,name=name})
  end
 end
end
for _,piece in ipairs(rules.blueprint()) do
 if not piece.kind:match("^stone_") then continue end
 local frame=rb.CFrame.new(piece.x,piece.y,piece.z)*rb.CFrame.Angles(0,piece.angle,0)
 for _,p in ipairs(models.make(piece.kind,true,piece.angle):GetChildren()) do
  local s=p.Size
  if math.abs(math.sin(piece.angle))>.5 then s=rb.Vector3.new(s.Z,s.Y,s.X) end
  check(p.Name,(frame*p.CFrame).Position,s)
 end
end
for k in pairs(conflicts) do print(k) end
assert(not next(conflicts))
env.Random={new=function()
 return {NextInteger=function(_,a) return a end,NextNumber=function(_,a,b) return if a then (a+b)/2 else .5 end}
end}
local desert=luau.load(fs.readFile("src/world/SandstoneArt.luau"),{environment=env})()
for _,build in ipairs({desert.build,desert.cache}) do
 planes={}
 local m=build(nil,{x=0,y=0,z=0,cx=1,cz=2})
 for _,p in ipairs(m:GetChildren()) do
  if math.abs(p.CFrame.RightVector.X)>.99999 and p.Name~="FallenFragment" then
   check(p.Name,p.CFrame.Position,p.Size)
  end
 end
end
for k in pairs(conflicts) do print(k) end
assert(not next(conflicts))
print("No coincident outward faces in tested ruin masonry")
