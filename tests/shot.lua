local shot=dofile('src/client/Shot.lua')
for _,ar in ipairs({.428,.5625,.82,1,1.05,1.27,1.77,2.35}) do
    local prev
    for i=0,231 do
        local t=i/60
        local x,y,z,ty,tz,fov,k=shot.sample(t,ar)
        assert(y>3 and y<10.6 and fov<100)
        if prev then
            assert(math.sqrt((x-prev[1])^2+(y-prev[2])^2+(z-prev[3])^2)<.27)
            assert(k>=prev[4])
        end
        prev={x,y,z,k}
        if i==231 then
            local d=math.sqrt((y-ty)^2+(z-tz)^2)
            local hw=d*math.tan(math.rad(.5*fov))*ar
            print(ar,y,hw)
            assert(k==1 and hw>2.78)
        end
    end
end
