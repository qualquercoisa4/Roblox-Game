-- Pure motion curves. Angles are degrees in the parent limb's frame.
-- Phase pi/2 is left heel strike, 3pi/2 right heel strike. Advancing
-- phase with distance keeps contacts in order through speed changes.
local G={}
local tau=2*math.pi

function G.smooth(t)
 t=math.clamp(t,0,1)
 return t*t*(3-2*t)
end

function G.follow(value,target,rate,dt)
 return value+(target-value)*(1-math.exp(-rate*dt))
end

-- Ancestral fists: continuous raise, committed descent and landing recovery.
function G.fistArc(age,descent,after)
 if age<0 or age>=3.1 then return 0,0,1,0 end
 local lift=G.smooth(age/.19)
 local strike=if after~=nil then 1 elseif descent~=nil then G.smooth((descent+.025)/.17) else G.smooth((age-.38)/.22)
 local recovery=if after~=nil then G.smooth(math.max(0,after-.055)/.48) else G.smooth((age-2.5)/.48)
 local weight=G.smooth(age/.085)*(1-recovery)
 return lift,strike,recovery,weight
end

function G.advance(s,dt,speed,forward,side,sprint,crouch,ground,scale)
 s.crouch=G.follow(s.crouch,if crouch and ground then 1 else 0,15,dt)
 s.run=G.follow(s.run,if sprint and ground and not crouch then G.smooth((speed-10)/12) else 0,10,dt)
 local move=if ground then G.smooth((speed-.55)/2.6) else 0
 s.gait=G.follow(s.gait,move,if ground then 14 else 19,dt)
 if speed>1 then
  s.forward=G.follow(s.forward,math.clamp(forward,-1,1),15,dt)
  s.side=G.follow(s.side,math.clamp(side,-1,1),15,dt)
 end
 if move<=0 then return nil end
 local stride=(6.9+2.8*s.run-1.55*s.crouch)*math.clamp(scale,.8,1.25)
 -- Never emit a backlog of footfalls after a stalled frame.
 local phase=s.phase+tau*math.min(.45,dt*math.min(2.72,speed/stride))
 local before=math.floor((s.phase+math.pi*.5)/math.pi)
 local after=math.floor((phase+math.pi*.5)/math.pi)
 s.phase=phase%tau
 if after~=before then return if after%2==1 then "Left" else "Right" end
 return nil
end

function G.leg(phase,run,forward,side,crouch,moving)
 local amount=moving or 1
 local reach=math.sin(phase)*amount
 local swing=math.max(0,math.cos(phase))*amount
 local plant=math.max(0,-math.cos(phase))*amount
 -- Lift the heel on the return stroke, absorb weight just after contact.
 -- Compensating at the hip keeps the foot under the body when the knee folds.
 local load=4*plant*math.max(0,reach)*.5
 local flex=7+load*(11+11*run)+swing*swing*(31+39*run)
 local knee=flex+(78+13*swing-5*plant-flex)*crouch
 local step=reach*(27+12*run-13*crouch)*forward
 local lateral=reach*(17+5*run-7*crouch)*side
 local hip=step+knee*(.49-.17*run*swing)
 local toe=forward*((10+6*run)*swing+11*math.min(0,reach)*plant-5*math.max(0,reach))
 local ankle=math.clamp(knee-hip-toe,-26,53)
 return hip,-knee,ankle,lateral
end

function G.arms(phase,run,forward)
 run=math.clamp(run,0,1)
 forward=math.clamp(forward,-1,1)
 local wave=math.sin(phase-.10)*forward
 local amplitude=19+15*run
 local center=7*run
 local bend=12+53*run
 local change=(3+5*run)*math.sin(phase-.29)*forward
 return center+amplitude*wave,center-amplitude*wave,bend+change,bend-change
end

function G.landing(speed,airTime)
 if airTime<.09 then return 0 end
 return G.smooth((speed-9)/43)
end

-- One arm sweeps from the outer shoulder across the chest.
function G.daggerCut(prep,strike,recover)
 local load=prep*(1-strike); local cut=strike*(1-recover)
 return 26+37*load+27*cut, -64*load+67*cut, 12+29*load-24*cut, 48+23*load-32*cut, -22*load+39*cut
end

function G.compression(time)
 return G.smooth(time/.065)*(1-G.smooth((time-.065)/.25))
end

-- Pass through the strike at speed. Two separate ease-in/out curves would
-- stop the hands at the contact frame and then start them up again.
function G.cut(t,impact,duration)
 local start=impact*.43
 local finish=math.min(duration,impact+(impact-start)*.70)
 local x=math.clamp((t-start)/(finish-start),0,1)
 return G.smooth(x)
end
return G
