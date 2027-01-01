-- The native head and its hair attachments stay intact, including in portraits.
local moods=require(script.Parent.Delivery).moods
local sin,abs=math.sin,math.abs
local defaults={"anxious","firm","skeptical"}
local function blend(a,b,rate,dt)
    return a+(b-a)*(1-math.exp(-rate*dt))
end
return function(model,id,mood)
    local face=model.Head:FindFirstChildWhichIsA("FaceControls",true)
    local idle=mood or defaults[id]
    local values={mouth=0,breath=0,emphasis=0}
    for k,v in pairs(moods[idle]) do values[k]=v end
    local disabled={}
    local function write(key,value)
        if disabled[key] then return end
        if not pcall(function() face[key]=math.clamp(value,0,1) end) then disabled[key]=true end
    end
    local period=({3.83,5.11,2.74})[id]
    return function(t,shock,performance,dt)
        local v=values
        local target=moods[performance and performance.emotion or idle] or moods.calm
        for k,b in pairs(target) do v[k]=blend(v[k],b,5.3,dt) end
        v.doubt=blend(v.doubt or 0,target==moods.skeptical and 1 or 0,9,dt)
        v.show=blend(v.show or 0,performance and performance.show and 1 or 0,6,dt)
        v.mouth=blend(v.mouth,performance and performance.mouth or 0,21,dt)
        v.emphasis=blend(v.emphasis,performance and performance.mouth or 0,5,dt)
        v.breath=blend(v.breath,performance and performance.breath or 0,15,dt)
        if face then
            local blink=math.max(0,1-abs((t+id*.41)%period-.14)/.117)
            local close=math.max(blink,v.breath*.78)
            local open=v.mouth*(.22+.12*sin(t*29)+.07*sin(t*17))
            for _,side in ipairs({"Left","Right"}) do
                write(side.."EyeClosed",close)
                local left=side=="Left"
                local worry=id==1 and 1 or (id==2 and .44 or .74)
                local doubt=id==2 and left and .65 or 0
                local wide=id==3 and .68 or .25
                write(side.."EyeUpperLidRaiser",shock+wide*v.brow)
                write(side.."CheekRaiser",id==2 and .48*v.tension or .06)
                write(side.."InnerBrowRaiser",v.brow*worry+shock*.5+(id==1 and .28 or 0))
                write(side.."OuterBrowRaiser",shock*.93+doubt+(left and v.doubt or 0)+((id==3 and not left) and v.brow*.57 or .03))
                write(side.."BrowLowerer",(left and -v.doubt or .6*v.doubt)+v.tension*(id==2 and (left and .12 or 1.15) or .55))
                write(side.."LipCornerDown",(id==1 and .86 or .39)*v.brow+.16*v.tension)
            end
            write("EyesLookDown",.72*v.breath+.14*v.brow)
            write("EyesLookLeft",math.max(0,v.gaze*1.7))
            write("EyesLookRight",math.max(0,-v.gaze*1.7))
            write("JawDrop",open+(id==3 and v.brow*.17 or 0)+shock*.75+.23*v.breath)
            write("Pucker",.4*v.breath+.15*open)
            write("LipPresser",.39*v.tension*(1-v.mouth)*(1-v.breath))
        end
        return v
    end
end
