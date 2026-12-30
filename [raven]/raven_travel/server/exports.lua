--@ For other scripts. Exports that change something answer true, or false and a key of config.locale.lua that says why not

local Trips, Rules, Desk = TravelTrips, TravelRules, TravelDesk
local book <const> = Trips.book

--@ Opens the window of a player away from the points, for example from an npc of yours. It can be used for two minutes
---@param playerId integer
---@return boolean sent
exports("open", function(playerId)
    playerId = tonumber(playerId)
    return playerId ~= nil and Desk.open(playerId)
end)

--@ Sends somebody to a destination from wherever they are. The rules, the countdown and the price count as if they had picked it
---@param playerId integer
---@param name string its name in config.destinations.lua
---@param options table|nil { free = true } costs nothing and does not begin the time between two journeys
---@return boolean done, string|nil why, any value for the %s of the text
exports("travel", function(playerId, name, options)
    playerId = tonumber(playerId)
    local place = book.byName[name]
    if not playerId or not place then
        return false, "gone"
    end
    return Trips.start(playerId, place, type(options) == "table" and options.free == true)
end)

--@ Ends the countdown of somebody
---@param playerId integer
---@return boolean stopped
exports("stop", function(playerId)
    return Trips.stop(tonumber(playerId), "stopped")
end)

---@param playerId integer
---@return string|nil name of the destination they are on the way to
exports("getJourney", function(playerId)
    return Trips.of(tonumber(playerId))
end)

--@ true keeps somebody from travelling, for example in a game of yours. It ends when every script that did it gave it back or stopped
---@param playerId integer
---@param value boolean
exports("block", function(playerId, value)
    playerId = tonumber(playerId)
    if playerId then
        Trips.hold(playerId, GetInvokingResource() or GetCurrentResourceName(), value == true)
    end
end)

--@ Why somebody can not travel now, whatever the destination
---@param playerId integer
---@return string|nil why nil when they can
exports("getBlock", function(playerId)
    playerId = tonumber(playerId)
    return playerId and (Trips.blocked(playerId)) or nil
end)

--@ Every destination, with what somebody would read about it
---@param playerId integer|nil nil for the list alone
---@return table[] { { name, label, zone, price, wait, open = true while its hours are, why, seconds }, ... }
exports("getDestinations", function(playerId)
    playerId = tonumber(playerId)
    local player = playerId and Config.FrameworkPlayer(playerId)
    local codes, out = player and Trips.codes(playerId, player) or nil, {}
    for i, place in ipairs(book.list) do
        local why, seconds, hidden
        if codes then
            why, seconds, hidden = Rules.unpack(codes[i])
        end
        if not hidden then
            out[#out + 1] = {
                name = place.name, label = place.label, zone = place.zone, price = place.price, wait = place.wait, open = RavenThings.open(place.open, os.time()), why = why,
                seconds = why and seconds > 0 and seconds or nil,
            }
        end
    end
    return out
end)
