--@ The other resources the server of raven_council talks to. Change this file to use another one. Whatever is not running is left out

---@param resource string
---@param name string of the export
---@return any answer nil when it is not running, or does not know the export
local function ask(resource, name, ...)
    if GetResourceState(resource) ~= "started" then
        return nil
    end
    local args = table.pack(...)
    local ok, answer = pcall(function()
        return exports[resource][name](exports[resource], table.unpack(args, 1, args.n))
    end)
    return ok and answer or nil
end

--@ raven_hold: nobody carries somebody with community service away, and they carry nobody
Config.Carry = { resource = "raven_hold" }

---@param playerId integer the server id of the player
---@param on boolean
function Config.Carry.forbid(playerId, on)
    ask(Config.Carry.resource, "forbid", playerId, on)
end

--@ Whether the player is down. Without raven_ambulance the health the server sees decides
---@param playerId integer the server id of the player
---@return boolean
function Config.IsDown(playerId)
    local down = ask("raven_ambulance", "isDown", playerId)
    local ped = GetPlayerPed(playerId)
    return down == true or ped ~= 0 and GetEntityHealth(ped) <= 0
end

--@ True while something else holds the player at another place. They are not brought back until that is over
---@param playerId integer the server id of the player
---@return boolean
function Config.IsHeld(playerId)
    return ask("raven_police", "isJailed", playerId) == true
end
