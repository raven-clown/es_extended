local TICK_MS <const> = 16
local ROUNDS <const> = 20
local PLAYERS <const> = 2000

local function encode(v)
    local t = type(v)

    if t == "string" then
        return '"' .. v .. '"'
    end

    if t ~= "table" then
        return tostring(v)
    end

    local parts = {}

    if #v > 0 or next(v) == nil then
        for i = 1, #v do
            parts[i] = encode(v[i])
        end

        return "[" .. table.concat(parts, ",") .. "]"
    end

    for k, value in pairs(v) do
        parts[#parts + 1] = encode(tostring(k)) .. ":" .. encode(value)
    end

    return "{" .. table.concat(parts, ",") .. "}"
end

json = { encode = encode }

local NAMES = { "bread", "water", "bandage", "medikit", "phone", "radio", "lockpick", "repairkit", "fishingrod", "fish", "wood", "stone", "iron", "gold", "diamond", "copper", "plastic", "glass", "rubber", "cloth" }

local now, tick = 0, 0
local timers = {}
local sent = {}
local inTimer = false

function GetGameTimer()
    return now
end

function SetTimeout(ms, fn)
    timers[#timers + 1] = { at = now + (ms or 0), fn = fn }
end

function CreateThread(fn)
    SetTimeout(0, fn)
end

function TriggerClientEvent(name, target, ...)
    sent[#sent + 1] = { tick = tick, timer = inTimer, name = name, target = target, args = { ... } }
end

function TriggerLatentClientEvent() end
function RegisterNetEvent() end
function AddEventHandler() end
function GetPlayerName(id) return "p" .. id end

local function runTick()
    local due, keep = {}, {}

    for i = 1, #timers do
        local timer = timers[i]

        if timer.at <= now then
            due[#due + 1] = timer
        else
            keep[#keep + 1] = timer
        end
    end

    timers = keep
    table.sort(due, function(a, b) return a.at < b.at end)

    inTimer = true

    for i = 1, #due do
        due[i].fn()
    end

    inTimer = false
end

local tickMark, worstTick = 0, 0

local function closeTick()
    local at = os.clock()
    worstTick = math.max(worstTick, at - tickMark)
    tickMark = at
end

local function advance()
    closeTick()
    now = now + TICK_MS
    tick = tick + 1
    runTick()
end

local function fresh()
    now, tick, timers, sent = 0, 0, {}, {}
    Config = {
        Accounts = {},
        RateLimits = {},
        InventorySyncInterval = 50,
        InventorySyncPerTick = 300,
    }
    Core = {}
    ESX = { Players = {} }
    exports = setmetatable({}, { __call = function() end })
    load_module("raven_core/server/modules/guard.lua")

    local players = {}

    for i = 1, PLAYERS do
        local xPlayer = { source = i }
        ESX.Players[i] = xPlayer
        players[i] = xPlayer
    end

    return players
end

local function drain()
    local guard = 0

    while #timers > 0 and guard < 10000 do
        advance()
        guard = guard + 1
    end
end

local scenarios = {
    {
        name = "2000 players x 1 item",
        run = function(players)
            for i = 1, #players do
                Core.QueueInventorySync(players[i], "bread", 1)
            end
            runTick()
            drain()
        end,
    },
    {
        name = "2000 players x 20 items, one tick",
        run = function(players)
            for i = 1, #players do
                for j = 1, 20 do
                    Core.QueueInventorySync(players[i], NAMES[j], j)
                end
            end
            runTick()
            drain()
        end,
    },
    {
        name = "2000 players x 1 item per tick, 20 ticks",
        run = function(players)
            for t = 1, 20 do
                for i = 1, #players do
                    Core.QueueInventorySync(players[i], NAMES[t], t)
                end
                advance()
            end
            drain()
        end,
    },
    {
        name = "1 player x 500 items in a loop",
        run = function(players)
            for j = 1, 500 do
                Core.QueueInventorySync(players[1], NAMES[(j - 1) % 20 + 1], j)
            end
            runTick()
            drain()
        end,
    },
}

print("")
print(("== inventory sync, tick %d ms, interval 50 ms, %d rounds per scenario =="):format(TICK_MS, ROUNDS))
print("| Scenario | Lua CPU ms | Worst tick ms | Packets | Sent at once | Max packets in one flush tick | Bytes (json) | Last packet at ms |")
print("| --- | --- | --- | --- | --- | --- | --- | --- |")

for s = 1, #scenarios do
    local scenario = scenarios[s]
    local total, worstSum = 0, 0
    local packets, immediate, maxTick, bytes, last

    for _ = 1, ROUNDS do
        local players = fresh()
        collectgarbage()
        local start = os.clock()
        tickMark, worstTick = start, 0
        scenario.run(players)
        closeTick()
        total = total + (os.clock() - start)
        worstSum = worstSum + worstTick

        local perTick = {}
        packets, immediate, maxTick, bytes, last = 0, 0, 0, 0, 0

        for i = 1, #sent do
            local packet = sent[i]

            if packet.name == "esx:inventorySync" then
                packets = packets + 1

                if packet.timer then
                    perTick[packet.tick] = (perTick[packet.tick] or 0) + 1
                else
                    immediate = immediate + 1
                end

                bytes = bytes + #json.encode(packet.args)
                last = math.max(last, packet.tick * TICK_MS)
            end
        end

        for _, n in pairs(perTick) do
            maxTick = math.max(maxTick, n)
        end
    end

    print(("| %s | %.2f | %.2f | %d | %d | %d | %d | %d |"):format(scenario.name, total * 1000 / ROUNDS, worstSum * 1000 / ROUNDS, packets, immediate, maxTick, bytes, last))
end

print("")
