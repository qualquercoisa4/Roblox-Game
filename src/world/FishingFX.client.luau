local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local UIS=game:GetService("UserInputService")
local RS=game.ReplicatedStorage
local player=Players.LocalPlayer
local Models=require(RS:WaitForChild("ItemModels"))
local Rules=require(RS:WaitForChild("FishingRules"))
local Water=require(RS:WaitForChild("WaterSurface"))
local remote=RS:WaitForChild("SurvivalEvent")
local V,C,hex=Vector3.new,CFrame.new,Color3.fromHex
local rng=Random.new()
local gui=Instance.new("ScreenGui")
gui.Name="Fishing"; gui.ResetOnSpawn=false; gui.DisplayOrder=8; gui.Parent=player:WaitForChild("PlayerGui")
local button=Instance.new("TextButton")
button.AnchorPoint=Vector2.new(.5,.5); button.Position=UDim2.fromScale(.5,.71)
button.Size=UDim2.fromOffset(164,60); button.Text="PUXAR!"; button.Font=Enum.Font.GothamBlack
button.TextSize=26; button.TextColor3=hex("FFF0B4"); button.BackgroundColor3=hex("215861")
button.Visible=false; button.Parent=gui
Instance.new("UICorner",button).CornerRadius=UDim.new(0,14)
local rim=Instance.new("UIStroke",button)
rim.ApplyStrokeMode=Enum.ApplyStrokeMode.Border; rim.Color=hex("F9BC60"); rim.Thickness=3
require(RS:WaitForChild("Language")).bind(gui)
local press,stamp
local function release()
 if press then remote:FireServer("pullRod",false,stamp); press=nil end
end
button.InputBegan:Connect(function(input)
 if press or not stamp then return end
 if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
  press=input; remote:FireServer("pullRod",true,stamp)
 end
end)
UIS.InputEnded:Connect(function(input)
 if input==press or input.UserInputType==Enum.UserInputType.MouseButton1 then release() end
end)
UIS.WindowFocusReleased:Connect(release)

local function part(parent,size,col)
 local p=Instance.new("Part")
 p.Size=size; p.Color=col; p.Anchored=true; p.CanTouch=false; p.CanCollide=false; p.CanQuery=false
 p.CastShadow=false; p.Parent=parent
 return p
end
local function splash(at,n)
 local ring=part(workspace,V(4,.025,4),hex("FFFFFF"))
 ring.Transparency=1; ring.Position=at+V(0,.07,0)
 local face=Instance.new("SurfaceGui",ring); face.Face=Enum.NormalId.Top; face.CanvasSize=Vector2.new(180,180)
 local circle=Instance.new("Frame",face)
 circle.AnchorPoint=Vector2.one*.5; circle.Position=UDim2.fromScale(.5,.5)
 circle.Size=UDim2.fromScale(.12,.12); circle.BackgroundTransparency=1
 Instance.new("UICorner",circle).CornerRadius=UDim.new(.5,0)
 local stroke=Instance.new("UIStroke",circle); stroke.Thickness=4; stroke.Color=hex("B2F6FF")
 Tween:Create(circle,TweenInfo.new(.68),{Size=UDim2.fromScale(.95,.95)}):Play()
 Tween:Create(stroke,TweenInfo.new(.68),{Transparency=1}):Play()
 local spray=Instance.new("ParticleEmitter",ring)
 spray.Enabled=false; spray.Texture="rbxasset://textures/particles/sparkles_main.dds"
 spray.Color=ColorSequence.new(hex("C1FFFF")); spray.Size=NumberSequence.new(.19,0)
 spray.Lifetime=NumberRange.new(.27,.52); spray.Speed=NumberRange.new(5,12)
 spray.Acceleration=V(0,-32,0); spray.SpreadAngle=Vector2.new(52,52); spray:Emit(n)
 game:GetService("Debris"):AddItem(ring,.75)
end
local function tackle(tip)
 local model=Instance.new("Model"); model.Name="FishingFloat"
 local bob=part(model,V(.24,.33,.24),hex("FC4B35"))
 model.PrimaryPart=bob
 part(model,V(.25,.13,.25),hex("FFEFBC")).Position=V(0,-.09,0)
 part(model,V(.055,.52,.055),hex("E1ECFA")).Position=V(0,-.38,0)
 part(model,V(.075,.25,.07),hex("F9CF77")).CFrame=C(.07,-.57,0)*CFrame.Angles(0,0,-.82)
 local line=Instance.new("Beam",bob)
 line.Attachment0=tip; line.Attachment1=Instance.new("Attachment",bob)
 line.Width0=.042; line.Width1=.038; line.FaceCamera=true; line.Segments=12
 line.LightEmission=.38
 model.Parent=workspace
 return {model=model,line=line,progress=0,nextSplash=0}
end
local rigs={}
local function render(c,hr,tip,at,target,now,dt)
 local r=rigs[c]
 if r and (r.stamp~=at or r.line.Attachment0~=tip) then
  r.model:Destroy()
  if r.prize then r.prize:Destroy() end
  r=nil
 end
 if not r then r=tackle(tip); r.stamp=at; rigs[c]=r end
 r.live=true
 local age=now-at
 local fight=c:GetAttribute("FishFight")
 local pull=c:GetAttribute("FishPull")
 local item=c:GetAttribute("FishCatch")
 local lift=c:GetAttribute("FishLift")
 local wet=c:GetAttribute("FishWet")
 local t=math.clamp((age-.34)/.51,0,1)
 local pos=tip.WorldPosition:Lerp(target,t)+V(0,20*t*(1-t),0)
 if t>=1 and wet then
  if not r.landed or (item and not r.prize) then splash(target,18); r.landed=true end
  r.progress+=((c:GetAttribute("FishReeled") or 0)-r.progress)*(1-math.exp(-17*dt))
  local nextPos=target:Lerp(V(hr.Position.X,target.Y,hr.Position.Z),r.progress)
  -- Stay at the last wet point when the player is several studs up the bank.
  if not r.sample or (nextPos-r.sample).Magnitude>.26 then
   r.sample=nextPos
   local y=Water.sample(nextPos)
   if y then r.water=V(nextPos.X,y,nextPos.Z) end
  end
  pos=r.water or target
  if fight and now>r.nextSplash then splash(pos,12); r.nextSplash=now+.22 end
  pos+=V(0,.1*math.sin(age*5),0)
  if fight then pos+=V(.19*math.sin(age*34),.17*math.sin(age*30),.22*math.cos(age*28)) end
  if item and not r.prize then
   r.prize=Models.make(item,true)
   for _,p in ipairs(r.prize:GetDescendants()) do
    if p:IsA("BasePart") then p.Anchored=true; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.CastShadow=false end
   end
   r.prize:ScaleTo(if item=="chest" then .55 elseif item:match("^fish_") then 1.15 else .48)
   r.prize.Parent=workspace
  end
  if lift then
   local u=math.clamp((now-lift)/.48,0,1)
   local into=hr.Position+(if item=="chest" then hr.CFrame.RightVector*4-V(0,2.8,0) else Vector3.zero)
   pos=pos:Lerp(into,u)+V(0,16*u*(1-u),0)
  end
  if r.prize then
   local spin=if lift then (now-lift)*8 elseif fight then math.sin(age*26)*.65 else .08*math.sin(age*6)
   r.prize:PivotTo(C(pos-V(0,if lift then 0 elseif item=="chest" then 1.45 else .31,0))*CFrame.Angles(0,spin,spin*.45))
  end
 end
 r.model:PivotTo(C(pos))
 r.line.Color=ColorSequence.new(if fight then hex("FF3531") else hex("FFF2CD"))
 r.line.Width0=if fight and not lift then .082 else .045
 r.line.CurveSize0=if pull or fight then 0 else .65
end

local shoal={}
local function spawnFish(origin)
 local pos=origin+V(rng:NextNumber(-34,34),0,rng:NextNumber(-34,34))
 local y,depth,zone=Water.sample(pos)
 if not y or depth<1 or not Rules.waters[zone] or (pos-origin).Magnitude<8 then return end
 local roll=rng:NextInteger(1,100)
 local tier=if roll<=52 then 1 elseif roll<=80 then 2 elseif roll<=94 then 3 else 4
 local model=Models.make(Rules.id(zone,tier),true)
 model:ScaleTo(.69+.18*tier)
 local f={model=model,pos=V(pos.X,y-.36,pos.Z),yaw=rng:NextNumber(0,6.28),life=24,check=0}
 f.tail=model.Tail; f.pivot=model:GetPivot():ToObjectSpace(f.tail:GetPivot())
 model.Parent=workspace
 table.insert(shoal,f)
end
local function swim(origin,now,dt,people)
 for i=#shoal,1,-1 do
  local f=shoal[i]
  f.life-=dt
  if f.life<=0 or (origin-f.pos).Magnitude>58 then f.model:Destroy(); table.remove(shoal,i); continue end
  if not f.flee then
   for _,p in ipairs(people) do
    local h=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    if h and (h.Position-f.pos).Magnitude<9 and h.Position.Y<f.pos.Y+3 and Water.sample(h.Position) then
     local away=f.pos-h.Position
     f.yaw=math.atan2(away.Z,away.X); f.flee=true; f.life=.68
     break
    end
   end
  end
  f.yaw+=math.sin(now*1.35+i)*dt*.52
  local dir=V(math.cos(f.yaw),0,math.sin(f.yaw))
  local speed=if f.flee then 9 else 1.65
  if now>=f.check then
   f.check=now+.13
   local y,depth=Water.sample(f.pos+dir*(speed*.14+.64))
   f.blocked=not y or depth<.83 or math.abs(y-f.pos.Y)>.9
   if f.blocked then f.yaw+=2.35 end
  end
  if not f.blocked then f.pos+=dir*speed*dt end
  local pose=CFrame.lookAlong(f.pos+V(0,.08*math.sin(now*3+i),0),dir)*CFrame.Angles(0,-math.pi/2,0)
  f.model:PivotTo(pose)
  f.tail:PivotTo(pose*f.pivot*CFrame.Angles(0,.42*math.sin(now*(if f.flee then 27 else 10)+i),0))
  if f.life<.68 then
   for _,p in ipairs(f.model:GetDescendants()) do if p:IsA("BasePart") then p.LocalTransparencyModifier=1-f.life/.68 end end
  end
 end
end
local elapsed,nextSpawn=0,0
Run.Heartbeat:Connect(function(dt)
 local now=workspace:GetServerTimeNow()
 local own=player.Character
 local root=own and own:FindFirstChild("HumanoidRootPart")
 local active=own and own:GetAttribute("FishCatch") and not own:GetAttribute("FishLift") and own:GetAttribute("FishCastAt")
 if active~=stamp then release(); stamp=active; button.Visible=not not active end
 local people=Players:GetPlayers()
 for _,p in ipairs(people) do
  local c=p.Character
  local at=c and c:GetAttribute("FishCastAt")
  if not at then continue end
  local hr=c:FindFirstChild("HumanoidRootPart")
  local held=c:FindFirstChild("WildsHeld")
  local tip=held and held:FindFirstChild("LineTip",true)
  local target=c:GetAttribute("FishTarget")
  if root and hr and tip and target and (root.Position-hr.Position).Magnitude<110 then render(c,hr,tip,at,target,now,dt) end
 end
 for c,r in pairs(rigs) do
  if not r.live then
   if r.prize and r.line.Width0>.06 then
    splash(r.model:GetPivot().Position,21)
    local tip=r.line.Attachment0
    if tip and tip.Parent then
     local flash=part(workspace,V(.08,.08,.08),hex("FF623C"))
     flash.Position=r.model:GetPivot().Position
     r.line.Parent=flash; r.line.Attachment1=Instance.new("Attachment",flash)
     Tween:Create(flash,TweenInfo.new(.19),{Position=tip.WorldPosition}):Play()
     game:GetService("Debris"):AddItem(flash,.2)
    end
   end
   r.model:Destroy()
   if r.prize then r.prize:Destroy() end
   rigs[c]=nil
  else r.live=false end
 end
 elapsed+=dt
 if root and elapsed>=1/30 then
  if now>=nextSpawn and #shoal<(if UIS.TouchEnabled then 4 else 7) then
   nextSpawn=now+.32
   for _=1,4 do local n=#shoal; spawnFish(root.Position); if #shoal>n then break end end
  end
  swim(root.Position,now,math.min(elapsed,.1),people); elapsed=0
 end
end)
