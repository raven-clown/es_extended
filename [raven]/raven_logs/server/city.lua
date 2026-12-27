City = {}

--@ The page of a player: gang, job, phone, police, money and vehicles. A reader only gets the parts their role has, see config.city.lua

local cfg <const> = type(Config.City) == "table" and Config.City or {}
local sources <const> = Config.CityParts or {}

local function between(value, least, most, usual)
    return math.max(least, math.min(most, math.tointeger(tonumber(value)) or usual))
end

local ROWS <const> = between(cfg.Rows, 5, 200, 50)
local PAGE <const> = between(cfg.PageSize, 10, 100, 50)
local AGAIN <const> = between(cfg.ReadAgain, 0, 86400, 600)
local KINDS <const> = type(cfg.JobEvents) == "table" and cfg.JobEvents or {}
local LINE <const> = type(cfg.ReadLog) == "table" and cfg.ReadLog or {}
local NUMBER <const> = "phone:number_changed"

City.enabled = cfg.Enabled ~= false and Config.City ~= nil

local jobEvents, everyJob = {}, { "job:new", "job:grade" }
for event in pairs(KINDS) do
    jobEvents[#jobEvents + 1] = event
end
table.sort(jobEvents)
table.move(jobEvents, 1, #jobEvents, 3, everyJob)

--@ A part whose running() fails is off, and that is said once
local said = {}
local function runs(part)
    local source = sources[part]
    local ok, answer = pcall(function()
        return source ~= nil and source.running()
    end)
    if not ok and not said[part] then
        said[part] = true
        Console.warning("city", "%s is not on the page of a player: %s", part, tostring(answer))
    end
    return ok and answer == true
end

--@ The parts somebody sees at the moment
---@return table<string, boolean>
function City.may(reader)
    local out = {}
    for _, part in ipairs(LogAccess.PARTS) do
        out[part] = City.enabled and reader.may[part] and runs(part) or nil
    end
    return out
end

---@return table|nil who { identifier, src, name, license }, nil for a character nobody ever saw
local function whoIs(char)
    if type(char) ~= "string" or char == "" or #char > 64 then
        return nil
    end
    local row = (Config.DatabaseQuery(LogHistorySql.characterOwner(char)) or {})[1]
    return row and { identifier = char, src = People.online(char), name = row.char_name, license = row.license } or nil
end

local function logs(identifier, did, got, limit)
    local rows = Config.DatabaseQuery(LogHistorySql.told(identifier, did, got, limit)) or {}
    for i = 1, #rows do
        rows[i] = LogSql.entry(rows[i], json.decode)
        rows[i].at = LogId.time(rows[i].id)
    end
    return rows
end

local function field(fields, name)
    for _, one in ipairs(type(fields) == "table" and fields or {}) do
        if one.name == name then
            return one.value
        end
    end
end

local function careerOf(who)
    local changes, told = {}, {}
    for _, log in ipairs(logs(who.identifier, everyJob, jobEvents, ROWS * 2)) do
        local data = type(log.data) == "table" and log.data or {}
        local kind, target = KINDS[log.event], log.target and log.target.identifier
        if not kind then
            changes[#changes + 1] = { at = log.at, moved = log.event == "job:new", job = data.job, grade = data.grade, before = data.before, gradeBefore = data.gradeBefore }
        elseif target == who.identifier or not target and (data.member == nil or data.member == who.identifier) then
            local by = log.actor
            local own = not by or by.identifier == who.identifier
            local job = data.agency
            for _, ref in ipairs(job == nil and log.refs or {}) do
                job = job or ref:match("^job:(.+)$")
            end
            told[#told + 1] = {
                at = log.at, kind = kind, job = job, grade = data.grade, name = not own and (by.char or by.name or by.identifier or by.license) or nil,
                identifier = not own and by.identifier or nil, reason = data.reason or field(log.fields, "Reason"),
            }
        end
    end
    local rows = LogCareer.read(changes, told)
    for i = #rows, ROWS + 1, -1 do
        rows[i] = nil
    end
    return rows
end

local function labels(now, rows)
    local names, seen = {}, {}
    local function add(name)
        if type(name) == "string" and not seen[name] then
            seen[name], names[#names + 1] = true, name
        end
    end
    add(now and now.job)
    for _, row in ipairs(rows) do
        add(row.job)
        add(row.before)
    end
    local out = {}
    if #names == 0 then
        return out
    end
    local jobs, grades = Config.DatabaseCityJobNames(names)
    for _, job in ipairs(jobs) do
        out[job.name] = { label = job.label, grades = {} }
    end
    for _, grade in ipairs(grades) do
        if out[grade.job] then
            out[grade.job].grades[tostring(grade.grade)] = grade.label
        end
    end
    return out
end

local function dutyOf(who, source)
    local out, now = {}, os.time()
    for _, days in ipairs(type(cfg.DutyDays) == "table" and cfg.DutyDays or {}) do
        local span = between(days, 1, 3650, 7)
        local seconds = source.duty and source.duty(who, now - span * 86400, now)
        if seconds then
            out[#out + 1] = { days = span, seconds = seconds }
        end
    end
    return out
end

local read <const> = {
    job = function(who, source)
        local now = source.now and source.now(who) or Config.DatabaseCityJob(who.identifier)
        local rows = careerOf(who)
        return { now = now, rows = rows, names = labels(now, rows), duty = dutyOf(who, source) }
    end,
    phone = function(who, source)
        local out = source.read(who)
        out.before = {}
        for i, log in ipairs(logs(who.identifier, { NUMBER }, {}, ROWS)) do
            local data = type(log.data) == "table" and log.data or {}
            out.before[i] = { at = log.at, number = data.before, after = data.after }
        end
        for i = #(out.people or {}), ROWS + 1, -1 do
            out.people[i] = nil
        end
        return out
    end,
    money = function(who, source)
        local out = source.read(who)
        out.open = out.bills and #out.bills or nil
        for i = #(out.bills or {}), ROWS + 1, -1 do
            out.bills[i] = nil
        end
        return out
    end,
    vehicles = function(who, source)
        local out, vids = source.read(who), {}
        for _, car in ipairs(out.list) do
            vids[#vids + 1] = car.vid
        end
        local names = {}
        for _, row in ipairs(#vids > 0 and Config.DatabaseQuery(LogHistorySql.modelNames(vids)) or {}) do
            names[tostring(row.vid)] = row.model
        end
        for _, car in ipairs(out.list) do
            car.modelName = car.vid and names[car.vid] or nil
        end
        table.sort(out.list, function(a, b)
            return tostring(a.plate) < tostring(b.plate)
        end)
        out.count = #out.list
        for i = #out.list, ROWS + 1, -1 do
            out.list[i] = nil
        end
        return out
    end,
}

--@ Lists that have pages of their own are not in here
local LATER <const> = { calls = true, messages = true }

---@return table|nil { char, parts = { gang = { ... }, ... }, failed = { names of parts that could not be read } }
function City.view(reader, f)
    local who = whoIs(f.char)
    if not who then
        return nil
    end
    local out = { char = who.identifier, parts = {}, failed = {} }
    for part in pairs(City.may(reader)) do
        if not LATER[part] then
            local source = sources[part]
            local ok, answer = pcall(read[part] or source.read, who, source)
            if ok then
                out.parts[part] = answer
            else
                out.failed[#out.failed + 1] = part
                Console.error("city", "%s of %s: %s", part, who.identifier, tostring(answer))
            end
        end
    end
    table.sort(out.failed)
    return out
end

local function options(f)
    return { before = math.tointeger(tonumber(f.before)), count = PAGE }
end

---@return table|nil { rows }
function City.calls(reader, f)
    local who = City.may(reader).calls and whoIs(f.char)
    if not who then
        return nil
    end
    local rows = sources.calls.read(who, options(f))
    return { rows = rows, more = #rows >= PAGE }
end

---@return table|nil { rows }
function City.chats(reader, f)
    local who = City.may(reader).messages and whoIs(f.char)
    return who and { rows = sources.messages.list(who) } or nil
end

local opened, swept = {}, 0

--@ Without the journal a log is safe once it is in SQL, which takes about Config.FlushInterval
local function stored(id)
    for _ = 1, 20 do
        Wait(250)
        if #(Config.DatabaseLogsById({ id }) or {}) > 0 then
            return true
        end
    end
    return false
end

--@ Who read which chat is written down before anything of it is shown
---@return boolean
local function noted(reader, who, chat, name)
    local now, key = os.time(), ("%s|%s|%s"):format(reader.name, who.identifier, chat)
    if now > swept + AGAIN then
        for other, at in pairs(opened) do
            if now - at >= AGAIN then
                opened[other] = nil
            end
        end
        swept = now
    end
    if opened[key] and now - opened[key] < AGAIN then
        return true
    end
    local id, onDisk = Logs.write({
        category = LINE.category or "admin",
        event = "logs:chat_read",
        title = LINE.title or "Chat read",
        message = (LINE.text or "%s, %s, %s"):format(reader.name, name or chat, who.name or who.identifier),
        actor = { name = reader.name },
        target = { identifier = who.identifier, char = who.name, license = who.license },
        refs = { "chat:" .. chat },
        data = { reader = reader.name, chat = chat },
        coalesce = false,
        screenshot = false,
        video = false,
    })
    if not id or not onDisk and not stored(id) then
        return false
    end
    opened[key] = now
    return true
end

---@return table|nil chat what raven_phone answers, with a name for a chat of two
function City.chat(reader, f)
    local who = reader.name and City.may(reader).messages and whoIs(f.char)
    local chat = math.tointeger(tonumber(f.chat))
    if not who or not chat then
        return nil
    end
    local out = sources.messages.read(who, chat, options(f))
    if not out then
        return nil
    end
    local name = out.name
    for _, person in pairs(not name and out.people or {}) do
        if person.identifier ~= who.identifier then
            name = person.name or person.number
        end
    end
    if not noted(reader, who, chat, name) then
        error("the line in the log could not be written, so the chat stays closed", 0)
    end
    out.id = tostring(out.id)
    for _, row in ipairs(out.rows) do
        row.id, row.ref = tostring(row.id), row.ref and tostring(row.ref) or nil
    end
    return out
end
