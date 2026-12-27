-- Compact, persistent cartography. One byte per sampled cell, 16x16 cells per tile.
local M={Tile=16,SurfaceRadius=128,CaveRadius=64,MiniSpan=320,MaxZoom=12,Unknown="."}
M.Empty=string.rep(M.Unknown,256)
M.Palette={
 R={225,139,62},
 A={55,145,91},B={39,126,78},C={31,106,66},D={24,86,56},
 a={105,153,87},b={92,136,77},c={79,120,71},d={66,103,62},
 e={201,164,96},f={186,152,89},g={168,138,81},h={151,123,72},
 i={48,139,181},j={48,43,54},k={102,92,80},l={135,119,98},m={168,146,115},n={198,174,135},
 o={194,177,132},p={164,151,116},q={25,34,57},r={62,89,128},s={80,120,170},t={103,155,198},u={211,227,235},v={189,208,223},w={170,192,210},x={150,175,194},y={132,197,222}
}
function M.step(width) return math.max(16,math.ceil(width/512/4)*4) end
function M.address(x,z)
 local tx,tz=math.floor(x/16),math.floor(z/16)
 return tx..":"..tz,(z-tz*16)*16+(x-tx*16)+1
end
function M.get(tiles,x,z)
 local k,i=M.address(x,z); local tile=tiles[k]
 return if tile then tile:sub(i,i) else M.Unknown
end
function M.put(tiles,x,z,color)
 if not M.Palette[color] then return nil end
 local k,i=M.address(x,z); local tile=tiles[k] or M.Empty
 if tile:sub(i,i)~=M.Unknown then return nil end
 tiles[k]=tile:sub(1,i-1)..color..tile:sub(i+1)
 return k
end
function M.color(biome,height,water,clearance)
 if clearance~=nil then
  if clearance<=6 then return "j" end
  return ({"k","l","m","n"})[math.clamp(math.floor(clearance/8)+1,1,4)]
 end
 if water then return if biome=="snow" then "y" else "i" end
 if biome=="beach" then return if height>28 then "p" else "o" end
 local n=math.clamp(math.floor(math.max(0,height-48)/30)+1,1,4)
 return (if biome=="desert" then {"e","f","g","h"} elseif biome=="snow" then {"u","v","w","x"} elseif biome=="jungle" then {"A","B","C","D"} else {"a","b","c","d"})[n]
end
function M.deepColor(h)
 if h<8 then return "q" elseif h<25 then return "r" elseif h<60 then return "s" else return "t" end
end
function M.origin(center,span,min,max)
 if max-min<=span then return (min+max-span)/2 end
 return math.clamp(center-span/2,min,max-span)
end
return M
