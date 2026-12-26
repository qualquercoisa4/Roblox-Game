-- Expedition kit: charcoal, aged canvas, moss and brass. Flat surfaces first;
-- reserve the bright colors for item rarity, danger and selection.
local U={}
local rgb=Color3.fromRGB
-- Indigo slate, pine-painted wood and copper hardware.
U.ink=rgb(20,23,31)
U.paper=rgb(36,42,52)
U.tile=rgb(54,64,77)
U.recess=rgb(24,29,39)
U.edge=rgb(92,108,120)
U.brass=rgb(255,204,120)
U.cream=rgb(255,248,223)
U.muted=rgb(194,205,207)
U.moss=rgb(41,91,78)
U.danger=rgb(135,54,51)
U.body=Enum.Font.SourceSans
U.action=Enum.Font.SourceSansBold
U.title=Enum.Font.Cartoon
function U.square(o)
 o.BorderSizePixel=0
end

function U.rule(parent,pos,size,color,z)
 local line=Instance.new("Frame")
 line.Name="Rule"; line.Position=pos; line.Size=size
 line.BackgroundColor3=color or U.edge
 line.BorderSizePixel=0; line.Active=false
 if z then line.ZIndex=z else line.ZIndex=parent.ZIndex end
 line.Parent=parent
 return line
end

-- Cut wood edges, with the highlight reversed for recessed slots.
function U.relief(o,sunken)
 local top=if sunken then U.ink else U.edge
 local bottom=if sunken then U.edge else U.ink
 local z=o.ZIndex
 U.rule(o,UDim2.new(),UDim2.new(1,0,0,2),top,z)
 U.rule(o,UDim2.new(0,0,1,-2),UDim2.new(1,0,0,2),bottom,z)
end
function U.binding(o)
 U.relief(o,false)
 for _,y in ipairs({0,1}) do
  for _,x in ipairs({0,1}) do
   U.rule(o,UDim2.new(x,-x*16,y,-y*3),UDim2.fromOffset(16,3),U.brass,o.ZIndex)
   U.rule(o,UDim2.new(x,-x*3,y,-y*12),UDim2.fromOffset(3,12),U.brass,o.ZIndex)
  end
 end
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
    U.rule(art,UDim2.fromOffset((x-1)*2,(y-1)*2),UDim2.fromOffset(2,2),U.cream,4)
   end
  end
 end
 return art
end
return U
