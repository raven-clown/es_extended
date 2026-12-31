RewardBook = {}

--@ Reads the config. Server and client read the same files and get the same numbers, so only numbers travel between them.
--@ A reward is found by what it takes to get it and not by its place in the list: moving it, or adding one before it, changes nothing for
--@ whoever has it already

local Book, Things = RewardBook, RavenThings

Book.TODAY, Book.CALENDAR, Book.STREAK = 1, 2, 3
Book.NORMAL, Book.PREMIUM = 0, 1

--@ Hours in the calendar are counted from here, below it are days
Book.HOURS = 1000

local TYPES <const> = { car = true, boat = true, aircraft = true, heli = true }

--@ An item, a weapon, money, something of another script, or a vehicle: { vehicle = "sultan", days = 7 }
local function thingOf(raw, say, customs)
    if type(raw) ~= "table" or raw.vehicle == nil then
        return Things.thing(raw, say, customs)
    end
    local name, kind = raw.vehicle, raw.type or "car"
    if type(name) ~= "string" or name == "" then
        return say("vehicle has to be the name of a model")
    elseif not TYPES[kind] then
        return say("%s: type has to be car, boat, aircraft or heli", name)
    end
    local days = raw.days ~= nil and Things.whole(raw.days, 1, 3650) or nil
    if raw.days ~= nil and not days then
        return say("%s: days has to be a whole number from 1 to 3650", name)
    end
    return { kind = "vehicle", name = name, count = 1, days = days, type = kind, garage = type(raw.garage) == "string" and raw.garage or nil, label = type(raw.label) == "string" and raw.label or nil }
end

---@return table[]|nil nil when nothing is left of it
local function thingsOf(raw, say, customs)
    local out, raws = {}, raw
    if type(raw) == "table" and raw[1] == nil and next(raw) ~= nil then
        raws = { raw }
    end
    for i, entry in ipairs(type(raws) == "table" and raws or {}) do
        out[#out + 1] = thingOf(entry, function(text, ...)
            say(("give %d "):format(i) .. text, ...)
        end, customs)
    end
    if #out == 0 then
        return say("give has to name at least one thing, it is left out")
    end
    return out
end

--@ One list of rewards, by what they take
---@param need fun(raw: table, i: integer, say: fun(text: string, ...)): integer|nil, table|nil the slot and what else belongs to it
local function listOf(raw, what, say, customs, need)
    local out = { list = {}, bySlot = {} }
    if raw ~= nil and type(raw) ~= "table" then
        say("%s has to be a list", what)
        return out
    end
    for i, entry in ipairs(raw or {}) do
        local function here(text, ...)
            say(("%s %d: "):format(what, i) .. text, ...)
        end
        if type(entry) ~= "table" then
            here("has to look like { give = { item = \"food_bread\", count = 1 } }")
        else
            local slot, more = need(entry, i, here)
            local things = slot and thingsOf(entry.give, here, customs)
            if slot and out.bySlot[slot] then
                here("there is one that takes the same already, it is left out")
            elseif things then
                more = more or {}
                more.slot, more.things = slot, things
                more.label = type(entry.label) == "string" and entry.label or nil
                more.image = type(entry.image) == "string" and entry.image or nil
                out.list[#out.list + 1], out.bySlot[slot] = more, more
            end
        end
    end
    return out
end

local function todayNeed(raw, _, say)
    local minutes = Things.whole((tonumber(raw.hours) or 0) * 60 + (tonumber(raw.minutes) or 0), 1, 1440)
    if not minutes then
        return say("needs hours or minutes, a day at most")
    end
    return minutes, { premium = raw.premium == true or nil }
end

--@ Without days and hours the place in the list is the number of days
local function calendarNeed(raw, i, say)
    if raw.hours ~= nil then
        local hours = Things.whole(raw.hours, 1, 2208)
        if not hours then
            return say("hours has to be a whole number from 1 to 2208")
        end
        return Book.HOURS + hours, { hours = hours }
    end
    local days = Things.whole(raw.days == nil and i or raw.days, 1, 92)
    if not days then
        return say("days has to be a whole number from 1 to 92")
    end
    return days, { days = days }
end

local function streakNeed(raw, _, say)
    local days = Things.whole(raw.days, 1, 365)
    if not days then
        return say("days has to be a whole number from 1 to 365")
    end
    return days, { days = days }
end

local function bySlot(a, b)
    return a.slot < b.slot
end

---@param config table
---@param warn? fun(what: string, text: string)
---@return table book { features, clock, least, today, calendar = { [0], [1] }, streak }
function Book.new(config, warn)
    local self = {}
    local function sayer(what)
        return function(text, ...)
            if warn then
                warn(what, select("#", ...) > 0 and text:format(...) or text)
            end
        end
    end
    self.features = RewardFeatures.read(config.Features, sayer("Config.Features"))
    local features = self.features
    self.clock = RewardDays.new(config.Day, config.Round, sayer("config"))
    local customs = type(config.Customs) == "table" and config.Customs or {}

    local least = type(config.Day) == "table" and config.Day.least
    self.least = 60 * (least == nil and 0 or Things.whole(least, 0, 1440) or 0)
    if least ~= nil and not Things.whole(least, 0, 1440) then
        sayer("Config.Day")("least has to be a number of minutes from 0 to 1440, being there is enough until it is")
    end

    self.today = listOf(features.today and config.Today or nil, "Config.Today", sayer("rewards"), customs, todayNeed)
    table.sort(self.today.list, bySlot)

    local calendar = type(config.Calendar) == "table" and config.Calendar or {}
    self.calendar = {
        [Book.NORMAL] = listOf(features.calendar and calendar.normal or nil, "Config.Calendar.normal", sayer("rewards"), customs, calendarNeed),
        [Book.PREMIUM] = listOf(features.calendar and features.calendar.premium and calendar.premium or nil, "Config.Calendar.premium", sayer("rewards"), customs, calendarNeed),
    }

    local streak = type(config.Streak) == "table" and config.Streak or {}
    self.streak = listOf(features.streak and streak.steps or nil, "Config.Streak.steps", sayer("rewards"), customs, streakNeed)
    table.sort(self.streak.list, bySlot)
    self.streak.again = streak.again ~= false
    self.streak.forgive = streak.forgive == nil and 0 or Things.whole(streak.forgive, 0, 30)
    if not self.streak.forgive then
        sayer("Config.Streak")("forgive has to be a whole number from 0 to 30, no day is forgiven until it is")
        self.streak.forgive = 0
    end
    self.streak.length = #self.streak.list > 0 and self.streak.list[#self.streak.list].slot or 0

    --@ Whether anybody has to be asked for a pass at all
    self.premium = #self.calendar[Book.PREMIUM].list > 0
    for _, entry in ipairs(self.today.list) do
        self.premium = self.premium or entry.premium == true
    end

    --@ Every reward there is, for the start of the server
    ---@return table[] { { entry, what }, ... }
    function self.all()
        local out = {}
        for _, part in ipairs({ { self.today, "Config.Today" }, { self.calendar[0], "Config.Calendar.normal" }, { self.calendar[1], "Config.Calendar.premium" }, { self.streak, "Config.Streak" } }) do
            for _, entry in ipairs(part[1].list) do
                out[#out + 1] = { entry = entry, what = part[2] }
            end
        end
        return out
    end

    return self
end

return Book
