local MAX_COUNT <const> = 2147483647
local MAX_MONEY <const> = 1e15
local floor <const> = math.floor

Core.MaxCount = MAX_COUNT

---@param value any
---@param allowZero? boolean
---@return integer? count nil when the value is not a usable whole number (NaN, inf, negative, too large)
function Core.ToCount(value, allowZero)
    value = tonumber(value)

    if not value or value ~= value or value > MAX_COUNT then
        return nil
    end

    value = floor(value + 0.5)

    if value < (allowZero and 0 or 1) then
        return nil
    end

    return value
end

---@param value any
---@param round? boolean
---@param allowZero? boolean
---@return number?
function Core.ToMoney(value, round, allowZero)
    value = tonumber(value)

    if not value or value ~= value or value > MAX_MONEY then
        return nil
    end

    if round then
        value = floor(value + 0.5)
    end

    if value < 0 or (value == 0 and not allowZero) then
        return nil
    end

    return value
end

---@param value any
---@return number? balance nil when the value is not a usable number, negative balances are valid
function Core.ToBalance(value)
    value = tonumber(value)

    if not value or value ~= value or value > MAX_MONEY or value < -MAX_MONEY then
        return nil
    end

    return value
end

local negativeAccounts = {}

for i = 1, #Config.Accounts do
    negativeAccounts[Config.Accounts[i].name] = Config.Accounts[i].negative ~= false
end

---@param accountName string
---@return boolean
function Core.AccountAllowsNegative(accountName)
    return negativeAccounts[accountName] == true
end

---@param playerId number
---@param bucket number
function Core.MovePlayerToBucket(playerId, bucket)
    if Core.SetDimension and Core.SetDimension(playerId, bucket, { force = true, vehicles = "leave" }) then
        return
    end

    SetPlayerRoutingBucket(playerId, bucket)
end

local buckets = {}

---@param playerId number
---@param name string
---@param capacity number burst size
---@param msPerToken number refill time of one token
---@return boolean allowed
function Core.RateLimit(playerId, name, capacity, msPerToken)
    local now = GetGameTimer()
    local player = buckets[playerId]

    if not player then
        player = {}
        buckets[playerId] = player
    end

    local bucket = player[name]

    if not bucket then
        player[name] = { capacity - 1, now }
        return true
    end

    local tokens = bucket[1] + (now - bucket[2]) / msPerToken
    if tokens > capacity then
        tokens = capacity
    end

    bucket[2] = now

    if tokens < 1 then
        bucket[1] = tokens
        return false
    end

    bucket[1] = tokens - 1
    return true
end

---@param playerId number
---@param name string key in Config.RateLimits
---@param burst number fallback burst
---@param refill number fallback refill in ms
---@return boolean allowed
function Core.Limit(playerId, name, burst, refill)
    local limit = Config.RateLimits and Config.RateLimits[name]

    if limit == false then
        return true
    end

    if limit then
        burst, refill = limit.burst or burst, limit.refill or refill
    end

    return Core.RateLimit(playerId, name, burst, refill)
end

---@param name string a rate limit name, dropped for every player
function Core.ClearRateLimit(name)
    for _, player in pairs(buckets) do
        player[name] = nil
    end
end

local syncInterval <const> = math.max(0, tonumber(Config.InventorySyncInterval) or 50)
local syncPerTick <const> = math.max(1, floor(tonumber(Config.InventorySyncPerTick) or 300))
local COMPACT_AT <const> = 4096

local syncStates = setmetatable({}, { __mode = "k" })
local queueState, queueSeq, queueDue = {}, {}, {}
local queueHead, queueTail = 1, 0
local pumping = false

local function syncState(xPlayer)
    local state = syncStates[xPlayer]

    if not state then
        state = { owner = xPlayer, rev = 0, seq = 0 }
        syncStates[xPlayer] = state
    end

    return state
end

local function forget(xPlayer)
    local state = xPlayer and syncStates[xPlayer]

    if state then
        state.pending = nil
        syncStates[xPlayer] = nil
    end
end

local function online(state)
    local xPlayer = state.owner

    if ESX.Players[xPlayer.source] == xPlayer then
        return true
    end

    forget(xPlayer)
    return false
end

local function send(state, payload, now)
    local rev = state.rev + 1
    state.rev, state.sentAt = rev, now
    payload[1] = rev
    TriggerClientEvent("esx:inventorySync", state.owner.source, payload)
end

local function sendPending(state, now)
    local pending = state.pending

    if not pending or not online(state) then
        return false
    end

    state.pending = nil

    local payload, n = { 0 }, 1

    for name, count in pairs(pending) do
        payload[n + 1] = name
        payload[n + 2] = count
        n = n + 2
    end

    send(state, payload, now)
    return true
end

local function compact()
    local states, seqs, dues, n = {}, {}, {}, 0

    for i = queueHead, queueTail do
        local state, seq = queueState[i], queueSeq[i]

        if state.pending and state.seq == seq then
            n = n + 1
            states[n], seqs[n], dues[n] = state, seq, queueDue[i]
        end
    end

    queueState, queueSeq, queueDue, queueHead, queueTail = states, seqs, dues, 1, n
end

local pump

local function schedule(now)
    if pumping or queueHead > queueTail then
        return
    end

    pumping = true

    local wait = queueDue[queueHead] - now
    SetTimeout(wait > 0 and wait or 0, pump)
end

pump = function()
    pumping = false

    local now = GetGameTimer()
    local sent = 0

    while queueHead <= queueTail do
        local state = queueState[queueHead]

        if state.pending and state.seq == queueSeq[queueHead] then
            if queueDue[queueHead] > now or sent >= syncPerTick then
                break
            end

            if sendPending(state, now) then
                sent = sent + 1
            end
        end

        queueState[queueHead], queueSeq[queueHead], queueDue[queueHead] = nil, nil, nil
        queueHead = queueHead + 1
    end

    if queueHead > queueTail then
        queueHead, queueTail = 1, 0
        return
    end

    if queueHead > COMPACT_AT then
        compact()
    end

    schedule(now)
end

local function enqueue(state, pending, now)
    local seq = state.seq + 1
    state.pending, state.seq = pending, seq

    local tail = queueTail + 1
    queueTail = tail
    queueState[tail], queueSeq[tail], queueDue[tail] = state, seq, state.sentAt + syncInterval

    if not pumping then
        schedule(now)
    end
end

--@ How many of an item somebody has. itemuses.lua makes the main name of an item with uses count all its pieces
---@param xPlayer table
---@param itemName string
---@return integer
function Core.CountItem(xPlayer, itemName)
    local owned = itemName ~= nil and xPlayer.inventory[itemName]
    return owned and owned.count or 0
end

---@param xPlayer table
---@param itemName string
---@param count number new total of the item
function Core.QueueInventorySync(xPlayer, itemName, count)
    local state = syncStates[xPlayer]

    if state then
        local pending = state.pending

        if pending then
            pending[itemName] = count
            return
        end
    else
        state = syncState(xPlayer)
    end

    local now = GetGameTimer()
    local sentAt = state.sentAt

    if syncInterval == 0 or not sentAt or now - sentAt >= syncInterval then
        if online(state) then
            send(state, { 0, itemName, count }, now)
        end

        return
    end

    enqueue(state, { [itemName] = count }, now)
end

--@ What changed together arrives together, so nobody sees a piece gone before the new one is there
---@param xPlayer table
---@param changes table item name, new total, item name, new total, ...
function Core.QueueInventoryChanges(xPlayer, changes)
    local state = syncState(xPlayer)
    local now = GetGameTimer()
    local sentAt = state.sentAt

    if not state.pending and (syncInterval == 0 or not sentAt or now - sentAt >= syncInterval) then
        if online(state) then
            send(state, { 0, table.unpack(changes) }, now)
        end

        return
    end

    local pending = state.pending or {}

    for i = 1, #changes, 2 do
        pending[changes[i]] = changes[i + 1]
    end

    if not state.pending then
        enqueue(state, pending, now)
    end
end

---@param xPlayer table
function Core.FlushInventory(xPlayer)
    local state = xPlayer and syncStates[xPlayer]

    if state and state.pending then
        sendPending(state, GetGameTimer())
    end
end

exports("flushInventory", function(playerId)
    local xPlayer = playerId ~= nil and ESX.Players[tonumber(playerId)]

    if xPlayer then
        Core.FlushInventory(xPlayer)
    end
end)

RegisterNetEvent("esx:inventoryResync", function()
    local playerId = source

    if not Core.Limit(playerId, "resync", 2, 3000) then
        return
    end

    local xPlayer = ESX.Players[playerId]

    if not xPlayer then
        return
    end

    local counts = {}

    for name, item in pairs(xPlayer.inventory) do
        if item.count > 0 then
            counts[name] = item.count
        end
    end

    local state = syncState(xPlayer)
    state.pending = nil
    state.rev = state.rev + 1
    state.sentAt = GetGameTimer()
    TriggerClientEvent("esx:inventoryFull", playerId, state.rev, counts)
end)

---@param xPlayer table
---@param require table? { jobs?, duty?, groups?, ranks?, items?, meta?, any? } every listed rule must pass, any = list of alternative rule sets
---@return boolean allowed
---@return string? reason 'job' | 'grade' | 'duty' | 'group' | 'rank' | 'item' | 'meta' | 'any'
function Core.MeetsRequirement(xPlayer, require)
    if type(require) ~= "table" then
        return true
    end

    if require.jobs then
        local need = require.jobs[xPlayer.job.name]

        if need == nil or need == false then
            return false, "job"
        end

        if type(need) == "number" and xPlayer.job.grade < need then
            return false, "grade"
        end

        if type(need) == "table" then
            local found = false

            for i = 1, #need do
                if need[i] == xPlayer.job.grade then
                    found = true
                    break
                end
            end

            if not found then
                return false, "grade"
            end
        end
    end

    if require.duty and xPlayer.job.onDuty == false then
        return false, "duty"
    end

    if require.groups and not require.groups[xPlayer.group] then
        return false, "group"
    end

    if require.ranks then
        for rankName, level in pairs(require.ranks) do
            if not Core.GetRankLevel or Core.GetRankLevel(xPlayer, rankName) < (level == true and 1 or level) then
                return false, "rank"
            end
        end
    end

    if require.items then
        for itemName, count in pairs(require.items) do
            if Core.CountItem(xPlayer, itemName) < count then
                return false, "item"
            end
        end
    end

    if require.meta then
        for key, value in pairs(require.meta) do
            local current = xPlayer.metadata[key]

            if (value == true and not current) or (value ~= true and current ~= value) then
                return false, "meta"
            end
        end
    end

    if require.any then
        for i = 1, #require.any do
            if Core.MeetsRequirement(xPlayer, require.any[i]) then
                return true
            end
        end

        return false, "any"
    end

    return true
end

local flagged = {}
--@ [playerId][reason] = { count, details, action } of reports that came during the cooldown
local held = {}
--@ [playerId][reason] = true once a report kicked or banned, a burst of them must not do it again before the player is gone
local punished = {}
local flagCooldown <const> = Config.AntiCheat and Config.AntiCheat.FlagCooldown or 10000
local actions <const> = Config.AntiCheat and Config.AntiCheat.Actions or {}

---@param playerId number
---@param reason string
---@param detail? string
---@param action? 'log' | 'kick' | 'ban' overrides Config.AntiCheat.Actions for this flag, kick and ban skip the log cooldown
---@param key? string log cooldown key, the reason when left out
---@return boolean written false when the cooldown held it back or nobody is there
function Core.Flag(playerId, reason, detail, action, key)
    if not playerId or not GetPlayerName(playerId) or not action and actions[reason] == false then
        return false
    end

    local now = GetGameTimer()
    local player = flagged[playerId]

    if not player then
        player = {}
        flagged[playerId] = player
    end

    key = key or reason

    if (player[key] or 0) > now and action ~= "kick" and action ~= "ban" then
        return false
    end

    player[key] = now + flagCooldown

    if detail then
        Console.cheat("guard", "%s (id %s) was caught, %s: %s", GetPlayerName(playerId), playerId, reason, detail)
    else
        Console.cheat("guard", "%s (id %s) was caught, %s", GetPlayerName(playerId), playerId, reason)
    end
    TriggerEvent("esx:playerFlagged", playerId, reason, detail, action)
    return true
end

AddEventHandler("playerDropped", function()
    buckets[source] = nil
    forget(ESX.Players[source])
end)

exports("flag", function(playerId, reason, detail)
    playerId = tonumber(playerId)

    if not playerId or type(reason) ~= "string" or reason == "" then
        return
    end

    Core.Flag(playerId, reason:sub(1, 32), detail and tostring(detail):sub(1, 500) or nil)
end)

local HELD_DETAILS <const> = 5

--@ Never in the middle of a letter, Thai ones take three bytes
local function cut(text, size)
    if #text <= size then
        return text
    end

    while size > 0 and text:byte(size + 1) & 0xC0 == 0x80 do
        size = size - 1
    end

    return text:sub(1, size)
end

--@ The first ones and the newest stay, so nothing pushes them all out
local function addDetail(entry, detail)
    local list <const> = entry.details

    if not detail then
        return
    end

    for i = 1, #list do
        if list[i] == detail then
            return
        end
    end

    list[math.min(#list + 1, HELD_DETAILS)] = detail
end

local function writeHeld(playerId, reason, entry)
    local detail = entry.details[1]

    if entry.count > 1 then
        for i = 1, #entry.details do
            entry.details[i] = cut(entry.details[i], 90)
        end

        detail = ("%s (%d reports since the last line)"):format(detail and table.concat(entry.details, "; ") or "no detail", entry.count)
    end

    Core.Flag(playerId, reason, detail, entry.action)
end

--@ One line at the end of the cooldown for all that came meanwhile, so a different detail is not lost and nobody can fill the log
local function hold(playerId, reason, detail, action)
    local player = held[playerId]

    if not player then
        player = {}
        held[playerId] = player
    end

    local entry = player[reason]

    if entry then
        entry.count = entry.count + 1
        addDetail(entry, detail)
        return
    end

    entry = { count = 1, details = { detail }, action = action }
    player[reason] = entry

    SetTimeout(math.max(0, flagged[playerId][reason] - GetGameTimer()) + 1, function()
        if held[playerId] == player then
            player[reason] = nil
            writeHeld(playerId, reason, entry)
        end
    end)
end

AddEventHandler("playerDropped", function()
    local playerId <const> = source
    local player <const> = held[playerId]

    held[playerId], flagged[playerId], punished[playerId] = nil, nil, nil

    if player then
        for reason, entry in pairs(player) do
            writeHeld(playerId, reason, entry)
        end

        flagged[playerId] = nil
    end
end)

---A flag that Config.AntiCheat.Action never touches. It is a log until Actions names the reason
---@return boolean taken false when nobody will hear of it: a player who is not here or values that do not fit
function Core.Report(playerId, reason, detail)
    playerId = tonumber(playerId)

    if not playerId or type(reason) ~= "string" or reason == "" or not GetPlayerName(playerId) then
        return false
    end

    reason = reason:sub(1, 32)

    local action = actions[reason]

    if action == false then
        return true
    end

    action = not (Core.GuessReasons and Core.GuessReasons[reason]) and action or "log"
    detail = detail and cut(tostring(detail), 500) or nil

    if action ~= "log" then
        local done = punished[playerId]

        if done and done[reason] then
            action = "log"
        else
            done = done or {}
            done[reason] = true
            punished[playerId] = done
        end
    end

    if not Core.Flag(playerId, reason, detail, action) then
        hold(playerId, reason, detail, action)
    end

    return true
end

exports("report", Core.Report)
