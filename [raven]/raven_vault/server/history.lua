History = {}

--@ Who put what into a vault and took what out, for the members to read. Lines wait here and are written in batches

local BATCH <const> = 100
local MOST_WAITING <const> = 5000
local CLEAN_ROWS <const> = 2000
local CLEAN_EVERY <const> = 6 * 3600 * 1000

--@ use is what a script like raven_crafting took for a player, back what it returned
local ACTS <const> = { put = 1, take = 2, use = 3, back = 4 }
local KINDS <const> = { items = 1, accounts = 2, weapon = 3 }

local options = Config.History or {}
History.on = options.enabled ~= false and type(Config.DatabaseHistoryAdd) == "function"
History.PAGE = math.max(5, math.min(tonumber(options.page) or 30, 100))
History.PEOPLE = 50
--@ Stands for whoever of the staff looked into a vault
History.STAFF = "@staff"

local waiting = {}
local writing = nil

local function failed(text, ...)
    Console.error("history", text, ...)
end

function History.add(vault, identifier, name, act, kind, item, amount)
    if not History.on or #waiting >= MOST_WAITING then
        return
    end
    local now = os.time()
    amount = kind == "weapon" and 1 or amount
    --@ The same thing again within a few seconds becomes one line. A move between two vaults writes one for each
    for i = #waiting, math.max(#waiting - 1, 1), -1 do
        local last = waiting[i]
        if last[1] == vault and last[3] == identifier and last[5] == ACTS[act] and last[6] == KINDS[kind] and last[7] == item then
            last[2], last[8] = now, math.min(last[8] + amount, 4294967295)
            return
        end
    end
    waiting[#waiting + 1] = { vault, now, identifier, OwnedRules.clip(name), ACTS[act], KINDS[kind], item, amount }
end

--@ Lines of a vault that is gone. A little at a time, others are writing to the same table
function History.forget(vault)
    for i = #waiting, 1, -1 do
        if waiting[i][1] == vault then
            table.remove(waiting, i)
        end
    end
    if not History.on then
        return
    end
    CreateThread(function()
        --@ A batch that was on its way when the vault went
        if writing then
            Citizen.Await(writing)
        end
        repeat
            local ok, count = pcall(Config.DatabaseHistoryForget, vault, CLEAN_ROWS)
            if not ok then
                return failed("the history of %s could not be deleted: %s", vault, tostring(count))
            end
            Wait(250)
        until (tonumber(count) or 0) < CLEAN_ROWS
    end)
end

local function nextLines()
    local rows = { table.unpack(waiting, 1, BATCH) }
    waiting = { table.unpack(waiting, BATCH + 1) }
    return rows
end

---@return boolean written
function History.flush()
    if writing then
        return Citizen.Await(writing) == true
    end
    if #waiting == 0 then
        return true
    end
    local p = promise.new()
    writing = p
    local ok = true
    while ok and #waiting > 0 do
        local rows = nextLines()
        local left, away, err = Registry.write(rows, Config.DatabaseHistoryAdd)
        if away then
            ok = false
            failed("%d lines could not be written, they are tried again: %s", #waiting + #rows, tostring(err))
            local later = waiting
            waiting = rows
            for i = 1, math.min(#later, MOST_WAITING - #waiting) do
                waiting[#waiting + 1] = later[i]
            end
        elseif #left > 0 then
            failed("%d lines were left out, the database does not take them: %s", #left, tostring(err))
        end
    end
    writing = nil
    p:resolve(ok)
    return ok
end

--@ Sends everything at once when the resource stops, there is no time to wait for answers
function History.last()
    while #waiting > 0 do
        local rows = nextLines()
        Citizen.CreateThreadNow(function()
            pcall(Config.DatabaseHistoryAdd, rows)
        end)
    end
end

---@param identifier string|nil Only this person
---@param act integer|nil 1 put, 2 take, 3 used by a script, 4 given back by one
---@return table|nil rows nil when the database did not answer
function History.read(vault, before, identifier, act)
    if not History.on or not History.flush() then
        return nil
    end
    local ok, rows = pcall(Config.DatabaseHistoryRead, vault, before, History.PAGE, identifier, act)
    if not ok then
        failed("the history of %s could not be read: %s", vault, tostring(rows))
        return nil
    end
    return rows or {}
end

function History.people(vault)
    local ok, rows = pcall(Config.DatabaseHistoryPeople, vault, History.PEOPLE)
    if not ok then
        failed("the names in the history of %s could not be read: %s", vault, tostring(rows))
        return nil
    end
    return rows or {}
end

local function clean()
    local days = tonumber(options.days)
    if not days or days <= 0 then
        return
    end
    local before, gone = os.time() - math.floor(days * 86400), 0
    while true do
        local ok, count = pcall(Config.DatabaseHistoryClean, before, CLEAN_ROWS)
        if not ok then
            return failed("old lines could not be deleted: %s", tostring(count))
        end
        count = tonumber(count) or 0
        gone = gone + count
        if count < CLEAN_ROWS then
            break
        end
        Wait(250)
    end
    if gone > 0 then
        Console.info("history", "%d lines older than %s days deleted", gone, days)
    end
end

History.clean = clean

if History.on then
    CreateThread(function()
        Wait(60000)
        while true do
            clean()
            Wait(CLEAN_EVERY)
        end
    end)
end
