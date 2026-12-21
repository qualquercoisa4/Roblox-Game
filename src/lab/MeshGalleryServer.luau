-- LAB only: no combat, no gameplay or persistent data. MeshBank is loaded
-- after characters are allowed to spawn, from the exact production assets.
local RS=game:GetService("ReplicatedStorage")
local V=Vector3.new
local M={}
local function block(parent,name,size,pos,color,material)
 local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Position=pos; p.Color=color; p.Material=material
 p.Anchored=true; p.CanTouch=false; p.CanQuery=false; p.Parent=parent; return p
end
function M.build(parent,Forest,groundAt)
 local gallery=Instance.new("Folder"); gallery.Name="MeshComparisonGallery"; gallery.Parent=parent
 local templates=Instance.new("Folder"); templates.Name="MeshLabTemplates"; templates.Parent=RS
 for i=1,5 do
  local tree=Forest.galleryTree(math.min(i,4),i==5); tree.Name="Tree"..i
  for _,p in ipairs(tree:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false; p.CanTouch=false; p.CanQuery=false end end
  tree.Parent=templates
 end
 for i,x in ipairs({-104,-58}) do
  local z=47; local ground=groundAt(x,z)
  local platform=block(gallery,if i==1 then "Original" else "Optimized",V(37,.9,46),V(x,ground+.45,z),Color3.fromRGB(105,113,109),Enum.Material.Slate)
  block(gallery,"Edge",V(37,.12,.45),V(x,ground+.96,z-23),if i==1 then Color3.fromRGB(148,121,93) else Color3.fromRGB(67,139,116),Enum.Material.SmoothPlastic).CanCollide=false
  local marker=block(gallery,if i==1 then "OldPose" else "NewPose",V(.1,.1,.1),V(x,ground+.94,z),Color3.new(),Enum.Material.SmoothPlastic)
  marker.Transparency=1; marker.CanCollide=false
 end
 -- The selector is behind the player upon entering the viewing aisle.
 -- No world label or full-screen overlay sits in front of either specimen.
 for i,name in ipairs({"Previous","Next","Variant","Motion"}) do
  local x=-96+(i-1)*10; local z=5
  local p=block(gallery,name,V(8,1.25,5),V(x,groundAt(x,z)+.63,z),Color3.fromRGB(57,75,68),Enum.Material.WoodPlanks)
  p.CanCollide=false
 end
 local x,z=-81,-1
 local board=block(gallery,"SelectorBoard",V(22,3,.5),V(x,groundAt(x,z)+2.2,z),Color3.fromRGB(43,54,48),Enum.Material.WoodPlanks)
 board.CanCollide=false
 require(RS:WaitForChild("MeshBank"))
end
return M
