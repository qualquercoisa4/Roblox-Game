-- Forest King choreography adapted from BPG7 0.9.9.35 systems/combat/forest_king.gd.
-- Pure deterministic pose sampling: no damage, world state, timers or Instance creation.
-- Original choreography retained, with longer visual anticipation, chewing and collapse for preview.
local M={}
local V=if script then Vector3 else require("@lune/roblox").Vector3
local vec=V.new
local pi=math.pi
local zero=V.zero
M.Clips={
 {id="idle",label="Repouso",duration=0},
 {id="emerge",label="Surgir",duration=4.8},
 {id="roar",label="Rugir",duration=1.15},
 {id="walk",label="Caminhar",duration=3.6},
 {id="slam",label="3 saltos",duration=6.58},
 {id="pursuit",label="Salto alto",duration=3.23},
 {id="pull",label="Arrancar árvore",duration=2.25},
 {id="roll",label="Árvore rolante",duration=4.77},
 {id="direct",label="Arremesso aéreo",duration=3.67},
 {id="spit",label="Mastigar e cuspir",duration=7.75},
 {id="charge",label="Investida",duration=4.7},
 {id="grab",label="Agarrar e lançar",duration=2.0},
 {id="grab_miss",label="Agarrão falhou",duration=1.25},
 {id="phase",label="Rugido fase 2",duration=1.15},
 {id="death",label="Morte",duration=3.65},
}
M.SpitFirst=4.0
M.SpitInterval=.52
M.ById={}
for _,clip in ipairs(M.Clips) do M.ById[clip.id]=clip end
local function smooth(a,b,t)
 local q=math.clamp((t-a)/(b-a),0,1); return q*q*(3-2*q)
end
local function mix(a,b,t) return a+(b-a)*t end
local function fresh()
 return {root=zero,body=zero,pitch=0,yaw=0,roll=0,jaw=0,crown=0,compression=0,stretch=0,hand={zero,zero},arm={zero,zero},armRoll={0,0},wrist={0,0},prop="none",propT=0,shots=0,dust=0,marker=false}
end
local function idle(p,t)
 -- Periods divide the client's 120 second clock. The hands bear weight while
 -- the chest expands, and the canopy trails the shoulders slightly.
 local breath=t*pi*.5
 local sway=math.sin(t*pi/3)
 p.body=vec(.17*sway,.19*math.sin(breath),.07*math.sin(2*breath))
 p.pitch=.023*math.sin(breath); p.roll=-.016*sway; p.yaw=.035*sway
 p.crown=.019*math.sin(breath-.75)
 p.jaw=-.045*(1-math.cos(breath))
end
local function roar(p,t,phase)
 local draw=smooth(0,.14,t)*(1-smooth(.14,.34,t))
 local w=smooth(.14,.42,t)*(1-smooth(.64,1.15,t))
 local tremor=math.sin(t*26)*w
 p.body=vec(0,.82*w-.28*draw,.24*draw-.3*w); p.pitch=-.11*w+.045*draw; p.stretch=.55*w
 p.jaw=-.71*w+.033*tremor
 p.crown=.055*draw-.043*math.sin(t*11)*w
 p.hand[1]=vec(-1.3*w,0,-.3*w); p.hand[2]=vec(1.3*w,0,-.3*w)
 if phase then p.roll=tremor*.055; p.dust=if t>=.2 then 1 else 0 end
end
local function gait(p,t,speed,charge)
 -- Match the backward travel of a planted fist to the encounter's ground
 -- speed. The supporting shoulder dips before the opposite hand swings.
 local duration=if charge then 2.65 else 3.6
 local fade=smooth(0,.17,t)*(1-smooth(duration-.19,duration,t))
 local cycle=t*speed*.62/(7.3*(30.25/19.25))
 local sway=math.sin((cycle-.06)*2*pi)
 local load=math.sin(cycle*4*pi)
 p.body=vec(-.53*sway,-.39*load,-.28*math.cos(cycle*4*pi))*fade
 p.roll=.068*sway*fade; p.yaw=.074*math.cos(cycle*2*pi)*fade
 p.pitch=((if charge then -.14 else -.035)-.03*load)*fade
 p.crown=.049*math.sin(cycle*4*pi-.8)*fade
 for i=1,2 do
  local phase=(cycle+(i-1)*.5)%1
  local planted=phase<.62; local q=if planted then phase/.62 else (phase-.62)/.38
  local lift=if planted then 0 else math.sin(q*pi)
  local z=if planted then mix(-1.9,5.4,q) else mix(5.4,-1.9,smooth(0,1,q))
  p.hand[i]=vec((if i==1 then -.53 else .53)*lift,lift*(if charge then 3.25 else 2),z)*fade
  p.wrist[i]=-.29*lift*fade
 end
 local contact=math.floor(cycle*2)
 if contact>0 and fade>.45 then p.contact=contact; p.side=1+contact%2 end
end
local function compress(p,q)
 p.body=vec(0,-2.0*q,0); p.pitch=-.13*q; p.compression=q
 p.hand[1]=vec(-.85*q,0,-.55*q); p.hand[2]=vec(.85*q,0,-.55*q)
end
local function jump(p,t,duration,height)
 local q=math.clamp(t/duration,0,1); local a=4*q*(1-q)
 -- Launch starts in the exact windup pose and ends in the exact landing pose.
 local squash=1-smooth(0,.22,q)+smooth(.80,1,q)
 local tuck=math.sin(q*pi)*smooth(0,.24,q)*(1-smooth(.70,1,q))
 compress(p,squash)
 p.root=vec(0,height*a,0)
 p.body+=vec(0,1.05*tuck,0); p.pitch+=.11*tuck; p.stretch=tuck
 p.crown=-.095*tuck*math.cos(q*pi)
 for i=1,2 do
  p.hand[i]+=vec(0,6.8*tuck,-2.2*tuck)
  p.wrist[i]=-.34*tuck
 end
 p.marker=true
end
local function land(p,t,duration,number)
 local load=1-smooth(.03,duration,t)
 local rebound=math.sin(t/duration*pi*2)*(1-smooth(0,duration,t))
 compress(p,load)
 p.body+=vec(0,-.37*rebound,0)
 p.crown=-.12*rebound
 p.dust=number
end
local function pull(p,t)
 local reach=smooth(0,.55,t); local lift=smooth(.62,1.05,t)
 local strain=reach*(1-lift); local recoil=math.sin(lift*pi)
 p.body=vec(.55*strain,-.7*strain+.36*recoil,0); p.roll=-.095*strain
 p.yaw=-.12*strain; p.crown=.07*recoil
 p.hand[1]=vec(-.6,0,-.7)*strain
 p.hand[2]=vec(4.3*reach-2.1*lift,5.9*lift,-1.0*reach-1.1*lift)
 p.wrist[2]=.25*lift
 p.prop=if t<.62 then "planted" else "held"; p.propT=lift
 p.treeTilt=lift
end
local function aim(p,t)
 local wind=smooth(0,.4,t); local release=smooth(.4,.68,t)
 p.hand[2]=vec(mix(mix(2.2,4.2,wind),-1.3,release),mix(mix(5.9,9.0,wind),5.2,release),mix(mix(-2.1,4.0,wind),-5.2,release))
 p.body=vec(0,.5*wind,0); p.roll=-.11*wind*(1-release); p.pitch=-.12*wind+.22*release
 p.yaw=.21*wind*(1-release); p.crown=-.053*math.sin(release*pi)
 p.wrist[2]=mix(.25,-.6,release); p.prop="held"; p.propT=1; p.treeTilt=1
end
function M.sample(id,t)
 t=math.max(0,t or 0)
 local p=fresh()
 local clip=M.ById[id]
 if not clip or id=="idle" then idle(p,t); return p end
 t=math.min(t,clip.duration)
 if id=="emerge" then
  if t<3.65 then
   p.emerge=true; p.body=vec(0,-20*(1-smooth(2.1,3.65,t)),0)
   p.emergeHand={smooth(.15,.92,t),smooth(1.0,1.77,t)}
   p.emergeFore={smooth(.48,1.66,t),smooth(1.33,2.51,t)}
   p.emergeUpper=smooth(2.1,3.65,t)
   p.crown=.09*math.sin(p.emergeUpper*pi)
   p.dust=if t>=2.1 then 3 elseif t>=1.0 then 2 elseif t>=.15 then 1 else 0
  else roar(p,t-3.65,false) end
 elseif id=="roar" or id=="phase" then roar(p,t,id=="phase")
 elseif id=="walk" then
  gait(p,t,14,false)
 elseif id=="slam" then
  local sequence=1.81*3
  if t>=sequence then roar(p,t-sequence,false)
  else
   local n=math.floor(t/1.81); local q=t-n*1.81
   if q<.48 then compress(p,smooth(0,.48,q)); p.marker=true
   elseif q<1.33 then jump(p,q-.48,.85,17)
   else land(p,q-1.33,.32,n+1) end
   if p.marker then p.warning=q/1.33 end
  end
 elseif id=="pursuit" then
  if t<.4 then compress(p,smooth(0,.4,t)); p.marker=true
  elseif t<1.68 then jump(p,t-.4,1.28,35)
  elseif t<2.08 then land(p,t-1.68,.40,1)
  else roar(p,t-2.08,false) end
  if p.marker then p.warning=t/1.68 end
 elseif id=="pull" then
  pull(p,math.min(t,1.05))
  if t>1.05 then
   local q=smooth(1.65,2.25,t); p.hand[2]*=1-q; p.wrist[2]*=1-q
   p.prop="held"; p.treeTilt=1; p.propFade=q
  end
 elseif id=="roll" or id=="direct" then
  if t<1.05 then pull(p,t)
  elseif t<1.77 then aim(p,t-1.05)
  else
   local q=t-1.77
   roar(p,math.min(q,1.15),false)
   local recover=1-smooth(0,.48,q)
   p.hand[2]=p.hand[2]*(1-recover)+vec(-1.3,5.2,-5.2)*recover
   p.body=p.body*(1-recover)+vec(0,.5,0)*recover
   p.pitch=mix(p.pitch,.10,recover); p.wrist[2]=-.6*recover
   p.prop=if id=="roll" then "rolling" else "airborne"; p.propT=q
   if id=="direct" and q>1.35 then p.prop="none"; p.dust=1 end
  end
 elseif id=="spit" then
  if t<1.05 then pull(p,t)
  elseif t<1.95 then
   local q=t-1.05; local r=smooth(0,.90,q)
   p.hand[2]=vec(mix(2.2,-5.3,r),mix(5.9,5.4,r),mix(-2.1,-3.2,r))
   p.wrist[2]=mix(.25,0,r); p.jaw=-.8*r; p.prop="feed"; p.propT=r; p.treeTilt=1
  elseif t<3.35 then
   local q=t-1.95
   local bite=.5+.5*math.cos(q*2*pi/.35)
   p.hand[2]=vec(-5.3,5.4,-3.2); local taper=1-smooth(1.12,1.4,q)
   p.jaw=(-.12-.68*bite)*taper
   p.pitch=.06*(1-bite)*taper; p.roll=.035*math.sin(q*pi/.35)*taper
   p.prop="chew"; p.propT=1-smooth(0,1.4,q); p.treeTilt=1
   p.bites=math.min(4,math.floor(q/.35)+1)
  elseif t<6.60 then
   local r=smooth(3.35,3.85,t)
   p.hand[2]=vec(-5.3,5.4,-3.2)*(1-r)
   local shot=math.clamp(math.floor((t-M.SpitFirst)/M.SpitInterval+.5),0,4)
   local nextAt=M.SpitFirst+shot*M.SpitInterval
   local pulse=1-smooth(.015,.23,math.abs(t-nextAt))
   local recoil=smooth(0,.06,t-nextAt)*(1-smooth(.06,.22,t-nextAt))
   p.jaw=-.80*pulse; p.pitch=.15*pulse; p.body=vec(0,.36*pulse,.44*recoil)
   p.crown=-.095*recoil
   p.shots=math.clamp(math.floor((t-M.SpitFirst)/M.SpitInterval)+1,0,5)
  else roar(p,t-6.60,false); p.shots=5 end
 elseif id=="charge" then
  if t<.9 then compress(p,.8*math.sin(t/.9*pi))
  elseif t<3.55 then gait(p,t-.9,34,true)
  else roar(p,t-3.55,false) end
 elseif id=="grab" then
  if t<.85 then
   local reach=smooth(0,.22,t); local raise=smooth(.22,.75,t)
   p.hand[1]=vec(3.4*reach,7.9*raise,-3.5*reach)
   p.hand[2]=vec(-3.4*reach,7.9*raise,-3.5*reach)
   p.pitch=.08*reach*(1-raise); p.prop=if t>=.22 then "dummy" else "none"; p.propT=raise
  else
   local q=t-.85; roar(p,q,false)
   local hold=1-smooth(.02,.42,q)
   for i=1,2 do
    local reach=vec(if i==1 then 3.4 else -3.4,7.9,-3.5)
    p.hand[i]=p.hand[i]:Lerp(reach,hold)+vec(0,.5,-1.3)*math.sin(hold*pi)
   end
   p.prop="dummyFlight"; p.propT=q
  end
 elseif id=="grab_miss" then
  local reach=1-smooth(.12,.60,t)
  local recoil=smooth(.12,.32,t)*(1-smooth(.36,1.10,t))
  p.hand[1]=vec(3.4*reach+1.5*recoil,-.45*recoil,-3.5*reach+.7*recoil)
  p.hand[2]=vec(-3.4*reach-1.5*recoil,-.45*recoil,-3.5*reach+.7*recoil)
  p.body=vec(0,-.30*recoil,.45*recoil); p.pitch=.08*reach-.14*recoil
  p.jaw=-.23*recoil; p.crown=.10*recoil
 elseif id=="death" then
  -- Buckle on both fists, stagger, then collapse forward as one weighty connected body.
  local weaken=smooth(0,.65,t); local fall=smooth(.65,2.1,t)
  local settle=smooth(2.1,2.55,t); local shake=math.sin(t*19)*.13*weaken*(1-fall)
  p.body=vec(0,-1.05*weaken-3.65*fall+.18*math.sin(settle*pi),-1.3*fall)
  p.pitch=-.12*weaken-.75*fall+.045*math.sin(settle*pi); p.roll=.09*weaken+.16*fall+shake
  p.crown=.11*math.sin(fall*pi)-.16*math.sin(settle*pi)
  p.hand[1]=vec(-3.0*fall,0,-2.4*fall); p.hand[2]=vec(3.4*fall,0,-3.0*fall)
  p.jaw=-.22*weaken*(1-fall)
  p.dust=if t>=2.1 then 2 elseif t>=.65 then 1 else 0
  p.fade=smooth(2.75,3.60,t)
 end
 return p
end
return M
