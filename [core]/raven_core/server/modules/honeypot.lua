local settings = Config.AntiCheat or {}
local honeypot = settings.Honeypot or {}
local armed = {}

local function resourceOf(eventName)
    return eventName:match("^([^:]+):")
end

local function trip(eventName, playerId, ...)
    playerId = tonumber(playerId)

    if not playerId or playerId <= 0 or not armed[eventName] then
        return
    end

    local resource = resourceOf(eventName)

    if resource and GetResourceState(resource) == "started" then
        return
    end

    Core.Flag(playerId, "honeypot", ("%s with %d arguments"):format(eventName, select("#", ...)))
end

---@param eventName string a net event no real resource uses
---@return boolean armed false when the name is taken by an installed resource or already listed
function Core.AddHoneypot(eventName)
    if type(eventName) ~= "string" or eventName == "" or #eventName > 128 or armed[eventName] ~= nil then
        return false
    end

    local resource = resourceOf(eventName)

    if resource == "esx" or resource == "es_extended" or resource == "raven_core" then
        return false
    end

    if resource and GetResourceState(resource) ~= "missing" then
        armed[eventName] = false
        print(("[^3raven_core^7] honeypot ^5%s^7 skipped, resource ^5%s^7 is installed"):format(eventName, resource))
        return false
    end

    armed[eventName] = true

    RegisterNetEvent(eventName, function(...)
        trip(eventName, source, ...)
    end)

    return true
end

exports("addHoneypot", function(eventName)
    if settings.Enabled == false or honeypot.Enabled == false then
        return false
    end

    return Core.AddHoneypot(eventName)
end)

if settings.Enabled == false or honeypot.Enabled == false then
    return
end

for _, eventName in ipairs(honeypot.Events or {}) do
    Core.AddHoneypot(eventName)
end
