GangGoods = {}

--@ Things a gang can get, as the config names them: items, money, weapons and vehicles. An entry with a mistake is told and left out,
--@ so nothing is ever cheaper or more than it was meant to be

local Goods = GangGoods

--@ The numbers are saved in the welfare store and in the history
Goods.ITEM, Goods.MONEY, Goods.WEAPON, Goods.VEHICLE = 1, 2, 3, 4
local KEYS <const> = { "item", "account", "weapon", "vehicle" }
local TO <const> = { gang = true, buyer = true, both = true }
--@ The types raven_garage comes with. A server can have more
local TYPES <const> = { car = true, boat = true, aircraft = true, heli = true }
local MOST <const> = 1000000000
--@ Only a hint, the vehicle is used
Goods.OWN_TYPE = "%s: \"%s\" is not car, boat, aircraft or heli. Only a garage of that type shows it"
local LABEL <const> = 80
--@ How often the same thing goes in one go
Goods.TIMES = 100

local function whole(value, least, most)
    return math.type(value) == "integer" and value >= least and value <= (most or MOST) and value or nil
end
Goods.whole = whole

---@return boolean
function Goods.times(value)
    return whole(value, 1, Goods.TIMES) ~= nil
end

---@param cars boolean Whether a vehicle can be one
---@return table|nil thing { kind, name, count, label, ammo }
local function thing(given, cars, say, spot)
    local kind
    for i, key in ipairs(KEYS) do
        if type(given) == "table" and given[key] ~= nil then
            if kind then
                return say("%s is %s and %s, it has to be one of them", spot, KEYS[kind], key)
            end
            kind = i
        end
    end
    local name = kind and given[KEYS[kind]]
    if type(name) ~= "string" or name == "" or #name > 60 or kind == Goods.VEHICLE and not cars then
        return say("%s has to name %s", spot, cars and "an item, account, weapon or vehicle" or "an item, account or weapon")
    end
    if kind == Goods.WEAPON then
        name = name:upper()
    end
    local count = given.count == nil and 1 or whole(given.count, 1)
    if not count then
        return say("%s: count has to be a whole number from 1", spot)
    end
    local ammo = given.ammo == nil and 0 or whole(given.ammo, 0, 9999)
    if not ammo then
        say("%s: ammo has to be a whole number, it comes without any until it is", spot)
    end
    local label = type(given.label) == "string" and given.label or nil
    if label and (utf8.len(label) or LABEL + 1) > LABEL then
        label = say("%s: label can have %d letters, the name of the server is shown until it is shorter", spot, LABEL)
    end
    return { kind = kind, name = name, count = count, label = label, ammo = kind == Goods.WEAPON and (ammo or 0) or nil }
end

local function each(list, say, where, read)
    local out = {}
    if list ~= nil and type(list) ~= "table" then
        say("%s has to be a list", where)
        return out
    end
    for i, given in ipairs(list or {}) do
        out[#out + 1] = read(given, ("%s, entry %d"):format(where, i))
    end
    return out
end

--@ Classes of the game that are no car. A train is nothing to drive home
local CLASS <const> = { [14] = "boat", [15] = "heli", [16] = "aircraft", [21] = false }

---@param class integer|nil
---@return string|nil type The type raven_garage has for a class of the game
function Goods.typeOf(class)
    if class == nil or CLASS[class] == false then
        return nil
    end
    return CLASS[class] or "car"
end

---@param garage any A name for cars, or names by type: { car = "main", boat = "harbour" }
---@return string|nil
function Goods.garageFor(garage, kind)
    if type(garage) == "table" then
        return garage[kind]
    end
    return kind == "car" and garage or nil
end

--@ What a vehicle needs to stand somewhere
---@return table|nil out nil when nobody could take it out
local function park(out, given, garage, say, spot)
    out.name, out.type = out.name:lower(), type(given.type) == "string" and given.type or "car"
    out.garage = given.garage
    if out.garage == nil then
        out.garage = Goods.garageFor(garage, out.type)
    end
    if type(out.garage) ~= "string" or out.garage == "" or #out.garage > 60 or #out.type > 20 then
        return say("%s: garage has to name a garage for the type \"%s\", nobody could take it out", spot, out.type)
    end
    if not TYPES[out.type] then
        say(Goods.OWN_TYPE, spot, out.type)
    end
    return out
end

--@ What a gang wins
---@param garage string|table|nil Where vehicles stand that name no garage of their own, as in Goods.garageFor
---@return table[] goods { kind, name, count, label, ammo, type, garage }
function Goods.prizes(list, say, where, garage)
    return each(list, say, where, function(given, spot)
        local out = thing(given, true, say, spot)
        if not out then
            return nil
        end
        if out.kind >= Goods.WEAPON and out.count ~= 1 then
            return say("%s: a weapon or a vehicle is one, it can not have a count. Name it twice for two", spot)
        end
        return out.kind ~= Goods.VEHICLE and out or park(out, given, garage, say, spot)
    end)
end

--@ A thing from the window or a script in the words of the config, so the same checks read both
---@param given any { kind, name, count, ammo, type, garage }
function Goods.wrap(given)
    local key = type(given) == "table" and KEYS[given.kind]
    if not key then
        return {}
    end
    return { [key] = given.name, count = given.count, ammo = given.ammo, type = given.type, garage = given.garage }
end

--@ How much of each kind this is together, for a limit: { item = 5, account = 1000 }
---@return table<string, integer>
function Goods.sums(list, into)
    local out = into or {}
    for _, good in ipairs(list) do
        local key = KEYS[good.kind]
        out[key] = (out[key] or 0) + good.count
    end
    return out
end

--@ What a shop sells
---@param say fun(text: string, ...): nil
---@param garage string|nil Where cars stand that name no garage of their own
---@return table[] goods { kind, name, count, label, ammo, price, level, type, to, garage }
function Goods.shop(list, say, where, garage)
    return each(list, say, where, function(given, spot)
        local out = thing(given, true, say, spot)
        if not out then
            return nil
        end
        out.price = whole(given.price, 1)
        if not out.price then
            return say("%s: price has to be a whole number of tickets from 1", spot)
        end
        out.level = given.level == nil and 0 or whole(given.level, 0)
        if not out.level then
            return say("%s: level has to be a whole number", spot)
        end
        if out.kind >= Goods.WEAPON and out.count ~= 1 then
            return say("%s: a weapon or a vehicle is sold one at a time, it can not have a count", spot)
        end
        if out.kind == Goods.VEHICLE then
            out.to = given.to or "gang"
            if not TO[out.to] then
                say("%s: to has to be \"gang\", \"buyer\" or \"both\", \"gang\" is used", spot)
                out.to = "gang"
            end
            return park(out, given, garage, say, spot)
        end
        return out
    end)
end

--@ What goes into the welfare store
---@return table[] goods
function Goods.store(list, say, where)
    return each(list, say, where, function(given, spot)
        return thing(given, false, say, spot)
    end)
end

--@ Reads Config.Tickets.trade
---@return table[] trades { name, count, tickets, label }
function Goods.trades(list, say, where)
    return each(list, say, where, function(given, spot)
        local item = type(given) == "table" and given.item
        local count = item and (given.count == nil and 1 or whole(given.count, 1))
        local tickets = item and whole(given.tickets, 1)
        if type(item) ~= "string" or item == "" or not count or not tickets then
            return say("%s has to look like { item = \"gang_token\", count = 1, tickets = 1 }", spot)
        end
        return { kind = Goods.ITEM, name = item, count = count, tickets = tickets, label = type(given.label) == "string" and given.label or nil }
    end)
end

--@ The way a thing is written into the history. The client reads it and puts the names in
---@param more string|integer How many, or the plate of a vehicle
function Goods.pack(kind, name, more)
    return ("%d:%s:%s"):format(kind, name, more)
end

---@return table|nil thing { kind, name, count, plate }
function Goods.unpack(text)
    local kind, name, more = tostring(text or ""):match("^([1-4]):(.+):([^:]*)$")
    kind = tonumber(kind)
    if not kind then
        return nil
    end
    return { kind = kind, name = name, count = kind < Goods.VEHICLE and tonumber(more) or 1, plate = kind == Goods.VEHICLE and more ~= "" and more or nil }
end

return Goods
