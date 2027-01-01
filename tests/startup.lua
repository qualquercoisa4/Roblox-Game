-- A simulated scheduler exercises success, catalog errors and hung avatar requests.
local startup=dofile("src/client/Startup.lua")
local time,queue=0,{}
local function schedule(sec,f) queue[#queue+1]={at=time+sec,fn=f} end
local function advance(to)
    while true do
        local index
        for i,v in ipairs(queue) do
            if v.at<=to and (not index or v.at<queue[index].at) then index=i end
        end
        if not index then break end
        local v=table.remove(queue,index)
        time=v.at v.fn()
    end
    time=to
end
task={delay=schedule,spawn=function(f)
    schedule(0,function()
        local thread=coroutine.create(f)
        local function resume()
            local ok,wait=coroutine.resume(thread)
            assert(ok,wait)
            if coroutine.status(thread)~="dead" then schedule(wait,resume) end
        end
        resume()
    end)
end}
typeof=type
warn=function()end
local accepted,stages,done,errors
local function run(jobs)
    time,queue,accepted,stages,done,errors=0,{},{},{},0,0
    for _,j in ipairs(jobs) do
        j.accept=function(value)
            assert(not accepted[j.name],"late response overwrote actor")
            accepted[j.name]=value
        end
    end
    startup(jobs,function() done=done+1 end,function() errors=errors+1 end,function()
        local stage={Destroy=function(self) self.destroyed=true end}
        stages[#stages+1]=stage
        return stage
    end,function()return true end)
end
run({
    {name="detective",job=function() return "original" end},
    {name="mentor",optional=true,job=function() coroutine.yield(99) return "late portrait" end}
})
advance(1)
assert(done==1 and errors==0 and accepted.detective=="original")
advance(120)
assert(done==1 and errors==0)
run({{name="Bia",job=function(_,basic)
    if not basic then coroutine.yield(40) return "late" end
    return "fallback"
end}})
advance(19)
assert(done==1 and errors==0 and accepted.Bia=="fallback" and stages[1].destroyed)
advance(50)
assert(done==1 and accepted.Bia=="fallback")
run({{name="Nilo",job=function() coroutine.yield(99) return "late" end}})
advance(31)
assert(done==0 and errors==1 and stages[1].destroyed and stages[2].destroyed)
advance(120)
assert(done==0 and errors==1 and not accepted.Nilo)
run({{name="Davi",job=function(_,basic) if not basic then error("catalog error") end return "fallback" end}})
advance(1)
assert(done==1 and accepted.Davi=="fallback")
print("Startup success, optional mentor, fallback, timeout and late replies OK")
