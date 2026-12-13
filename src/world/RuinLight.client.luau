-- No global postprocessing override. Keep the regular world lighting cycle and real torch lights.
local Lighting=game:GetService("Lighting")
local stale=Lighting:FindFirstChild("SnowRuinInterior")
if stale then stale:Destroy() end
