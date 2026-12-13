local Run=game:GetService("RunService")
local folder=workspace:WaitForChild("WildsBees")
local bees={}
local function add(m)
 if not m:IsA("Model") or bees[m] then return end
 local body=m:FindFirstChild("BeeBody"); local l=m:FindFirstChild("Wing-1"); local r=m:FindFirstChild("Wing1")
 if body and l and r then bees[m]={body=body,l=l,r=r,scale=m:GetAttribute("BeeScale") or 1} end
end
for _,m in ipairs(folder:GetChildren()) do add(m) end
folder.ChildAdded:Connect(function(m) task.defer(add,m) end)
folder.DescendantAdded:Connect(function(p) if p.Parent and p.Parent:IsA("Model") then add(p.Parent) end end)
folder.ChildRemoved:Connect(function(m) bees[m]=nil end)
Run.RenderStepped:Connect(function()
 local camera=workspace.CurrentCamera; if not camera then return end
 local now=workspace:GetServerTimeNow()
 for m,e in pairs(bees) do
  if not e.body.Parent or not e.l.Parent or not e.r.Parent then bees[m]=nil
  elseif (camera.CFrame.Position-e.body.Position).Magnitude<145 then
   local s=e.scale; local wave=math.sin(now*45)*.75
   e.l.CFrame=e.body.CFrame*CFrame.new(-.40*s,.40*s,.05*s)*CFrame.Angles(0,0,-wave)*CFrame.new(-.35*s,0,0)
   e.r.CFrame=e.body.CFrame*CFrame.new(.40*s,.40*s,.05*s)*CFrame.Angles(0,0,wave)*CFrame.new(.35*s,0,0)
  end
 end
end)
