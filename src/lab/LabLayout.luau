-- One source of truth for the disposable arena terrain, map and boundaries.
local L={}
L.Chunk=64
L.Bounds={minX=-2,maxX=3,minZ=-2,maxZ=1}
L.Regions={
 {minX=-128,maxX=0,minZ=-128,maxZ=0,material="Grass",biome="forest",color="a"},
 {minX=0,maxX=256,minZ=-128,maxZ=0,material="Sand",biome="desert",color="e"},
 {minX=-128,maxX=0,minZ=0,maxZ=128,material="Snow",biome="snow",color="u"},
 {minX=0,maxX=128,minZ=0,maxZ=128,material="Rock",biome="forest",color="k"},
}
function L.regionAt(x,z)
 for _,r in ipairs(L.Regions) do
  if x>=r.minX and x<r.maxX and z>=r.minZ and z<r.maxZ then return r end
 end
end
function L.insideChunk(cx,cz)
 return L.regionAt((cx+.5)*L.Chunk,(cz+.5)*L.Chunk)~=nil
end
function L.within(x,z,margin)
 local m=margin or 0
 -- The east extension is continuous with the original arena along its full north side.
 return x>=-128+m and z>=-128+m and z<128-m and
  ((x<128-m) or (x<256-m and z< -m))
end
function L.safePosition(x,z,margin)
 local m=margin or 4
 if L.within(x,z,m) then return x,z end
 -- Pick the nearest point in either the original square or the expanded sand area.
 local ax,az=math.clamp(x,-128+m,128-m-.01),math.clamp(z,-128+m,128-m-.01)
 local bx,bz=math.clamp(x,0,256-m-.01),math.clamp(z,-128+m,-m-.01)
 if (x-ax)^2+(z-az)^2<=(x-bx)^2+(z-bz)^2 then return ax,az end
 return bx,bz
end
function L.mapColor(x,z)
 local region=L.regionAt(x,z)
 if not region then return nil end
 -- Mark only the visible sandstone walls/portico, not the hidden cache.
 if x>=180 and x<240 and math.abs(z+64)<=12 then return "k" end
 if ((math.abs(x-49)<3 or math.abs(x-81)<3) and z>=-94 and z<=-59) or
    (x>=47 and x<=83 and math.abs(z+91)<3) or
    (x>=51 and x<=79 and math.abs(z+96)<2) then return "m" end
 return region.color
end
function L.tiles(rules,step)
 local tiles={}
 for z=L.Bounds.minZ*L.Chunk,(L.Bounds.maxZ+1)*L.Chunk-step,step do
  for x=L.Bounds.minX*L.Chunk,(L.Bounds.maxX+1)*L.Chunk-step,step do
   local color=L.mapColor(x+step*.5,z+step*.5)
   if color then rules.put(tiles,math.floor(x/step),math.floor(z/step),color) end
  end
 end
 return tiles
end
return L
