--@ What other scripts on the server can use, see README

local Down, Medics, Modes, Calls = MedicDown, MedicMedics, MedicModes, MedicCalls

local settings <const>, features <const> = Medics.book.settings, Medics.book.features
--@ How a script may bring somebody back, everything else is a script
local HOWS <const> = { admin = true, item = true, script = true }

local function id(playerId)
    return math.tointeger(tonumber(playerId))
end

local function percent(value, usual)
    value = tonumber(value)
    return value and value == value and math.max(1, math.min(100, value)) or usual
end

exports("isDown", function(playerId)
    return Down.of(id(playerId)) ~= nil
end)

---@return table|nil { id, playerId, identifier, name, since, till, left, kind, coords, cause, killer, called, mode }
exports("getDown", function(playerId)
    playerId = id(playerId)
    local down = Down.of(playerId)
    return down and Down.public(playerId, down) or nil
end)

---@param options table|nil { by, how = "admin" | "item" | "script", health, armour, at, place }
---@return boolean ok, string|nil why
exports("revive", function(playerId, options)
    options = type(options) == "table" and options or {}
    local at = nil
    if options.at ~= nil then
        at = MedicMode.place(options.at)
        if not at then
            return false, "at is no place"
        end
    end
    local how = HOWS[options.how] and options.how or "script"
    local entry = Modes.of(id(playerId))
    if how == "item" and entry and not entry.mode.treat then
        return false, "in_event"
    end
    return Down.raise(id(playerId), how, {
        by = id(options.by), place = at, armour = options.armour ~= nil and percent(options.armour) or nil, price = type(options.place) == "string" and options.place:sub(1, 60) or nil, counts = false,
        health = percent(options.health, how == "item" and settings.treatments.revive.health or 100),
    })
end)

--@ Health and armour for somebody who is not down
---@param options table|nil { health = percent on top, armour = percent }
---@return boolean ok, string|nil why
exports("heal", function(playerId, options)
    playerId, options = id(playerId), type(options) == "table" and options or {}
    if not playerId or not Config.FrameworkPlayer(playerId) then
        return false, "nobody"
    elseif Down.of(playerId) then
        return false, "is_down"
    end
    TriggerClientEvent("raven_ambulance:heal", playerId, percent(options.health, 100), options.armour ~= nil and percent(options.armour) or nil)
    return true
end)

exports("countMedics", function()
    return Medics.count()
end)

exports("isMedic", function(playerId)
    return Medics.is(id(playerId))
end)

--@ Calls for a player who is down, as if they had pressed the button
---@param who string "medic" or "gang"
---@return boolean ok, string|nil why
exports("call", function(playerId, who)
    if who == "gang" then
        return Calls.gang(id(playerId))
    end
    return Calls.medic(id(playerId))
end)

---@param mode table see README
---@return boolean ok, string|nil why
exports("setMode", function(playerId, mode)
    local owner = GetInvokingResource() or GetCurrentResourceName()
    playerId = id(playerId)
    if not features.events then
        return false, "the feature events is off"
    elseif not playerId or not Config.FrameworkPlayer(playerId) then
        return false, "nobody"
    end
    local ok, why = Modes.set(playerId, mode, owner)
    if ok then
        Down.modeChanged(playerId)
    end
    return ok, why
end)

---@return boolean cleared
exports("clearMode", function(playerId)
    local owner = GetInvokingResource()
    playerId = id(playerId)
    local cleared = playerId ~= nil and Modes.clear(playerId, owner)
    if cleared then
        Down.modeChanged(playerId)
    end
    return cleared
end)

AddEventHandler("onResourceStop", function(name)
    for _, playerId in ipairs(Modes.ofOwner(name)) do
        Modes.clear(playerId, name)
        Down.modeChanged(playerId)
    end
end)
