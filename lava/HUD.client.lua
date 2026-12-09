local RS=game:GetService("ReplicatedStorage")
local state=RS:WaitForChild("RoundState")
local remote=RS:WaitForChild("VoteMap")
local gui=script.Parent
local panel=gui:WaitForChild("Panel")
local vote=gui:WaitForChild("VotePanel")
local names={"SKYLINE CITY","PIRATE COVE","VOLCANO LAB"}
local chosen=nil
local lastPhase=nil
for i=1,3 do
 local index=i
 vote["Map"..i].Activated:Connect(function()
  if state:GetAttribute("Phase")=="Voting" then
   chosen=index
   remote:FireServer(index)
  end
 end)
end
local function update()
 local phase=state:GetAttribute("Phase") or "Loading"
 local t=state:GetAttribute("Seconds") or 0
 local detail=state:GetAttribute("Detail") or "Welcome!"
 if lastPhase~=phase then chosen=nil; lastPhase=phase end
 panel.Status.Text=phase.."  |  "..t.."s"
 panel.Detail.Text=detail
 vote.Visible=phase=="Voting"
 for i=1,3 do
  local b=vote["Map"..i]
  b.Text=names[i].."\n"..(state:GetAttribute("Votes"..i) or 0).." VOTES"..(chosen==i and "  ✓" or "")
  b.BackgroundColor3=chosen==i and Color3.fromRGB(31,150,105) or Color3.fromRGB(37,53,73)
 end
end
state.AttributeChanged:Connect(update)
while gui.Parent do update(); task.wait(0.25) end
