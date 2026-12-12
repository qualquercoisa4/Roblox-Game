-- BPG7-inspired north-up map. No asset permissions or EditableImage dependency.
local RS=game:GetService("ReplicatedStorage")
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local Run=game:GetService("RunService")
local p=Players.LocalPlayer
local event=RS:WaitForChild("CartographyEvent")
local Rules=require(RS:WaitForChild("MapRules"))
local Language=require(RS:WaitForChild("Language"))
local C={bg=Color3.fromRGB(21,28,37),panel=Color3.fromRGB(19,39,34),edge=Color3.fromRGB(198,183,138),gold=Color3.fromRGB(255,243,169),text=Color3.fromRGB(239,234,219),other=Color3.fromRGB(113,212,240)}
local palette={}
for key,rgb in pairs(Rules.Palette) do palette[key]=Color3.fromRGB(table.unpack(rgb)) end
local gui=Instance.new("ScreenGui"); gui.Name="CartographyHUD"; gui.ResetOnSpawn=false; gui.DisplayOrder=26; gui.Parent=p:WaitForChild("PlayerGui")
local function frame(parent,size,pos,color,z)
 local o=Instance.new("Frame"); o.Size=size; o.Position=pos; o.BackgroundColor3=color; o.BorderSizePixel=0; o.ZIndex=z or 1; o.Parent=parent; return o
end
local function button(parent,value,size,pos,z)
 local o=Instance.new("TextButton"); o.Size=size; o.Position=pos; o.Text=value; o.Font=Enum.Font.GothamBold; o.TextSize=12; o.TextColor3=C.text; o.BackgroundColor3=C.panel; o.BorderSizePixel=0; o.ZIndex=z or 3; o.Parent=parent
 local r=Instance.new("UICorner"); r.CornerRadius=UDim.new(0,5); r.Parent=o; return o
end
local function label(parent,value,size,pos,z)
 local o=Instance.new("TextLabel"); o.Size=size; o.Position=pos; o.Text=value; o.Font=Enum.Font.GothamMedium; o.TextSize=11; o.TextColor3=C.text; o.BackgroundTransparency=1; o.ZIndex=z or 3; o.Parent=parent; return o
end
local function border(o)
 local b=Instance.new("UIStroke"); b.Color=C.edge; b.Thickness=1.5; b.Parent=o
end
local mini=frame(gui,UDim2.fromOffset(148,172),UDim2.new(1,-13,0,58),C.panel,2); mini.AnchorPoint=Vector2.new(1,0)
local miniTitle=button(mini,"Mapa [M]",UDim2.new(1,-29,0,24),UDim2.fromOffset(0,0),4)
local fold=button(mini,"−",UDim2.fromOffset(28,24),UDim2.new(1,-28,0,0),5); fold.TextSize=18
local miniHost=frame(mini,UDim2.new(1,-8,1,-48),UDim2.fromOffset(4,24),C.bg,3)
local miniLayer=button(mini,"Superfície",UDim2.new(1,-8,0,22),UDim2.new(0,4,1,-23),4)
local shade=frame(gui,UDim2.fromScale(1,1),UDim2.fromScale(0,0),Color3.fromRGB(16,23,32),10); shade.Active=true; shade.Visible=false
local close=button(shade,"‹  Mapa [M]",UDim2.fromOffset(114,32),UDim2.fromOffset(10,8),14)
local surface=button(shade,"Superfície",UDim2.fromOffset(100,32),UDim2.new(.5,-103,0,8),14)
local cave=button(shade,"Cavernas",UDim2.fromOffset(100,32),UDim2.new(.5,3,0,8),14)
local minus=button(shade,"−",UDim2.fromOffset(34,34),UDim2.new(1,-86,.5,-40),14); minus.TextSize=22
local plus=button(shade,"+",UDim2.fromOffset(34,34),UDim2.new(1,-44,.5,-40),14); plus.TextSize=22
local recenter=button(shade,"◎",UDim2.fromOffset(76,32),UDim2.new(1,-86,.5,2),14); recenter.TextSize=22
local help=label(shade,"Arraste para mover · Zoom +/−",UDim2.new(1,-16,0,20),UDim2.new(0,8,1,-24),14)
local fullHost=frame(shade,UDim2.fromOffset(250,250),UDim2.fromScale(.5,.5),C.bg,11); fullHost.AnchorPoint=Vector2.new(.5,.5)
local canvas=frame(miniHost,UDim2.fromScale(1,1),UDim2.fromScale(0,0),C.bg,12); canvas.ClipsDescendants=true; canvas.Active=true; border(canvas)
local tileLayer=frame(canvas,UDim2.fromScale(1,1),UDim2.fromScale(0,0),C.bg,12); tileLayer.ClipsDescendants=true
local markerLayer=frame(canvas,UDim2.fromScale(1,1),UDim2.fromScale(0,0),C.bg,13); markerLayer.BackgroundTransparency=1; markerLayer.ClipsDescendants=true
local tiles={surface={},cave={}}; local gates={surface={},cave={}}
local players={}
local bounds,step
local expanded=true; local full=false; local selected="surface"; local follow=true
local center=Vector2.zero; local zoom=1
local dirty=true; local markerDirty=true; local lastDraw=0
local lastOrigin,lastSpan,lastGrid
local cellPool={}; local markerPool={}
local function ownPosition()
 local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 return if root then Vector2.new(root.Position.X,root.Position.Z) else Vector2.zero
end
local function ownLayer() return if p:GetAttribute("WildsLayer")=="cave" then "cave" else "surface" end
local function area()
 if not bounds then return -2048,2048,-2048,2048 end
 local pad=if selected=="surface" then 6 else 0
 return (bounds.minX-pad)*64,(bounds.maxX+pad+1)*64,(bounds.minZ-pad)*64,(bounds.maxZ+pad+1)*64
end
local function worldSpan()
 local a,b,c,d=area()
 return math.max(b-a,d-c)
end
local function ready()
 return workspace:GetAttribute("WorldReady")==true and p:GetAttribute("WildsSpawnReady")==true and not p:GetAttribute("WildsTransition")
end
local function blocked()
 return not ready() or p:GetAttribute("WildsMenuOpen") or p:GetAttribute("WildsInventoryOpen") or p:GetAttribute("WildsAchievementsOpen")
end
local function relayout()
 local size=gui.AbsoluteSize
 local side=math.clamp(math.floor(size.Y*.25),104,174)
 mini.Size=UDim2.fromOffset(side+8,if expanded then side+48 else 24)
 miniHost.Visible=expanded; miniLayer.Visible=expanded
 fold.Text=if expanded then "−" else "+"
 local h=math.max(70,math.min(size.X-190,size.Y-78))
 fullHost.Size=UDim2.fromOffset(h,h)
 local visible=not blocked() and not full
 mini.Visible=visible
 p:SetAttribute("WildsMapHUDHeight",if visible then (if expanded then side+48 else 24)+8 else 0)
 dirty=true
end
local function layerText()
 miniLayer.Text=if selected=="cave" then "Cavernas" else "Superfície"
 surface.BackgroundColor3=if selected=="surface" then Color3.fromRGB(73,101,75) else C.panel
 cave.BackgroundColor3=if selected=="cave" then Color3.fromRGB(73,101,75) else C.panel
end
local function setLayer(which,automatic)
 selected=which; follow=automatic
 if full then center=ownPosition() end
 layerText(); dirty=true
end
local function setOpen(value)
 if value and blocked() then return end
 if full==value then return end
 full=value; shade.Visible=value
 if value then center=ownPosition(); zoom=1 end
 canvas.Parent=if value then fullHost else miniHost
 gui.DisplayOrder=if value then 45 else 26
 p:SetAttribute("WildsMapOpen",value)
 relayout(); dirty=true
end
miniTitle.Activated:Connect(function() setOpen(true) end)
fold.Activated:Connect(function() expanded=not expanded; relayout() end)
miniLayer.Activated:Connect(function() setLayer(if selected=="surface" then "cave" else "surface",false) end)
surface.Activated:Connect(function() setLayer("surface",false) end)
cave.Activated:Connect(function() setLayer("cave",false) end)
close.Activated:Connect(function() setOpen(false) end)
local function changeZoom(mult)
 zoom=math.clamp(zoom*mult,1,Rules.MaxZoom); dirty=true
end
minus.Activated:Connect(function() changeZoom(.8) end)
plus.Activated:Connect(function() changeZoom(1.25) end)
recenter.Activated:Connect(function() center=ownPosition(); dirty=true end)
local function visibility()
 if full and blocked() then setOpen(false) end
 relayout()
end
for _,name in ipairs({"WildsSpawnReady","WildsTransition","WildsMenuOpen","WildsInventoryOpen","WildsAchievementsOpen"}) do p:GetAttributeChangedSignal(name):Connect(visibility) end
workspace:GetAttributeChangedSignal("WorldReady"):Connect(visibility)
p:GetAttributeChangedSignal("WildsLayer"):Connect(function() setLayer(ownLayer(),true); if full then center=ownPosition() end end)
p.CharacterRemoving:Connect(function() setOpen(false) end)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(relayout)
UIS.InputBegan:Connect(function(input,processed)
 if UIS:GetFocusedTextBox() then return end
 if input.KeyCode==Enum.KeyCode.M and (not processed or full) then setOpen(not full)
 elseif full and input.KeyCode==Enum.KeyCode.Escape then setOpen(false) end
end)
local drag,last=nil,nil
canvas.InputBegan:Connect(function(input)
 if not full then return end
 if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then drag=input; last=Vector2.new(input.Position.X,input.Position.Y) end
end)
UIS.InputChanged:Connect(function(input)
 if not full then return end
 if input.UserInputType==Enum.UserInputType.MouseWheel then
  local pos=UIS:GetMouseLocation(); local origin=canvas.AbsolutePosition; local size=canvas.AbsoluteSize
  if pos.X>=origin.X and pos.X<=origin.X+size.X and pos.Y>=origin.Y and pos.Y<=origin.Y+size.Y then changeZoom(if input.Position.Z>0 then 1.25 else .8) end
 elseif drag and (input==drag or input.UserInputType==Enum.UserInputType.MouseMovement and drag.UserInputType==Enum.UserInputType.MouseButton1) then
  local now=Vector2.new(input.Position.X,input.Position.Y)
  center-=(now-last)*(worldSpan()/zoom/math.max(1,canvas.AbsoluteSize.X))
  local a,b,c,d=area(); center=Vector2.new(math.clamp(center.X,a,b),math.clamp(center.Y,c,d)); last=now; dirty=true
 end
end)
UIS.InputEnded:Connect(function(input) if input==drag or input.UserInputType==Enum.UserInputType.MouseButton1 then drag=nil; last=nil end end)
-- A click/tap anywhere on the miniature opens the map, matching BPG7.
local miniTap=button(miniHost,"",UDim2.fromScale(1,1),UDim2.fromScale(0,0),20); miniTap.BackgroundTransparency=1
miniTap.Activated:Connect(function() setOpen(true) end)
-- Pool horizontal color runs. Zoomed-out rendering aggregates discovered cells;
-- no entire-world texture rebuild, no millions of GUI elements.
local function renderMap(origin,span,grid)
 local raster={}
 for z=1,grid do raster[z]={} end
 local data=tiles[selected]; local scale=grid/span
 local minX,minZ=math.floor(origin.X/step),math.floor(origin.Y/step)
 local maxX,maxZ=math.ceil((origin.X+span)/step),math.ceil((origin.Y+span)/step)
 for tz=math.floor(minZ/16),math.floor(maxZ/16) do
  for tx=math.floor(minX/16),math.floor(maxX/16) do
   local tile=data[tx..":"..tz]
   if not tile then continue end
   for j=0,15 do
    local cz=tz*16+j
    if cz<minZ or cz>=maxZ then continue end
    for i=0,15 do
     local cx=tx*16+i
     if cx<minX or cx>=maxX then continue end
     local k=tile:sub(j*16+i+1,j*16+i+1)
     if not palette[k] then continue end
     local x0=math.clamp(math.floor((cx*step-origin.X)*scale)+1,1,grid)
     local z0=math.clamp(math.floor((cz*step-origin.Y)*scale)+1,1,grid)
     local x1=math.clamp(math.ceil(((cx+1)*step-origin.X)*scale),1,grid)
     local z1=math.clamp(math.ceil(((cz+1)*step-origin.Y)*scale),1,grid)
     for z=z0,z1 do for x=x0,x1 do
      -- Preserve narrow rivers when several terrain samples share a coarse pixel.
      if raster[z][x]~="i" then raster[z][x]=k end
     end end
    end
   end
  end
 end
 local n=0
 for z=1,grid do
  local row=raster[z]; local x=1
  while x<=grid do
   local k=row[x]; local start=x; x+=1
   while x<=grid and row[x]==k do x+=1 end
   if k then
    n+=1; local o=cellPool[n]
    if not o then o=frame(tileLayer,UDim2.fromScale(0,0),UDim2.fromScale(0,0),palette[k],12); cellPool[n]=o end
    o.BackgroundColor3=palette[k]; o.Position=UDim2.fromScale((start-1)/grid,(z-1)/grid)
    o.Size=UDim2.fromScale((x-start)/grid,1/grid); o.Visible=true
   end
  end
 end
 for i=n+1,#cellPool do cellPool[i].Visible=false end
end
local function marker(id,name,x,z,dx,dz,kind,origin,span)
 local u,v=(x-origin.X)/span,(z-origin.Y)/span
 if u<0 or u>1 or v<0 or v>1 then return end
 local o=markerPool[id]
 if not o then
  o=frame(markerLayer,UDim2.fromOffset(18,18),UDim2.fromScale(0,0),C.bg,15); o.AnchorPoint=Vector2.new(.5,.5); o.BackgroundTransparency=1
  local glyph=label(o,"",UDim2.fromScale(1,1),UDim2.fromScale(0,0),16); glyph.Name="Glyph"; glyph.TextSize=17; glyph.Font=Enum.Font.GothamBold; glyph.TextStrokeTransparency=0
  local title=label(o,"",UDim2.fromOffset(100,15),UDim2.fromOffset(-41,17),16); title.Name="Title"; title.TextSize=10; title.TextStrokeTransparency=.15; title.TextTruncate=Enum.TextTruncate.AtEnd
  markerPool[id]=o
 end
 o.Position=UDim2.fromScale(u,v); o.Visible=true
 local glyph=o.Glyph; local title=o.Title
 glyph.Text=if kind=="gate" then (if selected=="surface" then "▼" else "▲") else "▲"
 glyph.Rotation=if kind=="gate" then 0 else math.deg(math.atan2(dx,-dz))
 glyph.TextColor3=if kind=="own" then C.gold elseif kind=="gate" then Color3.fromRGB(226,185,113) else C.other
 title.Text=name; title.Visible=full and name~=""
end
local function renderMarkers(origin,span)
 for _,o in pairs(markerPool) do o.Visible=false end
 for id,at in pairs(gates[selected]) do marker("gate:"..id,if selected=="surface" then Language.text("Entrada") else Language.text("Saída"),at[1],at[2],0,-1,"gate",origin,span) end
 for _,entry in ipairs(players) do
  if entry.id~=p.UserId and entry.layer==selected then marker("p:"..entry.id,entry.name,entry.x,entry.z,entry.dx,entry.dz,"other",origin,span) end
 end
 if ownLayer()==selected then
  local at=ownPosition(); local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  local dir=root and root.CFrame.LookVector or Vector3.new(0,0,-1)
  marker("own","",at.X,at.Y,dir.X,dir.Z,"own",origin,span)
 end
end
event.OnClientEvent:Connect(function(action,a,b)
 if action=="init" then step=a; bounds=b; tiles={surface={},cave={}}; dirty=true
 elseif action=="tiles" and tiles[a] then for k,v in pairs(b) do tiles[a][k]=v end; if a==selected then dirty=true end
 elseif action=="gates" then gates=a
 elseif action=="players" then players=a end
end)
task.spawn(function() while not step do if ready() then event:FireServer("sync") end; task.wait(2) end end)
local acc=0
Run.RenderStepped:Connect(function(dt)
 if not step or blocked() or (not full and not expanded) then return end
 acc+=dt
 if acc<.12 then return end
 acc=0
 local span=if full then worldSpan()/zoom else Rules.MiniSpan
 local at=if full then center else ownPosition()
 local a,b,c,d=area()
 local origin=Vector2.new(Rules.origin(at.X,span,a,b),Rules.origin(at.Y,span,c,d))
 -- Miniature follows the player continuously; quantize background only to a cartography cell.
 local grid=if full then 72 else math.clamp(math.ceil(span/step),16,40)
 local quantum=span/grid
 origin=Vector2.new(math.floor(origin.X/quantum)*quantum,math.floor(origin.Y/quantum)*quantum)
 if dirty or origin~=lastOrigin or span~=lastSpan or grid~=lastGrid then
  renderMap(origin,span,grid); lastOrigin,lastSpan,lastGrid=origin,span,grid; dirty=false
 end
 renderMarkers(origin,span)
end)
setLayer(ownLayer(),true); relayout(); Language.bind(gui)
