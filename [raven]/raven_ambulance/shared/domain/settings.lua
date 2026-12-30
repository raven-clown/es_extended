MedicSettings = {}

--@ Reads the config once. What is wrong in it is said and replaced, so nothing that runs later has to look again

local Settings = MedicSettings

local function number(say, where, value, usual, least, most)
    local got = tonumber(value)
    if got and got == got and got >= least and got <= most then
        return got
    end
    if value ~= nil then
        say("%s has to be a number from %s to %s, %s is used", where, least, most, tostring(usual))
    end
    return usual
end

local function whole(say, where, value, usual, least, most)
    return math.floor(number(say, where, value, usual, least, most))
end

local function tableOf(say, where, value)
    if value ~= nil and type(value) ~= "table" then
        say("%s has to be a table", where)
    end
    return type(value) == "table" and value or {}
end

--@ { [name] = percent }
local function statuses(say, where, value)
    local out = {}
    for name, percent in pairs(tableOf(say, where, value)) do
        out[name] = number(say, ("%s.%s"):format(where, tostring(name)), percent, 0, 0, 100)
    end
    return out
end

local MONEY_MOST <const> = 100000000

local function treatment(say, name, raw)
    local at = "Config.Treatments." .. name
    raw = tableOf(say, at, raw)
    local usual = name == "revive" and 20 or name == "group" and 20 or 100
    if raw.item ~= nil and raw.item ~= false and type(raw.item) ~= "string" then
        say("%s.item has to be the name of an item or false", at)
    end
    return {
        name = name,
        item = type(raw.item) == "string" and raw.item ~= "" and raw.item or nil,
        count = whole(say, at .. ".count", raw.count, 1, 1, 1000),
        seconds = number(say, at .. ".seconds", raw.seconds, 5, 0, 120),
        distance = number(say, at .. ".distance", raw.distance, 2.0, 0.5, 50),
        health = number(say, at .. ".health", raw.health, usual, 1, 100),
        price = whole(say, at .. ".price", raw.price, 0, 0, MONEY_MOST),
        most = whole(say, at .. ".most", raw.most, 10, 1, 32),
        status = statuses(say, at .. ".status", raw.status),
        anim = type(raw.anim) == "table" and raw.anim or nil,
    }
end

local function call(say, name, raw)
    local at = "Config.Calls." .. name
    raw = tableOf(say, at, raw)
    return {
        cooldown = whole(say, at .. ".cooldown", raw.cooldown, 180, 0, 86400),
        item = type(raw.item) == "string" and raw.item ~= "" and raw.item or nil,
        types = type(raw.types) == "table" and raw.types or {},
        blip = type(raw.blip) == "table" and raw.blip or nil,
        seconds = whole(say, at .. ".seconds", raw.seconds, 300, 5, 86400),
    }
end

local function dispatch(say, raw)
    raw = tableOf(say, "Config.Dispatch", raw)
    local function at(name, usual, least, most)
        return whole(say, "Config.Dispatch." .. name, raw[name], usual, least, most)
    end
    local out = {
        pick = "turn", answer = at("answer", 15, 3, 300), again = at("again", 30, 0, 3600), join = raw.join == true, list = raw.list ~= false,
        stall = at("stall", 180, 10, 86400), still = at("still", 10, 1, 1000), arrive = at("arrive", 15, 1, 500), near = at("near", 50, 0, 1000), most = at("most", 4, 1, 20),
        lead = at("lead", 2, 0, 1000), every = at("every", 2, 1, 60),
    }
    for _, how in ipairs(MedicQueue.HOWS) do
        if raw.pick == how then
            out.pick = how
        end
    end
    if raw.pick ~= nil and raw.pick ~= out.pick then
        say("Config.Dispatch.pick is \"turn\", \"nearest\", \"zone\" or \"manual\", \"turn\" is used")
    end
    local cards = tableOf(say, "Config.Dispatch.place", raw.place)
    out.side, out.top = cards.side == "right" and "right" or "left", number(say, "Config.Dispatch.place.top", cards.top, 34, 0, 90)
    local picture = raw.picture
    if picture ~= nil and picture ~= false then
        local edges = {}
        for _, name in ipairs({ "west", "east", "north", "south" }) do
            edges[name] = type(picture) == "table" and tonumber(picture[name]) or nil
        end
        if type(picture) == "table" and type(picture.url) == "string" and edges.west and edges.east and edges.north and edges.south and edges.west < edges.east and edges.south < edges.north then
            edges.url = picture.url
            out.picture = edges
        else
            say("Config.Dispatch.picture needs a url, west, east, north and south, the drawn map is used")
        end
    end
    return out
end

---@param config table Config
---@param place fun(value: any): table|nil MedicMode.place
---@param say fun(text: string, ...: any)
---@return table
function Settings.read(config, place, say)
    local out = {}

    local medics = tableOf(say, "Config.Medics", config.Medics)
    out.jobs = {}
    for job, grade in pairs(tableOf(say, "Config.Medics.jobs", medics.jobs)) do
        out.jobs[job] = whole(say, ("Config.Medics.jobs.%s"):format(tostring(job)), grade, 0, 0, 1000)
    end

    local wait = tableOf(say, "Config.Wait", config.Wait)
    out.wait = {
        need = whole(say, "Config.Medics.need", medics.need, 3, 1, 1000),
        few = whole(say, "Config.Wait.few", wait.few, 180, 1, 86400),
        full = whole(say, "Config.Wait.full", wait.full, 2700, 1, 86400),
        shorter = wait.shorter ~= false, away = wait.away == true, agencies = {},
    }
    for job, seconds in pairs(tableOf(say, "Config.Wait.agencies", wait.agencies)) do
        out.wait.agencies[job] = whole(say, ("Config.Wait.agencies.%s"):format(tostring(job)), seconds, 300, 1, 86400)
    end

    local death = tableOf(say, "Config.Death", config.Death)
    out.death = {
        scan = number(say, "Config.Death.scan", death.scan, 5, 0, 600),
        health = number(say, "Config.Death.health", death.health, 0, 0, 150),
        accept = death.others == "accept",
    }
    if death.others ~= nil and death.others ~= "accept" and death.others ~= "down" then
        say("Config.Death.others is \"down\" or \"accept\", \"down\" is used")
    end

    local expire = tableOf(say, "Config.Expire", config.Expire)
    out.expire = {
        hospital = expire.at == "hospital",
        health = number(say, "Config.Expire.health", expire.health, 20, 1, 100),
        fee = whole(say, "Config.Expire.fee", expire.fee, 0, 0, MONEY_MOST),
        least = statuses(say, "Config.Expire.least", expire.least),
    }

    local giveup = tableOf(say, "Config.GiveUp", config.GiveUp)
    out.giveup = {
        after = whole(say, "Config.GiveUp.after", giveup.after, 180, 0, 86400),
        hold = number(say, "Config.GiveUp.hold", giveup.hold, 3, 0, 10),
        fee = whole(say, "Config.GiveUp.fee", giveup.fee, 3000, 0, MONEY_MOST),
        health = number(say, "Config.GiveUp.health", giveup.health, 60, 1, 100),
        least = statuses(say, "Config.GiveUp.least", giveup.least),
    }

    local events = tableOf(say, "Config.Events", config.Events)
    out.events = {
        health = number(say, "Config.Events.health", events.health, 100, 1, 100),
        leave = number(say, "Config.Events.leave", events.leave, 60, 1, 100),
        ask = whole(say, "Config.Events.ask", events.ask, 10, 0, 3600),
    }

    out.hospitals = {}
    for i, entry in ipairs(tableOf(say, "Config.Hospitals", config.Hospitals)) do
        local coords = type(entry) == "table" and place(entry.coords)
        if coords then
            coords.name = entry.name
            out.hospitals[#out.hospitals + 1] = coords
        else
            say("the hospital %d has no coords", i)
        end
    end

    out.prices = {}
    for i, entry in ipairs(tableOf(say, "Config.Prices", config.Prices)) do
        entry = type(entry) == "table" and entry or {}
        out.prices[i] = { label = type(entry.label) == "string" and entry.label or ("%d"):format(i), price = whole(say, ("the price %d"):format(i), entry.price, 0, 0, MONEY_MOST), always = entry.always == true }
    end
    if #out.prices == 0 then
        out.prices[1] = { label = "", price = 0 }
    end

    local treatments = tableOf(say, "Config.Treatments", config.Treatments)
    out.treatments = {}
    for _, name in ipairs({ "revive", "group", "heal", "saline" }) do
        out.treatments[name] = treatment(say, name, treatments[name])
    end

    local reach = tableOf(say, "Config.Reach", config.Reach)
    out.reach = {
        card = number(say, "Config.Reach.card", reach.card, 3.0, 0.5, 50),
        carry = number(say, "Config.Reach.carry", reach.carry, 4.0, 0.5, 50),
    }

    local gather = tableOf(say, "Config.Gather", config.Gather)
    out.gather = {
        distances = {}, cooldown = whole(say, "Config.Gather.cooldown", gather.cooldown, 20, 0, 3600), most = whole(say, "Config.Gather.most", gather.most, 20, 1, 64),
    }
    for i, meters in ipairs(tableOf(say, "Config.Gather.distances", gather.distances)) do
        out.gather.distances[i] = number(say, ("Config.Gather.distances %d"):format(i), meters, 5, 1, 100)
    end

    out.again = whole(say, "Config.Cases.again", tableOf(say, "Config.Cases", config.Cases).again, 10, 0, 10080) * 60

    local calls = tableOf(say, "Config.Calls", config.Calls)
    out.calls = {}
    for _, name in ipairs({ "medic", "gang", "team" }) do
        out.calls[name] = call(say, name, calls[name])
    end
    local phone = tableOf(say, "Config.Calls.phone", calls.phone)
    out.calls.phone = {
        service = type(phone.service) == "string" and phone.service ~= "" and phone.service or phone.service == nil and "ambulance" or nil,
        seconds = whole(say, "Config.Calls.phone.minutes", phone.minutes, 30, 1, 1440) * 60,
    }

    local desk = tableOf(say, "Config.Desk", config.Desk)
    out.desk = {
        price = whole(say, "Config.Desk.price", desk.price, 700, 0, MONEY_MOST),
        seconds = number(say, "Config.Desk.seconds", desk.seconds, 5, 0, 120),
        health = number(say, "Config.Desk.health", desk.health, 100, 1, 100),
        points = {},
    }
    for i, entry in ipairs(tableOf(say, "Config.Desk.points", desk.points)) do
        local coords = type(entry) == "table" and place(entry.coords)
        if coords then
            coords.radius = number(say, ("the radius of desk %d"):format(i), entry.radius, 1.5, 0.5, 20)
            out.desk.points[#out.desk.points + 1] = coords
        else
            say("the desk %d has no coords", i)
        end
    end

    local money = tableOf(say, "Config.Money", config.Money)
    out.money = {
        cash = type(money.cash) == "string" and money.cash or "money",
        agency = type(money.agency) == "string" and money.agency or "ambulance",
        account = type(money.account) == "string" and money.account ~= "" and money.account or nil,
        minutes = money.minutes ~= nil and whole(say, "Config.Money.minutes", money.minutes, 30, 0, 43200) or nil,
    }

    out.zones = MedicZones.read(config.Zones, say, function(where, value)
        return whole(say, where, value, 0, 0, MONEY_MOST)
    end)
    out.dispatch = dispatch(say, config.Dispatch)
    out.page = whole(say, "Config.History.page", tableOf(say, "Config.History", config.History).page, 40, 20, 100)
    out.idle = whole(say, "Config.Stats.idle", tableOf(say, "Config.Stats", config.Stats).idle, 10, 0, 1440) * 60
    out.edit = whole(say, "Config.Blacklist.edit", tableOf(say, "Config.Blacklist", config.Blacklist).edit, 2, 0, 1000)
    local calm = tableOf(say, "Config.Calm", config.Calm)
    out.calm = {
        count = whole(say, "Config.Calm.count", calm.count, 3, 1, 100),
        within = whole(say, "Config.Calm.within", calm.within, 60, 1, 10080) * 60,
        pause = whole(say, "Config.Calm.pause", calm.pause, 30, 1, 10080) * 60,
    }

    out.slack = number(say, "Config.DistanceSlack", config.DistanceSlack, 1.5, 0, 20)
    return out
end

---@param job string|nil
---@return boolean
function Settings.isMedic(settings, job, grade, duty)
    local least = job and settings.jobs[job]
    return least ~= nil and duty == true and (tonumber(grade) or 0) >= least
end

--@ The hospital closest to a place
---@param at table { x, y }
---@return table|nil
function Settings.hospital(settings, at)
    local best, bestGap = nil, nil
    for _, entry in ipairs(settings.hospitals) do
        local dx, dy = entry.x - at.x, entry.y - at.y
        local gap = dx * dx + dy * dy
        if not bestGap or gap < bestGap then
            best, bestGap = entry, gap
        end
    end
    return best
end

return Settings
