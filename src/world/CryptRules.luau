local R={floor=-36,pit=-66,rows={166,153,140},columns={{123,-64},{113,-68},{103,-61},{93,-67},{83,-63}},ruinWeight=1,cryptWeight=1}
function R.height(t,i)
 local phase=(t-(i-1)*.65)%3.6
 return math.clamp(math.min(phase,1.65-phase)/.25,0,1)*3.5
end
function R.underground(x,y,z)
 return y>=-71 and z>=-126 and z<=-2 and ((x>=-60 and x<=60) or (x>=60 and x<=240 and math.abs(z+64)<=12))
end
function R.steps(s,x,z,landed)
 if not landed then s.lastX=nil; return 0 end
 if not s.lastX then s.lastX=x;s.lastZ=z;s.walk=0; return 40 end
 s.walk+=math.sqrt((x-s.lastX)^2+(z-s.lastZ)^2)
 s.lastX=x;s.lastZ=z
 local n=math.floor(s.walk/3); s.walk-=n*3; return n
end

-- LAB-style open staircase, with a covered switchback to the saved chamber.
function R.entrance(top)
 local plan={parts={},cuts={},torches={}}
 local function box(name,x,y,z,sx,sy,sz,shade)
  table.insert(plan.parts,{name,x,y,z,sx,sy,sz,shade or "stone"})
 end
 local function cut(x0,x1,y0,y1,z0,z1)
  table.insert(plan.cuts,{x0,x1,y0,y1,z0,z1})
 end
 local floor=R.floor
 local depth=math.min(36,math.max(4,top-1))
 local halfway=top-depth
 local function stairs(x0,x1,z,startY,endY,open)
  local steps=math.max(1,math.ceil(startY-endY))
  local width=math.abs(x1-x0)/steps
  for i=1,steps do
   local a=x0+(x1-x0)*(i-1)/steps; local b=x0+(x1-x0)*i/steps
   local y=startY+(endY-startY)*i/steps
   box("Descent",(a+b)/2,y-.8,z,width,1.6,20)
   cut(math.min(a,b),math.max(a,b),y-1,if open then 256 else y+12,z-12,z+12)
   if not open then
    box("TunnelRoof",(a+b)/2,y+11.5,z,width,1,24,"dark")
    for _,s in ipairs({-1,1}) do box("TunnelWall",(a+b)/2,y+5,z+s*11,width,12,2,"dark") end
   end
  end
 end
 local function level(x0,x1,z0,z1,y,openSides)
  local x,z=(x0+x1)/2,(z0+z1)/2
  box("Landing",x,y-.8,z,x1-x0,1.6,z1-z0)
  box("TunnelRoof",x,y+11.5,z,x1-x0,1,z1-z0,"dark")
  cut(x0-2,x1+2,y-1,y+12,z0-2,z1+2)
  if not openSides.w then box("TunnelWall",x0-1,y+5,z,2,12,z1-z0,"dark") end
  if not openSides.e then box("TunnelWall",x1+1,y+5,z,2,12,z1-z0,"dark") end
  if not openSides.n then box("TunnelWall",x,y+5,z0-1,x1-x0,12,2,"dark") end
  if not openSides.s then box("TunnelWall",x,y+5,z1+1,x1-x0,12,2,"dark") end
 end
 stairs(236,180,0,top,halfway,true)
 for _,s in ipairs({-1,1}) do
  box("StairCheek",208,(top+halfway)/2,12*s,56,depth+2,4,"dark")
  box("GatePier",234,top+5,10*s,4,10,4)
  box("GateCap",234,top+10,10*s,5,1,5,"dark")
  table.insert(plan.torches,{202,top-depth*34/56+3,10*s,-s})
 end
 box("GateLintel",234,top+11,0,5,2,25)
 if depth>11 then box("EntranceHeader",179,(halfway+11+top)/2,0,2,depth-11,24,"dark") end
 box("Threshold",239,top-.5,0,6,1,20,"dark")
 level(160,180,-10,10,halfway,{e=true,s=true})
 level(160,180,10,26,halfway,{n=true,s=true})
 level(160,180,26,46,halfway,{n=true,e=true})
 stairs(180,264,36,halfway,floor,false)
 level(264,284,26,46,floor,{w=true,n=true})
 level(264,284,10,26,floor,{n=true,s=true})
 level(264,284,-10,10,floor,{s=true,w=true})
 level(180,264,-10,10,floor,{w=true,e=true})
 table.insert(plan.torches,{170,halfway+3,-10,1})
 table.insert(plan.torches,{222,(halfway+floor)/2+3,26,1})
 table.insert(plan.torches,{274,floor+3,46,-1})
 return plan
end
-- Clip to the one regenerated terrain chunk, preserving everything outside.
function R.cutCells(cut,sx,sy,sz,cx,cz)
 local x0,z0=cx*64,cz*64
 local function lo(v,origin) return math.floor((v-origin)/4)+1 end
 local function hi(v,origin) return math.ceil((v-origin)/4) end
 local a,b=math.max(1,lo(sx+cut[1],x0)),math.min(16,hi(sx+cut[2],x0))
 local c,d=math.max(1,lo(sy+cut[3],-24)),math.min(34,hi(sy+cut[4],-24))
 local e,f=math.max(1,lo(sz+cut[5],z0)),math.min(16,hi(sz+cut[6],z0))
 if a>b or c>d or e>f then return nil end
 return a,b,c,d,e,f
end
function R.entranceContains(x,y,z,top)
 local depth=math.min(36,math.max(4,top-1))
 local half=top-depth
 if x>=180 and x<=236 and math.abs(z)<=12 then
  local floorY=top-depth*(236-x)/56
  if y>=floorY-4 and y<top-1 then return true end
 end
 if x>=158 and x<=182 and z>=-12 and z<=48 and y>=half-3 and y<=half+13 and y<top-1 then return true end
 if x>=180 and x<=264 and z>=24 and z<=48 then
  local floorY=half+(R.floor-half)*(x-180)/84
  if y>=floorY-3 and y<=floorY+13 then return true end
 end
 return y>=R.floor-3 and y<=R.floor+14 and ((x>=264 and x<=286 and z>=-12 and z<=48) or (x>=180 and x<=264 and math.abs(z)<=12))
end
-- Walk down a clear aisle before turning toward the tomb. Pillars sit at z = ±35.
function R.homePath(x,z)
 local path={}
 if math.abs(z)>29 then
  for _,cx in ipairs({-39,1,41}) do
   if math.abs(x-cx)<6 then
    x=cx+(if x<cx then -7 else 7)
    table.insert(path,{x,z})
   end
  end
 end
 if math.abs(z)>.05 then table.insert(path,{x,0}) end
 table.insert(path,{-14,0})
 return path
end
return R

