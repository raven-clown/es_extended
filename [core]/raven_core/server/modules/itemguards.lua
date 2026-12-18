local function ask(resource, export, playerId)
    local proxy = exports[resource]
    return proxy[export](proxy, playerId)
end

---True when a started guard resource in Config.ItemGuards says the player may not use, give or drop right now.
---A guard that is stopped, missing or throws an error never blocks.
---@param playerId number
---@return boolean
function Core.ItemGuarded(playerId)
    local guards = Config.ItemGuards
    if type(guards) ~= "table" then
        return false
    end

    for i = 1, #guards do
        local guard = guards[i]

        if type(guard) == "table" and type(guard.resource) == "string" and type(guard.export) == "string" and GetResourceState(guard.resource) == "started" then
            local ok, locked = pcall(ask, guard.resource, guard.export, playerId)

            if ok and locked == true then
                return true
            end
        end
    end

    return false
end

exports("isItemGuarded", function(playerId)
    playerId = tonumber(playerId)
    return playerId ~= nil and Core.ItemGuarded(playerId) == true
end)
