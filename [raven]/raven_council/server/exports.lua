--@ What other scripts on the server can use, see README. The ones that change something wait for hooks and maybe the database, so call them in
--@ a thread

local Services, Orders = CouncilServices, CouncilOrders

local function tableOf(value)
    return type(value) == "table" and value or {}
end

--@ The rules only count for somebody. by that is no player is a mistake of the script, not a script that may do everything
---@return boolean ok, integer|nil by
local function doer(options)
    if options.by == nil then
        return true, nil
    end
    local by = math.tointeger(tonumber(options.by))
    return Config.FrameworkPlayer(by) ~= nil, by
end

---@param target integer|string a player id or an identifier
local function serviceOf(target)
    if type(target) == "string" and Services.of(target) then
        return Services.of(target)
    end
    local player = Config.FrameworkPlayer(math.tointeger(tonumber(target)))
    return player and Services.of(player.identifier) or nil
end

---@param target integer|string a player id, or the identifier of a character who may be away
---@param count integer
---@param reason string
---@param options table|nil { by = the player who orders it, held to the same rules as in the menu, place = name of a place }
---@return boolean done, string|nil why a key of config.locale.lua, or the text of a hook
exports("giveService", function(target, count, reason, options)
    options = tableOf(options)
    local ok, by = doer(options)
    if not ok then
        return false, "no_player"
    end
    local done, why = Orders.give(by, target, count, reason, options.place)
    return done, why
end)

--@ Adds tasks, or takes some off with a count below 0
---@param options table|nil { by }
---@return boolean done, string|nil why
exports("changeService", function(target, count, options)
    local ok, by = doer(tableOf(options))
    if not ok then
        return false, "no_player"
    elseif not Services.ready() then
        return false, "not_ready"
    end
    local service = serviceOf(target)
    if not service then
        return false, "no_service"
    end
    local done, why = Orders.change(by, service.id, count)
    return done, why
end)

---@param options table|nil { by }
---@return boolean done, string|nil why
exports("endService", function(target, options)
    local ok, by = doer(tableOf(options))
    if not ok then
        return false, "no_player"
    elseif not Services.ready() then
        return false, "not_ready"
    end
    local service = serviceOf(target)
    if not service then
        return false, "no_service"
    end
    return Orders.cancel(by, service.id)
end)

--@ Does not wait
---@return table|nil service see config.events.lua, nil without one
exports("getService", function(target)
    local service = serviceOf(target)
    return service and Services.public(service) or nil
end)

--@ Everybody who has one, also whoever is away. Does not wait
---@return table[]
exports("getServices", function()
    local out = {}
    for _, service in pairs(Services.all()) do
        out[#out + 1] = Services.public(service)
    end
    table.sort(out, function(a, b)
        return a.id < b.id
    end)
    return out
end)

--@ Waits for the database
---@param filter table|nil { target = a player id or an identifier, before = id of a line, limit = up to 100 }
---@return table[]|nil { { id, service, at, kind = a name of Wire.KINDS, about, aboutName, by, byName, count, reason }, ... } the newest first,
---nil when the database does not answer
exports("getHistory", function(filter)
    filter = tableOf(filter)
    local about = filter.target
    if about ~= nil and type(about) ~= "string" then
        local player = Config.FrameworkPlayer(math.tointeger(tonumber(about)))
        if not player then
            return {}
        end
        about = player.identifier
    end
    local days = Council.book.settings.history.days
    local ok, rows = pcall(Config.DatabaseHistory, {
        from = days and os.time() - days * 86400 or 0, about = about, before = math.tointeger(tonumber(filter.before)),
        limit = math.max(1, math.min(100, math.tointeger(tonumber(filter.limit)) or 50)),
    })
    if not ok then
        return nil
    end
    for _, row in ipairs(rows) do
        row.kind = CouncilWire.KINDS[row.kind]
        row.by, row.byName = row.by ~= "" and row.by or nil, row.byName ~= "" and row.byName or nil
    end
    return rows
end)

--@ Whether a player may do something right now: "menu", "see", "give", "change", "cancel" or "log"
---@return boolean
exports("can", function(playerId, right)
    return Council.may(math.tointeger(tonumber(playerId)), right) == true
end)
