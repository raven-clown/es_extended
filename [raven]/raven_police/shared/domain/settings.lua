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

local function text(value, usual)
    return type(value) == "string" and value ~= "" and value or usual
end

--@ The groups and the charges. The number of a charge is its place in the list and travels, so one with a mistake keeps its place
local function charges(say, config)
    local groups, groupOf = {}, {}
    for n, entry in ipairs(tableOf(say, "Config.ChargeGroups", config.ChargeGroups)) do
        entry = tableOf(say, ("Config.ChargeGroups[%d]"):format(n), entry)
        if type(entry.id) == "string" and not groupOf[entry.id] then
            groups[#groups + 1] = { id = entry.id, label = text(entry.label, entry.id) }
            groupOf[entry.id] = #groups
        else
            say("Config.ChargeGroups[%d] needs an id of its own, it is left out", n)
        end
    end
    if #groups == 0 then
        groups[1] = { id = "all", label = "" }
    end
    local list, byCode = {}, {}
    for n, entry in ipairs(tableOf(say, "Config.Charges", config.Charges)) do
        local at = ("Config.Charges[%d]"):format(n)
        entry = tableOf(say, at, entry)
        local code = type(entry.code) == "string" and entry.code:find("^[^,%s]+$") and #entry.code <= 40 and entry.code or nil
        local charge = {
            code = code or "", label = text(entry.label, code or "?"), group = groupOf[entry.group] or #groups,
            fine = whole(say, at .. ".fine", entry.fine, 0, 0, 100000000), minutes = whole(say, at .. ".minutes", entry.minutes, 0, 0, 10000),
        }
        list[n] = charge
        if not code or byCode[code] then
            charge.off = true
            say(code and "%s: the code %s is there twice, the first one counts" or "%s needs a code of 40 letters at most, without a comma or a space", at, code)
        else
            byCode[code] = n
            if entry.group ~= nil and not groupOf[entry.group] then
                say("%s: there is no group %s, it is shown in the last one", at, tostring(entry.group))
            end
        end
    end
    return groups, list, byCode
end

local function charge(say, raw)
    raw = tableOf(say, "Config.Charge", raw)
    local change = tableOf(say, "Config.Charge.change", raw.change)
    return {
        distance = number(say, "Config.Charge.distance", raw.distance, 5, 1, 50), most = whole(say, "Config.Charge.most", raw.most, 5, 1, 10), cuffed = raw.cuffed == true,
        fine = whole(say, "Config.Charge.fine", raw.fine, 1000000, 0, 1000000000), again = whole(say, "Config.Charge.again", raw.again, 60, 0, 86400),
        change = {
            least = number(say, "Config.Charge.change.least", change.least, 50, 0, 100), most = number(say, "Config.Charge.change.most", change.most, 150, 100, 1000),
        },
        agency = text(raw.agency, "police"), minutes = tonumber(raw.minutes) or nil, cash = text(raw.cash, "money"), account = text(raw.account, nil),
    }
end

--@ A vector may refuse to be asked for a heading it does not have
local function heading(value)
    local ok, w = pcall(function()
        return value.w
    end)
    return ok and tonumber(w) or 0.0
end

---@return table|nil { x, y, z, w }
local function spot(value)
    local ok, out = pcall(function()
        return { x = tonumber(value.x), y = tonumber(value.y), z = tonumber(value.z) }
    end)
    if not ok or not out.x or not out.y or not out.z then
        return nil
    end
    out.w = heading(value)
    return out
end

Settings.spot = spot

--@ Where prisoners go, in their order
local function places(say, raw)
    local out, byId = {}, {}
    for id, entry in pairs(tableOf(say, "Config.Prisons", raw)) do
        local at = "Config.Prisons." .. tostring(id)
        entry = tableOf(say, at, entry)
        local inside, exit, center = spot(entry.inside), spot(entry.out), nil
        if type(id) ~= "string" or #id > 40 or not inside or not exit then
            say("%s needs a name of 40 letters at most, inside and out. It is left out", at)
        else
            center = entry.center and spot(entry.center) or inside
            if entry.center and center == inside then
                say("%s.center can not be read, inside is the center now", at)
            end
            local place = {
                id = id, label = text(entry.label, id), order = tonumber(entry.order) or 100, enable = entry.enable ~= false, inside = inside, out = exit, center = center,
                radius = number(say, at .. ".radius", entry.radius, 50, 5, 2000), most = whole(say, at .. ".most", entry.most, 0, 0, 100000),
            }
            if (inside.x - center.x) ^ 2 + (inside.y - center.y) ^ 2 > place.radius ^ 2 then
                say("%s: inside is not within radius of center, inside is the center now", at)
                place.center = inside
            end
            if (exit.x - place.center.x) ^ 2 + (exit.y - place.center.y) ^ 2 <= place.radius ^ 2 then
                say("%s: out is still inside of radius", at)
            end
            out[#out + 1] = place
        end
    end
    table.sort(out, function(a, b)
        if a.order ~= b.order then
            return a.order < b.order
        end
        return a.id < b.id
    end)
    for i, place in ipairs(out) do
        byId[place.id] = i
    end
    return out, byId
end

local function jail(say, raw)
    raw = tableOf(say, "Config.Jail", raw)
    local clothes = raw.clothes ~= false and tableOf(say, "Config.Jail.clothes", raw.clothes) or {}
    local least = whole(say, "Config.Jail.least", raw.least, 5, 1, 10000)
    return {
        least = least, most = whole(say, "Config.Jail.most", raw.most, math.max(least, 120), least, 100000), offline = one(say, "Config.Jail.offline", raw.offline, "stop", { "stop", "run" }),
        save = whole(say, "Config.Jail.save", raw.save, 60, 10, 600), revive = raw.revive ~= false and whole(say, "Config.Jail.revive", raw.revive, 15, 0, 600) or nil,
        reason = whole(say, "Config.Jail.reason", raw.reason, 3, 0, 50), bucket = whole(say, "Config.Jail.bucket", raw.bucket, 0, 0, 2147483647),
        clothes = { m = type(clothes.male) == "table" and clothes.male or nil, f = type(clothes.female) == "table" and clothes.female or nil },
    }
end

local function wanted(say, raw)
    raw = tableOf(say, "Config.Wanted", raw)
    local days = {}
    for _, value in ipairs(tableOf(say, "Config.Wanted.days", raw.days)) do
        local count = math.tointeger(tonumber(value))
        if count and count >= 0 and count <= 3650 and #days < 8 then
            days[#days + 1] = count
        else
            say("Config.Wanted.days: %s is no number of days", tostring(value))
        end
    end
    if #days == 0 then
        days = { 7 }
    end
    local usual = 1
    for i, count in ipairs(days) do
        usual = count == raw.usual and i or usual
    end
    return { reason = whole(say, "Config.Wanted.reason", raw.reason, 3, 0, 50), days = days, usual = usual, jailed = raw.jailed ~= false }
end

local function curfew(say, config)
    local raw = tableOf(say, "Config.Curfew", config.Curfew)
    local sizes = {}
    for _, value in ipairs(raw.sizes == nil and { 20, 40, 60, 80, 100, 150 } or tableOf(say, "Config.Curfew.sizes", raw.sizes)) do
        local meters = tonumber(value)
        if meters and meters >= 5 and meters <= 1000 and #sizes < 20 then
            sizes[#sizes + 1] = meters
        else
            say("Config.Curfew.sizes: %s is no radius from 5 to 1000 meters", tostring(value))
        end
    end
    if #sizes == 0 then
        sizes = { 60 }
    end
    local usual = nil
    for i, meters in ipairs(sizes) do
        usual = meters == raw.usual and i or usual
    end
    if not usual and raw.usual ~= nil then
        say("Config.Curfew.usual: %s is not one of the sizes, %s is used", tostring(raw.usual), tostring(sizes[1]))
    end
    usual = usual or 1
    local look, edge = tableOf(say, "Config.Curfew.map", raw.map), tableOf(say, "Config.Curfew.edge", raw.edge)
    local color, given = { 10, 175, 251, 70 }, tableOf(say, "Config.Curfew.edge.color", edge.color)
    for i = 1, 4 do
        color[i] = whole(say, ("Config.Curfew.edge.color[%d]"):format(i), given[i], color[i], 0, 255)
    end
    return {
        sizes = sizes, usual = usual, height = number(say, "Config.Curfew.height", raw.height, 80, 1, 5000), most = whole(say, "Config.Curfew.most", raw.most, 15, 1, 50),
        minutes = whole(say, "Config.Curfew.minutes", raw.minutes, 30, 1, 1440), warn = whole(say, "Config.Curfew.warn", raw.warn, 15, 0, 600),
        pause = whole(say, "Config.Curfew.pause", raw.pause, 10, 0, 3600),
        exempt = set(words(say, "Config.Curfew.exempt", raw.exempt, { "police" })), align = text(tableOf(say, "Config.Menu", config.Menu).align, "top-left"),
        map = {
            color = whole(say, "Config.Curfew.map.color", look.color, 17, 0, 85), alpha = whole(say, "Config.Curfew.map.alpha", look.alpha, 90, 0, 255),
            sprite = look.sprite ~= false and whole(say, "Config.Curfew.map.sprite", look.sprite, 60, 0, 2000) or nil, scale = number(say, "Config.Curfew.map.scale", look.scale, 0.8, 0.1, 3),
        },
        edge = { near = number(say, "Config.Curfew.edge.near", edge.near, 40, 5, 300), height = number(say, "Config.Curfew.edge.height", edge.height, 24, 1, 200), color = color },
    }
end

local function chase(say, raw)
    raw = tableOf(say, "Config.Chase", raw)
    return {
        seconds = whole(say, "Config.Chase.seconds", raw.seconds, 10, 1, 120), distance = number(say, "Config.Chase.distance", raw.distance, 20, 1, 200),
        pause = whole(say, "Config.Chase.pause", raw.pause, 30, 0, 3600),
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
    local groups, crimes, byCode = charges(say, config)
    local prisons, prisonOf = places(say, config.Prisons)
    local records = tableOf(say, "Config.Records", config.Records)
    return {
        groups = groups,
        charges = crimes,
        chargeOf = byCode,
        charge = charge(say, config.Charge),
        jail = jail(say, config.Jail),
        places = prisons,
        placeOf = prisonOf,
        records = { found = whole(say, "Config.Records.found", records.found, 30, 5, 60), page = whole(say, "Config.Records.page", records.page, 40, 20, 100) },
        wanted = wanted(say, config.Wanted),
        curfew = curfew(say, config),
        chase = chase(say, config.Chase),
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
