local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local p=Players.LocalPlayer
local folder=workspace:WaitForChild("WildsCamps")
local curtains={}
local function added(v)
 if v:IsA("BasePart") and v:GetAttribute("CampCurtain") then curtains[v]=0 end
end
for _,v in ipairs(folder:GetDescendants()) do added(v) end
folder.DescendantAdded:Connect(added)
folder.DescendantRemoving:Connect(function(v) curtains[v]=nil end)
Run.RenderStepped:Connect(function(dt)
 local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 for curtain,alpha in pairs(curtains) do
  local model=curtain.Parent
  local at=model and model:GetAttribute("CampCenter")
  local inside=false
  if root and typeof(at)=="Vector3" and p:GetAttribute("WildsLayer")=="surface" then
   local d=root.Position-at; inside=math.abs(d.X)<6.25 and math.abs(d.Z)<6.65 and d.Y>-.5 and d.Y<8.7
  end
  local value=alpha+((if inside then 1 else 0)-alpha)*(1-math.exp(-dt*9))
  if math.abs(value-(if inside then 1 else 0))<.01 then value=if inside then 1 else 0 end
  curtain.LocalTransparencyModifier=value; curtains[curtain]=value
 end
end)
