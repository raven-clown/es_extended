CouncilSettings = {}

--@ Reads the config once. What is wrong in it is said and replaced, so nothing that runs later has to look again

local Settings = CouncilSettings

Settings.RIGHTS = { "menu", "see", "give", "change", "cancel", "log" }
--@ The lines the menu knows, and the ones that come from raven_police
Settings.ENTRIES = { "card", "search", "escort", "curfew", "others", "service", "bill", "gangs", "agency" }
Settings.LENT = { card = true, search = true, escort = true, curfew = true }

local PLACE <const> = { label = true, arrive = true, center = true, radius = true, spots = true, spread = true, enable = true }

local function known(list)
    local out = {}
    for _, name in ipairs(list) do
        out[name] = true
    end
    return out
end

local KNOWN <const>, LINES <const> = known(Settings.RIGHTS), known(Settings.ENTRIES)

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
    local got = number(say, where, value, usual, least, most)
    return got and math.floor(got) or nil
end

local function tableOf(say, where, value)
    if value ~= nil and type(value) ~= "table" then
        say("%s has to be a table", where)
    end
    return type(value) == "table" and value or {}
end

local function text(value)
    return type(value) == "string" and value ~= "" and value or nil
end

--@ A place out of a vector or a table, nil when it is none
function Settings.spot(value)
    local kind = type(value)
    if kind ~= "table" and kind ~= "vector3" and kind ~= "vector4" and kind ~= "userdata" then
        return nil
    end
    local ok, x, y, z = pcall(function()
        return tonumber(value.x), tonumber(value.y), tonumber(value.z)
    end)
    if not ok or not x or not y or not z then
        return nil
    end
    local turned, w = pcall(function()
        return tonumber(value.w)
    end)
    return { x = x, y = y, z = z, w = turned and w or 0.0 }
end

--@ { [job] = { [right] = the lowest grade that has it } }
local function jobs(say, where, raw, into)
    for job, grades in pairs(tableOf(say, where, raw)) do
        local rights = {}
        for grade, list in pairs(tableOf(say, ("%s.%s"):format(where, tostring(job)), grades)) do
            local from = math.tointeger(tonumber(grade))
            if not from or type(list) ~= "table" then
                say("%s.%s: %s has to be a grade with a list of rights", where, tostring(job), tostring(grade))
            else
                for _, right in pairs(list) do
                    if not KNOWN[right] then
                        say("%s.%s does not know the right %s", where, tostring(job), tostring(right))
                    else
                        rights[right] = math.min(rights[right] or from, from)
                    end
                end
            end
        end
        if text(job) and next(rights) then
            into[job] = rights
        end
    end
end

local function distance(a, b)
    return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2)
end

local function place(say, name, raw)
    local at = "Config.Places." .. name
    raw = tableOf(say, at, raw)
    for field in pairs(raw) do
        if not PLACE[field] then
            say("%s does not know %s", at, tostring(field))
        end
    end
    local arrive, center = Settings.spot(raw.arrive), Settings.spot(raw.center) or Settings.spot(raw.arrive)
    if not arrive then
        say("%s has no arrive, it is left out", at)
        return nil
    end
    local out = {
        name = name, label = text(raw.label) or name, arrive = arrive, center = center, spots = {},
        radius = number(say, at .. ".radius", raw.radius, 150.0, 10, 5000), spread = number(say, at .. ".spread", raw.spread, 0.0, 0, 100),
    }
    for i, entry in ipairs(tableOf(say, at .. ".spots", raw.spots)) do
        local spot = Settings.spot(entry)
        if not spot then
            say("%s: the spot %d is no vec3", at, i)
        elseif distance(spot, center) + out.spread * math.sqrt(2) > out.radius then
            --@ Whoever works there would be brought back again and again
            say("%s: the spot %d is outside of the radius, it is left out", at, i)
        else
            out.spots[#out.spots + 1] = spot
        end
    end
    if distance(arrive, center) > out.radius then
        say("%s: arrive is outside of the radius, the place is left out", at)
        return nil
    elseif #out.spots < 2 then
        say("%s needs two spots or more, it is left out", at)
        return nil
    end
    return out
end

local function entries(say, raw)
    if raw == nil then
        raw = Settings.ENTRIES
    end
    local out, seen = {}, {}
    for _, name in ipairs(tableOf(say, "Config.Menu.entries", raw)) do
        if not LINES[name] then
            say("Config.Menu.entries does not know %s", tostring(name))
        elseif not seen[name] then
            seen[name] = true
            out[#out + 1] = name
        end
    end
    return out
end

---@param config table Config
---@param say fun(text: string, ...: any)
---@param police boolean the jobs of Config.Police count too
---@return table
function Settings.read(config, say, police)
    local out = { jobs = {}, places = {}, order = {} }

    if police then
        jobs(say, "Config.Police", config.Police, out.jobs)
        for _, rights in pairs(out.jobs) do
            rights.menu = nil
        end
    end
    jobs(say, "Config.Council", config.Council, out.jobs)
    out.duty = config.Duty ~= false

    local menu = tableOf(say, "Config.Menu", config.Menu)
    out.menu = { entries = entries(say, menu.entries), most = whole(say, "Config.Menu.most", menu.most, 60, 5, 200) }

    local history = tableOf(say, "Config.History", config.History)
    out.history = { days = history.days ~= false and whole(say, "Config.History.days", history.days, 90, 1, 36500) or nil, page = whole(say, "Config.History.page", history.page, 40, 10, 100) }

    local service = tableOf(say, "Config.Service", config.Service)
    local reason = tableOf(say, "Config.Service.reason", service.reason)
    out.service = {
        most = whole(say, "Config.Service.most", service.most, 100, 1, 1000), near = number(say, "Config.Service.near", service.near, 10, 1, 200), down = service.down == true,
    }
    out.service.least = whole(say, "Config.Service.least", service.least, 1, 1, out.service.most)
    out.service.usual = whole(say, "Config.Service.usual", service.usual, math.max(out.service.least, math.min(20, out.service.most)), out.service.least, out.service.most)
    out.service.reason = { least = whole(say, "Config.Service.reason.least", reason.least, 3, 1, 100) }
    out.service.reason.most = whole(say, "Config.Service.reason.most", reason.most, math.max(80, out.service.reason.least), out.service.reason.least, 200)

    local work = tableOf(say, "Config.Work", config.Work)
    out.work = {
        ms = math.floor(number(say, "Config.Work.seconds", work.seconds, 5, 1, 120) * 1000), reach = number(say, "Config.Work.reach", work.reach, 1.8, 0.5, 20),
        slack = number(say, "Config.Work.slack", work.slack, 1.5, 0, 20), apart = number(say, "Config.Work.apart", work.apart, 15, 0, 1000),
        fastest = number(say, "Config.Work.fastest", work.fastest, 10, 1, 1000),
        another = work.another ~= false and whole(say, "Config.Work.another", work.another, 120, 20, 3600) * 1000 or nil,
        key = text(work.key) or "E", anim = type(work.anim) == "table" and work.anim or nil, props = {},
        marker = type(work.marker) == "table" and work.marker or nil, blip = type(work.blip) == "table" and work.blip or {},
    }
    for _, model in ipairs(tableOf(say, "Config.Work.props", work.props)) do
        out.work.props[#out.work.props + 1] = model
    end

    local watch = tableOf(say, "Config.Watch", config.Watch)
    out.watch = {
        every = math.floor(number(say, "Config.Watch.every", watch.every, 2, 1, 30) * 1000), join = whole(say, "Config.Watch.join", watch.join, 20, 0, 600) * 1000,
        settle = whole(say, "Config.Watch.settle", watch.settle, 8, 2, 120) * 1000, strikes = whole(say, "Config.Watch.strikes", watch.strikes, 6, 2, 1000),
    }

    for name, raw in pairs(tableOf(say, "Config.Places", config.Places)) do
        if not text(name) then
            say("a place in Config.Places has no name")
        elseif type(raw) ~= "table" or raw.enable ~= false then
            out.places[name] = place(say, name, raw)
        end
    end
    for name in pairs(out.places) do
        out.order[#out.order + 1] = name
    end
    --@ Plain byte order: a place travels as its number, so server and client have to agree whatever language their machines have
    table.sort(out.order, function(a, b)
        for i = 1, math.min(#a, #b) do
            local x, y = a:byte(i), b:byte(i)
            if x ~= y then
                return x < y
            end
        end
        return #a < #b
    end)
    if #out.order == 0 then
        say("there is no place in Config.Places, nobody can get community service")
    end
    return out
end

return Settings
