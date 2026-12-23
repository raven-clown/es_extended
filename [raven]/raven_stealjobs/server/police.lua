StealPolice = {}

--@ How many officers there are, and telling them about a theft

local Police = StealPolice
local counts = {}
--@ A number another script set for every job, nil counts the players
local fixed = nil

local function idsOf(jobs)
    return Config.FrameworkPolice(jobs, Config.Police and Config.Police.duty ~= false)
end

function Police.set(count)
    fixed = count
end

---@return integer
function Police.count(jobs)
    if fixed then
        return fixed
    end
    local key, now = table.concat(jobs, ","), GetGameTimer()
    local known = counts[key]
    if not known or now - known.at >= math.max(500, tonumber(Config.Police and Config.Police.refresh) or 5000) then
        known = { at = now, count = #idsOf(jobs) }
        counts[key] = known
    end
    return math.floor(tonumber(RavenHooks.ask("PoliceCount", known.count, jobs, known.count)) or known.count)
end

--@ moment is "start", "success", "failed" or "stop"
function Police.alert(playerId, job, coords, moment, theft)
    local alert = job.alert
    if not alert or not alert.on[moment] or math.random() * 100 >= alert.chance then
        return
    end
    CreateThread(function()
        if alert.delay > 0 then
            Wait(alert.delay)
        end
        --@ Somewhere in the circle, so the officers have to look for it
        local far, way = alert.blur * math.sqrt(math.random()), math.random() * 2 * math.pi
        local at = vector3(coords.x + far * math.cos(way), coords.y + far * math.sin(way), coords.z)
        if RavenHooks.ask("Alert", false, playerId, theft, at, moment) == true then
            return
        end
        for _, id in ipairs(idsOf(alert.jobs)) do
            if id ~= playerId then
                TriggerClientEvent("raven_stealjobs:alert", id, job.index, at)
            end
        end
    end)
end
