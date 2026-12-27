local Cycle={}
Cycle.Day=600
Cycle.Growth=1200
Cycle.Stages=20
function Cycle.rate(players,sleeping)
 local any=false
 for p in pairs(players) do
  if not sleeping(p) then return 1 end
  any=true
 end
 return if any then 12 else 1
end
function Cycle.hour(elapsed) return (6+(elapsed%Cycle.Day)*24/Cycle.Day)%24 end
function Cycle.night(elapsed) return elapsed%Cycle.Day>=Cycle.Day/2 end
function Cycle.stage(elapsed,born) return math.clamp(math.floor((elapsed-born)*Cycle.Stages/Cycle.Growth),0,Cycle.Stages) end
return Cycle
