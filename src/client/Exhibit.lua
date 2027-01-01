local S=require(script.Parent.Set)
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
return function(room,actor,key,L)
    local roster=key~="slip"
    local paper=S.part(room,"Evidence",C(),V(roster and 2.25 or 1.68,1.44,.018),"fff2ce")
    local gui=Instance.new("SurfaceGui",paper)
    gui.Face=Enum.NormalId.Front gui.CanvasSize=Vector2.new(roster and 720 or 538,460)
    gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize gui.LightInfluence=.05
    local function ink(y,h,text,red)
        local line=Instance.new("TextLabel",gui)
        line.Size=UDim2.fromScale(.94,h) line.Position=UDim2.fromScale(.03,y)
        line.BackgroundTransparency=1 line.TextColor3=Color3.fromHex(red and "942a24" or "162127")
        line.Font=Enum.Font.Code line.TextScaled=true line.Text=text
    end
    if key=="copy" then
        paper.Color=Color3.fromHex("c3dae6")
        ink(.05,.14,L("302 / VIA CARBONO","302 / CARBON COPY"),true)
        ink(.26,.16,"23:12   R$ 180")
        ink(.48,.15,L("ENVELOPE DE L. PRADO","FROM L. PRADO"))
        ink(.70,.17,L("RECEBI: CAIO LUZ","RECEIVED: CAIO LUZ"),true)
    else
    ink(.06,.15,roster and L("ÍRIS / NOITE","IRIS / NIGHT") or "IRIS • 02",true)
    ink(.28,.16,roster and "PRADO    17" or "23:20:16")
    ink(.49,.16,roster and "ALVES    31" or L("CRACHÁ 17","BADGE 17"))
    ink(.70,.16,roster and "LUZ      24" or L("ABRIU","OPEN"),true)
    end
    local clock=0
    return {part=paper,step=function(dt,cam,wide)
        clock=math.min(1,clock+dt/.95)
        local t=clock*clock*(3-2*clock)
        local hand=actor.model.RightHand.Position
        local dest=C(20,3.14,19.45)*A(0,math.pi,0)*A(math.pi/2,0,0)
        paper.CFrame=(C(hand)*A(0,math.pi,0)*A(.65,0,0)):Lerp(dest,t)+V(0,.68*math.sin(math.pi*t),0)
        local aspect=cam.ViewportSize.X/cam.ViewportSize.Y
        local height=wide and 3.2 or math.max(4.6,2.65/aspect)
        local x=wide and 20+.28*height*aspect or 20
        local z=19.45+(wide and 0 or .23*height)
        local eye=V(x,6.15,z+.25)
        cam.CFrame=cam.CFrame:Lerp(CFrame.lookAt(eye,V(x,3.14,z)),t)
        cam.FieldOfView=cam.FieldOfView+(math.deg(2*math.atan(height/6.02))-cam.FieldOfView)*t
    end}
end
