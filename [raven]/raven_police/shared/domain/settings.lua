PoliceSettings = {}

--@ Reads the config once. What is wrong in it is said and replaced, so nothing that runs later has to look again

local Settings, Rights, Wire = PoliceSettings, PoliceRights, PoliceWire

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

--@ The words of a list, whatever else is in it is said
local function words(say, where, value, usual)
    if value == nil then
        return usual
    end
    local out = {}
    for _, entry in ipairs(tableOf(say, where, value)) do
        if type(entry) == "string" and entry ~= "" then
            out[#out + 1] = entry
        else
            say("%s: %s is no name", where, tostring(entry))
        end
    end
    return out
end

local function set(list)
    local out = {}
    for _, entry in ipairs(list) do
        out[entry] = true
    end
    return out
end

local function one(say, where, value, usual, choices)
    for _, entry in ipairs(choices) do
        if value == entry then
            return entry
        end
    end
    if value ~= nil then
        say("%s has to be one of these: %s. \"%s\" is used", where, table.concat(choices, ", "), usual)
    end
    return usual
end

local function anim(say, where, value)
    if value == nil or value == false then
        return nil
    end
    if type(value) == "table" and (type(value.dict) == "string" and type(value.clip) == "string" or type(value.scenario) == "string") then
        return { dict = value.dict, clip = value.clip, flag = math.tointeger(value.flag) or 49, scenario = value.scenario }
    end
    say("%s needs dict and clip, or a scenario. There is no animation", where)
    return nil
end

local function cuffs(say, raw)
    raw = tableOf(say, "Config.Cuffs", raw)
    local function at(name, usual, least, most)
        return number(say, "Config.Cuffs." .. name, raw[name], usual, least, most)
    end
    local needs, wants = tableOf(say, "Config.Cuffs.needs", raw.needs), {}
    for name in pairs(needs) do
        if name ~= "hands" and name ~= "fallen" and name ~= "stunned" then
            say("Config.Cuffs.needs does not know %s", tostring(name))
        end
    end
    for _, name in ipairs({ "hands", "fallen", "stunned" }) do
        wants[name] = needs[name] ~= false
    end
    local controls = {}
    for _, control in ipairs(tableOf(say, "Config.Cuffs.controls", raw.controls)) do
        controls[#controls + 1] = math.tointeger(control)
    end
    return {
        distance = at("distance", 1.5, 0.5, 10), on = at("on", 3, 0, 60), off = at("off", 2, 0, 60), stun = at("stun", 10, 1, 120), rejoin = at("rejoin", 10, 0, 1440), free = at("free", 0, 0, 1440),
        needs = wants, controls = controls, block = words(say, "Config.Cuffs.block", raw.block, {}),
        idle = anim(say, "Config.Cuffs.idle", raw.idle), officer = anim(say, "Config.Cuffs.officer", raw.officer), suspect = anim(say, "Config.Cuffs.suspect", raw.suspect),
        release = anim(say, "Config.Cuffs.release", raw.release),
    }
end

local function kinds(say, raw)
    local out, byId = {}, {}
    if type(raw) ~= "table" then
        say("Config.Kinds has to be a list, nothing can be reported until it is")
        return out, byId
    end
    for n, entry in ipairs(raw) do
        local at = ("Config.Kinds[%d]"):format(n)
        entry = tableOf(say, at, entry)
        local id = type(entry.id) == "string" and #entry.id <= 40 and entry.id ~= "" and entry.id or nil
        --@ The number of a kind is its place in the list and travels, so one with a mistake keeps its place
        local kind = {
            index = n, id = id or "", label = type(entry.label) == "string" and entry.label or id or "?",
            blur = number(say, at .. ".blur", entry.blur, 0, 0, 1000), again = whole(say, at .. ".again", entry.again, 0, 0, 86400),
            service = type(entry.service) == "string" and entry.service or nil,
        }
        out[n] = kind
        if not id then
            say("%s needs an id of 40 letters at most", at)
        elseif byId[id] then
            say("%s: the id %s is there twice, the first one counts", at, id)
        else
            byId[id] = kind
        end
    end
    return out, byId
end

local function picture(say, raw)
    if raw == nil or raw == false then
        return nil
    end
    local edges = {}
    for _, name in ipairs({ "west", "east", "north", "south" }) do
        edges[name] = type(raw) == "table" and tonumber(raw[name]) or nil
    end
    if type(raw) == "table" and type(raw.url) == "string" and edges.west and edges.east and edges.north and edges.south and edges.west < edges.east and edges.south < edges.north then
        edges.url = raw.url
        return edges
    end
    say("Config.Board.picture needs a url, west, east, north and south, the drawn map is used")
    return nil
end

local function board(say, raw)
    raw = tableOf(say, "Config.Board", raw)
    local function at(name, usual, least, most)
        return whole(say, "Config.Board." .. name, raw[name], usual, least, most)
    end
    local merge, results = tableOf(say, "Config.Board.merge", raw.merge), {}
    local given = raw.results
    if given ~= nil and type(given) ~= "table" then
        say("Config.Board.results has to be a table, all of them can be chosen")
        given = nil
    end
    for name in pairs(given or {}) do
        if (Wire.END[name] or Wire.CHOSEN + 1) > Wire.CHOSEN then
            say("Config.Board.results does not know %s", tostring(name))
        end
    end
    --@ { [number of Wire.ENDS] = whether it counts }
    for i = 1, Wire.CHOSEN do
        local name = Wire.ENDS[i]
        if not given then
            results[i] = name ~= "false"
        elseif given[name] ~= nil then
            results[i] = given[name] == true
        end
    end
    if next(results) == nil then
        say("Config.Board.results is empty, a case could never be closed. \"nobody\" can be chosen")
        results[Wire.END.nobody] = true
    end
    return {
        open = at("open", 5, 1, 1440), taken = at("taken", 30, 1, 1440), officers = at("officers", 6, 1, 32), most = at("most", 60, 1, 200), arrive = at("arrive", 80, 5, 1000),
        again = at("again", 10, 0, 1440), every = at("every", 2, 1, 60), latest = at("latest", 5, 0, 10), results = results, picture = picture(say, raw.picture),
        merge = {
            meters = number(say, "Config.Board.merge.meters", merge.meters, 60, 0, 1000), seconds = whole(say, "Config.Board.merge.seconds", merge.seconds, 60, 0, 3600),
        },
    }
end

---@param config table Config
---@param say fun(text: string, ...: any)
---@return table
function Settings.read(config, say)
    local card, alerts = tableOf(say, "Config.Card", config.Card), tableOf(say, "Config.Alerts", config.Alerts)
    local escort, seats, impound = tableOf(say, "Config.Escort", config.Escort), tableOf(say, "Config.Seats", config.Seats), tableOf(say, "Config.Impound", config.Impound)
    local history, menu = tableOf(say, "Config.History", config.History), tableOf(say, "Config.Menu", config.Menu)
    local list, byId = kinds(say, config.Kinds)
    return {
        jobs = Rights.read(config.Jobs, say),
        duty = config.Duty ~= false,
        report = number(say, "Config.Report", config.Report, 40, 0, 100000),
        scale = number(say, "Config.Scale", config.Scale, 1, 0.7, 1.5),
        menu = set(words(say, "Config.Menu.jobs", menu.jobs, { "police" })),
        cuffs = cuffs(say, config.Cuffs),
        card = {
            distance = number(say, "Config.Card.distance", card.distance, 3, 0.5, 50), seconds = whole(say, "Config.Card.seconds", card.seconds, 15, 2, 600),
            far = number(say, "Config.Card.far", card.far, 6, 1, 500), place = one(say, "Config.Card.place", card.place, "right", { "left", "center", "right" }),
            bottom = number(say, "Config.Card.bottom", card.bottom, 6, 0, 70), jobless = set(words(say, "Config.Card.jobless", card.jobless, { "unemployed" })),
            groups = words(say, "Config.Card.groups", card.groups, { "gang", "family" }),
        },
        escort = { distance = number(say, "Config.Escort.distance", escort.distance, 2, 0.5, 20), pose = type(escort.pose) == "string" and escort.pose or "escort" },
        seats = {
            distance = number(say, "Config.Seats.distance", seats.distance, 4, 1, 20), near = number(say, "Config.Seats.near", seats.near, 3, 0.5, 20), front = seats.front ~= false,
        },
        search = { distance = number(say, "Config.Search.distance", tableOf(say, "Config.Search", config.Search).distance, 2, 0.5, 20) },
        owner = { distance = number(say, "Config.Owner.distance", tableOf(say, "Config.Owner", config.Owner).distance, 6, 1, 50) },
        impound = {
            distance = number(say, "Config.Impound.distance", impound.distance, 4, 1, 20), seconds = number(say, "Config.Impound.seconds", impound.seconds, 10, 0, 120),
            empty = impound.empty ~= false, reason = type(impound.reason) == "string" and impound.reason or "police", anim = anim(say, "Config.Impound.anim", impound.anim),
        },
        board = board(say, config.Board),
        kinds = list,
        kindOf = byId,
        alerts = {
            seconds = whole(say, "Config.Alerts.seconds", alerts.seconds, 20, 3, 600), most = whole(say, "Config.Alerts.most", alerts.most, 4, 1, 9),
            side = one(say, "Config.Alerts.side", alerts.side, "right", { "left", "right" }), top = number(say, "Config.Alerts.top", alerts.top, 8, 0, 80), sound = alerts.sound ~= false,
        },
        history = { days = number(say, "Config.History.days", history.days, 90, 0, 36500), page = whole(say, "Config.History.page", history.page, 40, 20, 100) },
    }
end

return Settings
