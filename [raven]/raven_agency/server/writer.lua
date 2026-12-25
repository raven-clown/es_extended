AgencyWriter = {}

--@ What has to get into the tables, one after the other in the order it happened. While the database is away everything waits, so the end of a
--@ shift is never written before its start, and nobody who presses something waits for it

local Writer = AgencyWriter

local RETRY <const> = 5000
--@ After so many mistakes in a row it is looked whether the database is there at all
local TRIES <const> = 5

--@ queue[first] is the next one, queue[last] the newest
local queue, first, last = {}, 1, 0
local running = false

local function work()
    local failed = 0
    while first <= last do
        local ok, why = pcall(queue[first])
        if ok then
            if failed > 0 then
                Console.warning("database", "writing works again after %d tries", failed)
            end
        else
            failed = failed + 1
            if failed == 1 then
                Console.error("database", "something could not be written, it is tried again until it works: %s", tostring(why))
            end
            --@ The database answers, so it is this line that can never be written. It must not hold up all the others
            if failed >= TRIES and pcall(Config.DatabaseLast) then
                Console.error("database", "a line is given up, the database does not take it: %s", tostring(why))
                ok = true
            end
        end
        if ok then
            queue[first] = nil
            first, failed = first + 1, 0
        else
            Wait(RETRY)
        end
    end
    running = false
end

---@param run fun() writes something, and running it twice has to change nothing
function Writer.push(run)
    last = last + 1
    queue[last] = run
    if not running then
        running = true
        CreateThread(work)
    end
end

---@return integer how much is waiting
function Writer.waiting()
    return last - first + 1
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
