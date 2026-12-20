-- Official skeletal geometry from Roblox's SkullSword catalog source (105351572).
-- The legacy NPC is a plain R6 shell until these mesh/texture pairs are applied.
-- No imported script or default avatar face is used.
local skeletonParts={
 {"Head",36869983,36869975,Vector3.new(2,1,1)},
 {"Torso",36780113,36780292,Vector3.new(2,2,1)},
 {"Right Arm",36780156,36780292,Vector3.new(1,2,1)},
 {"Left Arm",36780032,36780292,Vector3.new(1,2,1)},
 {"Right Leg",36780195,36780292,Vector3.new(1,2,1)},
 {"Left Leg",36780079,36780292,Vector3.new(1,2,1)},
}
return function()
 local template=Instance.new("Model"); template.Name="skeleton"
 for _,entry in ipairs(skeletonParts) do
  local visual=Instance.new("Part"); visual.Name=entry[1]; visual.Size=entry[4]
  visual.Color=Color3.new(1,1,1); visual.Material=Enum.Material.SmoothPlastic
  visual.CFrame=CFrame.identity; visual.PivotOffset=CFrame.identity
  visual.Anchored=true; visual.CanCollide=false; visual.CanTouch=false; visual.CanQuery=false
  visual.Massless=true; visual.CastShadow=false
  local mesh=Instance.new("SpecialMesh"); mesh.MeshType=Enum.MeshType.FileMesh
  mesh.MeshId="rbxassetid://"..entry[2]; mesh.TextureId="rbxassetid://"..entry[3]
  mesh.Parent=visual; visual.Parent=template
 end
 template:SetAttribute("OfficialMeshes",true)
 return template
end
