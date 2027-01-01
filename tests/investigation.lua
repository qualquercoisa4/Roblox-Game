for _,pt in ipairs({true,false}) do
 local function L(a,b) if pt then return a else return b end end
 local rows=dofile("src/client/Lines.lua")(L)
 local docs=dofile("src/client/Case.lua")(L)
 local db=dofile("src/client/Investigation.lua")(L,rows,docs)
 local by={}
 for _,r in ipairs(rows) do by[r.id]=r end
 assert(not db:closeCase())
 db.consulted=true
 for _,p in ipairs(db.photos) do db:read(p.folder,p.page) end
 for _,id in ipairs({"watch","key","door"}) do db:answer(by[id],false) end
 assert(not db:challenge(by.key,"list"))
 assert(not db:challenge(by.door,"early"))
 assert(db:challenge(by.door,"late"))
 db:answer(by.door,true,"late")
 db:answer(by.list,false)
 assert(db:challenge(by.key,"list"))
 db:answer(by.key,true,"list")
 assert(not db:readyReport())
 db:answer(by.sew,false)
 assert(not db:closeCase())
 db:answer(by.deadline,false)
 for k in pairs(db.known) do
    db.known[k]=false
    assert(not db:closeCase(),k)
    db.known[k]=true
 end
 assert(db:closeCase() and db.solved and not db:closeCase())
end
print("Guided closure OK")
