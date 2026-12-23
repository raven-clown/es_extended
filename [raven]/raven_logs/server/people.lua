People = {}

local cache = {}
local byKey = {}
local gone = {}
local GONE_MS <const> = 60000
local TYPES <const> = { "license", "steam", "discord", "fivem" }
local SNAPSHOT_KEYS <const> = { "name", "char", "license", "identifier", "steam", "discord", "fivem" }

local function round(n)
    return math.floor(n * 100 + 0.5) / 100
end

local function remember(src, b)
    if b.license then
        byKey[b.license] = src
    end
    if b.identifier then
        byKey[b.identifier] = src
    end
end

local function base(src)
    local b = cache[src]
    if b then
        return b
    end
    if not GetPlayerName(src) then
        return nil
    end
    b = {}
    for i = 1, #TYPES do
        b[TYPES[i]] = GetPlayerIdentifierByType(src, TYPES[i])
    end
    b.identifier, b.char = Config.FrameworkPlayer(src)
    cache[src] = b
    remember(src, b)
    return b
end

local function place(src)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then
        return nil
    end
    local c = GetEntityCoords(ped)
    return { x = round(c.x), y = round(c.y), z = round(c.z), w = round(GetEntityHeading(ped)) }
end

local function left(src)
    local g = gone[src]
    if not g or GetGameTimer() > g.expires then
        return nil
    end
    local snap = { src = src, name = g.name, coords = g.coords, bucket = g.bucket }
    for k, v in pairs(g.base) do
        snap[k] = v
    end
    return snap
end

function People.snapshot(src)
    local departed = left(src)
    if departed then
        return departed
    end
    local b = base(src)
    if not b then
        return nil
    end
    local snap = {
        src = src,
        name = GetPlayerName(src),
        char = b.char,
        license = b.license,
        identifier = b.identifier,
        steam = b.steam,
        discord = b.discord,
        fivem = b.fivem,
        bucket = GetPlayerRoutingBucket(src),
        coords = place(src),
    }
    return snap
end

local function clean(t)
    local out = {}
    for i = 1, #SNAPSHOT_KEYS do
        local k = SNAPSHOT_KEYS[i]
        if type(t[k]) == "string" and t[k] ~= "" then
            out[k] = LogText.cut(t[k], 64)
        end
    end
    local src = math.tointeger(tonumber(t.src))
    if src then
        out.src = src
    end
    local c = t.coords
    if type(c) == "table" or type(c) == "vector3" or type(c) == "vector4" then
        local x, y, z = tonumber(c.x), tonumber(c.y), tonumber(c.z)
        if x and y and z then
            out.coords = { x = round(x), y = round(y), z = round(z), w = round(tonumber(c.w) or 0.0) }
        end
    end
    if tonumber(t.bucket) then
        out.bucket = math.tointeger(tonumber(t.bucket)) or 0
    end
    return next(out) and out or nil
end

function People.resolve(value)
    local kind = type(value)
    if kind == "number" or (kind == "string" and value:match("^%d+$")) then
        local src = math.tointeger(tonumber(value))
        if not src or src <= 0 then
            return nil
        end
        return People.snapshot(src) or { src = src }
    end
    if kind == "string" and value ~= "" then
        local src = byKey[value]
        local snap = src and cache[src] and People.snapshot(src)
        if snap then
            return snap
        end
        if value:find("^license:") then
            return { license = LogText.cut(value, 64) }
        end
        return { identifier = LogText.cut(value, 64) }
    end
    if kind == "table" then
        local src = math.tointeger(tonumber(value.src or value.source))
        local departed = src and left(src)
        if src and not departed and GetPlayerName(src) then
            return People.snapshot(src)
        end
        local out = clean(value)
        if departed then
            out = out or {}
        end
        if departed and (out.license or departed.license) == departed.license and (out.identifier or departed.identifier) == departed.identifier then
            for k, v in pairs(departed) do
                if out[k] == nil then
                    out[k] = v
                end
            end
        end
        return out
    end
    return nil
end

---The server id of a license or identifier that is online now
function People.online(key)
    local src = key and byKey[key]
    return src and cache[src] and src or nil
end

function People.license(src)
    local b = src and cache[src]
    return b and b.license or nil
end

function People.save(src)
    gone[src] = nil
    local b = base(src)
    if not b or not b.license or not Store.ready() then
        return
    end
    local now = os.time()
    local ip = ""
    if Config.StoreIp then
        ip = (GetPlayerEndpoint(src) or ""):gsub(":%d+$", "")
    end
    Config.DatabasePlayerSeen({
        b.license,
        LogText.cut(GetPlayerName(src) or "", 64),
        LogText.cut(b.char or "", 64),
        b.identifier or "",
        b.steam or "",
        b.discord or "",
        b.fivem or "",
        ip,
        now,
        now,
    })
    if b.identifier and b.identifier ~= "" then
        Config.DatabaseCharSeen({ LogText.cut(b.identifier, 64), b.license, LogText.cut(b.char or "", 64), now, now })
    end
end

function People.loaded(src, identifier, name)
    local b = base(src)
    if not b then
        return
    end
    if identifier and b.identifier and identifier ~= b.identifier and byKey[b.identifier] == src then
        byKey[b.identifier] = nil
    end
    if identifier and identifier ~= b.identifier then
        b.char = nil
    end
    b.identifier = identifier or b.identifier
    b.char = name or b.char
    remember(src, b)
    People.save(src)
end

function People.forget(src)
    local b = cache[src]
    if not b then
        return
    end
    local now = GetGameTimer()
    for id, g in pairs(gone) do
        if now > g.expires then
            gone[id] = nil
        end
    end
    gone[src] = { base = b, name = GetPlayerName(src), coords = place(src), bucket = GetPlayerRoutingBucket(src), expires = now + GONE_MS }
    if b.license and byKey[b.license] == src then
        byKey[b.license] = nil
    end
    if b.identifier and byKey[b.identifier] == src then
        byKey[b.identifier] = nil
    end
    cache[src] = nil
end

function People.find(value)
    value = tostring(value):sub(1, 64)
    local licenses, identifiers = {}, { value }
    local src = math.tointeger(tonumber(value))
    if src and cache[src] then
        local b = cache[src]
        licenses[#licenses + 1] = b.license
        identifiers[#identifiers + 1] = b.identifier
    end
    local steam = value
    local discord = value:match("^%d+$") and ("discord:" .. value) or value
    local rows = Config.DatabaseFindPlayers({ value, value, steam, discord, value, value, value }) or {}
    for i = 1, #rows do
        licenses[#licenses + 1] = rows[i].license
        if rows[i].identifier then
            identifiers[#identifiers + 1] = rows[i].identifier
        end
    end
    local chars = Config.DatabaseFindChars(value) or {}
    for i = 1, #chars do
        identifiers[#identifiers + 1] = chars[i].identifier
    end
    if value:find("^license:") then
        licenses[#licenses + 1] = value
    end
    return licenses, identifiers
end
