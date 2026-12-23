RavenCounters = {}

--@ Counted failures and limits of every player. Loaded the first time they are needed and written together every now and then

local Counters = RavenCounters
local BATCH <const> = 200
local IDLE_MS <const> = 600000
--@ The size of the columns in the table
local NAME_MOST <const> = 100
local IDENTIFIER_MOST <const> = 64
local POINTS_MOST <const> = 4294967295

local ready = false
local cache = {}
local loading = {}
--@ Two saves at once could write an older number last
local writing, again = false, false

--@ Waits for the database the first time. nil when it can not be read, so nobody starts over because of it
function Counters.of(identifier)
    local entry = cache[identifier]
    if not entry then
        if not ready or type(identifier) ~= "string" or identifier == "" or #identifier > IDENTIFIER_MOST then
            return nil
        end
        if loading[identifier] then
            entry = Citizen.Await(loading[identifier]) or nil
            return entry
        end
        local wait = promise.new()
        loading[identifier] = wait
        local ok, rows = pcall(Config.DatabaseLoad, identifier)
        if ok and type(rows) == "table" then
            entry = { values = {}, changed = {}, used = 0 }
            for i = 1, #rows do
                entry.values[rows[i].name] = { points = tonumber(rows[i].points) or 0, since = tonumber(rows[i].since) or 0 }
            end
            cache[identifier] = entry
        else
            Console.error("counters", "the counters of %s could not be loaded: %s", identifier, tostring(rows))
        end
        loading[identifier] = nil
        wait:resolve(entry or false)
        if not entry then
            return nil
        end
    end
    entry.used = GetGameTimer()
    return entry
end

---@return integer points, integer since
function Counters.get(entry, name)
    local value = entry.values[name]
    return value and value.points or 0, value and value.since or 0
end

function Counters.set(entry, name, points, since)
    points = math.min(POINTS_MOST, math.max(0, math.floor(points)))
    since = math.floor(since or 0)
    local value = entry.values[name]
    if not value then
        if points == 0 then
            return
        end
        value = {}
        entry.values[name] = value
    elseif value.points == points and value.since == since then
        return
    end
    value.points, value.since = points, since
    entry.changed[name] = true
end

--@ Starts a counter over for one owner, or for everybody. No name is every counter of the owner. What is in memory goes at once, the database follows
---@return boolean forgotten
function Counters.forget(name, owner)
    for identifier, entry in pairs(cache) do
        if not owner or owner == identifier then
            if name then
                entry.values[name], entry.changed[name] = nil, nil
            else
                entry.values, entry.changed = {}, {}
            end
        end
    end
    local ok, err = pcall(Config.DatabaseForget, name, owner)
    if not ok then
        Console.error("counters", "%s could not be reset: %s", name or owner, tostring(err))
    end
    return ok
end

--@ Whether a name fits in the table
function Counters.valid(name)
    return type(name) == "string" and name ~= "" and #name <= NAME_MOST
end

--@ Reads the numbers when the query is sent. What changes after that is written the next time
local function write(marks)
    local rows = {}
    for i = 1, #marks do
        local entry, name = marks[i].entry, marks[i].name
        if entry.changed[name] then
            entry.changed[name] = nil
            rows[#rows + 1] = { marks[i].identifier, name, entry.values[name].points, entry.values[name].since }
        end
    end
    if #rows == 0 then
        return
    end
    local ok, err = pcall(Config.DatabaseSave, rows)
    if not ok or err == nil then
        Console.error("counters", "%d counters could not be saved, they are tried again: %s", #rows, tostring(err))
        for i = 1, #marks do
            --@ It may have been reset meanwhile
            marks[i].entry.changed[marks[i].name] = marks[i].entry.values[marks[i].name] and true or nil
        end
    end
end

---@param last boolean|nil The resource stops: every query is sent at once, there is no time left to wait for one
function Counters.flush(last)
    if writing and not last then
        again = true
        return
    end
    local now = GetGameTimer()
    local rows, batches = {}, {}
    for identifier, entry in pairs(cache) do
        local any = false
        for name in pairs(entry.changed) do
            any = true
            if #rows == BATCH then
                batches[#batches + 1] = rows
                rows = {}
            end
            rows[#rows + 1] = { identifier = identifier, entry = entry, name = name }
        end
        if any then
            --@ Stays until it is written: who comes back before that would read the old numbers
            entry.used = now
        elseif now - entry.used > IDLE_MS then
            cache[identifier] = nil
        end
    end
    if #rows > 0 then
        batches[#batches + 1] = rows
    end
    if last then
        for i = 1, #batches do
            Citizen.CreateThreadNow(function()
                write(batches[i])
            end)
        end
        return
    end
    writing = true
    for i = 1, #batches do
        write(batches[i])
    end
    writing = false
    if again then
        again = false
        Counters.flush()
    end
end

function Counters.start()
    Config.DatabaseReady(function()
        local ok, err = pcall(Config.DatabaseCreate)
        if not ok then
            return Console.error("counters", "the table could not be made, guarantees and limits do not work: %s", tostring(err))
        end
        pcall(Config.DatabaseClean)
        ready = true
    end)
    CreateThread(function()
        while true do
            Wait(math.max(1000, tonumber(Config.SaveInterval) or 15000))
            Counters.flush()
        end
    end)
end
