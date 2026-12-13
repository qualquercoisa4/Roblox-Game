local Run=game:GetService("RunService")
local G=require(game:GetService("ReplicatedStorage"):WaitForChild("FacetedGeometry"))
local folder=workspace:WaitForChild("WildsBees")
local bees={}
local gold=Color3.fromRGB(213,151,37); local dark=Color3.fromRGB(48,37,29); local pale=Color3.fromRGB(205,230,218)
local function pivot(m)
 local p=Instance.new("Part"); p.Name="Pivot"; p.Size=Vector3.one*.1; p.Transparency=1; p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; p.Parent=m; m.PrimaryPart=p
end
local function shape(m,x,y,z,sx,sy,sz,col,n,r)
 G.ellipsoid(m,CFrame.new(x,y,z),Vector3.new(sx,sy,sz),col,n,r,.035)
end
local function rig()
 local m=Instance.new("Model"); m.Name="LocalBeeArt"; pivot(m)
 shape(m,0,0,.52,1.78,1.45,2.1,gold,6,3)
 shape(m,0,0,.19,1.84,1.51,.55,dark,6,2)
 shape(m,0,0,.91,1.48,1.24,.45,dark,6,2)
 shape(m,0,.05,-.61,1.28,1.22,1.12,dark,6,3)
 shape(m,0,.10,-1.24,1.12,.97,.88,gold,6,3)
 local wings={}
 for _,side in ipairs({-1,1}) do
  shape(m,side*.46,.18,-1.45,.37,.56,.48,dark,5,2)
  local a,b=Vector3.new(side*.24,.49,-1.4),Vector3.new(side*.46,.94,-1.63)
  local p=Instance.new("Part"); p.Name="Antenna"; p.Size=Vector3.new(.10,.10,(b-a).Magnitude); p.CFrame=CFrame.lookAt((a+b)*.5,b); p.Color=dark; p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; p.Parent=m
  local w=Instance.new("Model"); w.Name="Wing"..side; pivot(w); w.Parent=m
  local u=Vector3.new(0,0,0); local v=Vector3.new(side*1.35,.07,-.65); local k=Vector3.new(side*2.05,.12,-.13); local d=Vector3.new(side*1.8,.04,.55); local e=Vector3.new(side*.6,0,.5)
  for _,t in ipairs({{u,v,k},{u,k,d},{u,d,e}}) do local tri=G.triangle(w,t[1],t[2],t[3],pale); if tri then tri[4].Transparency=.2; tri[5].Transparency=.2 end end
  wings[side]=w
 end
 for k=0,3 do local a,b=k*math.pi/2,(k+1)*math.pi/2; G.triangle(m,Vector3.new(math.cos(a)*.27,math.sin(a)*.27,1.38),Vector3.new(math.cos(b)*.27,math.sin(b)*.27,1.38),Vector3.new(0,-.08,2.03),dark) end
 return m,wings
end
local function add(m)
 if not m:IsA("Model") or m.Name~="SummonedBee" or bees[m] then return end
 local body=m:FindFirstChild("BeeBody"); if body then bees[m]={body=body} end
end
local function remove(m)
 local e=bees[m]; if e then if e.art then e.art:Destroy() end; bees[m]=nil end
end
for _,m in ipairs(folder:GetChildren()) do add(m) end
folder.ChildAdded:Connect(function(m) task.defer(add,m) end)
folder.DescendantAdded:Connect(function(p) if p.Name=="BeeBody" and p.Parent then add(p.Parent) end end)
folder.ChildRemoved:Connect(remove)
Run.RenderStepped:Connect(function()
 local cam=workspace.CurrentCamera; if not cam then return end
 local now=workspace:GetServerTimeNow()
 for m,e in pairs(bees) do
  if not e.body.Parent or not m.Parent then remove(m); continue end
  local cf=e.body.CFrame; local distance=(cam.CFrame.Position-cf.Position).Magnitude
  if distance>180 then if e.art then e.art:Destroy(); e.art=nil; e.wings=nil end; continue end
  if not e.art then e.art,e.wings=rig(); e.art:PivotTo(cf); e.art.Parent=workspace end
  if distance>100 and e.last and now-e.last<.1 then continue end
  e.last=now; e.art:PivotTo(cf)
  local wave=math.sin(now*45)*.85
  for _,side in ipairs({-1,1}) do e.wings[side]:PivotTo(cf*CFrame.new(side*.48,.57,-.46)*CFrame.Angles(0,0,side*wave)) end
 end
end)
