-- Approved transparent sprites, with a small encoded 2D fallback if asset loading fails.
local RS=game:GetService("ReplicatedStorage")
local GuiService=game:GetService("GuiService")
local Style=require(RS:WaitForChild("WildsUI"))
local Art={}
local C=Color3.fromRGB
local atlas=require(RS:WaitForChild("ShortcutAtlas"))
local pixels=require(RS:WaitForChild("ShortcutPixels"))
local cells={medal=0,hat=1,chest=2,play=3,create=4,saved=5,join=6,bag=7,gear=8,map=9,trophy=10,boot=11,crouch=12,camera=13,terminal=14,gem=15}
local function makePixels(parent,kind,z)
 local f=Instance.new("Frame"); f.Name="AtlasFallback"; f.BackgroundTransparency=1; f.BorderSizePixel=0; f.ZIndex=z; f.Parent=parent
 local cfg=assert(pixels[kind],"Unknown shortcut "..tostring(kind))
 local ratio=Instance.new("UIAspectRatioConstraint"); ratio.AspectRatio=1; ratio.Parent=f
 local colors={}
 for i,n in ipairs(cfg.colors) do colors[i]=C(bit32.extract(n,16,8),bit32.extract(n,8,8),bit32.extract(n,0,8)) end
 local runs=cfg.runs
 for i=1,#runs,10 do
  local x,y,w,h,k=tonumber(runs:sub(i,i+1),16),tonumber(runs:sub(i+2,i+3),16),tonumber(runs:sub(i+4,i+5),16),tonumber(runs:sub(i+6,i+7),16),tonumber(runs:sub(i+8,i+9),16)
  local r=Instance.new("Frame"); r.BorderSizePixel=0; r.BackgroundColor3=colors[k+1]; r.Position=UDim2.fromScale(x/32,y/32); r.Size=UDim2.fromScale(w/32,h/32); r.ZIndex=z; r.Parent=f
 end
 return f
end
function Art.icon(parent,kind,z)
 local v=Instance.new("Frame"); v.Name="ShortcutImage"; v.BackgroundTransparency=1; v.BorderSizePixel=0; v.Active=false; v.ZIndex=z or parent.ZIndex+1; v.Parent=parent
 local function fallback()
  if v:FindFirstChild("AtlasFallback") then return end
  local f=makePixels(v,kind,v.ZIndex); f.Size=UDim2.fromScale(1,1); f.AnchorPoint=Vector2.new(.5,.5); f.Position=UDim2.fromScale(.5,.5)
 end
 if atlas>0 then
  local img=Instance.new("ImageLabel"); img.Name="Atlas"; img.BackgroundTransparency=1; img.Size=UDim2.fromScale(1,1); img.ScaleType=Enum.ScaleType.Fit; img.ZIndex=v.ZIndex; img.Image="rbxassetid://"..atlas
  local index=assert(cells[kind]); img.ImageRectOffset=Vector2.new(index%4*128,math.floor(index/4)*128); img.ImageRectSize=Vector2.new(128,128); img.Parent=v
  img:GetPropertyChangedSignal("IsLoaded"):Connect(function()
   if img.IsLoaded then
    img.Visible=true
    local old=v:FindFirstChild("AtlasFallback"); if old then old:Destroy() end
   end
  end)
  task.delay(2,function() if v.Parent and not img.IsLoaded then img.Visible=false; fallback() end end)
 else fallback() end
 return v
end
local function render(parent,kind,z) return Art.icon(parent,kind,z) end
function Art.attach(b,kind,mode,captionHeight,maxFont)
 -- Preserve the real button, text and Activated events so input, translation,
 -- click audio and keyboard shortcuts continue to use their existing paths.
 mode=mode or "tile"; captionHeight=captionHeight or 17; maxFont=maxFont or 15
 b.BackgroundTransparency=1; b.BorderSizePixel=0; b.AutoButtonColor=false
 b.TextTransparency=1; b.TextStrokeTransparency=1
 local v=render(b,kind,b.ZIndex+1)
 local caption=Instance.new("TextLabel")
 caption.Name="ShortcutCaption"; caption.BackgroundTransparency=1; caption.BorderSizePixel=0; caption.Active=false
 caption.AutoLocalize=false; caption:SetAttribute("WildsNoTranslate",true)
 caption.Font=Enum.Font.SourceSansBold; caption.TextColor3=Style.cream; caption.TextStrokeColor3=Color3.new(.05,.045,.035)
 caption.TextStrokeTransparency=if mode=="inline" then 1 else .43; caption.TextScaled=true; caption.TextWrapped=false
 caption.ZIndex=b.ZIndex+2; caption.Parent=b
 local lim=Instance.new("UITextSizeConstraint"); lim.MinTextSize=8; lim.MaxTextSize=maxFont; lim.Parent=caption
 local function layout()
  if mode=="inline" then
   local side=math.min(b.AbsoluteSize.Y,34)
   -- Keep the distance-to-exit message fully legible in the minimap header.
   local hide=string.sub(b.Text,1,#"↑")=="↑"
   v.Visible=not hide
   local used=if hide then 0 else side
   v.Size=UDim2.new(0,side,1,0); v.Position=UDim2.fromOffset(0,0)
   caption.Position=UDim2.fromOffset(used,0); caption.Size=UDim2.new(1,-used,1,0)
  elseif mode=="solo" then
   v.Size=UDim2.fromScale(1,1); v.Position=UDim2.fromScale(0,0); caption.Visible=false
  else
   v.Size=UDim2.new(1,0,1,-captionHeight); v.Position=UDim2.fromOffset(0,0)
   caption.Position=UDim2.new(0,0,1,-captionHeight-1); caption.Size=UDim2.new(1,0,0,captionHeight+1)
  end
 end
 local function sync()
  caption.Text=b.Text
  local pressed=b.GuiState==Enum.GuiState.Press
  local focused=b.GuiState==Enum.GuiState.Hover or GuiService.SelectedObject==b
  caption.TextColor3=if b:GetAttribute("WildsIconSelected") or focused then Style.brass else Style.cream
  local img=v:FindFirstChild("Atlas"); if img then img.ImageColor3=if pressed then C(190,190,190) else Color3.new(1,1,1); img.ImageTransparency=if b.Active then 0 else .35 end
  caption.TextTransparency=if b.Active then 0 else .4
  layout()
 end
 b:GetPropertyChangedSignal("Text"):Connect(sync)
 b:GetPropertyChangedSignal("Active"):Connect(sync)
 b:GetPropertyChangedSignal("GuiState"):Connect(sync)
 b.SelectionGained:Connect(sync); b.SelectionLost:Connect(sync)
 b:GetAttributeChangedSignal("WildsIconSelected"):Connect(sync)
 b:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
 b:GetPropertyChangedSignal("ZIndex"):Connect(function() v.ZIndex=b.ZIndex+1; for _,child in ipairs(v:GetDescendants()) do if child:IsA("GuiObject") then child.ZIndex=v.ZIndex end end; caption.ZIndex=b.ZIndex+2 end)
 sync()
 return b
end
return Art
