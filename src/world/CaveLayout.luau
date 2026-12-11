-- Port of BlankPixelGame7 0.9.9.28 CaveLayout (generator >=13).
-- Coordinates are game metres; Roblox conversion is 4 studs/metre.
local Cave={}
Cave.__index=Cave
local function smooth(a,b,x)
 local t=math.clamp((x-a)/(b-a),0,1)
 return t*t*(3-2*t)
end
local function hash(seed,x,z)
 -- Modulo arithmetic avoids platform-dependent signed integer overflow.
 local n=bit32.bxor(seed,bit32.band(x*73856093,0x7fffffff),bit32.band(z*19349663,0x7fffffff))
 n=bit32.bxor(n,bit32.rshift(n,13))
 -- Exact 32-bit multiplication using low 16-bit halves.
 local a,b=bit32.band(n,65535),bit32.rshift(n,16)
 local k=1274126177
 return (a*k+b*bit32.band(k,65535)*65536)%2147483648
end
Cave.hash=hash
function Cave.new(seed,offset)
 return setmetatable({seed=seed,offset=offset,spacing=28+seed%19,rootX=seed%9,rootZ=math.floor(seed/19)%9,rooms={},networks={},hubs={},phase=(seed%1231)*.081},Cave)
end
function Cave:noise(x,z,f,channel,octaves)
 local sx=(self.seed%8191)*.137+channel*13.71
 local sz=(math.floor(self.seed/8191)%8191)*.153+channel*7.31
 local sum,amp,n=0,1,0
 for _=1,octaves do
  sum+=math.noise(x*f+sx,z*f+sz,channel*.31)*amp
  n+=amp; amp*=.5; f*=2
 end
 return sum/n
end
function Cave:parent(x,z)
 local dx,dz=self.rootX-x,self.rootZ-z
 if dx==0 and dz==0 then return x,z end
 if dx~=0 and (dz==0 or hash(self.seed,x+729,z-891)%2==0) then return x+math.sign(dx),z end
 return x,z+math.sign(dz)
end
function Cave:room(x,z)
 local k=x..":"..z
 local old=self.rooms[k]; if old then return old end
 local h=hash(self.seed,x+419,z-251)
 local spacing=self.spacing
 local cx=(x+.5)*spacing+((h%101)/100-.5)*spacing*.67
 local cz=(z+.5)*spacing+((bit32.rshift(h,8)%101)/100-.5)*spacing*.67
 local region=self:noise(cx,cz,.0075,5,2)
 local radius=spacing*(.23+(.59-.23)*smooth(-.55,.55,region+(bit32.rshift(h,15)%13-6)*.055))
 local angle=math.rad(h%360)
 local room={x=cx,z=cz,r=radius,stretch=.48+bit32.rshift(h,16)%49*.01,cs=math.cos(angle),sn=math.sin(angle),crown=5.6+bit32.rshift(h,20)%9*.75+math.max(0,region)*3,lobed=h%3~=0}
 if self.roomCount and self.roomCount>=512 then table.clear(self.rooms); self.roomCount=0 end
 self.rooms[k]=room; self.roomCount=(self.roomCount or 0)+1
 return room
end
function Cave:network(x,z)
 local k=x..":"..z
 if self.networks[k] then return self.networks[k] end
 local rooms,links={},{}
 for dz=-1,1 do for dx=-1,1 do
  local qx,qz=x+dx,z+dz
  local a=self:room(qx,qz); table.insert(rooms,a)
  for axis=1,2 do
   local ex,ez=if axis==1 then 1 else 0,if axis==2 then 1 else 0
   local ox,oz=qx+ex,qz+ez
   local px,pz=self:parent(qx,qz)
   local bx,bz=self:parent(ox,oz)
   if (px==ox and pz==oz) or (bx==qx and bz==qz) or hash(self.seed,qx+ex*771,qz+ez*331)%100<27 then
    local b=self:room(ox,oz)
    local h=hash(self.seed,qx+ex*17,qz+ez*29)
    local vx,vz=b.x-a.x,b.z-a.z
    local len=math.max(.01,math.sqrt(vx*vx+vz*vz))
    local bend=h%23-11
    table.insert(links,{ax=a.x,az=a.z,bx=b.x,bz=b.z,mx=(a.x+b.x)*.5-vz/len*bend,mz=(a.z+b.z)*.5+vx/len*bend,width=2.5+bit32.rshift(h,8)%25*.12,limit=(len*.5+20)^2})
   end
  end
 end end
 local net={rooms=rooms,links=links}
 if (self.netCount or 0)>=128 then table.clear(self.networks); self.netCount=0 end
 self.networks[k]=net; self.netCount=(self.netCount or 0)+1
 return net
end
local function segment(x,z,ax,az,bx,bz)
 local dx,dz=bx-ax,bz-az
 local t=math.clamp(((x-ax)*dx+(z-az)*dz)/math.max(.001,dx*dx+dz*dz),0,1)
 return math.sqrt((x-ax-dx*t)^2+(z-az-dz*t)^2)
end
function Cave:sample(x,z)
 -- Convert signed Roblox chunk grid to the original positive game coordinates.
 x=x+self.offset; z=z+self.offset
 local net=self:network(math.floor(x/self.spacing),math.floor(z/self.spacing))
 local noise=self:noise(x,z,.055,3,3)
 local wx,wz=noise*2.4,self:noise(x+291,z-183,.055,3,3)*2.4
 local clearance=.04
 for _,r in ipairs(net.rooms) do
  local dx,dz=x-r.x+wx,z-r.z+wz
  local rx=dx*r.cs-dz*r.sn
  local rz=(dx*r.sn+dz*r.cs)/r.stretch
  local d=math.sqrt(rx*rx+rz*rz)/r.r
  if r.lobed then d=math.min(d,math.sqrt((rx-r.r*.52)^2+(rz-r.r*.28)^2)/(r.r*.72)) end
  clearance=math.max(clearance,.04+(1-smooth(.62,1.02,d))*(r.crown+noise*1.9))
 end
 for _,l in ipairs(net.links) do
  if (x-(l.ax+l.bx)*.5)^2+(z-(l.az+l.bz)*.5)^2<=l.limit then
   local d=math.min(segment(x,z,l.ax,l.az,l.mx,l.mz),segment(x,z,l.mx,l.mz,l.bx,l.bz))
   clearance=math.max(clearance,.04+(1-smooth(l.width*.65,l.width+1.2,d+noise*.45))*(4.1+noise*.9))
  end
 end
 local floor=11+self:noise(x,z,.018,7,3)*5.4+self:noise(x,z,.0075,5,2)*2+noise*.65
 return floor,clearance
end
function Cave:hub(cx,cz)
 local k=cx..":"..cz
 if self.hubs[k] then return self.hubs[k] end
 local best,score=nil,-math.huge
 for dz=2,13 do for dx=2,13 do
  local x,z=cx*16+dx,cz*16+dz
  local f,h=self:sample(x,z)
  local _,a=self:sample(x,z+1.4)
  local value=math.min(h,a)-math.sqrt((dx-8)^2+(dz-8)^2)*.09
  if value>score then
   local _,b=self:sample(x-.6,z+1.4)
   local _,c=self:sample(x+.6,z+1.4)
   local _,d=self:sample(x,z-.55)
   value=math.min(value,b,c,d)
   if value>score then score=value; best={x=x,z=z,floor=f,clearance=math.min(h,a,b,c,d)} end
  end
 end end
 if (self.hubCount or 0)>=512 then table.clear(self.hubs); self.hubCount=0 end
 self.hubs[k]=best; self.hubCount=(self.hubCount or 0)+1
 return best
end
return Cave
