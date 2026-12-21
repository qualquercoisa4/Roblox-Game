-- Only nearby cosmetic construction detail is instantiated on this client.
local RS=game:GetService("ReplicatedStorage")
local A=require(RS:WaitForChild("Atelier"))
local Art=require(RS:WaitForChild("ConstructionArt"))
local folder=workspace:WaitForChild("PlacedBuildings")
local active={}
local function clear(m)
 for _,p in ipairs(active[m] or {}) do if p.Parent then p:Destroy() end end
 active[m]=nil
 m:SetAttribute("AtelierDetailed",nil)
end
folder.ChildRemoved:Connect(clear)
while task.wait(.35) do
 local camera=workspace.CurrentCamera
 if not camera then continue end
 local candidates={}
 for _,m in ipairs(folder:GetChildren()) do
  if m:IsA("Model") and m.PrimaryPart and A.items[m:GetAttribute("AtelierSkin")] then
   local d=(camera.CFrame.Position-m:GetPivot().Position).Magnitude
   if d<(if active[m] then 115 else 92) then table.insert(candidates,{m=m,d=d}) elseif active[m] then clear(m) end
  end
 end
 table.sort(candidates,function(a,b) return a.d<b.d end)
 local made=0
 local cap=if game:GetService("UserInputService").TouchEnabled then 16 else 30
 for i,e in ipairs(candidates) do
  local m=e.m
  if i>cap then if active[m] then clear(m) end; continue end
  if active[m] or made>=3 then continue end
  local item=A.items[m:GetAttribute("AtelierSkin")]
  Art.decorate(m,item,true)
  local parts={}
  for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") and p:GetAttribute("AtelierInlay") then table.insert(parts,p) end end
  active[m]=parts; made+=1
 end
end
