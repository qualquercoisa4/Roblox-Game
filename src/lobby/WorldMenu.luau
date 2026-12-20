-- Central world selector. Only the Play shortcut opens it; physical lobby
-- portals keep their direct routes. Three original illustrations, no copied UI.
local RS=game:GetService("ReplicatedStorage")
local Art=require(RS:WaitForChild("ShortcutArt"))
local Atlas=require(RS:WaitForChild("WorldMenuAtlas"))
local Motion=require(RS:WaitForChild("InterfaceMotion"))
local GuiService=game:GetService("GuiService")
local M={}
local C=Color3.fromRGB
local function corner(p,r)
 local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,r); c.Parent=p
end
local function fill(parent,name,col,z)
 local f=Instance.new("Frame"); f.Name=name; f.BackgroundColor3=col; f.BorderSizePixel=0; f.ZIndex=z; f.Parent=parent; return f
end
local function label(parent,value,z,maxSize)
 local t=Instance.new("TextLabel"); t.Name="Caption"; t.BackgroundTransparency=1; t.Text=value; t.TextColor3=C(242,245,245); t.Font=Enum.Font.SourceSansBold; t.TextScaled=true; t.TextWrapped=true; t.ZIndex=z; t.Parent=parent
 local limit=Instance.new("UITextSizeConstraint"); limit.MinTextSize=10; limit.MaxTextSize=maxSize; limit.Parent=t
 return t
end
local function outline(o,color,thickness)
 local s=Instance.new("UIStroke"); s.Color=color; s.Thickness=thickness or 1; s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border; s.Parent=o; return s
end
local function illustration(parent,index,kind,z)
 local fallback=Art.icon(parent,kind,z); fallback.Size=UDim2.fromScale(1,1)
 if Atlas<=0 then return end
 local img=Instance.new("ImageLabel"); img.Name="WorldIllustration"; img.BackgroundTransparency=1; img.Active=false; img.Size=UDim2.fromScale(1,1); img.ScaleType=Enum.ScaleType.Fit
 img.Image="rbxassetid://"..Atlas; img.ImageRectOffset=Vector2.new((index-1)*256,0); img.ImageRectSize=Vector2.new(256,256)
 img.Visible=false; img.ZIndex=z+1; img.Parent=parent
 local function update()
  img.Visible=img.IsLoaded; fallback.Visible=not img.IsLoaded
 end
 img:GetPropertyChangedSignal("IsLoaded"):Connect(update); update()
end
function M.mount(gui,onChoice,onClose)
 local root=fill(gui,"CampMenu",C(12,15,20),30)
 root.Size=UDim2.fromScale(1,1); root.BackgroundTransparency=1; root.Visible=false; root.Active=true
 local backdrop=Instance.new("TextButton"); backdrop.Name="Backdrop"; backdrop.Text=""; backdrop.Size=UDim2.fromScale(1,1); backdrop.BackgroundColor3=C(9,14,19); backdrop.BackgroundTransparency=.32; backdrop.BorderSizePixel=0; backdrop.AutoButtonColor=false; backdrop.Modal=true; backdrop.ZIndex=30; backdrop.Parent=root
 backdrop:SetAttribute("WildsSpecialSFX",true)
 backdrop.Activated:Connect(onClose)
 local panel=fill(root,"WorldSelection",C(27,33,39),31); panel.AnchorPoint=Vector2.new(.5,.5); panel.Position=UDim2.fromScale(.5,.5); panel.Active=true
 corner(panel,9); outline(panel,C(83,96,107),1.5)
 local scale=Instance.new("UIScale"); scale.Parent=panel
 local title=label(panel,"Jogar",32,30); title.Position=UDim2.fromOffset(48,6); title.Size=UDim2.new(1,-96,0,40)
 local close=Instance.new("TextButton"); close.Name="Close"; close.Text="×"; close.TextColor3=C(249,249,249); close.Font=Enum.Font.SourceSansBold; close.TextSize=28; close.AnchorPoint=Vector2.new(1,0); close.Position=UDim2.new(1,-9,0,8); close.Size=UDim2.fromOffset(38,36); close.BackgroundColor3=C(151,54,58); close.AutoButtonColor=true; close.BorderSizePixel=0; close.ZIndex=33; close.Parent=panel; corner(close,6)
 close.Activated:Connect(onClose)
 local cards=fill(panel,"WorldChoices",C(27,33,39),32); cards.BackgroundTransparency=1
 local options={
  {key="create",name="Criar mundo",detail="Comece uma nova aventura.",accent=C(93,166,105),base=C(41,66,52)},
  {key="saved",name="Meus mundos",detail="Continue de onde parou.",accent=C(90,160,215),base=C(41,57,75)},
  {key="join",name="Entrar em mundo",detail="Jogue com outras pessoas.",accent=C(188,143,94),base=C(69,52,42)}
 }
 local views={}
 local choosing=false
 local serial=0
 for i,opt in ipairs(options) do
  local hit=Instance.new("TextButton"); hit.Name=opt.key; hit.Text=""; hit.Size=UDim2.fromScale(1,1); hit.BackgroundTransparency=1; hit.AutoButtonColor=false; hit.BorderSizePixel=0; hit.ZIndex=33; hit.Parent=cards
  local tile=fill(hit,"Tile",opt.base,34); tile.AnchorPoint=Vector2.new(.5,.5); tile.Position=UDim2.fromScale(.5,.5); tile.Size=UDim2.new(1,-8,1,-8); corner(tile,8)
  local border=outline(tile,opt.accent,1.5); border.Transparency=.46
  local tileScale=Instance.new("UIScale"); tileScale.Parent=tile
  local art=fill(tile,"Art",opt.base,35); art.BackgroundTransparency=1
  illustration(art,i,opt.key,36)
  local heading=label(tile,opt.name,38,23)
  local detail=label(tile,opt.detail,38,15); detail.Font=Enum.Font.SourceSans; detail.TextColor3=C(212,222,225)
  local line=fill(tile,"ColorMark",opt.accent,36); corner(line,1.5); line.AnchorPoint=Vector2.new(.5,1); line.Position=UDim2.new(.5,0,1,-6); line.Size=UDim2.new(.28,0,0,3)
  local function feedback()
   local pressed=hit.GuiState==Enum.GuiState.Press
   local focused=hit.GuiState==Enum.GuiState.Hover or GuiService.SelectedObject==hit
   Motion.tween(tileScale,.12,{Scale=if pressed then .96 elseif focused then 1.025 else 1})
   Motion.tween(tile,.13,{BackgroundColor3=if focused or pressed then opt.base:Lerp(opt.accent,.22) else opt.base})
   Motion.tween(border,.13,{Transparency=if focused or pressed then .02 else .46})
   Motion.tween(line,.13,{Size=UDim2.new(if focused or pressed then .70 else .28,0,0,3)})
  end
  hit:GetPropertyChangedSignal("GuiState"):Connect(feedback); hit.SelectionGained:Connect(feedback); hit.SelectionLost:Connect(feedback)
  hit.Activated:Connect(function()
   if choosing or not root.Visible then return end
   choosing=true; serial+=1; local ticket=serial
   local reduced=GuiService.ReducedMotionEnabled
   Motion.tween(tileScale,.07,{Scale=.96})
   Motion.tween(border,.07,{Transparency=0})
   task.delay(if reduced then 0 else .085,function()
    if ticket~=serial then return end
    if root.Visible and choosing then onChoice(opt.key) end
    choosing=false
   end)
  end)
  table.insert(views,{hit=hit,art=art,heading=heading,detail=detail,line=line,tileScale=tileScale,feedback=feedback})
 end
 local function layout()
  local w,h=gui.AbsoluteSize.X,gui.AbsoluteSize.Y
  if w<1 or h<1 then return end
  local vertical=w<500 and h>w
  local height=math.min(if vertical then 550 else 365,math.floor(h*.89))
  local width=math.min(if vertical then 425 else 770,math.floor(w*.93))
  panel.Size=UDim2.fromOffset(width,height)
  cards.Size=UDim2.new(1,-16,1,-56); cards.Position=UDim2.fromOffset(8,49)
  for i,v in ipairs(views) do
   v.hit.Size=if vertical then UDim2.fromScale(1,1/3) else UDim2.fromScale(1/3,1)
   v.hit.Position=if vertical then UDim2.fromScale(0,(i-1)/3) else UDim2.fromScale((i-1)/3,0)
   if vertical then
    v.art.Size=UDim2.new(.35,-8,1,-10); v.art.Position=UDim2.fromOffset(6,4)
    v.heading.Size=UDim2.new(.62,-10,.38,0); v.heading.Position=UDim2.fromScale(.36,.17); v.heading.TextXAlignment=Enum.TextXAlignment.Left
    v.detail.Size=UDim2.new(.62,-10,.32,0); v.detail.Position=UDim2.fromScale(.36,.55); v.detail.TextXAlignment=Enum.TextXAlignment.Left
   else
    v.art.Size=UDim2.new(1,-12,.65,-5); v.art.Position=UDim2.fromOffset(6,4)
    v.heading.Size=UDim2.new(1,-10,.19,0); v.heading.Position=UDim2.new(0,5,.64,0); v.heading.TextXAlignment=Enum.TextXAlignment.Center
    v.detail.Size=UDim2.new(1,-12,.15,-3); v.detail.Position=UDim2.new(0,6,.82,0); v.detail.TextXAlignment=Enum.TextXAlignment.Center
   end
  end
 end
 gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout); layout()
 root:GetPropertyChangedSignal("Visible"):Connect(function()
  choosing=false; serial+=1
  if not root.Visible then return end
  local reduced=GuiService.ReducedMotionEnabled
  backdrop.BackgroundTransparency=if reduced then .33 else 1
  scale.Scale=if reduced then 1 else .94
  panel.Position=UDim2.new(.5,0,.5,if reduced then 0 else 8)
  Motion.tween(backdrop,.20,{BackgroundTransparency=.33}); Motion.tween(scale,.23,{Scale=1}); Motion.tween(panel,.23,{Position=UDim2.fromScale(.5,.5)})
  for _,v in ipairs(views) do v.tileScale.Scale=1; v.feedback() end
 end)
 return root
end
return M
