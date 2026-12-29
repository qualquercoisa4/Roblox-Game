-- One persistent population in the ocean. The menu is a close view of this same pool.
local O=require(script.Parent.Optics)
local Ocean={}
local step,project=O.step,O.project
local sin,cos,pi,exp=math.sin,math.cos,math.pi,math.exp
local rgb=Color3.fromHex
local white=rgb("ffffff")
local unit=.00042
function Ocean.new(screen)
    local rng=Random.new(9251)
    local function rnd(a,b) return rng:NextNumber(a,b) end
    local bg=O.root(screen,"Water column",4)
    bg.BackgroundColor3=white
    local gradient=Instance.new('UIGradient')
    gradient.Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,rgb("087e94")),
        ColorSequenceKeypoint.new(.34,rgb("053648")),
        ColorSequenceKeypoint.new(.80,rgb("031127")),
        ColorSequenceKeypoint.new(1,rgb("06152e")),
    })
    gradient.Rotation=71
    gradient.Parent=bg
    local layers={}
    local function slice(key,x,y,z,w,h,angle,tint,strength,layer)
        local n={img=O.image(screen,key,rgb(tint),layer),x=x,y=y,z=z,w=w,h=h,
            angle=angle,strength=strength,phase=rnd(0,6.28)}
        layers[#layers+1]=n
        return n
    end
    -- Fractal scale ladder: nested surface caustics become plankton as the lens dives.
    for i=0,15 do
        local d=8*.52^i
        slice('brine',rnd(-.13,.13)*d,rnd(-.12,.12)*d,-.33*d,2.6*d,2.6*d,rnd(-90,90),'91ffed',.72*step(14,1,i)+.045,5)
        for j=1,6 do
            local w=d*rnd(.18,.86)
            slice('dust',rnd(-.82,.82)*d,rnd(-.54,.54)*d,-.28*d,w,w*.65,rnd(-80,80),j%2==0 and '16caac' or '2562bb',.39-.013*i,6)
        end
        for j=1,14 do
            local w=rnd(.013,.056)*d
            slice(j%3==0 and 'star' or 'halo',rnd(-.68,.68)*d,rnd(-.58,.58)*d,rnd(.08,.69)*d,w,w,0,j%2==0 and 'fffabe' or '5bf1fc',.97,7)
        end
    end
    -- Suspended proto-cells and out-of-focus globules pass either side of the landing site.
    for i=5,14 do
        local d=8*.52^i
        for j=1,5 do
            local angle=i*2.4+j*1.257
            local r=rnd(.23,.64)*d
            local w=rnd(.035,.19)*d
            local x,y=cos(angle)*r*1.48,sin(angle)*r
            local z=d*rnd(.11,.53)
            local tone=({"fff4bc","81ffd9","87edff","af9cff"})[j%4+1]
            slice("halo",x,y,z,w*2,w*2,0,tone,.42,8)
            if j%2==0 then slice("cell",x,y,z,w,w,rnd(-180,180),tone,.63,9) end
        end
    end
    local shafts={}
    for i=1,10 do
        local f=O.image(screen,'halo',rgb(i%2==0 and '41dbf5' or '9affdd'),8)
        f.Rotation=24
        f.Size=UDim2.fromScale(rnd(.06,.23),1.9)
        shafts[i]=f
    end
    local motes={}
    for i=1,105 do
        local m=O.image(screen,i%5==0 and 'star' or 'halo',rgb(({'54fdd4','f6eac4','8ce6ff'})[i%3+1]),i%7==0 and 13 or 9)
        motes[i]={img=m,x=rnd(-.45,.45),y=rnd(-.31,.31),z=rnd(-.72,.48),
            w=rnd(.0025,.017),phi=rnd(0,6.28)}
    end
    local cells={}
    local function microbe(x,y,z,size,angle,tint,hero)
        local layer=hero and 12 or (z>0 and 13 or 10)
        local n={x=x,y=y,z=z,w=size,angle=angle,phase=rnd(0,6.28),hero=hero,
            img=O.image(screen,'cell',rgb(tint),layer),aura=O.image(screen,'halo',rgb(tint),layer-1),tail={}}
        if hero then
            n.img.Name="PlayerCell"
            n.img:SetAttribute("Role","Player")
        end
        if hero or z>-.47 then
            for i=1,(hero and 24 or 12) do
                n.tail[i]=O.image(screen,'halo',rgb(tint),layer-1)
            end
        end
        cells[#cells+1]=n
    end
    for i=1,17 do
        local a=i*2.4
        local z=rnd(-1.52,.22)
        local d=rnd(.23,.54)*(1-z)
        microbe(d*cos(a)*1.57,d*sin(a),z,rnd(.068,.22),rnd(-175,175),
            ({"77ceff","9affc9","f2c5ff","fdffc2","68b5ff"})[i%5+1],false)
    end
    microbe(0,0,0,.207,-14,"f2ffef",true)
    local dormant=false
    local function render(v,t,menu,playing)
        local depth=v.z
        local fog=step(6.7,.83,depth)
        bg.BackgroundTransparency=1-fog
        local close=step(.005,.00053,depth)
        for _,n in ipairs(layers) do
            local d=math.abs(n.z)
            local ratio=depth/d
            local strength=n.strength*step(19,3.7,ratio)*(n.z>0 and step(1.14,2.44,ratio) or step(.31,1.5,ratio))
            if strength>.003 then
                local a=t*.25+n.phase
                project(n.img,v,n.x+d*.054*sin(a),n.y+d*.05*cos(a),n.z,n.w,n.h,strength,n.angle+sin(a)*12)
            elseif n.img.Visible then
                n.img.Visible=false
            end
        end
        for i,img in ipairs(shafts) do
            img.Position=UDim2.fromScale((i-2)*.107+sin(t*.13+i)*.034,-.17)
            img.ImageTransparency=1-fog*(.14+.076*sin(t*.37+i))
        end
        -- Reset once as the opening starts, then skip subpixel members until the dive.
        if depth>.005 and dormant then return end
        dormant=depth>.005
        local aspect=math.max(1,v.w/v.h)
        for _,m in ipairs(motes) do
            local phase=t*.24+m.phi
            local d=m.w*unit*1.6
            project(m.img,v,(m.x*aspect+.048*sin(phase))*unit,(m.y+.04*cos(phase*1.2))*unit,
                m.z*unit,d,d,close*(.70+.25*sin(phase*4)),0)
        end
        for _,n in ipairs(cells) do
            local hero=n.hero
            local phase=t*.43+n.phase
            local alpha=step(.005,.00081,depth)*(hero and 1 or math.clamp(.7+n.z*.32,.16,.81))
            if (menu or playing) and hero then alpha=0 end
            if playing then alpha=alpha*.24 end
            local angle=math.rad(n.angle+(hero and 3 or 12)*sin(phase))
            local size=n.w*unit
            local x,y=(n.x+(hero and 0 or .049)*sin(phase))*unit,(n.y+(hero and 0 or .047)*cos(phase))*unit
            local z=n.z*unit
            project(n.aura,v,x,y,z,size*1.75,size*1.4,alpha*(hero and .31 or .10),math.deg(angle))
            project(n.img,v,x,y,z,size,size*(1+.026*sin(phase*4)),alpha,math.deg(angle))
            local dir=angle-math.rad(9)
            local dx,dy=-.347,0
            for j,img in ipairs(n.tail) do
                local f=j/#n.tail
                local l=-.347-f*.50
                local wiggle=.057*sin(phase*8-f*8)*f
                local u=(dx+l)*.5
                local w=(dy+wiggle)*.5
                local tx=x+size*(u*cos(dir)-w*sin(dir))
                local ty=y-size*(u*sin(dir)+w*cos(dir))
                project(img,v,tx,ty,z,size*(hero and .073 or .136),size*(.036-.017*f),
                    alpha*(.83-.38*f),math.deg(dir+math.atan((wiggle-dy)/(l-dx))))
                dx,dy=l,wiggle
            end
        end
    end
    return render
end
return Ocean
