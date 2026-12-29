-- The destination on the ocean is the origin. Positive Z points toward the viewer.
-- Cubic Hermite interpolation in log distance keeps the camera moving through scales.
local Flight={}
local knots={
    -- seconds, distance to sea, x, y, roll, vertical FOV
    {-1,1530,-126,45,0,51},
    {0,1530,-126,45,0,51},
    {.45,1680,-126,45,-1.4,60},
    {2.6,1460,-110,39,-3.2,58},
    {5.3,969,-96,31,1,53},
    {7.6,581,-78,24,6.3,50},
    {10.4,265,-30,12,9,53},
    {12.9,108,-14,4,4,56},
    {15.6,49,-9,2,-3,54},
    {18.3,19,-1.5,.65,-6,47},
    {20.1,9.6,.18,.29,-3,44},
    {22.4,2.1,.08,.07,1.4,48},
    {25,.09,.004,.0015,4.3,52},
    {28,.0024,-.00008,.000038,1,47},
    {31,.00042,0,0,0,42},
    {32,.00042,0,0,0,42},
}
Flight.duration=31
local function value(i,j)
    local v=knots[i][j]
    return j==2 and math.log(v) or v
end
local function slope(i,j)
    if i<=1 or i>=#knots then return 0 end
    local a=(value(i,j)-value(i-1,j))/(knots[i][1]-knots[i-1][1])
    local b=(value(i+1,j)-value(i,j))/(knots[i+1][1]-knots[i][1])
    if a*b<=0 then return 0 end
    return 2*a*b/(a+b)
end
function Flight.sample(t,w,h)
    t=math.max(-1,math.min(Flight.duration,t))
    local i=1
    while knots[i+1][1]<t do i=i+1 end
    local d=knots[i+1][1]-knots[i][1]
    local u=(t-knots[i][1])/d
    local function get(j)
        return value(i,j)+(value(i+1,j)-value(i,j))*u*u*(3-2*u)
            +d*u*(1-u)*((1-u)*slope(i,j)-u*slope(i+1,j))
    end
    local z,x,y,roll,fov=math.exp(get(2)),get(3),get(4),get(5),get(6)
    -- Limit the horizontal crop in portrait. No change to the path on rotation.
    fov=math.min(94,math.deg(2*math.atan(math.tan(math.rad(fov*.5))*math.max(1,h/w))))
    local shake=math.max(0,t)*math.exp(-3.2*math.max(t,0))
    return {x=x+68*shake*math.sin(29*t),y=y+51*shake*math.sin(36*t),z=z,
        roll=roll,c=math.cos(math.rad(roll)),s=math.sin(math.rad(roll)),
        fov=fov,f=.5*h/math.tan(math.rad(fov*.5)),w=w,h=h}
end
return Flight
