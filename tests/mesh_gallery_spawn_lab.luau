-- Regression: the optional full mesh comparison must not gate character spawn.
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local server=fs.readFile("src/lab/Lab.server.luau")
local gallery=fs.readFile("src/lab/MeshGalleryServer.luau")
local client=fs.readFile("src/lab/MeshGalleryClient.luau")
local function pos(s,key) local n=string.find(s,key,1,true); assert(n,key); return n end
assert(not gallery:find("V.zero",1,true))
assert(not server:find("V.zero",1,true))
pos(gallery,"Forest.galleryTree(math.min(i,4),i==5)")
local build=pos(server,"require(script.Parent.MeshGalleryServer).build")
assert(pos(server,'workspace:SetAttribute("WorldReady",true)')<build)
assert(pos(server,"Players.PlayerAdded:Connect(add)")<build)
assert(pos(server,"p:LoadCharacter()")<build)
assert(pos(server,"task.defer(function()\n local ok,err=pcall(function() require(script.Parent.MeshGalleryServer).build")<build)
pos(server,'if not workspace:GetAttribute("LabMeshReady") then')
assert(not client:find('Instance.new("ScreenGui")',1,true))
pos(client,"localFolder:ClearAllChildren()")
pos(client,"if not active or not old or not new then return end")
for _,name in ipairs({"MeshBank","MeshBankManifest","MeshBankAssets","BakedCreatureRig","CreatureModels"}) do
 luau.compile(fs.readFile("src/shared/"..name..".luau"))
end
local serde=require("@lune/serde")
local bank=fs.readFile("src/shared/MeshBankManifest.luau")
local json=bank:match("%[==%[(.*)%]==%]")
local manifest=serde.decode("json",json)
local total=0
for _,spec in pairs(manifest) do for _,_ in pairs(spec.variants) do total+=1 end end
assert(total==27,"All current mesh variants must be represented")
for _,family in ipairs({"boar","hare","penguin","tree","minor","boss"}) do pos(client,'"'..family..'"') end
print("LAB gallery: deferred from spawn, all six banks / 27 variants, local-only pair, no on-screen panel")
