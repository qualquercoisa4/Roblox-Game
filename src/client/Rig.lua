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
    local face=model.Head:FindFirstChildOfClass("FaceControls")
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
    return function(base,t,sit,walk,shock,study,talk)
        local phase=t*9
        local breath=sin(t*2.3+id)
        local nervous=id==3 and sit or 0
        local bounce=nervous*(1+sin(t*16))*.5
        local lean=(id==2 and -.12 or -.04)*sit-.15*study+.19*shock
        local rise=height+(2.48-height)*sit+.08*walk*math.abs(sin(phase))+.19*shock+.018*breath
        local origin=base*C(0,rise,0)*A(modern and 0 or .2*lean,.055*sin(phase)*walk,0)
        bend("Waist",lean+.024*breath,.055*sin(t*1.5)*nervous,0)
        bend("Neck",-.22*study+.18*shock+.04*breath+.065*talk*sin(t*13)-(id==1 and .12 or 0),
            .08*sin(t*1.4)+nervous*.19*sin(t*3),id==1 and -.1 or .04*breath)
        for _,s in ipairs({-1,1}) do
            local side=s<0 and "Right" or "Left"
            local stride=s*sin(phase)*walk
            local knee=s<0 and bounce*.24 or 0
            local cross=s>0 and study or 0
            bend(side.."Hip",1.52*sit+.54*stride+knee+.24*cross,-.46*cross,s*.07*sit)
            bend(side.."Knee",-1.5*sit-.55*math.max(0,cos(phase)*s)*walk-knee*.6,0,0)
            bend(side.."Ankle",knee*.7,0,0)
            local reading=s<0 and .27+.075*cos(t*6) or .39
            local arm=.34*sit+study*(modern and reading or 1.1)-.53*stride+.62*shock+.08*talk*sin(t*4)
            bend(side.."Shoulder",arm,-.28*s*study,s*(.07+.31*shock+.025*breath))
            bend(side.."Elbow",.58*sit+(s<0 and 1.37 or .71)*study+.18*walk+.48*shock+.1*breath*sit,0,0)
        end
        solve(origin,angles)
        if face and not pcall(express,t,shock,talk) then face=nil end
    end
end
