-- Short, interruptible client transitions for both places.
local Tween = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local Motion = {}
local Style = require(script.Parent:WaitForChild("WildsUI"))
local gold = Style.brass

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

-- A short underline makes focus obvious without surrounding every button
-- with a permanent colored outline. It follows the button, not the palette.
function Motion.button(button)
 local cue=Style.rule(button,UDim2.new(0,3,1,-3),UDim2.new(1,-6,0,2),gold)
 cue.Name="FocusRule"; cue.BackgroundTransparency=1
 button:GetPropertyChangedSignal("ZIndex"):Connect(function() cue.ZIndex=button.ZIndex end)
 local function light()
  local state=button.GuiState
  local pressed=state==Enum.GuiState.Press
  local focused=state==Enum.GuiState.Hover or GuiService.SelectedObject==button
  Motion.tween(cue,if pressed then .06 else .15,{BackgroundTransparency=if pressed then 0 elseif focused then .22 else 1})
 end
 button:GetPropertyChangedSignal("GuiState"):Connect(light)
 button.SelectionGained:Connect(light)
 button.SelectionLost:Connect(light)
end

-- Matching trail on the teleport card and underground passage cover.
-- Only the line moves, so the emblem also reads on a static teleport GUI.
function Motion.trail(parent, position)
	local line = Instance.new("Frame")
	line.Name = "Trail"
	line.AnchorPoint = Vector2.new(.5,.5)
	line.Position = position
	line.Size = UDim2.fromOffset(134, 2)
	line.BackgroundColor3 = gold
	line.BorderSizePixel = 0
	line.Parent = parent
	local gradient = Instance.new("UIGradient")
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0,.8), NumberSequenceKeypoint.new(.32,.76),
		NumberSequenceKeypoint.new(.5,0), NumberSequenceKeypoint.new(.68,.76),
		NumberSequenceKeypoint.new(1,.8)
	})
	gradient.Parent = line
	for i = -1, 1 do
		local diamond = Instance.new("Frame")
		local side = if i == 0 then 10 else 5
		diamond.Size = UDim2.fromOffset(side,side)
		diamond.Position = UDim2.new(.5,i*18,.5,0)
		diamond.AnchorPoint = Vector2.new(.5,.5)
		diamond.BorderSizePixel = 0
		diamond.Rotation = 45
		diamond.BackgroundColor3 = if i == 0 then gold else Color3.fromRGB(150,172,112)
		diamond.Parent = line
	end
	local sweep = Tween:Create(gradient, TweenInfo.new(1.6,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1), {Offset=Vector2.new(1,0)})
	local function refresh()
		sweep:Cancel()
		if line.Visible and not GuiService.ReducedMotionEnabled then
			gradient.Offset = Vector2.new(-1,0)
			sweep:Play()
		else
			gradient.Offset = Vector2.zero
		end
	end
	local changed = GuiService:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(refresh)
	line.Destroying:Connect(function() changed:Disconnect(); sweep:Cancel() end)
	line:GetPropertyChangedSignal("Visible"):Connect(refresh)
	refresh()
	return line
end

return Motion
