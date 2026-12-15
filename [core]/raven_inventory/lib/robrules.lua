RobRules = {}

local SLACK <const> = 300

function RobRules.set(list)
    local out = {}
    for _, name in ipairs(list or {}) do
        out[string.lower(name)] = true
    end
    return out
end

function RobRules.hashes(list, hash)
    local out = {}
    for _, name in ipairs(list or {}) do
        out[hash(string.upper(name))] = true
    end
    return out
end

function RobRules.inZone(zones, at)
    for _, zone in ipairs(zones or {}) do
        local c = zone.coords
        local dx, dy, dz = at.x - c.x, at.y - c.y, at.z - c.z
        if dx * dx + dy * dy + dz * dz <= zone.radius * zone.radius then
            return true
        end
    end
    return false
end

function RobRules.canStart(c)
    if not c.enabled then
        return false, "rob_off"
    end
    if c.robberDown then
        return false, "rob_refused"
    end
    if c.jobs and not c.jobs[string.lower(c.job or "")] then
        return false, "rob_job"
    end
    if not c.weapons[c.weapon] then
        return false, "rob_weapon"
    end
    if c.inZone then
        return false, "rob_zone"
    end
    if c.robberInVehicle or c.targetInVehicle then
        return false, "rob_vehicle"
    end
    if c.distance > c.maxDistance then
        return false, "no_player_near"
    end
    if c.cooling then
        return false, "rob_cooldown"
    end
    if not c.targetHelpless then
        return false, "rob_not_helpless"
    end
    if c.targetBusy then
        return false, "search_busy"
    end
    return true
end

function RobRules.cooling(endedAt, now, seconds)
    seconds = tonumber(seconds) or 0
    return endedAt ~= nil and seconds > 0 and now - endedAt < seconds * 1000
end

function RobRules.finished(startedAt, now, duration)
    return now - startedAt >= duration - SLACK
end

function RobRules.call(fn, fallback, ...)
    local ok, value = pcall(fn, ...)
    if ok then
        return value
    end
    return fallback, value
end

function RobRules.sweep(list, step, failed)
    for key, value in pairs(list) do
        local ok, err = pcall(step, key, value)
        if not ok and failed then
            pcall(failed, key, value, err)
        end
    end
end

function RobRules.locked(handsUp, searcher, session, playerId)
    if handsUp then
        return true
    end
    if searcher == nil then
        return false
    end
    return not (session and session.admin and session.target == playerId)
end
