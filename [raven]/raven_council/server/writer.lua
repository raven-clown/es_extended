CouncilWriter = {}

--@ What has to get into the tables, one after the other in the order it happened. While the database is away everything waits, and nobody who
--@ works or gives an order waits for it

local Writer = CouncilWriter

local RETRY <const> = 5000
--@ After so many mistakes in a row it is looked whether the database is there at all
local TRIES <const> = 5

--@ queue[first] is the next one, queue[last] the newest. waiting has the services in it, a service that changes again is written once
local queue, first, last, waiting = {}, 1, 0, {}
local running = false

local function work()
    local failed = 0
    while first <= last do
        local entry = queue[first]
        if entry.service and waiting[entry.service.id] == entry then
            waiting[entry.service.id] = nil
        end
        local ok, why = pcall(function()
            if entry.service then
                --@ A copy, so what changes while it is written does not get in half
                local row = {}
                for key, value in pairs(entry.service) do
                    row[key] = value
                end
                Config.DatabaseSave(row)
            else
                Config.DatabaseLog(entry.line)
            end
        end)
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

local function push(entry)
    last = last + 1
    queue[last] = entry
    if not running then
        running = true
        CreateThread(work)
    end
end

--@ Writes a service as it is when its turn comes
function Writer.save(service)
    if not waiting[service.id] then
        local entry = { service = service }
        waiting[service.id] = entry
        push(entry)
    end
end

function Writer.log(line)
    push({ line = line })
end

---@return integer how much is waiting
function Writer.waiting()
    return last - first + 1
end

return Writer
