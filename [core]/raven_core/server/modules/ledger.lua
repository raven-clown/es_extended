local settings <const> = Config.Ledger or {}
local SELF <const> = GetCurrentResourceName()
local MAX_BUFFER <const> = settings.MaxBuffer or 20000
local FLUSH <const> = settings.FlushInterval or 1000
local enabled = settings.Enabled ~= false

local buffer, count = {}, 0
local contexts = {}
local pending = {}
local pendingAt = 0
local moves = 0
local dropped = 0
local getTimer, getInvoking, getinfo = GetGameTimer, GetInvokingResource, debug.getinfo

local function resourceOf()
    local res = getInvoking()
    if not res or res == "" then
        return SELF
    end
    return res
end

function Core.SetLedgerContext(res, info)
    local now = getTimer()
    local ctx = contexts[res]
    if not ctx then
        ctx = {}
        contexts[res] = ctx
    end
    local same = ctx.at == now
    ctx.at = now
    ctx.event = info.event and tostring(info.event):sub(1, 64) or same and ctx.event or nil
    ctx.by = tonumber(info.by) or same and ctx.by or nil
    ctx.place = info.place and tostring(info.place):sub(1, 64) or nil
    ctx.reason = info.reason and tostring(info.reason):sub(1, 128) or nil
end

local register, addHandler = RegisterNetEvent, AddEventHandler

local function wrap(name, fn)
    return function(...)
        local ctx = contexts[SELF]
        if not ctx then
            ctx = {}
            contexts[SELF] = ctx
        end
        ctx.at, ctx.event, ctx.by, ctx.place, ctx.reason = getTimer(), name, source, nil, nil
        return fn(...)
    end
end

RegisterNetEvent = function(name, fn, ...)
    if type(fn) == "function" then
        fn = wrap(name, fn)
    end
    return register(name, fn, ...)
end

AddEventHandler = function(name, fn, ...)
    if type(fn) == "function" then
        fn = wrap(name, fn)
    end
    return addHandler(name, fn, ...)
end

local function where()
    for level = 3, 8 do
        local info = getinfo(level, "Sl")
        if not info then
            return nil
        end
        local src = info.source
        if info.what ~= "C" and not src:find("classes/player", 1, true) and not src:find("modules/ledger", 1, true) then
            return (src:gsub("^@+", "")):sub(-80) .. ":" .. tostring(info.currentline)
        end
    end
    return nil
end

local function push(row)
    if count >= MAX_BUFFER then
        dropped = dropped + 1
        return
    end
    count = count + 1
    buffer[count] = row
end

local keysOf = {}

local function forget(row)
    local keys = keysOf[row]
    if keys then
        for i = 1, #keys do
            if pending[keys[i]] == row then
                pending[keys[i]] = nil
            end
        end
        keysOf[row] = nil
    end
end

local function link(a, b)
    forget(a)
    moves = moves + 1
    local move = ("%d.%d"):format(b.time, moves)
    a.move, b.move = move, move
    a.peer, b.peer = b.identifier, a.identifier
    a.peerChar, b.peerChar = b.char, a.char
end

local function partner(key, row, conversion)
    local other = pending[key]
    if not other or (other.delta > 0) == (row.delta > 0) then
        return nil
    end
    if other.by and row.by and other.by ~= row.by then
        return nil
    end
    if conversion then
        if other.identifier ~= row.identifier or other.name == row.name then
            return nil
        end
    elseif other.identifier == row.identifier then
        return nil
    end
    return other
end

local function pair(row, now)
    if pendingAt ~= now then
        pending, pendingAt, keysOf = {}, now, {}
    end
    local amount = math.abs(row.delta)
    amount = math.tointeger(amount) or amount
    local exact = row.resource .. "|" .. row.kind .. "|" .. row.name .. "|" .. amount
    local other = partner(exact, row, false)
    local wide = row.kind == "account" and (row.resource .. "|account|*|" .. amount) or nil
    if not other and wide then
        other = partner(wide, row, true)
    end
    if other then
        link(other, row)
        return
    end
    pending[exact] = row
    local keys = { exact }
    if wide then
        pending[wide] = row
        keys[2] = wide
    end
    keysOf[row] = keys
end

local function record(row, ctx, res)
    row.time = os.time()
    row.event = ctx and ctx.event or nil
    row.by = ctx and ctx.by or nil
    row.where = res == SELF and where() or nil
    row.place = row.place or ctx and ctx.place or nil
    pair(row, getTimer())
    push(row)
end

local function contextFor(res)
    local ctx = contexts[res]
    if ctx and ctx.at ~= getTimer() then
        return nil
    end
    return ctx
end

---@param self table xPlayer
---@param kind "item"|"account"|"weapon"
---@param name string
---@param delta number change, negative for a removal
---@param after number amount the player has afterwards
---@param reason? any
function Core.Ledger(self, kind, name, delta, after, reason)
    if not enabled or delta == 0 then
        return
    end
    local res = resourceOf()
    local ctx = contextFor(res)
    record({
        identifier = self.identifier,
        license = self.license,
        char = self.name,
        kind = kind,
        name = name,
        delta = delta,
        after = after,
        resource = res,
        reason = reason ~= nil and tostring(reason):sub(1, 128) or ctx and ctx.reason or nil,
    }, ctx, res)
end

local KINDS <const> = { item = "item", items = "item", account = "account", accounts = "account", weapon = "weapon", weapons = "weapon" }

---Records a change in something that is not a player, such as a trunk or a shared vault.
---@param info { holder: string, kind: string, name: string, delta: number, after?: number, origin?: string, reason?: string }
function Core.LedgerHolder(info)
    if not enabled or type(info) ~= "table" then
        return
    end
    local holder = type(info.holder) == "string" and info.holder:sub(1, 64) or nil
    local kind = KINDS[info.kind]
    local delta = tonumber(info.delta)
    if not holder or holder == "" or not kind or type(info.name) ~= "string" or not delta or delta == 0 then
        return
    end
    local res = type(info.origin) == "string" and info.origin ~= "" and info.origin:sub(1, 64) or resourceOf()
    local ctx = contextFor(res)
    record({
        identifier = holder,
        place = holder,
        kind = kind,
        name = info.name:sub(1, 64),
        delta = delta,
        after = tonumber(info.after) or 0,
        resource = res,
        reason = info.reason ~= nil and tostring(info.reason):sub(1, 128) or ctx and ctx.reason or nil,
    }, ctx, res)
end

CreateThread(function()
    while true do
        Wait(FLUSH)
        if count > 0 and GetResourceState("raven_logs") == "started" then
            local batch = buffer
            buffer, count = {}, 0
            local ok, err = pcall(function()
                exports.raven_logs:items(batch)
            end)
            if not ok then
                Console.error("logs", "could not hand %d item records to raven_logs, they are tried again: %s", #batch, tostring(err))
                for i = 1, #batch do
                    push(batch[i])
                end
            end
        elseif count > 0 and GetResourceState("raven_logs") ~= "starting" and GetResourceState("raven_logs") ~= "started" then
            buffer, count = {}, 0
        end
        if dropped > 0 then
            Console.error("logs", "%d item records were dropped, raven_logs did not take them in time", dropped)
            dropped = 0
        end
    end
end)

exports("ledgerContext", function(info)
    if type(info) == "table" then
        Core.SetLedgerContext(resourceOf(), info)
    end
end)

exports("ledgerHolder", function(info)
    Core.LedgerHolder(info)
end)
