local rb=require("@lune/roblox")
local fs=require("@lune/fs")
local compiler=require("@lune/luau")
local V=rb.Vector3.new
local modules={ConstructionCatalog={items={},ordered={}},FenceRules={is=function() return false end}}
function modules:WaitForChild(k) return self[k] end
local parts={}
local world={FindFirstChild=function() return {} end,GetPartBoundsInRadius=function() return parts end,GetPartBoundsInBox=function() return {} end}
local env={game={GetService=function() return modules end},workspace=world,OverlapParams={new=function() return {} end},require=function(v) return v end}
for _,k in ipairs({"Vector3","CFrame","Instance","Enum","Color3"}) do env[k]=rb[k] end
local function load(name)
 return compiler.load(fs.readFile("src/shared/"..name..".luau"),{environment=env})()
end
modules.BuildModels=load("BuildModels")
local rules=load("BuildRules")
local function piece(kind,y)
 local m=rb.Instance.new("Model")
 m:SetAttribute("BuildKind",kind)
 m:SetAttribute("BuildOrigin",V(0,y,0))
 local part=rb.Instance.new("Part")
 part.Parent=m
 table.insert(parts,part)
 return part
end
local player={FindFirstChild=function() return {Position=V(4,6,0)} end}
local hit={Instance=piece("wood_foundation",-2.8),Position=V(0,0,0),Normal=V(0,1,0)}
for _,kind in ipairs({"wood_pillar","stone_pillar"}) do
 local function place(h) return rules.candidate(player,kind,hit,0,false,"surface",h) end
 assert(not place(0) and not place(22.41) and not place(0/0))
 for _,h in ipairs({1,4,11.2,22.4}) do
  assert(place(h).height==h)
  local m=modules.BuildModels.make(kind,true,nil,h)
  local lo,hi=math.huge,-math.huge
  for _,p in ipairs(m:GetChildren()) do
   lo=math.min(lo,p.CFrame.Y-p.Size.Y/2)
   hi=math.max(hi,p.CFrame.Y+p.Size.Y/2)
  end
  assert(math.abs(lo)<.001 and math.abs(hi-h)<.001)
 end
 for _,ceiling in ipairs({"stone_roof","wood_foundation"}) do
  piece(ceiling,7)
  local c=place(22.4)
  assert(math.abs(c.p.Y+c.height-7)<.001)
  table.remove(parts)
 end
 piece("stone_wall",0)
 assert(not place(11))
 table.remove(parts)
end
print("Adjustable pillars passed")
