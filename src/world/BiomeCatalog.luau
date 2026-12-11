-- Append immutable biome releases here. Each definition needs a unique id, revision,
-- side (square chunks), and profile(record,patch) returning height/surface/populate functions.
-- No new biome was requested for this release: registry deliberately empty.
local Catalog={}
Catalog.Definitions={}
function Catalog.find(id,revision)
	for _,d in ipairs(Catalog.Definitions) do if d.id==id and d.revision==revision then return d end end
end
return Catalog
