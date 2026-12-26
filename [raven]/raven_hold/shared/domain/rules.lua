HoldRules = {}

--@ Who may carry whom, and when it is over. A side is { dead, vehicle, cuffed, bucket }, everything in it read by the server

local Rules, Check, Poses = HoldRules, HoldCheck, HoldPoses

--@ ms too far apart until it is over. One look counts at most so much, it alone can be lag
local AWAY <const> = 3000
local ONE <const> = 1500
--@ The game of both needs a moment to put them together, in ms. The carrier can run off meanwhile, in metres a second
local SETTLE <const> = 4000
local RUN <const> = 10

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
    elseif pose.cuffed and not other.cuffed then
        return "not_cuffed"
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

--@ Whether it is over. hold.away is the time they were too far apart, it goes down from the second look on that is close enough.
--@ hold.settles is when both were teleported, their games have to put them together again
---@param together boolean The game has the one attached to the other
---@param gap number Metres between them
---@param now number
---@return string|nil reason
---@return boolean|nil far This look found them too far apart
function Rules.over(hold, me, other, together, gap, most, now, zone)
    local age, passed = now - (hold.settles or hold.since), math.min(now - hold.looked, ONE)
    hold.looked = now
    if me.dead then
        return "carrier_dead"
    elseif hold.dead and not other.dead then
        --@ In every pose, nobody has asked them
        return "woke_up"
    elseif other.dead and not Poses.fits(hold.pose, true) then
        return "died"
    elseif me.cuffed then
        return "cuffed"
    elseif hold.pose.cuffed and not other.cuffed then
        return "uncuffed"
    elseif me.vehicle and not (hold.pose.vehicle and other.dead) then
        return "vehicle"
    elseif zone then
        return "zone"
    elseif me.bucket ~= other.bucket then
        return "apart"
    end
    if age <= SETTLE then
        most = most + RUN * age / 1000
    end
    if together or gap <= most then
        hold.calm = hold.calm + 1
        if hold.calm > 1 then
            hold.away = math.max(hold.away - passed, 0)
        end
        return nil, false
    end
    hold.calm, hold.away = 0, hold.away + passed
    return hold.away >= AWAY and "apart" or nil, true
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
