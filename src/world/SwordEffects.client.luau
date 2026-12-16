local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local RS=game:GetService("ReplicatedStorage")
local Content=game:GetService("ContentProvider")
local G=require(RS:WaitForChild("FacetedGeometry"))
local Items=require(RS:WaitForChild("Items"))
local event=RS:WaitForChild("SurvivalEvent")
local player=Players.LocalPlayer
local folder=Instance.new("Folder"); folder.Name="LocalCombatFX"; folder.Parent=workspace
local arcs,impacts,seen,tinted={},{},{},{}
local sounds={}
local function sound(id,volume,pitch)
 local s=Instance.new("Sound"); s.SoundId=id; s.Volume=volume; s.PlaybackSpeed=pitch; s.Parent=game:GetService("SoundService")
 table.insert(sounds,s); return s
end
local swish=sound("rbxassetid://7118966167",.21,1.22)
-- Owner-selected Creator Store impact, shared across all confirmed hits.
local slimeImpact=sound("rbxassetid://139520673393967",.42,1.08)
local bodyImpact=sound("rbxassetid://139520673393967",.40,1.06)
local heavyImpact=sound("rbxassetid://139520673393967",.42,1.12)
task.spawn(function() pcall(function() Content:PreloadAsync(sounds) end) end)
local function play(s) s.TimePosition=0; s:Play() end
local function part(name,parent)
 local p=Instance.new("Part"); p.Name=name; p.Size=Vector3.new(.1,.1,.1); p.Anchored=true; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.CastShadow=false; p.Transparency=1; p.Parent=parent; return p
end
local function makeArc()
 local m=Instance.new("Folder"); m.Name="Sweep"; m.Parent=folder
 local entry={parts={},poses={},sizes={},inner={},frames={},active=false}
 local function point(t,inner)
  local angle=-.82+1.64*t
  local radius=1-(if inner then math.sin(math.pi*t)*.17 else 0)
  return Vector3.new(math.sin(angle)*radius,0,-math.cos(angle)*radius)*7.8
 end
 local function tri(a,b,c,inner)
  local t=G.triangle(m,a,b,c,if inner then Color3.fromRGB(191,214,164) else Color3.fromRGB(255,246,218))
  if t then for i=4,5 do local p=t[i]; p.Material=Enum.Material.Neon; p.Transparency=1; table.insert(entry.parts,p); table.insert(entry.poses,p.CFrame); table.insert(entry.sizes,p.Size); table.insert(entry.inner,inner) end end
 end
 for i=0,9 do local a,b=i/10,(i+1)/10
  tri(point(a,false),point(a,true),point(b,false),false); tri(point(b,false),point(a,true),point(b,true),true)
 end
 return entry
end
local function makeImpact()
 local node=part("Impact",folder)
 local bill=Instance.new("BillboardGui"); bill.Size=UDim2.fromOffset(88,36); bill.AlwaysOnTop=true; bill.Adornee=node; bill.MaxDistance=80; bill.Enabled=false; bill.Parent=node
 local label=Instance.new("TextLabel"); label.Size=UDim2.fromScale(1,1); label.BackgroundTransparency=1; label.TextColor3=Color3.fromRGB(255,236,193); label.TextStrokeTransparency=.08; label.Font=Enum.Font.GothamBold; label.TextSize=22; label.Parent=bill
 local emitter=Instance.new("ParticleEmitter"); emitter.Enabled=false; emitter.Rate=0; emitter.Texture="rbxasset://textures/particles/sparkles_main.dds"; emitter.Color=ColorSequence.new(Color3.fromRGB(255,238,183),Color3.fromRGB(226,120,66)); emitter.LightEmission=.75; emitter.Lifetime=NumberRange.new(.16,.35); emitter.Speed=NumberRange.new(8,16); emitter.SpreadAngle=Vector2.new(180,180); emitter.Drag=6; emitter.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.32),NumberSequenceKeypoint.new(1,0)}); emitter.Parent=node
 return {node=node,bill=bill,label=label,emitter=emitter,active=false}
end
-- Spread the one-time allocation over frames before the world is playable.
task.spawn(function()
 for i=1,5 do arcs[i]=makeArc(); task.wait() end
 for i=1,10 do impacts[i]=makeImpact(); task.wait() end
end)
local gui=Instance.new("ScreenGui"); gui.Name="CombatFeedback"; gui.ResetOnSpawn=false; gui.DisplayOrder=20; gui.Parent=player:WaitForChild("PlayerGui")
local marker=Instance.new("Frame"); marker.Size=UDim2.fromOffset(36,36); marker.AnchorPoint=Vector2.new(.5,.5); marker.Position=UDim2.fromScale(.5,.5); marker.BackgroundTransparency=1; marker.Visible=false; marker.Parent=gui
local marks={}
for i=0,3 do
 local p=Instance.new("Frame"); p.Size=UDim2.fromOffset(8,2); p.AnchorPoint=Vector2.new(.5,.5); local a=math.pi*.25+i*math.pi*.5; p.Position=UDim2.fromScale(.5+math.cos(a)*.31,.5+math.sin(a)*.31); p.Rotation=math.deg(a); p.BackgroundColor3=Color3.fromRGB(255,238,190); p.BorderSizePixel=0; p.Parent=marker; marks[i+1]=p
end
local markerAt=-10
local function free(list)
 for _,e in ipairs(list) do if not e.active then return e end end
end
local function slash(c,start,aim,side)
 local hr=c:FindFirstChild("HumanoidRootPart"); local camera=workspace.CurrentCamera
 if not hr or not camera or (hr.Position-camera.CFrame.Position).Magnitude>90 then return end
 local e=free(arcs); if not e then return end
 local flat=typeof(aim)=="Vector3" and Vector3.new(aim.X,0,aim.Z) or hr.CFrame.LookVector
 if flat.Magnitude<.01 then flat=hr.CFrame.LookVector end
 e.root=hr; e.start=start+.075; e.dir=flat.Unit; e.side=side or 1; e.localSwing=c==player.Character; e.active=true
 e.first=e.localSwing and (camera.CFrame.Position-hr.Position).Magnitude<5.5
 local held=c:FindFirstChild("WildsHeld"); local kind=held and held:GetAttribute("Kind"); local def=Items.Definitions[kind or ""]; local impact=def and def.impact or .12
 e.start=start+impact*.56; e.duration=if kind=="iron_daggers" then .10 elseif kind=="abissalite_sword" then .14 else .21
 e.scale=(if e.first then .35 else 1)*(if kind=="iron_daggers" then .55 else 1)
 for i,p in ipairs(e.parts) do p.Color=if kind=="abissalite_sword" then (if e.inner[i] then Color3.fromRGB(239,102,220) else Color3.fromRGB(103,222,255)) else (if e.inner[i] then Color3.fromRGB(191,214,164) else Color3.fromRGB(255,246,218)) end
 for i,p in ipairs(e.parts) do local size=e.sizes[i]*e.scale; p.Size=Vector3.new(math.max(.012,size.X),math.max(.001,size.Y),math.max(.001,size.Z)); p.Transparency=1 end
 if e.localSwing then play(swish) end
end
local function hitFeedback(at,amount,own,dead)
 local camera=workspace.CurrentCamera; if typeof(at)~="Vector3" or type(amount)~="number" or not camera or (camera.CFrame.Position-at).Magnitude>100 then return end
 local e=free(impacts); if not e then return end
 e.active=true; e.start=os.clock(); e.node.Position=at; e.bill.StudsOffsetWorldSpace=Vector3.new(0,1.2,0)
 e.label.Text="−"..string.format("%g",math.floor(amount*10+.5)/10); e.label.TextColor3=if dead then Color3.fromRGB(255,205,113) else Color3.fromRGB(255,245,223)
 e.label.TextTransparency=0; e.label.TextStrokeTransparency=.08; e.label.TextSize=if dead then 26 else 22; e.bill.Enabled=own
 e.emitter:Clear(); e.emitter:Emit(if dead then 15 else 8)
end
event.OnClientEvent:Connect(function(kind,hits,attackerId)
 if kind~="combatHits" or type(hits)~="table" then return end
 local own=attackerId==player.UserId; local killed=false; local primary=nil
 for _,h in ipairs(hits) do
  if h.dead then killed=true end
  if not primary or (h.dead and not primary.dead) or (h.dead==primary.dead and h.amount>primary.amount) then primary=h end
  hitFeedback(h.at,h.amount,own,h.dead)
 end
 if own and primary then
  -- One impact sound per confirmed sweep, even for multi-target damage. No extra kill chime.
  local impact=if primary.kind=="slime" then slimeImpact elseif killed then heavyImpact else bodyImpact
  impact.PlaybackSpeed=(if killed then .96 else 1.06)+math.random()*.10; play(impact)
  markerAt=os.clock()
  for _,p in ipairs(marks) do p.BackgroundColor3=if killed then Color3.fromRGB(255,194,91) else Color3.fromRGB(255,247,220) end
 end
end)
Run.RenderStepped:Connect(function()
 local now=workspace:GetServerTimeNow(); local clock=os.clock(); local camera=workspace.CurrentCamera
 for _,p in ipairs(Players:GetPlayers()) do
  local c=p.Character
  if c then
   local own=p==player
   local at=if own then c:GetAttribute("LocalSwordStart") else c:GetAttribute("WildsSwingAt")
   if type(at)=="number" and (own or c:GetAttribute("WildsSwingKind")=="sword") and now-at>=0 and now-at<.30 and seen[c]~=at then
    seen[c]=at
    local item=if own then c:GetAttribute("LocalSwordItem") else c:GetAttribute("WildsSwingItem")
    local held=c:FindFirstChild("WildsHeld"); local def=item and Items.Definitions[item]
    if not def or (held and held:GetAttribute("Kind")==def.model) then slash(c,at,if own then c:GetAttribute("LocalSwordAim") else c:GetAttribute("WildsSwingAim"),if own then c:GetAttribute("LocalSwordSide") else c:GetAttribute("WildsSwingSide")) end
   end
  end
 end
 for _,e in ipairs(arcs) do
  if not e.active then continue end
  local t=(now-e.start)/(e.duration or .21)
  if t>=1 or not e.root.Parent or not camera then e.active=false; for _,p in ipairs(e.parts) do p.Transparency=1 end; continue end
  local q=math.clamp(t,0,1)
  local basis
  if e.first then
   basis=camera.CFrame*CFrame.new(.35*e.side,-.14,-2.5)*CFrame.Angles(math.pi/2,0,(-.70+q*1.35)*e.side)
  else
   local at=e.root.Position+Vector3.new(0,.5,0)
   basis=CFrame.lookAt(at,at+e.dir)*CFrame.Angles(0,(-.21+q*.42)*e.side,-.12*e.side)
  end
  for i,p in ipairs(e.parts) do
   local cf=e.poses[i]; e.frames[i]=basis*CFrame.new(cf.Position*e.scale)*cf.Rotation
   p.Transparency=if t<0 then 1 else math.clamp((if e.inner[i] then .40 else .06)+q*q*.94,0,1)
  end
  workspace:BulkMoveTo(e.parts,e.frames,Enum.BulkMoveMode.FireCFrameChanged)
 end
 for _,e in ipairs(impacts) do
  if not e.active then continue end
  local t=clock-e.start
  if t>.65 then e.active=false; e.bill.Enabled=false; continue end
  e.bill.StudsOffsetWorldSpace=Vector3.new(0,1.2+t*3,0); e.label.TextTransparency=math.clamp((t-.25)/.40,0,1); e.label.TextStrokeTransparency=math.clamp(.08+(t-.25)/.40,0,1)
 end
 local age=clock-markerAt
 marker.Visible=age<.19 and not player:GetAttribute("WildsMenuOpen") and not player:GetAttribute("WildsInventoryOpen") and not player:GetAttribute("WildsAchievementsOpen")
 if marker.Visible then local size=22+14*math.max(0,1-age/.19); marker.Size=UDim2.fromOffset(size,size); for _,p in ipairs(marks) do p.BackgroundTransparency=math.clamp((age-.07)/.12,0,1) end end
 for ch in pairs(seen) do if not ch.Parent then seen[ch]=nil end end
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
