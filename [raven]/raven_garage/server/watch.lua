Watch = {}

local seen = {}
--@ The plate a car had when it was settled, another plate starts the check again
local settled = {}
local before = {}
local quiet = {}
local cursor = 1

local function cfg()
    return Config.Watch or {}
end

local function u32(n)
    n = math.tointeger(n)
    return n and (n & 0xFFFFFFFF) or nil
end

---What is wrong with an owned car seen on the road that the garage did not spawn, or nil.
function Watch.verdict(row, model)
    if not row then
        return nil
    end
    if Expiry and Expiry.isShell(row) then
        return "shell"
    end
    if row.stored then
        return "parked"
    end
    if row.pound then
        return "pound"
    end
    if not Vehicles.sameModel(model, row.props.model) then
        return "model"
    end
    if row.props.issued then
        return "copy"
    end
    return nil
end

function Watch.reset()
    seen, settled, before, quiet, cursor = {}, {}, {}, {}, 1
    local all = GetAllVehicles()
    for i = 1, #all do
        before[all[i]] = true
    end
end

---True for a car that was already in the world when raven_garage started, so the garage cannot know it spawned it.
function Watch.preexisting(entity)
    return before[entity] == true
end

function Watch.forget(entity)
    seen[entity], settled[entity], before[entity] = nil, nil, nil
end

function Watch.size()
    local n = 0
    for _ in pairs(seen) do
        n = n + 1
    end
    return n
end

function Watch.prune()
    for e in pairs(seen) do
        if not DoesEntityExist(e) then
            seen[e], settled[e] = nil, nil
        end
    end
    for e in pairs(before) do
        if not DoesEntityExist(e) then
            before[e] = nil
        end
    end
    local now = GetGameTimer()
    for k, t in pairs(quiet) do
        if t <= now then
            quiet[k] = nil
        end
    end
end

local function report(src, entity, row, plate, why, model)
    local now = GetGameTimer()
    local player = Config.FrameworkPlayer(src)
    local key = plate .. "|" .. why .. "|" .. (player and player.identifier or tostring(src))
    TriggerEvent("raven_garage:suspect", src, plate, why, entity)
    if (quiet[key] or 0) > now then
        return
    end
    quiet[key] = now + (cfg().Cooldown or 600) * 1000
    History.add(row, "suspect", {
        by = src, other = player and player.identifier or nil, reason = why,
        prev = u32(model) and tostring(u32(model)) or nil, detail = History.place(nil, nil, GetEntityCoords(entity)),
    })
    Config.FrameworkLog("Drive check",
        ("%s [%d] is driving %s: %s"):format(player and player.name() or "?", src, plate, why), src, plate)
end

local function check(src, budget)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then
        return budget
    end
    local entity = GetVehiclePedIsIn(ped, false)
    if not entity or entity == 0 or before[entity] then
        return budget
    end
    local now = GetGameTimer()
    local text = settled[entity]
    if text then
        if GetVehicleNumberPlateText(entity) == text then
            return budget
        end
        seen[entity], settled[entity] = nil, nil
    end
    if (seen[entity] or 0) > now or GetPedInVehicleSeat(entity, -1) ~= ped then
        return budget
    end
    local raw = GetVehicleNumberPlateText(entity)
    local plate = Vehicles.plate(raw)
    if not plate or Vehicles.isIssued(entity, plate) then
        seen[entity], settled[entity] = math.huge, raw
        return budget
    end
    local row = Vehicles.cached(plate)
    if not row then
        if budget <= 0 then
            return budget, true
        end
        budget = budget - 1
        row = Vehicles.find(plate)
        if not row then
            seen[entity], settled[entity] = math.huge, raw
            return budget
        end
    end
    local model = GetEntityModel(entity)
    local why = Watch.verdict(row, model)
    if why then
        seen[entity], settled[entity] = math.huge, raw
        report(src, entity, row, plate, why, model)
    else
        seen[entity] = now + (cfg().Recheck or 300) * 1000
    end
    return budget
end

---Checks every driver once. Owners who are offline are read from the database, at most MaxLookups per sweep;
---the next sweep starts with the driver the last one had to skip, so nobody waits behind the same players every time.
function Watch.sweep()
    local c = cfg()
    if not c.Enabled then
        return
    end
    local players = GetPlayers()
    local n = #players
    if n == 0 then
        return
    end
    local batch, budget = math.max(1, math.floor(c.Batch or 100)), c.MaxLookups or 20
    local start = cursor <= n and cursor or 1
    local nextCursor
    for k = 0, n - 1 do
        local i = (start - 1 + k) % n + 1
        local src = tonumber(players[i])
        if src then
            local skipped
            budget, skipped = check(src, budget)
            if skipped and not nextCursor then
                nextCursor = i
            end
        end
        if (k + 1) % batch == 0 then
            Wait(0)
        end
    end
    cursor = nextCursor or start
end

Watch.reset()

AddEventHandler("entityRemoved", function(entity)
    Watch.forget(entity)
end)

CreateThread(function()
    local sweeps = 0
    while true do
        Wait(math.max(1000, cfg().Interval or 10000))
        if cfg().Enabled then
            local ok, err = pcall(Watch.sweep)
            if not ok then
                Console.error("watch", "the check of driven vehicles failed: %s", tostring(err))
            end
            sweeps = sweeps + 1
            if sweeps % 30 == 0 then
                Watch.prune()
            end
        end
    end
end)

return Watch
