local flight=dofile("src/client/Flight.lua")
for _,size in ipairs({{1920,1080},{900,420},{420,900},{768,1024}}) do
    local last
    for i=-60,math.floor(flight.duration*60+.5) do
        local t=i/60
        local v=flight.sample(t,size[1],size[2])
        assert(v.z>0 and v.f>0 and v.fov<100)
        if last then
            assert(math.abs(math.log(v.z/last.z))<.032,"zoom discontinuity")
            assert(math.abs(v.roll-last.roll)<.18,"roll discontinuity")
            assert(math.abs(v.x-last.x)*v.f/v.z<v.w*.023,"lateral discontinuity")
        end
        if t>=18 then assert(math.abs(v.x)*v.f/v.z<v.w*.38) end
        if t==flight.duration then assert(math.abs(v.x)+math.abs(v.y)<1e-12) end
        local a=flight.visibility(v.z)
        if t<=12.9 then assert(a==0) end
        if t>=14.6 then assert(a==1) end
        if last then assert(math.abs(a-flight.visibility(last.z))<.024) end
        if t>=flight.arrival and t<=flight.departure then
            local bottom=.5+(v.y/(v.z+4.8)+4.8/math.sqrt(v.z*(v.z+9.6)))*v.f/v.h
            assert(bottom<.80,"planet too close to caption")
            assert(math.abs(v.z-14)<1e-7 and v.x==0 and v.y==-.76 and v.roll==-2 and math.abs(v.fov-flight.sample(17,size[1],size[2]).fov)<1e-6)
        end
        last=v
    end
    print("Track OK",size[1],size[2])
end
