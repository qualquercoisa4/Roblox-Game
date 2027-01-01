local C,A= CFrame.new,CFrame.Angles
local sin,cos=math.sin,math.cos
return function(model,id)
    local root=model:FindFirstChild("HumanoidRootPart")
    local hum=model:FindFirstChildOfClass("Humanoid")
    assert(root and hum and model:FindFirstChild("Head"))
    hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
    hum.EvaluateStateMachine=false hum.AutoRotate=false
    local modern=hum.RigType==Enum.HumanoidRigType.R15
    local solve=require(script.Parent.Skeleton)(model)
    local angles={}
    local function bend(name,x,y,z)
        angles[name]=A(x,y,z)
    end
    local height=modern and hum.HipHeight+root.Size.Y/2 or 3
    if height<2 then height=3 end
    -- Calibrate from the thigh bounds of this avatar, including scaled bundles.
    -- Both sets use seat tops at 1.52. Do this once so a bouncing knee cannot
    -- continuously lift the entire actor.
    local seatedHeight=3.03
    local thigh=model:FindFirstChild("RightUpperLeg") or model:FindFirstChild("Right Leg")
    if thigh then
        local neutral={}
        for _,side in ipairs({"Left","Right"}) do
            neutral[side.."Hip"]=A(math.pi/2,0,0)
            neutral[side.."Knee"]=A(-math.pi/2,0,0)
        end
        solve(C(),neutral)
        local function bottom(b)
            local f,v=b.CFrame,b.Size
            return f.Y-.5*(math.abs(f.RightVector.Y)*v.X+math.abs(f.UpVector.Y)*v.Y+math.abs(f.LookVector.Y)*v.Z)
        end
        seatedHeight=1.55-math.min(bottom(thigh),bottom(model:FindFirstChild("LowerTorso") or model.Torso))
    end
    local face=id==0 and model.Head:FindFirstChildOfClass("FaceControls")
    local function express(t,shock,talk)
        if not face then return end
        local blink=math.max(0,1-math.abs((t+id)%4-.14)*8)
        face.LeftEyeClosed=blink face.RightEyeClosed=blink
        face.LeftBrowLowerer=(id==2 or id==0) and .84 or 0
        face.RightOuterBrowRaiser=id==2 and .84 or shock*.85
        face.LeftInnerBrowRaiser=id==1 and .95 or .5*shock
        face.RightInnerBrowRaiser=id==1 and .95 or .5*shock
        face.JawDrop=math.min(1,shock+.32*talk*math.abs(sin(t*12)))
    end
    return function(base,t,sit,walk,shock,study,talk,acting)
        local sigh=acting and acting.breath or 0
        local gaze=acting and acting.gaze or 0
        local accent=acting and acting.gesture*acting.emphasis or 0
        local phase=t*(8.65+.32*id)+id*1.28
        local breath=sin(t*2.3+id)
        local nervous=id==3 and sit or 0
        local bounce=nervous*(1+sin(t*16))*.5
        local lean=({[0]=-.04,-.13,.015,-.085})[id]*sit-.15*study+.19*shock
        if acting then lean=lean+sit*(acting.lean-.11*sigh) end
        local rise=height+(seatedHeight-height)*sit+.08*walk*math.abs(sin(phase))+.19*shock+.018*breath*(1-sit)
        local origin=base*C(0,rise,0)*A(modern and 0 or .2*lean,.055*sin(phase)*walk,0)
        bend("Waist",lean+.024*breath,.055*sin(t*1.5)*nervous+.25*gaze,accent*.048*sin(t*4))
        bend("Neck",-.22*study+.18*shock-.18*sigh+.04*breath+.065*talk*sin(t*13)-(id==1 and .12 or 0),
            gaze+.058*sin(t*1.4)+nervous*.105*sin(t*3),id==1 and -.1 or .04*breath)
        for _,s in ipairs({-1,1}) do
            local side=s<0 and "Right" or "Left"
            local stride=s*sin(phase)*walk
            local knee=s<0 and bounce*.24 or 0
            local cross=s>0 and study or 0
            bend(side.."Hip",1.575*sit+.54*stride+knee+.24*cross,-.46*cross,s*.07*sit)
            bend(side.."Knee",-1.5*sit-.55*math.max(0,cos(phase)*s)*walk-knee*.6,0,0)
            bend(side.."Ankle",knee*.7,0,0)
            local reading=s<0 and .27+.075*cos(t*6) or .39
            local rest=({[0]=.34,.48,.24,.41})[id]+s*.045*sin(t*1.75+id)
            local arm=rest*sit+study*(modern and reading or 1.1)-.53*stride+.62*shock+.08*talk*sin(t*4)
            local present=s<0 and acting and acting.show or 0
            bend(side.."Shoulder",arm+.87*present+.19*sigh+accent*(s==(id==2 and 1 or -1) and .47 or .08),-.52*s*study-.18*s*sit*(1-study),-s*(.07+.31*shock+.025*breath))
            bend(side.."Elbow",.58*sit+(s<0 and 1.37 or .71)*study+.18*walk+.48*shock+.1*breath*sit+.27*accent,0,0)
        end
        solve(origin,angles)
        if face and not pcall(express,t,shock,talk) then face=nil end
    end
end
