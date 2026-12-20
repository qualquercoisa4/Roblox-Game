-- ViewportFrames do not run world particles. Reuse the actual contact and
-- combat samples, keeping all geometry local to the current inspection.
local RS=game:GetService("ReplicatedStorage")
local contacts=require(RS:WaitForChild("CharacterEffects"))
local shard=require(RS:WaitForChild("ShardMotion"))
local FX={}
local V,F,R=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos,pi=math.sin,math.cos,math.pi
local white=Color3.new(1,1,1)
local function chip(m,color)
 local p=Instance.new("WedgePart")
 p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false
 p.Color=color; p.Material=Enum.Material.Neon; p.CastShadow=false
 p.Size=V(.1,.1,.1); p.Transparency=1; p.Parent=m
 return p
end
function FX.preview(m,rig,item,color)
 local i,kind=item.index,item.base
 local walk,run=kind=="step",kind=="run"
 local hit,spawn=kind=="hit",kind=="spawn"
 local reduced=game:GetService("GuiService").ReducedMotionEnabled
 local start=os.clock()
 rig.Parent=m
 local body={}
 for _,p in ipairs(rig:GetChildren()) do
  if p~=rig.PrimaryPart then
   local arm=p.Name:find("Arm") or p.Name:find("Hand")
   local leg=p.Name:find("Leg") or p.Name:find("Foot")
   p.Color=if p.Name=="Head" then Color3.fromRGB(181,195,210) else Color3.fromRGB(61,79,103)
   table.insert(body,{part=p,rest=p.CFrame,sign=if p.Name:find("Left") then -1 else 1,arm=arm,leg=leg})
  end
 end
 local count=if walk then 18 elseif reduced then 12 else 30
 local pool={}
 for j=1,count do
  local p=chip(m,color:Lerp(white,(j%4)*.19))
  if walk and i<3 then p.Material=Enum.Material.SmoothPlastic end
  pool[j]={part=p}
 end
 local step=-1
 local cursor=0
 local function contact(_,_,_,col,alpha,life,cf,size,goal,finish,height)
  cursor=cursor%count+1
  local e=pool[cursor]
  e.start,e.goal,e.size,e.finish,e.height=cf,goal,size,finish,height
  e.alpha,e.life,e.birth=alpha,life*1.45,step*.31
  e.part.Color=col
 end
 return function()
  local time=(os.clock()-start)*(if reduced then .55 else 1)
  local phase=time%(if hit then 1.55 else 2.55)
  local u=math.clamp((phase-.45)/1.32,0,1)
  local stride=time*pi/(if run then .225 else .31)
  local face=R(0,if run then 2.03 elseif walk then 2.58 else pi,0)
  local fade,lift,lean=0,0,0
  if walk or run then
   lift=.16*math.abs(sin(stride))
   if run then lean=-.17 end
  elseif hit then lean=.28*sin(pi*math.min(1,u*4))
  elseif spawn then fade=1-math.min(1,u*2); lift=fade*1.25
  else fade=math.min(1,u*3)*(1-math.clamp((phase-2)*3,0,1)); lift=-fade*.75 end
  for _,b in ipairs(body) do
   local joint=CFrame.identity
   if (walk or run) and (b.leg or b.arm) then
    local h=if b.arm then 1 else -.94
    local swing=cos(stride)*b.sign*(if run then .77 else .48)*(if b.arm then -1 else 1)
    joint=F(0,h,0)*R(swing,0,0)*F(0,-h,0)
   end
   b.part.CFrame=face*F(0,lift,0)*R(lean,0,0)*joint*b.rest
   b.part.Transparency=fade
  end
  if walk and math.floor(time/.31)~=step then
   step=math.floor(time/.31)
   local side=if step%2==0 then 1 else -1
   local mat=if i==2 then Enum.Material.Grass elseif i==3 then Enum.Material.Ice else Enum.Material.Sand
   contacts.previewContact(face*F(side*.5,-3.37,-1),mat,color,contact)
  end
  for j,e in ipairs(pool) do
   local p=e.part
   local a=j*2.39996
   if walk then
    if e.birth then
     local age=math.min(1,(time-e.birth)/e.life)
     contacts.sample(e,age)
     if i==8 then p.CFrame+=V(0,1.3*age,0) end
    end
   elseif run then
    local k=if i==4 then math.ceil(j/2) else j
    local t=(time*.83+k*.137)%1
    local z=t*4.1
    local y=-1.65+sin(k*4.8)*.96+1.7*t
    local x=cos(k*3.3)
    p.Transparency=t*t
    if i==16 then
     y=-1+sin(z*1.62-time*4)+.26*(j%3)
     x=.25*(j%3); p.Size=V(.11,.32,.72)
     p.Color=color:Lerp(Color3.fromRGB(133,94,255),.5+.5*sin(z+time))
    elseif i==4 then
     local side=if j%2==0 then 1 else -1
     x+=side*.16; p.Size=V(.4,.06,.45)
     p.CFrame=face*F(x,y,z)*R(0,0,side*sin(time*16+k))
     continue
    else
     p.Size=if i==14 then V(.19,.08,.36) else V(.13,.13,.13)
    end
    p.CFrame=face*F(x,y,z)*R(if i==16 then 0 else time*4,a*(if i==16 then 0 else 1),0)
   elseif hit then
    local t=(phase-.45)/.69
    if t<0 or t>=1 then p.Transparency=1; continue end
    local ray=V(cos(a),sin(a),0)
    e.at=V(0,.4,1); e.velocity=ray*(5+j%5)+V(0,if i==10 then 3 else 0,0)
    e.gravity=if i==10 then 19 else 0
    e.rotation=R(0,0,a-pi/2); e.spin=if i==9 then 0 else j%8
    e.size=if i==9 then V(.09,1.6,.13) elseif i==15 then V(.34,.48,.21) else V(.17,.7,.23)
    p.CFrame=shard(e,t*.69,t)
   else
    local t=math.clamp((u-.1*(j%3))/.8,0,1)
    local radius=if i==12 then 3.9*(1-t)^2 else (.6+2.7*t)
    local angle=a+t*(if i==12 then 8 elseif i==18 then 5 else 1.4)
    local y=if spawn then -3.4+6.7*t elseif i==12 then sin(a)*radius*.6 else sin(a*4)*2.3*t+sin(pi*t)
    p.Transparency=1-math.sqrt(math.max(0,sin(pi*t)))
    p.Size=if i==11 then V(.38,1.1,.34) elseif i==5 or i==6 then V(.35,.09,.54) elseif i==17 then V(.1,1,.1) else V(.22,.18,.48)
    p.CFrame=F(radius*cos(angle),y,radius*sin(angle))*R(t*4,angle,t*5)
   end
  end
 end
end
return FX
