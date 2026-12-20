local RS=game:GetService("ReplicatedStorage")
local UI=require(RS:WaitForChild("WildsUI"))
local Art=require(RS:WaitForChild("ShortcutArt"))
local player=game:GetService("Players").LocalPlayer
local guiService=game:GetService("GuiService")
local Run=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local remote=RS:WaitForChild("WildsAccount")
local L=require(RS:WaitForChild("Language"))
local SFX=require(RS:WaitForChild("WildsSFX"))
local collection=RS:FindFirstChild("LobbyCollection")
local lobby=collection and require(collection)
local gui=Instance.new("ScreenGui")
gui.Name="GemWallet"
gui.ResetOnSpawn=false
gui.DisplayOrder=if lobby then 0 else 18
gui.Parent=player:WaitForChild("PlayerGui")
local mint=Color3.fromRGB(158,216,176)
local function plaque(w,h,x,y)
 local f=Instance.new("TextLabel")
 f.AnchorPoint=Vector2.new(.5,0)
 f.Position=UDim2.new(x,0,y,if y==0 then 10 else 0)
 f.Size=UDim2.fromOffset(w,h)
 f.BackgroundColor3=UI.ink
 f.BackgroundTransparency=.06
 f.TextColor3=mint
 f.TextSize=16
 f.Font=UI.action
 f.Text=""
 f.Parent=gui
 UI.square(f)
 local rim=Instance.new("UIStroke"); rim.ApplyStrokeMode=Enum.ApplyStrokeMode.Border; rim.Color=UI.edge; rim.Parent=f
 return f
end
local function emerald(parent,size)
 local gem=Instance.new("Frame")
 gem.AnchorPoint=Vector2.new(.5,.5)
 gem.Size=UDim2.fromOffset(size,size)
 gem.BorderSizePixel=0
 gem.Rotation=45
 gem.BackgroundColor3=Color3.new(1,1,1)
 gem.Parent=parent
 -- Diamond silhouette stays sharp, matching the faceted world.
 local shine=Instance.new("UIGradient")
 shine.Color=ColorSequence.new({
  ColorSequenceKeypoint.new(0,Color3.fromRGB(219,255,222)),
  ColorSequenceKeypoint.new(.28,mint),
  ColorSequenceKeypoint.new(.29,Color3.fromRGB(25,228,144)),
  ColorSequenceKeypoint.new(.72,Color3.fromRGB(5,167,111)),
  ColorSequenceKeypoint.new(.73,Color3.fromRGB(2,112,85)),
  ColorSequenceKeypoint.new(1,Color3.fromRGB(7,66,66))})
 shine.Rotation=40; shine.Parent=gem
 local cut=Instance.new("Frame"); cut.Size=UDim2.fromScale(.56,.56); cut.Position=UDim2.fromScale(.22,.22)
 cut.BackgroundColor3=Color3.fromRGB(70,255,162); cut.BorderSizePixel=0; cut.Parent=gem
 cut.Rotation=0
 return gem
end
local counter=plaque(108,34,.5,0)
counter.Text="…"
if lobby then
 counter.BackgroundTransparency=1; counter.TextStrokeColor3=UI.ink; counter.TextStrokeTransparency=.08
 counter.Font=Enum.Font.SourceSansBold; counter.TextSize=20
 local rim=counter:FindFirstChildOfClass("UIStroke"); if rim then rim.Enabled=false end
end
local pad=Instance.new("UIPadding"); pad.PaddingLeft=UDim.new(0,26); pad.Parent=counter
local icon=Art.icon(counter,"gem",counter.ZIndex+1); icon.Size=UDim2.fromOffset(28,28); icon.AnchorPoint=Vector2.new(.5,.5); icon.Position=UDim2.new(0,-7,.5,0)
local scale=Instance.new("UIScale"); scale.Parent=counter
local banner=plaque(246,60,.5,.31); banner.Visible=false
local rewardVisible=false
local function layout()
 if lobby then
  counter.AnchorPoint=Vector2.new(0,0)
  counter.Position=UDim2.fromOffset(14,16)
  counter.Visible=not player:GetAttribute("WildsLobbyModal")
 else
  counter.Visible=rewardVisible and workspace:GetAttribute("WildsFreeWorld")~=true
 end
end
player:GetAttributeChangedSignal("WildsLobbyModal"):Connect(layout)
workspace:GetAttributeChangedSignal("WildsFreeWorld"):Connect(layout)
layout()
local function flight(amount,total,pending)
 rewardVisible=true
 layout()
 local reduced=guiService.ReducedMotionEnabled
 local count=if reduced then 1 else math.clamp(math.ceil(math.sqrt(amount)*1.6),3,24)
 counter.Text=tostring(total-amount)
 banner.Text=L.text(if pending then "Recompensas pendentes!" else "Conquista recompensada!").."\n+"..amount.." "..L.text("gemas")
 banner.Visible=true
 SFX.play("discover")
 task.wait(if pending then 1.05 else .45)
 local chips={}
 for i=1,count do
  local chip=emerald(gui,14+i%4); chip.Visible=false
  chips[i]=chip
 end
 local started=os.clock()
 local arrived=0
 while arrived<count do
  Run.RenderStepped:Wait()
  local t=os.clock()-started
  local dest=icon.AbsolutePosition+icon.AbsoluteSize/2-gui.AbsolutePosition
  local origin=banner.AbsolutePosition+banner.AbsoluteSize*Vector2.new(.5,1)-gui.AbsolutePosition
  for i=arrived+1,count do
   local u=math.min(1,(t-(i-1)*.054)/.66)
   if u<0 then break end
   local chip=chips[i]
   if u==1 then
    chip:Destroy()
    arrived=i
    counter.Text=tostring(total-amount+math.floor(amount*i/count))
    if i%3==1 or i==count then
     SFX.play("gem"..math.ceil(i/count*5))
     if not reduced then scale.Scale=1.12; Tween:Create(scale,TweenInfo.new(.15),{Scale=1}):Play() end
    end
   elseif not reduced then
    local side=if math.floor((i-1)/4)%2==0 then 1 else -1
    local arc=math.sin(u*math.pi)
    local pos=origin:Lerp(dest,u*u)+Vector2.new(side*(52+i%4*14),44+i%3*7)*arc
    chip.Visible=true; chip.Position=UDim2.fromOffset(pos.X,pos.Y); chip.Rotation=45+180*u
   end
  end
 end
 task.wait(.3); banner.Visible=false
end
local queue={}
local playing=false
remote.OnClientEvent:Connect(function(view,kind,receipt)
 if lobby then lobby.update(view,kind,receipt); counter.Text=tostring(view.balance); return end
 table.insert(queue,view)
 if playing then return end
 playing=true
 while #queue>0 do
  local v=table.remove(queue,1)
  if v.pending>0 then flight(v.pending,v.balance-v.fresh,true) end
  if v.fresh>0 then flight(v.fresh,v.balance,false) end
  counter.Text=tostring(v.balance)
 end
 if not lobby and rewardVisible then
  task.wait(1.5)
  while #queue>0 do
   local v=table.remove(queue,1)
   if v.pending>0 then flight(v.pending,v.balance-v.fresh,true) end
   if v.fresh>0 then flight(v.fresh,v.balance,false) end
   counter.Text=tostring(v.balance)
  end
 end
 rewardVisible=false
 layout()
 playing=false
end)
if not lobby then
 repeat task.wait(.15)
  local cover=player.PlayerGui:FindFirstChild("WorldLoadingCover")
 until player:GetAttribute("WildsSpawnReady") and workspace:GetAttribute("WorldReady") and (not cover or not cover.Enabled)
end
remote:FireServer("ready")
