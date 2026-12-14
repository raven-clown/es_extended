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
    local out = {}
    for i = 1, #list do
        local e = entry(list[i])
        if not e then
            return nil
        end
        out[#out + 1] = e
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

local function offer(raw, shop, index, problems, defaults)
    local where = ("%s offer %d"):format(shop.id, index)
    if type(raw) ~= "table" then
        problems[#problems + 1] = where .. ": not a table"
        return nil
    end

    local give, get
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
        give, get = entries(raw.give), entries(raw.get)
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

--@ Turns AddShop definitions into one checked list. Bad offers are skipped and listed in problems.
function EconomyCatalog.build(list, defaults)
    defaults = defaults or {}
    defaults.max = toCount(defaults.max) or 100
    defaults.resetAt = defaults.resetAt or 0
    local shops, byId, problems = {}, {}, {}

    for i = 1, #(list or {}) do
        local raw = list[i]
        if type(raw) == "table" and raw.enabled == false then
            raw = nil
        elseif type(raw) ~= "table" or not validName(raw.id) then
            problems[#problems + 1] = ("shop %d: needs an id"):format(i)
        elseif byId[raw.id] then
            problems[#problems + 1] = ("shop %d: id %s is used twice"):format(i, raw.id)
        elseif type(raw.points) ~= "table" or #raw.points == 0 then
            problems[#problems + 1] = ("shop %s: needs points"):format(raw.id)
        else
            local shop = {
                id = raw.id,
                label = raw.label or raw.id,
                description = raw.description,
                icon = raw.icon,
                account = validName(raw.account) and raw.account or "money",
                points = raw.points,
                blip = raw.blip,
                marker = raw.marker,
                ped = raw.ped,
                object = raw.object,
                require = type(raw.require) == "table" and raw.require or nil,
                hidden = raw.hidden == true,
                rotation = nil,
                offers = {},
                byId = {},
            }
            for j = 1, #raw.points do
                local p = raw.points[j]
                if type(p) ~= "table" or p.coords == nil then
                    problems[#problems + 1] = ("shop %s point %d: needs coords"):format(shop.id, j)
                end
            end
            if type(raw.rotation) == "table" then
                shop.rotation = {
                    pick = toCount(raw.rotation.pick) or 1,
                    reset = RESETS[raw.rotation.reset] and raw.rotation.reset or "daily",
                    resetAt = EconomyCatalog.parseAt(raw.rotation.resetAt) or defaults.resetAt,
                }
            end
            for j = 1, #(raw.offers or {}) do
                local o = offer(raw.offers[j], shop, j, problems, defaults)
                if o then
                    if shop.byId[o.id] then
                        problems[#problems + 1] = ("shop %s offer %d: id %s is used twice, add an id"):format(shop.id, j, o.id)
                    else
                        shop.offers[#shop.offers + 1] = o
                        shop.byId[o.id] = o
                    end
                end
            end
            shops[#shops + 1] = shop
            byId[shop.id] = shop
        end
    end

    return { list = shops, byId = byId }, problems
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
                else
                    accounts[e.name] = true
                end
            end
        end
    end
    return items, accounts
end

return EconomyCatalog
