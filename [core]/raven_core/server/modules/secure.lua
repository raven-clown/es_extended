local settings = (Config.AntiCheat or {}).SecureEvents or {}
local rateDefaults = settings.Rate or {}
local payloadDefaults = settings.Payload or {}
local actionDefaults = settings.Actions or {}
local deadHealth <const> = ((Config.AntiCheat or {}).Movement or {}).DeadHealth or 0

local DEFAULT_ACTIONS <const> = {
    rate = "log",
    payload = "log",
    loaded = "ignore",
    alive = "ignore",
    frozen = "ignore",
    distance = "log",
    require = "log",
}
local ACTIONS <const> = { ignore = true, log = true, kick = true, ban = true }
local RESERVED <const> = { esx = true, es_extended = true, raven_core = true, txAdmin = true }
local MAX_NET_ID <const> = 0x7FFFFFFF

local RateLimit <const> = Core.RateLimit
local MeetsRequirement <const> = Core.MeetsRequirement
local select, type, next = select, type, next

local events = {}
local frozen = {}
local acted = {}

local function caller()
    local resource = GetInvokingResource()

    if not resource or resource == "Unknown" or resource == "unknown" then
        return GetCurrentResourceName()
    end

    return resource
end

local function violate(entry, playerId, check, detail)
    local action = entry.actions[check]

    if action == "ignore" then
        return
    end

    if action == "kick" or action == "ban" then
        local done = acted[playerId]

        if not done then
            done = {}
            acted[playerId] = done
        end

        if done[entry.name] then
            return
        end

        done[entry.name] = true
    end

    Core.Flag(playerId, "secureEvent", detail and ("%s %s %s"):format(entry.name, check, detail) or ("%s %s"):format(entry.name, check), action, ("%s:%s"):format(entry.key, check))
end

local function tableFits(t, depth, budget, maxString, maxDepth)
    if depth > maxDepth then
        return nil
    end

    for k, v in next, t do
        budget = budget - 1

        if budget < 0 then
            return nil
        end

        local tk = type(k)

        if tk == "string" then
            if #k > maxString then
                return nil
            end
        elseif tk ~= "number" then
            return nil
        end

        local tv = type(v)

        if tv == "string" then
            if #v > maxString then
                return nil
            end
        elseif tv == "table" then
            budget = tableFits(v, depth + 1, budget, maxString, maxDepth)

            if not budget then
                return nil
            end
        end
    end

    return budget
end

local function argsFit(maxString, maxDepth, budget, n, v, ...)
    local tv = type(v)

    if tv == "string" then
        if #v > maxString then
            return false
        end
    elseif tv == "table" then
        budget = tableFits(v, 1, budget, maxString, maxDepth)

        if not budget then
            return false
        end
    end

    if n == 1 then
        return true
    end

    return argsFit(maxString, maxDepth, budget, n - 1, ...)
end

local function within(entry, ped, ...)
    if ped == 0 then
        return false
    end

    local here = GetEntityCoords(ped)
    local maxSq = entry.maxSq
    local targets = entry.coords

    if entry.netIdArg then
        local value = select(entry.netIdArg, ...)
        local netId = type(value) == "number" and math.tointeger(value)

        if not netId or netId < 1 or netId > MAX_NET_ID then
            return false
        end

        local entity = NetworkGetEntityFromNetworkId(netId)

        if entity == 0 or not DoesEntityExist(entity) then
            return false
        end

        local there = GetEntityCoords(entity)
        local dx, dy, dz = here.x - there.x, here.y - there.y, here.z - there.z

        return dx * dx + dy * dy + dz * dz <= maxSq
    end

    for i = 1, #targets do
        local there = targets[i]
        local dx, dy, dz = here.x - there.x, here.y - there.y, here.z - there.z

        if dx * dx + dy * dy + dz * dz <= maxSq then
            return true
        end
    end

    return false
end

local function dispatch(entry, playerId, ...)
    if type(playerId) ~= "number" or playerId <= 0 then
        return
    end

    if entry.rate and not RateLimit(playerId, entry.key, entry.burst, entry.refill) then
        return violate(entry, playerId, "rate")
    end

    if entry.payload then
        local n = select("#", ...)

        if n > entry.maxArgs then
            return violate(entry, playerId, "payload", "arguments")
        end

        if n > 0 and not argsFit(entry.maxString, entry.maxDepth, entry.maxEntries, n, ...) then
            return violate(entry, playerId, "payload", "size")
        end
    end

    local xPlayer = ESX.Players[playerId]

    if entry.loaded and not xPlayer then
        return violate(entry, playerId, "loaded")
    end

    if entry.notFrozen and frozen[playerId] then
        return violate(entry, playerId, "frozen")
    end

    local ped

    if entry.alive then
        ped = GetPlayerPed(playerId)

        if ped ~= 0 and GetEntityHealth(ped) <= deadHealth then
            return violate(entry, playerId, "alive")
        end
    end

    if entry.require then
        local ok, why = false, "loaded"

        if xPlayer then
            ok, why = MeetsRequirement(xPlayer, entry.require)
        end

        if not ok then
            return violate(entry, playerId, "require", why)
        end
    end

    if entry.maxSq and not within(entry, ped or GetPlayerPed(playerId), ...) then
        return violate(entry, playerId, "distance")
    end

    return entry.handler(playerId, ...)
end

local function point(value)
    local x, y, z = tonumber(value.x), tonumber(value.y), tonumber(value.z)

    return x and y and z and { x = x, y = y, z = z } or nil
end

local function readDistance(entry, distance)
    if distance == nil then
        return true
    end

    if type(distance) ~= "table" then
        return false
    end

    local max = tonumber(distance.max)

    if not max or max <= 0 then
        return false
    end

    if distance.netId ~= nil then
        local index = tonumber(distance.netId)

        if not index or index < 1 or index ~= math.floor(index) then
            return false
        end

        entry.netIdArg = index
    else
        local given = distance.coords

        if type(given) ~= "table" and type(given) ~= "vector3" then
            return false
        end

        local list = {}

        if given.x ~= nil then
            list[1] = point(given)
        else
            for i = 1, #given do
                list[i] = (type(given[i]) == "table" or type(given[i]) == "vector3") and point(given[i]) or nil

                if not list[i] then
                    return false
                end
            end
        end

        if #list == 0 or not list[1] then
            return false
        end

        entry.coords = list
    end

    entry.maxSq = max * max
    return true
end

local function readActions(entry, action)
    local actions = {}

    for check, fallback in pairs(DEFAULT_ACTIONS) do
        actions[check] = ACTIONS[actionDefaults[check]] and actionDefaults[check] or fallback
    end

    if type(action) == "string" then
        if not ACTIONS[action] then
            return false
        end

        for check in pairs(actions) do
            actions[check] = action
        end
    elseif type(action) == "table" then
        for check, value in pairs(action) do
            if not DEFAULT_ACTIONS[check] or not ACTIONS[value] then
                return false
            end

            actions[check] = value
        end
    elseif action ~= nil then
        return false
    end

    entry.actions = actions
    return true
end

local function callable(value)
    if type(value) == "function" then
        return true
    end

    local meta = type(value) == "table" and getmetatable(value)

    return meta and type(meta.__call) == "function" or false
end

local function build(name, opts, handler, owner)
    local entry = {
        name = name,
        owner = owner,
        key = "secureEvent:" .. name,
        handler = handler,
        loaded = opts.loaded ~= false,
        alive = opts.alive ~= false,
        notFrozen = opts.notFrozen ~= false,
    }

    if opts.rate ~= false then
        local rate = type(opts.rate) == "table" and opts.rate or {}
        entry.rate = true
        entry.burst = math.max(1, tonumber(rate.burst) or tonumber(rateDefaults.Burst) or 5)
        entry.refill = math.max(1, tonumber(rate.refill) or tonumber(rateDefaults.Refill) or 1000)
    end

    if opts.payload ~= false then
        local payload = type(opts.payload) == "table" and opts.payload or {}
        entry.payload = true
        entry.maxArgs = tonumber(payload.args) or tonumber(payloadDefaults.Args) or 8
        entry.maxString = tonumber(payload.string) or tonumber(payloadDefaults.String) or 1024
        entry.maxDepth = tonumber(payload.depth) or tonumber(payloadDefaults.Depth) or 3
        entry.maxEntries = tonumber(payload.entries) or tonumber(payloadDefaults.Entries) or 64
    end

    if opts.require ~= nil then
        if type(opts.require) ~= "table" then
            return nil, "require"
        end

        entry.require = opts.require
    end

    if not readDistance(entry, opts.distance) then
        return nil, "distance"
    end

    if not readActions(entry, opts.action) then
        return nil, "action"
    end

    return entry
end

local function remove(name)
    local entry = events[name]

    if not entry then
        return
    end

    events[name] = nil
    RemoveEventHandler(entry.handle)
    Core.ClearRateLimit(entry.key)

    for _, done in pairs(acted) do
        done[name] = nil
    end
end

---@param name string net event name, 'resource:action'
---@param opts? table rate, payload, loaded, alive, notFrozen, distance, require, action, handler
---@param handler? function receives (playerId, ...) once every check passed
---@param owner? string resource the event belongs to, removed when it stops
---@return boolean ok
---@return string? reason 'name' | 'reserved' | 'options' | 'handler' | 'taken' | 'require' | 'distance' | 'action'
function Core.SecureEvent(name, opts, handler, owner)
    if type(name) ~= "string" or name == "" or #name > 128 then
        return false, "name"
    end

    local prefix = name:match("^([^:]+):.")

    if not prefix then
        return false, "name"
    end

    if RESERVED[prefix] or name:sub(1, 6) == "__cfx_" then
        return false, "reserved"
    end

    if opts == nil then
        opts = {}
    elseif type(opts) ~= "table" then
        return false, "options"
    end

    handler = handler or opts.handler

    if not callable(handler) then
        return false, "handler"
    end

    owner = owner or caller()

    local current = events[name]

    if current and current.owner ~= owner then
        return false, "taken"
    end

    local entry, why = build(name, opts, handler, owner)

    if not entry then
        return false, why
    end

    remove(name)

    entry.handle = RegisterNetEvent(name, function(...)
        return dispatch(entry, source, ...)
    end)
    events[name] = entry

    return true
end

---@param name string
---@param owner? string
---@return boolean removed false when the event is not secured or belongs to another resource
function Core.RemoveSecureEvent(name, owner)
    local entry = events[name]

    if not entry or entry.owner ~= (owner or caller()) then
        return false
    end

    remove(name)
    return true
end

---@param playerId number
---@param on boolean
---@param owner? string each owner lifts only its own freeze, 'raven_core' when left out
function Core.SetFrozen(playerId, on, owner)
    playerId = tonumber(playerId)

    if not playerId then
        return
    end

    local holders = frozen[playerId]

    if on then
        if not holders then
            holders = {}
            frozen[playerId] = holders
        end

        holders[owner or "raven_core"] = true
    elseif holders then
        holders[owner or "raven_core"] = nil

        if next(holders) == nil then
            frozen[playerId] = nil
        end
    end
end

if Config.Functions.Server.SecureEvent ~= false then
    function ESX.SecureEvent(name, opts, handler)
        return Core.SecureEvent(name, opts, handler, caller())
    end
end

exports("secureEvent", function(name, opts, handler)
    return Core.SecureEvent(name, opts, handler, caller())
end)

exports("removeSecureEvent", function(name)
    return Core.RemoveSecureEvent(name, caller())
end)

exports("setFrozen", function(playerId, on)
    Core.SetFrozen(playerId, on, caller())
end)

AddEventHandler("playerDropped", function()
    frozen[source] = nil
    acted[source] = nil
end)

AddEventHandler("onResourceStop", function(resource)
    for name, entry in pairs(events) do
        if entry.owner == resource then
            remove(name)
        end
    end
end)
