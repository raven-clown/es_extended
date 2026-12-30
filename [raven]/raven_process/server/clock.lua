ProcessClock = {}

--@ One clock for everybody who works. It looks at all of them in one go and stands still while nobody works

local Clock = ProcessClock
local TICK <const> = math.max(50, tonumber(Config.Tick) or 100)
local CHECK <const> = math.max(250, tonumber(Config.CheckEvery) or 1000)

local jobs, ticking = {}, false

--@ server/work.lua fills these in. due runs once the time of a job is over, check now and then in between, late while a hook thinks
Clock.due = function(job)
end
Clock.late = function(job, now)
end
Clock.check = function(job, now)
end

local function tick()
    local now = GetGameTimer()
    for i = #jobs, 1, -1 do
        local job = jobs[i]
        if not job then
            goto next
        end
        if job.held then
            if now >= job.checkAt then
                job.checkAt = now + CHECK
                Clock.late(job, now)
            end
            goto next
        end
        if job.dueAt and now >= job.dueAt and not job.playing then
            --@ Whatever waits in there waits alone
            job.dueAt = nil
            Citizen.CreateThreadNow(function()
                Clock.due(job)
            end)
        elseif now >= job.checkAt then
            job.checkAt = now + CHECK
            Clock.check(job, now)
        end
        ::next::
    end
end

function Clock.add(job)
    job.checkAt = GetGameTimer() + CHECK
    jobs[#jobs + 1] = job
    job.seat = #jobs
    if ticking then
        return
    end
    ticking = true
    CreateThread(function()
        while #jobs > 0 do
            Wait(TICK)
            tick()
        end
        ticking = false
    end)
end

function Clock.remove(job)
    local seat, last = job.seat, jobs[#jobs]
    if not seat or jobs[seat] ~= job then
        return
    end
    jobs[seat], last.seat = last, seat
    jobs[#jobs], job.seat = nil, nil
end

function Clock.size()
    return #jobs
end

return ProcessClock
