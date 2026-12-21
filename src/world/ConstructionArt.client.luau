-- Only nearby cosmetic construction detail is instantiated on this client.
local RS=game:GetService("ReplicatedStorage")
local A=require(RS:WaitForChild("Atelier"))
local Art=require(RS:WaitForChild("ConstructionArt"))
local folder=workspace:WaitForChild("PlacedBuildings")
local Bank=require(RS:WaitForChild("MeshBank"))
local Shapes=require(RS:WaitForChild("BuildModels"))
local pending={}
local active={}
local function attach(p,parent,leaf)
 p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=true
 if leaf then
  local weld=Instance.new("WeldConstraint")
  weld.Part0=leaf.PrimaryPart; weld.Part1=p; weld.Parent=p
  p.Massless=true; p.Anchored=false
 end
 p.Parent=parent
end
local function render(m)
 local kind=m:GetAttribute("BuildKind")
 local key="build_"..kind
 local entries=Bank.parts("construction",key)
 local leaf=m:FindFirstChild("DoorLeaf")
 local visuals=Instance.new("Folder")
 visuals.Name="ConstructionVisuals"
 if entries then
  for group in pairs(entries) do
   local moving=group:match("^DoorLeaf_") and leaf
   local p=Bank.clone("construction",key,group,(moving or m):GetPivot(),nil,true)
   if not p then entries=nil; break end
   attach(p,visuals,moving)
  end
 end
 if not entries then
  visuals:Destroy()
  visuals=Instance.new("Folder")
  visuals.Name="OriginalVisuals"
  local original=Shapes.make(kind,false)
  original:PivotTo(m:GetPivot())
  local hinge=original:FindFirstChild("DoorLeaf")
  if hinge then hinge:PivotTo(leaf:GetPivot()) end
  for _,p in ipairs(original:GetDescendants()) do
   if p:IsA("BasePart") and p.Name~="Canvas" and not p:GetAttribute("AtelierInlay") then
    attach(p,visuals,p.Parent==hinge and leaf)
   end
  end
  original:Destroy()
  pending[m]=visuals
 end
 visuals.Parent=m
end
local function added(m)
 if m:GetAttribute("ConstructionBank") then render(m) end
end
folder.ChildAdded:Connect(added)
folder.ChildRemoved:Connect(function(m)
 pending[m]=nil
 local visuals=m:FindFirstChild("ConstructionVisuals") or m:FindFirstChild("OriginalVisuals")
 if visuals then visuals:Destroy() end
end)
for _,m in ipairs(folder:GetChildren()) do added(m) end
local function clear(m)
 for _,p in ipairs(active[m] or {}) do if p.Parent then p:Destroy() end end
 active[m]=nil
 m:SetAttribute("AtelierDetailed",nil)
end
folder.ChildRemoved:Connect(clear)
while task.wait(.35) do
 local camera=workspace.CurrentCamera
 if not camera then continue end
 local upgrades=0
 for m,original in pairs(pending) do
  if not Bank.available("construction","build_"..m:GetAttribute("BuildKind")) then break end
  pending[m]=nil
  render(m)
  original:Destroy()
  upgrades+=1
  if upgrades>=4 then break end
 end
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
