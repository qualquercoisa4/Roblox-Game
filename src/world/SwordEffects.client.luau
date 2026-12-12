local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Debris=game:GetService("Debris")
local RS=game:GetService("ReplicatedStorage")
local G=require(RS:WaitForChild("FacetedGeometry"))
local event=RS:WaitForChild("SurvivalEvent")
local localPlayer=Players.LocalPlayer
local active,seen,tinted,impacts={},{},{},{}
local function slash(c,start,localAim)
 local hr=c:FindFirstChild("HumanoidRootPart"); if not hr then return end
 local folder=Instance.new("Folder"); folder.Name="LocalSwordArc"; folder.Parent=workspace
 local triangles={}
 local function point(t,inside)
  local angle=-1.22+2.44*t
  local radius=1-(if inside then math.sin(math.pi*t)*.19 else 0)
  return Vector3.new(math.sin(angle)*radius,math.cos(angle)*radius*.68-.5,0)
 end
 local function tri(a,b,c,inner)
  local t=G.triangle(folder,a,b,c,if inner then Color3.fromRGB(172,200,149) else Color3.fromRGB(232,250,213))
  if t then t.inner=inner; for i=4,5 do t[i].Material=Enum.Material.Neon; t[i].Transparency=1 end; table.insert(triangles,t) end
 end
 for i=0,19 do
  local a,b=i/20,(i+1)/20
  tri(point(a,false),point(a,true),point(b,false),false)
  tri(point(b,false),point(a,true),point(b,true),true)
 end
 local flat=typeof(localAim)=="Vector3" and Vector3.new(localAim.X,0,localAim.Z) or hr.CFrame.LookVector
 if flat.Magnitude<.01 then flat=hr.CFrame.LookVector end
 active[folder]={root=hr,start=start+.15,triangles=triangles,dir=flat.Unit,localSwing=c==localPlayer.Character}
 Debris:AddItem(folder,.8)
end
local function hitFeedback(at,amount,attackerId)
 if typeof(at)~="Vector3" or type(amount)~="number" then return end
 local camera=workspace.CurrentCamera; if not camera or (camera.CFrame.Position-at).Magnitude>100 then return end
 local node=Instance.new("Part"); node.Name="LocalHit"; node.Size=Vector3.new(.1,.1,.1); node.Anchored=true; node.CanCollide=false; node.CanQuery=false; node.CanTouch=false; node.Transparency=1; node.Position=at; node.Parent=workspace
 local bill=Instance.new("BillboardGui"); bill.Size=UDim2.fromOffset(100,36); bill.AlwaysOnTop=true; bill.Adornee=node; bill.MaxDistance=80; bill.Parent=node
 local text=Instance.new("TextLabel"); text.Size=UDim2.fromScale(1,1); text.BackgroundTransparency=1; text.TextColor3=Color3.fromRGB(255,236,193); text.TextStrokeTransparency=.05; text.Font=Enum.Font.GothamBold; text.TextSize=24; text.Text="−"..string.format("%g",math.floor(amount*10+.5)/10); text.Parent=bill
 if attackerId~=localPlayer.UserId then bill.Enabled=false end
 local chips={}
 for i=1,7 do
  local p=Instance.new("Part"); p.Size=Vector3.new(.14,.14,.14); p.Anchored=true; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.CastShadow=false; p.Material=Enum.Material.Neon; p.Color=Color3.fromRGB(255,217,181); p.Parent=node
  chips[i]=p
 end
 if attackerId==localPlayer.UserId then
  local sound=Instance.new("Sound"); sound.SoundId="rbxassetid://12222216"; sound.Volume=.38; sound.PlaybackSpeed=1.12; sound.RollOffMaxDistance=60; sound.Parent=node; sound:Play()
 end
 impacts[node]={at=at,start=os.clock(),bill=bill,label=text,chips=chips}
 Debris:AddItem(node,.85)
end
event.OnClientEvent:Connect(function(kind,a,b,c)
 if kind=="combatHit" then hitFeedback(a,b,c) end
end)
Run.RenderStepped:Connect(function()
 local now=workspace:GetServerTimeNow()
 local camera=workspace.CurrentCamera
 for _,p in ipairs(Players:GetPlayers()) do
  local c=p.Character
  if c then
   local predicted=if p==localPlayer then c:GetAttribute("LocalSwordStart") else nil
   local at=c:GetAttribute("WildsSwingAt")
   local localRecent=type(predicted)=="number" and now-predicted<.58
   if localRecent then at=predicted end
   if type(at)=="number" and (localRecent or c:GetAttribute("WildsSwingKind")=="sword") and now-at<.35 and seen[c]~=at then
    if not (p==localPlayer and not localRecent and type(predicted)=="number" and math.abs(predicted-at)<.45) then slash(c,at,if localRecent then c:GetAttribute("LocalSwordAim") else nil) end
    seen[c]=at
   end
  end
 end
 for folder,e in pairs(active) do
  local t=(now-e.start)/.22
  if t>=1 or not e.root.Parent or not folder.Parent then active[folder]=nil; folder:Destroy(); continue end
  local q=math.clamp(t,0,1)
  local first=e.localSwing and camera and (camera.CFrame.Position-e.root.Position).Magnitude<5.5
  local basis
  if first then basis=camera.CFrame*CFrame.new(.45-.8*q,-.08,-4.16)*CFrame.Angles(0,0,-.22+.42*q)
  else
   local at=e.root.Position+Vector3.new(0,.5,0)
   basis=CFrame.lookAt(at,at+e.dir)*CFrame.Angles(-math.pi/2,0,0)*CFrame.new(0,4.9,0)
  end
  local scale=if first then 2.76*(.9+.26*q) else 8.8+2.5*q
  for _,tri in ipairs(e.triangles) do
   G.placeTriangle(basis:PointToWorldSpace(tri[1]*scale),basis:PointToWorldSpace(tri[2]*scale),basis:PointToWorldSpace(tri[3]*scale),tri[4],tri[5])
   local alpha=if t<0 then 1 else math.clamp((if tri.inner then .47 else .12)+q*.85,0,1)
   tri[4].Transparency=alpha; tri[5].Transparency=alpha
  end
 end
 for node,e in pairs(impacts) do
  local t=os.clock()-e.start
  if t>.75 or not node.Parent then impacts[node]=nil; node:Destroy(); continue end
  e.bill.StudsOffsetWorldSpace=Vector3.new(0,1.1+t*2.8,0); e.label.TextTransparency=math.clamp((t-.38)/.37,0,1); e.label.TextStrokeTransparency=math.clamp(.05+(t-.38)/.37,0,1)
  for i,p in ipairs(e.chips) do
   local a=i*math.pi*2/7
   p.Position=e.at+Vector3.new(math.cos(a)*t*5,t*4-t*t*4,math.sin(a)*t*5)
   p.Transparency=math.clamp(t/.38,0,1)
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
