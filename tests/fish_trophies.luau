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
modules.FishingRules=require("../src/shared/FishingRules")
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
local items=require("../src/shared/Items")
local recipes=require("../src/shared/Recipes")
local inventory=require("../src/shared/Inventory")
local count=0
for _,recipe in ipairs(recipes) do
 local id=recipe.output
 local fish=items.Definitions[id].mountedFish
 if not fish then continue end
 count+=1
 assert(recipe.station=="bench" and items.rank(id)==items.rank(fish))
 local bag=inventory.new(items)
 inventory.add(items,bag,"wood",4)
 inventory.add(items,bag,"iron_bar",1)
 inventory.add(items,bag,fish.."_cooked",1)
 assert(not inventory.craft(items,bag,recipe))
 inventory.add(items,bag,fish,1)
 assert(inventory.craft(items,bag,recipe) and inventory.amount(bag,id)==1)
 assert(inventory.amount(bag,fish)==0 and inventory.amount(bag,fish.."_cooked")==1)
 local model=modules.BuildModels.make(id)
 assert(model.PrimaryPart and model:FindFirstChild("Rivet"))
 for _,kind in ipairs({"stone_wall","wood_wall","wood_foundation"}) do
  table.clear(parts)
  local hit={Instance=piece(kind,0),Position=V(0,6,.36),Normal=V(0,0,1)}
  local mount=rules.candidate(player,id,hit,0,false,"surface")
  if kind=="wood_foundation" then assert(not mount)
  else assert(mount and mount.mount=="wall" and mount.support==hit.Instance.Parent) end
 end
end
assert(count==28)
print("28 trophies crafted and mounted on wood and stone")
