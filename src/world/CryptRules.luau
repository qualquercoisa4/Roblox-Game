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
return R

