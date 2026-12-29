local ESX = exports.raven_core:getSharedObject()

---@return boolean true once the player has a character
function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded() == true
end

--@ Food and water from 0 to 100. The framework sends them with Config.EventRoute.needs, so nothing is asked for again and again
---@param values table|nil what the event brought, nil at the start: then they are asked for once
---@return number|nil food nil when this server has no such need, its ring is gone then
---@return number|nil water
function Config.FrameworkNeeds(values)
    local names = Config.NeedNames
    if type(values) == "table" then
        return tonumber(values[names.food]), tonumber(values[names.water])
    end
    local function ask(name)
        local ok, value = pcall(function()
            return exports.raven_core:getStatus(name)
        end)
        return ok and tonumber(value) or nil
    end
    return ask(names.food), ask(names.water)
end
