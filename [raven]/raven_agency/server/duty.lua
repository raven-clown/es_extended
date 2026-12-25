AgencyDuty = {}

--@ Coming on duty and leaving it. Only asks the framework to change it, the shift begins once the framework says that it did

local Duty, People, Shifts, History, Wire = AgencyDuty, AgencyPeople, AgencyShifts, AgencyHistory, AgencyWire

local settings <const>, feature <const> = People.book.settings, People.book.features.duty
--@ Meters further than the radius the server still accepts, for lag
local SLACK <const> = 2.0

--@ { [identifier] = ms } when they may change it again
local waits = {}

local function near(playerId, points)
    local ped = GetPlayerPed(playerId)
    if not ped or ped == 0 then
        return false
    end
    local at = GetEntityCoords(ped)
    for _, point in ipairs(points) do
        if #(at - vector3(point.x, point.y, point.z)) <= point.radius + SLACK then
            return true
        end
    end
    return false
end

---@param on boolean
---@param script boolean|nil a script does it: no place, no pause
---@return boolean ok, string|nil why, any value
function Duty.set(playerId, on, script)
    local person = People.of(playerId)
    local agency, job = People.agency(person and person.agency)
    if not agency then
        return false, "no_agency"
    elseif not job.duty then
        return false, "always_on"
    elseif person.duty == on then
        return false, on and "is_on" or "is_off"
    end
    if not script then
        if not feature then
            return false, "not_now"
        end
        local left = (waits[person.identifier] or 0) - GetGameTimer()
        if left > 0 then
            return false, "duty_wait", math.ceil(left / 1000)
        end
        local free = (feature.button or not feature.points) and (on and agency.anywhere or not on and agency.leaveAnywhere)
        if not free and not (feature.points and near(playerId, agency.points)) then
            return false, "duty_place"
        end
    end
    local player = Config.FrameworkPlayer(playerId)
    if not player or not player.setDuty(on) then
        return false, "not_now"
    end
    waits[person.identifier] = GetGameTimer() + settings.duty.cooldown * 1000
    Config.FrameworkNotify(playerId, on and "duty_on" or "duty_off", "success", People.label(agency.name))
    return true
end

--@ The clients learn once which agencies have duty at all, the others get no points
function Duty.publish()
    local out = {}
    for _, name in ipairs(settings.order) do
        local _, job = People.agency(name)
        out[name] = job and job.duty or nil
    end
    GlobalState.raven_agency = out
end

--@ Whoever may change it again is forgotten
function Duty.clean()
    local now = GetGameTimer()
    for identifier, till in pairs(waits) do
        if till <= now then
            waits[identifier] = nil
        end
    end
end

local function tell(event, hook, shift, more)
    local who = { playerId = shift.playerId, name = shift.name, grade = shift.grade, shift = shift.shift, since = shift.since }
    for key, value in pairs(more or {}) do
        who[key] = value
    end
    TriggerEvent("raven_agency:" .. event, shift.agency, shift.identifier, who)
    RavenHooks.run(hook, shift.agency, shift.identifier, who)
end

local function log(shift, kind, text, line)
    line.about, line.aboutName = shift.identifier, shift.name
    History.add(kind, shift.agency, line)
    Config.FrameworkLog("Duty", text, shift.identifier, nil, { agency = shift.agency, member = shift.identifier, seconds = line.a })
end

Shifts.on("started", function(shift)
    log(shift, "on", ("%s is on duty in %s"):format(shift.name, People.label(shift.agency)), { a = shift.grade })
    tell("shiftStarted", "ShiftStarted", shift)
end)

Shifts.on("ended", function(shift, why, _, now)
    log(shift, "off", ("%s is off duty in %s"):format(shift.name, People.label(shift.agency)), { a = shift.counted, b = Wire.WHY[why] })
    tell("shiftEnded", "ShiftEnded", shift, { till = now, seconds = shift.counted, why = why })
end)

return Duty
