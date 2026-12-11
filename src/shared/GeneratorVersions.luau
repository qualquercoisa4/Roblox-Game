-- Keep legacy versions supported when changing Current for new worlds.
local Versions={Current=1}
local supported={[1]=true}
function Versions.supports(version) return supported[version]==true end
return Versions
