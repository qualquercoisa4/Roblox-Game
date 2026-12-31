local make=dofile("src/client/Investigation.lua")
for _,pt in ipairs({true,false}) do
    local function L(a,b) assert(a and b) if pt then return a else return b end end
    local rows=dofile("src/client/Lines.lua")(L)
    local docs=dofile("src/client/Case.lua")(L)
    local ids={}
    local total=0
    for _,r in ipairs(rows) do
        assert(not ids[r.id] and r.q and r.a)
        ids[r.id]=r
        total=total+1+(r.p and 1 or 0)
    end
    local db=make(L,rows,docs)
    assert(#db.queue==0 and #db:options(1)==3 and #db:options(3)==3)
    assert(not db:answer(ids.money,false) and not db:answer(ids.desk,true) and #db.queue==0)
    assert(not db:answer(ids.desk,false) and #db:options(2)==3)
    assert(db:answer(ids.desk,true) and #db:options(2)==4)
    assert(not db:answer(ids.desk,true) and #db.queue==2)
    assert(db:answer(ids.cart,false) and #db:options(2)==5)
    assert(not db:answer(ids.cart,false))
    assert(#make(L,rows,docs).notes[1]==0)
    for seed=1,50 do
        math.randomseed(seed)
        local state=make(L,rows,docs)
        local unread={}
        for i,pages in ipairs(docs) do for j in ipairs(pages) do table.insert(unread,{i,j}) end end
        for n=1,total+10 do
            local opts={}
            for i=1,3 do for _,v in ipairs(state:options(i)) do table.insert(opts,v) end end
            if #unread>0 and (#opts==0 or math.random()<.28) then
                local p=table.remove(unread,math.random(#unread))
                state:read(p[1],p[2]) state:read(p[1],p[2])
            else
                assert(#opts>0,"blocked")
                local o=opts[math.random(#opts)]
                state:answer(o.row,o.press)
            end
            assert(#state.queue==n,"duplicate or missing note")
        end
        assert(state.known["end"])
        for i=1,3 do assert(#state:options(i)==0) end
    end
    print(pt and "PT" or "EN",#rows,total-#rows,total+10)
end
