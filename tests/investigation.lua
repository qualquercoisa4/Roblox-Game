for _,pt in ipairs({true,false}) do
 local function L(a,b) if pt then return a else return b end end
 local rows=dofile("src/client/Lines.lua")(L)
 local docs=dofile("src/client/Case.lua")(L)
 local make=dofile("src/client/Investigation.lua")
 local by={}
 for _,r in ipairs(rows) do by[r.id]=r end
 for seed=1,100 do
    math.randomseed(seed)
    local db=make(L,rows,docs)
    for _,p in ipairs(db.photos) do db:read(p.folder,p.page) end
    assert(#db.notes[4]==4 and not db:nextPhoto())
    db:answer(by.door,false)
    assert(not db:challenge(by.door,"cover") and db.trust==2)
    for n=1,2 do assert(not db:challenge(by.door,"early")) end
    assert(db.trust==0 and not db:challenge(by.door,"late"))
    db:read(1,1)
    assert(db.trust==1 and db.errors==2 and #db.notes[4]==4)
    local challenges=0
    for n=1,20 do
        local options={}
        for i=1,3 do
            local current=db:options(i)
            assert(#current<=4)
            for _,o in ipairs(current) do
                local r=o.row
                if o.press then
                    if r.proof and db.known[r.proof] then
                        local found=false
                        for _,sources in ipairs({db.photos,db:sources(r)}) do
                            for _,v in ipairs(sources) do if v.id==r.proof then found=true end end
                        end
                        assert(found)
                        options[#options+1]=o
                    end
                elseif not db.known[r.id] then options[#options+1]=o end
            end
        end
        assert(#options>0,"dead end")
        local o=options[math.random(#options)]
        local r=o.row
        if o.press then
            assert(db:challenge(r,r.proof))
            challenges=challenges+1
        end
        db:answer(r,o.press,r.proof)
        if db.solved then break end
    end
    assert(db.solved and challenges==4 and db.known.cover and db.known.slip and db.known.list)
 end
 print(pt and "PT" or "EN","100 routes passed")
end
