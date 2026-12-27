local RS=game.ReplicatedStorage
local event=RS:WaitForChild("RelicEvent")
local Models=require(RS:WaitForChild("ItemModels"))
local Language=require(RS:WaitForChild("Language"))
local players=game.Players
local me=players.LocalPlayer
local input=game:GetService("UserInputService")
local tags=game:GetService("CollectionService")
local tween=game:GetService("TweenService")
local run=game:GetService("RunService")
local debris=game:GetService("Debris")
local V,F=Vector3.new,CFrame.new
local colors={frozen="91EDFF",rooted="73B551",petrified="D8A05D",broken_hourglass="FFDA68",return_ring="C197FF",ghost_feather="B5F5FF",symbiotic_seed="87EB66",scavenger_bag="FFB04E",rusty_magnet="FF6955",spent="FFE79E"}
local function part(parent,cf,size,color,material)
 local p=Instance.new("Part")
 p.Anchored=true; p.CanQuery=false; p.CanTouch=false; p.CanCollide=false; p.CastShadow=false
 p.Size=size; p.CFrame=cf; p.Color=Color3.fromHex(color); p.Material=material or Enum.Material.Neon
 p.Parent=parent
 return p
end
local function animate(p,d,props)
 tween:Create(p,TweenInfo.new(d,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props):Play()
end
local function effect(kind,at,light)
 if not workspace.CurrentCamera or (workspace.CurrentCamera.CFrame.Position-at).Magnitude>150 then return end
 local color=colors[kind]
 local anchor=part(workspace,F(at),Vector3.one*.1,color)
 anchor.Transparency=1; debris:AddItem(anchor,2.3)
 local dust=Instance.new("ParticleEmitter")
 dust.Rate=0; dust.Color=ColorSequence.new(anchor.Color,Color3.new(1,1,1))
 dust.LightEmission=.7; dust.Speed=NumberRange.new(3,7); dust.SpreadAngle=Vector2.new(80,80)
 dust.Size=NumberSequence.new(.36,0); dust.Lifetime=NumberRange.new(.45,1)
 dust.Acceleration=V(0,if kind=="frozen" then -16 else 3,0)
 dust.Parent=anchor; dust:Emit(if light then 3 else 22)
 if kind=="frozen" then
  local mist=dust:Clone()
  mist.Texture="rbxasset://textures/particles/smoke_main.dds"; mist.Size=NumberSequence.new(1,4)
  mist.Transparency=NumberSequence.new(.65,1); mist.Acceleration=V(0,5,0); mist.Parent=anchor; mist:Emit(12)
 elseif kind=="symbiotic_seed" then
  for i=1,8 do
   local cf=F(at)*CFrame.Angles(0,i*math.pi/4,0)*F(0,0,1.4)
   local thorn=part(anchor,cf,V(.32,.1,.39),if i%2==0 then "86532D" else "569040",Enum.Material.Wood)
   animate(thorn,.23,{CFrame=cf*F(0,1.25,-.32)*CFrame.Angles(-.3,0,.32),Size=V(.32,3,.39)})
   task.delay(1.8,animate,thorn,.2,{Size=Vector3.one*.05,Transparency=1})
  end
 elseif not light and (kind=="rusty_magnet" or kind=="return_ring" or kind=="broken_hourglass" or kind=="spent") then
  for i=1,12 do
   local cf=F(at)*CFrame.Angles(0,i*math.pi/6,0)
   local inward=kind=="rusty_magnet"
   local spark=part(anchor,cf*F(0,0,if inward then 4 else .5),V(.18,.5,.12),color)
   animate(spark,.62,{CFrame=cf*F(0,if kind=="broken_hourglass" then -2 else 1.6,if inward then .1 else 3)*CFrame.Angles(0,0,1),Transparency=1})
  end
 end
end
event.OnClientEvent:Connect(effect)
local function cover(m)
 local kind,cf=m:GetAttribute("ChestCover"),m:GetAttribute("CoverFrame")
 if not kind or not cf or m:FindFirstChild("Shell") then return end
 local shell=Instance.new("Folder"); shell.Name="Shell"; shell.Parent=m
 -- A small cluster of rising motes outlines the lid in dark foliage.
 local mote=part(shell,cf*F(0,3.6,0),V(3,.1,2),colors[kind])
 mote.Transparency=1
 local sparks=Instance.new("ParticleEmitter")
 sparks.Color=ColorSequence.new(mote.Color,Color3.fromHex("FFEDAB"))
 sparks.LightEmission=1; sparks.LightInfluence=0; sparks.Rate=5
 sparks.Lifetime=NumberRange.new(1.2,2); sparks.Speed=NumberRange.new(1,2.2)
 sparks.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.35,.45),NumberSequenceKeypoint.new(1,0)})
 sparks.Parent=mote
 if kind=="frozen" then
  for i=-1,1 do
   local p=part(shell,cf*F(i*1.55,1.5,0)*CFrame.Angles(.07*i,0,-.12*i),V(1.95,3.55,4.55),"9ADFFF",Enum.Material.Ice)
   p.Transparency=.42
  end
 elseif kind=="rooted" then
  for i=-1,1 do
   local band=cf*F(i*1.42,0,0)*CFrame.Angles(0,.13*i,0)
   part(shell,band*F(0,2.98,0),V(.51,.43,4.65),"704328",Enum.Material.Wood)
   for _,s in ipairs({-1,1}) do
    part(shell,band*F(.25,1.48,2.12*s)*CFrame.Angles(0,0,.16),V(.55,3.35,.48),"603721",Enum.Material.Wood)
    part(shell,band*F(.58,2,2.24*s)*CFrame.Angles(0,0,.76),V(.67,.39,.25),"6A983A",Enum.Material.Grass)
   end
  end
 else
  for i=-1,1 do
   for j=0,2 do
    part(shell,cf*F(i*1.62,.56+j*1.1,0)*CFrame.Angles(0,.03*i,.045*i),V(1.59,1.07,4.38-j*.11),if (i+j)%2==0 then "C68F58" else "E2BA80",Enum.Material.Sandstone)
   end
  end
 end
 m:GetAttributeChangedSignal("ChestCover"):Once(function() shell:Destroy() end)
end
tags:GetInstanceAddedSignal("CoveredChest"):Connect(cover)
for _,m in ipairs(tags:GetTagged("CoveredChest")) do cover(m) end
tags:GetInstanceAddedSignal("SpentChest"):Connect(function(m)
 local cf=m:GetPivot()
 effect("spent",cf.Position+Vector3.yAxis)
 while m.Parent do
  local t=math.clamp((workspace:GetServerTimeNow()-m:GetAttribute("FadeStart"))/.85,0,1)
  m:ScaleTo(math.max(.015,1-t*t))
  m:PivotTo(cf*F(0,2*t,0)*CFrame.Angles(0,t*t*3,0))
  if t>=1 then break end
  run.RenderStepped:Wait()
 end
end)

local gui=Instance.new("ScreenGui")
gui.Name="ReturnRing"; gui.ResetOnSpawn=false; gui.Parent=me:WaitForChild("PlayerGui")
local button=Instance.new("TextButton")
button.Size=UDim2.fromOffset(112,39); button.AnchorPoint=Vector2.new(1,.5)
button.Position=UDim2.new(1,-16,.42,0); button.BackgroundColor3=Color3.fromHex("422E60")
button.TextColor3=Color3.fromHex("F3DBFF"); button.Font=Enum.Font.GothamBold; button.TextSize=14
button:SetAttribute("WildsNoTranslate",true)
button.TextWrapped=true; button.Visible=false; button.Parent=gui
Instance.new("UICorner",button).CornerRadius=UDim.new(0,10)
local function activate()
 if button.Visible then event:FireServer("return") end
end
button.Activated:Connect(activate)
local jumpTouch
input.InputBegan:Connect(function(key,processed)
 if key.KeyCode==Enum.KeyCode.G and not processed then activate() end
 if key.UserInputType==Enum.UserInputType.Touch then
  for _,obj in ipairs(me.PlayerGui:GetGuiObjectsAtPosition(key.Position.X,key.Position.Y)) do
   if obj.Name=="JumpButton" then jumpTouch=key; break end
  end
 end
 if jumpTouch==key or key.KeyCode==Enum.KeyCode.Space or key.KeyCode==Enum.KeyCode.ButtonA then event:FireServer("jump",true) end
end)
input.InputEnded:Connect(function(key)
 if key==jumpTouch or key.KeyCode==Enum.KeyCode.Space or key.KeyCode==Enum.KeyCode.ButtonA then
  jumpTouch=nil; event:FireServer("jump",false)
 end
end)
input.WindowFocusReleased:Connect(function() jumpTouch=nil; event:FireServer("jump",false) end)
local function charms(char,near)
 local torso=char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
 if not torso then return end
 for i=1,4 do
  local name="Charm"..i
  local id=near and char:GetAttribute(name)
  local old=torso:FindFirstChild(name)
  if old and old:GetAttribute("Item")~=id then old:Destroy(); old=nil end
  if not id or old then continue end
  local m=Models.make(id,true)
  m.Name=name; m:SetAttribute("Item",id); m:ScaleTo(.33)
  m:PivotTo(torso.CFrame*F((i-2.5)*.44,-.24,-torso.Size.Z*.5-.24))
  for _,v in ipairs(m:GetChildren()) do
   if v:IsA("BasePart") then
    v.Anchored=false; v.Massless=true; v.CanCollide=false; v.CanTouch=false; v.CanQuery=false; v.CastShadow=false
    local w=Instance.new("WeldConstraint"); w.Part0=torso; w.Part1=v; w.Parent=v
   end
  end
  m.Parent=torso
 end
end
local nextPulse=0
run.RenderStepped:Connect(function()
 local root=me.Character and me.Character:FindFirstChild("HumanoidRootPart")
 if root and me:GetAttribute("Gliding") then
  local v=root.AssemblyLinearVelocity
  if v.Y< -7 then root.AssemblyLinearVelocity=V(v.X,-7,v.Z) end
 end
 local now=workspace:GetServerTimeNow()
 if now<nextPulse then return end
 nextPulse=now+.16
 button.Visible=me:GetAttribute("ReturnRing")==true and not me:GetAttribute("WildsInventoryOpen") and not me:GetAttribute("WildsMapOpen") and me:GetAttribute("WildsSpawnReady")==true and not me:GetAttribute("WildsTransition") and not me:GetAttribute("WildsMenuOpen")
 local left=(me:GetAttribute("ReturnAt") or me:GetAttribute("return_ringReady") or 0)-now
 button.Text=if (me:GetAttribute("BossCombat") or 0)>now then Language.text("Indisponível contra chefes") elseif left>0 then string.format("%.1f s",left) else Language.text("Retornar")..(if input.KeyboardEnabled then " [G]" else "")
 for _,p in ipairs(players:GetPlayers()) do
  local char=p.Character
  local hr=char and char:FindFirstChild("HumanoidRootPart")
  if not hr then continue end
  local near=root~=nil and (hr.Position-root.Position).Magnitude<100
  charms(char,near)
  if not near then continue end
  if p:GetAttribute("Gliding") then
   for _,s in ipairs({-1,1}) do
    local w=part(workspace,hr.CFrame*F(s*1.7,.4,0)*CFrame.Angles(0,0,s*.32),V(2,.12,.55),"B8F4FF")
    animate(w,.45,{Transparency=1,Size=V(.1,.05,.1),Position=w.Position+V(0,1,0)}); debris:AddItem(w,.5)
   end
  end
  if p:GetAttribute("ReturnAt") then
   local a=now*5
   effect("return_ring",hr.Position+V(math.cos(a)*2,0,math.sin(a)*2),true)
  end
 end
end)
