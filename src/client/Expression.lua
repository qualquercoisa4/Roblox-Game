-- Facial sculpture on the NPC copies only. Local -Z is forward.
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi,sin,cos=math.pi,math.sin,math.cos
local profiles={
    {hair="362029",skin="c58560",brow=.46,eye=.188,mouth=.28,period=3.83},
    {hair="443831",skin="88543c",brow=.16,eye=.132,mouth=.38,period=5.11},
    {hair="633621",skin="edab76",brow=.31,eye=.213,mouth=.23,period=2.74},
}
return function(model,id)
    local head=model.Head
    local cfg=profiles[id]
    head.Transparency=1
    for _,d in ipairs(head:GetDescendants()) do
        if d:IsA("Decal") or d:IsA("Texture") then d:Destroy() end
    end
    local group=Instance.new("Folder",model)
    group.Name="Expression"
    local parts={}
    local function make(name,color,size,cf,shape)
        local p=Instance.new("Part")
        p.Name=name p.Shape=shape or Enum.PartType.Ball
        p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false
        p.Material=Enum.Material.SmoothPlastic p.CastShadow=false
        p.Color=Color3.fromHex(color) p.Size=size p.Parent=group
        local item={part=p,cf=cf}
        parts[#parts+1]=item
        return item
    end
    local dark="21191c"
    make("Cheeks",cfg.skin,V(1.03,1.36,1.36),A(0,0,pi/2),Enum.PartType.Cylinder)
    for _,s in ipairs({-1,1}) do
        make("Contour",cfg.skin,V(1.36,.32,1.36),C(0,s*.51,0))
        make("Ear",cfg.skin,V(.19,.29,.21),C(.67*s,-.04,.01))
    end
    local function hair(x,y,z,w,h,d,r,col)
        make("Hair",col or cfg.hair,V(w,h,d),C(x,y,z)*A(0,0,r or 0))
    end
    hair(0,.55,.035,1.52,.52,1.5,0)
    if id==1 then
        hair(0,.01,.42,1.57,1.58,.93)
        hair(.12,.93,.39,.92,.81,.85)
        hair(-.29,.54,-.51,1.04,.36,.46,.23)
        hair(.46,.5,-.43,.65,.34,.49,-.42)
        for _,s in ipairs({-1,1}) do
            hair(s*.662,-.02,-.24,.25,1.39,.34,s*.09)
            hair(s*.713,-.51,-.14,.26,.68,.39,-s*.18)
        end
        hair(.08,.737,.38,.96,.12,.86,0,"b54958")
    elseif id==2 then
        hair(0,.33,.35,1.44,.77,.91)
        for _,s in ipairs({-1,1}) do
            hair(.64*s,.29,0,.19,.62,.8,0,"635956")
            hair(.656*s,.17,-.23,.14,.39,.24,0,"a39383")
        end
        hair(-.15,.63,-.39,1.16,.28,.56,.08)
    else
        hair(0,.24,.42,1.48,1,.75)
        for j=-2,2 do
            hair(j*.245,.59+.07*cos(j*2),-.42,.63,.39,.54,-.35+j*.08)
        end
        hair(.47,.4,-.42,.32,.53,.36,.44)
        hair(-.62,.37,-.1,.24,.57,.67,-.09)
    end
    local eyes,brows={},{}
    for _,s in ipairs({-1,1}) do
        eyes[s]=make("Eye",dark,V(.112,cfg.eye,.064),C())
        brows[s]=make("Brow",cfg.hair,V(.304,id==2 and .076 or .047,.057),C())
    end
    local lips={}
    for j=-2,2 do lips[j]=make("Lip",dark,V(.1,.037,.052),C()) end
    local jaw=make("Mouth",dark,V(.16,.04,.046),C())
    local function surface(x,y,angle)
        local a=math.asin(x/.68)
        return C(0,y,0)*A(0,-a,0)*C(0,0,-.685)*A(0,0,angle)
    end
    return function(t,shock,talk)
        local blink=math.max(0,1-math.abs((t+id*.41)%cfg.period-.14)/.1)
        local glance=.034*sin(t*(id==3 and 3.9 or 1.42)+id)
        local word=talk*math.abs(sin(13*t))
        for _,s in ipairs({-1,1}) do
            local x=.238*s
            eyes[s].cf=surface(x+glance,.014-.024*id+.04*shock,-s*.065)
            eyes[s].part.Size=V(.111+.021*shock,.024+(cfg.eye+.078*shock-.024)*(1-blink),.067)
            local lift=id==2 and .06*s or .017*s
            brows[s].cf=surface(x,.177+lift+.056*shock+.014*sin(2.4*t+s),
                -s*(cfg.brow+.08*shock+.05*word)+.052)
        end
        local gap=.16*shock+.096*word
        jaw.cf=surface(0,-.291-gap*.35,0)
        jaw.part.Size=V(.137+.046*shock,.022+gap,.047)
        jaw.part.Transparency=gap<.019 and 1 or 0
        for j=-2,2 do
            local x=cfg.mouth*j/5
            lips[j].cf=surface(x,-.29-.011*j*j+.01*j*(id-2)+gap*.09,-.19*j+.058*(id-2))
            lips[j].part.Size=V(cfg.mouth*.31,.034,.048)
        end
        for _,v in ipairs(parts) do v.part.CFrame=head.CFrame*v.cf end
    end
end
