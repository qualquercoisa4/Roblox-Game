-- Client-only cosmetics tied to the existing pose clock and confirmed hits.
-- No gameplay, light sources, physics, network bursts or extra remote events.
local RS=game:GetService("ReplicatedStorage")
local Shards=require(RS:WaitForChild("LocalShards"))
local Palette=require(RS:WaitForChild("AtelierArt"))
local Tween=game:GetService("TweenService")
local Debris=game:GetService("Debris")
local Gui=game:GetService("GuiService")
local touch=game:GetService("UserInputService").TouchEnabled
local V,F,R=Vector3.new,CFrame.new,CFrame.Angles
local X={}
local rng=Random.new()
local white=Color3.new(1,1,1)
local dark=Color3.new()
local alive=0
local cap=if touch then 24 else 44
local last=setmetatable({},{__mode="k"})
local function visible(at)
 local camera=workspace.CurrentCamera
 return camera and (camera.CFrame.Position-at).Magnitude<(if touch then 47 else 75)
end
local function chip(at,finish,size,col,life,shape,neon,spin)
 if alive>=cap then return end
 alive+=1
 local p=Instance.new(shape or "WedgePart"); p.Name="LocalCosmeticFX"; p.Size=size; p.CFrame=at
 p.Material=if neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
 p.Color=col; p.Anchored=true; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.CastShadow=false; p.Parent=workspace
 local target={CFrame=finish*R(0,0,spin or 0),Size=size*.14,Transparency=1}
 Tween:Create(p,TweenInfo.new(life,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),target):Play()
 Debris:AddItem(p,life+.05)
 task.delay(life+.10,function() alive=math.max(0,alive-1) end)
end
local function ring(at,col,r0,r1,life,up,count)
 count=count or 9
 for j=1,count do
  local a=j*math.pi*2/count
  local cf=F(at)*R(0,a,0)
  chip(cf*F(0,0,r0),cf*F(0,up or .15,r1),V(math.max(.16,r1*.37),.065,.17),col,life,"Part",true)
 end
end
local function particle(at,col,second,count,smoke)
 if alive>=cap then return end
 alive+=1
 local p=Instance.new("Part"); p.Name="LocalCosmeticParticles"; p.Size=V(.15,.15,.15); p.CFrame=F(at); p.Transparency=1
 p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; p.Parent=workspace
 local emitter=Instance.new("ParticleEmitter")
 emitter.Texture=if smoke then "rbxasset://textures/particles/smoke_main.dds" else "rbxasset://textures/particles/sparkles_main.dds"
 emitter.Color=ColorSequence.new(col,second); emitter.Rate=0; emitter.LightEmission=if smoke then 0 else .8
 emitter.Lifetime=if smoke then NumberRange.new(.28,.55) else NumberRange.new(.35,.8)
 emitter.Speed=if smoke then NumberRange.new(.5,1.9) else NumberRange.new(2,6); emitter.SpreadAngle=Vector2.new(130,130)
 emitter.Acceleration=V(0,if smoke then 2 else -4,0)
 emitter.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,if smoke then .25 else .22),NumberSequenceKeypoint.new(.4,if smoke then .55 else .18),NumberSequenceKeypoint.new(1,0)})
 emitter.Transparency=NumberSequence.new(.14,1); emitter.Rotation=NumberRange.new(-180,180); emitter.RotSpeed=NumberRange.new(-80,80); emitter.Parent=p
 emitter:Emit(count)
 Debris:AddItem(p,1.1); task.delay(1.15,function() alive=math.max(0,alive-1) end)
end
function X.emit(item,at,back)
 if not item or typeof(at)~="Vector3" or not visible(at) or Gui.ReducedMotionEnabled then return end
 local _,_,hex=Palette.palette(item); local col=Color3.fromHex(hex)
 local i=item.index; local pale=col:Lerp(white,.54); back=back or Vector3.zero
 local N=if touch then 5 else 8
 local function shards(size,speed,life,gravity,neon,rays,count,bias)
  Shards.emit(at,{colors={col,pale,col:Lerp(dark,.23)},size=size,speed=speed,life=life,gravity=gravity,neon=neon,rays=rays},count or N,bias)
 end
 if i==1 then particle(at,col,col:Lerp(white,.34),3,true)
 elseif i==2 then shards(V(.08,.19,.35),2,.63,10,false,false,3,back*1.2)
 elseif i==3 then shards(V(.13,.08,.22),3,.38,10,true,false,4,back); particle(at,pale,col,2,false)
 elseif i==4 then
  local drift=F(at+V(0,.45,0))*R(0,rng:NextNumber(0,6.28),0)
  for _,s in ipairs({-1,1}) do
   chip(drift*F(s*.15,0,0)*R(0,0,s*.4),drift*F(s*.24,1.05,.35)+back*1.3,V(.30,.08,.43),if s==1 then col else pale,.66,"WedgePart",false,s*.8)
  end
 elseif i==5 then
  for j=1,N do
   local a=j*math.pi*2/N; local f=F(at)*R(0,a,0)
   chip(f*F(0,.15,.30),f*F(0,.4,2.4)*R(.35,0,0),V(.37,.11,.54),if j%2==0 then pale else col,.9,"WedgePart",false,2)
  end
  particle(at,pale,col,7,false)
 elseif i==6 then ring(at,col,.45,2.2,1.0,.08); shards(V(.12,.23,.4),3,.85,8,false,false,N,V(0,2,0))
 elseif i==7 then shards(V(.09,.1,.62),9,.29,24,true,true,N); particle(at,pale,col,3,false)
 elseif i==8 then shards(V(.13,.18,.16),2,.54,5,true,false,3,back*.75); particle(at,col,Color3.fromHex("5f2720"),3,true)
 elseif i==9 then
  for j=1,4 do
   local ang=j*math.pi/2+rng:NextNumber(-.3,.3)
   local b=F(at)*R(0,ang,0)
   local u=at
   for k=1,3 do
    local v=(b*F((k%2-.5)*.62,k*.32,-k*.65)).Position
    local cf=CFrame.lookAt((u+v)/2,v)
    chip(cf,cf,V(.075,.095,(v-u).Magnitude+.05),if k==1 then pale else col,.24,"Part",true)
    u=v
   end
  end
 elseif i==10 then ring(at,col,.3,1.7,.35,.10,6); shards(V(.20,.46,.28),6,.48,19,true,false,N,V(0,2,0))
 elseif i==11 then shards(V(.30,.80,.30),6,.64,18,true,false,N+2); ring(at,pale,.25,2.0,.56,0,6)
 elseif i==12 then
  for j=1,N+2 do local f=F(at)*R(0,j*math.pi*2/(N+2),0); chip(f*F(0,.45,2.6),f*F(0,.2,.05)*R(0,1.7,0),V(.25,.16,.66),if j%2==0 then col else dark:Lerp(col,.40),.7,"Part",true,2.0) end
 elseif i==13 then particle(at,col,pale,4,false); shards(V(.10,.12,.10),1.2,.56,-.5,true,false,2,back)
 elseif i==14 then shards(V(.19,.075,.31),1.7,.75,3,false,false,3,back*1.4)
 elseif i==15 then
  local camera=workspace.CurrentCamera
  for j=1,5 do
   local q=j*math.pi*2/5; local f=F(at)*camera.CFrame.Rotation*R(0,0,q)
   chip(f*F(0,.34,0),f*F(0,1.65,0),V(.16,.54,.13),pale,.39,"WedgePart",true)
  end
  particle(at,col,pale,5,false)
 elseif i==16 then
  for j=1,3 do
   local f=F(at+V((j-2)*.21,.36+(j%2)*.24,0))*R(0,j*.7,0)
   chip(f,f+back*1.6+V(0,.86,0),V(.12,.42,.56),if j%2==0 then col else Color3.fromHex("926BFF"),.62,"Part",true,.38)
  end
 elseif i==17 then
  ring(at,col,.6,1.9,.85,.15,8)
  for j=1,6 do local f=F(at)*R(0,j*math.pi/3,0)*F(0,.2,1.1); chip(f,f+V(0,4.0,0),V(.10,1.25,.10),pale,.92,"Part",true) end
  particle(at,pale,col,8,false)
 elseif i==18 then ring(at,col,.4,3.1,.68,.15,10); shards(V(.21,.42,.23),8,.73,7,true,true,N+3); particle(at,pale,col,8,false)
 end
end
function X.contact(player,step,run,at,back,running)
 local now=os.clock()
 local stamp=last[player] or {step=0,run=0}; last[player]=stamp
 if step and now-stamp.step>.15 then stamp.step=now; X.emit(step,at,back) end
 if run and running and now-stamp.run>.19 then stamp.run=now; X.emit(run,at+V(0,.6,0),back) end
end
return X
