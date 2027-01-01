-- All coordinates are in paper space (800 x 1100).
local ink,paper,red="222934","f6efdb","992e23"
local function box(parent,x,y,w,h,color,angle,radius)
    local b=Instance.new("Frame")
    b.BorderSizePixel=0 b.BackgroundColor3=Color3.fromHex(color)
    b.Position=UDim2.fromOffset(x,y) b.Size=UDim2.fromOffset(w,h)
    b.Rotation=angle or 0 b.Parent=parent
    if radius then Instance.new("UICorner",b).CornerRadius=UDim.new(0,radius) end
    return b
end
local function typeOn(p,x,y,w,h,text,size,color,font)
    local t=Instance.new("TextLabel")
    t.Position=UDim2.fromOffset(x,y) t.Size=UDim2.fromOffset(w,h)
    t.BackgroundTransparency=1 t.TextColor3=Color3.fromHex(color or ink)
    t.Text=text t.TextSize=size t.Font=font or Enum.Font.Gotham
    t.TextWrapped=true t.TextXAlignment=Enum.TextXAlignment.Left
    t.TextYAlignment=Enum.TextYAlignment.Top
    local limit=Instance.new("UITextSizeConstraint",t)
    limit.MaxTextSize=size t.TextScaled=true t.Parent=p
end
return function(part,data,i,j,count,L,cast,review,config)
    local g=Instance.new("SurfaceGui")
    g.Face=Enum.NormalId.Front g.CanvasSize=Vector2.new(800,1100)
    g.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize g.LightInfluence=.07
    g.Adornee=part g.Parent=game.Players.LocalPlayer.PlayerGui
    part.Destroying:Connect(function() g:Destroy() end)
    local sheet=box(g,0,0,800,1100,paper)
    box(sheet,0,0,19,1100,({"a6412b","2c6766","354763"})[i])
    local records=config and not config.tutorial
    local role=i==3 and L("FICHA","PROFILE") or records and L("REGISTRO","RECORD") or L("FOTO","PHOTO")
    local n=i==3 and j or (i-1)*2+j
    local total=i==3 and count or 4
    typeOn(sheet,50,29,710,48,(config and config.title or "TEATRO AURORA").."   /   "..role.."  "..n.." / "..total,35,red,Enum.Font.Code)
    box(sheet,50,86,700,4,ink)
    typeOn(sheet,50,99,716,76,data[1],62,ink,Enum.Font.GothamBold)
    local frame=box(sheet,60,183,680,385,"fffdf2")
    local photo
    if i==3 then
        require(script.Parent.Portrait)(part,cast[j].photo)
    elseif records then
        typeOn(frame,26,22,628,82,data[3],42,red,Enum.Font.Code)
        typeOn(frame,26,114,628,246,data[4],48,ink)
    else
        local image=box(frame,6,5,668,375,"302927")
        photo=require(script.Parent.Photos)(image,n)
    end
    typeOn(sheet,52,590,700,73,data[3],42,red,Enum.Font.GothamBold)
    typeOn(sheet,52,671,700,207,records and i~=3 and data[5] or data[4],47)
    typeOn(sheet,52,888,700,125,records and i~=3 and L("Documento apreendido • cópia autenticada","Seized document • certified copy") or data[5],43,ink,Enum.Font.GothamBold)
    box(sheet,50,1018,700,3,ink)
    typeOn(sheet,52,1034,700,50,review and L("DEPOIMENTO INICIAL","INITIAL STATEMENT") or L("ARQUIVO CONFIDENCIAL","CONFIDENTIAL FILE"),30,ink,Enum.Font.Code)
    return photo
end
