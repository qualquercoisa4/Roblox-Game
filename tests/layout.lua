local layout=dofile("src/client/Layout.lua")
local tests=0
for _,size in ipairs({{320,568},{390,844},{768,1024},{640,320},{568,320},{844,390},{1024,768},{1280,720},{1920,1080},{3440,1440},{915,412},{720,480},{480,480},{480,320},{412,915}}) do
    local w,h=table.unpack(size)
    local r=layout(w,h)
    if w>=1024 and not r.wide then assert(r.book[1]+r.book[3]<w/2-100) end
    local function check(...)
        local keys={...}
        for i,k in ipairs(keys) do
            local x,y,a,b=table.unpack(r[k])
            assert(x>=0 and y>=0 and x+a<w+1 and y+b<h+1 and a>0 and b>0,k)
            for j=i+1,#keys do
                local u,v,c,d=table.unpack(r[keys[j]])
                assert(x+a<=u+.01 or u+c<=x+.01 or y+b<=v+.01 or v+d<=y+.01,k.." touches "..keys[j])
                tests=tests+1
            end
        end
    end
    check("speech","q1","q2","q3","q4","page","notes","returnBtn","toast","book")
    check("speech","empty","notes","returnBtn","toast","book")
    check("read","tag1","tag2","tag3","back","deskNotes","toast")
    check("read","deskNotes","go","toast")
    check("back","confirm","toast")
end
print(tests,"layout checks passed")
