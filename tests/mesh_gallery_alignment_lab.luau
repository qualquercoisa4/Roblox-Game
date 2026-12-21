local R=require("@lune/roblox")
local A=require("../src/lab/MeshLabAlignment")
local V,CF=R.Vector3,R.CFrame
local d={
 BWBody={upload={0,0,0},size={2,3,4}},
 BWHead={upload={70,0,0},size={3,5,7}},
 BWEar1={upload={0,70,0},size={1,2,3}},
 BWEar2={upload={0,0,70},size={1,2,3}},
 BWLeaf1={upload={130,100,100},size={20,6,12}},
}
local parts={}
local frame=CF.new(134,-62,39)*CF.Angles(0,math.pi,0)
local scale=2.8
-- Simulate an importer applying a global 180° turn, translation, unit conversion
-- and storing the complete source rotation in each imported MeshPart CFrame.
for name,info in pairs(d) do
 local at=frame:PointToWorldSpace(V.new(table.unpack(info.upload))*scale)
 parts[name]={Position=at,Size=V.new(table.unpack(info.size))*scale,CFrame=CF.new(at)*frame.Rotation}
end
local result,why=A.solve(parts,d,V,CF)
assert(result,why)
for name,info in pairs(result) do
 assert((info.size-V.new(table.unpack(d[name].size))).Magnitude<.001)
 assert((info.rotation.LookVector-CF.identity.LookVector).Magnitude<.001)
end
-- Also accept geometry whose rotation was baked into its local vertices.
-- Dimensions along X/Z are swapped for a 90° yaw.
frame=CF.new(134,-62,39)*CF.Angles(0,math.pi/2,0)
for name,info in pairs(d) do
 local at=frame:PointToWorldSpace(V.new(table.unpack(info.upload))*scale)
 parts[name]={Position=at,Size=V.new(info.size[3],info.size[2],info.size[1])*scale,CFrame=CF.new(at)}
end
result,why=A.solve(parts,d,V,CF)
assert(result,why)
for _,info in pairs(result) do assert((info.rotation.LookVector-frame.Rotation:Inverse().LookVector).Magnitude<.001) end
parts.BWLeaf1.Position+=V.new(30,0,0)
assert(not A.solve(parts,d,V,CF))
print("Mesh alignment: translated, rotated, scaled and baked-axis imports recovered; malformed placements rejected")
