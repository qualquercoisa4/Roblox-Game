-- Only nearby paintings render pixel UI locally; no replicated hundreds of GUI objects.
local RS=game:GetService("ReplicatedStorage")
local Collection=game:GetService("CollectionService")
local Players=game:GetService("Players")
local A=require(RS:WaitForChild("PaintingArt"))
local active={}
while true do
 local root=Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
 local folder=workspace:FindFirstChild("PlacedBuildings")
 local near={}
 if root and folder then
  for _,p in ipairs(Collection:GetTagged("WildsPaintingCanvas")) do
   if p:IsA("BasePart") and p:IsDescendantOf(folder) then
    local d=(root.Position-p.Position).Magnitude
    if d<85 then table.insert(near,{p=p,d=d}) end
   end
  end
  table.sort(near,function(a,b) return a.d<b.d end)
 end
 local wanted={}
 for i=1,math.min(#near,8) do
  local p=near[i].p; wanted[p]=true
  if not active[p] then active[p]=A.draw(p,p:GetAttribute("PaintingKind")) end
 end
 for p,gui in pairs(active) do if not wanted[p] then gui:Destroy(); active[p]=nil end end
 task.wait(.5)
end
