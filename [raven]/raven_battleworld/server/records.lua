BattleRecords = {}

--@ Writing matches down. What fails is tried again, a match is written once or not at all

local Records, Book, Wire = BattleRecords, BattleBook, BattleWire

--@ ms between two tries
local AGAIN <const>, TRIES <const> = 5000, 60
--@ Lines of the log the page shows
local SHOWN <const> = 30
--@ Letters of a text in the log
local LONG <const> = 100
--@ Letters of a reason, so the line in the log has room for what was done
local REASON <const> = 80

--@ Lines that still have to be written, and the last ones about weapons
local waiting, writing, shown = {}, false, {}

--@ Runs in the thread of whoever calls it
---@return boolean done, any result
local function try(what, run, ...)
    local ok, result = pcall(run, ...)
    if not ok then
        Console.error("database", "%s: %s", what, tostring(result))
        return false, nil
    end
    return true, result
end

Records.try = try

local function flush()
    if writing or #waiting == 0 then
        return
    end
    writing = true
    CreateThread(function()
        while #waiting > 0 do
            local rows = table.move(waiting, 1, math.min(#waiting, 50), 1, {})
            local ok = try("the log could not be written", Config.DatabaseLog, rows)
            if ok then
                waiting = table.move(waiting, #rows + 1, #waiting, 1, {})
            else
                Wait(AGAIN)
                --@ Only lines of a log, a database that is gone for long must not fill the memory
                if #waiting > 2000 then
                    waiting = {}
                end
            end
        end
        writing = false
    end)
end

--@ As long as the column is, never through the middle of a letter
local function cut(text)
    text = tostring(text or "")
    local stop = utf8.len(text) and utf8.offset(text, LONG + 1)
    return stop and text:sub(1, stop - 1) or text
end

Records.cut = cut

--@ What somebody wrote as a reason
---@param raw any
---@return string|nil
function Records.reason(raw)
    if type(raw) ~= "string" or not utf8.len(raw) then
        return nil
    end
    local text = raw:gsub("%c", " "):match("^%s*(.-)%s*$")
    if text == "" then
        return nil
    end
    local stop = utf8.offset(text, REASON + 1)
    return stop and text:sub(1, stop - 1) or text
end

---@param row table { code, round, kind, identifier, name, what, count, whom = name of who it was done to }
function Records.log(row)
    row.at, row.round, row.what, row.count, row.whom = os.time(), row.round or 0, cut(row.what), row.count or 0, cut(row.whom)
    waiting[#waiting + 1] = row
    if row.kind == Wire.LOG.weapon then
        table.insert(shown, 1, row)
        shown[SHOWN + 1] = nil
    end
    flush()
end

---@return table[] { name, weapon, count, round, at }, newest first
function Records.weaponLog()
    local out = {}
    for i, row in ipairs(shown) do
        out[i] = { row.name, row.what, row.count, row.round, row.at }
    end
    return out
end

local finishing = false

--@ One result after the other. Many matches can end in the same moment, and their rows would lock each other
---@return boolean done
local function finish(match, ...)
    while finishing do
        Wait(10)
    end
    finishing = true
    local ok = try(("the match %s could not be written"):format(match.code), Config.DatabaseFinish, match, ...)
    finishing = false
    return ok
end

--@ A match that is over. It is tried until the database takes it
---@param match table, people table[], arms table[], kills table[] see Config.DatabaseFinish
---@param before fun() what still has to be found out for it, and can take a moment
---@param done fun() once it is written
function Records.finish(match, people, arms, kills, before, done)
    CreateThread(function()
        try("the match could not be prepared", before)
        for i = 1, TRIES do
            if finish(match, people, arms, kills) then
                return done()
            end
            Wait(AGAIN)
            --@ The answer can be lost after everything was written
            local ok, state = try("the state could not be read", Config.DatabaseState, match.id)
            if ok and state == 2 then
                return done()
            end
            if i == TRIES then
                Console.error("save", "the match %s was not written, its result is lost", match.code)
            end
        end
    end)
end

function Records.cancel(id)
    CreateThread(function()
        for _ = 1, TRIES do
            if try("a cancelled match could not be written", Config.DatabaseCancel, id, os.time()) then
                return
            end
            Wait(AGAIN)
        end
    end)
end

local rates = {}

--@ How often people won, in percent. Asked once for each of them until their next match
---@param identifiers string[]
---@return table<string, integer|false>
function Records.rates(identifiers)
    if not Book.features.rates then
        return {}
    end
    local missing, out = {}, {}
    for _, identifier in ipairs(identifiers) do
        if rates[identifier] == nil then
            missing[#missing + 1] = identifier
        end
    end
    if #missing > 0 then
        local ok, found = try("win rates could not be read", Config.DatabaseRates, missing)
        for _, identifier in ipairs(missing) do
            if ok then
                rates[identifier] = found[identifier] or false
            end
        end
    end
    for _, identifier in ipairs(identifiers) do
        out[identifier] = rates[identifier] or false
    end
    return out
end

function Records.forget(identifier)
    rates[identifier] = nil
end

---@param run fun() once everything is there
function Records.start(run)
    Config.DatabaseCreate()
    local lost = Config.DatabaseLost(os.time())
    if lost > 0 then
        Console.warning("match", "%d matches were running when the server stopped, they do not count", lost)
    end
    for i, row in ipairs(Config.DatabaseLogs(Wire.LOG.weapon, SHOWN)) do
        shown[i] = row
    end
    local days = Config.Keep and tonumber(Config.Keep.days)
    if days and days > 0 then
        CreateThread(function()
            while true do
                local ok, more = try("old matches could not be deleted", Config.DatabaseClean, os.time() - math.floor(days * 86400))
                Wait(ok and more and 2000 or 3600000)
            end
        end)
    end
    run()
end

return Records
