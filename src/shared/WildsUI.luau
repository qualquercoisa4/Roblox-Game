local U={}
local rgb=Color3.fromRGB
-- Warm neutrals for surfaces. Reserve color for state and game objects.
U.ink=rgb(23,24,23)
U.paper=rgb(39,40,37)
U.tile=rgb(60,61,55)
U.recess=rgb(27,28,26)
U.edge=rgb(100,101,89)
U.brass=rgb(247,202,125)
U.cream=rgb(249,246,234)
U.muted=rgb(202,202,189)
U.moss=rgb(51,90,68)
U.danger=rgb(130,54,48)
U.body=Enum.Font.SourceSans
U.action=Enum.Font.SourceSansSemibold
U.title=Enum.Font.SourceSansBold
function U.square(o)
 o.BorderSizePixel=0
end

local function pixel(parent,pos,size,color,z)
 local line=Instance.new("Frame")
 line.Name="Rule"; line.Position=pos; line.Size=size
 line.BackgroundColor3=color or U.edge
 line.BorderSizePixel=0; line.Active=false
 if z then line.ZIndex=z else line.ZIndex=parent.ZIndex end
 line.Parent=parent
 return line
end

-- Frame-based, original pixel glyphs. No emoji font or uploaded assets.
local glyphs={
 dawn={"0001000","0100010","0000000","1011101","0111110","1111111","0000000"},
 moon={"0011000","0110000","1110010","1110000","1111001","0111110","0011100"},
 heart={"0110110","1111111","1111111","0111110","0011100","0001000"},
 food={"0001110","0011111","0011111","0111110","0111000","1100000","0100000"},
 mana={"0001000","0011100","0011100","0111110","1111111","0111110","0011100"},
}
function U.vitalIcon(parent,kind)
 local art=Instance.new("Frame")
 art.Name="VitalSymbol"; art.Size=UDim2.fromOffset(14,14)
 art.AnchorPoint=Vector2.new(0,.5); art.Position=UDim2.new(0,3,.5,0)
 art.BackgroundTransparency=1; art.Active=false; art.ZIndex=4; art.Parent=parent
 for y,row in ipairs(glyphs[kind]) do
  for x=1,#row do
   if row:sub(x,x)=="1" then
    pixel(art,UDim2.fromOffset((x-1)*2,(y-1)*2),UDim2.fromOffset(2,2),U.cream,4)
   end
  end
 end
 return art
end
return U
