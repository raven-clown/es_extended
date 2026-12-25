AgencyIdle = {}

--@ Time in one place does not count. One loop looks at whoever is on duty, nobody else is touched

local Idle, People, Shifts = AgencyIdle, AgencyPeople, AgencyShifts

local EVERY <const> = 10000
local rule <const> = People.book.settings.idle

--@ { [identifier] = { shift, at, since } } where they were when they moved the last time
local still = {}

local function look(identifier, shift, now)
    local ped = GetPlayerPed(shift.playerId)
    if not ped or ped == 0 then
        return
    end
    local at, entry = GetEntityCoords(ped), still[identifier]
    if not entry or entry.shift ~= shift.shift or #(at - entry.at) > rule.meters then
        still[identifier] = { shift = shift.shift, at = at, since = now }
        Shifts.resume(identifier)
        return
    end
    local rested = now - entry.since
    if rested >= rule.after then
        Shifts.pause(identifier, entry.since + rule.after)
    end
    if rule.out and rested >= rule.out then
        local player = Config.FrameworkPlayer(shift.playerId)
        if player and player.identifier == identifier and People.act(shift.playerId, { why = "idle" }, function()
            return player.setDuty(false)
        end) then
            Config.FrameworkNotify(shift.playerId, "idle_out", "info")
        end
    end
end

function Idle.start()
    while true do
        Wait(EVERY)
        local now, list = os.time(), {}
        for identifier, shift in pairs(Shifts.all()) do
            list[identifier] = shift
        end
        for identifier, shift in pairs(list) do
            look(identifier, shift, now)
        end
        for identifier in pairs(still) do
            if not list[identifier] then
                still[identifier] = nil
            end
        end
    end
end

return Idle
