-- Cave network v2: every land chunk has a walkable junction, with a
-- spanning tree rooted at the origin and deterministic additional loops.
-- All coordinates are metres (16 m/chunk, 4 studs/m).
local Cave={}
Cave.__index=Cave
local S=16
local function smooth(a,b,x)
 local t=math.clamp((x-a)/(b-a),0,1)
 return t*t*(3-2*t)
end
local function hash(seed,x,z)
 local n=bit32.bxor(seed,bit32.band(x*73856093,0x7fffffff),bit32.band(z*19349663,0x7fffffff))
 n=bit32.bxor(n,bit32.rshift(n,13))
 local a,b=bit32.band(n,65535),bit32.rshift(n,16)
 local k=1274126177
 return (a*k+b*bit32.band(k,65535)*65536)%2147483648
end
Cave.hash=hash
function Cave.new(seed,offset,bounds,organic)
 return setmetatable({seed=seed,offset=offset,organic=organic==true,spacing=S,rootX=0,rootZ=0,bounds=bounds or {minX=-32,maxX=31,minZ=-32,maxZ=31},cache={},count=0},Cave)
end
function Cave:valid(x,z)
 local b=self.bounds
 return x>=b.minX and x<=b.maxX and z>=b.minZ and z<=b.maxZ
end
function Cave:parent(x,z)
 local dx,dz=self.rootX-x,self.rootZ-z
 if dx==0 and dz==0 then return x,z end
 if self.organic and dx~=0 and dz~=0 and hash(self.seed,x+1729,z-2891)%100<52 then return x+math.sign(dx),z+math.sign(dz) end
 if dx~=0 and (dz==0 or hash(self.seed,x+729,z-891)%2==0) then return x+math.sign(dx),z end
 return x,z+math.sign(dz)
end
function Cave:linked(x,z,u,v)
 if not self:valid(x,z) or not self:valid(u,v) then return false end
 local dx,dz=math.abs(x-u),math.abs(z-v)
 if self.organic then if math.max(dx,dz)~=1 then return false end elseif dx+dz~=1 then return false end
 local a,b=self:parent(x,z)
 local c,d=self:parent(u,v)
 if (a==u and b==v) or (c==x and d==z) then return true end
 if self.organic then
  local salt=if dx==0 then 941 elseif dz==0 then 163 elseif (x-u)*(z-v)>0 then 2791 else 3697
  return hash(self.seed,math.min(x,u)+salt,math.min(z,v)-733)%100<(if dx+dz==2 then 9 else 14)
 end
 return hash(self.seed,math.min(x,u)+((x==u) and 941 or 163),math.min(z,v)-733)%100<34
end
function Cave:node(x,z)
 local h=hash(self.seed,x+419,z-251)
 if self.organic then
  local sx=self.seed%8191*.137; local sz=math.floor(self.seed/8191)%8191*.153
  local regional=math.noise(x*.105+sx,z*.105+sz,12)
  local roll=hash(self.seed,x+3127,z-5611)%100
  local px=x*S+8+(h%1001/1000-.5)*7.2; local pz=z*S+8+(bit32.rshift(h,11)%1001/1000-.5)*7.2
  local large=roll<17+regional*24; local giant=roll<5 and regional>-.18
  local r=if giant then 15+h%7*.65 elseif large then 7.8+h%21*.25 else 3.25+h%12*.11
  return {x=px,z=pz,r=r,stretch=.54+bit32.rshift(h,12)%68*.01,crown=if giant then 14+h%9*.65 elseif large then 8+h%15*.34 else 4.9+h%9*.14,angle=math.rad(h%360),large=large,giant=giant}
 end
 local large=h%5<=1
 return {x=x*S+8+(h%7-3)*.32,z=z*S+8+(bit32.rshift(h,8)%7-3)*.32,
  r=if large then 6.1+h%17*.12 else 3.9+h%9*.10,
  stretch=if large then .74+bit32.rshift(h,15)%22*.01 else .92,
  crown=if large then 7.1+h%19*.18 else 4.8+h%9*.12,
  angle=math.rad(h%360),large=large}
end
function Cave:floor(x,z)
 local sx=(self.seed%8191)*.137
 local sz=(math.floor(self.seed/8191)%8191)*.153
 return 11+math.noise(x*.017+sx,z*.017+sz,2.71)*4.1+math.noise(x*.048+sx,z*.048+sz,4.83)*.65
end
function Cave:hub(cx,cz)
 local n=self:node(cx,cz)
 return {x=n.x,z=n.z,floor=self:floor(n.x,n.z),clearance=n.crown}
end
function Cave:neighborhood(cx,cz)
 local k=cx..":"..cz
 if self.cache[k] then return self.cache[k] end
 local nodes,links={},{}
 local reach=if self.organic then 2 else 1
 for z=cz-reach,cz+reach do for x=cx-reach,cx+reach do
  if self:valid(x,z) then
   local a=self:node(x,z)
   table.insert(nodes,a)
   for axis=1,(if self.organic then 4 else 2) do
    local u,v=x+(if axis==2 then 0 else 1),z+(if axis==1 then 0 elseif axis==4 then -1 else 1)
    if self:linked(x,z,u,v) then
     local b=self:node(u,v)
     local dx,dz=b.x-a.x,b.z-a.z
     local len=math.sqrt(dx*dx+dz*dz)
     local h=hash(self.seed,x+axis*771,z-axis*331)
     local bend=if self.organic then (h%101-50)*.105 else (h%19-9)*.24
     table.insert(links,{ax=a.x,az=a.z,bx=b.x,bz=b.z,
      mx=(a.x+b.x)*.5-dz/len*bend,mz=(a.z+b.z)*.5+dx/len*bend,
      width=if self.organic then 3.1+h%29*.085 else 3.25+h%11*.065,height=if self.organic then 4.7+bit32.rshift(h,8)%23*.16 else 4.5+bit32.rshift(h,8)%11*.10})
    end
   end
  end
 end end
 if self.count>=256 then table.clear(self.cache); self.count=0 end
 local data={nodes=nodes,links=links}
 self.cache[k]=data; self.count+=1
 return data
end
local function segment(x,z,ax,az,bx,bz)
 local dx,dz=bx-ax,bz-az
 local t=math.clamp(((x-ax)*dx+(z-az)*dz)/math.max(.001,dx*dx+dz*dz),0,1)
 return math.sqrt((x-ax-dx*t)^2+(z-az-dz*t)^2)
end
function Cave:sample(x,z)
 local cx,cz=math.floor(x/S),math.floor(z/S)
 local floor=self:floor(x,z)
 if not self:valid(cx,cz) then return floor,0 end
 local net=self:neighborhood(cx,cz)
 local sx=(self.seed%8191)*.137
 local sz=(math.floor(self.seed/8191)%8191)*.153
 local rough=math.noise(x*.19+sx,z*.19+sz,8.1)
 local h=0
 for _,n in ipairs(net.nodes) do
  local dx,dz=x-n.x,z-n.z
  if self.organic and (math.abs(dx)>30 or math.abs(dz)>30) then continue end
  local cs,sn=math.cos(n.angle),math.sin(n.angle)
  local u,v=dx*cs-dz*sn,(dx*sn+dz*cs)/n.stretch
  local d=math.sqrt(u*u+v*v)
  if n.large then d=math.min(d,math.sqrt((u-n.r*.39)^2+(v+n.r*.22)^2)+n.r*.19) end
  -- A broad flat core prevents narrow room entrances at voxel scale.
  h=math.max(h,(1-smooth(n.r*.64,n.r+1.0,d+rough*.48))*n.crown)
  if dx*dx+dz*dz<=3.15^2 then h=math.max(h,4.8) end
  -- Regional variation: occasional vaulted halls and asymmetric side chambers.
  local hx,hz=math.floor(n.x/S),math.floor(n.z/S)
  local variant=hash(self.seed,hx+1831,hz-2903)%12
  if self.organic then
   if n.large then
    local side=if variant%2==0 then 1 else -1
    local pocket=math.sqrt(((u-side*n.r*.48)*.85)^2+((v+n.r*.30)*1.17)^2)
    h=math.max(h,(1-smooth(n.r*.35,n.r*.84,pocket+rough*.95))*n.crown*.87)
   end
  elseif variant<=2 then
   local radius=if variant==0 then 11.4 else 8.4
   local crown=if variant==0 then 13.6 else 9.1
   local hall=math.sqrt((u*.83)^2+(v*.88)^2)
   h=math.max(h,(1-smooth(radius*.53,radius+1,hall+rough*.72))*crown)
  elseif variant<=5 then
   local side=if variant%2==0 then 1 else -1
   local pocket=math.sqrt((u-side*4.1)^2+(v+2.8)^2)
   h=math.max(h,(1-smooth(3.2,6.2,pocket+rough*.6))*7.2)
  end
 end
 for _,l in ipairs(net.links) do
  if self.organic and (x<math.min(l.ax,l.mx,l.bx)-8 or x>math.max(l.ax,l.mx,l.bx)+8 or z<math.min(l.az,l.mz,l.bz)-8 or z>math.max(l.az,l.mz,l.bz)+8) then continue end
  local d=math.min(segment(x,z,l.ax,l.az,l.mx,l.mz),segment(x,z,l.mx,l.mz,l.bx,l.bz))
  -- Walkable core at least 5.6 m wide, independent of noise.
  local wall=(1-smooth(l.width*.86,l.width+1.2,d+rough*.35))*l.height
  if d<=2.8 then wall=math.max(wall,4.5) end
  h=math.max(h,wall)
 end
 -- Keep rock at the external land boundary, never an open void.
 local b=self.bounds
 local edge=math.min(x-b.minX*S,(b.maxX+1)*S-x,z-b.minZ*S,(b.maxZ+1)*S-z)
 h*=smooth(.5,3,edge)
 -- Organic vaults must keep an intact ceiling below the upper terrain band (-184 studs).
 if self.organic then h=math.min(h,math.max(0,27-floor)) end
 return floor,h
end
return Cave
