-- The visual module references Color3 at load, so this test checks the design
-- catalog from source without creating any GUI instances.
local fs=require("@lune/fs")
local source=fs.readFile("src/shared/AchievementArt.luau")
local rules=require("../src/shared/AchievementRules")
local ids,signatures={},{}
for subject,material,action,keys in source:gmatch('register%("([^"]+)","([^"]+)",([^,]+),"([^"]+)"%)') do
 for id in keys:gmatch("%S+") do
  assert(not ids[id],"duplicate ID "..id)
  local signature=subject..":"..material..":"..action
  assert(not signatures[signature],"nonunique artwork "..id.." and "..tostring(signatures[signature]))
  ids[id]=true; signatures[signature]=id
 end
end
for _,node in ipairs(rules.nodes) do assert(ids[node.id],"missing artwork "..node.id); ids[node.id]=nil end
assert(next(ids)==nil,"unknown achievement ID")
print("Achievement art coverage: "..#rules.nodes.." unique semantic designs")
