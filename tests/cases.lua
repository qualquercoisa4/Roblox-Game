local function load(L,name) return dofile("src/client/"..name..".lua")(L) end
for _,pt in ipairs({true,false}) do
    local function L(a,b) return pt and a or b end
    local catalog=dofile("src/client/Catalog.lua")(L,load(L,"Case"),load(L,"Lines"))
    assert(#catalog==4 and catalog[1].tutorial)
    local names={}
    for i,c in ipairs(catalog) do
        assert(#c.people==3 and #c.docs[3]==3)
        for j,p in ipairs(c.people) do
            assert(p.name==c.docs[3][j][1] and not names[p.name])
            names[p.name]=true
            assert(p.hello and p.bye and p.voice and p.palette)
        end
        if i>1 then
            local db=dofile("src/client/Investigation.lua")(L,c.rows,c.docs,c)
            for _,p in ipairs(db.photos) do db:read(p.folder,p.page) end
            assert(not db:readyReport() and not db:closeCase(c.culprit))
            while not db:readyReport() do
                local progress=false
                for _,r in ipairs(c.rows) do
                    if db:ready(r) and not db.known[r.id] then
                        db:answer(r,false)
                        progress=true
                    end
                    if r.proof and db.known[r.id] and not db.known[r.id.."+"] and db.known[r.proof] then
                        local wrong
                        for _,p in ipairs(db.photos) do if p.id~=r.proof then wrong=p.id break end end
                        assert(not db:challenge(r,wrong))
                        assert(db:challenge(r,r.proof))
                        db:answer(r,true,r.proof)
                        progress=true
                    end
                end
                assert(progress,"case progression deadlocked: "..c.id)
            end
            for _,id in ipairs(c.required) do db.known[id]=nil assert(not db:readyReport()) db.known[id]=true end
            for suspect=1,3 do if suspect~=c.culprit then assert(not db:closeCase(suspect)) end end
            assert(db:closeCase(c.culprit) and db.solved)
        end
    end
end
print("All four case catalogs, PT/EN progression, proof gates and accusation validation OK")
