-- BPG7-inspired north-up map. No asset permissions or EditableImage dependency.
local RS=game:GetService("ReplicatedStorage")
local UI=require(RS:WaitForChild("WildsUI"))
local Art=require(RS:WaitForChild("ShortcutArt"))
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local Run=game:GetService("RunService")
local p=Players.LocalPlayer
local event=RS:WaitForChild("CartographyEvent")
local Motion=require(RS:WaitForChild("InterfaceMotion"))
local Rules=require(RS:WaitForChild("MapRules"))
local HUD=require(RS:WaitForChild("HUDLayout"))
local Language=require(RS:WaitForChild("Language"))
local C={bg=Color3.fromRGB(33,39,35),panel=UI.paper,edge=UI.edge,gold=UI.brass,text=UI.cream,other=Color3.fromRGB(113,212,240)}
local palette={}
for key,rgb in pairs(Rules.Palette) do palette[key]=Color3.fromRGB(table.unpack(rgb)) end
local gui=Instance.new("ScreenGui"); gui.Name="CartographyHUD"; gui.ResetOnSpawn=false; gui.DisplayOrder=26; gui.Parent=p:WaitForChild("PlayerGui")
local function frame(parent,size,pos,color,z)
 local o=Instance.new("Frame"); o.Size=size; o.Position=pos; o.BackgroundColor3=color; o.BorderSizePixel=0; o.ZIndex=z or 1; o.Parent=parent; return o
end
local function button(parent,value,size,pos,z)
 local o=Instance.new("TextButton"); o.Size=size; o.Position=pos; o.Text=value; o.Font=UI.action; o.TextSize=12; o.TextColor3=C.text; o.BackgroundColor3=C.panel; o.BorderSizePixel=0; o.ZIndex=z or 3; o.Parent=parent
 UI.square(o); Motion.button(o); return o
end
local function label(parent,value,size,pos,z)
 local o=Instance.new("TextLabel"); o.Size=size; o.Position=pos; o.Text=value; o.Font=UI.body; o.TextSize=11; o.TextColor3=C.text; o.BackgroundTransparency=1; o.ZIndex=z or 3; o.Parent=parent; return o
end
local mini=frame(gui,UDim2.fromOffset(148,172),UDim2.new(1,-13,0,58),C.panel,2); mini.AnchorPoint=Vector2.new(1,0)
local miniTitle=button(mini,if UIS.TouchEnabled then "Mapa" else "Mapa [M]",UDim2.new(1,-29,0,24),UDim2.fromOffset(0,0),4)
Art.attach(miniTitle,"map","inline",0,13)
local fold=button(mini,"−",UDim2.fromOffset(28,24),UDim2.new(1,-28,0,0),5); fold.TextSize=18
local miniHost=frame(mini,UDim2.new(1,-8,1,-48),UDim2.fromOffset(4,24),C.bg,3)
local miniLayer=button(mini,"S",UDim2.fromOffset(27,24),UDim2.fromOffset(4,0),22); miniLayer.TextSize=11; miniLayer.BackgroundTransparency=.12
local shade=frame(gui,UDim2.fromScale(1,1),UDim2.fromScale(0,0),UI.ink,10); shade.Active=true; shade.Visible=false
local close=button(shade,"‹",UDim2.fromOffset(42,32),UDim2.fromOffset(8,5),14); close.TextSize=24
local surface=button(shade,"Superfície",UDim2.fromOffset(100,32),UDim2.new(.5,-103,0,8),14)
local cave=button(shade,"Cavernas",UDim2.fromOffset(100,32),UDim2.new(.5,3,0,8),14)
local deep=button(shade,"Profundas",UDim2.fromOffset(100,32),UDim2.new(.5,104,0,8),14)
local minus=button(shade,"−",UDim2.fromOffset(34,34),UDim2.new(1,-86,.5,-40),14); minus.TextSize=22
local plus=button(shade,"+",UDim2.fromOffset(34,34),UDim2.new(1,-44,.5,-40),14); plus.TextSize=22
local recenter=button(shade,"◎",UDim2.fromOffset(76,32),UDim2.new(1,-86,.5,2),14); recenter.TextSize=22
local help=label(shade,"▲ Você  ·  ▲ Jogadores  ·  ◆ Passagens",UDim2.new(1,-16,0,20),UDim2.new(0,8,1,-24),14)
local fullHost=frame(shade,UDim2.new(1,-16,1,-66),UDim2.fromOffset(8,43),C.bg,11)
local north=label(shade,"N ↑",UDim2.fromOffset(36,23),UDim2.fromOffset(13,46),17); north.TextColor3=C.gold
local canvas=frame(miniHost,UDim2.fromScale(1,1),UDim2.fromScale(0,0),C.bg,12); canvas.ClipsDescendants=true; canvas.Active=true
local tileLayer=frame(canvas,UDim2.fromScale(1,1),UDim2.fromScale(0,0),C.bg,12); tileLayer.ClipsDescendants=true
local markerLayer=frame(canvas,UDim2.fromScale(1,1),UDim2.fromScale(0,0),C.bg,13); markerLayer.BackgroundTransparency=1; markerLayer.ClipsDescendants=true
local tiles={surface={},cave={},deep={}}; local gates={surface={},cave={},deep={}}; local treasures={}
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
local function ownLayer() return p:GetAttribute("WildsLayer") or "surface" end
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
 return not ready() or p:GetAttribute("WildsMenuOpen") or p:GetAttribute("WildsInventoryOpen") or p:GetAttribute("WildsAchievementsOpen") or p:GetAttribute("WildsTerminalOpen")
end
local function relayout()
 local size=gui.AbsoluteSize
 local h=HUD.metrics(size.X,size.Y,UIS.TouchEnabled,expanded,p:GetAttribute("WildsObjectivesExpanded")~=false)
 mini.Position=UDim2.new(1,-h.right,0,h.top); mini.Size=UDim2.fromOffset(h.width,h.height)
 miniTitle.Size=UDim2.new(1,-28,0,26); miniTitle.TextSize=11; fold.Size=UDim2.fromOffset(28,26)
 miniHost.Position=UDim2.fromOffset((h.width-h.side)/2,29); miniHost.Size=UDim2.fromOffset(h.side,h.side)
 miniLayer.Position=UDim2.fromOffset((h.width-h.side)/2+3,h.side+3)
 miniHost.Visible=h.show; miniLayer.Visible=h.show; fold.Text=if h.show then "−" else "+"
 local tabW=math.clamp(math.floor((size.X-105)/3),55,110)
 surface.Size=UDim2.fromOffset(tabW,32); surface.Position=UDim2.new(.5,-tabW*1.5-4,0,5)
 cave.Size=UDim2.fromOffset(tabW,32); cave.Position=UDim2.new(.5,-tabW*.5,0,5)
 deep.Size=UDim2.fromOffset(tabW,32); deep.Position=UDim2.new(.5,tabW*.5+4,0,5)
 fullHost.Size=UDim2.new(1,-16,1,-66)
 plus.Position=UDim2.new(1,-45,.5,-57); minus.Position=UDim2.new(1,-45,.5,-19); recenter.Position=UDim2.new(1,-45,.5,19); recenter.Size=UDim2.fromOffset(34,34)
 for _,b in ipairs({plus,minus,recenter}) do b.BackgroundTransparency=.12 end
 help.TextSize=10
 local visible=not blocked() and not full
 mini.Visible=visible
 p:SetAttribute("WildsMapHUDHeight",if visible then h.height+5 else 0)
 p:SetAttribute("WildsMapHUDWidth",h.width)
 p:SetAttribute("WildsMapExpanded",expanded)
 dirty=true
end
local function layerText()
 miniLayer.Text=if selected=="deep" then "P" elseif selected=="cave" then "C" else "S"
 Motion.tween(surface,.16,{BackgroundColor3=if selected=="surface" then UI.moss else C.panel})
 Motion.tween(cave,.16,{BackgroundColor3=if selected=="cave" then UI.moss else C.panel})
 Motion.tween(deep,.16,{BackgroundColor3=if selected=="deep" then Color3.fromRGB(70,100,147) else C.panel})
end
local function setLayer(which,automatic)
 selected=which; follow=automatic
 if full then center=ownPosition() end
 layerText(); dirty=true
end
local function spans()
 if not full then return Rules.MiniSpan,Rules.MiniSpan end
 local a,b,c,d=area(); local size=canvas.AbsoluteSize
 return HUD.spans(b-a,d-c,math.max(1,size.X)/math.max(1,size.Y),zoom)
end
local function setOpen(value)
 if value and blocked() then return end
 if full==value then return end
 full=value; shade.Visible=value
 if full then Motion.enter(fullHost) end
 canvas.Parent=if value then fullHost else miniHost
 if value then local a,b,c,d=area(); local sz=fullHost.AbsoluteSize; local fit=HUD.spans(b-a,d-c,math.max(1,sz.X)/math.max(1,sz.Y),1); center=ownPosition(); zoom=math.clamp(fit/1500,1.5,Rules.MaxZoom) end
 gui.DisplayOrder=if value then 45 else 26
 p:SetAttribute("WildsMapOpen",value)
 relayout(); dirty=true
end
miniTitle.Activated:Connect(function() setOpen(true) end)
fold.Activated:Connect(function() expanded=not expanded; relayout() end)
miniLayer.Activated:Connect(function() setLayer(if selected=="surface" then "cave" elseif selected=="cave" then "deep" else "surface",false) end)
surface.Activated:Connect(function() setLayer("surface",false) end)
cave.Activated:Connect(function() setLayer("cave",false) end)
deep.Activated:Connect(function() setLayer("deep",false) end)
close.Activated:Connect(function() setOpen(false) end)
local function changeZoom(mult)
 zoom=math.clamp(zoom*mult,1,Rules.MaxZoom); dirty=true
end
minus.Activated:Connect(function() changeZoom(.8) end)
plus.Activated:Connect(function() changeZoom(1.25) end)
recenter.Activated:Connect(function()
 center=ownPosition(); dirty=true
 recenter.TextColor3=C.gold; Motion.tween(recenter,.5,{TextColor3=C.text})
end)
local function visibility()
 if full and blocked() then setOpen(false) end
 relayout()
end
for _,name in ipairs({"WildsSpawnReady","WildsTransition","WildsMenuOpen","WildsInventoryOpen","WildsAchievementsOpen","WildsTerminalOpen"}) do p:GetAttributeChangedSignal(name):Connect(visibility) end
workspace:GetAttributeChangedSignal("WorldReady"):Connect(visibility)
p:GetAttributeChangedSignal("WildsLayer"):Connect(function() setLayer(ownLayer(),true); if full then center=ownPosition() end end)
p.CharacterRemoving:Connect(function() setOpen(false) end)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(relayout)
p:GetAttributeChangedSignal("WildsObjectivesExpanded"):Connect(relayout)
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
  local sx,sz=spans(); local delta=now-last
  center-=Vector2.new(delta.X*sx/math.max(1,canvas.AbsoluteSize.X),delta.Y*sz/math.max(1,canvas.AbsoluteSize.Y))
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
 for z=1,grid.Y do raster[z]={} end
 local data=tiles[selected]; local scaleX,scaleZ=grid.X/span.X,grid.Y/span.Y
 local minX,minZ=math.floor(origin.X/step),math.floor(origin.Y/step)
 local maxX,maxZ=math.ceil((origin.X+span.X)/step),math.ceil((origin.Y+span.Y)/step)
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
     local x0=math.clamp(math.floor((cx*step-origin.X)*scaleX)+1,1,grid.X)
     local z0=math.clamp(math.floor((cz*step-origin.Y)*scaleZ)+1,1,grid.Y)
     local x1=math.clamp(math.ceil(((cx+1)*step-origin.X)*scaleX),1,grid.X)
     local z1=math.clamp(math.ceil(((cz+1)*step-origin.Y)*scaleZ),1,grid.Y)
     for z=z0,z1 do for x=x0,x1 do
      -- Preserve narrow rivers when several terrain samples share a coarse pixel.
      if raster[z][x]~="i" then raster[z][x]=k end
     end end
    end
   end
  end
 end
 local n=0; local previous={}
 for z=1,grid.Y do
  local row=raster[z]; local x=1; local current={}
  while x<=grid.X do
   local k=row[x]; local start=x; x+=1
   while x<=grid.X and row[x]==k do x+=1 end
   if k then
    local key=k..":"..start..":"..x; local prior=previous[key]
    if prior then
     prior.rows+=1; prior.o.Size=UDim2.fromScale((x-start)/grid.X,prior.rows/grid.Y); current[key]=prior
    else
     n+=1; local o=cellPool[n]
     if not o then o=frame(tileLayer,UDim2.fromScale(0,0),UDim2.fromScale(0,0),palette[k],12); cellPool[n]=o end
     o.BackgroundColor3=palette[k]; o.Position=UDim2.fromScale((start-1)/grid.X,(z-1)/grid.Y)
     o.Size=UDim2.fromScale((x-start)/grid.X,1/grid.Y); o.Visible=true; current[key]={o=o,rows=1}
    end
   end
  end
  previous=current
 end
 for i=n+1,#cellPool do cellPool[i].Visible=false end
end
local function marker(id,name,x,z,dx,dz,kind,origin,span)
 local u,v=(x-origin.X)/span.X,(z-origin.Y)/span.Y
 if u<0 or u>1 or v<0 or v>1 then return end
 local o=markerPool[id]
 if not o then
  o=frame(markerLayer,UDim2.fromOffset(18,18),UDim2.fromScale(0,0),C.bg,15); o.AnchorPoint=Vector2.new(.5,.5); o.BackgroundTransparency=1
  local glyph=label(o,"",UDim2.fromScale(1,1),UDim2.fromScale(0,0),16); glyph.Name="Glyph"; glyph.TextSize=17; glyph.Font=UI.action; glyph.TextStrokeTransparency=0
  local title=label(o,"",UDim2.fromOffset(100,15),UDim2.fromOffset(-41,17),16); title.Name="Title"; title.TextSize=10; title.TextStrokeTransparency=.15; title.TextTruncate=Enum.TextTruncate.AtEnd
  markerPool[id]=o
 end
 o.Position=UDim2.fromScale(u,v); o.Visible=true
 local glyph=o.Glyph; local title=o.Title
 glyph.Text=if kind=="treasure" then "X" elseif kind=="exit" then "↑" elseif kind=="gate" then "◆" else "▲"
 glyph.TextSize=if kind=="treasure" then (if full then 26 else 18) elseif kind=="own" then 21 elseif kind=="gate" then (if full then 15 else 11) else 16
 glyph.ZIndex=if kind=="treasure" then 20 elseif kind=="own" then 19 elseif kind=="other" then 18 else 16
 glyph.Rotation=if kind=="gate" or kind=="exit" or kind=="treasure" then 0 else math.deg(math.atan2(dx,-dz))
 glyph.TextColor3=if kind=="treasure" then Color3.fromRGB(255,72,65) elseif kind=="exit" then Color3.fromRGB(105,231,255) elseif kind=="own" then C.gold elseif kind=="gate" then Color3.fromRGB(226,185,113) else C.other
 title.Text=name; title.Visible=full and (id=="caveTreasure" or kind=="exit" or (kind=="other" and name~="" and zoom>=2))
end
local function renderMarkers(origin,span)
 for _,o in pairs(markerPool) do o.Visible=false end
 local occupied={}; local size=canvas.AbsoluteSize
 for id,at in pairs(gates[selected]) do
  local u,v=(at[1]-origin.X)/span.X,(at[2]-origin.Y)/span.Y
  if u>=0 and u<=1 and v>=0 and v<=1 then
   local key=math.floor(u*size.X/17)..":"..math.floor(v*size.Y/17)
   if not occupied[key] then occupied[key]=true; marker("gate:"..id,if selected=="deep" then "Saída" else "",at[1],at[2],0,-1,if selected=="deep" then "exit" else "gate",origin,span) end
  end
 end
 if selected=="surface" then for id,at in pairs(treasures) do if type(at)=="table" then marker("treasure:"..id,"",at[1],at[2],0,-1,"treasure",origin,span) end end end
 for _,entry in ipairs(players) do
  if entry.id~=p.UserId and entry.layer==selected then marker("p:"..entry.id,entry.name,entry.x,entry.z,entry.dx,entry.dz,"other",origin,span) end
 end
 if ownLayer()==selected then
  if selected=="cave" then
   local cache=p:GetAttribute("WildsCaveTreasure")
   if typeof(cache)=="Vector3" then
    local x,z=cache.X,cache.Z
    if not full then
     -- Clip the bearing to the minimap border while the chest is offscreen.
     local at=ownPosition()
     local dx,dz=x-at.X,z-at.Y
     local t=1
     if dx~=0 then t=math.min(t,(origin.X+span.X*(if dx>0 then .93 else .07)-at.X)/dx) end
     if dz~=0 then t=math.min(t,(origin.Y+span.Y*(if dz>0 then .93 else .07)-at.Y)/dz) end
     x,z=at.X+dx*math.max(0,t),at.Y+dz*math.max(0,t)
    end
    local name=if p:GetAttribute("TropicalCave") then "Baú Enraizado" elseif p:GetAttribute("FrozenCave") then "Baú Congelado" else "Baú Fossilizado"
    marker("caveTreasure",Language.text(name),x,z,0,-1,"treasure",origin,span)
   end
  elseif selected=="deep" then
   local exit=p:GetAttribute("WildsDeepExit")
   if typeof(exit)=="Vector3" then
    -- Clamp to the map edge if the exit is outside the current view.
    local x=math.clamp(exit.X,origin.X+span.X*.06,origin.X+span.X*.94); local z=math.clamp(exit.Z,origin.Y+span.Y*.06,origin.Y+span.Y*.94)
    if x~=exit.X or z~=exit.Z then marker("nearestExit","Saída",x,z,0,-1,"exit",origin,span) end
   end
  end
  local at=ownPosition(); local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
  local dir=root and root.CFrame.LookVector or Vector3.new(0,0,-1)
  marker("own","",at.X,at.Y,dir.X,dir.Z,"own",origin,span)
 end
end
event.OnClientEvent:Connect(function(action,a,b)
 if action=="init" then step=a; bounds=b; tiles={surface={},cave={},deep={}}; dirty=true
 elseif action=="tiles" and tiles[a] then for k,v in pairs(b) do tiles[a][k]=v end; if a==selected then dirty=true end
 elseif action=="gates" then gates=a
 elseif action=="treasures" then
  treasures=a or {}
  if type(b)=="table" and ready() then setLayer("surface",false); setOpen(true); zoom=1; local x1,x2,z1,z2=area(); center=Vector2.new((x1+x2)*.5,(z1+z2)*.5); dirty=true end
 elseif action=="players" then players=a end
end)
task.spawn(function() while not step do if ready() then event:FireServer("sync") end; task.wait(2) end end)
local acc=0
Run.RenderStepped:Connect(function(dt)
 local exit=p:GetAttribute("WildsDeepExit")
 local cache=p:GetAttribute("WildsCaveTreasure")
 if ownLayer()=="cave" and selected=="cave" and typeof(cache)=="Vector3" then
  local distance=math.floor((Vector2.new(cache.X,cache.Z)-ownPosition()).Magnitude/4+.5)
  miniTitle.Text=string.format("X %s %d m",Language.text("Baú"),distance)
 elseif ownLayer()=="deep" and typeof(exit)=="Vector3" then
  local at=ownPosition(); local distance=math.floor((Vector2.new(exit.X,exit.Z)-at).Magnitude/4+.5)
  miniTitle.Text=string.format("↑ %s %d m",Language.text("Saída"),distance)
 else miniTitle.Text=Language.text(if UIS.TouchEnabled then "Mapa" else "Mapa [M]") end
 if not step or blocked() or (not full and not miniHost.Visible) then return end
 acc+=dt
 if acc<(if full then .075 else .12) then return end
 acc=0
 local sx,sz=spans(); local span=Vector2.new(sx,sz)
 local at=if full then center else ownPosition()
 local a,b,c,d=area()
 local origin=Vector2.new(Rules.origin(at.X,sx,a,b),Rules.origin(at.Y,sz,c,d))
 local size=canvas.AbsoluteSize
 local grid=if full then Vector2.new(math.clamp(math.floor(size.X/4),48,168),math.clamp(math.floor(size.Y/4),30,100)) else Vector2.new(32,32)
 local qx,qz=sx/grid.X,sz/grid.Y
 origin=Vector2.new(math.floor(origin.X/qx)*qx,math.floor(origin.Y/qz)*qz)
 if dirty or origin~=lastOrigin or span~=lastSpan or grid~=lastGrid then
  renderMap(origin,span,grid); lastOrigin,lastSpan,lastGrid=origin,span,grid; dirty=false
 end
 renderMarkers(origin,span)
end)
setLayer(ownLayer(),true); relayout(); Language.bind(gui)
