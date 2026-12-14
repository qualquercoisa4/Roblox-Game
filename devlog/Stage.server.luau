-- Private recording stage. No production systems, data stores or teleport calls.
local Players=game:GetService("Players")
Players.CharacterAutoLoads=false
local terrain=workspace.Terrain
terrain:Clear()
local function smooth(t) t=math.clamp(t,0,1); return t*t*(3-2*t) end
local function mountain(x,z)
 local plateau=(1-smooth((math.abs(x)-23)/57))*smooth((z+32)/24)*(1-smooth((z-38)/75))
 local h=4+32*plateau
 local valley=smooth((math.abs(x)-27)/32)+smooth((-z-13)/30)
 return h+math.noise(x/67,z/59,3.2)*14*math.clamp(valley,0,1)+math.noise(x/27,z/34,8)*5*math.clamp(valley,0,1)
end
local function level(x,z)
 return 4+math.noise(x/35,z/48,2.3)*5*smooth((math.sqrt(x*x+z*z)-32)/30)
end
local function landscape(cx,width,heightFn,maxY)
 local step=4
 local x0=cx-width/2; local z0=-width/2; local y0=-16
 local nx=width/step; local ny=(maxY-y0)/step
 -- Write in narrow strips to bound memory.
 for ix=0,nx-1,8 do
  local n=math.min(8,nx-ix); local mats,occ={},{}
  for i=1,n do
   mats[i]={};occ[i]={}
   for j=1,ny do mats[i][j]={};occ[i][j]={} end
   for k=1,nx do
    local x=x0+(ix+i-.5)*step; local z=z0+(k-.5)*step
    local h=heightFn(x-cx,z)
    for j=1,ny do
     local bottom=y0+(j-1)*step; local fill=math.clamp((h-bottom)/step,0,1)
     occ[i][j][k]=fill
     mats[i][j][k]=if fill==0 then Enum.Material.Air elseif h-bottom<5 then Enum.Material.Grass elseif h-bottom<15 then Enum.Material.Ground else Enum.Material.Rock
    end
   end
  end
  terrain:WriteVoxels(Region3.new(Vector3.new(x0+ix*step,y0,z0),Vector3.new(x0+(ix+n)*step,maxY,z0+width)),step,mats,occ)
  task.wait()
 end
end
landscape(0,320,mountain,80)
landscape(360,192,level,32)
landscape(1440,192,level,32)
workspace:SetAttribute("TrailerReady",true)
