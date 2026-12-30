TravelDesk = {}

--@ What the window asks for. It sends the number of a destination and nothing else, where the player stands is seen by the server

local Desk, Trips, Rules, Wire = TravelDesk, TravelTrips, TravelRules, TravelWire
local book <const> = Trips.book

--@ The player walks on while the window is on its way
local SLACK <const> = 2.0
--@ How long a window that a script opened can be used away from the points
local PASS_MS <const> = 120000

local passes = {}

---@return boolean here
---@return table|nil point nil when they may from anywhere
local function here(playerId)
    if book.features.points then
        local at = Config.FrameworkPlace(playerId)
        local point = at and book.near(function(spot)
            return Rules.apart(spot, at)
        end, SLACK)
        if point then
            return true, point
        end
    end
    return book.features.anywhere ~= false or passes[playerId] ~= nil and passes[playerId] > GetGameTimer()
end

local does = {}

function does.look(playerId)
    local ok, point = here(playerId)
    local player = ok and Config.FrameworkPlayer(playerId)
    if not player then
        return false, "not_here"
    end
    local why, seconds = Trips.blocked(playerId)
    if not why and Trips.of(playerId) then
        why = "busy"
    end
    if why then
        return false, why, seconds
    end
    return true, point and point.index or 0, Trips.codes(playerId, player, point)
end

function does.go(playerId, index)
    local place = math.type(index) == "integer" and book.list[index]
    if not place then
        Config.FrameworkFlag(playerId, ("go: %s"):format(tostring(index):sub(1, 20)))
        return false, "gone"
    end
    local ok, point = here(playerId)
    if not ok then
        return false, "not_here"
    elseif not book.offers(point, place) then
        return false, "gone"
    end
    local done, why, value = Trips.start(playerId, place)
    if done then
        passes[playerId] = nil
        return true
    end
    return false, why, value
end

function does.stop(playerId)
    return Trips.stop(playerId, "stopped")
end

Config.FrameworkEvent("raven_travel:do", function(playerId, request, what, value)
    local name = Wire.DO[what]
    if math.type(request) ~= "integer" or not name then
        return Config.FrameworkFlag(playerId, ("do: %s"):format(tostring(what):sub(1, 20)))
    end
    local ok, first, second = does[name](playerId, value)
    if ok then
        TriggerClientEvent("raven_travel:answer", playerId, request, true, first, second)
    elseif first then
        TriggerClientEvent("raven_travel:answer", playerId, request, false, Config.FrameworkMessage(first, "error", second))
    else
        TriggerClientEvent("raven_travel:answer", playerId, request, false)
    end
end)

--@ Opens the window of somebody, wherever they are
---@return boolean sent
function Desk.open(playerId)
    if not Config.FrameworkPlayer(playerId) then
        return false
    end
    passes[playerId] = GetGameTimer() + PASS_MS
    TriggerClientEvent("raven_travel:open", playerId)
    return true
end

function Desk.leave(playerId)
    passes[playerId] = nil
end

return Desk
