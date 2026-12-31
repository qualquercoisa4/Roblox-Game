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
local function evidence(id,L)
    return ({
        shelf=L("ESTANTE B    /    23h36\nTinta verde na prateleira inferior. O restante dos livros está em ordem.","SHELF B    /    23:36\nGreen paint on the bottom shelf. All other books are in order."),
        lock=L("CILINDRO B-2\nResíduo de tecido azul no encaixe da chave.","CYLINDER B-2\nBlue fabric caught in the key slot."),
        receipt="CAFÉ ÍRIS    /    14 NOV    23:12\nR$ 18,00       •••• 0471",
        clock=L("23:21:08    B-2    ACESSO PERMITIDO\n23:22:51    B      PORTA FECHADA","23:21:08    B-2    ACCESS GRANTED\n23:22:51    B      DOOR CLOSED"),
        phone=L("23:16    LAVANDERIA    00:08\n23:25    RASCUNHO RECUPERADO","23:16    LAUNDRY    00:08\n23:25    DRAFT RECOVERED"),
        card="BANCO SUL    /    14 NOV\nCAFÉ ÍRIS    •    R$ 39,00",
        map=L("CORREDOR CENTRAL\nA • B • C ao norte  /  D • E ao sul\nA única janela de A estava trancada.","CENTRAL HALL\nA • B • C north  /  D • E south\nThe only window in A was locked.")
    })[id]
end
return function(part,data,i,j,count,L,cast,review)
    local g=Instance.new("SurfaceGui")
    g.Face=Enum.NormalId.Front g.CanvasSize=Vector2.new(800,1100)
    g.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize g.LightInfluence=.07
    g.Adornee=part g.Parent=game.Players.LocalPlayer.PlayerGui
    part.Destroying:Connect(function() g:Destroy() end)
    local sheet=box(g,0,0,800,1100,paper)
    box(sheet,0,0,19,1100,({"a6412b","2c6766","354763"})[i])
    typeOn(sheet,60,35,700,46,L("CASO","CASE").." 014    /    IRIS       0"..i.."   •   "..j.." / "..count,30,red,Enum.Font.Code)
    box(sheet,60,83,680,4,ink)
    typeOn(sheet,56,94,700,84,data[1],59,ink,Enum.Font.GothamBold)
    local frame=box(sheet,60,183,680,270,"fffdf2",0)
    if i==3 then
        local photo=cast[j].photo:Clone()
        photo.CurrentCamera=photo:FindFirstChildOfClass("Camera")
        photo.Parent=frame
    else
        typeOn(frame,30,37,610,210,evidence(data[2],L),39,ink,Enum.Font.Code)
    end
    typeOn(sheet,60,480,690,65,data[3],34,red,Enum.Font.GothamBold)
    typeOn(sheet,60,551,684,218,data[4],36)
    typeOn(sheet,60,777,684,213,data[5],36)
    box(sheet,60,1005,680,3,ink)
    typeOn(sheet,60,1028,690,55,review and L("FICHA   /   DEPOIMENTO INICIAL","FILE   /   STATEMENT") or L("‹ ANTERIOR    AMPLIAR    PRÓXIMA ›","‹ PREVIOUS     ZOOM       NEXT ›"),31,ink,Enum.Font.Code)
end
