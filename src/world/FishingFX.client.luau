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
button.AutoButtonColor=false; button.BorderSizePixel=0
require(RS:WaitForChild("Language")).bind(gui)
local press,stamp
local function release()
 if press then
  remote:FireServer("pullRod",false,stamp); press=nil
  Tween:Create(button,TweenInfo.new(.13),{Size=UDim2.fromOffset(164,60),BackgroundColor3=hex("215861")}):Play()
 end
end
button.InputBegan:Connect(function(input)
 if press or not stamp then return end
 if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
  press=input; remote:FireServer("pullRod",true,stamp)
  Tween:Create(button,TweenInfo.new(.09),{Size=UDim2.fromOffset(153,56),BackgroundColor3=hex("31797A")}):Play()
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
 local t=math.clamp((age-.4)/.45,0,1)
 if t>0 and not r.launch then r.launch=tip.WorldPosition end
 local pos=(r.launch or tip.WorldPosition):Lerp(target,t)+V(0,20*t*(1-t),0)
 if t>=1 and wet then
  if not r.landed or (item and not r.prize) then splash(target,18); r.landed=true end
  r.progress+=((c:GetAttribute("FishReeled") or 0)-r.progress)*(1-math.exp(-17*dt))
  local toward=V(hr.Position.X,target.Y,hr.Position.Z)-target
  local forward=if toward.Magnitude>.01 then toward.Unit else Vector3.zAxis
  local side=forward:Cross(Vector3.yAxis)
  local base=target+toward*r.progress
  local strain=fight and not lift
  local rhythm=age*4.3+.52*math.sin(age*2.8)
  local gain=1-math.exp(-dt*8)
  r.back=(r.back or 0)+((if strain then 3.3 else 0)-(r.back or 0))*gain
  local sweep=if pull and not strain then 1.85*math.sin(rhythm) elseif strain then .56*math.sin(age*14) else 0
  r.sway=(r.sway or 0)+(sweep-(r.sway or 0))*gain
  -- Check each excursion against the real shoreline. Keep cosmetic runs separate from server progress.
  if now>=(r.probe or 0) and not lift then
   r.probe=now+.055
   local function wetPoint(at)
    local y,depth=Water.sample(at)
    if y and depth>.32 and math.abs(y-target.Y)<1.5 then return V(at.X,y,at.Z) end
   end
   r.anchor=wetPoint(base) or r.anchor or target
   local offset=side*r.sway-forward*r.back
   r.water=wetPoint(r.anchor+offset) or wetPoint(r.anchor+offset*.43) or r.anchor
  end
  r.at=(r.at or target):Lerp(r.water or target,1-math.exp(-dt*21))
  pos=r.at
  if strain and now>r.nextSplash then splash(pos,12); r.nextSplash=now+.22
  elseif pull and now>r.nextSplash then splash(pos,2); r.nextSplash=now+.46 end
  pos+=V(0,.1*math.sin(age*5),0)
  if strain then pos+=V(.11*math.sin(age*34),.21*math.sin(age*30),.14*math.cos(age*28)) end
  if item and not r.prize then
   r.prize=Models.make(item,true)
   for _,p in ipairs(r.prize:GetDescendants()) do
    if p:IsA("BasePart") then p.Anchored=true; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.CastShadow=false end
   end
   r.prize:ScaleTo(if item=="chest" then .55 elseif item:match("^fish_") then .72+.38*(tonumber(item:sub(-1)) or 1) else .48)
   r.tail=r.prize:FindFirstChild("Tail")
   if r.tail then r.tailPivot=r.prize:GetPivot():ToObjectSpace(r.tail:GetPivot()) end
   r.prize.Parent=workspace
  end
  if lift then
   local u=math.clamp((now-lift)/.48,0,1)
   local into=hr.Position+(if item=="chest" then hr.CFrame.RightVector*4-V(0,2.8,0) else Vector3.zero)
   pos=pos:Lerp(into,u)+V(0,16*u*(1-u),0)
  end
  if r.prize then
   if r.tail then
    local heading=if strain then -forward+side*.48*math.cos(age*14) else forward+side*.63*math.cos(rhythm)
    local roll=if lift then (now-lift)*9 elseif strain then .66*math.sin(age*24) else .15*math.sin(rhythm)
    local facing=CFrame.lookAlong(Vector3.zero,heading)*CFrame.Angles(0,-math.pi/2,0)
    r.facing=if r.facing then r.facing:Lerp(facing,1-math.exp(-dt*11)) else facing
    local pose=C(pos)*r.facing*CFrame.Angles(roll,0,if lift then -.78 else .12)*C(.74,-.19,0)
    r.prize:PivotTo(pose)
    r.tail:PivotTo(pose*r.tailPivot*CFrame.Angles(0,.61*math.sin(age*(if strain then 32 else 16)),0))
   else
    local spin=if lift then (now-lift)*8 elseif fight then math.sin(age*26)*.65 else .08*math.sin(age*6)
    r.prize:PivotTo(C(pos-V(0,if lift then 0 elseif item=="chest" then 1.45 else .31,0))*CFrame.Angles(0,spin,spin*.45))
   end
  end
 end
 r.model:PivotTo(C(pos))
 local warning=fight and not lift
 local pulse=if warning and pull then .5+.5*math.sin(age*33) else 0
 r.line.Color=ColorSequence.new(if warning then hex("FF2020"):Lerp(hex("FF9949"),pulse*.6) else hex("FFF2CD"))
 r.line.Width0=if warning then .085+.046*pulse else .045
 r.line.Width1=r.line.Width0*.85
 r.line.CurveSize0=if pull or fight then 0 else .65
end

local shoal={}
local function spawnFish(origin)
 local leader=if #shoal>0 and rng:NextNumber()<.68 then shoal[rng:NextInteger(1,#shoal)] else nil
 if leader and leader.flee then leader=nil end
 local pos=origin+V(rng:NextNumber(-34,34),0,rng:NextNumber(-34,34))
 if leader then pos=leader.pos+V(rng:NextNumber(-4,4),0,rng:NextNumber(-4,4)) end
 for _,other in ipairs(shoal) do if (other.pos-pos).Magnitude<1.7 then return end end
 local y,depth,zone=Water.sample(pos)
 if not y or depth<1 or not Rules.waters[zone] or (pos-origin).Magnitude<8 then return end
 local roll=rng:NextInteger(1,100)
 local tier=if roll<=52 then 1 elseif roll<=80 then 2 elseif roll<=94 then 3 else 4
 local model=Models.make(Rules.id(zone,tier),true)
 model:ScaleTo(.69+.18*tier)
 local dive=math.min(depth*.45,rng:NextNumber(.38,2.5))
 local f={model=model,pos=V(pos.X,y-dive,pos.Z),yaw=if leader then leader.yaw else rng:NextNumber(0,6.28),
  life=rng:NextNumber(19,35),check=0,dive=dive,surface=y,pace=rng:NextNumber(1.15,2.24)}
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
  if not f.flee then
   local steer=0
   for _,other in ipairs(shoal) do
    if other==f or other.flee then continue end
    local d=other.pos-f.pos
    if d.Magnitude>9 then continue end
    local toward=math.sin(math.atan2(d.Z,d.X)-f.yaw)
    steer+=math.sin(other.yaw-f.yaw)*.66+toward*(if d.Magnitude<2.1 then -3 else .56)
   end
   f.yaw+=dt*(math.clamp(steer,-1.8,1.8)+math.sin(now*1.35+i)*.52)
  end
  local dir=V(math.cos(f.yaw),0,math.sin(f.yaw))
  local speed=if f.flee then 9 else f.pace*(1+.21*math.sin(now*2+i))
  if now>=f.check then
   f.check=now+.13
   local y,depth=Water.sample(f.pos+dir*(speed*.14+.64))
   f.blocked=not y or depth<.91 or math.abs(y-f.surface)>.9
   if not f.blocked then f.surface=y; f.toY=y-math.min(depth*.45,f.dive) end
   if f.blocked then f.yaw+=2.35 end
  end
  if not f.blocked then
   f.pos+=dir*speed*dt+V(0,(f.toY-f.pos.Y)*math.min(1,dt*7),0)
  end
  local pose=CFrame.lookAlong(f.pos+V(0,.08*math.sin(now*3+i),0),dir)*CFrame.Angles(0,-math.pi/2,0)
  f.model:PivotTo(pose)
  f.tail:PivotTo(pose*f.pivot*CFrame.Angles(0,.42*math.sin(now*(if f.flee then 27 else 10)+i),0))
  if f.life<.68 then
   for _,p in ipairs(f.model:GetDescendants()) do if p:IsA("BasePart") then p.LocalTransparencyModifier=1-f.life/.68 end end
  end
 end
end
-- Recreate pot contents locally from the active server recipe.
local Items=require(RS:WaitForChild("Items"))
local Art=require(RS:WaitForChild("FishingArt"))
-- Only the woodwork replicates. Rebuild each nearby catch once per stream.
local plaques={}
local function showPlaques(origin)
 local seen={}
 for _,board in ipairs(game:GetService("CollectionService"):GetTagged("FishPlaque")) do
  local p=board:GetAttribute("BuildOrigin")
  if p and (origin-p).Magnitude<110 then
   seen[board]=true
   if not plaques[board] then plaques[board]=Art.mount(board,board:GetAttribute("BuildKind"),board:GetPivot()) end
  end
 end
 for board,model in pairs(plaques) do
  if not seen[board] then model:Destroy(); plaques[board]=nil end
 end
end
local pots={}
local nextPot=0
local function prepare(pot,id,finish,done,center)
 local folder=Instance.new("Folder"); folder.Name="PotContents"; folder.Parent=pot
 local def=Items.Definitions[id]
 local liquid=Instance.new("Part")
 liquid.Name="Broth"; liquid.Shape=Enum.PartType.Cylinder; liquid.Size=V(.09,3.31,3.31)
 liquid.Anchored=true; liquid.CanQuery=false; liquid.CanTouch=false; liquid.CanCollide=false; liquid.CastShadow=false
 liquid.Color=hex(if def.potion then (if def.potion.resource=="heal" then "C73355" else "3473D9") elseif def.fish then "C77B32" else "A74C23")
 liquid.Material=Enum.Material.SmoothPlastic; liquid.Parent=folder
 local steam=Instance.new("ParticleEmitter")
 steam.Texture="rbxasset://textures/particles/smoke_main.dds"; steam.Rate=if done then 1 else 4
 steam.Lifetime=NumberRange.new(.6,1); steam.Speed=NumberRange.new(.8,1.6)
 steam.EmissionDirection=Enum.NormalId.Right; steam.Size=NumberSequence.new(.23,.75)
 steam.Transparency=NumberSequence.new(.69,1); steam.Parent=liquid
 local parts={}
 local ingredients=pot:GetAttribute("Ingredients") or ""
 local ids=if done then {id} else string.split(ingredients,",")
 for _,item in ipairs(ids) do
  local d=Items.Definitions[item]
  if not d then continue end
  local m=Models.make(d.model,true)
  local rotation=if d.fish then CFrame.Angles(math.pi/2,0,0) else C()
  m:PivotTo(rotation)
  local cf,sz=m:GetBoundingBox()
  local span=math.max(sz.X,sz.Y,sz.Z)
  local scale=math.min(if d.fish then Art.scale(d) else 1.4,(if #ids==1 then 2.9 else 1.06)/math.max(.01,span))
  if done and d.fish then scale=math.min(scale,1.98/math.max(.01,sz.Z)) end
  m:ScaleTo(scale)
  for _,p in ipairs(m:GetDescendants()) do
   if p:IsA("BasePart") then p.Anchored=true; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false end
  end
  m.Parent=folder
  table.insert(parts,{model=m,offset=C(-cf.Position*scale)*rotation})
 end
 return {folder=folder,center=center,liquid=liquid,parts=parts,id=id,finish=finish,done=done,ingredients=ingredients,start=finish-(pot:GetAttribute("CookSeconds") or 5)}
end
local function showPots(origin,now)
 local seen={}
 for _,pot in ipairs(game:GetService("CollectionService"):GetTagged("ActivePot")) do
  local id=pot:GetAttribute("Roast")
  local at=pot:GetAttribute("RoastAt")
  local center=pot:GetAttribute("BuildOrigin")
  if center and id and at and Items.Definitions[id] and (origin-center).Magnitude<64 then
   seen[pot]=true
   local old=pots[pot]
   if not old or old.id~=id or old.finish~=at or old.done~=(now>=at) or old.ingredients~=pot:GetAttribute("Ingredients") then
    if old then old.folder:Destroy() end
    pots[pot]=prepare(pot,id,at,now>=at,center)
   end
  end
 end
 for pot,v in pairs(pots) do
  if not seen[pot] then v.folder:Destroy(); pots[pot]=nil end
 end
end
local function simmer(now)
 for pot,v in pairs(pots) do
  if not v.folder.Parent then pots[pot]=nil; continue end
  local fill=math.clamp((now-v.start)/.72,0,1)
  local surface=v.center+V(0,1.92+1.34*fill*(2-fill),0)
  v.liquid.CFrame=C(surface)*CFrame.Angles(0,0,math.pi/2)
  for i,p in ipairs(v.parts) do
   local a=i*math.pi*2/#v.parts+now*.34
   local radius=if #v.parts==1 then 0 else .86
   local bob=if v.done then .14 else math.sin(now*3+i)*.075
   local pos=surface+V(math.sin(a)*radius,bob,math.cos(a)*radius)
   p.model:PivotTo(C(pos)*CFrame.Angles(0,if v.done then 0 else .2*math.sin(a),0)*p.offset)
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
   if r.prize and c:GetAttribute("FishEscapedCast")==r.stamp then
    local at=r.prize:GetPivot()
    splash(r.model:GetPivot().Position,14)
    local escaped=r.prize
    r.prize=nil
    task.spawn(function()
     local start=os.clock()
     local parts=escaped:GetDescendants()
     repeat
      local u=math.min(1,(os.clock()-start)/.48)
      escaped:PivotTo(at*C(-4*u,-u*1.5,0)*CFrame.Angles(0,math.sin(16*u)*.23,0))
      for _,p in ipairs(parts) do if p:IsA("BasePart") then p.LocalTransparencyModifier=u end end
      Run.Heartbeat:Wait()
     until u>=1
     escaped:Destroy()
    end)
   elseif r.prize and r.line.Width0>.06 then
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
 if root and now>=nextPot then nextPot=now+.32; showPots(root.Position,now); showPlaques(root.Position) end
 if root and elapsed>=1/30 then
  if now>=nextSpawn and #shoal<(if UIS.TouchEnabled then 6 else 10) then
   nextSpawn=now+.32
   for _=1,4 do local n=#shoal; spawnFish(root.Position); if #shoal>n then break end end
  end
  simmer(now)
  swim(root.Position,now,math.min(elapsed,.1),people); elapsed=0
 end
end)
