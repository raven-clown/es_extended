CouncilWriter = {}

--@ What has to get into the tables, one after the other in the order it happened. While the database is away everything waits, and nobody who
--@ works or gives an order waits for it

local Writer = CouncilWriter

local RETRY <const> = 5000
--@ After so many tries the others behind it go first
local TRIES <const> = 5

--@ queue[first] is the next one, queue[last] the newest. waiting has the services in it, a service that changes again is written once
local queue, first, last, waiting = {}, 1, 0, {}
local running = false
--@ How often each of the two tables took something
local taken = { service = 0, line = 0 }

local function write(entry)
    if not entry.service then
        Config.DatabaseLog(entry.line)
        return
    end
    --@ A copy, so what changes while it is written does not get in half
    local row = {}
    for key, value in pairs(entry.service) do
        row[key] = value
    end
    Config.DatabaseSave(row)
end

local function work()
    local failed = 0
    while first <= last do
        local entry = queue[first]
        local kind = entry.service and "service" or "line"
        if entry.service and waiting[entry.service.id] == entry then
            waiting[entry.service.id] = nil
        end
        local ok, why = pcall(write, entry)
        queue[first], first = nil, first + 1
        if ok then
            taken[kind] = taken[kind] + 1
            if failed > 0 then
                Console.warning("database", "writing works again after %d tries", failed)
            end
            failed = 0
        else
            failed = failed + 1
            if failed == 1 then
                Console.error("database", "something could not be written, it is tried again until it works: %s", tostring(why))
            end
            entry.tries, entry.taken = (entry.tries or 0) + 1, entry.taken or taken[kind]
            --@ The same table took others meanwhile, so it is this one that can never be written
            if entry.tries > TRIES and taken[kind] > entry.taken then
                Console.error("database", "a line is given up, the database does not take it: %s", tostring(why))
            elseif entry.tries >= TRIES then
                last = last + 1
                queue[last] = entry
                Wait(RETRY)
            else
                first = first - 1
                queue[first] = entry
                Wait(RETRY)
            end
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

--@ The resource or the server stops: everything that waits is handed to the database at once. Writing the same twice changes nothing
function Writer.flush()
    for i = first, last do
        local entry = queue[i]
        Citizen.CreateThreadNow(function()
            pcall(write, entry)
        end)
    end
end

---@return integer how much is waiting
function Writer.waiting()
    return last - first + 1
end

return Writer
