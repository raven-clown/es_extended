CouncilDesk = {}

--@ What the menu asks for. Every answer is a value, or nil and why

local Desk, Wire, Services, Orders = CouncilDesk, CouncilWire, CouncilServices, CouncilOrders

local settings <const>, features <const> = Council.book.settings, Council.book.features

local index = {}
for i, name in ipairs(settings.order) do
    index[name] = i
end

local asks = {}

local function may(playerId, right)
    local ok, why = Council.may(playerId, right)
    return ok or nil, why
end

function asks.active(playerId)
    local ok, why = may(playerId, "see")
    if not ok then
        return nil, why
    end
    return CouncilWork.count()
end

function asks.list(playerId)
    local ok, why = may(playerId, "see")
    if not ok then
        return nil, why
    elseif not Services.ready() then
        return nil, "not_ready"
    end
    local list = {}
    for _, service in pairs(Services.all()) do
        list[#list + 1] = service
    end
    table.sort(list, function(a, b)
        if (a.playerId ~= nil) ~= (b.playerId ~= nil) then
            return a.playerId ~= nil
        end
        return a.id > b.id
    end)
    local out = {}
    for i = 1, math.min(#list, settings.menu.most) do
        local service = list[i]
        out[i] = Wire.service.pack({
            id = service.id, name = service.name, player = service.playerId, left = Services.left(service), total = service.total, reason = service.reason,
            by = service.byName, place = index[service.place],
        })
    end
    return out
end

function asks.near(playerId, options)
    local ok, why = may(playerId, "give")
    if not ok then
        return nil, why
    elseif not features.service or not features.service.near then
        return nil, "not_now"
    end
    local out, seen = {}, {}
    for i = 1, Wire.AROUND do
        local id = math.tointeger(options[i])
        if id and not seen[id] and id ~= playerId then
            seen[id] = true
            local player = Config.FrameworkPlayer(id)
            if player and Orders.close(playerId, id) and not Services.of(player.identifier) then
                out[#out + 1] = { id, player.name() }
            end
        end
    end
    return out
end

function asks.who(playerId, options)
    return Orders.who(playerId, options[1])
end

function asks.give(playerId, options)
    local place = options[4]
    if place ~= nil and place ~= 0 then
        place = settings.order[math.tointeger(place) or 0]
        if not place then
            return nil, "bad_place"
        end
    else
        place = nil
    end
    local id = math.tointeger(options[1])
    local ok, why, value, other = Orders.give(playerId, id, options[2], options[3], place)
    return ok or nil, why, value, other
end

function asks.change(playerId, options)
    local ok, why, value, other = Orders.change(playerId, options[1], options[2])
    return ok or nil, why, value, other
end

function asks.cancel(playerId, options)
    local ok, why = Orders.cancel(playerId, options[1])
    return ok or nil, why
end

--@ Seconds the clock of the server is ahead of UTC at a moment
local function ahead(at)
    local utc = os.date("!*t", at)
    utc.isdst = os.date("*t", at).isdst
    return at - os.time(utc)
end

function asks.history(playerId, options)
    local ok, why = may(playerId, "log")
    if not ok then
        return nil, why
    elseif not features.history then
        return nil, "not_now"
    elseif not Services.ready() then
        return nil, "not_ready"
    end
    local days, page, before = settings.history.days, settings.history.page, math.tointeger(options[1]) or 0
    local got, rows = pcall(Config.DatabaseHistory, { from = days and os.time() - days * 86400 or 0, before = before > 0 and before or nil, limit = page + 1 })
    if not got then
        return nil, "not_now"
    end
    ok, why = may(playerId, "log")
    if not ok then
        return nil, why
    end
    local out = {}
    for i = 1, math.min(#rows, page) do
        local row = rows[i]
        out[i] = Wire.log.pack({ id = row.id, at = row.at + ahead(row.at), kind = row.kind, about = row.aboutName, by = row.byName, count = row.count, reason = row.reason })
    end
    return { out, #rows > page }
end

---@param code integer its place in Wire.ASKS
---@return any answer nil when there is none, string|nil why, any ...
function Desk.ask(playerId, code, options)
    local name = Wire.ASKS[math.tointeger(code) or 0]
    if not name then
        return nil, "not_now"
    end
    local answer, why, value, other = asks[name](playerId, type(options) == "table" and options or {})
    if answer == nil and why == "no_right" and not Council.was(playerId) then
        --@ The menu does not open for anybody else
        Config.FrameworkFlag(playerId, ("asked for %s of community service without a job that may"):format(name))
    end
    return answer, why, value, other
end

return Desk
