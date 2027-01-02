-- Desk photos and CCTV stills from two pre-rendered sheets. Normalised cropping keeps
-- the same quadrants if Roblox serves a lower-resolution image on mobile.
local sheet="rbxassetid://104638496852653"
local rows={book=1,kitchen=2,radio=3,museum=4,pier=5}
return function(frame,n,config)
    frame.ClipsDescendants=true
    local photo=Instance.new("ImageLabel")
    photo.BackgroundTransparency=1
    photo.Image=n<=2 and sheet or "rbxassetid://138536784346020"
    photo.Size=UDim2.fromScale(n<=2 and 2.02 or 1.01,2.02)
    photo.Position=UDim2.fromScale(-.005-1.01*(n==2 and 1 or 0),-.005-1.01*(n==4 and 1 or 0))
    local row=config and rows[config.id]
    if row then
        -- Crop inside each photographic edge, independent of the streamed resolution.
        local y={0,86,167,249,328,416}
        local scale=416/(y[row+1]-y[row]-6)
        photo.Image="rbxassetid://102393214634201"
        photo.Size=UDim2.fromScale(520/124,scale)
        photo.Position=UDim2.fromScale(-((n-1)*130+3)/124,-(y[row]+3)*scale/416)
    end
    photo.Parent=frame
    return photo
end
