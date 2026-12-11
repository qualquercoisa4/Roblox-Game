-- Game scale: 4 studs per metre (design convention, not SI conversion).
local Scale={}
Scale.StudsPerMeter=4
Scale.ChunkMeters=16
Scale.ChunkStuds=Scale.StudsPerMeter*Scale.ChunkMeters
Scale.WidthChunks={Small=512,Medium=1024,Large=2048}
Scale.WidthStuds={}
for key,count in pairs(Scale.WidthChunks) do Scale.WidthStuds[key]=count*Scale.ChunkStuds end
return Scale
