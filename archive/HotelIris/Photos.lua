-- Desk photos and CCTV stills from two pre-rendered sheets. Normalised cropping keeps
-- the same quadrants if Roblox serves a lower-resolution image on mobile.
local sheet="rbxassetid://104638496852653"
return function(frame,n)
    frame.ClipsDescendants=true
    local photo=Instance.new("ImageLabel")
    photo.BackgroundTransparency=1
    photo.Image=n<=2 and sheet or "rbxassetid://138536784346020"
    photo.Size=UDim2.fromScale(n<=2 and 2.02 or 1.01,2.02)
    photo.Position=UDim2.fromScale(-.005-1.01*(n==2 and 1 or 0),-.005-1.01*(n==4 and 1 or 0))
    photo.Parent=frame
    return photo
end
