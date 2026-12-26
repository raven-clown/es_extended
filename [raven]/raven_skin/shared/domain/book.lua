SkinBook = {}

--@ Reads the config once and says what is wrong with it. Both sides build the same book out of the same files

local Book, Parts, Who, Locks, Features = SkinBook, SkinParts, SkinWho, SkinLocks, SkinFeatures

local RADIUS <const> = 1.5
local PRICE_MOST <const> = 1000000000

local FIELDS <const> = {
    enable = true, like = true, label = true, icon = true, parts = true, points = true, radius = true, key = true, text = true, marker = true, blip = true, title = true, ped = true, object = true, who = true,
    prices = true, pay = true, wardrobe = true, first = true,
}

local function isPrice(value)
    return math.type(value) == "integer" and value >= 0 and value <= PRICE_MOST
end

--@ { [part] = price, every = price of a part that is not named, once = one price for everything together }
local function prices(raw, before, say)
    local out = {}
    for name, value in pairs(before or {}) do
        out[name] = value
    end
    if raw ~= nil and type(raw) ~= "table" then
        say("prices has to be a table")
        raw = nil
    end
    if raw and raw.once == nil then
        --@ Prices of its own for parts count more than one price for everything that it was given
        out.once = nil
    end
    for name, value in pairs(raw or {}) do
        if name ~= "every" and name ~= "once" and not Parts.byName[name] then
            say("prices does not know the part %s", tostring(name))
        elseif not isPrice(value) then
            say("the price of %s has to be a whole number from 0, the usual one is used", name)
        else
            out[name] = value
        end
    end
    return out
end

local function partsOf(raw, say)
    local out, seen = {}, {}
    if type(raw) ~= "table" then
        say("parts has to be a list")
        return out
    end
    for _, name in ipairs(raw) do
        if not Parts.byName[name] then
            say("there is no part %s", tostring(name))
        elseif not seen[name] then
            seen[name] = true
            out[#out + 1] = name
        end
    end
    return out
end

local function pointsOf(raw, say)
    local list = type(raw) == "table" and raw or { raw }
    if raw ~= nil and (type(raw) == "vector3" or type(raw) == "vector4" or type(raw) == "table" and raw.x) then
        list = { raw }
    end
    local out = {}
    for _, at in ipairs(list) do
        local ok, x, y, z, w = pcall(function()
            return at.x, at.y, at.z, type(at) ~= "vector3" and at.w or nil
        end)
        if ok and tonumber(x) and tonumber(y) and tonumber(z) then
            out[#out + 1] = { x = x + 0.0, y = y + 0.0, z = z + 0.0, w = tonumber(w) }
        else
            say("a point needs x, y and z")
        end
    end
    return out
end

local function payOf(raw, features, say)
    local out = { cash = features.shops and features.shops.cash or false, bank = features.shops and features.shops.bank or false }
    if raw == nil then
        return out
    end
    local wants = {}
    for _, way in ipairs(type(raw) == "table" and raw or { raw }) do
        if way == "cash" or way == "bank" then
            wants[way] = true
        else
            say("pay knows only \"cash\" and \"bank\"")
        end
    end
    return { cash = out.cash and wants.cash == true, bank = out.bank and wants.bank == true }
end

local function merged(raw, all, say)
    if raw.like == nil then
        return raw
    end
    local base = all[raw.like]
    if type(base) ~= "table" or base.like ~= nil then
        say("like has to name another shop that is written out itself")
        return nil
    end
    local out = {}
    for key, value in pairs(base) do
        if key ~= "points" and key ~= "enable" then
            out[key] = value
        end
    end
    for key, value in pairs(raw) do
        out[key] = value
    end
    out.like, out.before = nil, base.prices
    return out
end

---@return table|nil shop
local function shopOf(name, raw, config, features, say)
    if type(raw) ~= "table" then
        return say("has to be a table")
    elseif raw.enable == false then
        return nil
    end
    raw = merged(raw, config.Shops, say)
    if not raw then
        return nil
    end
    for key in pairs(raw) do
        if not FIELDS[key] and key ~= "before" then
            say("does not know %s", tostring(key))
        end
    end
    local parts = partsOf(raw.parts, say)
    if #parts == 0 then
        return say("sells nothing, it is left out")
    end
    local pay = payOf(raw.pay, features, say)
    if not pay.cash and not pay.bank then
        return say("nobody could pay here, it is left out")
    end
    local usual = prices(config.Prices, nil, function(text, ...)
        return say(text, ...)
    end)
    local out = {
        name = name, label = type(raw.label) == "string" and raw.label or nil, icon = type(raw.icon) == "string" and raw.icon or "shirt", parts = parts, keys = Parts.keysOf(parts),
        points = pointsOf(raw.points or {}, say), radius = RADIUS, key = type(raw.key) == "string" and raw.key ~= "" and raw.key:upper() or config.Interact.key:upper(), text = raw.text,
        marker = raw.marker, blip = raw.blip, title = raw.title, ped = raw.ped, object = raw.object, who = Who.config(raw.who, say),
        prices = prices(raw.prices, raw.before and prices(raw.before, usual, function() end) or usual, say), pay = pay, wardrobe = features.wardrobe and raw.wardrobe ~= false,
        first = type(raw.first) == "string" and raw.first or nil,
    }
    if raw.radius ~= nil then
        if type(raw.radius) == "number" and raw.radius > 0 and raw.radius <= 50 then
            out.radius = raw.radius + 0.0
        else
            say("radius has to be a number of meters from 0 to 50, %.1f is used", RADIUS)
        end
    end
    return out
end

--@ What a change costs
---@param shop table|nil
---@param parts table[] of SkinParts
---@return integer
function Book.price(shop, parts)
    if not shop or #parts == 0 then
        return 0
    elseif shop.prices.once then
        return shop.prices.once
    end
    local sum = 0
    for _, part in ipairs(parts) do
        sum = sum + (shop.prices[part.name] or shop.prices.every or 0)
    end
    return sum
end

local function wardrobeOf(raw, features, config, say)
    raw = type(raw) == "table" and raw or {}
    local function whole(name, usual, least, most)
        local value = raw[name]
        if value == nil then
            return usual
        elseif math.type(value) ~= "integer" or value < least or value > most then
            say("%s has to be a whole number from %d to %d, %d is used", name, least, most, usual)
            return usual
        end
        return value
    end
    local out = {
        slots = whole("slots", 5, 0, 100), most = whole("most", 15, 1, 100), price = whole("price", 5000, 0, PRICE_MOST), distance = whole("distance", 5, 1, 20), seconds = whole("seconds", 20, 5, 120),
        names = raw.names ~= false, places = {},
    }
    if out.most < out.slots then
        say("most is less than slots, %d is used", out.slots)
        out.most = out.slots
    end
    for i, place in ipairs(features.wardrobe and type(raw.places) == "table" and raw.places or {}) do
        local function tell(text, ...)
            say("place %d: " .. text, i, ...)
        end
        local points = type(place) == "table" and pointsOf(place.points or {}, tell) or {}
        if type(place) ~= "table" or #points == 0 then
            tell("needs points, it is left out")
        elseif place.enable ~= false then
            out.places[#out.places + 1] = {
                name = "wardrobe_" .. i, label = type(place.label) == "string" and place.label or nil, icon = "hanger", points = points, radius = tonumber(place.radius) or RADIUS, wardrobe = true, wears = true,
                key = type(place.key) == "string" and place.key:upper() or config.Interact.key:upper(), text = place.text, marker = place.marker, blip = place.blip, title = place.title, ped = place.ped,
                --@ Without shops there is no switch for the ways to pay
                object = place.object, who = Who.config(place.who, tell), parts = {}, keys = {}, prices = {}, pay = features.shops and payOf(nil, features, tell) or { cash = true, bank = true },
            }
        end
    end
    return out
end

--@ Parts of the character creator, in the order of the list of parts
local function creationOf(raw, features, say)
    if not features.creation then
        return nil
    end
    local parts = {}
    if type(raw) == "table" and raw.parts ~= nil then
        parts = partsOf(raw.parts, say)
    end
    if #parts == 0 then
        for i, part in ipairs(Parts.list) do
            parts[i] = part.name
        end
    end
    return { name = "creation", parts = parts, keys = Parts.keysOf(parts), prices = { every = 0 }, pay = {}, points = {}, radius = RADIUS }
end

--@ What a table of the config has when it is left out. Everything after this may count on the tables
local USUAL <const> = {
    Interact = { command = "raven_skin", key = "E" }, Pay = { cash = "money", bank = "bank" }, Look = {}, View = {}, Creation = {}, Prices = {}, Shops = {}, Wardrobe = {}, Locks = {}, Staff = {},
}

local function repair(config, sayFor)
    for name, usual in pairs(USUAL) do
        local say = sayFor("Config." .. name)
        if type(config[name]) ~= "table" then
            if config[name] ~= nil then
                say("has to be a table")
            end
            config[name] = {}
        end
        for key, value in pairs(usual) do
            local given = config[name][key]
            if type(given) ~= "string" or given == "" then
                if given ~= nil then
                    say("%s has to be a text, %s is used", key, value)
                end
                config[name][key] = value
            end
        end
    end
end

---@param config table Config, tables that are missing in it are filled in
---@param tell fun(text: string)|nil What is wrong with it
---@return table book { features, shops = { ... }, byName, creation, wardrobe, locks, showLocked }
function Book.new(config, tell)
    local function sayFor(where)
        return function(text, ...)
            if tell then
                tell(("%s: %s"):format(where, text:format(...)))
            end
        end
    end
    repair(config, sayFor)
    local features = Features.read(config.Features, sayFor("Config.Features"))
    local out = { features = features, shops = {}, byName = {} }
    local names = {}
    for name in pairs(features.shops and config.Shops or {}) do
        names[#names + 1] = name
    end
    table.sort(names, function(a, b)
        return tostring(a) < tostring(b)
    end)
    for _, name in ipairs(names) do
        local say = sayFor("Config.Shops." .. tostring(name))
        if type(name) ~= "string" or not name:find("^[%w_]+$") then
            say("a name has only letters, numbers and _")
        else
            local shop = shopOf(name, config.Shops[name], config, features, say)
            if shop then
                out.shops[#out.shops + 1] = shop
            end
        end
    end
    out.wardrobe = wardrobeOf(config.Wardrobe, features, config, sayFor("Config.Wardrobe"))
    for _, place in ipairs(out.wardrobe.places) do
        out.shops[#out.shops + 1] = place
    end
    for i, shop in ipairs(out.shops) do
        shop.index = i
        out.byName[shop.name] = shop
    end
    out.creation = creationOf(config.Creation, features, sayFor("Config.Creation"))
    local locks = type(config.Locks) == "table" and config.Locks or {}
    out.locks = features.locks and Locks.config(locks.list, sayFor("Config.Locks")) or {}
    return out
end

return Book
