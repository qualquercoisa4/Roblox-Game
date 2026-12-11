local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local UIS=game:GetService("UserInputService")
local StarterGui=game:GetService("StarterGui")
local Tween=game:GetService("TweenService")
local Run=game:GetService("RunService")
local player=Players.LocalPlayer
local remote=RS:WaitForChild("SurvivalEvent")
local Items=require(RS:WaitForChild("Items"))
local Models=require(RS:WaitForChild("ItemModels"))
local slots=table.create(18,false)
local selected,revision=1,-1
local open=false
local source,split=false,false
local pending=false
local pointer
local suppressUntil=0
local gui=Instance.new("ScreenGui"); gui.Name="SurvivalHUD"; gui.ResetOnSpawn=false; gui.IgnoreGuiInset=true; gui.DisplayOrder=12; gui.Parent=player:WaitForChild("PlayerGui")
local C={base=Color3.fromRGB(27,36,30),slot=Color3.fromRGB(45,57,47),edge=Color3.fromRGB(89,107,84),gold=Color3.fromRGB(219,187,113),text=Color3.fromRGB(245,239,219),muted=Color3.fromRGB(170,185,165)}
local function corner(o,r)
 local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r); c.Parent=o
end
local function stroke(o,col,t)
 local s=Instance.new("UIStroke"); s.Color=col; s.Thickness=t or 1; s.Parent=o; return s
end
local function label(parent,txt,pos,size,font,color)
 local o=Instance.new("TextLabel"); o.BackgroundTransparency=1; o.Text=txt; o.Position=pos; o.Size=size
 o.TextColor3=color or C.text; o.Font=Enum.Font.GothamMedium; o.TextSize=font or 13; o.TextWrapped=true; o.Parent=parent
 return o
end
local function button(parent,txt,pos,size,color)
 local b=Instance.new("TextButton"); b.Text=txt; b.Position=pos; b.Size=size
 b.Font=Enum.Font.GothamBold; b.TextSize=13; b.TextColor3=C.text; b.BackgroundColor3=color or C.slot
 b.AutoButtonColor=true; b.Parent=parent; corner(b,8); stroke(b,C.edge,1); return b
end
local root=Instance.new("Frame")
root.AnchorPoint=Vector2.new(.5,1); root.Position=UDim2.new(.5,0,1,-12); root.Size=UDim2.new(if UIS.TouchEnabled then .78 else .83,0,0,54)
root.BackgroundTransparency=1; root.Parent=gui
local sizeLimit=Instance.new("UISizeConstraint"); sizeLimit.MaxSize=Vector2.new(640,60); sizeLimit.Parent=root
local bar=Instance.new("Frame"); bar.Size=UDim2.fromScale(1,1); bar.BackgroundColor3=C.base; bar.Parent=root; corner(bar,10); stroke(bar,C.edge,1)
local bag=Instance.new("Frame"); bag.AnchorPoint=Vector2.new(.5,1); bag.Position=UDim2.new(.5,0,0,-38); bag.Size=UDim2.new(1,0,0,134)
bag.BackgroundColor3=C.base; bag.Parent=root; bag.Visible=false; corner(bag,12); stroke(bag,C.edge,1)
local title=label(bag,"MOCHILA",UDim2.fromOffset(10,5),UDim2.new(.45,0,0,22),14)
title.TextXAlignment=Enum.TextXAlignment.Left
local count=label(bag,"0 / 9 espaços",UDim2.new(.47,0,0,5),UDim2.new(.46,-5,0,22),11,C.muted)
count.TextXAlignment=Enum.TextXAlignment.Right
local close=button(bag,"×",UDim2.new(1,-32,0,4),UDim2.fromOffset(27,25))
close.TextSize=20
local bagRow=Instance.new("Frame"); bagRow.Size=UDim2.new(1,0,0,49); bagRow.Position=UDim2.fromOffset(0,30); bagRow.BackgroundTransparency=1; bagRow.Parent=bag
local hint=label(bag,"Selecione um espaço e toque em outro, ou arraste.",UDim2.new(0,8,0,80),UDim2.new(1,-16,0,19),11,C.muted)
local divide=button(bag,"Dividir pilha",UDim2.new(0,8,0,103),UDim2.new(.48,-10,0,25))
local discard=button(bag,"Descartar",UDim2.new(.52,0,0,103),UDim2.new(.48,-8,0,25),Color3.fromRGB(103,62,48))
local bagButton=button(root,"MOCHILA  [E]",UDim2.new(1,-118,0,-31),UDim2.fromOffset(118,26))
local itemName=label(root,"",UDim2.new(0,0,0,-30),UDim2.new(1,-126,0,25),13)
itemName.TextXAlignment=Enum.TextXAlignment.Left
local notice=label(gui,"",UDim2.new(.15,0,.20,0),UDim2.new(.7,0,0,30),15,C.gold)
notice.TextStrokeTransparency=.45
local noticeSerial=0
local function showNotice(t)
 noticeSerial+=1; local n=noticeSerial; notice.Text=t
 task.delay(2.5,function() if noticeSerial==n then notice.Text="" end end)
end
local cells={}
local function fitIcon(view)
 local m=view:FindFirstChild("IconModel")
 local cam=view.CurrentCamera
 if not m or not cam then return end
 local lo=Vector3.new(math.huge,math.huge,math.huge)
 local hi=-lo
 for _,part in ipairs(m:GetDescendants()) do
  if part:IsA("BasePart") then
   local s=part.Size*.5
   for _,x in ipairs({-1,1}) do for _,y in ipairs({-1,1}) do for _,z in ipairs({-1,1}) do
    local p=part.CFrame:PointToWorldSpace(Vector3.new(x*s.X,y*s.Y,z*s.Z))
    lo=Vector3.new(math.min(lo.X,p.X),math.min(lo.Y,p.Y),math.min(lo.Z,p.Z))
    hi=Vector3.new(math.max(hi.X,p.X),math.max(hi.Y,p.Y),math.max(hi.Z,p.Z))
   end end end
  end
 end
 if lo.X==math.huge then return end
 local center=(lo+hi)*.5
 local size=hi-lo
 local aspect=math.clamp(view.AbsoluteSize.X/math.max(1,view.AbsoluteSize.Y),.35,3)
 local extent=math.max(size.Y,size.X/aspect)
 local d=extent/(2*math.tan(math.rad(cam.FieldOfView*.5)))*1.16+size.Z*.5
 cam.CFrame=CFrame.lookAt(center+Vector3.new(0,0,d),center)
end
local function renderModel(view,id)
 view:ClearAllChildren()
 if not id then return end
 local kind=Items.Definitions[id].model
 local m=Models.make(kind,true)
 m.Name="IconModel"
 -- Wide face toward the viewer, small yaw reveals thickness, diagonal silhouette.
 local rotation=if kind=="wood" then CFrame.Angles(math.rad(-12),math.rad(12),math.rad(31)) else CFrame.Angles(math.rad(-8),math.rad(18),math.rad(-34))
 m:PivotTo(rotation)
 m.Parent=view
 local cam=Instance.new("Camera"); cam.FieldOfView=34; cam.Parent=view; view.CurrentCamera=cam
 fitIcon(view)
end
for i=1,18 do
 local parent=if i<=9 then bar else bagRow
 local j=(i-1)%9
 local cell=Instance.new("TextButton"); cell.Name="Slot"..i; cell.Text=""; cell.AutoButtonColor=false
 cell.Position=UDim2.new(j/9,4,0,4); cell.Size=UDim2.new(1/9,-8,1,-8); cell.BackgroundColor3=C.slot
 cell.Parent=parent; corner(cell,6)
 local outline=stroke(cell,C.edge,1)
 local view=Instance.new("ViewportFrame"); view.Size=UDim2.new(1,-4,1,-5); view.Position=UDim2.fromOffset(2,2)
 view.BackgroundTransparency=1; view.Active=false; view.Ambient=Color3.fromRGB(213,211,198); view.LightColor=Color3.fromRGB(255,244,215); view.LightDirection=Vector3.new(-1,-1,-1)
 view.Parent=cell
 view:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() fitIcon(view) end)
 local keyLabel=label(cell,if i<=9 then tostring(i) else "",UDim2.fromOffset(3,1),UDim2.fromOffset(15,12),10,C.muted); keyLabel.TextXAlignment=Enum.TextXAlignment.Left; keyLabel.Active=false
 local qty=label(cell,"",UDim2.new(0,1,1,-17),UDim2.new(1,-4,0,16),11); qty.TextXAlignment=Enum.TextXAlignment.Right; qty.TextStrokeTransparency=.2; qty.Active=false
 cells[i]={cell=cell,outline=outline,view=view,qty=qty,id=nil}
end
local function setOpen(value)
 open=value; bag.Visible=open
 source=false; split=false; pointer=nil; bagButton.Text=if open then "FECHAR  [E]" else "MOCHILA  [E]"
end
local function refresh()
 local used=0
 for i,c in ipairs(cells) do
  local s=slots[i]
  if i>9 and s then used+=1 end
  local id=s and s.id or nil
  if id~=c.id then renderModel(c.view,id); c.id=id end
  c.qty.Text=if s and Items.Definitions[s.id].max>1 then tostring(s.n) else ""
  c.outline.Color=if source==i then Color3.fromRGB(249,221,153) elseif selected==i then C.gold else C.edge
  c.outline.Thickness=if source==i or selected==i then 2.4 else 1
  c.cell.BackgroundColor3=if selected==i then Color3.fromRGB(69,81,54) else C.slot
 end
 count.Text=used.." / 9 espaços"
 local s=slots[source or selected]
 itemName.Text=if s then Items.Definitions[s.id].name else ""
 hint.Text=if source then (if split then "Escolha o destino de meia pilha." else "Escolha outro espaço ou descarte.") else "Toque em um item e depois no destino, ou arraste."
 divide.BackgroundColor3=if split then Color3.fromRGB(110,105,65) else C.slot
end
local function ready() return workspace:GetAttribute("WorldReady")==true end
local function syncReady()
 gui.Enabled=ready()
 if gui.Enabled then remote:FireServer("sync") end
 refresh()
end
local function toggle() if ready() then setOpen(not open); refresh() end end
bagButton.Activated:Connect(toggle); close.Activated:Connect(toggle)
local function request(action,a,b)
 if pending or revision<0 then return end
 pending=true
 remote:FireServer(action,a,b,revision)
 task.delay(.7,function() if pending then pending=false; remote:FireServer("sync") end end)
end
local function move(a,b)
 if a~=b then request(if split then "split" else "move",a,b) end
 source=false; split=false; refresh()
end
divide.Activated:Connect(function()
 if source and slots[source] and slots[source].n>1 then split=not split; refresh() else showNotice("Selecione uma pilha com pelo menos 2 itens.") end
end)
discard.Activated:Connect(function()
 if source and not pending then
  pending=true; remote:FireServer("discard",source,revision)
  task.delay(.7,function() pending=false; remote:FireServer("sync") end)
  source=false; split=false; refresh()
 end
end)
local function point(input)
 if input.UserInputType==Enum.UserInputType.MouseButton1 then return UIS:GetMouseLocation() end
 return Vector2.new(input.Position.X,input.Position.Y)
end
local function inCell(pos)
 for i,c in ipairs(cells) do
  if i<=9 or open then
   local a,b=c.cell.AbsolutePosition,c.cell.AbsoluteSize
   if pos.X>=a.X and pos.X<=a.X+b.X and pos.Y>=a.Y and pos.Y<=a.Y+b.Y then return i end
  end
 end
end
local ghost=label(gui,"",UDim2.fromOffset(0,0),UDim2.fromOffset(125,31),12)
ghost.BackgroundTransparency=.15; ghost.BackgroundColor3=C.base; ghost.Visible=false; ghost.ZIndex=25; corner(ghost,6)
local function activate(i)
 if os.clock()<suppressUntil or not ready() or revision<0 then return end
 if not open then
  if i<=9 then remote:FireServer("select",i) end
 elseif source then
  if source==i then source=false; split=false; refresh() else move(source,i) end
 elseif slots[i] then source=i; refresh() end
end
for i,c in ipairs(cells) do
 c.cell.Activated:Connect(function() task.defer(activate,i) end)
 c.cell.InputBegan:Connect(function(input)
  if not open or not slots[i] or not ready() then return end
  if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
  if pointer then return end
  pointer={input=input,index=i,initial=point(input)}
 end)
end
UIS.InputChanged:Connect(function(input)
 if not pointer or not open or not slots[pointer.index] then return end
 if input~=pointer.input and not (pointer.input.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement) then return end
 local p=if input.UserInputType==Enum.UserInputType.MouseMovement then UIS:GetMouseLocation() else point(input)
 if (p-pointer.initial).Magnitude>9 then
  pointer.drag=true
  ghost.Text=Items.Definitions[slots[pointer.index].id].name
  ghost.Position=UDim2.fromOffset(p.X+8,p.Y+8); ghost.Visible=true
 end
end)
UIS.InputEnded:Connect(function(input)
 if not pointer then return end
 local mouse=pointer.input.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseButton1
 if input~=pointer.input and not mouse then return end
 local p=pointer; pointer=nil; ghost.Visible=false
 if not p.drag then return end
 suppressUntil=os.clock()+.20
 local dest=inCell(point(input))
 if dest and dest~=p.index and slots[p.index] then move(p.index,dest) end
end)
local function targetAt(screen)
 local cam=workspace.CurrentCamera
 if not cam then return nil end
 local ray=cam:ViewportPointToRay(screen.X,screen.Y)
 local params=RaycastParams.new(); params.FilterType=Enum.RaycastFilterType.Exclude; params.FilterDescendantsInstances=player.Character and {player.Character} or {}
 local hit=workspace:Raycast(ray.Origin,ray.Direction*90,params)
 local node=hit and hit.Instance
 while node and node~=workspace do
  if node:IsA("Model") and node.Name:sub(1,5)=="Tree_" then return node end
  node=node.Parent
 end
end
local lastSwing=-10
local function attack(target)
 if not ready() or open or os.clock()-lastSwing<.75 then return end
 if not slots[selected] or slots[selected].id~="starter_axe" then return end
 lastSwing=os.clock(); remote:FireServer("attack",target)
end
UIS.TouchTapInWorld:Connect(function(pos,processed)
 if not processed and not open and not inCell(pos) then attack(targetAt(pos)) end
end)
local keyMap={[Enum.KeyCode.One]=1,[Enum.KeyCode.Two]=2,[Enum.KeyCode.Three]=3,[Enum.KeyCode.Four]=4,[Enum.KeyCode.Five]=5,[Enum.KeyCode.Six]=6,[Enum.KeyCode.Seven]=7,[Enum.KeyCode.Eight]=8,[Enum.KeyCode.Nine]=9}
UIS.InputBegan:Connect(function(input,processed)
 if processed or UIS:GetFocusedTextBox() or not ready() then return end
 if input.KeyCode==Enum.KeyCode.E then toggle(); return end
 local slot=keyMap[input.KeyCode]
 if slot and not open then remote:FireServer("select",slot); return end
 if input.UserInputType==Enum.UserInputType.MouseButton1 and not open and not inCell(point(input)) then attack(targetAt(UIS:GetMouseLocation())) end
end)
remote.OnClientEvent:Connect(function(kind,a,b,c)
 if kind=="state" then
  if c>=revision then slots,selected,revision=a,b,c; pending=false; refresh() end
 elseif kind=="notice" then showNotice(a)
 elseif kind=="hit" and typeof(a)=="Instance" and a.Parent then
  local trunk=a:FindFirstChild("Trunk") or a.PrimaryPart
  if not trunk then return end
  local old=trunk:FindFirstChild("HitFeedback"); if old then old:Destroy() end
  local billboard=Instance.new("BillboardGui"); billboard.Name="HitFeedback"; billboard.Adornee=trunk
  billboard.Size=UDim2.fromOffset(110,26); billboard.StudsOffset=Vector3.new(0,1,0); billboard.AlwaysOnTop=true; billboard.Parent=trunk
  local l=label(billboard,if b>0 then tostring(b).."/10" else "DERRUBADA",UDim2.fromScale(0,0),UDim2.fromScale(1,1),16,C.gold)
  l.TextStrokeTransparency=.12
  local particles=Instance.new("ParticleEmitter")
  particles.Rate=0; particles.Lifetime=NumberRange.new(.2,.45); particles.Speed=NumberRange.new(4,9)
  particles.Color=ColorSequence.new(Color3.fromRGB(158,111,60),Color3.fromRGB(211,177,114))
  particles.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.22),NumberSequenceKeypoint.new(1,0)})
  particles.SpreadAngle=Vector2.new(140,140); particles.Acceleration=Vector3.new(0,-18,0)
  particles.Parent=trunk; particles:Emit(12)
  task.delay(.6,function() if particles.Parent then particles:Destroy() end end)
  task.delay(.9,function() if billboard.Parent then billboard:Destroy() end end)
 end
end)
-- Core scripts can re-enable Backpack after a character or appearance reload.
local function hideNative()
 pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack,false) end)
end
hideNative()
player.CharacterAdded:Connect(function() hideNative(); task.delay(.2,hideNative); task.delay(1,hideNative) end)
task.spawn(function()
 while gui.Parent do
  hideNative()
  task.wait(.5)
 end
end)
local assets=RS:WaitForChild("WildsAssetModels",10)
if assets then
 local function redraw()
  for _,c in ipairs(cells) do c.id=nil end
  refresh()
 end
 assets.ChildAdded:Connect(function() task.defer(redraw) end)
 redraw()
end
-- Overlay a authored chopping motion after the Animator writes its pose.
-- Supports legacy Motor6D and Avatar Joint Upgrade AnimationConstraint.
local previous={}
local function restore()
 for joint,pose in pairs(previous) do if joint.Parent then joint.Transform=pose end end
 table.clear(previous)
end
Run.PreAnimation:Connect(restore)
local function jointAt(c,names)
 for _,name in ipairs(names) do
  local j=c:FindFirstChild(name,true)
  if j and (j:IsA("Motor6D") or j:IsA("AnimationConstraint")) then return j end
 end
end
local cachedChar,joints
local function offset(j,x,y,z)
 if not j or not j.Parent then return end
 local old=j.Transform
 previous[j]=old
 j.Transform=CFrame.Angles(math.rad(x),math.rad(y),math.rad(z))*old
end
local function sample(t,frames)
 for i=2,#frames do
  local b=frames[i]
  if t<=b[1] then
   local a=frames[i-1]
   local q=math.clamp((t-a[1])/(b[1]-a[1]),0,1)
   q=q*q*(3-2*q)
   return a[2]:Lerp(b[2],q)
  end
 end
 return Vector3.zero
end
local function v(x,y,z) return Vector3.new(x,y,z) end
local arm={{0,v(0,0,0)},{.17,v(125,-22,25)},{.30,v(30,24,-26)},{.40,v(7,15,-12)},{.65,v(0,0,0)}}
local elbow={{0,v(0,0,0)},{.17,v(65,0,0)},{.30,v(8,0,0)},{.40,v(5,0,0)},{.65,v(0,0,0)}}
local waist={{0,v(0,0,0)},{.17,v(-7,-27,-8)},{.30,v(13,26,8)},{.40,v(8,14,3)},{.65,v(0,0,0)}}
Run.PreSimulation:Connect(function()
 local c=player.Character
 if not c then return end
 if cachedChar~=c or not joints or not joints.arm or not joints.arm.Parent then
  cachedChar=c; joints={arm=jointAt(c,{"RightShoulder","Right Shoulder"}),elbow=jointAt(c,{"RightElbow"}),waist=jointAt(c,{"Waist","RootJoint"})}
 end
 local start=c:GetAttribute("WildsSwingAt")
 if not start then return end
 local t=workspace:GetServerTimeNow()-start
 if t<0 or t>.65 then return end
 local a,b,d=sample(t,arm),sample(t,elbow),sample(t,waist)
 offset(joints.arm,a.X,a.Y,a.Z); offset(joints.elbow,b.X,b.Y,b.Z); offset(joints.waist,d.X,d.Y,d.Z)
end)
workspace:GetAttributeChangedSignal("WorldReady"):Connect(syncReady)
syncReady()
task.spawn(function()
 while revision<0 do
  if ready() then remote:FireServer("sync") end
  task.wait(1)
 end
end)
