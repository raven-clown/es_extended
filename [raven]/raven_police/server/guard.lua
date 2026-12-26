PoliceGuard = {}

--@ Players in a match or an event: no officer touches them, and they touch nobody as an officer. Their handcuffs rest until it is over

local Guard, Bans, Cuffs = PoliceGuard, PoliceBans, PoliceCuffs

--@ Only what an officer does ends, carrying a friend is not our business
local function letGo(playerId, cuffed)
    CreateThread(function()
        PoliceActions.endSearch(playerId)
        if cuffed and Config.Escorting.led(playerId) then
            Config.Escorting.stop(playerId)
        end
        local target = Config.Escorting.with(playerId)
        if target and Cuffs.is(target) then
            Config.Escorting.stop(playerId)
        end
    end)
end

---@param by string name of the resource that says it
---@param on boolean
---@return boolean done false when there is no such player
function Guard.set(by, playerId, on)
    if on and not PolicePeople.ped(playerId) then
        return false
    end
    if Bans.set(by, playerId, on) then
        if on then
            letGo(playerId, Cuffs.rest(playerId))
        else
            Cuffs.wake(playerId)
        end
    end
    return true
end

function Guard.stopped(by)
    for _, playerId in ipairs(Bans.stopped(by)) do
        Cuffs.wake(playerId)
    end
end

if PoliceOfficers.book.features.match then
    for route, on in pairs({ matchEntered = true, matchLeft = false }) do
        AddEventHandler(Config.EventRoute[route], function(playerId)
            Guard.set(Config.Matches.resource, tonumber(playerId), on)
        end)
    end

    --@ A match goes on while this resource starts again
    CreateThread(function()
        for _, playerId in ipairs(GetPlayers()) do
            playerId = tonumber(playerId)
            if Config.Matches.inside(playerId) then
                Guard.set(Config.Matches.resource, playerId, true)
            end
        end
    end)
end

return Guard
