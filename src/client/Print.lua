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
local function exhibit(p,id)
    local function b(...) return box(p,...) end
    local gold,blue="e7ad60","57b6d5"
    if id=="map" then
        b(15,15,630,220,paper)
        for i,v in ipairs({{30,28,120},{168,28,210},{396,28,230},{30,152,348},{396,152,230}}) do
            b(v[1],v[2],v[3],70,ink)
            typeOn(p,v[1]+12,v[2]+10,60,52,string.char(64+i),37,paper)
            b(v[1]+74,i<4 and 90 or 148,36,12,i==1 and red or paper)
        end
        b(60,23,58,10,blue)
        typeOn(p,160,99,370,50,"← 12 m →       ← 48 m →",28)
    elseif id=="shelf" then
        for j=0,1 do
            for i=0,14 do
                if j==0 or i<6 or i>9 then
                    b(18+i*42,20+j*112,38,92,({"705446","96503c","827864"})[i%3+1])
                    b(22+i*42,40+j*112,29,8,gold)
                end
            end
            b(0,112+j*112,660,18,"b28155")
        end
        b(283,208,43,9,"61a879",-13)
        b(341,200,28,10,"61a879",22)
    elseif id=="lock" then
        b(0,0,660,250,"725441")
        for i=1,8 do b(i*74,0,3,250,"644837") end
        b(226,19,210,210,gold,0,110)
        b(240,32,182,182,"907650",0,100)
        b(299,63,64,64,ink,0,40) b(317,102,28,80,ink)
        b(330,162,109,7,blue,14) b(432,164,79,5,blue,-22)
        typeOn(p,456,28,175,68,"B / 02",37,paper,Enum.Font.Code)
    elseif id=="receipt" then
        local slip=b(128,22,395,208,paper,-4)
        typeOn(slip,22,14,360,130,"ÍRIS   14/11   23:12\nR$ 18,00   •••• 0471",32,ink,Enum.Font.Code)
        for i=1,50 do box(slip,18+i*7,128,2+i%4,57,ink) end
        b(502,114,91,23,"438461",22,18)
    elseif id=="clock" then
        b(26,25,608,200,"141c1c",0,9)
        typeOn(p,67,57,550,130,"23:21  B-2",88,"b7e2b9",Enum.Font.Code)
        for i=0,23 do b(53+i*24,180,6,i==12 and 38 or 17,i==12 and gold or paper) end
    elseif id=="phone" or id=="card" then
        b(119,15,422,220,id=="card" and "296563" or ink,0,21)
        if id=="card" then
            b(152,57,72,53,gold,0,10)
            typeOn(p,156,150,365,69,"SUL   •••• 0471",39,paper,Enum.Font.Code)
        else
            for i=1,42 do
                local h=16+math.abs(math.sin(i*.4)*math.cos(i*.13))*125
                b(152+i*8,119-h/2,5,h,blue)
            end
            typeOn(p,241,181,230,47,"23:16 / 08s",28,paper,Enum.Font.Code)
        end
    else
        local lia,rui=id=="lia",id=="rui"
        local skin=lia and "b87850" or rui and "895333" or "ebae78"
        local hair=lia and "37202a" or rui and "99918b" or "482a1c"
        for i=1,5 do b(0,40*i,660,2,"829395") end
        b(183,187,294,63,rui and ink or lia and "7f4235" or "24548a",0,27)
        if lia then b(214,15,232,205,hair,0,49) end
        b(242,33,176,160,skin,0,32)
        b(236,16,188,51,hair,lia and -6 or 0,19)
        for _,x in ipairs({275,361}) do
            b(x,95,19,24,ink,0,10) b(x-9,80,39,7,hair,rui and 8 or -4)
            if id=="caio" then b(x-20,92,58,4,ink) b(x-20,122,58,4,ink) b(x-20,92,4,32,ink) b(x+34,92,4,32,ink) end
        end
        if rui then b(282,135,96,21,hair,0,9) end
        b(300,156,60,6,ink,lia and -5 or 0)
        if lia then b(253,192,155,31,"296495",4) end
        typeOn(p,22,186,150,48,lia and "164 cm" or rui and "182 cm" or "175 cm",30,paper,Enum.Font.Code)
    end
end
return function(part,data,i,j,count,L)
    local g=Instance.new("SurfaceGui")
    g.Face=Enum.NormalId.Front g.CanvasSize=Vector2.new(800,1100)
    g.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize g.LightInfluence=.07
    g.Parent=part
    local sheet=box(g,0,0,800,1100,paper)
    box(sheet,0,0,19,1100,({"a6412b","2c6766","354763"})[i])
    typeOn(sheet,60,35,700,46,L("CASO","CASE").." 014    /    IRIS       0"..i.."   •   "..j.." / "..count,30,red,Enum.Font.Code)
    box(sheet,60,83,680,4,ink)
    typeOn(sheet,56,94,700,84,data[1],59,ink,Enum.Font.GothamBold)
    local frame=box(sheet,60,183,680,270,"fffdf2",-.9)
    exhibit(box(frame,10,10,660,250,"435459"),data[2])
    typeOn(sheet,60,480,690,65,data[3],34,red,Enum.Font.GothamBold)
    typeOn(sheet,60,551,684,218,data[4],36)
    typeOn(sheet,60,777,684,213,data[5],36)
    box(sheet,60,1005,680,3,ink)
    typeOn(sheet,60,1028,690,55,L("‹ ANTERIOR    AMPLIAR    PRÓXIMA ›","‹ PREVIOUS     ZOOM       NEXT ›"),31,ink,Enum.Font.Code)
end
