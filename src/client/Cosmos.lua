-- Local 3-D set. No sky swaps, teleports, camera replacements or phase rebuilds.
local O=require(script.Parent.Optics)
local Run=game:GetService('RunService')
local V,CF=Vector3.new,CFrame.new
local rgb=Color3.fromHex
local min,max,sin,cos,pi,exp=math.min,math.max,math.sin,math.cos,math.pi,math.exp
local step=O.step
local white=rgb("ffffff")
local G=V(-126,45,-80)
local Flight=require(script.Parent.Flight)
-- Compact physical set keeps the furthest opaque surface within mobile draw range.
local S=.125
local Cosmos={}
function Cosmos.new(screen)
    local rng=Random.new(77816)
    local function rnd(a,b) return rng:NextNumber(a,b) end
    local set=Instance.new('Folder')
    set.Name="Zavolution_OneShot"
    set.Parent=workspace
    local function solid(name,pos,size,tint,material)
        local p=Instance.new("Part")
        p.Name=name
        p.Anchored=true
        p.CanCollide=false
        p.CanQuery=false
        p.CanTouch=false
        p.CastShadow=false
        p.Material=material or Enum.Material.Neon
        p.Size=size*S
        p.Position=pos*S
        p.Color=tint
        p.Parent=set
        return p
    end
    local lighting=game:GetService("Lighting")
    local black=rgb("000000")
    local saved={FogStart=lighting.FogStart,FogEnd=lighting.FogEnd,FogColor=lighting.FogColor}
    lighting.FogColor=black
    lighting.FogEnd=338
    lighting.FogStart=294
    -- One opaque, unlit plane. Even the initial recoil leaves it only 336 studs away.
    solid("Black horizon",V(0,0,-1010),V(16384,16384,4),black,Enum.Material.Neon)
    local anchor=solid("Origin",G,V(.1,.1,.1),white)
    anchor.Transparency=1
    local function plate(name,pos,sz,ratio,tint,angle)
        local at=Instance.new("Attachment")
        at.Position=(pos-G)*S
        at.Parent=anchor
        local bb=Instance.new("BillboardGui")
        bb.Name=name
        bb.LightInfluence=0
        bb.AlwaysOnTop=false
        bb.Size=UDim2.fromScale(sz*S,sz*ratio*S)
        bb.Adornee=at
        bb.ClipsDescendants=false
        bb.Parent=at
        local img=O.image(bb,name,tint)
        img.Rotation=angle
        return {at=at,bb=bb,img=img,w=sz,h=sz*ratio,p=pos,angle=angle}
    end
    local function show(n,a)
        n.img.ImageTransparency=1-math.clamp(a,0,1)
    end
    local function scale(n,v)
        n.bb.Size=UDim2.fromScale(n.w*v*S,n.h*v*S)
    end
    local bursts={}
    for i=1,3 do
        local b=plate('fire',G+V(0,0,i*3),1340+i*205,1-i*.035,({white,rgb('ffbf88'),rgb('dcaaff')})[i],i*117)
        bursts[i]=b
    end
    local bloom=plate("halo",G+V(0,0,18),1530,1,rgb("ffcb78"),0)
    local pinpoint=plate("star",G+V(0,0,20),520,1,white,0)
    local streak=plate("halo",G+V(0,0,22),3100,.038,rgb("ffeac0"),0)
    local seed=solid('First light',G+V(0,0,21),V(6,6,6),white)
    seed.Shape=Enum.PartType.Ball
    -- Flattened ejecta pass in front of the hot core and separate in depth.
    local jets={}
    local jetColors={"fff8da","ffa536","ff7950","a8ecff","ffcb7b"}
    for i=1,78 do
        local dir=i*2.399963+math.sin(i*86)*.167
        local radius=490+990*(.5+.5*sin(i*31.357))
        local n=plate("halo",G,180+radius*.32, .006+.021*(.5+.5*sin(8*i)),rgb(jetColors[i%5+1]),-math.deg(dir))
        n.vel=V(cos(dir)*radius,sin(dir)*radius,60+420*(.5+.5*sin(5.4*i)))
        n.rate=1.2+.8*cos(5*i)
        jets[i]=n
    end
    local core=plate("halo",G+V(0,0,42),1070,1,rgb("fffce3"),0)
    local arc=plate("star",G+V(0,0,43),1420,1,rgb("fdffe8"),-23)
    local puffs={}
    for i=1,58 do
        local a=rnd(0,2*pi)
        local v=rnd(395,1430)
        local n=plate("dust",G,rnd(300,800),rnd(.49,.99),rgb("ffae59"),rnd(-180,180))
        n.vel=V(cos(a)*v,sin(a)*v*.78,rnd(-740,1240))
        n.spin=rnd(-14,14)
        n.cold=rgb(({"7e42dd","246fff","f33176","ed5339","4089f7"})[i%5+1])
        puffs[i]=n
    end
    local function spray(texture,a,b,speed,life,size)
        speed,size=speed*S,size*S
        local emitter=Instance.new('ParticleEmitter')
        emitter.Texture=O.id[texture]
        emitter.Enabled=false
        emitter.LightEmission=1
        emitter.LightInfluence=0
        emitter.SpreadAngle=Vector2.new(180,180)
        emitter.Speed=NumberRange.new(speed*.23,speed)
        emitter.Lifetime=NumberRange.new(life*.65,life)
        emitter.Drag=.7
        emitter.Rotation=NumberRange.new(0,360)
        emitter.RotSpeed=NumberRange.new(-16,16)
        emitter.Color=ColorSequence.new(a,b)
        emitter.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,size*.24),NumberSequenceKeypoint.new(.22,size),NumberSequenceKeypoint.new(1,size*.16)})
        emitter.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.12),NumberSequenceKeypoint.new(.56,.25),NumberSequenceKeypoint.new(1,1)})
        emitter.Parent=anchor
        return emitter
    end
    local sparks=spray("star",rgb("fff1db"),rgb("ff4b14"),930,4.5,38)
    local embers=spray("halo",rgb("ffd987"),rgb("ff304d"),650,5.8,14)
    local gas=spray("dust",rgb("ffa433"),rgb("7929ff"),390,5.4,95)
    local disc=plate('galaxy',G,776,.71,white,-17)
    local nucleus=plate('halo',G+V(0,0,1),240,.84,rgb("ffcb94"),-17)
    local field={}
    local colors={"4c4efb","2d78e1","7c38dc","e23786","1a9ecb"}
    for i=1,28 do
        local a=i*2.4
        local d=rnd(210,1080)
        local p=G+V(cos(a)*d,sin(a)*d*.63,rnd(-730,-190))
        local n=plate("dust",p,rnd(380,1210),rnd(.41,.98),rgb(colors[i%5+1]),rnd(-180,180))
        n.strength=rnd(.21,.65)
        field[#field+1]=n
    end
    for i=1,16 do
        local a=i*2.4
        local d=rnd(490,1320)
        local p=G+V(cos(a)*d,sin(a)*d*.74,rnd(-620,370))
        local n=plate("galaxy",p,rnd(85,320),rnd(.24,.86),i%2==0 and rgb("c8dfff") or rgb("ffb6ae"),rnd(-75,75))
        n.strength=rnd(.55,.99)
        field[#field+1]=n
    end
    -- Real depth across the spiral. Clouds and lights can pass the camera independently.
    local stars,offsets,transforms={},{},{}
    local starColors={"ffe3c1","85baff","cdfaff","ffffff","fdadcb","b2aaff"}
    local function star(offset,diameter,i)
        local p=solid("Star",G+offset,V(diameter,diameter,diameter),rgb(starColors[i%6+1]))
        p.Shape=Enum.PartType.Ball
        p.Transparency=1
        stars[#stars+1]=p
        offsets[#stars]=offset
        transforms[#stars]=p.CFrame
    end
    for i=1,680 do
        local offset,diameter
        if i<=310 then
            local r=rnd(.05,.95)
            local a=3.65*math.log(.135+r)+pi*(i%2)+rnd(-.39,.39)
            local x,y=r*cos(a)*388,r*sin(a)*275
            offset=V(.956*x+.292*y,.292*x-.956*y,rnd(-37,37)+x*.21)
            diameter=rnd(.33,1.57)
        elseif i<=565 then
            offset=V(rnd(-1420,1420),rnd(-940,940),rnd(-820,1450))
            diameter=rnd(.45,2.86)
        else
            offset=V(rnd(-175,175),rnd(-95,95),rnd(-95,245))-G
            diameter=rnd(.07,.35)
        end
        star(offset,diameter,i)
        if i%95==0 then Run.Heartbeat:Wait() end
    end
    for i=1,40 do
        local n=plate("star",G+offsets[i*15],rnd(14,47),1,rgb(starColors[i%6+1]),0)
        n.strength=rnd(.6,1)
        field[#field+1]=n
    end
    -- Loose, luminous knots between the disc and its nearest stars.
    for i=1,58 do
        local p=V(rnd(-70,49),rnd(-39,40),rnd(-52,33))
        local n=plate("star",p,rnd(.55,3.4),1,rgb(starColors[i%6+1]),rnd(-44,44))
        n.strength=rnd(.61,1)
        field[#field+1]=n
    end
    -- A corridor of stars along the accelerating camera path. Each streak
    -- length follows its distance from the lens and tapers before it passes.
    local corridor={}
    for i=1,96 do
        local depth=40+288*(i/96)^1.36
        local theta=i*2.39996
        local r=depth*rnd(.038,.43)
        local pos=V(-depth*.158+r*cos(theta),depth*.054+r*sin(theta),depth*.58)
        local n=plate("halo",pos,depth*.013,1,rgb(starColors[i%6+1]),0)
        corridor[i]=n
    end
    -- Planets orbit a single protostar. The selected ocean world is the local origin.
    local sunPos=V(-22,5,-20)
    local sun=plate("sun",sunPos,15,1,white,0)
    -- Co-planar glare keeps the bright limb registered as it leaves the frame.
    local photosphere=plate("halo",sunPos,20,1,rgb("fff2a5"),0)
    local corona=plate("halo",sunPos+V(0,0,-.1),62,1,rgb("ff9a37"),0)
    local flare=plate("star",sunPos+V(0,0,.1),53,1,rgb("ffddb1"),0)
    local planets={}
    for i,s in ipairs({{8,1.9,"fc9161",1.45},{14,3.7,"ebb270",2.74},{43,8.9,"f9c598",-.36},{63,6.2,"a783fb",1.60}}) do
        local planet=solid("Orbital body",sunPos,V(s[2],s[2],s[2]),rgb(s[3]),Enum.Material.SmoothPlastic)
        planet.Shape=Enum.PartType.Ball
        planet.Transparency=1
        planets[i]={node=planet,r=s[1],a=s[4]}
    end
    local light=Instance.new("PointLight")
    light.Color=rgb("ffdfbb")
    light.Range=60*S
    light.Brightness=0
    light.Parent=sun.at
    local lens=Instance.new("BloomEffect")
    lens.Threshold=.88
    lens.Size=41
    lens.Intensity=0
    lens.Parent=workspace.CurrentCamera
    local focus=O.image(screen,"pelagos",white,2)
    local atmosphere=O.image(screen,"halo",rgb("288bf9"),1)
    local shimmer=O.image(screen,"brine",rgb("a5fff8"),3)
    local emitted,settled=false,false
    local lastAlpha=-1
    local function render(view,t)
        if t<0 then
            seed.Transparency=0
            seed.Size=(V(6,6,6))*S
            scale(pinpoint,.046+.024*step(-1,0,t))
            show(pinpoint,1)
        end
        local time=max(0,t)
        local expand=1-exp(-time*1.47)
        local birth=step(.18,2.86,t)

        local q=step(-1,0,t)
        local peak=exp(-time*3.6)
        local camera=workspace.CurrentCamera
        camera.CameraType=Enum.CameraType.Scriptable
        camera.FieldOfView=view.fov
        camera.CFrame=CF(view.x*S,view.y*S,view.z*S)*CFrame.Angles(0,0,math.rad(view.roll))
        camera.Focus=CF(view.x*S,view.y*S,(view.z-5)*S)
        if t>=0 and not emitted then
            emitted=true
            sparks:Emit(410)
            embers:Emit(520)
            gas:Emit(105)
        end
        lens.Intensity=.33+peak*1.8*step(-.05,.02,t)
        if not settled and t>=0 then
            local s=max(.001,expand)
            local impact=step(0,.065,t)
            scale(core,.01+impact*(.44+.58*expand))
            scale(arc,.01+impact*(.74+.61*expand))
            show(core,impact*(1-step(.48,2.5,time)))
            show(arc,impact*(1-step(.24,2.9,time)))
            for i,n in ipairs(jets) do
                local spread=1-exp(-time*n.rate)
                n.at.Position=(n.vel*(spread*(.68+.42*time)))*S
                scale(n,.002+spread*(1.37-.92*step(.12,2.9,time)))
                show(n,impact*(.71+.27*sin(i*4))*(1-step(.12,2.45,time)))
            end
            for i,b in ipairs(bursts) do
                scale(b,max(.001,(1-exp(-time*(2.3-.27*i)))*(1+.13*time)))
                show(b,(1-step(.44+i*.19,3.65+i*.22,t))*impact*(1-.132*i))
                b.img.Rotation=b.angle+time*(i==2 and -5.3 or 6.4)
            end
            scale(bloom,.025+q*.065+impact*(.58+expand*.56))
            show(bloom,(.49+q*.27+impact*.24)*(1-step(.4,3.6,t)))
            scale(streak,.04+.22*q+1.2*impact)
            show(streak,(.19*q+impact*.8)*(1-step(.08,1.8,t)))
            scale(pinpoint,.048+.12*q+impact*1.93)
            show(pinpoint,1-step(.1,3.1,t))
            seed.Transparency=step(.04,.6,t)
            local size=5+4*q+impact*65*peak
            seed.Size=(V(size,size,size))*S
            for _,n in ipairs(puffs) do
                n.at.Position=(n.vel*(s*(.83+time*.08)))*S
                scale(n,s)
                n.img.Rotation=n.angle+time*n.spin
                n.img.ImageColor3=rgb("ffae47"):Lerp(n.cold,step(.06,3.92,time))
                show(n,impact*.92*(1-step(1.72,6.4,t)))
            end
            local growth=step(0,5.5,t)
            local g=.014+.64*expand+.346*growth
            if t>=6.4 then g=1 end
            for i,n in ipairs(stars) do
                transforms[i]=CF((G+offsets[i]*g)*S)
                if lastAlpha~=birth then n.Transparency=1-birth end
            end
            lastAlpha=birth
            workspace:BulkMoveTo(stars,transforms,Enum.BulkMoveMode.FireCFrameChanged)
            for _,n in ipairs(field) do
                n.at.Position=((n.p-G)*g)*S
                scale(n,g)
                show(n,n.strength*birth)
            end
            scale(disc,g)
            scale(nucleus,g)
            show(disc,step(.18,2.96,t))
            show(nucleus,.77*birth)
            if t>=6.4 then
                settled=true
                -- Transparent emitters and billboards can stop participating in rendering.
                for _,group in ipairs({bursts,puffs,jets,{core,arc,pinpoint,bloom,streak}}) do
                    for _,n in ipairs(group) do n.bb.Enabled=false end
                end
            end
        end
        -- Pass through the sparse outer arm, where the local star dominates.
        local immersion=step(380,39,view.z)
        disc.img.ImageColor3=white:Lerp(rgb("626b99"),immersion*.91)
        if t>=10 and t<=16.9 then
            local speed=step(10,12.9,t)*(1-step(14.2,15.9,t))
            for _,n in ipairs(corridor) do
                local dz=view.z-n.p.Z
                local ratio=dz/view.z
                local alpha=step(.13,.47,ratio)*step(.96,.54,ratio)
                show(n,alpha*speed*.94)
                if alpha>0 then
                    local angle=math.atan2(view.y-n.p.Y,n.p.X-view.x)
                    n.img.Rotation=math.deg(angle)+view.roll
                    n.bb.Size=UDim2.fromScale(n.w*S*(1+speed*8*(1-ratio)),n.h*S*.56)
                end
            end
        end
        -- Magnify the outer arm about the solar system, carrying its star field
        -- outward with the same optical centre. The local corridor stays in front.
        if t>=9.4 and t<=16.9 then
            local dive=step(9.4,14.25,t)
            local magnify=exp(1.57*dive)
            local centre=G*(magnify-1)*S
            disc.at.Position=centre
            nucleus.at.Position=centre+V(0,0,S)
            scale(disc,magnify)
            scale(nucleus,magnify)
            for _,n in ipairs(field) do
                if n.p.Z<G.Z then
                    n.at.Position=V(n.p.X*magnify-G.X,n.p.Y*magnify-G.Y,n.p.Z-G.Z)*S
                    scale(n,magnify)
                end
            end
        end
        local a=Flight.visibility(view.z)
        light.Brightness=4*a
        local solar=G:Lerp(sunPos,expand)
        photosphere.at.Position=(solar-G-V(0,0,.04))*S
        show(photosphere,a)
        sun.at.Position=(solar-G)*S
        corona.at.Position=(solar-G-V(0,0,.1))*S
        flare.at.Position=(solar-G+V(0,0,.05))*S
        show(sun,a)
        show(corona,a*(.88+.07*sin(time*1.7)))
        show(flare,a*.92)
        sun.img.Rotation=time*1.65
        for i,n in ipairs(planets) do
            local ang=n.a+(time-15)*.42/math.sqrt(n.r)
            n.node.Position=(solar+V(n.r*cos(ang),n.r*(.21*sin(ang)-.16*cos(ang)),n.r*.57*sin(ang))*expand)*S
            n.node.Transparency=1-a
        end
        -- Perspective silhouette of radius 4.8 at z=-4.8. Zoom ends inside its ocean.
        local radius=4.8
        local depth=view.z+radius
        local diameter=(2*radius/.826)*depth/math.sqrt(view.z*(view.z+2*radius))
        local ocean=step(9.3,2.9,view.z)
        local apparent=min(diameter,depth/view.f*max(view.h,view.w)*6)
        local x,y=G.X*(1-expand),G.Y*(1-expand)
        O.project(atmosphere,view,x,y,-radius,apparent*1.7,apparent*1.7,.74*a,0)
        O.project(focus,view,x,y,-radius,apparent,apparent,a,0)
        O.project(shimmer,view,0,0,-.32,12,12,.77*ocean*(1-step(1,.1,view.z)),time*.55)
    end
    return {render=render,dispose=function() set:Destroy()
        lens:Destroy()
        for k,v in pairs(saved) do lighting[k]=v end
    end}
end
return Cosmos
