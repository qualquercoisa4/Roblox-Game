-- Short, interruptible client transitions for both places.
local Tween = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local Motion = {}

function Motion.tween(object, seconds, goal)
	-- TweenService supersedes any previous tween on the same properties.
	local duration = if GuiService.ReducedMotionEnabled then 0 else seconds
	local tween = Tween:Create(object, TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), goal)
	tween:Play()
	return tween
end

-- Keep a fixed destination if a panel is reopened while still entering.
local entering = setmetatable({}, {__mode = "k"})
function Motion.enter(panel)
	if entering[panel] or GuiService.ReducedMotionEnabled then return end
	local destination = panel.Position
	panel.Position = destination + UDim2.fromOffset(0, 7)
	entering[panel] = true
	local t = Motion.tween(panel, .20, {Position = destination})
	t.Completed:Once(function() entering[panel] = nil end)
end

-- Use Roblox press and hover feedback, including native gamepad focus.
function Motion.button(button)
 button.AutoButtonColor=true
end

return Motion
