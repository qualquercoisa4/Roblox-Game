-- 9 deterministic tree sites per v1 chunk. Pack two 9-bit masks into three printable characters.
local Bits={}
local ABC="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"
local ZERO=string.rep("A",384)
local function char(n) return ABC:sub(n+1,n+1) end
local function val(s,i) local n=ABC:find(s:sub(i,i),1,true); return (n or 1)-1 end
local function address(x,z)
 local tx,tz=math.floor(x/16),math.floor(z/16)
 local n=(z-tz*16)*16+(x-tx*16)
 return tx..":"..tz,math.floor(n/2)*3+1,(n%2)*9
end
local function read(s,i) return val(s,i)+val(s,i+1)*64+val(s,i+2)*4096 end
function Bits.index(id,x,z)
 local a,b,c,d=id:match("^Tree_(-?%d+)_(-?%d+)_(%d+)_(%d+)$")
 a,b,c,d=tonumber(a),tonumber(b),tonumber(c),tonumber(d)
 if a~=x or b~=z or not c or not d or c>2 or d>2 then return nil end
 return c*3+d
end
function Bits.mask(tiles,x,z)
 local k,i,shift=address(x,z)
 local s=tiles[k]
 if not s then return 0 end
 return bit32.extract(read(s,i),shift,9)
end
function Bits.has(tiles,x,z,n)
 return bit32.band(Bits.mask(tiles,x,z),bit32.lshift(1,n))~=0
end
function Bits.set(tiles,x,z,n)
 assert(n>=0 and n<9 and n%1==0)
 local k,i,shift=address(x,z)
 local s=tiles[k] or ZERO
 local old=read(s,i)
 local new=bit32.bor(old,bit32.lshift(1,n+shift))
 if new==old then return false end
 tiles[k]=s:sub(1,i-1)..char(new%64)..char(math.floor(new/64)%64)..char(math.floor(new/4096)%64)..s:sub(i+3)
 return true
end
function Bits.eachChunk(tiles,callback)
 for k,s in pairs(tiles or {}) do
  local tx,tz=k:match("^(-?%d+):(-?%d+)$")
  if tx and tz then
   tx,tz=tonumber(tx),tonumber(tz)
   for n=0,255 do
    local i=math.floor(n/2)*3+1
    if bit32.extract(read(s,i),(n%2)*9,9)~=0 then callback(tx*16+n%16,tz*16+math.floor(n/16)) end
   end
  end
 end
end
return Bits
