-- Numerical sagittal-plane test. The production solver receives mock R6/R15
-- pivots; compare world coordinates instead of only counting pose calls.
local function frame(y,z,a)
    local f={Y=y,RightVector={Y=0},UpVector={Y=math.cos(a)},LookVector={Y=math.sin(a)},y=y,z=z,a=a,Position={y=y,z=z}}
    return setmetatable(f,{
        __index=function(_,k)
            if k=="Rotation" then return frame(0,0,a) end
            if k=="Inverse" then return function() return frame(-y*math.cos(a)-z*math.sin(a),y*math.sin(a)-z*math.cos(a),-a) end end
        end,
        __mul=function(l,r)
            local c,s=math.cos(l.a),math.sin(l.a)
            return frame(l.y+r.y*c-r.z*s,l.z+r.y*s+r.z*c,l.a+r.a)
        end
    })
end
CFrame={new=function(x,y,z)
    if type(x)=="table" then return frame(x.y,x.z,0) end
    return frame(y or 0,z or 0,0)
end,Angles=function(x) return frame(0,0,x) end}
Enum={HumanoidDisplayDistanceType={},HumanoidRigType={R15=15}}
script={Parent={Skeleton="Skeleton"}}
require=function() return dofile("src/client/Skeleton.lua") end
local rig=dofile("src/client/Rig.lua")
local function fixture(mode)
    local set={}
    local model={IsA=function()return false end,GetDescendants=function()return set end,
        FindFirstChild=function(self,k)return self[k] end,
        FindFirstChildOfClass=function()return {RigType=mode==6 and 6 or 15,HipHeight=2} end}
    local function add(k,name,parent)
        local v={Name=name,Parent=parent or model,Size={X=1,Y=2,Z=1},FindFirstChildOfClass=function()end,
            IsA=function(_,q)return q==k or (q=="JointInstance" and k=="Motor6D") end}
        set[#set+1]=v return v
    end
    local function part(n)model[n]=add("BasePart",n) return model[n] end
    local function joint(name,a,b,offset,half)
        local x,y=CFrame.new(0,offset,0),CFrame.new(0,half,0)
        if mode=="constraints" or mode=="attachments" then
            local u=add("Attachment",name.."RigAttachment",a)
            local v=add("Attachment",name.."RigAttachment",b)
            u.CFrame=x v.CFrame=y
            if mode=="constraints" then
                local j=add("AnimationConstraint",name)
                j.Attachment0=u j.Attachment1=v
            end
        else
            local j=add("Motor6D",name)
            j.Part0=a j.Part1=b j.C0=x j.C1=y
        end
    end
    local root=part("HumanoidRootPart")
    local torso=part("Torso")
    joint("Root",root,torso,0,0)
    joint("Neck",torso,part("Head"),1,-.5)
    for _,s in ipairs({"Right","Left"}) do
        local arm,leg=part(s.."Arm"),part(s.."Leg")
        model[s.."UpperLeg"]=leg
        leg.Size.Y=1
        joint(s.."Shoulder",torso,arm,.8,.5)
        joint(s.."Hip",torso,leg,-1,.5)
        if mode~=6 then
            joint(s.."Elbow",arm,part(s.."Forearm"),-.5,.5)
            joint(s.."Knee",leg,part(s.."Shin"),-.5,.5)
        end
    end
    return model
end
for _,mode in ipairs({6,15,"constraints","attachments"}) do
    local m=fixture(mode)
    local pose=rig(m,3)
    local function at(t,s,w,j,r)pose(CFrame.new(),t,s,w,j,r,0) end
    at(0,1,0,0,1)
    local reading=m.RightArm.CFrame
    local thigh=m.LeftLeg.CFrame
    local bottom=thigh.Y-(math.abs(thigh.UpVector.Y)+math.abs(thigh.LookVector.Y))/2
    assert(bottom>=1.52,"seat penetration")
    assert(m.RightLeg.CFrame.z<-.4)
    at(0,0,0,0,0)
    local head=m.Head.CFrame
    assert(math.abs(m.RightArm.CFrame.z-reading.z)>.14)
    assert(math.abs(m.RightLeg.CFrame.z)<.01)
    at((math.pi*1.5-3*1.28)/(8.65+.32*3),0,1,0,0)
    assert(math.abs(m.LeftLeg.CFrame.z-m.RightLeg.CFrame.z)>.4)
    at(0,0,0,1,0)
    assert(m.Head.CFrame.y>head.y+.12)
    at(.1,1,0,0,0)
    local y=m.RightLeg.CFrame.y
    at(.3,1,0,0,0)
    assert(math.abs(y-m.RightLeg.CFrame.y)>.07)
    print("pose OK",mode)
end
