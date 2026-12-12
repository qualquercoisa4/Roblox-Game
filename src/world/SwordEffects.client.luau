local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Debris=game:GetService("Debris")
local active={}
local seen={}
local tinted={}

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
 local camera=workspace.CurrentCamera
 for _,p in ipairs(Players:GetPlayers()) do
  local ch=p.Character; local held=ch and ch:FindFirstChild("WildsHeld"); local at=ch and ch:GetAttribute("WildsCookingAt")
  if held and type(at)=="number" and ch:GetAttribute("WildsCooking") and camera and (held:GetPivot().Position-camera.CFrame.Position).Magnitude<100 then
   local part=held:FindFirstChild("Meat")
   if part and part:IsA("BasePart") then
    tinted[part]=tinted[part] or part.Color
    local elapsed=math.max(0,now-at)
    local raw=Color3.fromRGB(184,82,77); local roasted=Color3.fromRGB(121,66,35); local burnt=Color3.fromRGB(45,31,23)
    part.Color=if elapsed<5 then raw:Lerp(roasted,math.clamp(elapsed/5,0,1)) else roasted:Lerp(burnt,math.clamp((elapsed-5)/3,0,1))
    part:SetAttribute("LocalCookingTint",true)
   end
  end
 end
 for part,col in pairs(tinted) do
  local held=part.Parent; local ch=held and held.Parent
  if not part:IsDescendantOf(workspace) or not ch or not ch:GetAttribute("WildsCooking") then if part.Parent then part.Color=col end; tinted[part]=nil end
 end
end)
