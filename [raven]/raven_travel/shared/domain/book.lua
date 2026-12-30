TravelBook = {}

--@ The destinations and the points as the rest of the resource uses them. Whatever is wrong in the config is left out and said once.
--@ Server and client read the same files, so the number of a destination is the same on both

local Book, Things, Features = TravelBook, RavenThings, TravelFeatures

local RADIUS <const> = 1.8
local COUNTDOWN_MOST <const> = 120
Book.SCENES = { city = true, beach = true, harbor = true, mountain = true, airport = true, desert = true, arena = true, house = true }
local VEHICLE <const> = { with = true, leave = true }
local SPOTS <const> = { table = true, vector3 = true, vector4 = true }

local function set(names)
    local out = {}
    for name in names:gmatch("%S+") do
        out[name] = true
    end
    return out
end

local ZONE <const> = set("name label enable list")
local PLACE <const> = set("name label text image scene to cars enable price account wait countdown open vehicle dimension room jobs duty gangs types level item hidden")
local POINT <const> = set("name enable points zones radius key text marker blip title ped object")

local function known(raw, fields, say)
    for field in pairs(raw) do
        if not fields[field] then
            say("there is no %s", tostring(field))
        end
    end
end

local function isName(value)
    return type(value) == "string" and value:match("^[%w_]+$") ~= nil
end

local function isNumber(value)
    return type(value) == "number" and value == value and math.abs(value) < 100000
end

--@ Points as they are, one or a list of them
local function spots(raw, say, what)
    if raw ~= nil and (type(raw) ~= "table" or raw.x) then
        raw = { raw }
    end
    local out = {}
    for i, at in ipairs(raw or {}) do
        if SPOTS[type(at)] and isNumber(at.x) and isNumber(at.y) and isNumber(at.z) then
            out[#out + 1] = at
        else
            say("%s %d has to look like vector4(195.2, -933.8, 30.7, 144.0), it is left out", what, i)
        end
    end
    return out
end

local function heading(at)
    local ok, value = pcall(function()
        return at.w
    end)
    return ok and isNumber(value) and value + 0.0 or 0.0
end

local function landings(raw, say, what)
    local out = {}
    for i, at in ipairs(spots(raw, say, what)) do
        out[i] = { x = at.x + 0.0, y = at.y + 0.0, z = at.z + 0.0, w = heading(at) }
    end
    return out
end

--@ { [value] = true }. A mistake in it lets nobody in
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
        say("%s, nobody can go there until it does", text)
    end
    return out
end

local function isGang(value)
    return math.type(value) == "integer" and value > 0 or type(value) == "string" and value ~= ""
end

local function isWord(value)
    return type(value) == "string" and value ~= ""
end

--@ A rule with a mistake in it keeps everybody out instead of letting everybody in
local function jobsOf(raw, say)
    if raw == nil then
        return nil
    end
    local out = {}
    for name, need in pairs(type(raw) == "table" and raw or {}) do
        if type(name) == "string" and (need == true or type(need) == "table" or type(need) == "number") then
            out[name] = need
        else
            say("jobs has to look like { police = 0 }, %s is left out", tostring(name))
        end
    end
    if next(out) == nil then
        say("jobs has to look like { police = 0 }, nobody can go there until it does")
    end
    return out
end

local function levelsOf(raw, say)
    if raw == nil then
        return nil
    end
    --@ Every one of them has to hold, so one that can not be read closes the place
    local out, wrong = {}, false
    for name, need in pairs(type(raw) == "table" and raw or {}) do
        if type(name) == "string" and isNumber(need) then
            out[#out + 1] = { name = name, level = need }
        else
            wrong = true
        end
    end
    if #out == 0 or wrong then
        say("level has to look like { mining = 5 }, nobody can go there until it does")
        return { { name = "", level = math.huge } }
    end
    table.sort(out, function(a, b)
        return Things.before(a.name, b.name)
    end)
    return out
end

--@ Config.Pay, one name or a list of them
local function accountsOf(raw, say)
    local out = {}
    for _, name in ipairs(type(raw) == "table" and raw or { raw }) do
        if isWord(name) then
            out[#out + 1] = name
        else
            say("%s is no name of an account, it is left out", tostring(name))
        end
    end
    return #out > 0 and out or { "money", "bank" }
end

local function itemOf(raw, say)
    if raw == nil then
        return nil
    end
    local item = type(raw) == "table" and raw or { name = raw }
    local count = Things.whole(item.count == nil and 1 or item.count, 1)
    if not isWord(item.name) or not count then
        say("item has to be \"ticket\" or { name = \"ticket\", count = 1, take = true }, nobody can go there until it is")
        return { name = "", count = 1 }
    end
    return { name = item.name, count = count, take = item.take == true }
end

local function place(raw, features, say)
    if type(raw) ~= "table" then
        return say("has to be a table")
    elseif raw.enable == false then
        return nil
    elseif not isName(raw.name) then
        return say("needs a name of letters, numbers and _, it is left out")
    end
    known(raw, PLACE, say)
    local to = landings(raw.to, say, "to")
    if #to == 0 then
        return say("needs a place to land, to = vector4(...), it is left out")
    end
    local out = {
        name = raw.name, label = isWord(raw.label) and raw.label or raw.name, text = isWord(raw.text) and raw.text or nil, image = isWord(raw.image) and raw.image or nil,
        scene = "city", to = to, cars = landings(raw.cars, say, "cars"), price = 0, wait = 0, jobs = jobsOf(raw.jobs, say), level = levelsOf(raw.level, say), item = itemOf(raw.item, say),
        gangs = only(raw.gangs, isGang, say, "gangs has to be a list of numbers or tags of gangs"),
        types = only(raw.types, isWord, say, "types has to be a list of types of gangs"),
        duty = raw.duty ~= nil and raw.duty ~= false or nil, hidden = raw.hidden == true,
    }
    if #out.cars == 0 then
        out.cars = to
    end
    if raw.scene ~= nil and not Book.SCENES[raw.scene] then
        say("there is no scene %s, \"city\" is used", tostring(raw.scene))
    end
    out.scene = Book.SCENES[raw.scene] and raw.scene or "city"

    if raw.price ~= nil and raw.price ~= 0 then
        out.price = Things.whole(raw.price, 0)
        if not out.price then
            return say("price has to be a whole number, it is left out")
        end
    end
    if raw.account ~= nil and not isWord(raw.account) then
        return say("account has to be a name like \"bank\", it is left out")
    end
    out.account = raw.account
    if raw.wait ~= nil then
        out.wait = Things.whole(raw.wait, 0) or say("wait has to be a whole number of seconds, it is not used") or 0
    end
    if raw.countdown ~= nil then
        out.countdown = Things.whole(raw.countdown, 0, COUNTDOWN_MOST) or say("countdown has to be a whole number from 0 to %d, the one of config.features.lua is used", COUNTDOWN_MOST)
    end
    if raw.open then
        out.open = Things.readOpen(raw.open, say)
        if not out.open then
            return say("it is left out until open is right")
        end
    end
    if raw.vehicle and not VEHICLE[raw.vehicle] then
        say("vehicle has to be \"with\" or \"leave\", nobody can go there from a vehicle")
    end
    out.vehicle = VEHICLE[raw.vehicle] and raw.vehicle or nil
    if raw.dimension ~= nil then
        if type(raw.dimension) ~= "string" and math.type(raw.dimension) ~= "integer" then
            return say("dimension has to be a name of config/dimensions.lua in raven_core, it is left out")
        end
        out.dimension = raw.dimension
        out.room = raw.room == "own" and "player" or raw.room
    elseif raw.room ~= nil then
        say("room needs a dimension")
    end

    if not features.prices then
        out.price = 0
    end
    if not features.waits then
        out.wait = 0
    end
    if not features.hours then
        out.open = nil
    end
    if not features.vehicles then
        out.vehicle = nil
    end
    if not features.countdown then
        out.countdown = 0
    else
        out.countdown = out.countdown or features.countdown.seconds
    end
    return out
end

local function point(raw, zones, key, say)
    if type(raw) ~= "table" then
        return say("has to be a table")
    elseif raw.enable == false then
        return nil
    elseif not isName(raw.name) then
        return say("needs a name of letters, numbers and _, it is left out")
    end
    known(raw, POINT, say)
    local at = spots(raw.points, say, "point")
    if #at == 0 then
        return say("needs points, it is left out")
    end
    local out = {
        name = raw.name, points = at, radius = RADIUS, key = isWord(raw.key) and raw.key:upper() or key, text = isWord(raw.text) and raw.text or nil,
        marker = raw.marker, blip = raw.blip, title = raw.title, ped = raw.ped, object = raw.object,
    }
    if raw.radius ~= nil then
        if isNumber(raw.radius) and raw.radius > 0 and raw.radius <= 50 then
            out.radius = raw.radius + 0.0
        else
            say("radius has to be a number of meters from 0 to 50, %.1f is used", RADIUS)
        end
    end
    if raw.zones ~= nil then
        out.zones = {}
        for _, name in ipairs(type(raw.zones) == "table" and raw.zones or { raw.zones }) do
            if zones[name] then
                out.zones[name] = true
            else
                say("there is no zone %s", tostring(name))
            end
        end
    end
    return out
end

---@param config table Config
---@param say fun(what: string, text: string)|nil
---@return table book { features, accounts, zones = { { name, label, list } }, list = destinations by number, byName, points }
function Book.new(config, say)
    local function said(what)
        return function(text, ...)
            if say then
                say(what, select("#", ...) > 0 and text:format(...) or text)
            end
        end
    end
    local self = { zones = {}, list = {}, byName = {}, points = {} }
    self.features = Features.read(config.Features, said("Config.Features"))
    self.accounts = accountsOf(config.Pay, said("Config.Pay"))

    local zones = {}
    for i, raw in ipairs(type(config.Zones) == "table" and config.Zones or {}) do
        local what = ("Config.Zones %s"):format(type(raw) == "table" and raw.name or i)
        local tell = said(what)
        if type(raw) ~= "table" or not isName(raw.name) or type(raw.list) ~= "table" then
            tell("needs a name and a list, it is left out")
        elseif zones[raw.name] then
            tell("is there twice, the second one is left out")
        elseif raw.enable ~= false then
            known(raw, ZONE, tell)
            local zone = { name = raw.name, label = isWord(raw.label) and raw.label or raw.name, list = {} }
            zones[raw.name] = zone
            for n, one in ipairs(raw.list) do
                local own = said(("%s %s"):format(what, type(one) == "table" and one.name or n))
                local found = place(one, self.features, own)
                if found and self.byName[found.name] then
                    own("is there twice, the second one is left out")
                elseif found then
                    found.index, found.zone = #self.list + 1, zone.name
                    self.list[found.index], self.byName[found.name], zone.list[#zone.list + 1] = found, found, found
                end
            end
            if #zone.list > 0 then
                self.zones[#self.zones + 1] = zone
            end
        end
    end

    local key = type(config.Interact) == "table" and tostring(config.Interact.key or "E"):upper() or "E"
    local names = {}
    for i, raw in ipairs(self.features.points and type(config.Points) == "table" and config.Points or {}) do
        local tell = said(("Config.Points %s"):format(type(raw) == "table" and raw.name or i))
        local found = point(raw, zones, key, tell)
        if found and names[found.name] then
            tell("is there twice, the second one is left out")
        elseif found then
            found.index, names[found.name] = #self.points + 1, true
            self.points[found.index] = found
        end
    end

    --@ Whether a destination is offered there. at is nil for the window that opens anywhere
    ---@param at table|nil of points
    ---@param one table of list
    ---@return boolean
    function self.offers(at, one)
        return not at or not at.zones or at.zones[one.zone] == true
    end

    --@ Which point somebody stands at, the nearest one when there are several
    ---@param distance fun(at: table): number
    ---@param slack number
    ---@return table|nil
    function self.near(distance, slack)
        local best, least
        for _, one in ipairs(self.points) do
            for _, at in ipairs(one.points) do
                local meters = distance(at)
                if meters <= one.radius + slack and (not least or meters < least) then
                    best, least = one, meters
                end
            end
        end
        return best
    end

    return self
end

return Book
