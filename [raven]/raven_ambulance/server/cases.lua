MedicCases = {}

--@ Everything that is written down: who is down right now, and every case once it is over. Nobody waits for the database to get up. What
--@ could not be written is tried again, in the order it happened

local Cases, Fees = MedicCases, MedicFees

local RETRY <const> = 5000
local CLEAN_EVERY <const> = 43200

local last, ready = 0, false
--@ { [identifier] = { job, ... } } writes that are not done yet, the first one runs
local queues = {}

---@return integer
function Cases.number()
    last = RavenMarks.stamp(last, os.time())
    return last
end

--@ False until the tables were read once, nobody is asked before that
function Cases.ready()
    return ready
end

local function work(identifier)
    local queue = queues[identifier]
    while queue[1] do
        local job = queue[1]
        local ok, err = pcall(job.write)
        if ok then
            table.remove(queue, 1)
            if job.after then
                job.after()
            end
        else
            if not job.told then
                job.told = true
                Console.error("cases", "%s of %s could not be written, it is tried again: %s", job.what, identifier, tostring(err))
            end
            Wait(RETRY)
        end
    end
    queues[identifier] = nil
end

---@param what string for the console
---@param write fun() throws when it did not work. Running it twice has to be the same as once
---@param after fun()|nil
local function push(identifier, what, write, after)
    local job = { what = what, write = write, after = after }
    local queue = queues[identifier]
    if queue then
        queue[#queue + 1] = job
        return
    end
    queues[identifier] = { job }
    CreateThread(function()
        work(identifier)
    end)
end

--@ Nothing waits for the player any more, so their row can be read
local function settled(identifier)
    while queues[identifier] do
        Wait(50)
    end
end

function Cases.down(down)
    local copy = {}
    for key, value in pairs(down) do
        copy[key] = value
    end
    local now = os.time()
    push(down.identifier, "the death", function()
        Config.DatabaseDown(copy, now)
    end)
end

local function row(down)
    return { identifier = down.identifier, id = down.id, till = down.till, kind = down.kind, called = down.called, away = down.away }
end

function Cases.change(down)
    local copy, now = row(down), os.time()
    push(down.identifier, "the time", function()
        Config.DatabaseDownChange(copy, now)
    end)
end

function Cases.away(down)
    local copy, now = row(down), os.time()
    push(down.identifier, "leaving", function()
        Config.DatabaseDownAway(copy, now)
    end)
end

--@ A case is over
---@param down table|nil who was down, nil for a treatment of somebody who was not
---@param case table|nil see insertCase in config.database.lua, nil when it is not kept
function Cases.close(identifier, down, case)
    push(identifier, "the case", function()
        if down then
            Config.DatabaseUp(identifier, down.id, case)
        elseif case then
            Config.DatabaseCase(case)
        end
    end, case and function()
        Fees.add(case)
    end)
end

--@ What the table says about somebody who joins. Waits for the database as long as they are here
---@param here fun(): boolean
---@return table|nil
function Cases.of(identifier, here)
    while here() do
        settled(identifier)
        local ok, saved = pcall(Config.DatabaseDownOf, identifier)
        if ok then
            return saved
        end
        Console.error("cases", "whether %s is down could not be read, it is tried again: %s", identifier, tostring(saved))
        Wait(RETRY)
    end
end

---@param run fun() once everything is known
function Cases.start(run)
    while true do
        local ok, err = pcall(function()
            Config.DatabaseCreate()
            last = math.max(last, Config.DatabaseLast())
            Config.DatabaseDownsAway()
            Fees.start()
        end)
        if ok then
            break
        end
        Console.error("cases", "the tables could not be read, it is tried again: %s", tostring(err))
        Wait(RETRY)
    end
    ready = true
    CreateThread(run)
    local days = tonumber((Config.Cases or {}).days)
    while days and days > 0 do
        local ok, err = pcall(Config.DatabaseClean, os.time() - math.floor(days * 86400))
        if not ok then
            Console.warning("cases", "old cases could not be deleted: %s", tostring(err))
        end
        Wait(CLEAN_EVERY * 1000)
    end
end

return Cases
