-- A single frozen R15 portrait per person. Project the four paper corners
-- after the camera update; avoid nested render targets on SurfaceGuis.

local layer=Instance.new("ScreenGui")
layer.IgnoreGuiInset=true layer.ResetOnSpawn=false layer.DisplayOrder=41
layer.Name="CasePortraits" layer.Parent=game.Players.LocalPlayer.PlayerGui
local sheets={}
local function corner(cam,p,x,y)
    return cam:WorldToViewportPoint(p.CFrame:PointToWorldSpace(Vector3.new(
        (.5-x/800)*p.Size.X,(.5-y/1100)*p.Size.Y,-p.Size.Z/2)))
end
local function project(p,cam,photo)
    if p.CFrame.LookVector:Dot(cam.CFrame.LookVector)>-.9999 then return end
    local a=corner(cam,p,66,189)
    local b=corner(cam,p,734,563)
    local w,h=b.X-a.X,b.Y-a.Y
    if a.Z<=0 or w<20 or h<10 or b.Y<0 or a.Y>cam.ViewportSize.Y then return end
    photo.Position=UDim2.fromOffset(a.X,a.Y)
    photo.Size=UDim2.fromOffset(w,h)
    photo.Visible=true
end
local function update()
    local cam=workspace.CurrentCamera
    for _,photo in pairs(sheets) do photo.Visible=false end
    if not cam then return end
    for p,photo in pairs(sheets) do
        if p.Parent then project(p,cam,photo) end
    end
end
return function(p,photo)
    if not p then update() return end
    photo=photo:Clone()
    photo.Parent=layer sheets[p]=photo
    p.Destroying:Connect(function() sheets[p]=nil photo:Destroy() end)
end
