local RS=game:GetService("ReplicatedStorage")
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local Players=game:GetService("Players")
local Items=require(RS.Items)
local remote=RS:WaitForChild("SurvivalEvent")
local V=Vector3.new
local function piece(name,at,size,color,material)
 local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Position=at; p.Color=color; p.Material=material; p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; p.Parent=workspace; return p
end
local function burst(at,color,count,scale)
 for i=1,count do
  local theta=i*math.pi*2/count; local dir=V(math.cos(theta),.35+math.sin(i*3)*.25,math.sin(theta))
  local p=piece("SoulFragment",at,V(.18,.28,.18)*scale,color,Enum.Material.Neon)
  Tween:Create(p,TweenInfo.new(.55,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=V(.04,.04,.04),Transparency=1,CFrame=CFrame.new(at+dir*3.4*scale)*CFrame.Angles(i,2*i,0)}):Play(); Debris:AddItem(p,.65)
 end
end
remote.OnClientEvent:Connect(function(kind,at,owner)
 if typeof(at)~="Vector3" then return end
 local cam=workspace.CurrentCamera; if not cam or (cam.CFrame.Position-at).Magnitude>110 then return end
 if kind=="stoneMaulImpact" then
  local radius=Items.StoneMaul.Radius
  for i=1,14 do
   local theta=i*math.pi*2/14; local dir=V(math.cos(theta),0,math.sin(theta))
   local p=piece("StoneDust",at+dir*Items.StoneMaul.DirectRadius,V(.16,.10,.75),Color3.fromRGB(167,156,139),Enum.Material.SmoothPlastic)
   p.CFrame=CFrame.new(p.Position)*CFrame.Angles(0,-theta,0)
   Tween:Create(p,TweenInfo.new(.30),{CFrame=CFrame.new(at+dir*radius)*CFrame.Angles(0,-theta,0),Size=V(.10,.055,1.7),Transparency=1}):Play(); Debris:AddItem(p,.34)
  end
 elseif kind=="soulCapture" then
  local who=Players:GetPlayerByUserId(owner); local c=who and who.Character; local root=c and c:FindFirstChild("HumanoidRootPart"); local held=c and c:FindFirstChild("WildsHeld"); local dest=held and held.PrimaryPart or root
  if dest then for i=1,6 do
   local p=piece("CapturedSpirit",at+V(math.sin(i)*.8,i*.12,math.cos(i)*.8),V(.24,.24,.24),Color3.fromRGB(100,207,255),Enum.Material.Neon)
   Tween:Create(p,TweenInfo.new(.45+i*.025,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=dest.Position,Transparency=1,Size=V(.08,.08,.08)}):Play(); Debris:AddItem(p,.7)
  end end
 elseif (kind=="soulDeath" or kind=="soulSpawn") and not owner then
  local bone=Color3.fromRGB(217,208,181)
  for i=1,9 do
   local a=i*math.pi*2/9; local away=V(math.cos(a)*2.1,-1.3,math.sin(a)*2.1); local start=if kind=="soulDeath" then at else at+away
   local p=piece("ReformingBone",start,V(.14,.7,.16),bone,Enum.Material.SmoothPlastic); p.CFrame=CFrame.new(start)*CFrame.Angles(i*.8,a,.5)
   local finish=if kind=="soulDeath" then at+away else at
   Tween:Create(p,TweenInfo.new(.55,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{CFrame=CFrame.new(finish)*CFrame.Angles(i,a,math.pi/2),Transparency=1}):Play(); Debris:AddItem(p,.62)
  end
 elseif kind=="soulDeath" or kind=="soulSpawn" then burst(at,Color3.fromRGB(106,207,255),if kind=="soulDeath" then 12 else 8,1)
 elseif kind=="soulSlam" then burst(at,Color3.fromRGB(103,201,246),10,1.5)
 elseif kind=="soulBolt" then burst(at,Color3.fromRGB(175,224,255),4,.55) end
end)

