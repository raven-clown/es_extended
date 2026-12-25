MarketGoods = {}

--@ What the shops sell, as the config names it. An entry with a mistake is told and left out, so nothing is ever cheaper or more than
--@ it was meant to be. n is the place in the list, it is what the client sends

local Goods, Things = MarketGoods, RavenThings
local whole = Things.whole

--@ The same numbers as in raven_gangsystem
Goods.ITEM, Goods.MONEY, Goods.WEAPON, Goods.VEHICLE = 1, 2, 3, 4
Goods.KINDS = { "item", "account", "weapon", "vehicle" }
--@ Where a vehicle goes
Goods.GANG, Goods.BUYER = 1, 2

local SWITCHES <const> = { "items", "money", "weapons", "vehicles" }
local TO <const> = { gang = true, buyer = true, both = true }
local TYPES <const> = { car = true, boat = true, aircraft = true, heli = true }
--@ How often something goes in one go
local TIMES <const>, TIMES_MOST <const> = 100, 1000
local PRICE_MOST <const> = 1000000000

local function set(...)
    local out = {}
    for _, name in ipairs({ ... }) do
        out[name] = true
    end
    return out
end

local SHOP <const> = set("label", "categories", "goods", "pay", "tax", "jobs")
local GANG <const> = set("label", "goods", "garage")
local GOOD <const> = set("item", "weapon", "ammo", "count", "price", "label", "category", "max", "jobs")
local GANG_GOOD <const> = set("item", "account", "weapon", "vehicle", "ammo", "count", "price", "label", "max", "level", "type", "to", "garage")
local CATEGORY <const> = set("name", "label", "icon")

function Goods.known(raw, fields, say)
    for field in pairs(raw) do
        if not fields[field] then
            say("does not know %s", tostring(field))
        end
    end
end

--@ jobs = { police = 0, ambulance = { 2, 3 }, mechanic = true }. A mistake in it lets nobody in
---@return table|nil jobs nil lets everybody in
function Goods.jobs(raw, say)
    if raw == nil then
        return nil
    end
    if type(raw) ~= "table" then
        say("jobs has to look like { police = 0 }, nobody can use it until it does")
        return {}
    end
    local out = {}
    for name, need in pairs(raw) do
        local ok = need == true or math.type(need) == "integer" and need >= 0
        if type(need) == "table" and #need > 0 then
            ok = true
            for _, grade in ipairs(need) do
                ok = ok and math.type(grade) == "integer"
            end
        end
        if type(name) == "string" and ok then
            out[name] = need
        elseif need ~= false then
            say("jobs has to look like { police = 0 }, %s is left out", type(name) == "string" and name or tostring(need))
        end
    end
    return out
end

--@ The percent on top of a payment from the bank
---@return number|nil tax nil when it is wrong, then nobody pays from the bank
function Goods.tax(value, instead, say)
    if value == nil then
        return instead
    end
    if type(value) ~= "number" or not (value >= 0 and value <= 100) then
        return say("tax has to be a number from 0 to 100, the bank is off until it is")
    end
    return value
end

---@param raw any { "cash", "bank" }
---@return table pay { cash = boolean, bank = boolean }
function Goods.pay(raw, instead, say)
    if raw == nil then
        return { cash = instead.cash, bank = instead.bank }
    end
    local out = { cash = false, bank = false }
    for _, name in ipairs(type(raw) == "table" and raw or { raw }) do
        if out[name] == nil then
            say("pay can only be \"cash\" and \"bank\", not %s", tostring(name))
        else
            out[name] = instead[name]
        end
    end
    return out
end

---@param kinds table<integer, boolean> Which kinds this shop can have
---@return table|nil thing { kind, name, count, label, ammo }
local function thing(given, kinds, say)
    local kind
    for i, key in ipairs(Goods.KINDS) do
        if given[key] ~= nil then
            if kind then
                return say("is %s and %s, it has to be one of them", Goods.KINDS[kind], key)
            end
            kind = i
        end
    end
    local name = kind and given[Goods.KINDS[kind]]
    if type(name) ~= "string" or name == "" or #name > 60 or not kinds[kind] then
        return say("has to name something this shop can sell")
    end
    local count = given.count == nil and 1 or math.type(given.count) == "integer" and whole(given.count, 1)
    if not count then
        return say("count has to be a whole number from 1")
    end
    if kind >= Goods.WEAPON and count ~= 1 then
        return say("a weapon or a vehicle is sold one at a time, it can not have a count")
    end
    local ammo = given.ammo == nil and 0 or whole(given.ammo, 0, 9999)
    if not ammo then
        say("ammo has to be a whole number, it comes without any until it is")
    end
    return {
        kind = kind, name = kind == Goods.WEAPON and name:upper() or name, count = count, label = type(given.label) == "string" and given.label or nil,
        ammo = kind == Goods.WEAPON and (ammo or 0) or nil,
    }
end

--@ How often it can be bought at once. One of a thing that is there only once
local function most(given, out, say)
    if out.kind >= Goods.WEAPON then
        return 1
    end
    if given.max == nil then
        return TIMES
    end
    local max = whole(given.max, 1, TIMES_MOST)
    if not max then
        say("max has to be a whole number from 1 to %d, 1 is used", TIMES_MOST)
    end
    return max or 1
end

local function each(list, say, fields, kinds, read)
    local out = {}
    if type(list) ~= "table" then
        say("goods has to be a list")
        return out
    end
    for n, given in ipairs(list) do
        local function tell(text, ...)
            say(("goods %d "):format(n) .. text, ...)
        end
        if type(given) ~= "table" then
            tell("has to be a table")
        else
            Goods.known(given, fields, tell)
            local good = thing(given, kinds, tell)
            if good then
                good.price = math.type(given.price) == "integer" and whole(given.price, 1, PRICE_MOST) or nil
                if not good.price then
                    tell("price has to be a whole number from 1")
                else
                    good.n, good.max = n, most(given, good, tell)
                    out[#out + 1] = read(good, given, tell)
                end
            end
        end
    end
    return out
end

local function index(goods)
    local byN = {}
    for _, good in ipairs(goods) do
        byN[good.n] = good
    end
    return byN
end

--@ A shop for money
---@param base table { pay, tax, amount } from the features and Config.Pay
---@param say fun(text: string, ...): nil
---@return table shop { name, label, categories, goods, byN, pay, tax, jobs }
function Goods.shop(name, raw, base, say)
    Goods.known(raw, SHOP, say)
    local out = { name = name, label = type(raw.label) == "string" and raw.label or name, categories = {}, pay = Goods.pay(raw.pay, base.pay, say), jobs = Goods.jobs(raw.jobs, say) }
    out.tax = Goods.tax(raw.tax, base.tax, say)
    if not out.tax then
        out.pay.bank = false
    end
    local names = {}
    for i, given in ipairs(type(raw.categories) == "table" and raw.categories or {}) do
        if type(given) ~= "table" or type(given.name) ~= "string" or names[given.name] then
            say("category %d has to look like { name = \"food\", label = \"Food\", icon = \"food\" } with a name of its own", i)
        else
            Goods.known(given, CATEGORY, say)
            names[given.name] = true
            out.categories[#out.categories + 1] = { name = given.name, label = type(given.label) == "string" and given.label or given.name, icon = given.icon }
        end
    end
    out.goods = each(raw.goods, say, GOOD, { [Goods.ITEM] = true, [Goods.WEAPON] = true }, function(good, given, tell)
        if given.category ~= nil and not names[given.category] then
            tell("there is no category %s, it is only under everything", tostring(given.category))
        else
            good.category = given.category
        end
        good.jobs = Goods.jobs(given.jobs, tell)
        good.max = base.amount and good.max or 1
        return good
    end)
    out.byN = index(out.goods)
    return out
end

--@ A shop for tickets of a gang
---@param on table the options of the feature gangshop
---@param garage string|nil Where cars stand that name no garage of their own
---@return table shop { name, label, goods, byN }
function Goods.gangShop(name, raw, on, garage, say)
    Goods.known(raw, GANG, say)
    local out = { name = name, label = type(raw.label) == "string" and raw.label or name }
    garage = type(raw.garage) == "string" and raw.garage or garage
    out.goods = each(raw.goods, say, GANG_GOOD, { true, true, true, true }, function(good, given, tell)
        good.level = given.level == nil and 0 or whole(given.level, 0, 1000)
        if not good.level then
            return tell("level has to be a whole number, it is left out until it is")
        end
        good.max = on.amount and good.max or 1
        if good.kind == Goods.VEHICLE then
            good.name, good.type, good.to = good.name:lower(), type(given.type) == "string" and given.type or "car", given.to == nil and "gang" or given.to
            if not TO[good.to] then
                tell("to has to be \"gang\", \"buyer\" or \"both\", \"gang\" is used")
                good.to = "gang"
            end
            good.garage = given.garage
            if good.garage == nil and good.type == "car" then
                good.garage = garage
            end
            if type(good.garage) ~= "string" or good.garage == "" then
                return tell("garage has to name a garage for the type \"%s\", nobody could take it out", good.type)
            end
            if not TYPES[good.type] then
                tell("\"%s\" is not car, boat, aircraft or heli. Only a garage of that type shows it", good.type)
            end
        end
        return on[SWITCHES[good.kind]] and good or nil
    end)
    out.byN = index(out.goods)
    return out
end

---@return integer|nil times
function Goods.times(good, value)
    return math.type(value) == "integer" and value >= 1 and value <= good.max and value or nil
end

--@ Where a vehicle goes. Never somewhere else than the player chose
---@param here table { gang = boolean, buyer = boolean } What works now
---@param chosen integer|nil Goods.GANG or Goods.BUYER
---@return integer|nil to
function Goods.to(good, here, chosen)
    local gang, buyer = good.to ~= "buyer" and here.gang, good.to ~= "gang" and here.buyer
    if chosen == Goods.GANG then
        return gang and chosen or nil
    elseif chosen == Goods.BUYER then
        return buyer and chosen or nil
    elseif chosen ~= nil or gang and buyer then
        return nil
    end
    return gang and Goods.GANG or buyer and Goods.BUYER or nil
end

return Goods
