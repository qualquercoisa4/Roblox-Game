-- Four pre-rendered photos in art/HotelIris.jpg. Normalised cropping keeps
-- the same quadrants if Roblox serves a lower-resolution image on mobile.
local sheet="rbxassetid://104638496852653"
return function(frame,n)
    frame.ClipsDescendants=true
    local photo=Instance.new("ImageLabel")
    photo.BackgroundTransparency=1
    photo.Image=sheet
    photo.Size=UDim2.fromScale(2.02,2.02)
    photo.Position=UDim2.fromScale(-.005-1.01*((n-1)%2),-.005-1.01*math.floor((n-1)/2))
    photo.Parent=frame
    return photo
end
