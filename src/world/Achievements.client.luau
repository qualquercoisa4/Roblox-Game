local RS=game:GetService("ReplicatedStorage")
local UI=require(RS:WaitForChild("WildsUI"))
local Art=require(RS:WaitForChild("ShortcutArt"))
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local Tween=game:GetService("TweenService")
local GuiService=game:GetService("GuiService")
local Motion=require(RS:WaitForChild("InterfaceMotion"))
local player=Players.LocalPlayer
local event=RS:WaitForChild("AchievementEvent")
local Gems=require(RS:WaitForChild("GemRules"))
local Rules=require(RS:WaitForChild("AchievementRules"))
local HUD=require(RS:WaitForChild("HUDLayout"))
local Items=require(RS:WaitForChild("Items"))
local Models=require(RS:WaitForChild("ItemModels"))
local Language=require(RS:WaitForChild("Language"))
local C={bg=UI.ink,panel=UI.paper,edge=UI.edge,gold=UI.brass,text=UI.cream,muted=UI.muted,locked=UI.recess,active=Color3.fromRGB(98,80,47),done=UI.moss}
local gui=Instance.new("ScreenGui"); gui.Name="AchievementsHUD"; gui.ResetOnSpawn=false; gui.DisplayOrder=25; gui.Parent=player:WaitForChild("PlayerGui")
local function round(o,r) UI.square(o) end
local function stroke(o,col,width) local u=Instance.new("UIStroke"); u.Color=col; u.Thickness=width or 1; u.ApplyStrokeMode=Enum.ApplyStrokeMode.Border; u.Parent=o; return u end
local function frame(p,size,pos,color,z)
 local f=Instance.new("Frame"); f.Size=size; f.Position=pos; f.BackgroundColor3=color; f.BorderSizePixel=0; f.ZIndex=z or 1; f.Parent=p; return f
end
local function text(p,value,size,pos,font,z)
 local t=Instance.new("TextLabel"); t.Size=size; t.Position=pos; t.BackgroundTransparency=1; t.Text=value; t.TextSize=font; t.TextColor3=C.text; t.Font=UI.body; t.TextWrapped=true; t.ZIndex=z or 2; t.Parent=p; return t
end
local function button(p,value,size,pos,z)
 local t=Instance.new("TextButton"); t.Size=size; t.Position=pos; t.Text=value; t.TextColor3=C.text; t.TextSize=13; t.Font=UI.action; t.TextWrapped=true; t.BackgroundColor3=C.panel; t.BorderSizePixel=0; t.ZIndex=z or 3; t.Parent=p; round(t,6); return t
end
-- The header always opens the achievement tree; a separate arrow folds the tracker.
local expanded=not UIS.TouchEnabled
local tracker=frame(gui,UDim2.fromOffset(if expanded then 190 else 112,if expanded then 76 else 30),UDim2.new(1,-13,0,58),C.bg,3)
tracker.Name="ObjectiveTracker"; tracker.AnchorPoint=Vector2.new(1,0); tracker.BackgroundTransparency=.08; tracker.ClipsDescendants=true; round(tracker,5); UI.rule(tracker,UDim2.fromOffset(0,0),UDim2.new(1,0,0,2),UI.brass,4)
local openTree=button(tracker,"Objetivos",UDim2.new(1,-34,0,30),UDim2.fromOffset(0,0),5)
openTree.BackgroundTransparency=1; openTree.TextSize=11; openTree.TextColor3=C.gold; openTree.TextXAlignment=Enum.TextXAlignment.Center
Art.attach(openTree,"medal","inline",0,13)
local toggleTracker=button(tracker,if expanded then "−" else "+",UDim2.fromOffset(30,30),UDim2.new(1,-30,0,0),6)
toggleTracker.BackgroundTransparency=.5; toggleTracker.TextSize=18
local body=button(tracker,"",UDim2.new(1,0,0,46),UDim2.fromOffset(0,30),4); body.BackgroundTransparency=1
local objective=text(body,"Carregando conquistas...",UDim2.new(1,-14,0,14),UDim2.fromOffset(7,0),11,5); objective.Font=UI.action; objective.TextXAlignment=Enum.TextXAlignment.Left; objective.TextTruncate=Enum.TextTruncate.AtEnd; objective.TextWrapped=false
local goal=text(body,"",UDim2.new(1,-14,0,25),UDim2.fromOffset(7,14),10,5); goal.TextXAlignment=Enum.TextXAlignment.Left
local bar=frame(body,UDim2.new(1,-14,0,3),UDim2.fromOffset(7,40),C.locked,5); round(bar,2)
local fill=frame(bar,UDim2.fromScale(0,1),UDim2.fromScale(0,0),C.gold,6); round(fill,2)
local function layoutTracker()
 local size=gui.AbsoluteSize
 local h=HUD.metrics(size.X,size.Y,UIS.TouchEnabled,player:GetAttribute("WildsMapExpanded")~=false,expanded)
 tracker.Position=UDim2.new(1,-h.right,0,h.top+(player:GetAttribute("WildsMapHUDHeight") or 0))
 tracker.Size=UDim2.fromOffset(h.goalWidth,h.goalHeight)
 local header=if UIS.TouchEnabled then 23 else 30
 openTree.Size=UDim2.new(1,-28,0,header); toggleTracker.Size=UDim2.fromOffset(28,header)
 body.Position=UDim2.fromOffset(0,header); body.Size=UDim2.new(1,0,1,-header)
 objective.Position=UDim2.fromOffset(6,0); objective.Size=UDim2.new(1,-12,0,if UIS.TouchEnabled then 12 else 14)
 objective.TextSize=if UIS.TouchEnabled then 10 else 11
 goal.Position=UDim2.fromOffset(6,if UIS.TouchEnabled then 12 else 14)
 goal.Size=UDim2.new(1,-12,1,if UIS.TouchEnabled then -15 else -19)
 goal.TextSize=if UIS.TouchEnabled then 9 else 10; goal.TextTruncate=Enum.TextTruncate.AtEnd
 bar.Position=UDim2.new(0,6,1,-4); bar.Size=UDim2.new(1,-12,0,2)
 body.Visible=h.body; toggleTracker.Text=if h.body then "−" else "+"
end
local function setExpanded(value)
 expanded=value; player:SetAttribute("WildsObjectivesExpanded",value); layoutTracker()
end
toggleTracker.Activated:Connect(function() setExpanded(not expanded) end)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutTracker)
player:GetAttributeChangedSignal("WildsMapExpanded"):Connect(layoutTracker)
setExpanded(expanded)
local shade=frame(gui,UDim2.fromScale(1,1),UDim2.fromScale(0,0),Color3.fromRGB(10,14,10),10); shade.BackgroundTransparency=.2; shade.Active=true; shade.Visible=false
local panel=frame(shade,UDim2.fromScale(.94,.92),UDim2.fromScale(.5,.5),C.bg,11); panel.AnchorPoint=Vector2.new(.5,.5); round(panel,10); UI.binding(panel)
local max=Instance.new("UISizeConstraint"); max.MaxSize=Vector2.new(980,620); max.Parent=panel
local heading=text(panel,"Conquistas",UDim2.new(.48,0,0,32),UDim2.fromOffset(12,2),20,12); heading.TextXAlignment=Enum.TextXAlignment.Left; heading.Font=UI.title; heading.TextColor3=UI.brass; heading.TextSize=23
local total=text(panel,"0 / "..#Rules.nodes,UDim2.new(.24,0,0,30),UDim2.new(.46,0,0,4),12,12); total.TextColor3=C.gold
local close=button(panel,"×",UDim2.fromOffset(35,30),UDim2.new(1,-42,0,4),14); close.TextSize=22
local auto=button(panel,"Fixar próximo: Sim",UDim2.new(.48,-12,0,28),UDim2.fromOffset(12,36),14); auto.TextSize=11
local minus=button(panel,"−",UDim2.fromOffset(32,28),UDim2.new(1,-78,0,36),14); minus.TextSize=19
local plus=button(panel,"+",UDim2.fromOffset(32,28),UDim2.new(1,-42,0,36),14); plus.TextSize=19
local scroll=Instance.new("ScrollingFrame"); scroll.Name="AchievementTree"; scroll.Size=UDim2.new(.60,-14,1,-78); scroll.Position=UDim2.fromOffset(10,69); scroll.BackgroundColor3=UI.recess; scroll.BorderSizePixel=0; scroll.ScrollBarThickness=5; scroll.ScrollingDirection=Enum.ScrollingDirection.XY; scroll.CanvasSize=UDim2.fromOffset(690,480); scroll.ZIndex=12; scroll.Parent=panel; round(scroll,6)
local detail=frame(panel,UDim2.new(.40,-16,1,-78),UDim2.new(.60,4,0,69),C.panel,12); round(detail,6)
local detailName=text(detail,"Selecione uma conquista.",UDim2.new(1,-18,.22,0),UDim2.fromOffset(9,4),17,13); detailName.Font=UI.title; detailName.TextXAlignment=Enum.TextXAlignment.Left; detailName.TextColor3=UI.brass
local status=text(detail,"",UDim2.new(1,-18,.09,0),UDim2.new(0,9,.23,0),11,13); status.TextColor3=C.gold
local desc=text(detail,"",UDim2.new(1,-18,.20,0),UDim2.new(0,9,.33,0),12,13)
local requirement=text(detail,"",UDim2.new(1,-18,.22,0),UDim2.new(0,9,.53,0),11,13); requirement.Font=UI.action
for _,l in ipairs({desc,requirement,status}) do
 l.TextXAlignment=Enum.TextXAlignment.Left; l.TextScaled=true
 local cap=Instance.new("UITextSizeConstraint"); cap.MaxTextSize=if l==desc then 17 else 14; cap.Parent=l
end
detailName.TextSize=21; detailName.TextScaled=true
local limitName=Instance.new("UITextSizeConstraint"); limitName.MaxTextSize=24; limitName.Parent=detailName
requirement.TextColor3=C.muted
local progress=frame(detail,UDim2.new(1,-18,0,5),UDim2.new(0,9,.76,0),C.locked,13); round(progress,2)
local progressFill=frame(progress,UDim2.fromScale(0,1),UDim2.fromScale(0,0),C.gold,14); round(progressFill,2)
local pin=button(detail,"Fixar objetivo",UDim2.new(1,-18,.18,-4),UDim2.new(0,9,.81,0),14)
for _,b in ipairs({toggleTracker,close,auto,minus,plus,pin}) do Motion.button(b) end
local toast=frame(gui,UDim2.fromOffset(186,38),UDim2.fromOffset(12,if UIS.TouchEnabled then 112 else 81),C.bg,8); toast.AnchorPoint=Vector2.new(0,0); toast.Visible=false; round(toast,8); stroke(toast,C.gold,1.5)
local toastMax=Instance.new("UISizeConstraint"); toastMax.MinSize=Vector2.new(156,38); toastMax.MaxSize=Vector2.new(186,38); toastMax.Parent=toast
toast.ClipsDescendants=true
local toastRim=toast:FindFirstChildOfClass("UIStroke")
local toastTitle=text(toast,"Conquista concluída!",UDim2.new(1,-12,0,13),UDim2.fromOffset(6,3),10,9); toastTitle.TextColor3=C.gold
local toastName=text(toast,"",UDim2.new(1,-12,0,19),UDim2.fromOffset(6,16),11,9); toastName.Font=UI.action; toastName.TextTruncate=Enum.TextTruncate.AtEnd; toastName.TextWrapped=false
local sweep=frame(toast,UDim2.fromOffset(22,65),UDim2.fromOffset(-30,-12),C.gold,9); sweep.BackgroundTransparency=.73; sweep.Rotation=25
local glint=Instance.new("UIGradient")
glint.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.5,0),NumberSequenceKeypoint.new(1,1)})
glint.Parent=sweep
local badge=text(toast,"✓",UDim2.fromOffset(24,32),UDim2.fromOffset(5,3),20,10); badge.TextColor3=C.gold; badge.Font=UI.action
toastTitle.Position=UDim2.fromOffset(31,3); toastTitle.Size=UDim2.new(1,-36,0,13); toastTitle.TextXAlignment=Enum.TextXAlignment.Left
toastName.Position=UDim2.fromOffset(31,16); toastName.Size=UDim2.new(1,-36,0,19); toastName.TextXAlignment=Enum.TextXAlignment.Left
-- Ready-made Creator Store effects, unmodified pitch. No synthesized double beep.
-- Achievement audio selected by the project owner: 127039883737564.
-- Fallback: Pro Sound Effects, Synth Chime Single Synth Tone 3 (9119802009).
local SoundService=game:GetService("SoundService")
local ContentProvider=game:GetService("ContentProvider")
local function makeChime(id,volume)
 local sound=Instance.new("Sound")
 sound.Name="WildsAchievementChime"; sound.SoundId="rbxassetid://"..id
 sound.Volume=volume; sound.PlaybackSpeed=1; sound.Looped=false; sound.Parent=SoundService
 return sound
end
local achievementSound=makeChime("127039883737564",.22)
local fallbackSound=makeChime("9119802009",.16)
for _,sound in ipairs({achievementSound,fallbackSound}) do
 task.spawn(function() pcall(function() ContentProvider:PreloadAsync({sound}) end) end)
end
gui.Destroying:Connect(function() achievementSound:Destroy(); fallbackSound:Destroy() end)
local lastChime=-10
local function chime()
 local now=os.clock(); if now-lastChime<4 then return end
 local sound=if achievementSound.IsLoaded then achievementSound elseif fallbackSound.IsLoaded then fallbackSound else nil
 if not sound then return end
 lastChime=now
 if achievementSound.IsPlaying then achievementSound:Stop() end
 if fallbackSound.IsPlaying then fallbackSound:Stop() end
 sound.TimePosition=0; sound:Play()
end
local state,selected,zoom=nil,"tree",.65
local maxX,maxY=0,0
for _,n in ipairs(Rules.nodes) do maxX=math.max(maxX,n.x); maxY=math.max(maxY,n.y) end
local nodes,lines={},{}
local made=false
local done={}
local serial=0
local queue={}
local showing=false
-- Keep the current reward at the head of the queue until it has actually
-- been shown. Closing a menu can resume it without replaying its chime.
local function toastNext()
 local blocked=shade.Visible or player:GetAttribute("WildsMapOpen") or player:GetAttribute("WildsInventoryOpen")
  or player:GetAttribute("WildsMenuOpen") or player:GetAttribute("WildsTransition") or player:GetAttribute("WildsTerminalOpen")
  or not workspace:GetAttribute("WorldReady") or not player:GetAttribute("WildsSpawnReady")
 if blocked then
  if showing then serial+=1; showing=false; toast.Visible=false end
  return
 end
 if showing or #queue==0 or not toast.Parent then return end
 showing=true; serial+=1
 local ticket=serial
 local reward=queue[1]
 local y=if UIS.TouchEnabled then 112 else 81
 toastName.Text=Rules.byId[reward.id].name
 toast.Position=UDim2.fromOffset(-192,y); toast.BackgroundTransparency=.05
 badge.Rotation=-24; badge.TextTransparency=.6
 sweep.Visible=not GuiService.ReducedMotionEnabled; sweep.Position=UDim2.fromOffset(-36,-12)
 toast.Visible=true
 Motion.tween(toast,.29,{Position=UDim2.fromOffset(12,y)})
 Motion.tween(badge,.43,{Rotation=0,TextTransparency=0})
 if sweep.Visible then
  Tween:Create(sweep,TweenInfo.new(.58,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,0,false,.12),{Position=UDim2.fromOffset(212,-12)}):Play()
 end
 if toastRim then toastRim.Thickness=3; Motion.tween(toastRim,.55,{Thickness=1.5}) end
 if not reward.played then reward.played=true; chime() end
 task.delay(1.65,function()
  if ticket~=serial or not toast.Parent or GuiService.ReducedMotionEnabled then return end
  Tween:Create(toast,TweenInfo.new(.22,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=UDim2.fromOffset(-192,y)}):Play()
 end)
 task.delay(1.93,function()
  if ticket~=serial or not toast.Parent then return end
  toast.Visible=false; showing=false; table.remove(queue,1); toastNext()
 end)
end
local function progressBar(target)
 local current,last
 return function(n)
  local amount=if not n then 0 elseif done[n.id] then 1 else math.clamp((state.progress[n.id] or 0)/n.target,0,1)
  if n==current and amount==last then return end
  if n~=current then target.Size=UDim2.fromScale(0,1) end
  current,last=n,amount
  Motion.tween(target,.3,{Size=UDim2.fromScale(amount,1)})
 end
end
local trackProgress=progressBar(fill)
local detailProgress=progressBar(progressFill)
local function goalText(n)
 local amount=if done[n.id] then n.target else math.min(n.target,(state and state.progress[n.id]) or 0)
 return Language.text(n.goal).." ("..tostring(amount).."/"..n.target..")"
end
-- Dynamic compound strings are explicitly localized; do not feed translated text into Language.bind.
goal:SetAttribute("WildsNoTranslate",true); requirement:SetAttribute("WildsNoTranslate",true)
player:GetAttributeChangedSignal("WildsMapHUDHeight"):Connect(layoutTracker); layoutTracker()
local function updateTracker()
 local n=state and Rules.byId[state.pinned]
 trackProgress(n)
 if not state then objective.Text="Carregando conquistas..."; goal.Text=""; bar.Visible=false
 elseif n then objective.Text=n.name; goal.Text=goalText(n); bar.Visible=true
 else objective.Text="Nenhum objetivo fixado."; goal.Text=Language.text("Clique para escolher um."); bar.Visible=false end
 tracker.Visible=not workspace:GetAttribute("WildsFreeWorld") and not player:GetAttribute("WildsTerminalOpen") and workspace:GetAttribute("WorldReady")==true and player:GetAttribute("WildsSpawnReady")==true and not player:GetAttribute("WildsMenuOpen") and not player:GetAttribute("WildsTransition") and not player:GetAttribute("WildsInventoryOpen") and not shade.Visible and not player:GetAttribute("WildsMapOpen")
end
local function icon(parent,n)
 local view=Instance.new("ViewportFrame"); view.Size=UDim2.new(1,-10,1,-10); view.Position=UDim2.fromOffset(5,5); view.BackgroundTransparency=1; view.ZIndex=parent.ZIndex+1; view.Active=false; view.Ambient=Color3.fromRGB(207,207,194); view.LightColor=Color3.fromRGB(255,241,210); view.LightDirection=Vector3.new(-1,-1,-1); view.Parent=parent
 local def=Items.Definitions[n.icon]; if not def then return end
 local ok,model=pcall(Models.make,def.model,true)
 if not ok or not model then return end
 model:PivotTo(CFrame.Angles(math.rad(-12),math.rad(24),math.rad(-19))); model.Parent=view
 local cf,size=model:GetBoundingBox(); local cam=Instance.new("Camera"); cam.FieldOfView=35; cam.CFrame=CFrame.lookAt(cf.Position+Vector3.new(0,0,math.max(size.X,size.Y,size.Z)*2.05+.15),cf.Position); cam.Parent=view; view.CurrentCamera=cam
end
local function drawDetail()
 local n=Rules.byId[selected]; if not n or not state or not Rules.revealed(n,done) then detailName.Text="Selecione uma conquista."; desc.Text=""; status.Text=""; requirement.Text=""; detailProgress(nil); pin.Active=false; pin.Visible=false; return end
 pin.Visible=true
 local unlocked=Rules.unlocked(n,done); local completed=done[n.id]==true
 detailName.Text=n.name; desc.Text=n.description
 status.Text=Language.text(if completed then "Concluída" elseif unlocked then "Em andamento" else "Bloqueada").."  ·  "..n.level.."/10  ·  "..Gems.value(n,workspace:GetAttribute("WildsDifficulty")).." "..Language.text("gemas")
 status.TextScaled=true
 status.TextColor3=if completed then Color3.fromRGB(174,218,132) elseif unlocked then C.gold else C.muted
 local missing={}; if not unlocked and not completed then for _,id in ipairs(n.parents) do if not done[id] then table.insert(missing,Language.text(Rules.byId[id].name)) end end end
 requirement.Text=(if n.journal then "" else goalText(n))..(if #missing>0 then "\n"..Language.text("Pré-requisitos")..": "..table.concat(missing,", ") else "")
 detailProgress(n)
 pin.Text=if state.pinned==n.id then "Desfixar objetivo" else "Fixar objetivo"
 pin.Active=unlocked and not completed; pin.AutoButtonColor=pin.Active; pin.BackgroundColor3=if pin.Active then C.active else C.locked
end
local journal=false
local switch=button(panel,"Coleções",UDim2.new(.26,-6,0,28),UDim2.new(.49,0,0,36),14)
switch.BackgroundColor3=UI.moss
local function onPage(n)
 return (n.journal==true)==journal and Rules.revealed(n,done)
end
local function refresh()
 done=state and Rules.completed(state) or {}
 local count=0; for _,n in ipairs(Rules.nodes) do if done[n.id] then count+=1 end end
 local revealed=0; for _,n in ipairs(Rules.nodes) do if Rules.revealed(n,done) then revealed+=1 end end
 total.Text=count.." / "..revealed
 switch.Text=if journal then "Jornada" else "Coleções"
 if not Rules.byId[selected] or not onPage(Rules.byId[selected]) then
  selected=nil
  for _,n in ipairs(Rules.nodes) do if onPage(n) then selected=n.id; break end end
 end
 auto.Text=if not state or state.auto then "Fixar próximo: Sim" else "Fixar próximo: Não"
 for id,v in pairs(nodes) do
  local n=Rules.byId[id]
  v.button.Visible=onPage(n)
  if v.button.Visible and not v.iconBuilt then icon(v.button,n); v.iconBuilt=true end
  v.button.BackgroundColor3=if done[id] then C.done elseif Rules.unlocked(n,done) then C.active else C.locked
  v.outline.Color=if id==selected then C.gold elseif done[id] then Color3.fromRGB(140,174,100) else C.edge
  local chosen=id==selected
  if chosen~=v.chosen then
   v.chosen=chosen
   if chosen then v.outline.Thickness=4 end
   Motion.tween(v.outline,.23,{Thickness=if chosen then 2.5 else 1})
  end
  v.mark.Text=if done[id] then "✓" elseif state and state.pinned==id then "◆" else ""
 end
 for _,l in ipairs(lines) do l.frame.Visible=not journal and Rules.revealed(Rules.byId[l.parent],done) and Rules.revealed(Rules.byId[l.child],done); l.frame.BackgroundColor3=if done[l.parent] then C.gold else C.edge end
 drawDetail(); updateTracker()
end
local function layout()
 if journal then
  local step=math.floor(74*zoom)
  local cols=math.max(1,math.floor((scroll.AbsoluteSize.X-20)/step))
  local count=0
  for _,n in ipairs(Rules.nodes) do
   if onPage(n) then
    local b=nodes[n.id].button
    b.Position=UDim2.fromOffset(10+(count%cols)*step,10+math.floor(count/cols)*step)
    b.Size=UDim2.fromOffset(step-7,step-7); count+=1
   end
  end
  scroll.CanvasSize=UDim2.fromOffset(0,20+math.ceil(count/cols)*step)
  return
 end
 local step=90*zoom; local side=57*zoom; local margin=16
 local function center(n) return margin+n.x*step+side/2,margin+n.y*step+side/2 end
 local visibleX,visibleY=0,0; for _,n in ipairs(Rules.nodes) do if onPage(n) then visibleX=math.max(visibleX,n.x); visibleY=math.max(visibleY,n.y) end end
 scroll.CanvasSize=UDim2.fromOffset(margin*2+visibleX*step+side,margin*2+visibleY*step+side)
 for id,v in pairs(nodes) do local x,y=center(Rules.byId[id]); v.button.Size=UDim2.fromOffset(side,side); v.button.Position=UDim2.fromOffset(x-side/2,y-side/2) end
 for _,l in ipairs(lines) do
  local a,b=Rules.byId[l.parent],Rules.byId[l.child]
  local x1,y1=center(a); local x2,y2=center(b); local mid=(x1+x2)/2; local width=math.max(1,2*zoom)
  if l.segment==1 then l.frame.Position=UDim2.fromOffset(math.min(x1,mid),y1-width/2); l.frame.Size=UDim2.fromOffset(math.abs(mid-x1)+width,width)
  elseif l.segment==2 then l.frame.Position=UDim2.fromOffset(mid-width/2,math.min(y1,y2)); l.frame.Size=UDim2.fromOffset(width,math.abs(y2-y1)+width)
  else l.frame.Position=UDim2.fromOffset(math.min(mid,x2),y2-width/2); l.frame.Size=UDim2.fromOffset(math.abs(x2-mid)+width,width) end
 end
end
local function build()
 if made then return end; made=true
 for _,n in ipairs(Rules.nodes) do if n.journal then continue end; local parents=table.clone(n.parents); for _,id in ipairs(n.anyParents or {}) do table.insert(parents,id) end; for _,parent in ipairs(parents) do for i=1,3 do local f=frame(scroll,UDim2.fromOffset(0,0),UDim2.fromOffset(0,0),C.edge,13); table.insert(lines,{frame=f,parent=parent,child=n.id,segment=i}) end end end
 for _,n in ipairs(Rules.nodes) do
  local b=button(scroll,"",UDim2.fromOffset(57,57),UDim2.fromOffset(0,0),14)
  local rim=stroke(b,C.edge,1); rim.ApplyStrokeMode=Enum.ApplyStrokeMode.Border; b.Visible=false
  local mark=text(b,"",UDim2.fromOffset(18,18),UDim2.new(1,-20,0,0),13,16); mark.TextColor3=C.gold
  nodes[n.id]={button=b,outline=rim,mark=mark,chosen=false}
  b.Activated:Connect(function() if Rules.revealed(n,done) then selected=n.id; refresh() end end)
 end
 layout()
end
local function setOpen(value)
 if value and (workspace:GetAttribute("WildsFreeWorld") or player:GetAttribute("WildsTerminalOpen") or not state or player:GetAttribute("WildsMapOpen") or player:GetAttribute("WildsInventoryOpen") or player:GetAttribute("WildsMenuOpen") or not workspace:GetAttribute("WorldReady") or player:GetAttribute("WildsTransition")) then return end
 shade.Visible=value; gui.DisplayOrder=if value then 32 else 25; player:SetAttribute("WildsAchievementsOpen",value)
 if value then
  shade.BackgroundTransparency=.78
  Motion.tween(shade,.18,{BackgroundTransparency=.2})
  Motion.enter(panel)
  selected=state.pinned or selected; journal=Rules.byId[selected]~=nil and Rules.byId[selected].journal==true; build()
  local size=scroll.AbsoluteWindowSize
  local vx,vy=0,0; for _,n in ipairs(Rules.nodes) do if onPage(n) then vx=math.max(vx,n.x); vy=math.max(vy,n.y) end end
  zoom=math.clamp(math.min((size.X-32)/(vx*90+57),(size.Y-32)/(vy*90+57)),.58,1)
  if journal then zoom=1 end
  refresh(); layout()
  local n=Rules.byId[selected]
  if journal and n then scroll.CanvasPosition=Vector2.new(0,math.max(0,nodes[selected].button.Position.Y.Offset-20))
  elseif n then scroll.CanvasPosition=Vector2.new(math.max(0,16+n.x*90*zoom-scroll.AbsoluteWindowSize.X/2),math.max(0,16+n.y*90*zoom-scroll.AbsoluteWindowSize.Y/2)) end
 end
 updateTracker(); toastNext()
end
switch.Activated:Connect(function()
 journal=not journal; zoom=if journal then 1 else .7
 refresh(); layout(); scroll.CanvasPosition=Vector2.zero
end)
openTree.Activated:Connect(function() setOpen(true) end)
body.Activated:Connect(function() setOpen(true) end)
close.Activated:Connect(function() setOpen(false) end)
pin.Activated:Connect(function() if state and pin.Active then event:FireServer("pin",if state.pinned==selected then false else selected) end end)
auto.Activated:Connect(function() if state then event:FireServer("auto",not state.auto) end end)
local function changeZoom(delta) zoom=math.clamp(zoom+delta,.45,1.4); layout() end
minus.Activated:Connect(function() changeZoom(-.15) end); plus.Activated:Connect(function() changeZoom(.15) end)
UIS.InputBegan:Connect(function(input,processed)
 if processed or UIS:GetFocusedTextBox() then return end
 if input.KeyCode==Enum.KeyCode.J then setOpen(not shade.Visible) end
end)
event.OnClientEvent:Connect(function(data,new)
 if type(data)~="table" or type(data.progress)~="table" then return end
 state=data; refresh(); if made then layout() end
 if type(new)=="table" then for _,id in ipairs(new) do if Rules.byId[id] then table.insert(queue,{id=id}) end end; toastNext() end
end)
local function visibility()
 if shade.Visible and (player:GetAttribute("WildsMapOpen") or player:GetAttribute("WildsInventoryOpen") or player:GetAttribute("WildsMenuOpen") or player:GetAttribute("WildsTransition") or not workspace:GetAttribute("WorldReady")) then setOpen(false) end
 updateTracker()
 toastNext()
end
workspace:GetAttributeChangedSignal("WorldReady"):Connect(visibility)
player:GetAttributeChangedSignal("WildsSpawnReady"):Connect(visibility)
player:GetAttributeChangedSignal("WildsMenuOpen"):Connect(visibility)
player:GetAttributeChangedSignal("WildsInventoryOpen"):Connect(visibility)
player:GetAttributeChangedSignal("WildsTransition"):Connect(visibility)
player:GetAttributeChangedSignal("WildsMapOpen"):Connect(visibility)
player:GetAttributeChangedSignal("WildsTerminalOpen"):Connect(visibility)
workspace:GetAttributeChangedSignal("WildsFreeWorld"):Connect(visibility)
-- Changing language re-renders dynamic goal strings through a lightweight local change signal.
Language.bind(gui)
player:GetAttributeChangedSignal("WildsLanguageRevision"):Connect(refresh)
player:GetPropertyChangedSignal("LocaleId"):Connect(refresh)
scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() if made and journal then layout() end end)
local function responsive()
 local narrow=panel.AbsoluteSize.X<500 and panel.AbsoluteSize.Y>panel.AbsoluteSize.X
 if narrow then
  scroll.Size=UDim2.new(1,-20,.53,-35); scroll.Position=UDim2.fromOffset(10,69)
  detail.Size=UDim2.new(1,-20,.47,-42); detail.Position=UDim2.new(0,10,.53,40)
 else
  scroll.Size=UDim2.new(.60,-14,1,-78); scroll.Position=UDim2.fromOffset(10,69)
  detail.Size=UDim2.new(.40,-16,1,-78); detail.Position=UDim2.new(.60,4,0,69)
 end
end
panel:GetPropertyChangedSignal("AbsoluteSize"):Connect(responsive); responsive()
-- Desktop drag on the tree background; touch uses native ScrollingFrame gestures.
local dragging,lastMouse=false,nil
scroll.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 then dragging=true; lastMouse=UIS:GetMouseLocation() end end)
UIS.InputChanged:Connect(function(input) if dragging and shade.Visible and input.UserInputType==Enum.UserInputType.MouseMovement then local p=UIS:GetMouseLocation(); scroll.CanvasPosition-=p-lastMouse; lastMouse=p end end)
UIS.InputEnded:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false; lastMouse=nil end end)
updateTracker()
task.spawn(function() while not state do if workspace:GetAttribute("WorldReady")==true then event:FireServer("sync") end; task.wait(1) end end)

-- The tracker already follows the minimap on both touch and desktop.
do
 local tags=game:GetService("CollectionService")
 local Cycle=require(RS:WaitForChild("WorldCycle"))
 local plate=frame(gui,UDim2.fromOffset(94,26),UDim2.new(),C.bg,3)
 plate.Name="ClockReadout"; plate.AnchorPoint=Vector2.new(1,0); plate.Visible=false
 UI.rule(plate,UDim2.fromOffset(0,0),UDim2.new(0,3,1,0),UI.brass,4)
 local dawn=UI.vitalIcon(plate,"dawn"); local moon=UI.vitalIcon(plate,"moon")
 for _,symbol in ipairs({dawn,moon}) do symbol.Position=UDim2.new(0,9,.5,0) end
 local digits=text(plate,"",UDim2.fromOffset(60,26),UDim2.fromOffset(29,0),17,5)
 digits.TextColor3=UI.brass; digits.Font=UI.action
 local function updateTime()
  local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  local elapsed=workspace:GetAttribute("WildsElapsed") or 0
  local hour=Cycle.hour(elapsed)
  local near=false
  if root then
   for _,clock in ipairs(tags:GetTagged("WildsClock")) do
    local origin=clock:GetAttribute("BuildOrigin")
    if not origin or (origin-root.Position).Magnitude>64 then continue end
    if (origin-root.Position).Magnitude<=32 then near=true end
    local pivot=CFrame.new(origin)*CFrame.Angles(0,clock:GetAttribute("BuildAngle"),0)
    for i,name in ipairs({"Hour","Minute"}) do
     local hand=clock:FindFirstChild(name)
     if hand then
      local angle=-2*math.pi*hour/(if i==1 then 12 else 1)
      hand.CFrame=pivot*CFrame.new(0,6.28,(.283+.009*i)*4)*CFrame.Angles(0,0,angle)*CFrame.new(0,hand.Size.Y/2,0)
     end
    end
   end
  end
  plate.Visible=near and (tracker.Visible or (workspace:GetAttribute("WildsFreeWorld")==true and player:GetAttribute("WildsSpawnReady")==true
   and not player:GetAttribute("WildsMenuOpen") and not player:GetAttribute("WildsInventoryOpen") and not player:GetAttribute("WildsMapOpen")
   and not player:GetAttribute("WildsTerminalOpen") and not player:GetAttribute("WildsTransition")))
  if not plate.Visible then return end
  plate.Position=tracker.Position+UDim2.fromOffset(0,if tracker.Visible then tracker.Size.Y.Offset+4 else 0)
  local minutes=math.floor(hour*60+1e-6)%1440
  digits.Text=string.format("%02d:%02d",math.floor(minutes/60),minutes%60)
  moon.Visible=Cycle.night(elapsed); dawn.Visible=not moon.Visible
 end
 task.spawn(function() while gui.Parent do updateTime(); task.wait(.5) end end)
end
