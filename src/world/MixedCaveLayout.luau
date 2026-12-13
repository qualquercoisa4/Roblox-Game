-- Keep both generator implementations; blend only on the new side of seams.
local H=if script then require(script.Parent:WaitForChild("GenerationHistory")) else require("../shared/GenerationHistory")
local C=if script then require(script.Parent:WaitForChild("CaveLayout")) else require("./CaveLayout")
local D=if script then require(game:GetService("ReplicatedStorage"):WaitForChild("DeepLayout")) else require("../shared/DeepLayout")
local M={}
function M.normal(seed,offset,layout)
 local old,new=C.new(seed,offset,layout.bounds,false),C.new(seed,offset,layout.bounds,true)
 if #layout.generationHistory.layers.cave.epochs==0 then return new end
 local distance=H.distance(layout,"cave",3)
 local obj={}
 function obj:hub(cx,cz)
  return (if H.versionAt(layout,"cave",cx,cz)==1 then old else new):hub(cx,cz)
 end
 function obj:sample(x,z)
  local cx,cz=math.floor(x/16),math.floor(z/16)
  if H.versionAt(layout,"cave",cx,cz)==1 then return old:sample(x,z) end
  local f,h=new:sample(x,z); local d=distance(x*4,z*4)
  if d>=128 or not new:valid(cx,cz) then return f,h end
  local _,a=old:sample(x,z)
  local w=H.smooth(0,12,d); local tail=1-H.smooth(64,128,d)
  local u,v=old:hub(cx,cz),new:hub(cx,cz)
  local bridge=(1-H.smooth(2.9,4.5,H.segment(x,z,u.x,u.z,v.x,v.z)))*5
  return f,math.max(h*w,a*tail,bridge*w*tail)
 end
 return obj
end
function M.deep(seed,layout)
 local old,new=D.new(seed,layout.bounds,false),D.new(seed,layout.bounds,true)
 if #layout.generationHistory.layers.deep.epochs==0 then return new end
 local distance=H.distance(layout,"deep",9)
 local obj={}
 function obj:valid(cx,cz) return new:valid(cx,cz) end
 function obj:gate(cx,cz)
  return (if H.versionAt(layout,"deep",cx,cz)==1 then old else new):gate(cx,cz)
 end
 function obj:node(bx,bz)
  local a=old:node(bx,bz)
  if a and H.versionAt(layout,"deep",math.floor(a.x/64),math.floor(a.z/64))==1 then return a end
  return new:node(bx,bz)
 end
 function obj:sample(x,z)
  local cx,cz=math.floor(x/64),math.floor(z/64)
  if H.versionAt(layout,"deep",cx,cz)==1 then return old:sample(x,z) end
  local f,h=new:sample(x,z); local d=distance(x,z)
  if d>=512 or not new:valid(cx,cz) then return f,h end
  local _,a=old:sample(x,z)
  local w=H.smooth(0,16,d); local tail=1-H.smooth(256,512,d)
  local bridge=0
  local bx,bz=math.floor(x/256),math.floor(z/256)
  for dx=-1,1 do for dz=-1,1 do
   local u,v=old:node(bx+dx,bz+dz),new:node(bx+dx,bz+dz)
   if u and v then bridge=math.max(bridge,(1-H.smooth(10,18,H.segment(x,z,u.x,u.z,v.x,v.z)))*28) end
  end end
  return f,math.max(h*w,a*tail,bridge*w*tail)
 end
 return obj
end
return M
