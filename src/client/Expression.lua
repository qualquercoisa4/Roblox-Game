-- The native head and its hair attachments stay intact, including in portraits.
local moods=require(script.Parent.Delivery).moods
local sin,abs=math.sin,math.abs
local defaults={"cautious","firm","anxious"}
local function blend(a,b,rate,dt)
    return a+(b-a)*(1-math.exp(-rate*dt))
end
return function(model,id)
    local face=model.Head:FindFirstChildWhichIsA("FaceControls",true)
    local idle=defaults[id]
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
        v.mouth=blend(v.mouth,performance and performance.mouth or 0,21,dt)
        v.emphasis=blend(v.emphasis,performance and performance.mouth or 0,5,dt)
        v.breath=blend(v.breath,performance and performance.breath or 0,15,dt)
        if face then
            local blink=math.max(0,1-abs((t+id*.41)%period-.14)/.117)
            local close=math.max(blink,v.breath*.78)
            local open=v.mouth*(.22+.12*sin(t*29)+.07*sin(t*17))
            for _,side in ipairs({"Left","Right"}) do
                write(side.."EyeClosed",close)
                write(side.."EyeUpperLidRaiser",shock+.26*v.brow)
                write(side.."InnerBrowRaiser",v.brow*.9+shock*.3)
                write(side.."OuterBrowRaiser",shock*.9+(side=="Right" and v.tension*.38 or .04))
                write(side.."BrowLowerer",v.tension*.78)
                write(side.."LipCornerDown",.48*v.brow+.14*v.tension)
            end
            write("EyesLookDown",.72*v.breath+.14*v.brow)
            write("EyesLookLeft",math.max(0,v.gaze*1.7))
            write("EyesLookRight",math.max(0,-v.gaze*1.7))
            write("JawDrop",open+shock*.75+.23*v.breath)
            write("Pucker",.4*v.breath+.15*open)
            write("LipPresser",.39*v.tension*(1-v.mouth)*(1-v.breath))
        end
        return v
    end
end
