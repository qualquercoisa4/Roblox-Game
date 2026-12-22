-- Every recipe uses studs relative to its event, with +Z trailing the avatar.
-- Geometry and timing are identical in the Ateliê WorldModel and in Workspace.
local RunService=game:GetService("RunService")
local GuiService=game:GetService("GuiService")
local touch=game:GetService("UserInputService").TouchEnabled
local Art=require(script.Parent:WaitForChild("AtelierArt"))

local FX={}
local V,F,R=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos,pi=math.sin,math.cos,math.pi
local C=Color3.fromRGB
local white=C(255,255,255)
local wedge,block,orb,crystal=Enum.PartType.Wedge,Enum.PartType.Block,Enum.PartType.Ball,Enum.PartType.CornerWedge
local recipes={}

local function radial(angle,radius,height)
 return V(cos(angle)*radius,height,sin(angle)*radius)
end

local function line(a,b,width,depth)
 return CFrame.lookAt((a+b)*.5,b),V(width,depth,(b-a).Magnitude+.016)
end

local function piece(parts,shape,color,life,path,delay,matte,opacity)
 parts[#parts+1]={shape=shape,color=color,life=life,path=path,delay=delay or 0,matte=matte,opacity=opacity or 1}
end

local function segment(parts,color,life,width,depth,ends,delay)
 piece(parts,block,color,life,function(t)
  local a,b=ends(t)
  return line(a,b,width*(1-.47*t),depth*(1-.47*t))
 end,delay)
end

-- Passos de poeira: a low rolling fan of soft, overlapping faceted puffs.
recipes[1]=function(p,c)
 for j=1,5 do
  local x=(j-3)*.21
  piece(p,crystal,c:Lerp(C(238,200,145),j*.09),.56,function(t)
   local size=.27+.34*t
   return F(x*(.45+t),.13+.3*t,.08+t*(.8+math.abs(x)))*R(t*.8,j,0),V(size,size*.69,size)
  end,(j%2)*.045,true,.71)
 end
end

-- Passos de folhas: angular leaves peel off the sole and tumble backwards.
recipes[2]=function(p,c)
 for j=1,5 do
  local side=if j%2==0 then -1 else 1
  piece(p,wedge,c:Lerp(C(187,225,99),j*.10),.74,function(t)
   local fall=sin(pi*t)
   return F(side*(.12+t*j*.2),.13+fall*(.38+j*.09),t*(.56+j*.18))
    *R(t*5,j+t*3,side*t*4),V(.26,.065,.49)*(1-.48*t)
  end,(j-1)*.026,true)
 end
end

-- Passos glaciais: a feather of ice grows flat against the contact surface.
recipes[3]=function(p,c)
 for j=-3,3 do
  local angle=j*.36
  piece(p,wedge,c:Lerp(white,.24+math.abs(j)*.14),.6,function(t)
   local reach=.28+.8*math.sqrt(t)
   return R(0,angle,0)*F(0,.085,reach*.55)*R(0,pi,0),V(.14,.12,reach)*(1-.33*t)
  end,math.abs(j)*.025)
 end
end

-- Rastro de borboletas: complete pairs of wings flutter on diverging paths.
recipes[4]=function(p,c)
 for j=1,3 do
  local side=if j==2 then -1 else 1
  for wing=-1,1,2 do
   piece(p,wedge,c:Lerp(white,if wing==1 then .46 else .21),.82,function(t)
    local flap=sin(t*38+j)*.98
    local body=F(side*(j*.18+.65*t),.37+1.18*t+.16*sin(t*9+j),.15+t*(1.25+j*.28))
    return body*R(0,side*.48,0)*R(0,0,wing*flap)*F(wing*.15,0,0)*R(0,wing*pi/2,0),
     V(.27,.075,.35)*(1-.31*t)
   end,(j-1)*.065,true)
  end
 end
end

-- Morte em flores: an open blossom unfurls and sheds its own petals.
recipes[5]=function(p,c)
 piece(p,orb,C(255,213,115),.56,function(t)
  local size=.18+.43*sin(pi*t*.75)
  return F(0,-.43,0),V(size,.12,size)
 end)
 for j=1,7 do
  local angle=j*2*pi/7
  for tip=0,1 do
   piece(p,wedge,c:Lerp(C(255,196,219),.28+tip*.38),.95,function(t)
    local reach=.29+1.73*t+tip*.32
    local pos=radial(angle,reach,-.46+sin(pi*t)*(.38+tip*.26)+tip*.32*t)
    return F(pos)*R(0,-angle-pi/2,0)*R(-.42+t*.62,0,t*tip),V(.34,.125,.57)*(1-.45*t)
   end,tip*.09,true)
  end
 end
end

-- Renascimento da natureza: stems grow from the ground in a rising spiral.
recipes[6]=function(p,c)
 for j=1,7 do
  local angle=j*2.39996
  local base=radial(angle,.31+j*.19,0)
  local function tip(t)
   return base+radial(angle+t*.62,.38*t,(1+j*.42)*math.sqrt(t))
  end
  segment(p,c:Lerp(C(47,111,50),.54),.86,.09,.09,function(t)
   return base,tip(math.max(.005,t))
  end,(j-1)*.057)
  piece(p,wedge,c:Lerp(C(202,255,113),.55),.86,function(t)
   return F(tip(t))*R(.3,-angle+t*2,.52),V(.22,.09,.46)*(.45+.55*t)
  end,(j-1)*.057,true)
 end
end

-- Faíscas metálicas: long hot filings ricochet in a narrow lateral spray.
recipes[7]=function(p,c)
 for j=1,8 do
  local angle=(j-4.5)*.21
  segment(p,c:Lerp(C(255,231,179),j*.083),.34,.08,.075,function(t)
   local u=t*(2-t)
   local head=radial(angle,(.28+u*(1.25+j*.17))*(if j%2==0 then -1 else 1),.15+sin(pi*t)*(.24+j*.1))
   return head*.58,head
  end,(j%2)*.022)
 end
end

-- Passos de brasas: slow coals lift vertically out of dark cinders.
recipes[8]=function(p,c)
 for j=1,4 do
  local angle=j*2.39996
  piece(p,crystal,C(86,44,39),.52,function(t)
   return F(radial(angle,.13+.53*t,.11+.12*sin(pi*t)))*R(t*2,j,0),V(.22,.15,.21)*(1-.56*t)
  end,0,true)
  piece(p,orb,c:Lerp(C(255,156,64),.6),.69,function(t)
   return F(radial(angle,.14+.32*t,.12+1.39*t)),V(.17,.21,.17)*(1-.72*t)
  end,(j-1)*.053)
 end
end

-- Impacto elétrico: connected zigzags grow outwards in two quick pulses.
recipes[9]=function(p,c)
 for branch=1,4 do
  local angle=branch*pi*.5+.27
  for j=1,4 do
   segment(p,c:Lerp(white,if j%2==0 then .28 else .69),.31,.095,.095,function(t)
    local reach=.38+.82*math.sqrt(t)
    local function node(k)
     return R(0,angle,0)*V(if k==0 then 0 else (k%2-.5)*.61,k*.27*reach,-k*.59*reach)
    end
    return node(j-1),node(j)
   end,(j-1)*.033+(branch%2)*.043)
  end
 end
end

-- Impacto vulcânico: a jagged crown erupts, followed by heavy lava bombs.
recipes[10]=function(p,c)
 for j=1,6 do
  local a=j*pi/3
  piece(p,wedge,C(98,43,35):Lerp(c,.22),.66,function(t)
   local h=.23+(j%3)*.27+sin(pi*t)*.92
   return F(radial(a,.38+1.2*t,h*.34-.24))*R(0,-a+pi/2,.09),
    V(.42,h,.52)*(1-.31*t)
  end,0,true)
  piece(p,crystal,c:Lerp(C(255,136,42),.64),.55,function(t)
   return F(radial(a,.33+1.82*t,.11+sin(pi*t)*(1+j*.12)))*R(j+t*5,t*4,0),
    V(.32,.24,.27)*(1-.72*t)
  end,.06+j*.014)
 end
end

-- Morte em cristais: large angular pillars split away from the center.
recipes[11]=function(p,c)
 for j=1,7 do
  local a=j*2*pi/7
  local color=c:Lerp(white,(j%3)*.21)
  for side=-1,1,2 do
   piece(p,wedge,color:Lerp(white,if side==1 then .18 else 0),.91,function(t)
    local h=(.76+(j%3)*.29)*(.45+sin(pi*t)*.75)
    local cf=F(radial(a,.32+2.04*t,-.42+sin(pi*t)*.79))*R(0,-a,0)*R(0,0,-.18-.92*t)
    return cf*F(0,h*.5,side*.12)*R(0,if side==1 then pi else 0,0),V(.36,h,.24)
   end,(j%3)*.055)
  end
 end
end

-- Singularidade: orbiting fragments collapse into a dark central core.
recipes[12]=function(p,c)
 piece(p,orb,C(23,12,41),.89,function(t)
  local size=.22+.66*sin(pi*t)
  return F(),V(size,size,size)
 end,0,true)
 for j=1,12 do
  local angle=j*pi/6
  piece(p,block,c:Lerp(C(166,100,255),.32),.85,function(t)
   local a=angle+4.8*t
   local radius=.14+2.88*(1-t)^1.65
   local pos=radial(a,radius,sin(a)*radius*.48)
   return CFrame.lookAt(pos,pos+radial(a+pi/2,1,.24)),V(.10,.13,.69)*(1-.68*t)
  end,(j%3)*.026)
 end
end

-- Brilho dourado: upright crosses glint along the running path.
recipes[13]=function(p,c)
 for j=1,4 do
  local x=if j%2==0 then -.45 else .45
  for axis=0,1 do
   piece(p,block,c:Lerp(C(255,239,161),.67),.57,function(t)
    local scale=.35+.65*sin(pi*t)
    return F(x,.28+j*.23+.55*t,.26+j*.32+1.16*t)*R(0,j*.7,t*.8+axis*pi/2),
     V(.065,.49*scale,.065)
   end,(j-1)*.058)
  end
 end
end

-- Pétalas: pink petals drift down in a slow, braided wake.
recipes[14]=function(p,c)
 for j=1,7 do
  local a=j*2.39996
  piece(p,wedge,c:Lerp(C(255,153,191),.68),.98,function(t)
   local sway=a+t*5.5
   return F(cos(sway)*(.32+.37*t),.14+(1.22+.26*sin(sway))*(1-t),.1+2.92*t)
    *R(j+t*3,sway,t*2),V(.29,.09,.39)*(1-.29*t)
  end,(j%3)*.067,true)
 end
end

-- Impacto de estrelas: flat four-point stars fly up and spin as whole shapes.
recipes[15]=function(p,c)
 for star=1,3 do
  local a=star*2*pi/3+.3
  for tip=1,4 do
   piece(p,wedge,c:Lerp(white,if tip%2==0 then .78 else .47),.66,function(t)
    local center=F(radial(a,.28+t*1.55,.24+sin(pi*t*.83)*(.82+star*.18)))
    local point=center*R(0,a+t*2,t*3.8+tip*pi/2)
    return point*F(0,.19,0)*R(0,pi/2,0),V(.10,.38,.25)*(1-.54*t)
   end,(star-1)*.06)
  end
 end
end

-- Rastro de aurora: layered ribbons ripple with a cool-to-violet gradient.
recipes[16]=function(p,c)
 for ribbon=1,2 do
  for j=1,6 do
   local color=c:Lerp(C(164,103,255),j*.10)
   segment(p,color,.68,.065,if ribbon==1 then .36 else .22,function(t)
    local function node(k)
     local z=k*.46+t*1.22
     return V(sin(z*1.7-t*4)*.47+(ribbon-1.5)*.39,1.02+.29*sin(z*2+t*3)+t*.61-ribbon*.19,z)
    end
    return node(j-1),node(j)
   end)
  end
 end
end

-- Ascensão celestial: articulated rays rise like an opening halo.
recipes[17]=function(p,c)
 for j=1,10 do
  local a=j*pi/5
  segment(p,c:Lerp(C(255,230,162),.49),1.05,.10,.10,function(t)
   local radius=1.52+.24*sin(pi*t)
   local y=.12+5.53*t
   return radial(a,radius,y),radial(a+pi/5,radius,y)
  end)
 end
 for j=1,5 do
  local a=j*2*pi/5
  piece(p,block,c:Lerp(white,.72),.91,function(t)
   return F(radial(a,1.03+.48*t,.53+5.1*t)),V(.105,.68+sin(pi*t)*.68,.105)
  end,.09)
 end
end

-- Morte cósmica: a miniature tilted galaxy expands around its core.
recipes[18]=function(p,c)
 piece(p,orb,c:Lerp(white,.76),.61,function(t)
  local size=.23+.67*sin(pi*t)
  return F(),V(size,size,size)
 end)
 for arm=1,3 do
  for j=1,5 do
   local angle=arm*2*pi/3+j*.39
   piece(p,crystal,c:Lerp(C(249,146,238),j*.13),1.07,function(t)
    local a=angle+2.7*t
    local radius=.19+j*(.21+.39*t)
    local pos=R(.38,0,.43)*radial(a,radius,0)
    return F(pos)*R(j,a,t*4),V(.22,.17,.41)*(1-.56*t)
   end,(j-1)*.036)
  end
 end
end

local function newPart(shape)
 local p=Instance.new("Part")
 p.Name="LocalCosmeticFX"
 p.Shape=shape
 p.Anchored=true
 p.CanCollide=false
 p.CanTouch=false
 p.CanQuery=false
 p.CastShadow=false
 return p
end

-- Admit complete bursts under load. A missing accent is preferable to clipping
-- a silhouette halfway through its geometry, and steps must leave room for hits.
function FX.renderer(parent,capacity)
 local free,active={},{}
 local count=0
 local renderer={}
 local function release(i)
  local burst=active[i]
  for _,entry in ipairs(burst.parts) do
   local pool=free[entry.shape]
   entry.part.Parent=nil
   pool[#pool+1]=entry.part
  end
  count-=#burst.parts
  table.remove(active,i)
 end
 local function pose(entry,origin,age)
  local t=(age-entry.delay)/entry.life
  local alpha=if t>=0 and t<1 then math.min(1,t*15+.27)*(1-t*t)*entry.opacity else 0
  local p=entry.part
  p.Transparency=1-alpha
  if alpha>0 then
   local cf,size=entry.path(t)
   p.CFrame=origin*cf
   p.Size=size
  end
 end
 function renderer:update(dt)
  for i=#active,1,-1 do
   local burst=active[i]
   burst.age+=dt
   if burst.age>=burst.life then
    release(i)
   else
    for _,entry in ipairs(burst.parts) do pose(entry,burst.origin,burst.age) end
   end
  end
  return count>0
 end
 function renderer:emit(item,origin)
  local recipe=recipes[item.index]
  if not recipe then return false end
  local _,_,hex=Art.palette(item)
  local parts={}
  recipe(parts,Color3.fromHex(hex))
  local movement=item.base=="step" or item.base=="run"
  if movement and count+#parts>capacity*.72 then return false end
  while count+#parts>capacity do
   local oldestMovement
   for i,burst in ipairs(active) do
    if burst.movement then oldestMovement=i; break end
   end
   if not oldestMovement then return false end
   release(oldestMovement)
  end
  local life=0
  for _,entry in ipairs(parts) do
   local pool=free[entry.shape] or {}
   free[entry.shape]=pool
   local p=table.remove(pool) or newPart(entry.shape)
   p.Color=entry.color
   p.Material=if entry.matte then Enum.Material.SmoothPlastic else Enum.Material.Neon
   entry.part=p
   pose(entry,origin,0)
   p.Parent=parent
   life=math.max(life,entry.delay+entry.life)
  end
  count+=#parts
  active[#active+1]={parts=parts,origin=origin,age=0,life=life,movement=movement}
  return true
 end
 function renderer:destroy()
  for _,burst in ipairs(active) do
   for _,entry in ipairs(burst.parts) do entry.part:Destroy() end
  end
  table.clear(active)
  count=0
  for _,pool in pairs(free) do
   for _,part in ipairs(pool) do part:Destroy() end
  end
  table.clear(free)
 end
 return renderer
end

function FX.contactFrame(at,up,back)
 local tangent=back-up*back:Dot(up)
 if tangent.Magnitude<.01 then return CFrame.new(at) end
 return CFrame.lookAt(at,at-tangent,up)
end

local world=FX.renderer(workspace,if touch then 84 else 144)
local clock
function FX.emit(item,at)
 if not item or GuiService.ReducedMotionEnabled then return end
 local origin=if typeof(at)=="Vector3" then F(at) elseif typeof(at)=="CFrame" then at else nil
 local camera=workspace.CurrentCamera
 if not origin or not camera or (camera.CFrame.Position-origin.Position).Magnitude>(if touch then 47 else 75) then return end
 if world:emit(item,origin) and not clock then
  clock=RunService.Heartbeat:Connect(function(dt)
   if GuiService.ReducedMotionEnabled then world:destroy() end
   if not world:update(dt) then clock:Disconnect(); clock=nil end
  end)
 end
end

local last=setmetatable({},{__mode="k"})
function FX.contact(player,step,run,ground,back)
 local now=os.clock()
 local stamp=last[player] or {step=-math.huge,run=-math.huge}
 last[player]=stamp
 local frame=FX.contactFrame(ground.Position,ground.UpVector,back)
 if step and now-stamp.step>.15 then stamp.step=now; FX.emit(step,frame) end
 if run and now-stamp.run>.19 then stamp.run=now; FX.emit(run,frame) end
end
return FX
