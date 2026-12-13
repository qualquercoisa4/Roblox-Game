-- Keep the engine destruction plane well below every playable layer.
local L={VoidY=-800}
function L.fromY(y) return if y< -400 then "deep" elseif y< -184 then "cave" else "surface" end
function L.underground(which) return which=="cave" or which=="deep" end
function L.validY(which,y)
 if which=="deep" then return y> -636 and y< -432 end
 if which=="cave" then return y> -310 and y< -184 end
 return y> -22 and y<180
end
return L
