-- Distances are studs (4 studs = 1 metre). Links span at most one metre between post faces.
local F={MaxSpan=4,PostWidth=.8,GateHalf=2.6}
function F.is(kind) return kind=="wood_fence" or kind=="wood_gate" end
function F.ends(kind,x,y,z,angle)
 if kind=="wood_fence" then return {{x=x,y=y,z=z}} end
 local ux,uz=math.cos(angle),-math.sin(angle)
 return {{x=x-ux*F.GateHalf,y=y,z=z-uz*F.GateHalf,ux=-ux,uz=-uz},{x=x+ux*F.GateHalf,y=y,z=z+uz*F.GateHalf,ux=ux,uz=uz}}
end
function F.link(a,b)
 local dx,dz=b.x-a.x,b.z-a.z; local d=math.sqrt(dx*dx+dz*dz)
 if d<F.PostWidth-.05 or math.sqrt((d-F.PostWidth)^2+(a.y-b.y)^2)>F.MaxSpan+1e-5 or math.abs(a.y-b.y)>1.5 then return nil end
 if a.ux and (dx*a.ux+dz*a.uz)/d<.65 then return nil end
 if b.ux and (-dx*b.ux-dz*b.uz)/d<.65 then return nil end
 return d
end
function F.best(a,b)
 local u,v,best=nil,nil,math.huge
 for _,p in ipairs(a) do for _,q in ipairs(b) do
  local d=F.link(p,q)
  if d and d<best then u,v,best=p,q,d end
 end end
 return u,v
end
return F
