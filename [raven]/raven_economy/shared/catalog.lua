EconomyCatalog = {}

local MAX_COUNT <const> = 1000000000
local RESETS <const> = { daily = true, weekly = true, never = true }

local function toCount(v)
    v = tonumber(v)
    if not v or v ~= v or v < 1 or v > MAX_COUNT or v ~= math.floor(v) then
        return nil
    end
    return math.tointeger(v)
end

local function validName(v)
    return type(v) == "string" and v ~= "" and #v <= 64
end

function EconomyCatalog.toCount(v)
    return toCount(v)
end

function EconomyCatalog.parseAt(at)
    if at == nil then
        return nil
    end
    local h, m = tostring(at):match("^(%d%d?):(%d%d)$")
    h, m = tonumber(h), tonumber(m)
    if not h or h > 23 or m > 59 then
        return nil
    end
    return h * 60 + m
end

local function entry(raw)
    if type(raw) ~= "table" then
        return nil
    end
    if raw.tickets ~= nil then
        local tickets = raw.item == nil and raw.account == nil and raw.count == nil and toCount(raw.tickets)
        return tickets and { t = "tickets", name = "tickets", count = tickets } or nil
    end
    local count = toCount(raw.count or 1)
    if not count then
        return nil
    end
    if validName(raw.item) and raw.account == nil then
        return { t = "item", name = raw.item, count = count }
    end
    if validName(raw.account) and raw.item == nil then
        return { t = "account", name = raw.account, count = count }
    end
    return nil
end

local function entries(list)
    if type(list) ~= "table" or #list == 0 then
        return nil
    end
    local out, tickets = {}, nil
    for i = 1, #list do
        local e = entry(list[i])
        if not e then
            return nil
        end
        if e.t == "tickets" and tickets then
            tickets.count = tickets.count + e.count
        else
            tickets = e.t == "tickets" and e or tickets
            out[#out + 1] = e
        end
    end
    return out, tickets and tickets.count
end

local function xyzw(c)
    local t = type(c)
    if t ~= "table" and t ~= "userdata" and t:sub(1, 6) ~= "vector" then
        return nil
    end
    local ok, x, y, z, w = pcall(function()
        return c.x, c.y, c.z, c.w
    end)
    if not ok or type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" then
        return nil
    end
    return x, y, z, type(w) == "number" and w or nil
end

local function point(raw)
    if type(raw) ~= "table" then
        return nil
    end
    local c = raw.coords
    local w
    if type(c) ~= "vector3" then
        local x, y, z
        x, y, z, w = xyzw(c)
        if not x then
            return nil
        end
        c = type(vector3) == "function" and vector3(x, y, z) or { x = x, y = y, z = z }
    end
    local out = {}
    for k, v in pairs(raw) do
        out[k] = v
    end
    out.coords = c
    if out.heading == nil and w then
        out.heading = w
    end
    return out
end

local function only(list, t)
    for i = 1, #list do
        if list[i].t ~= t then
            return false
        end
    end
    return true
end

function EconomyCatalog.kindOf(give, get)
    if only(give, "item") and only(get, "account") then
        return "sell"
    end
    if only(give, "account") and only(get, "item") then
        return "buy"
    end
    return "trade"
end

local function signature(kind, give, get)
    local parts = { kind }
    for i = 1, #give do
        parts[#parts + 1] = give[i].name
    end
    parts[#parts + 1] = ">"
    for i = 1, #get do
        parts[#parts + 1] = get[i].name
    end
    return table.concat(parts, ":")
end

local function wrongTickets(raw)
    if raw.tickets ~= nil then
        return "tickets go into get, like get = { { tickets = 3 } }"
    end
    for _, e in ipairs(type(raw.give) == "table" and raw.give or {}) do
        if type(e) == "table" and e.tickets ~= nil then
            return "tickets can only be in get"
        end
    end
    for _, e in ipairs(type(raw.get) == "table" and raw.get or {}) do
        if type(e) == "table" and e.tickets ~= nil and not entry(e) then
            return "tickets needs a whole number above 0 and an entry of its own, like { tickets = 3 }"
        end
    end
end

local function offer(raw, shop, index, problems, defaults)
    local where = ("%s offer %d"):format(shop.id, index)
    if type(raw) ~= "table" then
        problems[#problems + 1] = where .. ": not a table"
        return nil
    end
    local wrong = wrongTickets(raw)
    if wrong then
        problems[#problems + 1] = where .. ": " .. wrong
        return nil
    end

    local give, get, tickets
    local account = validName(raw.account) and raw.account or shop.account
    if raw.sell ~= nil then
        local price, count = toCount(raw.price), toCount(raw.count or 1)
        if not validName(raw.sell) or not price or not count then
            problems[#problems + 1] = where .. ": sell needs an item name and a whole price above 0"
            return nil
        end
        give = { { t = "item", name = raw.sell, count = count } }
        get = { { t = "account", name = account, count = price } }
    elseif raw.buy ~= nil then
        local price, count = toCount(raw.price), toCount(raw.count or 1)
        if not validName(raw.buy) or not price or not count then
            problems[#problems + 1] = where .. ": buy needs an item name and a whole price above 0"
            return nil
        end
        give = { { t = "account", name = account, count = price } }
        get = { { t = "item", name = raw.buy, count = count } }
    else
        give = entries(raw.give)
        get, tickets = entries(raw.get)
        if not give or not get then
            problems[#problems + 1] = where .. ": give and get need at least one { item = name } or { account = name } with a whole count above 0"
            return nil
        end
    end

    local kind = EconomyCatalog.kindOf(give, get)
    local o = {
        index = index,
        kind = raw.mission and "mission" or kind,
        trade = kind,
        id = validName(raw.id) and raw.id or signature(kind, give, get),
        label = type(raw.label) == "string" and raw.label or nil,
        description = type(raw.description) == "string" and raw.description or nil,
        give = give,
        get = get,
        tickets = tickets,
        max = toCount(raw.max) or (raw.mission and 1) or defaults.max,
        limit = toCount(raw.limit),
        stock = toCount(raw.stock),
        reset = raw.reset or "daily",
        resetAt = EconomyCatalog.parseAt(raw.resetAt) or defaults.resetAt,
        require = type(raw.require) == "table" and raw.require or nil,
        level = toCount(raw.level),
        rotate = raw.rotate == true,
        hideLocked = raw.hideLocked == true,
    }

    if not RESETS[o.reset] then
        problems[#problems + 1] = where .. ": reset must be daily, weekly or never"
        o.reset = "daily"
    end
    if raw.resetAt ~= nil and not EconomyCatalog.parseAt(raw.resetAt) then
        problems[#problems + 1] = where .. ": resetAt must look like 06:00"
    end
    if raw.mission and not o.limit then
        o.limit = 1
    end
    if o.limit and o.max > o.limit then
        o.max = o.limit
    end
    return o
end

--@ Turns AddShop definitions into one checked list. Bad points and offers are skipped and listed in problems.
--@ Without defaults.tickets offers that give tickets are left out, tickets in the answer counts them either way
function EconomyCatalog.build(list, defaults)
    defaults = defaults or {}
    defaults.max = toCount(defaults.max) or 100
    defaults.resetAt = defaults.resetAt or 0
    local shops, byId, problems = {}, {}, {}
    local tickets = 0

    for i = 1, #(list or {}) do
        local raw = list[i]
        local points
        if type(raw) == "table" and raw.enabled == false then
            raw = nil
        elseif type(raw) ~= "table" or not validName(raw.id) then
            problems[#problems + 1] = ("shop %d: needs an id"):format(i)
        elseif byId[raw.id] then
            problems[#problems + 1] = ("shop %d: id %s is used twice"):format(i, raw.id)
        elseif type(raw.points) ~= "table" or #raw.points == 0 then
            problems[#problems + 1] = ("shop %s: needs points"):format(raw.id)
        else
            points = {}
            for j = 1, #raw.points do
                local p = point(raw.points[j])
                if p then
                    points[#points + 1] = p
                else
                    problems[#problems + 1] = ("shop %s point %d: needs coords"):format(raw.id, j)
                end
            end
            if #points == 0 then
                problems[#problems + 1] = ("shop %s: no point has coords, skipped"):format(raw.id)
                points = nil
            end
        end
        if points then
            local shop = {
                id = raw.id,
                label = raw.label or raw.id,
                description = raw.description,
                icon = raw.icon,
                account = validName(raw.account) and raw.account or "money",
                points = points,
                blip = raw.blip,
                marker = raw.marker,
                ped = raw.ped,
                object = raw.object,
                title = raw.title,
                require = type(raw.require) == "table" and raw.require or nil,
                hidden = raw.hidden == true,
                rotation = nil,
                offers = {},
                byId = {},
            }
            if type(raw.rotation) == "table" then
                shop.rotation = {
                    pick = toCount(raw.rotation.pick) or 1,
                    reset = RESETS[raw.rotation.reset] and raw.rotation.reset or "daily",
                    resetAt = EconomyCatalog.parseAt(raw.rotation.resetAt) or defaults.resetAt,
                }
            end
            for j = 1, #(raw.offers or {}) do
                local o = offer(raw.offers[j], shop, j, problems, defaults)
                if o and o.tickets then
                    tickets = tickets + 1
                    o = defaults.tickets == true and o or nil
                end
                if o then
                    if shop.byId[o.id] then
                        problems[#problems + 1] = ("shop %s offer %d: id %s is used twice, add an id"):format(shop.id, j, o.id)
                    else
                        shop.offers[#shop.offers + 1] = o
                        shop.byId[o.id] = o
                        shop.tickets = shop.tickets or o.tickets ~= nil or nil
                    end
                end
            end
            shops[#shops + 1] = shop
            byId[shop.id] = shop
        end
    end

    return { list = shops, byId = byId, tickets = tickets }, problems
end

--@ Every item and account an offer list touches, for the player's counts in the view
function EconomyCatalog.names(offers)
    local items, accounts = {}, {}
    for i = 1, #offers do
        local o = offers[i]
        for _, side in ipairs({ o.give, o.get }) do
            for j = 1, #side do
                local e = side[j]
                if e.t == "item" then
                    items[e.name] = true
                elseif e.t == "account" then
                    accounts[e.name] = true
                end
            end
        end
    end
    return items, accounts
end

--@ Price guide rows: plain one-for-one sells and buys open to everyone become prices, every other offer counts as one more trade
function EconomyCatalog.guide(offers)
    local prices, more = {}, 0
    for i = 1, #offers do
        local o = offers[i]
        --@ Only the server knows whether there are tickets to give
        local shown = not o.tickets and not (o.hideLocked and (o.require or o.level))
        local plain = o.kind ~= "mission" and (o.trade == "sell" or o.trade == "buy") and not o.rotate and not o.require and #o.give == 1 and #o.get == 1
        if shown and plain then
            local item = o.trade == "sell" and o.give[1] or o.get[1]
            local money = o.trade == "sell" and o.get[1] or o.give[1]
            prices[#prices + 1] = {
                id = o.id,
                trade = o.trade,
                item = item.name,
                label = o.label,
                count = item.count,
                account = money.name,
                price = money.count,
            }
        elseif shown then
            more = more + 1
        end
    end
    return prices, more
end

return EconomyCatalog
