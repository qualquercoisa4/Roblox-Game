-- Local interior atmosphere only; no effect on other players outside.
local Players=game:GetService("Players")
local Lighting=game:GetService("Lighting")
local effect=Instance.new("ColorCorrectionEffect"); effect.Name="SnowRuinInterior"; effect.Enabled=true; effect.Parent=Lighting
local strength=0
while true do
 local player=Players.LocalPlayer
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 local folder=workspace:FindFirstChild("PlacedBuildings")
 local inside=false
 if root and folder and player:GetAttribute("WildsLayer")=="surface" then
  local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Include; q.FilterDescendantsInstances={folder}
  local floor=workspace:Raycast(root.Position,Vector3.new(0,-10,0),q)
  local roof=workspace:Raycast(root.Position,Vector3.new(0,20,0),q)
  local a=floor and floor.Instance:FindFirstAncestorOfClass("Model"); local b=roof and roof.Instance:FindFirstAncestorOfClass("Model")
  inside=a~=nil and b~=nil and a:GetAttribute("WildsRuin")~=nil and a:GetAttribute("WildsRuin")==b:GetAttribute("WildsRuin") and b:GetAttribute("BuildKind")=="stone_roof"
 end
 strength+=( (if inside then 1 else 0)-strength)*.25
 effect.Brightness=-.16*strength; effect.Contrast=.13*strength; effect.Saturation=-.13*strength
 task.wait(.1)
end
