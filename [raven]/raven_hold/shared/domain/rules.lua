HoldRules = {}

--@ Who may carry whom, and when it is over. A side is { dead, vehicle, cuffed, bucket }, everything in it read by the server

local Rules, Check, Poses = HoldRules, HoldCheck, HoldPoses

--@ This many looks in a row too far apart before it is over, one alone can be lag
local STRIKES <const> = 3

---@param jobs table<string, number> What HoldCheck.jobs returned
---@param person table { job, grade, onDuty }
---@param onDuty boolean Only people on duty count
---@return boolean
function Rules.inJobs(jobs, person, onDuty)
    local least = person.job and jobs[person.job]
    if not least or (tonumber(person.grade) or 0) < least then
        return false
    end
    return not onDuty or person.onDuty ~= false
end

--@ Whether carrying can begin. Both sides are free by then
---@param room number Metres on top of the distance of the pose
---@return string|nil why A key of config.locale.lua when it can not
function Rules.start(pose, me, other, gap, room)
    if me.dead then
        return "you_dead"
    elseif me.cuffed then
        return "cuffed"
    elseif me.vehicle then
        return "in_vehicle"
    elseif me.bucket ~= other.bucket or not (gap <= pose.distance + room) then
        return "too_far"
    elseif other.vehicle then
        return "target_vehicle"
    elseif not Poses.fits(pose, other.dead) then
        return other.dead and "is_dead" or "not_dead"
    end
end

--@ Whether a player who is carried already can be taken from their carrier
---@param options table|false features.takeover
---@param hold table The carrying that would end
---@param carrier table The side of who carries them now
---@param guarded boolean The carrier is in one of Config.Jobs
---@param now number
---@return string|nil why
function Rules.takeover(options, hold, carrier, guarded, now)
    if not options or not hold.dead or carrier.vehicle or guarded and not options.jobs then
        return "taken"
    end
    if now - hold.since < options.pause * 1000 then
        return "takeover_wait"
    end
end

--@ Whether it is over. hold.strikes counts the looks that were too far apart
---@param together boolean The game has the one attached to the other
---@param gap number|nil Metres between them, nil while they are still getting together
---@return string|nil reason
function Rules.over(hold, me, other, together, gap, most, zone)
    if me.dead then
        return "carrier_dead"
    elseif other.dead ~= hold.dead and not Poses.fits(hold.pose, other.dead) then
        return other.dead and "died" or "woke_up"
    elseif me.bucket ~= other.bucket then
        return "apart"
    elseif me.cuffed then
        return "cuffed"
    elseif me.vehicle and not (hold.pose.vehicle and other.dead) then
        return "vehicle"
    elseif zone then
        return "zone"
    end
    if together or not gap or gap <= most then
        hold.strikes = 0
        return nil
    end
    hold.strikes = hold.strikes + 1
    return hold.strikes >= STRIKES and "apart" or nil
end

---@param raw any Config.Zones
---@param say fun(text: string, ...)
---@return table[]
function Rules.zones(raw, say)
    local out = {}
    if raw ~= nil and type(raw) ~= "table" then
        say("has to be a list, there are no places until it is")
        return out
    end
    for n, zone in ipairs(raw or {}) do
        local at = type(zone) == "table" and Check.xyz(zone.coords)
        if not at or not Check.number(zone.radius, 0.1, 10000) then
            say("number %d needs coords and a radius, it is left out", n)
        else
            out[#out + 1] = {
                x = at.x, y = at.y, z = at.z, reach = zone.radius * zone.radius,
                jobs = Check.jobs(zone.jobs, function(text, ...)
                    say(("number %d: jobs "):format(n) .. text, ...)
                end),
            }
        end
    end
    return out
end

---@param zones table[] What Rules.zones returned
---@param at table { x, y, z }
---@param person table|nil { job, grade, onDuty }
---@return boolean
function Rules.inZone(zones, at, person, onDuty)
    for i = 1, #zones do
        local zone = zones[i]
        local x, y, z = at.x - zone.x, at.y - zone.y, at.z - zone.z
        if x * x + y * y + z * z <= zone.reach and not (person and Rules.inJobs(zone.jobs, person, onDuty)) then
            return true
        end
    end
    return false
end

return Rules
