MarketPlaces = {}

--@ Places on the map: which popup, which goods, and who may use it

local Places, Things, Goods = MarketPlaces, RavenThings, MarketGoods

local RADIUS <const> = 1.5
local FIELDS <const> = {}
for _, name in ipairs({
    "name", "enable", "popup", "goods", "label", "points", "radius", "key", "text", "jobs", "duty", "gangs", "types", "pay", "tax", "marker", "blip", "title", "ped", "object",
}) do
    FIELDS[name] = true
end

local SPOTS <const> = { table = true, vector3 = true, vector4 = true }

local function listOfPoints(one, say)
    if one ~= nil and (type(one) ~= "table" or one.x) then
        one = { one }
    end
    local out = {}
    for i, coords in ipairs(one or {}) do
        if SPOTS[type(coords)] and type(coords.x) == "number" and type(coords.y) == "number" and type(coords.z) == "number" then
            out[#out + 1] = coords
        else
            say("point %d has to look like vector3(25.7, -1346.5, 29.5), it is left out", i)
        end
    end
    return out
end

--@ { [value] = true }. A mistake in it lets nobody in
---@param ok fun(value: any): boolean
---@return table|nil
local function only(raw, ok, say, text)
    if raw == nil then
        return nil
    end
    local out = {}
    for _, value in ipairs(type(raw) == "table" and raw or { raw }) do
        if ok(value) then
            out[value] = true
        else
            say("%s, %s is left out", text, tostring(value))
        end
    end
    if next(out) == nil then
        say("%s, nobody can use it until it does", text)
    end
    return out
end

local function isGang(value)
    return math.type(value) == "integer" and value > 0 or type(value) == "string" and value ~= ""
end

local function isType(value)
    return type(value) == "string" and value ~= ""
end

---@param index integer
---@param features table of MarketFeatures
---@param shops table { shop = { [name] = shop }, gangshop = { [name] = shop } }
---@param key string The key of places that name none
---@return table|nil place
function Places.read(raw, index, features, shops, key, say)
    if type(raw) ~= "table" then
        return say("has to be a table")
    elseif raw.enable == false then
        return nil
    end
    Goods.known(raw, FIELDS, say)
    if features[raw.popup] == nil then
        return say("popup has to be \"shop\", \"gangshop\", \"welfare\" or \"rewards\", it is left out")
    elseif not features[raw.popup] then
        return nil
    end
    local sells = shops[raw.popup]
    local shop = sells and sells[raw.goods]
    if sells and not shop then
        return say("there are no goods %s for %s, it is left out", tostring(raw.goods), raw.popup)
    end
    local points = listOfPoints(raw.points, say)
    if #points == 0 then
        return say("needs points, it is left out")
    end
    if raw.duty ~= nil and type(raw.duty) ~= "boolean" then
        say("duty has to be true or false, only people on duty can use it until it is")
    end
    local out = {
        index = index, name = type(raw.name) == "string" and raw.name or ("%s_%d"):format(raw.popup, index), popup = raw.popup, shop = shop,
        label = type(raw.label) == "string" and raw.label or shop and shop.label or nil, points = points, key = type(raw.key) == "string" and raw.key ~= "" and raw.key:upper() or key,
        text = raw.text, marker = raw.marker, blip = raw.blip, title = raw.title, ped = raw.ped, object = raw.object, duty = raw.duty ~= nil and raw.duty ~= false or nil,
        jobs = Goods.jobs(raw.jobs, say), radius = RADIUS,
        gangs = only(raw.gangs, isGang, say, "gangs has to be a list of numbers or tags of gangs"),
        types = only(raw.types, isType, say, "types has to be a list of types of gangs"),
    }
    if raw.radius ~= nil then
        if type(raw.radius) == "number" and raw.radius > 0 and raw.radius <= 50 then
            out.radius = raw.radius + 0.0
        else
            say("radius has to be a number of meters from 0 to 50, %.1f is used", RADIUS)
        end
    end
    if raw.popup == "shop" then
        out.pay, out.tax = Goods.pay(raw.pay, shop.pay, say), Goods.tax(raw.tax, shop.tax, say)
        if not out.tax then
            out.pay.bank, out.tax = false, 0
        end
        if not out.pay.cash and not out.pay.bank then
            return say("nobody could pay here, it is left out")
        end
    elseif raw.pay ~= nil or raw.tax ~= nil then
        say("pay and tax are only for popup = \"shop\"")
    end
    return out
end

---@param gang table { id, type, tag }
---@return boolean
function Places.takes(place, gang)
    if not place.gangs and not place.types then
        return true
    end
    return place.gangs ~= nil and (place.gangs[gang.id] or gang.tag ~= nil and place.gangs[gang.tag]) == true or place.types ~= nil and place.types[gang.type] == true
end

--@ Rewards without a gang are only for places that do not ask for one
---@return boolean
function Places.alone(place)
    return place.popup == "rewards" and not place.gangs and not place.types
end

--@ Whether somebody may use a place
---@param who table { job, grade, duty, gangs }. gangs is only read when the place asks for one
---@return string|nil why A key of config.locale.lua
function Places.refuses(place, who)
    for _, jobs in ipairs({ place.jobs or false, place.shop and place.shop.jobs or false }) do
        if jobs and not Things.jobOk(jobs, who.job, who.grade) then
            return "not_your_job"
        end
    end
    if place.duty and not who.duty then
        return "off_duty"
    end
    if place.gangs or place.types then
        for _, gang in ipairs(who.gangs or {}) do
            if Places.takes(place, gang) then
                return nil
            end
        end
        return "not_your_gang"
    end
    return nil
end

---@param distance number
---@param slack number
---@return boolean
function Places.reaches(place, distance, slack)
    return distance <= place.radius + slack
end

return Places
