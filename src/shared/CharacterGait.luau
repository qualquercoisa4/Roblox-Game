-- Pure R15 anatomical arm cycle. Positive pitch moves a hanging limb forward.
-- Arms oppose the ipsilateral leg; left/right are a half-cycle apart.
local G={}
function G.arms(phase,run,forward)
 run=math.clamp(run,0,1)
 forward=math.clamp(forward,-1,1)
 local wave=math.sin(phase)*forward
 local amplitude=19+15*run
 local center=7*run
 local right=center+amplitude*wave
 local left=center-amplitude*wave
 -- Running elbows stay flexed, never in reverse extension. Wrist height
 -- follows the shoulder and elbow arc instead of adding a separate wrist twist.
 local bend=12+53*run
 local change=(3+5*run)*wave
 return right,left,bend+change,bend-change
end
return G
