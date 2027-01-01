local S=require(script.Parent.Set)
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi,sin,cos=math.pi,math.sin,math.cos
local function new(room,model)
    local function part(size,color)
        return S.part(room,"Costume",C(),size,color)
    end
    local function cyl(x,y,z,c)
        return S.oval(room,C(),x,y,z,c)
    end
    local pose=require(script.Parent.Rig)(model,0)
    model.Parent=room
    local function group()
        local items={}
        local function mount(p,cf)
            items[#items+1]={p,cf}
            return p
        end
        local function pose(cf)
            for _,pair in ipairs(items) do pair[1].CFrame=cf*pair[2] end
        end
        return mount,pose
    end
    local chair,moveChair=group()
    chair(part(V(2.93,.34,1.48),"38201c"),C(0,1.35,.34))
    chair(part(V(2.65,2.85,.33),"472a20"),C(0,2.72,1.045)*A(.1,0,0))
    for i=-1,1,2 do
        chair(part(V(.14,2.96,.38),"6b4833"),C(i*1.32,2.72,1.045)*A(.1,0,0))
        for j=1,6 do chair(part(V(.07,.066,.06),"bc9156"),C(i*1.31,1.48+j*.41,.66+j*.041)) end
    end
    cyl(.31,1.2,.31,"413a32").CFrame=C(0,.63,0)*A(0,0,pi/2)
    cyl(1.9,.16,1.9,"2b2926").CFrame=C(0,.09,0)*A(0,0,pi/2)
    local book,moveBook=group()
    book(part(V(1.07,1.27,.105),"49261b"),C())
    book(part(V(.989,1.18,.11),"ecd8ac"),C(0,0,.083))
    for i=1,10 do
        book(part(V(.832,.012,.008),"94856a"),C(0,.55-i*.102,.144))
        book(part(V(.115,.031,.21),"31251e"),C(.495,.55-i*.102,.037))
    end
    book(part(V(.012,1,.008),"b67360"),C(-.326,0,.148))
    local pen,movePen=group()
    local function ink(y,w,len,color)
        pen(cyl(w,len,w,color),C(0,y,0)*A(0,0,pi/2))
    end
    ink(0,.092,1.01,"2153a8") ink(.49,.106,.23,"191e26") ink(.633,.06,.065,"cbb077")
    ink(-.47,.108,.235,"23262c") ink(-.624,.045,.098,"cda965")
    pen(part(V(.03,.31,.033),"d5ba85"),C(.051,.36,-.026))

    local function grip(side)
        local hand=model:FindFirstChild(side.."Hand") or model:FindFirstChild(side.." Arm")
        local a=hand:FindFirstChild(side.."GripAttachment")
        local offset=a and a.Position or V(0,-hand.Size.Y*.35,0)
        -- Keep the pivot inside the palm even for grips outside custom meshes.
        return hand.CFrame*C(V(math.clamp(offset.X,-hand.Size.X*.32,hand.Size.X*.32),
            math.clamp(offset.Y,-hand.Size.Y*.34,hand.Size.Y*.34),
            math.clamp(offset.Z,-hand.Size.Z*.32,hand.Size.Z*.32)))
    end
    return function(t,k,base,sit,walk)
        local home=A(0,-pi*.5*(1-k),0)
        moveChair(home)
        pose(base or home,t,sit or 1,walk or 0,0,1-k,0)
        local facing=(base or home).Rotation
        local right=C(grip("Right").Position)*facing
        local left=C(grip("Left").Position)*facing
        local tap=(1-k)*(.5+.5*cos(t*6))^3
        movePen(right*A(.48-.22*tap,.1,.66-.18*tap)*C(0,.16,0))
        local carry=k*(1-(sit or 1))
        moveBook(left*A(-.53-.55*k,.22+carry*1.16,-.08)*C(.40,.13,0))
    end
end
return new
