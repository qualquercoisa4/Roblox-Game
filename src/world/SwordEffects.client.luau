local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Debris=game:GetService("Debris")
local active={}
local seen={}
local function slash(c,start)
 local hr=c:FindFirstChild("HumanoidRootPart"); if not hr then return end
 local parts={}
 local folder=Instance.new("Folder"); folder.Name="LocalSwordArc"; folder.Parent=workspace
 for i=1,14 do
  local p=Instance.new("Part"); p.Anchored=true; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.CastShadow=false; p.Material=Enum.Material.Neon; p.Color=Color3.fromRGB(230,245,209); p.Parent=folder; parts[i]=p
 end
 active[folder]={root=hr,start=start+.085,parts=parts}
 Debris:AddItem(folder,.5)
end
Run.RenderStepped:Connect(function()
 local now=workspace:GetServerTimeNow()
 for _,p in ipairs(Players:GetPlayers()) do
  local c=p.Character; local at=c and c:GetAttribute("WildsSwingAt")
  if c and type(at)=="number" and c:GetAttribute("WildsSwingKind")=="sword" and seen[c]~=at and now-at<.35 then seen[c]=at; slash(c,at) end
 end
 for folder,e in pairs(active) do
  local t=(now-e.start)/.22
  if t>=1 or not e.root.Parent or not folder.Parent then active[folder]=nil; folder:Destroy(); continue end
  local q=math.clamp(t,0,1)
  local cf=e.root.CFrame*CFrame.new(0,.2,-.5)*CFrame.Angles(0,0,math.rad(-12))
  for i,p in ipairs(e.parts) do
   local angle=-1.2+2.4*(i-.5)/#e.parts
   local radius=4.7+q*1.8
   local v=Vector3.new(math.sin(angle)*radius,0,-math.cos(angle)*radius)
   local width=.16+.38*math.sin(math.pi*i/#e.parts)
   p.Size=Vector3.new(radius*2.4/#e.parts+.05,width,.20)
   p.CFrame=cf*CFrame.new(v)*CFrame.Angles(0,-angle,0)
   p.Transparency=if t<0 then 1 else .18+q*.82
  end
 end
 for c in pairs(seen) do if not c.Parent then seen[c]=nil end end
end)
