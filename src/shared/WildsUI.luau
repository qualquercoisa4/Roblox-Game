-- Expedition kit: charcoal, aged canvas, moss and brass. Flat surfaces first;
-- reserve the bright colors for item rarity, danger and selection.
local U={}
local rgb=Color3.fromRGB
U.ink=rgb(29,29,24)
U.paper=rgb(42,40,32)
U.tile=rgb(57,53,42)
U.recess=rgb(31,32,26)
U.edge=rgb(104,99,79)
U.brass=rgb(224,190,119)
U.cream=rgb(248,239,218)
U.muted=rgb(190,185,162)
U.moss=rgb(79,98,57)
U.danger=rgb(126,67,49)
U.body=Enum.Font.SourceSans
U.action=Enum.Font.SourceSansSemibold
U.title=Enum.Font.Garamond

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

-- Frame-based, original pixel glyphs. No emoji font or uploaded assets.
local glyphs={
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
