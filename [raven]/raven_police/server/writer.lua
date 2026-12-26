PoliceWriter = {}

--@ What has to get into the tables, one after the other in the order it happened. While the database is away everything waits, and nobody who
--@ presses something waits for it

local Writer = PoliceWriter

local RETRY <const> = 5000
--@ After so many mistakes in a row it is looked whether the database writes at all
local TRIES <const> = 5

--@ queue[first] is the next one, queue[last] the newest
local queue, first, last = {}, 1, 0
local running = false

local function work()
    local failed, refused = 0, 0
    while first <= last do
        local job = queue[first]
        local ok, why = pcall(job.write)
        local given = false
        if ok then
            if failed > 0 then
                Console.warning("database", "writing works again after %d tries", failed)
            end
        else
            failed = failed + 1
            --@ Without an answer nobody knows whether the line is the reason
            refused = why ~= Config.DatabaseSilence and refused + 1 or 0
            if failed == 1 then
                Console.error("database", "something could not be written, it is tried again until it works: %s", tostring(why))
            end
            --@ Everything else can be written, so it is this line that never can. It must not hold up all the others
            if refused >= TRIES and pcall(Config.DatabaseWrites) then
                Console.error("database", "a line is given up, the database does not take it: %s", tostring(why))
                given = true
            end
        end
        if ok or given then
            queue[first] = nil
            first, failed, refused = first + 1, 0, 0
            if ok and job.after then
                job.after()
            end
        else
            Wait(RETRY)
        end
    end
    running = false
end

---@param write fun() writes something, and running it twice has to change nothing
---@param after fun()|nil once it is written
function Writer.push(write, after)
    last = last + 1
    queue[last] = { write = write, after = after }
    if not running then
        running = true
        CreateThread(work)
    end
end

--@ Waits until everything is written. Nothing happens between the moment it answers true and the next line of whoever asked
---@param ms integer
---@return boolean
function Writer.settled(ms)
    local till = GetGameTimer() + ms
    while first <= last do
        if GetGameTimer() >= till then
            return false
        end
        Wait(10)
    end
    return true
end

return Writer
