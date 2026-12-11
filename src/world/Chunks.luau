-- Generator dispatch. Never change a released generation algorithm in place.
local Versions=require(script.Parent:WaitForChild("GeneratorVersions"))
local Chunk={Size=64,Resolution=4}
local modules={[1]="GeneratorV1"}
local active
function Chunk.init(seed,size,version)
	assert(Versions.supports(version) and modules[version],"Unsupported generator version")
	assert(not active,"Generator already selected")
	active=require(script.Parent:WaitForChild(modules[version]))
	assert(active.Size==Chunk.Size,"Unsupported chunk scale")
	active.init(seed,size)
end
for _,name in ipairs({"height","valid","has","generate","entries","remove"}) do
	Chunk[name]=function(...) assert(active,"Generator not initialized"); return active[name](...) end
end
return Chunk
