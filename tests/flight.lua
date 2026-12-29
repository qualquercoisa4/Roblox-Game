local flight=dofile("src/client/Flight.lua")
for _,size in ipairs({{1920,1080},{900,420},{420,900},{768,1024}}) do
    local last
    for i=-60,flight.duration*60 do
        local t=i/60
        local v=flight.sample(t,size[1],size[2])
        assert(v.z>0 and v.f>0 and v.fov<100)
        if last then
            assert(math.abs(math.log(v.z/last.z))<.032,"zoom discontinuity")
            assert(math.abs(v.roll-last.roll)<.18,"roll discontinuity")
            assert(math.abs(v.x-last.x)*v.f/v.z<v.w*.023,"lateral discontinuity")
        end
        if t>=18 then assert(math.abs(v.x)*v.f/v.z<v.w*.38) end
        if t==31 then assert(math.abs(v.x)+math.abs(v.y)<1e-12) end
        last=v
    end
    print("Track OK",size[1],size[2])
end
