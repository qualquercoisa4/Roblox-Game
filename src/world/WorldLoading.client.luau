local Players=game:GetService("Players")
local GuiService=game:GetService("GuiService")
local Tween=game:GetService("TweenService")
local RS=game:GetService("ReplicatedStorage")
local Language=require(RS:WaitForChild("Language"))
local Motion=require(RS:WaitForChild("InterfaceMotion"))
local event=RS:WaitForChild("WorldEvent")
local p=Players.LocalPlayer
local gui=Instance.new("ScreenGui"); gui.Name="WorldLoadingCover"; gui.IgnoreGuiInset=true; gui.ScreenInsets=Enum.ScreenInsets.None; gui.ClipToDeviceSafeArea=false; gui.ResetOnSpawn=false; gui.DisplayOrder=1000; gui.Parent=p:WaitForChild("PlayerGui")
local backdrop=Instance.new("Frame"); backdrop.Name="FullScreenShade"; backdrop.Size=UDim2.new(1,8,1,8); backdrop.Position=UDim2.fromOffset(-4,-4); backdrop.BackgroundColor3=Color3.fromRGB(12,23,20); backdrop.BorderSizePixel=0; backdrop.Active=true; backdrop.Parent=gui
local root=Instance.new("Frame"); root.Size=UDim2.fromScale(1,1); root.BackgroundTransparency=1; root.BorderSizePixel=0; root.Parent=gui
local function label(text,y,height,font)
 local l=Instance.new("TextLabel"); l.Size=UDim2.new(.9,0,0,height); l.Position=UDim2.new(.05,0,.5,y); l.BackgroundTransparency=1; l.TextColor3=Color3.fromRGB(241,229,197); l.Font=Enum.Font.GothamMedium; l.TextSize=font; l.TextWrapped=true; l.Text=text; l.Parent=root; return l
end
local title=label("BLANK WILDS",-130,28,22)
local trail=Motion.trail(root,UDim2.fromScale(.5,.5))
trail.Visible=false
local map=Instance.new("Frame"); map.AnchorPoint=Vector2.new(.5,.5); map.Position=UDim2.fromScale(.5,.5); map.Size=UDim2.fromOffset(144,144); map.BackgroundColor3=Color3.fromRGB(24,45,39); map.BorderSizePixel=0; map.Parent=root
local edge=Instance.new("UIStroke"); edge.Color=Color3.fromRGB(146,145,88); edge.Transparency=.32; edge.Parent=map
local cells={}
for z=-5,5 do for x=-5,5 do
 local c=Instance.new("Frame"); c.Size=UDim2.fromOffset(11,11); c.Position=UDim2.fromOffset(6+(x+5)*12,6+(z+5)*12); c.BorderSizePixel=0; c.BackgroundColor3=Color3.fromRGB(33,51,43); c.Parent=map
 table.insert(cells,{frame=c,x=x,z=z,d=x*x+z*z})
end end
table.sort(cells,function(a,b) if a.d~=b.d then return a.d<b.d end; if a.z~=b.z then return a.z<b.z end; return a.x<b.x end)
local status=label("Gerando terreno...",86,36,14)
local percent=label("",124,24,13)
local painted=0; local lastSeed,lastCave
local tween; local serial=0; local mode="init"
local function paint(progress,cave)
 local n=math.floor(progress*#cells+.5)
 local seed=(workspace:GetAttribute("WorldSeed") or 1)%99
 local refresh=lastSeed~=seed or lastCave~=cave
 if n==painted and not refresh then return end
 local low=if cave then Color3.fromRGB(99,106,107) else Color3.fromRGB(67,105,65)
 local high=if cave then Color3.fromRGB(53,59,67) else Color3.fromRGB(152,155,93)
 local glow=if cave then Color3.fromRGB(158,210,224) else Color3.fromRGB(229,197,119)
 -- Only the advancing edge glows, even if progress jumps many cells at once.
 local first=if refresh then 1 else math.min(painted,n)+1
 for i=first,math.max(painted,n) do
  local c=cells[i]
  if c.tween then c.tween:Cancel(); c.tween=nil end
  local noise=math.noise(c.x*.22,c.z*.22,seed)
  local color=if i>n then Color3.fromRGB(33,51,43) else low:Lerp(high,math.clamp(noise+.5,0,1))
  if i>painted and i>n-9 and not GuiService.ReducedMotionEnabled then
   c.frame.BackgroundColor3=glow
   local settle=Motion.tween(c.frame,.56,{BackgroundColor3=color})
   c.tween=settle
   settle.Completed:Once(function() if c.tween==settle then c.tween=nil end end)
  else c.frame.BackgroundColor3=color end
 end
 painted=n; lastSeed=seed; lastCave=cave
end
local function update()
 local travel=p:GetAttribute("WildsTransition")==true
 local initial=workspace:GetAttribute("WorldReady")~=true or p:GetAttribute("WildsSpawnReady")~=true
 local nextMode=if travel then "travel" elseif initial then "load" else ""
 if nextMode~=mode then
  mode=nextMode; serial+=1; local id=serial
  trail.Visible=mode=="travel"
  if tween then tween:Cancel() end
  if mode~="" then
   local was=gui.Enabled; gui.Enabled=true
   if mode=="travel" then
    if not was then backdrop.BackgroundTransparency=1 end
    root.Visible=false
    tween=Tween:Create(backdrop,TweenInfo.new(.85,Enum.EasingStyle.Sine),{BackgroundTransparency=0})
    tween.Completed:Once(function(state) if serial==id and state==Enum.PlaybackState.Completed then root.Visible=true; event:FireServer("passageCovered",p:GetAttribute("WildsPassageNonce")) end end); tween:Play()
   else backdrop.BackgroundTransparency=0; root.Visible=true; Motion.enter(root) end
  else
   root.Visible=false; tween=Tween:Create(backdrop,TweenInfo.new(1.20,Enum.EasingStyle.Sine),{BackgroundTransparency=1}); tween.Completed:Once(function(state) if serial==id and state==Enum.PlaybackState.Completed then gui.Enabled=false end end); tween:Play()
  end
 end
 if mode=="load" then
  map.Visible=true; percent.Visible=true
  local progress=math.clamp(workspace:GetAttribute("GenerationProgress") or 0,0,1)
  if workspace:GetAttribute("WorldReady") then progress=1 end
  paint(progress,p:GetAttribute("WildsLayer")~="surface")
  percent.Text=math.floor(progress*100).."%"
  status.Text=workspace:GetAttribute("GenerationError") or workspace:GetAttribute("GenerationStatus") or "Gerando terreno..."
 elseif mode=="travel" then
  map.Visible=false; percent.Visible=false; status.Text="Entrando na passagem..."
 end
end
for _,a in ipairs({"WorldReady","WorldSeed","GenerationProgress","GenerationStatus","GenerationError"}) do workspace:GetAttributeChangedSignal(a):Connect(update) end
for _,a in ipairs({"WildsSpawnReady","WildsTransition","WildsLayer"}) do p:GetAttributeChangedSignal(a):Connect(update) end
Language.bind(gui); update()
