local U={}
local rgb=Color3.fromRGB
-- Twilight inventory, sunlit selection and herb-green actions.
U.ink=rgb(19,20,37)
U.paper=rgb(36,39,65)
U.tile=rgb(57,66,102)
U.recess=rgb(25,28,49)
U.edge=rgb(104,116,153)
U.brass=rgb(255,207,110)
U.cream=rgb(255,250,228)
U.muted=rgb(194,205,232)
U.moss=rgb(43,99,82)
U.danger=rgb(142,56,66)
U.body=Enum.Font.SourceSans
U.action=Enum.Font.SourceSansBold
U.title=Enum.Font.ArialBold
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
 snowflake={"1001001","0101010","0011100","1111111","0011100","0101010","1001001"},
 flask={"0011100","0001000","0010100","0100010","0111110","1111111","0111110"},
 skull={"0111110","1111111","1001001","1001001","1111111","0111110","0101010"},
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
-- Each run is one flat pixel strip. Only changed symbols repaint.
local sprites={
 heart={"0110110","1232121","1322221","1222221","0122210","0012100","0001000"},
 food={"0001110","0012321","0013221","0012210","0111100","3300000","0300000"},
 mana={"0003000","0013100","1113211","0122210","0012100","0121210","0100010"},
 helmet={"0111110","1222221","1222221","1111111","1200021","1100011"},
 chest={"1100011","1211121","1222221","0122210","0122210","0111110"},
 legs={"1111111","1222221","1221221","1210121","1210121","1110111"},
 charm={"0003000","0012100","0123210","1232221","0122210","0012100","0001000"},
 lock={"0011100","0100010","0100010","1222221","1221221","1221221","0111110"},
}
local palettes={
 heart={rgb(167,42,66),rgb(253,85,94),rgb(255,195,158)},
 food={rgb(157,75,31),rgb(245,154,56),rgb(255,232,165)},
 mana={rgb(81,102,215),rgb(92,182,255),rgb(206,245,255)},
}
function U.sprite(parent,kind)
 local art=Instance.new("Frame")
 art.Name=kind; art.Size=UDim2.fromOffset(14,14); art.AnchorPoint=Vector2.new(.5,.5)
 art.BackgroundTransparency=1; art.ZIndex=parent.ZIndex+1; art.Parent=parent
 local colors=palettes[kind] or {U.edge,U.muted,U.cream}
 local runs={}
 for y,row in ipairs(sprites[kind]) do
  local x=1
  while x<=#row do
   local tone=tonumber(row:sub(x,x)); local last=x
   while row:sub(last+1,last+1)==tostring(tone) do last+=1 end
   if tone>0 then
    local part=pixel(art,UDim2.fromScale((x-1)/7,(y-1)/7),UDim2.fromScale((last-x+1)/7,1/7),colors[tone],art.ZIndex+1)
    table.insert(runs,{part=part,tone=tone,y=y})
   end
   x=last+1
  end
 end
 local level
 return art,function(rows)
  if level==rows then return end
  level=rows
  for _,r in ipairs(runs) do
   r.part.BackgroundColor3=if r.y>7-rows then colors[r.tone] else U.tile
  end
 end
end
return U
