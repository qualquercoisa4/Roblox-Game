-- Forest King choreography adapted from BPG7 0.9.9.35 systems/combat/forest_king.gd.
-- Pure deterministic pose sampling: no damage, world state, timers or Instance creation.
-- Original attack phase timing retained; preview displacement/jump heights limited to the lobby.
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
 {id="pursuit",label="Salto alto",duration=2.43},
 {id="pull",label="Arrancar árvore",duration=1.55},
 {id="roll",label="Árvore rolante",duration=4.77},
 {id="direct",label="Arremesso aéreo",duration=3.67},
 {id="spit",label="Engolir e cuspir",duration=5.55},
 {id="charge",label="Investida",duration=4.7},
 {id="grab",label="Agarrar e lançar",duration=2.0},
 {id="phase",label="Rugido fase 2",duration=1.15},
 {id="death",label="Morte",duration=2.4},
}
M.ById={}
for _,clip in ipairs(M.Clips) do M.ById[clip.id]=clip end
local function smooth(a,b,t)
 local q=math.clamp((t-a)/(b-a),0,1); return q*q*(3-2*q)
end
local function mix(a,b,t) return a+(b-a)*t end
local function fresh(t)
 return {root=zero,body=vec(0,math.sin(t*2.1)*.12,0),pitch=0,roll=0,jaw=0,compression=0,stretch=0,hand={zero,zero},arm={zero,zero},armRoll={0,0},wrist={0,0},prop="none",propT=0,shots=0,dust=0,marker=false}
end
local function roar(p,t,phase)
 local w=math.sin(math.clamp(t/1.15,0,1)*pi)
 p.body=vec(0,.7*w,0); p.pitch=-.095*w; p.stretch=.55*w
 p.jaw=-.65*math.sin(math.clamp(t/1.1,0,1)*pi)
 p.hand[1]=vec(-1.3*w,0,-.3*w); p.hand[2]=vec(1.3*w,0,-.3*w)
 if phase then p.roll=math.sin(t*26)*.055*w; p.dust=1 end
end
local function gait(p,t,speed,charge)
 local travel=t*speed
 p.body=vec(0,math.sin(travel*2*pi/2.8)*.42,0)
 p.roll=math.sin(travel*2*pi/5.6)*.055; p.pitch=if charge then .14 else .035
 for i=1,2 do
  local phase=(travel/3.8+(i-1)*.5)%1
  local planted=phase<.62; local q=if planted then phase/.62 else (phase-.62)/.38
  p.hand[i]=vec(0,if planted then 0 else math.sin(q*pi)*(if charge then 3.25 else 2.0),if planted then mix(-1.9,5.4,q) else mix(5.4,-1.9,smooth(0,1,q)))
 end
end
local function jump(p,t,duration,height)
 local q=math.clamp(t/duration,0,1); local a=math.sin(q*pi)
 p.root=vec(0,height*a,0); p.body=vec(0,.63*a,0); p.stretch=a
 p.pitch=-.08*a
 for i=1,2 do p.hand[i]=vec(0,a*5.5,-a*1.5-smooth(.58,1,q)*2.0); p.wrist[i]=-.15*a end
 p.marker=true
end
local function compress(p,q)
 p.body=vec(0,-1.47*q,0); p.pitch=.095*q; p.compression=q
 p.hand[1]=vec(-.85*q,0,0); p.hand[2]=vec(.85*q,0,0)
end
local function pull(p,t)
 local reach=smooth(0,.55,t); local lift=smooth(.62,1.05,t)
 p.body=vec(0,-.7*reach*(1-lift),0); p.roll=-.095*reach*(1-lift)
 p.hand[2]=vec(4.8*reach-2.6*lift,5.9*lift,-1.0*reach-1.1*lift)
 p.wrist[2]=.25*lift
 p.prop=if t<.62 then "planted" else "held"; p.propT=lift
end
local function aim(p,t)
 local wind=smooth(0,.4,t); local release=smooth(.4,.68,t)
 p.hand[2]=vec(mix(mix(2.2,4.2,wind),-1.3,release),mix(mix(5.9,9.0,wind),5.2,release),mix(mix(-2.1,4.0,wind),-5.2,release))
 p.body=vec(0,.5*wind,0); p.roll=-.11*wind*(1-release); p.pitch=-.12*wind+.22*release
 p.wrist[2]=mix(.25,-.6,release); p.prop="held"; p.propT=1
end
function M.sample(id,t)
 t=math.max(0,t or 0)
 local p=fresh(t)
 local clip=M.ById[id]
 if not clip or id=="idle" then return p end
 t=math.min(t,clip.duration)
 if id=="emerge" then
  if t<3.65 then
   p.independentArms=true
   p.body=vec(0,-17*(1-smooth(2.1,3.65,t)),0)
   p.arm[1]=vec(0,-18*(1-smooth(.15,1.45,t)),0)
   p.arm[2]=vec(0,-18*(1-smooth(1.0,2.3,t)),0)
   p.dust=if t>=2.1 then 1 else 0
  else roar(p,t-3.65,false) end
 elseif id=="roar" or id=="phase" then roar(p,t,id=="phase")
 elseif id=="walk" then
  gait(p,t,3.5,false)
  local fade=smooth(0,.18,t)*(1-smooth(3.25,3.6,t))
  p.body*=fade; p.roll*=fade; p.pitch*=fade
  for i=1,2 do p.hand[i]*=fade end
 elseif id=="slam" then
  local sequence=1.81*3
  if t>=sequence then roar(p,t-sequence,false)
  else
   local n=math.floor(t/1.81); local q=t-n*1.81
   if q<.48 then compress(p,smooth(0,.48,q)); p.marker=true
   elseif q<1.33 then jump(p,q-.48,.85,17)
   else compress(p,1-smooth(0,.32,q-1.33)); p.dust=n+1 end
  end
 elseif id=="pursuit" then
  if t<1.28 then jump(p,t,1.28,35) else roar(p,t-1.28,false); p.dust=1 end
 elseif id=="pull" then
  pull(p,math.min(t,1.05))
  if t>1.05 then
   local q=smooth(1.05,1.55,t); p.hand[2]*=1-q; p.wrist[2]*=1-q
   p.prop=if q<.95 then "held" else "none"
  end
 elseif id=="roll" or id=="direct" then
  if t<1.05 then pull(p,t)
  elseif t<1.77 then aim(p,t-1.05)
  else
   local q=t-1.77
   roar(p,math.min(q,1.15),false)
   p.prop=if id=="roll" then "rolling" else "airborne"; p.propT=q
   if id=="direct" and q>1.35 then p.prop="none"; p.dust=1 end
  end
 elseif id=="spit" then
  if t<1.05 then pull(p,t)
  elseif t<2.0 then
   local q=t-1.05; local reach=smooth(0,.65,q)
   p.hand[2]=vec(mix(2.2,-3.7,reach),mix(5.9,5.1,reach),mix(-2.1,-1.0,reach))
   p.jaw=-.72*math.sin(q/.95*pi); p.prop="swallow"; p.propT=1-smooth(0,.95,q)
  elseif t<4.4 then
   local q=t-2
   p.shots=math.clamp(math.floor((q-.25)/.43)+1,0,5)
   local nextAt=.25+.43*math.clamp(math.floor((q-.25)/.43+.5),0,4)
   p.jaw=-.62*(1-smooth(.03,.18,math.abs(q-nextAt)))
   p.pitch=.10*(1-smooth(.03,.18,math.abs(q-nextAt)))
   p.hand[2]=vec(-2.0,3.0,-.4)
  else roar(p,t-4.4,false); p.shots=5 end
 elseif id=="charge" then
  if t<.9 then compress(p,.8*math.sin(t/.9*pi))
  elseif t<3.55 then gait(p,t-.9,8.5,true)
  else roar(p,t-3.55,false) end
 elseif id=="grab" then
  if t<.85 then
   local reach=smooth(0,.22,t); local raise=smooth(.22,.75,t)
   p.hand[1]=vec(3.4*reach,7.9*raise,-3.5*reach)
   p.hand[2]=vec(-3.4*reach,7.9*raise,-3.5*reach)
   p.pitch=.08*reach*(1-raise); p.prop=if t>=.22 then "dummy" else "none"; p.propT=raise
  else roar(p,t-.85,false); p.prop="dummyFlight"; p.propT=t-.85 end
 elseif id=="death" then
  p.independentArms=true
  local fall=smooth(.1,1.3,t); local sink=smooth(1,2.1,t)
  p.arm[1]=vec(-10.5*fall,-1.3*fall,0); p.arm[2]=vec(10.5*fall,-1.3*fall,0)
  p.armRoll[1]=-.7*fall; p.armRoll[2]=.7*fall
  p.body=vec(0,-4.4*sink,0); p.roll=.26*sink
  p.dust=if t>=2.35 then 1 else 0
 end
 return p
end
return M
