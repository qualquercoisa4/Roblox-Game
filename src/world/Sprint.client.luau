local CAS=game:GetService("ContextActionService")
local UIS=game:GetService("UserInputService")
local Run=game:GetService("RunService")
local p=game:GetService("Players").LocalPlayer
local RS=game:GetService("ReplicatedStorage")
local UI=require(RS:WaitForChild("WildsUI"))
local Art=require(RS:WaitForChild("ShortcutArt"))
local remote=RS:WaitForChild("SurvivalEvent")
local Language=require(RS:WaitForChild("Language"))
local HUD=require(RS:WaitForChild("HUDLayout"))
local held,crouch=false,false
local keys={}
local gui=Instance.new("ScreenGui"); gui.Name="SprintHUD"; gui.ResetOnSpawn=false; gui.DisplayOrder=13; gui.Parent=p:WaitForChild("PlayerGui")
local b=Instance.new("TextButton"); b.Name="SprintButton"; b.Size=UDim2.fromOffset(46,42); b.AnchorPoint=Vector2.new(0,1); b.Font=UI.action; b.TextSize=11; b.TextColor3=UI.cream; b.BackgroundColor3=UI.tile; b.BackgroundTransparency=.12; b.TextWrapped=false; b.BorderSizePixel=0; b.Parent=gui
UI.square(b)
local duck=b:Clone(); duck.Name="CrouchButton"; duck.Size=UDim2.fromOffset(66,42); duck.Parent=gui
local lock=b:Clone(); lock.Name="CameraFacingButton"; lock.Parent=gui
Art.attach(b,"boot","tile",13,12)
Art.attach(duck,"crouch","tile",13,12)
Art.attach(lock,"camera",if UIS.TouchEnabled then "tile" else "inline",13,12)
local cameraLocked=false
local facingHum,previousAutoRotate
local function releaseFacing()
 if facingHum and facingHum.Parent then facingHum.AutoRotate=previousAutoRotate end
 facingHum=nil; previousAutoRotate=nil
end
local function ready()
 return workspace:GetAttribute("WorldReady")==true and p:GetAttribute("WildsSpawnReady")==true and not p:GetAttribute("WildsInventoryOpen") and not p:GetAttribute("WildsAchievementsOpen") and not p:GetAttribute("WildsMenuOpen") and not p:GetAttribute("WildsMapOpen") and not p:GetAttribute("WildsTerminalOpen") and not p:GetAttribute("WildsFlying") and not p:GetAttribute("WildsTransition")
end
local function refreshLock()
 local name=Language.text(if cameraLocked then "Câmera: fixa" else "Câmera: livre")
 lock.Text=if UIS.TouchEnabled then Language.text(if cameraLocked then "Fixa" else "Livre") else name.." [L]"
 lock:SetAttribute("WildsIconSelected",cameraLocked)
 lock.Visible=ready()
end
local function toggleLock()
 if not ready() or UIS:GetFocusedTextBox() then return end
 cameraLocked=not cameraLocked
 p:SetAttribute("WildsCameraFacing",cameraLocked)
 if not cameraLocked then releaseFacing() end
 refreshLock()
end
lock.Activated:Connect(toggleLock)
CAS:BindActionAtPriority("WildsCameraFacing",function(_,state)
 if not ready() or UIS:GetFocusedTextBox() then return Enum.ContextActionResult.Pass end
 if state==Enum.UserInputState.Begin then toggleLock() end
 return Enum.ContextActionResult.Sink
end,false,Enum.ContextActionPriority.High.Value+100,Enum.KeyCode.L)
-- Keep native orbit/zoom, including touch drag. Only the local network-owned
-- avatar yaw is controlled, not its position, camera or movement vector.
Run:BindToRenderStep("WildsCameraFacing",Enum.RenderPriority.Camera.Value+2,function()
 local c=p.Character
 local h=c and c:FindFirstChildOfClass("Humanoid")
 local root=c and c:FindFirstChild("HumanoidRootPart")
 local camera=workspace.CurrentCamera
 local state=h and h:GetState()
 local disabled=not cameraLocked or not ready() or UIS:GetFocusedTextBox() or not h or h.Health<=0 or not root or root.Anchored or not camera or camera.CameraType==Enum.CameraType.Scriptable or h.SeatPart~=nil or h.PlatformStand or state==Enum.HumanoidStateType.Climbing or state==Enum.HumanoidStateType.Physics or state==Enum.HumanoidStateType.Ragdoll or state==Enum.HumanoidStateType.FallingDown or state==Enum.HumanoidStateType.Swimming or root:FindFirstChild("WildsSwimFacing") or c:GetAttribute("WildsCooking") or c:GetAttribute("WildsKingGrabbed")
 if disabled then releaseFacing(); return end
 if facingHum~=h then releaseFacing(); facingHum=h; previousAutoRotate=h.AutoRotate end
 h.AutoRotate=false
 local look=camera.CFrame.LookVector
 local direction=Vector3.new(look.X,0,look.Z)
 if direction.Magnitude<.04 then return end
 direction=direction.Unit
 if root.CFrame.LookVector:Dot(direction)<.99995 then root.CFrame=CFrame.lookAt(root.Position,root.Position+direction) end
end)
local function setCrouch(value)
 if value~=crouch then crouch=value; remote:FireServer("crouch",value) end
 if value and held then held=false; remote:FireServer("sprint",false); b:SetAttribute("WildsIconSelected",false) end
 duck:SetAttribute("WildsIconSelected",crouch)
end
local function change(value)
 if value and crouch then setCrouch(false) end
 if value~=held then held=value; remote:FireServer("sprint",value) end
 b:SetAttribute("WildsIconSelected",held)
end
local function update()
 local bottom=math.max(160,HUD.controlBottom(gui.AbsoluteSize.Y)+44)
 b.Size=UDim2.fromOffset(44,48); duck.Size=UDim2.fromOffset(57,48); b.TextSize=10; duck.TextSize=10
 b.Position=UDim2.new(0,12,1,-bottom); duck.Position=UDim2.new(0,62,1,-bottom); b.Visible=UIS.TouchEnabled and ready(); duck.Visible=b.Visible; b.Text=Language.text("Correr"); duck.Text=Language.text("Agachar")
 lock.Size=UDim2.fromOffset(if UIS.TouchEnabled then 58 else 114,if UIS.TouchEnabled then 48 else 36)
 lock.TextSize=10
 lock.Position=UDim2.new(0,if UIS.TouchEnabled then 124 else 12,1,-bottom)
 refreshLock()
 if not ready() then table.clear(keys); change(false); setCrouch(false); releaseFacing() end
end
local function keyboard()
 if not ready() or UIS:GetFocusedTextBox() then change(false); setCrouch(false); return end
 local ctrl=keys[Enum.KeyCode.LeftControl] or keys[Enum.KeyCode.RightControl]
 local shift=keys[Enum.KeyCode.LeftShift] or keys[Enum.KeyCode.RightShift]
 if ctrl then change(false); setCrouch(true)
 else setCrouch(false); change(shift==true) end
end
-- Default PlayerModule camera bindings must not consume the movement modifiers.
-- Preserve text entry, inventory modifiers and creative flight while those modes are active.
local function hold(_,state,input)
 local active=ready() and not UIS:GetFocusedTextBox()
 local key=input and input.KeyCode
 if state==Enum.UserInputState.Cancel then
  table.clear(keys); change(false); setCrouch(false)
 elseif state==Enum.UserInputState.End then
  if key then keys[key]=nil end
  if active then keyboard() end
 elseif state==Enum.UserInputState.Begin and active and key then
  keys[key]=true; keyboard()
 end
 return if active then Enum.ContextActionResult.Sink else Enum.ContextActionResult.Pass
end
local priority=Enum.ContextActionPriority.High.Value+100
CAS:BindActionAtPriority("WildsKeyboardSprint",hold,false,priority,Enum.KeyCode.LeftShift,Enum.KeyCode.RightShift)
CAS:BindActionAtPriority("WildsKeyboardCrouch",hold,false,priority,Enum.KeyCode.LeftControl,Enum.KeyCode.RightControl)
CAS:BindAction("WildsSprint",function(_,state)
 if state==Enum.UserInputState.Begin then if ready() then change(true) end
 elseif state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel then change(false) end
 return Enum.ContextActionResult.Pass
end,false,Enum.KeyCode.ButtonL3)
b.Activated:Connect(function() if ready() then change(not held) end end)
duck.Activated:Connect(function() if ready() then setCrouch(not crouch) end end)
CAS:BindAction("WildsCrouch",function(_,state) if state==Enum.UserInputState.Begin and ready() then setCrouch(not crouch) end; return Enum.ContextActionResult.Pass end,false,Enum.KeyCode.ButtonB)
local function resetKeys() table.clear(keys); change(false); setCrouch(false) end
UIS.WindowFocusReleased:Connect(resetKeys)
UIS.TextBoxFocused:Connect(resetKeys)
for _,a in ipairs({"WildsSpawnReady","WildsInventoryOpen","WildsAchievementsOpen","WildsMenuOpen","WildsTransition","WildsMapOpen","WildsTerminalOpen","WildsFlying","WildsLanguageRevision"}) do p:GetAttributeChangedSignal(a):Connect(update) end
workspace:GetAttributeChangedSignal("WorldReady"):Connect(update)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
p.CharacterRemoving:Connect(function() resetKeys(); releaseFacing() end)
update()

-- Neutral-to-direction edges work for keyboard, controller and thumbstick.
do
 local lastDir,lastTap,down,nextDash=nil,0,false,0
 Run.RenderStepped:Connect(function()
  local c=p.Character
  local h=c and c:FindFirstChildOfClass("Humanoid")
  if not h or not c:GetAttribute("StrongBoots") or p:GetAttribute("WildsInventoryOpen") or UIS:GetFocusedTextBox() then
   lastDir=nil; down=false; return
  end
  local dir=h.MoveDirection
  if dir.Magnitude<.2 then down=false; return end
  if down or dir.Magnitude<.68 then return end
  down=true
  local now=os.clock()
  if lastDir and now>=nextDash and now-lastTap<=.32 and dir.Unit:Dot(lastDir)>.9 then
   remote:FireServer("dash",dir.Unit); nextDash=now+2; lastDir=nil
  else lastDir=dir.Unit; lastTap=now end
 end)
end

do
 local tags=game:GetService("CollectionService")
 local Models=require(RS:WaitForChild("ItemModels"))
 local Geo=require(RS:WaitForChild("FacetedGeometry"))
 local V,F=Vector3.new,CFrame.new
 local function draw(m)
  local at=m.PrimaryPart.Position
  local fruit=Models.make("primordial_fruit")
  fruit:ScaleTo(2.15); fruit:PivotTo(F(at))
  local tip=at+V(0,1.22,0)
  local height=m:GetAttribute("Ceiling")-tip.Y
  local n=math.clamp(math.ceil(height/4),2,10)
  for i=1,n do
   local t=i/n
   local point=at+V(.45*math.sin(t*5),1.22+height*t,.26*math.sin(t*9))
   local vine=Instance.new("Part")
   vine.Anchored=true; vine.CanCollide=false; vine.CanTouch=false; vine.CanQuery=false; vine.CastShadow=false
   vine.Size=V(.17,.19,(point-tip).Magnitude+.09); vine.CFrame=CFrame.lookAt((tip+point)/2,point)
   vine.Color=Color3.fromHex("567039"); vine.Material=Enum.Material.Wood; vine.Parent=fruit
   if i<=3 or i==n then
    local side=if i%2==0 then 1 else -1
    local edge=tip+V(1.35*side,.38,.42)
    local ridge=tip+V(.64*side,.52,.2)
    Geo.triangle(fruit,tip,ridge,edge,Color3.fromHex("96BF43"))
    Geo.triangle(fruit,tip,edge,tip+V(.74*side,-.17,.25),Color3.fromHex("4C953E"))
   end
   tip=point
  end
  local glow=Instance.new("PointLight")
  glow.Color=Color3.fromRGB(255,119,94); glow.Range=7; glow.Brightness=.42; glow.Parent=fruit.PrimaryPart
  fruit.Parent=m
  return fruit
 end
 local tracked={}
 local function track(m)
  if tracked[m] then return end
  local key="PickedFruit_"..m:GetAttribute("Site")
  local state={key=key}
  tracked[m]=state
  local function hide()
   if not p:GetAttribute(key) then return end
   local q=m:FindFirstChildWhichIsA("ProximityPrompt",true)
   if q then q.Enabled=false end
   if state.art then state.art:Destroy(); state.art=nil end
  end
  state.connection=p:GetAttributeChangedSignal(key):Connect(hide)
  hide()
 end
 tags:GetInstanceRemovedSignal("PrimordialFruit"):Connect(function(m)
  local s=tracked[m]; if not s then return end
  s.connection:Disconnect(); tracked[m]=nil
  if s.art then s.art:Destroy() end
 end)
 task.spawn(function()
  while true do
   local hr=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
   for m,s in pairs(tracked) do
    if hr and m.PrimaryPart and not p:GetAttribute(s.key) and (hr.Position-m.PrimaryPart.Position).Magnitude<150 then
     if not s.art then s.art=draw(m) end
    elseif s.art then s.art:Destroy(); s.art=nil end
   end
   task.wait(.35)
  end
 end)
 tags:GetInstanceAddedSignal("PrimordialFruit"):Connect(track)
 for _,m in ipairs(tags:GetTagged("PrimordialFruit")) do track(m) end
end

do
 local rise=Instance.new("TextButton")
 rise.Name="LeaveBed"; rise.AnchorPoint=Vector2.new(.5,.5); rise.Position=UDim2.fromScale(.5,.71)
 rise.Size=UDim2.fromOffset(112,42); rise.BackgroundColor3=UI.ink; rise.TextColor3=UI.cream
 rise.BorderSizePixel=0; rise.Font=UI.action; rise.TextSize=16; rise.Visible=false; rise.Parent=gui
 rise.Text=Language.text("Levantar")
 local function refresh()
  rise.Visible=p:GetAttribute("WildsSleeping")==true and ready()
  if rise.Visible then
   rise.Text=Language.text("Levantar")
  end
 end
 local function wake()
  if rise.Visible then remote:FireServer("wake") end
 end
 rise.Activated:Connect(wake)
 UIS.JumpRequest:Connect(wake)
 UIS.InputBegan:Connect(function(input,handled)
  if not handled and (input.KeyCode==Enum.KeyCode.Space or input.KeyCode==Enum.KeyCode.ButtonA) then wake() end
 end)
 for _,key in ipairs({"WildsSleeping","WildsMenuOpen","WildsInventoryOpen","WildsAchievementsOpen","WildsMapOpen","WildsTerminalOpen","WildsLanguageRevision","WildsSpawnReady","WildsFlying","WildsTransition"}) do
  p:GetAttributeChangedSignal(key):Connect(refresh)
 end
 refresh()
end
