-- Bound catalog requests; late responses cannot overwrite an accepted avatar.
-- Each attempt owns a staging folder, so failed rigs do not leave duplicate actors.
return function(jobs,ready,failed,makeStage,alive)
    local remaining=0
    local requiredError
    local finished=false
    local function completed(job,err)
        if finished or not alive() then return end
        if err and not job.optional then requiredError={job.name,err} end
        if not job.optional then remaining=remaining-1 end
        if remaining==0 then
            finished=true
            if requiredError then failed(table.unpack(requiredError)) else ready() end
        end
    end
    for _,job in ipairs(jobs) do
        if not job.optional then remaining=remaining+1 end
    end
    local function launch(job,basic)
        if not alive() then return end
        local stage=makeStage(job.name)
        local settled=false
        local function finish(ok,result)
            if settled then
                if ok and typeof(result)=="Instance" then result:Destroy() end
                return
            end
            settled=true
            if not alive() then stage:Destroy() return end
            if ok and result then
                job.accept(result)
                completed(job)
            else
                stage:Destroy()
                warn("Zuspicious avatar:",job.name,result)
                if not basic then launch(job,true)
                else completed(job,tostring(result)) end
            end
        end
        task.delay(basic and 12 or 18,function() finish(false,"asset timeout") end)
        task.spawn(function()
            local ok,result=pcall(job.job,stage,basic)
            if settled and ok and type(result)=="table" and result.photo then
                result.photo:Destroy()
            end
            finish(ok,result)
        end)
    end
    if remaining==0 then finished=true ready() end
    for _,job in ipairs(jobs) do launch(job,false) end
end
