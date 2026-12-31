local C,A= CFrame.new,CFrame.Angles
local sin,cos=math.sin,math.cos
return function(model,id)
    local root=model:FindFirstChild("HumanoidRootPart")
    local hum=model:FindFirstChildOfClass("Humanoid")
    assert(root and hum and model:FindFirstChild("Head"))
    hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
    hum.EvaluateStateMachine=false hum.AutoRotate=false
    local modern=hum.RigType==Enum.HumanoidRigType.R15
    local joints={}
    for _,v in ipairs(model:GetDescendants()) do
        if v:IsA("BasePart") then
            v.Anchored=v==root v.CanCollide=false v.CanTouch=false v.CanQuery=false
        elseif v:IsA("Motor6D") then
            joints[v.Name:gsub(" ","")]={v,v.C0}
        elseif v:IsA("LuaSourceContainer") or v:IsA("Animator") then v:Destroy() end
    end
    local function bend(name,x,y,z)
        local j=joints[name]
        if j then
            j[1].C0=C(j[2].Position)*A(x,y,z)*j[2].Rotation
        end
    end
    local height=modern and hum.HipHeight+root.Size.Y/2 or 3
    if height<2 then height=3 end
    local face=model.Head:FindFirstChildOfClass("FaceControls")
    if face then pcall(function()
        face.LeftBrowLowerer=.7 face.RightOuterBrowRaiser=.85
    end) end
    return function(base,t,sit,walk,shock,study,talk)
        local phase=t*9
        local breath=sin(t*2.3+id)
        local nervous=id==3 and sit or 0
        local bounce=nervous*(1+sin(t*16))*.5
        local lean=(id==2 and -.12 or -.04)*sit-.15*study+.19*shock
        local rise=height+(2.48-height)*sit+.08*walk*math.abs(sin(phase))+.19*shock+.018*breath
        root.CFrame=base*C(0,rise,0)*A(modern and 0 or lean,.055*sin(phase)*walk,0)
        bend("Waist",lean+.024*breath,.055*sin(t*1.5)*nervous,0)
        bend("Neck",-.22*study+.18*shock+.04*breath+.065*talk*sin(t*13)-(id==1 and .12 or 0),
            .08*sin(t*1.4)+nervous*.19*sin(t*3),id==1 and -.1 or .04*breath)
        for _,s in ipairs({-1,1}) do
            local side=s<0 and "Right" or "Left"
            local stride=s*sin(phase)*walk
            local knee=s<0 and bounce*.16 or 0
            bend(side.."Hip",1.52*sit+.54*stride+knee,0,s*.07*sit)
            bend(side.."Knee",-1.5*sit-.55*math.max(0,cos(phase)*s)*walk-knee*.6,0,0)
            bend(side.."Ankle",knee*.7,0,0)
            local reading=s<0 and .74+.06*cos(t*6) or .62
            local arm=.34*sit+study*reading-.53*stride+.62*shock+.08*talk*sin(t*4)
            bend(side.."Shoulder",arm,.12*s*study,s*(.07+.31*shock+.025*breath))
            bend(side.."Elbow",.58*sit+.78*study+.18*walk+.48*shock+.1*breath*sit,0,0)
        end
    end
end
