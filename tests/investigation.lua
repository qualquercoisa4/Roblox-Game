for _,pt in ipairs({true,false}) do
    local function L(a,b) if pt then return a else return b end end
    local rows=dofile("src/client/Lines.lua")(L)
    local docs=dofile("src/client/Case.lua")(L)
    local make=dofile("src/client/Investigation.lua")
    local byId={}
    for _,r in ipairs(rows) do byId[r.id]=r end
    local function setup()
        local db=make(L,rows,docs)
        assert(db:nextPhoto().id=="before" and #db.queue==0)
        for _,p in ipairs(db.photos) do
            assert(db:nextPhoto()==p)
            db:read(p.folder,p.page) db:read(p.folder,p.page)
        end
        assert(#db.notes[4]==4 and not db:nextPhoto())
        return db
    end
    local db=make(L,rows,docs)
    db:answer(byId.alibi,false)
    assert(not db:challenge(byId.alibi,"camera") and db.trust==2)
    assert(not db:answer(byId.alibi,true,"camera") and not db.known["alibi+"])
    local tries=0
    for _,r in ipairs(rows) do
        for _,p in ipairs(setup().photos) do
            db=setup()
            assert(not db:challenge(r,p.id) and db.trust==2)
            for _,k in ipairs(r.needs) do db.known[k]=true end
            db:answer(r,false)
            assert(db:challenge(r,p.id)==(p.id==r.proof))
            if p.id~=r.proof then
                assert(db.trust==1 and db.errors==1)
                assert(not db:answer(r,true,p.id) and not db.known[r.id.."+"])
            else assert(db.trust==2 and db.errors==0) end
            tries=tries+1
        end
    end
    for seed=1,50 do
        math.randomseed(seed)
        db=setup()
        for i=1,3 do db:read(3,i) end
        for n=1,20 do
            local opts={}
            for i=1,3 do
                assert(#db:options(i)<=4)
                for _,o in ipairs(db:options(i)) do if not o.press then opts[#opts+1]=o.row end end
            end
            if #opts==0 then break end
            db:answer(opts[math.random(#opts)],false)
        end
        assert(not db.solved and not db.known.cargo and db.known.cash and db.known.noise)
        for j=1,2 do
            assert(not db:challenge(byId.key,"towels"))
        end
        assert(db.trust==0 and not db:challenge(byId.alibi,"camera"))
        assert(not db:answer(byId.alibi,true,"camera") and not db.known["alibi+"])
        db:read(1,1) db:read(1,1)
        assert(db.trust==1 and db.errors==2 and #db.notes[4]==4)
        assert(db:challenge(byId.alibi,"camera") and db:answer(byId.alibi,true,"camera"))
        assert(not db:challenge(byId.alibi,"camera"))
        db:answer(byId.cargo,false)
        assert(db:challenge(byId.cargo,"towels"))
        db:answer(byId.cargo,true,"towels")
        assert(db.solved and #db.queue==18 and db.trust==1)
        for i=1,3 do assert(#db:options(i)==0) end
    end
    print(pt and "PT" or "EN",tries,"evidence pairs, 50 complete paths")
end
