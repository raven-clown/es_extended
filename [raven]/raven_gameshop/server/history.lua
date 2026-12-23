GameshopHistory = {}

--@ What a player opened, for the window. Written together every now and then, the logs are the ones that count

local History = GameshopHistory
local BATCH <const> = 100
local MOST <const> = 100
--@ A database that is away does not fill the memory
local HELD_MOST <const> = 5000
local on = Config.History ~= nil and Config.History.enable ~= false
local ready, writing = false, false
local rows = {}

History.rows = math.min(MOST, math.max(1, math.tointeger(tonumber(Config.History and Config.History.rows)) or 40))

--@ { kind, name, count, kind, name, count, ... }
local function flat(things)
    local out = {}
    for i = 1, #things do
        out[#out + 1], out[#out + 2], out[#out + 3] = things[i].kind, things[i].name, things[i].count
    end
    return json.encode(out)
end

function History.add(identifier, setName, count, paid, got)
    if not on or #rows >= HELD_MOST then
        return
    end
    rows[#rows + 1] = { identifier, setName, count, flat(paid), flat(got), os.time() }
    if #rows >= BATCH then
        CreateThread(function()
            History.flush()
        end)
    end
end

---@param last boolean|nil The resource stops, nobody waits for the database
function History.flush(last)
    if not ready or writing and not last then
        return
    end
    writing = true
    while #rows > 0 do
        local batch = {}
        for i = 1, math.min(BATCH, #rows) do
            batch[i] = rows[i]
        end
        rows = table.move(rows, #batch + 1, #rows, 1, {})
        if last then
            Citizen.CreateThreadNow(function()
                pcall(Config.DatabaseAddHistory, batch)
            end)
        else
            local ok, err = pcall(Config.DatabaseAddHistory, batch)
            if not ok then
                Console.error("history", "%d openings could not be saved: %s", #batch, tostring(err))
            end
        end
    end
    writing = false
end

---@return table rows { { set, count, paid, got, at }, ... }, the newest first
function History.of(identifier)
    if not on or not ready then
        return {}
    end
    History.flush()
    local ok, found = pcall(Config.DatabaseHistory, identifier, History.rows)
    local out = {}
    for i, row in ipairs(ok and found or {}) do
        out[i] = { row.set, row.count, json.decode(row.paid) or {}, json.decode(row.got) or {}, tonumber(row.at) }
    end
    return out
end

function History.start()
    if not on then
        return
    end
    Config.DatabaseReady(function()
        local ok, err = pcall(Config.DatabaseCreateHistory)
        if not ok then
            return Console.error("history", "the table could not be made: %s", tostring(err))
        end
        ready = true
    end)
    CreateThread(function()
        local days, cleaned = tonumber(Config.History.days) or 30, 0
        while true do
            Wait(math.max(1000, tonumber(Config.SaveInterval) or 15000))
            if ready and days > 0 and os.time() - cleaned >= 86400 then
                cleaned = os.time()
                pcall(Config.DatabaseCleanHistory, cleaned - math.floor(days * 86400))
            end
            History.flush()
        end
    end)
end
