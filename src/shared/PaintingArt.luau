-- Small palette pixel art. Sunset pixels are sampled from the creator's supplied photograph.
local A={}
local sunsetPalette={"f3d38e","eac88b","eebe72","ccbc96","e2b067","c0b089","be9050","96632d","6f3d0c","543a12","453511","402a0b","332b0d","31220c","2a1f0a","231808"}
local sunset={
"c9aa976655733333333333333355355555555555",
"caa9a97765333333333333333333355555555555",
"ac99997997553333333333333333333555553555",
"dde9a99999663333333333333333333355355353",
"aeda977997665001311333333333333333335555",
"9996876777761011111135555553333333355555",
"77a7877646610024411244466664525533335555",
"9777877766000000110012022222224122133555",
"7666676464140001211000000211112222222444",
"7466464464410000020210210211102222222224",
"6646004442102000000200000202222222222244",
"6624202642046222224222222222222224444444",
"6624224777646464266226426664224444444444",
"7744004778777676798666888996766666447766",
"b876667788889bb99bca99abcffccc999aa99ca9",
"888777888999a88bcdddccacffffffffeeeeccca",
"99888888899999aa9bbaaabbefffeecccccaaaaa",
"8b88888899bbbbbbaaa9a999999aaa989aaaaaaa",
"bab88888899bbbbddbbbbbabaaaa999999999999",
"999989bbb999abbdddddddddddddcccbbaaaaaaa",
"bb989bbbbbbbaaabcddddddddddddddddeddccbb",
"ffe9899bbbbbbaaaaaaacdeeeddddddddddeeffe",
"ffdb99999bdbdedbcbcbbbbddddeeeeeeeefeefe",
"fffab99abedddbbddceccdecbcddeeeeeefeffff",
"fffdeea99eeeebbacdddcceeeedddeeeefefffff",
"ffffeeca9ffdbfffdfdddccedfffedddefffffff"}
-- Stylized Blank Wilds forest, river and mountain palette (not a runtime screenshot).
local landscapePalette={"91c7d8","b2d8de","e9e5c7","a7bfc0","759598","547e75","78955d","557546","426044","314a3b","8bab67","68874f","4b909e","76b3be","856a47","d4ba79"}
local landscape={}
do
 local pixels={}
 for y=1,26 do pixels[y]={}; for x=1,40 do
  local ridge=9+math.floor(3*math.sin(x*.21)+2*math.sin(x*.43))
  local ridge2=13+math.floor(2*math.sin(x*.30+2))
  local bank=19+math.floor(2*math.sin(x*.26))
  local col=if y<7 then 0 elseif y<ridge then 1 elseif y<ridge2 then 4 elseif y<bank then 5 else 6
  if y>=ridge and y<ridge+2 and ridge<9 then col=2 end
  if y>=18 then
   col=if (x+y)%7==0 then 10 elseif (x*3+y)%9==0 then 11 else 6
   local river=22+math.sin(y*.48)*5
   if math.abs(x-river)<(y-14)*.47 then col=if (x+y)%5==0 then 13 else 12 end
  end
  if y<=5 and ((x-8)^2+(y-3)^2<5 or (x-30)^2/12+(y-4)^2<1) then col=2 end
  pixels[y][x]=col
 end end
 for _,t in ipairs({{3,20,8},{8,18,6},{13,17,5},{34,20,8},{38,23,10},{30,16,5},{17,16,4}}) do
  local x,y,h=table.unpack(t)
  for k=0,h-1 do
   local yy=y-h+k
   if yy>=1 and yy<=26 then
    local w=math.floor(k*.48)
    for xx=math.max(1,x-w),math.min(40,x+w) do pixels[yy][xx]=if xx<x then 8 else 7 end
   end
  end
  for yy=y-1,math.min(26,y+1) do pixels[yy][x]=14 end
 end
 for y=1,26 do local row={}; for x=1,40 do row[x]=string.format("%x",pixels[y][x]) end; landscape[y]=table.concat(row) end
end
-- Render a tiny perspective heightfield using the game's actual deterministic terrain.
-- This is an artistic terrain render, not a live screenshot; foliage is stylized.
function A.capture(sample,seed)
 local pixels={}; for y=1,26 do pixels[y]={}; for x=1,40 do
  pixels[y][x]=if y<=7 and ((x-9)^2/20+(y-4)^2/2<1 or (x-32)^2/28+(y-6)^2/2<1) then 2 elseif y<8 then 0 else 1
 end end
 local best,score
 for _,origin in ipairs({{0,0},{128,0},{-128,0},{0,128},{0,-128},{192,192},{-192,-192}}) do
  local b,h=sample(origin[1],origin[2])
  if b~="forest" then continue end
  for i=0,7 do
   local a=i*math.pi/4; local dx,dz=math.cos(a),math.sin(a); local value=0; local last=h
   for _,d in ipairs({40,80,120,200,320}) do
    local biome,y,wet=sample(origin[1]+dx*d,origin[2]+dz*d)
    value+=math.abs(y-last)*.45+(if wet then 18 elseif biome=="snow" then 5 else 0)
    last=y
   end
   if not score or value>score then score=value; best={x=origin[1],z=origin[2],y=h+30,dx=dx,dz=dz} end
  end
 end
 if not best then best={x=0,z=0,y=select(2,sample(0,0))+30,dx=1,dz=0} end
 for x=1,40 do
  local lateral=(x-20.5)/20*.80
  for step=32,1,-1 do
   local d=step*10
   local wx=best.x+(best.dx-best.dz*lateral)*d
   local wz=best.z+(best.dz+best.dx*lateral)*d
   local biome,y,wet=sample(wx,wz)
   local top=math.clamp(math.floor(12+(best.y-y)*34/d),1,27)
   local shade=math.noise(wx*.04,wz*.04,(seed%997)*.01)
   local col=if wet then (if biome=="snow" then 3 elseif shade>.15 then 13 else 12) elseif biome=="snow" then 2 elseif biome=="desert" or biome=="beach" then (if shade>.1 then 15 else 14) elseif d>230 then 5 elseif shade>.15 then 10 elseif shade<-.15 then 11 else 6
   if top<=26 then
    for yy=top,26 do pixels[yy][x]=col end
    if not wet and biome=="forest" and d>35 and d<220 and math.noise(wx*.065,wz*.065,seed%91)>.29 then
     local height=math.clamp(math.floor(12*34/d),1,8)
     for yy=math.max(1,top-height),top-1 do pixels[yy][x]=if shade>.05 then 7 else 8 end
    end
   end
  end
 end
 local rows={}
 for y=1,26 do local row={}; for x=1,40 do row[x]=string.format("%x",pixels[y][x]) end; rows[y]=table.concat(row) end
 return table.concat(rows)
end
function A.draw(canvas,kind)
 local rows,palette=if kind=="painting_sunset" then sunset else landscape,if kind=="painting_sunset" then sunsetPalette else landscapePalette
 local custom=canvas:GetAttribute("PaintingPixels")
 if kind=="painting_landscape" and type(custom)=="string" and #custom==1040 then
  rows={}; for y=1,26 do rows[y]=custom:sub((y-1)*40+1,y*40) end
 end
 local gui=Instance.new("SurfaceGui"); gui.Name="PixelPainting"; gui.Face=Enum.NormalId.Back; gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize; gui.CanvasSize=Vector2.new(400,260); gui.LightInfluence=.6; gui.AlwaysOnTop=false; gui.ZOffset=.01; gui.Parent=canvas
 for y,row in ipairs(rows) do
  local x=1
  while x<=40 do
   local code=row:sub(x,x); local last=x
   while last<40 and row:sub(last+1,last+1)==code do last+=1 end
   local block=Instance.new("Frame"); block.BorderSizePixel=0; block.BackgroundColor3=Color3.fromHex(palette[(tonumber(code,16) or 0)+1]); block.Position=UDim2.fromOffset((x-1)*10,(y-1)*10); block.Size=UDim2.fromOffset((last-x+1)*10,10); block.Parent=gui
   x=last+1
  end
 end
 return gui
end
return A
