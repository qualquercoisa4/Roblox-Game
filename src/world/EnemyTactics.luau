-- Movement intentions. Actual motion, collision and hits stay with each species.
local T={}
local function flat(v) return Vector3.new(v.X,0,v.Z) end
local function cap(v,limit)
 return if v.Magnitude>limit then v.Unit*limit else v
end
local function lateral(dir) return Vector3.new(-dir.Z,0,dir.X) end

-- One correction near the apex. Preserve horizontal speed and vertical momentum.
function T.hop(rank,kind,velocity,offset,preyVelocity)
 local h=flat(velocity)
 if rank<3 or h.Magnitude<.5 then return velocity end
 local aim=flat(offset)
 if rank==4 then aim+=cap(flat(preyVelocity)*.13,2.5) end
 if aim.Magnitude<1 or h.Unit:Dot(aim.Unit)<-.15 then return velocity end
 local limit=if kind=="abyss_slime" then 14 elseif kind=="cave_slime" then 36 else 26
 local bound=math.rad(limit*(if rank==4 then 1.5 else 1))
 local a=math.clamp(math.atan2(lateral(h):Dot(aim),h:Dot(aim)),-bound,bound)
 return h*math.cos(a)+lateral(h)*math.sin(a)+Vector3.yAxis*velocity.Y
end

-- Lock the two waypoints to the victim's stance at the end of a sword stroke.
function T.flank(rank,combo,from,at,look,side)
 local facing,relative=flat(look),flat(from-at)
 if rank<3 or (rank==3 and combo>0) or relative.Magnitude>8 or facing.Magnitude<.1 then return end
 facing=facing.Unit
 if relative:Dot(facing)<-1.5 then return end
 local right=lateral(facing)
 local d=relative:Dot(right)
 local edge=right*(if math.abs(d)<.6 then side elseif d>0 then 1 else -1)
 return {at+edge*3.9,at-facing*3.6+edge*.8}
end
function T.backstep(rank,dir,side)
 return -dir*16+lateral(dir)*(if rank==4 then side*12 else 0)+Vector3.yAxis*14
end

-- A dive has a fixed end past the target. A sidestep makes the bat fly by.
function T.dive(rank,from,at,velocity)
 local aim=at+(if rank==4 then cap(flat(velocity)*.18,3) else Vector3.zero)
 local path=flat(aim-from)
 if path.Magnitude<1 then return end
 return aim+path.Unit*4,aim+path.Unit*7+Vector3.yAxis*5
end
function T.pincer(rank,from,at,velocity,side)
 local d=flat(at-from)
 if rank<3 or d.Magnitude<6 or d.Magnitude>23 then return at end
 local lead=if rank==4 then cap(flat(velocity)*.32,5) else Vector3.zero
 return at+lead+lateral(d.Unit)*(side*math.min(7,d.Magnitude*.55))
end
function T.swarm(rank,from,at,velocity,side)
 local d=flat(at-from)
 if rank<3 or d.Magnitude<4 then return end
 local flank=at-d.Unit*3+lateral(d.Unit)*(6*side)+Vector3.yAxis*2.3
 local sting=at+(if rank==4 then cap(flat(velocity)*.22,4) else Vector3.zero)
 return flank,sting
end

-- Anchor linen to the raised hand. The mummy cannot steer the bandage once cast.
function T.linen(rank,from,at,velocity)
 local d=flat(at-from)
 if rank<3 or d.Magnitude<10 or d.Magnitude>(if rank==4 then 32 else 25) or math.abs(at.Y-from.Y)>6 then return end
 local tip=at+(if rank==4 then cap(flat(velocity)*.26,4) else Vector3.zero)
 return tip
end
function T.caught(start,tip,pos)
 local path=tip-start
 if path.Magnitude<.1 then return false end
 local along=(pos-start):Dot(path.Unit)
 return along>=0 and along<=path.Magnitude+1 and (pos-start-path.Unit*along).Magnitude<=2.1
end

-- Prefer a volley against retreat and a thrown trunk against lateral movement.
-- The last landing of a Cataclysm combo also cuts off escape.
function T.tree(rank,offset,velocity,roll)
 local d=flat(offset)
 local v=flat(velocity)
 if rank==4 and d.Magnitude>1 and (v:Dot(d.Unit)>7 or roll<.34) then return "spit" end
 if rank>=3 and d.Magnitude>1 and (math.abs(v:Dot(lateral(d.Unit)))>6 or roll<.70) then return "direct" end
 return "roll"
end
function T.intercept(rank,kind,at,velocity)
 local lead=if kind=="slam" and rank==4 then .48 elseif kind=="direct" and rank>=3 then .36
  elseif kind=="spit" and rank==4 then .19 else 0
 return at+cap(flat(velocity)*lead,10)
end
return T
