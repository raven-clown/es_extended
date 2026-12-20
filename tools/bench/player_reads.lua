local PLAYERS <const> = 2000
local ROUNDS <const> = 5
local UPKEEP_ROUNDS <const> = 50
local ITEMS <const> = { "bread", "water", "bandage", "medikit", "phone", "radio", "lockpick", "repairkit", "fishingrod", "fish", "wood", "stone", "iron", "gold", "diamond", "copper", "plastic", "glass", "rubber", "cloth", "rope", "battery", "chip", "key", "ticket" }

local spack, sunpack, schar, sbyte, ssub, concat = string.pack, string.unpack, string.char, string.byte, string.sub, table.concat
local tpack, tunpack, mtype = table.pack, table.unpack, math.type

local stats = { crossings = 0, bytes = 0, refs = 0 }
local registry, refCount = {}, 0
local cross

local proxyMeta = {
    __call = function(self, ...)
        return cross(registry[self.__cfx_functionReference], ...)
    end,
    __gc = function(self)
        registry[self.__cfx_functionReference] = nil
    end,
}

local encode

local function encodeRef(ref, out)
    out[#out + 1] = "\xc7" .. schar(#ref) .. "\x0a" .. ref
end

local function header(out, n, small, mark16)
    if n < 16 then
        out[#out + 1] = schar(small + n)
    else
        out[#out + 1] = mark16 .. spack(">I2", n)
    end
end

function encode(v, out)
    local t = type(v)

    if v == nil then
        out[#out + 1] = "\xc0"
    elseif t == "boolean" then
        out[#out + 1] = v and "\xc3" or "\xc2"
    elseif t == "number" then
        if mtype(v) == "integer" then
            if v >= 0 and v < 128 then
                out[#out + 1] = schar(v)
            elseif v >= -2147483648 and v <= 2147483647 then
                out[#out + 1] = "\xd2" .. spack(">i4", v)
            else
                out[#out + 1] = "\xd3" .. spack(">i8", v)
            end
        else
            out[#out + 1] = "\xcb" .. spack(">d", v)
        end
    elseif t == "string" then
        local n = #v
        if n < 32 then
            out[#out + 1] = schar(0xa0 + n)
        elseif n < 256 then
            out[#out + 1] = "\xd9" .. schar(n)
        else
            out[#out + 1] = "\xda" .. spack(">I2", n)
        end
        out[#out + 1] = v
    elseif t == "table" then
        local ref = rawget(v, "__cfx_functionReference")
        if ref then
            return encodeRef(ref, out)
        end

        local n, count = #v, 0
        for _ in pairs(v) do
            count = count + 1
        end

        if n > 0 and n == count then
            header(out, n, 0x90, "\xdc")
            for i = 1, n do
                encode(v[i], out)
            end
        else
            header(out, count, 0x80, "\xde")
            for k, value in pairs(v) do
                encode(k, out)
                encode(value, out)
            end
        end
    elseif t == "function" then
        refCount = refCount + 1
        stats.refs = stats.refs + 1
        local ref = "raven_core:" .. refCount
        registry[ref] = v
        encodeRef(ref, out)
    end
end

local decode

local function decodeList(s, pos, n)
    local list = {}
    for i = 1, n do
        list[i], pos = decode(s, pos)
    end
    return list, pos
end

local function decodeMap(s, pos, n)
    local map = {}
    for _ = 1, n do
        local k
        k, pos = decode(s, pos)
        map[k], pos = decode(s, pos)
    end
    return map, pos
end

function decode(s, pos)
    local b = sbyte(s, pos)

    if b < 0x80 then
        return b, pos + 1
    elseif b < 0x90 then
        return decodeMap(s, pos + 1, b - 0x80)
    elseif b < 0xa0 then
        return decodeList(s, pos + 1, b - 0x90)
    elseif b < 0xc0 then
        local n = b - 0xa0
        return ssub(s, pos + 1, pos + n), pos + 1 + n
    elseif b == 0xc0 then
        return nil, pos + 1
    elseif b == 0xc2 then
        return false, pos + 1
    elseif b == 0xc3 then
        return true, pos + 1
    elseif b == 0xd2 then
        return sunpack(">i4", s, pos + 1)
    elseif b == 0xd3 then
        return sunpack(">i8", s, pos + 1)
    elseif b == 0xcb then
        return sunpack(">d", s, pos + 1)
    elseif b == 0xd9 then
        local n = sbyte(s, pos + 1)
        return ssub(s, pos + 2, pos + 1 + n), pos + 2 + n
    elseif b == 0xda then
        local n = sunpack(">I2", s, pos + 1)
        return ssub(s, pos + 3, pos + 2 + n), pos + 3 + n
    elseif b == 0xdc then
        return decodeList(s, pos + 3, (sunpack(">I2", s, pos + 1)))
    elseif b == 0xde then
        return decodeMap(s, pos + 3, (sunpack(">I2", s, pos + 1)))
    elseif b == 0xc7 then
        local n = sbyte(s, pos + 1)
        local ref = ssub(s, pos + 3, pos + 2 + n)
        return setmetatable({ __cfx_functionReference = ref }, proxyMeta), pos + 3 + n
    end

    error(("bad byte %d at %d"):format(b, pos))
end

local function packArgs(...)
    local args = tpack(...)
    local out = {}
    header(out, args.n, 0x90, "\xdc")
    for i = 1, args.n do
        encode(args[i], out)
    end
    return concat(out), args.n
end

local function unpackArgs(payload, n)
    local list = decode(payload, 1)
    return tunpack(list, 1, n)
end

function cross(fn, ...)
    stats.crossings = stats.crossings + 1
    local payload, n = packArgs(...)
    local results = tpack(fn(unpackArgs(payload, n)))
    local back, m = packArgs(tunpack(results, 1, results.n))
    stats.bytes = stats.bytes + #payload + #back
    return unpackArgs(back, m)
end

local function cfx(path)
    local lines = {}
    for line in (__read(path) .. "\n"):gmatch("(.-)\r?\n") do
        lines[#lines + 1] = line:gsub("^(%s*)([%w_%.]+)%s*%+=%s*(.-)%s*$", "%1%2 = %2 + (%3)")
    end
    return assert(load(concat(lines, "\n"), "@" .. path))()
end

local exported = {}

Config = { MaxWeight = 24, Functions = {}, AdminGroups = { admin = true }, Accounts = {}, RateLimits = {} }
ESX = { Players = {}, Items = {}, Jobs = {}, AccountsIndex = { money = 1, bank = 2, black_money = 3 }, Trace = function() end }
ESX.IsFunctionReference = function(val)
    local meta = type(val) == "table" and getmetatable(val)
    return type(val) == "function" or (meta and type(meta.__call) == "function") or false
end
Core = { PlayerFunctionOverrides = {}, playersByJob = {} }
GlobalState = {}
exports = setmetatable({}, { __call = function(_, name, fn) exported[name] = fn end })
Player = function() return { state = { set = function() end } } end
ExecuteCommand = function() end
IsPlayerAceAllowed = function() return false end
RegisterNetEvent, AddEventHandler, TriggerEvent, TriggerClientEvent = function() end, function() end, function() end, function() end

local common = __read("raven_core/server/common.lua")
assert(load(common:match("function Core%.FilterPlayer.-\nend\n"), "@common.lua"))()
assert(load(common:match("function Core%.IsPlayerAdmin.-\nend\n"), "@common.lua"))()
assert(load(common:match("function ESX%.IsPlayerLoaded.-\nend\n"), "@common.lua"))()

Core.LoadFunctionFolder = function(folder, onLoad)
    for file in __list("raven_core/" .. folder):gmatch("[^\n]+") do
        onLoad(file:sub(1, -5), cfx("raven_core/" .. folder .. "/" .. file))
    end
end

cfx("raven_core/server/classes/player/players.lua")
local GetPlayerFromId = load_module("raven_core/server/functions/GetPlayerFromId.lua")
load_module("raven_core/server/modules/reads.lua")

for i = 1, #ITEMS do
    ESX.Items[ITEMS[i]] = { name = ITEMS[i], label = ITEMS[i]:upper(), weight = 1, limit = -1 }
end

local JOBS <const> = {
    { id = 1, name = "unemployed", label = "Unemployed", grade = 0, grade_name = "unemployed", grade_label = "Unemployed", grade_salary = 200, onDuty = true },
    { id = 3, name = "police", label = "Police", grade = 2, grade_name = "sergeant", grade_label = "Sergeant", grade_salary = 1500, onDuty = true },
    { id = 4, name = "ambulance", label = "EMS", grade = 1, grade_name = "doctor", grade_label = "Doctor", grade_salary = 1200, onDuty = false },
}

local function makePlayer(id)
    local inventory, weight = {}, 0
    for i = 1, #ITEMS do
        inventory[ITEMS[i]] = { name = ITEMS[i], count = (id + i) % 40 + 1, label = ITEMS[i]:upper(), weight = 1, limit = -1 }
        weight = weight + inventory[ITEMS[i]].count
    end

    local job = {}
    for k, v in pairs(JOBS[id % #JOBS + 1]) do
        job[k] = v
    end

    return CreateExtendedPlayer({
        playerId = id,
        identifier = ("char1:%040x"):format(id * 7919),
        license = ("license:%040x"):format(id * 104729),
        discord = tostring(100000000000000000 + id),
        group = "user",
        name = "Firstname Lastname" .. id,
        job = job,
        accounts = {
            { name = "money", money = 1000 + id, label = "Cash", round = true, index = 1 },
            { name = "bank", money = 50000 + id, label = "Bank", round = true, index = 2 },
            { name = "black_money", money = id % 7, label = "Dirty Money", round = true, index = 3 },
        },
        inventory = inventory,
        loadout = {
            { name = "WEAPON_PISTOL", ammo = 60, label = "Pistol", components = { "clip_extended", "flashlight" }, tintIndex = 0 },
            { name = "WEAPON_KNIFE", ammo = 0, label = "Knife", components = {}, tintIndex = 0 },
            { name = "WEAPON_CARBINERIFLE", ammo = 120, label = "Carbine Rifle", components = { "scope" }, tintIndex = 2 },
        },
        weight = weight,
        metadata = { health = 200, armor = 0, lastPlaytime = 3600 + id, onDuty = true, status = { hunger = 500000, thirst = 400000 } },
    })
end

for id = 1, PLAYERS do
    ESX.Players[id] = makePlayer(id)
end

local function remote(fn)
    return function(...)
        return cross(fn, ...)
    end
end

local CallerESX = {
    GetPlayerFromId = remote(GetPlayerFromId),
    IsPlayerLoaded = remote(ESX.IsPlayerLoaded),
}
local runStatic = remote(exported.RunStaticPlayerMethod)

local function StaticPlayer(src)
    if not CallerESX.IsPlayerLoaded(src) then
        return nil
    end
    return setmetatable({}, {
        __index = function(_, method)
            return function(...)
                return runStatic(src, method, ...)
            end
        end,
    })
end

local core = {}
for name, fn in pairs(exported) do
    core[name] = remote(fn)
end

local libHandlers = {}

local function startLib()
    libHandlers = {}
    IsDuplicityVersion = function() return true end
    GetInvokingResource = function() return "raven_core" end
    AddEventHandler = function(name, fn) libHandlers[name] = fn end
    exports = setmetatable({}, {
        __index = function(_, resource)
            assert(resource == "raven_core")
            return setmetatable({}, {
                __index = function(_, name)
                    local fn = core[name]
                    return function(_, ...)
                        return fn(...)
                    end
                end,
            })
        end,
    })
    RavenPlayer = nil
    return load_module("raven_core/lib/player.lua")
end

local Lib = startLib()

local function moneyOf(accounts)
    for i = 1, #accounts do
        if accounts[i].name == "money" then
            return accounts[i].money
        end
    end
end

local item = "bread"

local approaches = {
    {
        name = "ESX.GetPlayerFromId, whole xPlayer",
        identifier = function(src) return CallerESX.GetPlayerFromId(src).identifier end,
        job = function(src) return CallerESX.GetPlayerFromId(src).job.name end,
        money = function(src) return CallerESX.GetPlayerFromId(src).getAccount("money").money end,
        item = function(src) return CallerESX.GetPlayerFromId(src).getInventoryItem(item).count end,
        check = function(src)
            local x = CallerESX.GetPlayerFromId(src)
            return x.job.grade, x.getInventoryItem(item).count
        end,
    },
    {
        name = "ESX.GetPlayerFromId with a field filter",
        identifier = function(src) return CallerESX.GetPlayerFromId(src, "identifier").identifier end,
        job = function(src) return CallerESX.GetPlayerFromId(src, "job").job.name end,
        money = function(src) return moneyOf(CallerESX.GetPlayerFromId(src, "accounts").accounts) end,
        item = function(src) return CallerESX.GetPlayerFromId(src, "inventory").inventory[item].count end,
        check = function(src)
            local x = CallerESX.GetPlayerFromId(src, { "job", "getInventoryItem" })
            return x.job.grade, x.getInventoryItem(item).count
        end,
    },
    {
        name = "ESX.Player(src) methods",
        identifier = function(src) return StaticPlayer(src).getIdentifier() end,
        job = function(src) return StaticPlayer(src).getJob().name end,
        money = function(src) return StaticPlayer(src).getMoney() end,
        item = function(src) return StaticPlayer(src).getInventoryItem(item).count end,
        check = function(src)
            local p = StaticPlayer(src)
            return p.getJob().grade, p.getInventoryItem(item).count
        end,
    },
    {
        name = "exports (getIdentifier, getJob, getMoney, getItemCount)",
        identifier = function(src) return core.getIdentifier(src) end,
        job = function(src) return core.getJob(src).name end,
        money = function(src) return core.getMoney(src) end,
        item = function(src) return core.getItemCount(src, item) end,
        check = function(src) return core.getJob(src).grade, core.getItemCount(src, item) end,
    },
    {
        name = "lib/player.lua copy",
        identifier = function(src) return Lib.getIdentifier(src) end,
        job = function(src) return Lib.getJobName(src) end,
        money = function(src) return Lib.getMoney(src) end,
        item = function(src) return Lib.getItemCount(src, item) end,
        check = function(src) return Lib.getJobGrade(src), Lib.getItemCount(src, item) end,
    },
}

local KINDS <const> = {
    { key = "identifier", label = "identifier" },
    { key = "job", label = "job name" },
    { key = "money", label = "cash" },
    { key = "item", label = "one item count" },
    { key = "check", label = "job grade + item count" },
}

for src = 1, PLAYERS do
    for k = 1, #KINDS do
        local key = KINDS[k].key
        local a1, a2 = approaches[1][key](src)
        for a = 2, #approaches do
            local b1, b2 = approaches[a][key](src)
            assert(a1 == b1 and a2 == b2, ("%s %s differs for %d: %s %s vs %s %s"):format(approaches[a].name, key, src, a1, a2, b1, b2))
        end
    end
end

local function measure(fn, rounds)
    collectgarbage()
    collectgarbage()
    stats.crossings, stats.bytes, stats.refs = 0, 0, 0
    local start = os.clock()
    local done = 0
    repeat
        for _ = 1, rounds do
            for src = 1, PLAYERS do
                fn(src)
            end
        end
        done = done + rounds
    until os.clock() - start >= 0.5
    collectgarbage()
    local elapsed = os.clock() - start
    local reads = done * PLAYERS
    return elapsed / reads * 1e6, stats.crossings / reads, stats.bytes / reads, stats.refs / reads
end

print("")
print(("== reading player data from another resource, %d players, %d reads per player per cell =="):format(PLAYERS, ROUNDS))
print("Time is Lua CPU per read with the boundary modelled by a Lua msgpack codec (includes GC of the copies). Crossings, bytes and function references per read are exact for this model.")
print("")

local results = {}

for a = 1, #approaches do
    results[a] = {}
    for k = 1, #KINDS do
        results[a][k] = { measure(approaches[a][KINDS[k].key], ROUNDS) }
    end
end

print("| Read | " .. (function()
    local names = {}
    for a = 1, #approaches do
        names[a] = approaches[a].name
    end
    return concat(names, " | ")
end)() .. " |")
print("| --- |" .. string.rep(" --- |", #approaches))

for k = 1, #KINDS do
    local cells = {}
    for a = 1, #approaches do
        local us, crossings, bytes, refs = tunpack(results[a][k])
        cells[a] = ("%.2f us, %d x, %d B%s"):format(us, math.floor(crossings + 0.5), math.floor(bytes + 0.5), refs >= 0.5 and (", " .. math.floor(refs + 0.5) .. " fn") or "")
    end
    print(("| %s | %s |"):format(KINDS[k].label, concat(cells, " | ")))
end

print("")
print("| Read | " .. (function()
    local names = {}
    for a = 1, #approaches do
        names[a] = approaches[a].name
    end
    return concat(names, " | ")
end)() .. " |")
print("| --- |" .. string.rep(" --- |", #approaches))

for k = 1, #KINDS do
    local cells = {}
    for a = 1, #approaches do
        cells[a] = ("%.2f ms"):format(results[a][k][1] * PLAYERS / 1000)
    end
    print(("| %s, all %d players once | %s |"):format(KINDS[k].label, PLAYERS, concat(cells, " | ")))
end

Lib = startLib()
collectgarbage()
collectgarbage()
local before = collectgarbage("count")
stats.crossings, stats.bytes = 0, 0
local start = os.clock()
for src = 1, PLAYERS do
    Lib.getMoney(src)
end
local fillUs = (os.clock() - start) / PLAYERS * 1e6
local fillBytes = stats.bytes / PLAYERS
collectgarbage()
collectgarbage()
local kbPerPlayer = (collectgarbage("count") - before) / PLAYERS

print("")
print("== lib/player.lua upkeep ==")
print(("| First read of a player (one getFields call) | %.2f us, %.0f B |"):format(fillUs, fillBytes))
print(("| First pass over all %d players | %.2f ms |"):format(PLAYERS, fillUs * PLAYERS / 1000))
print(("| Memory of the copy | %.2f KB per player, %.0f KB for %d players |"):format(kbPerPlayer, kbPerPlayer * PLAYERS, PLAYERS))

local EVENTS <const> = {
    { key = "accounts", label = "money", read = function(src) return Lib.getMoney(src) end },
    { key = "items", name = item, label = "item", read = function(src) return Lib.getItemCount(src, item) end },
    { key = "job", label = "job", read = function(src) return Lib.getJobName(src) end },
}

print("")
print("Before the public events of a write the core fires esx:playerDataChanged. Each resource that loads the lib decodes it and marks one value stale, and the next read of that value asks the core again. Resources without the lib do not listen.")
print("")
print("| Change | Core: packing the event | Per resource with the lib: handling it | Next read of the changed value | 2000 players, one change and one read each, per resource |")
print("| --- | --- | --- | --- | --- |")

local handler = libHandlers["esx:playerDataChanged"]

for e = 1, #EVENTS do
    local spec = EVENTS[e]
    local payloads = {}

    collectgarbage()
    local bytes = 0
    local t0 = os.clock()
    for _ = 1, UPKEEP_ROUNDS do
        for src = 1, PLAYERS do
            local payload, n = packArgs(src, spec.key, spec.name)
            payloads[src] = { payload, n }
            bytes = bytes + #payload
        end
    end
    local coreUs = (os.clock() - t0) / (UPKEEP_ROUNDS * PLAYERS) * 1e6
    local coreBytes = bytes / (UPKEEP_ROUNDS * PLAYERS)

    collectgarbage()
    t0 = os.clock()
    for _ = 1, UPKEEP_ROUNDS do
        for src = 1, PLAYERS do
            local p = payloads[src]
            handler(unpackArgs(p[1], p[2]))
        end
    end
    local eventUs = (os.clock() - t0) / (UPKEEP_ROUNDS * PLAYERS) * 1e6

    collectgarbage()
    stats.crossings, stats.bytes = 0, 0
    t0 = os.clock()
    for _ = 1, UPKEEP_ROUNDS do
        for src = 1, PLAYERS do
            local p = payloads[src]
            handler(unpackArgs(p[1], p[2]))
            spec.read(src)
        end
    end
    local bothUs = (os.clock() - t0) / (UPKEEP_ROUNDS * PLAYERS) * 1e6
    local crossings = stats.crossings / (UPKEEP_ROUNDS * PLAYERS)
    local readBytes = stats.bytes / (UPKEEP_ROUNDS * PLAYERS)
    assert(crossings == 1, spec.label .. " read after a change did not ask the core once")
    print(("| %s | %.2f us, %.0f B | %.2f us | %.2f us, %.0f B | %.2f ms |"):format(spec.label, coreUs, coreBytes, eventUs, bothUs - eventUs, readBytes, bothUs * PLAYERS / 1000))
end
print("")
