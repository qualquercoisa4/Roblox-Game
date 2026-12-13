-- Deep network v1: broad irregular vaults joined by curved, branching veins.
-- Coordinates in studs. This generator is separate and never changes normal caves.
local D={}
D.__index=D
D.MinY=-640; D.MaxY=-432; D.Cell=256
local function hash(seed,x,z)
 local h=bit32.bxor(seed,bit32.band(x*73856093,0x7fffffff),bit32.band(z*19349663,0x7fffffff))
 return bit32.band(bit32.bxor(h,bit32.rshift(h,13))*16807,0x7fffffff)
end
local function smooth(a,b,x) local t=math.clamp((x-a)/(b-a),0,1); return t*t*(3-2*t) end
local function segment(x,z,a,b)
 local dx,dz=b.x-a.x,b.z-a.z
 local t=math.clamp(((x-a.x)*dx+(z-a.z)*dz)/math.max(.001,dx*dx+dz*dz),0,1)
 return math.sqrt((x-a.x-dx*t)^2+(z-a.z-dz*t)^2)
end
function D.new(seed,b)
 return setmetatable({seed=seed,b=b,cache={},count=0,sx=seed%8191*.137,sz=math.floor(seed/8191)%8191*.153},D)
end
function D:valid(cx,cz) local b=self.b; return cx>=b.minX and cx<=b.maxX and cz>=b.minZ and cz<=b.maxZ end
function D:node(bx,bz)
 local cx,cz=bx*4+2,bz*4+2
 if not self:valid(cx,cz) then return nil end
 local h=hash(self.seed,bx+431,bz-719)
 return {x=cx*64+32+(h%17-8),z=cz*64+32+(bit32.rshift(h,8)%17-8),cx=cx,cz=cz,r=86+h%28,rz=76+bit32.rshift(h,13)%34,crown=78+h%33,angle=math.rad(h%360)}
end
function D:parent(x,z)
 if x==0 and z==0 then return 0,0 end
 if x~=0 and (z==0 or hash(self.seed,x+11,z+17)%2==0) then return x-math.sign(x),z end
 return x,z-math.sign(z)
end
function D:linked(x,z,u,v)
 local a,b=self:parent(x,z); local c,d=self:parent(u,v)
 return (a==u and b==v) or (c==x and d==z) or hash(self.seed,math.min(x,u)+127,math.min(z,v)+(if x==u then 851 else 191))%100<54
end
function D:network(bx,bz)
 local k=bx..":"..bz; if self.cache[k] then return self.cache[k] end
 local nodes,veins={},{}
 for z=bz-2,bz+2 do for x=bx-2,bx+2 do
  local a=self:node(x,z); if not a then continue end
  table.insert(nodes,a)
  for axis=1,2 do
   local u,v=x+(if axis==1 then 1 else 0),z+(if axis==2 then 1 else 0)
   local b=self:node(u,v)
   if b and self:linked(x,z,u,v) then
    local dx,dz=b.x-a.x,b.z-a.z; local len=math.sqrt(dx*dx+dz*dz)
    local h=hash(self.seed,x+axis*479,z-axis*821); local bend=(h%61-30)*1.2
    local points={a}
    for i=1,5 do local t=i/6; local wave=math.sin(t*math.pi)*bend+math.sin(t*math.pi*2)*bend*.26; table.insert(points,{x=a.x+dx*t-dz/len*wave,z=a.z+dz*t+dx/len*wave}) end
    table.insert(points,b)
    local width=18+h%12
    for i=1,#points-1 do table.insert(veins,{a=points[i],b=points[i+1],w=width+math.sin(i)*3,h=28+h%15}) end
    -- Smaller vein branches reunite with the main passage, forming natural loops.
    if h%3~=0 then
     local p,q=points[2],points[6]
     local mid={x=(p.x+q.x)*.5+dz/len*(28+h%24),z=(p.z+q.z)*.5-dx/len*(28+h%24)}
     table.insert(veins,{a=p,b=mid,w=11+h%5,h=24}); table.insert(veins,{a=mid,b=q,w=11+h%5,h=24})
    end
   end
  end
 end end
 if self.count>=96 then table.clear(self.cache); self.count=0 end
 local net={nodes=nodes,veins=veins}; self.cache[k]=net; self.count+=1; return net
end
function D:sample(x,z)
 local floor=-612+math.noise(x*.004+self.sx,z*.004+self.sz,5)*16+math.noise(x*.012+self.sx,z*.012+self.sz,8)*4
 if not self:valid(math.floor(x/64),math.floor(z/64)) then return floor,0 end
 local net=self:network(math.floor(x/256),math.floor(z/256))
 local rough=math.noise(x*.018+self.sx,z*.018+self.sz,11)*8
 local height=0
 for _,n in ipairs(net.nodes) do
  local dx,dz=x-n.x,z-n.z
  if math.abs(dx)>145 or math.abs(dz)>145 then continue end
  local co,si=math.cos(n.angle),math.sin(n.angle)
  local u,v=dx*co-dz*si,dx*si+dz*co
  local d=math.sqrt((u/n.r)^2+(v/n.rz)^2)
  d=math.min(d,math.sqrt(((u-n.r*.36)/(n.r*.76))^2+((v+n.rz*.23)/(n.rz*.76))^2)+.12)
  height=math.max(height,(1-smooth(.66,1.06,d+rough/100))*n.crown)
 end
 for _,e in ipairs(net.veins) do
  if x<math.min(e.a.x,e.b.x)-40 or x>math.max(e.a.x,e.b.x)+40 or z<math.min(e.a.z,e.b.z)-40 or z>math.max(e.a.z,e.b.z)+40 then continue end
  local dist=segment(x,z,e.a,e.b)
  height=math.max(height,(1-smooth(e.w*.48,e.w+6,dist+rough*.25))*e.h)
 end
 return floor,math.clamp(height,0,-440-floor)
end
function D:gate(cx,cz)
 if cx%8~=2 or cz%8~=2 or not self:valid(cx,cz) then return nil end
 return self:node(math.floor(cx/4),math.floor(cz/4))
end
function D.canBreak(power) return type(power)=="number" and power>=3 end -- 1 power = 10% mining strength
return D
