local unpack, pack = table.unpack, table.pack
local rawtype = type
local floor = math.floor

__now = 0

Host = {
    errors = {},
    errorTotal = 0,
    counters = {},
    out = { count = {}, bytes = {}, messages = {} },
    state = { count = 0, bytes = 0 },
    prints = {},
    client = {},
    exports = {},
    commands = {},
    measure = true,
}

function Host.count(name, amount)
    Host.counters[name] = (Host.counters[name] or 0) + (amount or 1)
end

function Host.reportError(message, co)
    message = tostring(message)
    Host.errorTotal = Host.errorTotal + 1

    local key = message:gsub("%d+", "#"):sub(1, 240)
    local entry = Host.errors[key]

    if not entry then
        entry = { count = 0, sample = message, trace = co and debug.traceback(co) or debug.traceback() }
        Host.errors[key] = entry
    end

    entry.count = entry.count + 1
end

local rawprint = print

function print(...)
    local parts = pack(...)

    for i = 1, parts.n do
        parts[i] = tostring(parts[i])
    end

    local line = table.concat(parts, " ")
    local key = line:gsub("%^%d", ""):gsub("%d+", "#"):gsub("'[^']*'", "'*'"):gsub("%([^)]*%)", "(*)"):sub(1, 110)
    local entry = Host.prints[key]

    if not entry then
        entry = { count = 0, sample = line:gsub("%^%d", "") }
        Host.prints[key] = entry
    end

    entry.count = entry.count + 1
end

Host.rawprint = rawprint

local Vec = {}
Vec.__index = Vec

local function vec(x, y, z, w)
    return setmetatable({ x = x or 0.0, y = y or 0.0, z = z or 0.0, w = w }, Vec)
end

Vec.__sub = function(a, b)
    return vec(a.x - b.x, a.y - b.y, a.z - b.z, a.w and b.w and a.w - b.w or nil)
end

Vec.__add = function(a, b)
    return vec(a.x + b.x, a.y + b.y, a.z + b.z, a.w and b.w and a.w + b.w or nil)
end

Vec.__mul = function(a, b)
    if rawtype(a) == "number" then
        a, b = b, a
    end

    if rawtype(b) == "number" then
        return vec(a.x * b, a.y * b, a.z * b, a.w and a.w * b or nil)
    end

    return vec(a.x * b.x, a.y * b.y, a.z * b.z)
end

Vec.__unm = function(a)
    return vec(-a.x, -a.y, -a.z, a.w and -a.w or nil)
end

Vec.__len = function(a)
    return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z)
end

Vec.__eq = function(a, b)
    return a.x == b.x and a.y == b.y and a.z == b.z and a.w == b.w
end

Vec.__tostring = function(a)
    return a.w and ("vector4(%s, %s, %s, %s)"):format(a.x, a.y, a.z, a.w) or ("vector3(%s, %s, %s)"):format(a.x, a.y, a.z)
end

function vector3(x, y, z)
    return vec(x + 0.0, y + 0.0, z + 0.0)
end

function vector4(x, y, z, w)
    return vec(x + 0.0, y + 0.0, z + 0.0, (w or 0) + 0.0)
end

function vector2(x, y)
    return vec(x + 0.0, y + 0.0, 0.0)
end

vec3, vec4, vec2 = vector3, vector4, vector2

function type(value)
    local kind = rawtype(value)

    if kind == "table" and getmetatable(value) == Vec then
        return value.w and "vector4" or "vector3"
    end

    return kind
end

function __safe(object, key)
    if object ~= nil then
        return object[key]
    end
end

function joaat(text)
    text = tostring(text):lower()
    local hash = 0

    for i = 1, #text do
        hash = (hash + text:byte(i)) & 0xFFFFFFFF
        hash = (hash + (hash << 10)) & 0xFFFFFFFF
        hash = hash ~ (hash >> 6)
    end

    hash = (hash + (hash << 3)) & 0xFFFFFFFF
    hash = hash ~ (hash >> 11)
    hash = (hash + (hash << 15)) & 0xFFFFFFFF

    if hash >= 0x80000000 then
        hash = hash - 0x100000000
    end

    return hash
end

GetHashKey = joaat

local escapes = { ['"'] = '\\"', ["\\"] = "\\\\", ["\b"] = "\\b", ["\f"] = "\\f", ["\n"] = "\\n", ["\r"] = "\\r", ["\t"] = "\\t" }

local function escapeChar(c)
    return escapes[c] or ("\\u%04x"):format(c:byte())
end

local encodeValue

local function encodeTable(value, buffer, n, depth)
    if depth > 40 then
        error("json: nesting too deep")
    end

    local length = #value
    local count = 0

    for _ in next, value do
        count = count + 1
    end

    if count == 0 then
        n = n + 1
        buffer[n] = "[]"
        return n
    end

    if count == length then
        n = n + 1
        buffer[n] = "["

        for i = 1, length do
            if i > 1 then
                n = n + 1
                buffer[n] = ","
            end

            n = encodeValue(value[i], buffer, n, depth + 1)
        end

        n = n + 1
        buffer[n] = "]"
        return n
    end

    n = n + 1
    buffer[n] = "{"
    local first = true

    for key, item in next, value do
        local kind = rawtype(item)

        if kind ~= "function" and kind ~= "userdata" and kind ~= "thread" then
            if not first then
                n = n + 1
                buffer[n] = ","
            end

            first = false
            n = n + 1
            buffer[n] = '"' .. tostring(key):gsub('[%c"\\]', escapeChar) .. '":'
            n = encodeValue(item, buffer, n, depth + 1)
        end
    end

    n = n + 1
    buffer[n] = "}"
    return n
end

encodeValue = function(value, buffer, n, depth)
    local kind = rawtype(value)

    if kind == "string" then
        n = n + 1
        buffer[n] = '"' .. value:gsub('[%c"\\]', escapeChar) .. '"'
    elseif kind == "number" then
        n = n + 1

        if math.type(value) == "integer" then
            buffer[n] = ("%d"):format(value)
        elseif value ~= value or value == math.huge or value == -math.huge then
            buffer[n] = "null"
        elseif value == floor(value) and value > -1e15 and value < 1e15 then
            buffer[n] = ("%.1f"):format(value)
        else
            buffer[n] = ("%.14g"):format(value)
        end
    elseif kind == "boolean" then
        n = n + 1
        buffer[n] = value and "true" or "false"
    elseif kind == "table" then
        if getmetatable(value) == Vec then
            n = n + 1
            buffer[n] = value.w and ('{"x":%.14g,"y":%.14g,"z":%.14g,"w":%.14g}'):format(value.x, value.y, value.z, value.w)
                or ('{"x":%.14g,"y":%.14g,"z":%.14g}'):format(value.x, value.y, value.z)
        else
            n = encodeTable(value, buffer, n, depth)
        end
    else
        n = n + 1
        buffer[n] = "null"
    end

    return n
end

local decodeEscapes = { b = "\b", f = "\f", n = "\n", r = "\r", t = "\t", ['"'] = '"', ["\\"] = "\\", ["/"] = "/" }

local decodeValue

local function decodeString(text, position)
    local start = position + 1
    local stop = text:find('["\\]', start)

    if not stop then
        error("json: unterminated string")
    end

    if text:byte(stop) == 34 then
        return text:sub(start, stop - 1), stop + 1
    end

    local parts, count = {}, 0

    while true do
        count = count + 1
        parts[count] = text:sub(start, stop - 1)

        if text:byte(stop) == 34 then
            return table.concat(parts), stop + 1
        end

        local code = text:sub(stop + 1, stop + 1)

        if code == "u" then
            local point = tonumber(text:sub(stop + 2, stop + 5), 16) or 63
            count = count + 1
            parts[count] = utf8.char(point)
            start = stop + 6
        else
            count = count + 1
            parts[count] = decodeEscapes[code] or code
            start = stop + 2
        end

        stop = text:find('["\\]', start)

        if not stop then
            error("json: unterminated string")
        end
    end
end

decodeValue = function(text, position)
    position = text:find("%S", position)

    if not position then
        error("json: unexpected end")
    end

    local byte = text:byte(position)

    if byte == 123 then
        local result = {}
        position = text:find("%S", position + 1)

        if text:byte(position) == 125 then
            return result, position + 1
        end

        while true do
            local key, value
            key, position = decodeString(text, text:find('"', position, true))
            position = text:find(":", position, true) + 1
            value, position = decodeValue(text, position)
            result[tonumber(key) and math.tointeger(tonumber(key)) or key] = value
            position = text:find("%S", position)

            local separator = text:byte(position)

            if separator == 125 then
                return result, position + 1
            end

            position = position + 1
        end
    elseif byte == 91 then
        local result, count = {}, 0
        position = text:find("%S", position + 1)

        if text:byte(position) == 93 then
            return result, position + 1
        end

        while true do
            local value
            value, position = decodeValue(text, position)
            count = count + 1
            result[count] = value
            position = text:find("%S", position)

            if text:byte(position) == 93 then
                return result, position + 1
            end

            position = position + 1
        end
    elseif byte == 34 then
        return decodeString(text, position)
    elseif byte == 116 then
        return true, position + 4
    elseif byte == 102 then
        return false, position + 5
    elseif byte == 110 then
        return nil, position + 4
    end

    local stop = text:find("[^%d%.eE%+%-]", position) or (#text + 1)
    local literal = text:sub(position, stop - 1)
    local number = math.tointeger(literal) or tonumber(literal)

    if not number then
        error("json: bad value near " .. text:sub(position, position + 12))
    end

    return number, stop
end

json = {
    encode = function(value)
        local buffer = {}
        local n = encodeValue(value, buffer, 0, 0)

        return table.concat(buffer, "", 1, n)
    end,
    decode = function(text)
        if rawtype(text) ~= "string" then
            error("json: expected a string")
        end

        return (decodeValue(text, 1))
    end,
}

local function packSize(value, depth)
    local kind = rawtype(value)

    if kind == "number" then
        if math.type(value) == "integer" then
            if value >= 0 then
                return value < 128 and 1 or value < 256 and 2 or value < 65536 and 3 or value < 4294967296 and 5 or 9
            end

            return value >= -32 and 1 or value >= -128 and 2 or value >= -32768 and 3 or value >= -2147483648 and 5 or 9
        end

        return 9
    elseif kind == "string" then
        local length = #value

        return length + (length < 32 and 1 or length < 256 and 2 or length < 65536 and 3 or 5)
    elseif kind == "table" then
        if getmetatable(value) == Vec then
            return value.w and 19 or 15
        end

        if depth > 24 then
            return 1
        end

        local length = #value
        local count, size = 0, 0

        for key, item in next, value do
            count = count + 1
            size = size + packSize(item, depth + 1)
        end

        if count ~= length then
            for key in next, value do
                size = size + packSize(key, depth + 1)
            end
        end

        return size + (count < 16 and 1 or count < 65536 and 3 or 5)
    elseif kind == "function" then
        return 24
    end

    return 1
end

local function packSizeArgs(args)
    local size = 0

    for i = 1, args.n do
        size = size + packSize(args[i], 0)
    end

    return size
end

local payloadMeta = {
    __len = function(self)
        return self.size
    end,
}

msgpack = {
    pack_args = function(...)
        local args = pack(...)

        return setmetatable({ args = args, size = packSizeArgs(args) }, payloadMeta)
    end,
    pack = function(value)
        return setmetatable({ args = pack(value), size = packSize(value, 0) }, payloadMeta)
    end,
    unpack = function(payload)
        return payload.args[1]
    end,
}

Host.packSize = packSize

local heap, heapSize, sequence = {}, 0, 0

local function heapPush(at, co)
    sequence = sequence + 1
    heapSize = heapSize + 1

    local entry = { at = at, seq = sequence, co = co }
    local index = heapSize

    while index > 1 do
        local parent = index // 2
        local other = heap[parent]

        if other.at < at or (other.at == at and other.seq < sequence) then
            break
        end

        heap[index] = other
        index = parent
    end

    heap[index] = entry
end

local function heapPop()
    local top = heap[1]
    local last = heap[heapSize]

    heap[heapSize] = nil
    heapSize = heapSize - 1

    if heapSize > 0 then
        local index = 1

        while true do
            local child = index * 2

            if child > heapSize then
                break
            end

            local candidate = heap[child]

            if child < heapSize then
                local right = heap[child + 1]

                if right.at < candidate.at or (right.at == candidate.at and right.seq < candidate.seq) then
                    child = child + 1
                    candidate = right
                end
            end

            if candidate.at < last.at or (candidate.at == last.at and candidate.seq < last.seq) then
                heap[index] = candidate
                index = child
            else
                break
            end
        end

        heap[index] = last
    end

    return top
end

local AWAIT <const> = {}
local resume, status, rawCreate, yield = coroutine.resume, coroutine.status, coroutine.create, coroutine.yield
local owner = setmetatable({}, { __mode = "k" })
local labels = setmetatable({}, { __mode = "k" })
local clock = os.clock
local profSelf, profCount, profMax, profSlow = {}, {}, {}, {}
local stackLabel, stackAt, depth = {}, {}, 0

local function create(fn)
    local co = rawCreate(fn)
    local label = labels[fn]

    if not label then
        local info = debug.getinfo(fn, "S")

        label = (info and info.source or "?"):gsub("^@", "")
        labels[fn] = label
    end

    owner[co] = label

    if Host.sampleHook then
        debug.sethook(co, Host.sampleHook, "", 2000)
    end

    return co
end

function Host.profile()
    local list = {}

    for label, seconds in pairs(profSelf) do
        list[#list + 1] = { file = label, self_s = math.floor(seconds * 1000) / 1000, steps = profCount[label] or 0, max_ms = math.floor((profMax[label] or 0) * 10000) / 10, over_8ms = profSlow[label] or 0 }
    end

    table.sort(list, function(a, b)
        return a.self_s > b.self_s
    end)

    return list
end

local function step(co, ...)
    local label = owner[co] or "other"
    local began = clock()

    if depth > 0 then
        local parent = stackLabel[depth]

        profSelf[parent] = (profSelf[parent] or 0) + (began - stackAt[depth])
    end

    depth = depth + 1
    stackLabel[depth], stackAt[depth] = label, began

    local ok, wait = resume(co, ...)
    local ended = clock()
    local total = ended - began

    profSelf[label] = (profSelf[label] or 0) + (ended - stackAt[depth])
    profCount[label] = (profCount[label] or 0) + 1

    if total > (profMax[label] or 0) then
        profMax[label] = total
    end

    if total > 0.008 then
        profSlow[label] = (profSlow[label] or 0) + 1
    end

    depth = depth - 1

    if depth > 0 then
        stackAt[depth] = ended
    end

    if not ok then
        Host.reportError(wait, co)
    elseif status(co) ~= "dead" and wait ~= AWAIT then
        heapPush(__now + (tonumber(wait) or 0), co)
    end
end

Host.step = step
Host.AWAIT = AWAIT

function Wait(ms)
    yield(ms or 0)
end

function CreateThread(fn)
    heapPush(__now, create(fn))
end

function SetTimeout(ms, fn)
    heapPush(__now + (ms or 0), create(fn))
end

function __tick(now)
    __now = now

    local limit = sequence
    local ran = 0

    while heapSize > 0 do
        local top = heap[1]

        if top.at > now or top.seq > limit then
            break
        end

        heapPop()
        step(top.co)
        ran = ran + 1
    end

    return ran
end

function Host.pending()
    return heapSize
end

local promiseClass = {}
promiseClass.__index = promiseClass

function promiseClass.new()
    return setmetatable({ state = 0, waiters = {} }, promiseClass)
end

local function settle(self, state, value)
    if self.state ~= 0 then
        return
    end

    self.state = state
    self.value = value

    local waiters = self.waiters
    self.waiters = {}

    for i = 1, #waiters do
        local waiter = waiters[i]

        if rawtype(waiter) == "thread" then
            step(waiter, state == 1, value)
        elseif state == 1 and waiter.ok then
            step(create(waiter.ok), value)
        elseif state == 2 and waiter.fail then
            step(create(waiter.fail), value)
        end
    end
end

function promiseClass:resolve(value)
    settle(self, 1, value)
end

function promiseClass:reject(value)
    settle(self, 2, value)
end

function promiseClass:next(ok, fail)
    if self.state == 0 then
        self.waiters[#self.waiters + 1] = { ok = ok, fail = fail }
    elseif self.state == 1 and ok then
        step(create(ok), self.value)
    elseif self.state == 2 and fail then
        step(create(fail), self.value)
    end

    return self
end

promise = setmetatable({}, {
    __index = function(_, key)
        if key == "new" then
            return function()
                return promiseClass.new()
            end
        end

        return promiseClass[key]
    end,
})

Citizen = {
    Wait = Wait,
    CreateThread = CreateThread,
    SetTimeout = SetTimeout,
    CreateThreadNow = function(fn)
        step(create(fn))
    end,
    Await = function(p)
        if p.state == 0 then
            p.waiters[#p.waiters + 1] = coroutine.running()

            local ok, value = yield(AWAIT)

            if not ok then
                error(value, 0)
            end

            return value
        end

        if p.state == 2 then
            error(p.value, 0)
        end

        return p.value
    end,
}

local handlers, netSafe = {}, {}
local canceled = false

function AddEventHandler(name, fn)
    local list = handlers[name]

    if not list then
        list = {}
        handlers[name] = list
    end

    list[#list + 1] = fn

    return { name = name, fn = fn }
end

function RemoveEventHandler(ref)
    local list = ref and handlers[ref.name]

    for i = 1, list and #list or 0 do
        if list[i] == ref.fn then
            table.remove(list, i)
            break
        end
    end
end

function RegisterNetEvent(name, fn)
    netSafe[name] = true

    if fn then
        return AddEventHandler(name, fn)
    end
end

RegisterServerEvent = RegisterNetEvent

function CancelEvent()
    canceled = true
end

function WasEventCanceled()
    return canceled
end

local function trigger(name, origin, ...)
    local list = handlers[name]

    if not list then
        return false
    end

    local previousSource, previousCanceled = source, canceled
    canceled = false

    for i = 1, #list do
        local fn = list[i]

        if fn then
            source = origin
            step(create(fn), ...)
        end
    end

    local result = canceled
    source, canceled = previousSource, previousCanceled

    return result
end

function TriggerEvent(name, ...)
    Host.count("serverEvents")
    trigger(name, "", ...)
end

function Host.engine(name, origin, ...)
    return trigger(name, origin, ...)
end

function Host.net(playerId, name, ...)
    Host.count("netEventsIn")

    if not netSafe[name] then
        Host.count("netEventsRejected")
        return false
    end

    trigger(name, playerId, ...)

    return true
end

function Host.hasHandler(name)
    return handlers[name] ~= nil
end

local outCount, outBytes, outMessages = Host.out.count, Host.out.bytes, Host.out.messages

local function deliver(name, target, size, ...)
    target = tonumber(target) or -1

    local receivers = target == -1 and World.playerCount or 1

    outCount[name] = (outCount[name] or 0) + 1
    outMessages[name] = (outMessages[name] or 0) + receivers
    outBytes[name] = (outBytes[name] or 0) + (size + #name + 4) * receivers

    local handler = Host.client[name]

    if handler then
        handler(target, ...)
    end
end

function TriggerClientEvent(name, target, ...)
    deliver(name, target, Host.measure and packSizeArgs(pack(...)) or 0, ...)
end

function TriggerLatentClientEvent(name, target, _, ...)
    deliver(name, target, Host.measure and packSizeArgs(pack(...)) or 0, ...)
end

function TriggerClientEventInternal(name, target, payload, length)
    deliver(name, target, length or payload.size, unpack(payload.args, 1, payload.args.n))
end

local inventoryRevs = {}

Host.client["esx:inventorySync"] = function(target, payload)
    local rev = rawtype(payload) == "table" and payload[1]

    if math.type(rev) ~= "integer" or #payload % 2 ~= 1 then
        Host.count("inventoryBadPackets")
        return
    end

    local last = inventoryRevs[target]

    if last and rev ~= last + 1 then
        Host.count("inventoryRevGaps")
        SetTimeout(50, function()
            Host.net(target, "esx:inventoryResync")
        end)
    end

    inventoryRevs[target] = rev
end

Host.client["esx:inventoryFull"] = function(target, rev)
    Host.count("inventoryResyncs")
    inventoryRevs[target] = rev
end

function Host.forgetInventoryRev(id)
    inventoryRevs[id] = nil
end

local bagHandlers = {}

function AddStateBagChangeHandler(key, _, fn)
    key = key or "*"
    bagHandlers[key] = bagHandlers[key] or {}
    bagHandlers[key][#bagHandlers[key] + 1] = fn

    return fn
end

local function fireBag(bagName, key, value, replicated)
    local list = bagHandlers[key]

    for i = 1, list and #list or 0 do
        step(create(list[i]), bagName, key, value, 0, replicated)
    end

    list = bagHandlers["*"]

    for i = 1, list and #list or 0 do
        step(create(list[i]), bagName, key, value, 0, replicated)
    end
end

local function makeState(bagName, global)
    local data = {}
    local methods = {}

    function methods.set(_, key, value, replicated)
        data[key] = value

        if replicated or global then
            Host.state.count = Host.state.count + 1

            if Host.measure then
                Host.state.bytes = Host.state.bytes + packSize(value, 0) + #key + 8
            end
        end

        fireBag(bagName, key, value, replicated and true or false)
    end

    local state = setmetatable({}, {
        __index = function(_, key)
            return methods[key] or data[key]
        end,
        __newindex = function(self, key, value)
            methods.set(self, key, value, true)
        end,
    })

    return state, data
end

GlobalState = makeState("global", true)

World = { players = {}, entities = {}, playerCount = 0, nextEntity = 70000, hooks = {} }

local players, entities = World.players, World.entities
local UNARMED <const> = joaat("WEAPON_UNARMED")

function World.newEntity(kind, model, x, y, z, owner, pop)
    local id = World.nextEntity
    World.nextEntity = id + 1

    local entity = {
        id = id, kind = kind, model = model, x = x, y = y, z = z, h = 0.0,
        health = kind == 1 and 200 or 1000, armour = 0, visible = true, noCollision = false,
        owner = owner or -1, firstOwner = owner or -1, pop = pop or 7, bucket = 0, attached = 0,
        vehicle = 0, lastVehicle = 0, weapon = UNARMED,
    }

    entities[id] = entity

    return id, entity
end

function World.removeEntity(id)
    local entity = entities[id]

    if not entity then
        return
    end

    trigger("entityRemoved", "", id)
    entities[id] = nil
end

function World.clientCreate(playerId, kind, model, x, y, z)
    local id, entity = World.newEntity(kind, model, x, y, z, playerId, 7)

    if trigger("entityCreating", "", id) then
        entities[id] = nil
        return nil
    end

    trigger("entityCreated", "", id)

    return id, entity
end

function World.addPlayer(id, name, license, x, y, z, model)
    local pedId, ped = World.newEntity(1, model, x, y, z, id, 6)

    ped.player = id

    local state, data = makeState("player:" .. id)

    players[id] = {
        id = id, name = name, license = license, ped = pedId, ping = 40, bucket = 0, joinedAt = __now,
        state = state, stateData = data, handle = { state = state }, vehicles = {},
    }

    World.playerCount = World.playerCount + 1

    return players[id], ped
end

function World.disconnect(id, reason)
    local player = players[id]

    if not player or player.leaving then
        return
    end

    player.leaving = true
    trigger("playerDropped", id, reason or "Exiting")
    Host.forgetInventoryRev(id)

    for vehicleId in pairs(player.vehicles) do
        World.removeEntity(vehicleId)
    end

    World.removeEntity(player.ped)
    players[id] = nil
    World.playerCount = World.playerCount - 1

    if World.hooks.dropped then
        World.hooks.dropped(id, reason)
    end
end

function World.clientState(playerId, key, value)
    local player = players[playerId]

    if player then
        player.stateData[key] = value
        fireBag("player:" .. playerId, key, value, true)
    end
end

local entityBags = setmetatable({}, { __mode = "k" })

function Player(id)
    local player = players[tonumber(id)]

    if player then
        return player.handle
    end

    return { state = makeState("player:" .. tostring(id)) }
end

function Entity(id)
    local entity = entities[id]

    if not entity then
        return { state = makeState("entity:" .. tostring(id)) }
    end

    local handle = entityBags[entity]

    if not handle then
        handle = { state = makeState("entity:" .. id) }
        entityBags[entity] = handle
    end

    return handle
end

function GetPlayerFromStateBagName(bagName)
    return tonumber(bagName:match("^player:(%d+)$")) or 0
end

function GetEntityFromStateBagName(bagName)
    return tonumber(bagName:match("^entity:(%d+)$")) or 0
end

local function playerOf(id)
    return players[tonumber(id)]
end

function GetPlayerPed(id)
    local player = playerOf(id)

    return player and player.ped or 0
end

function GetPlayerName(id)
    local player = playerOf(id)

    return player and player.name or nil
end

function GetPlayerPing(id)
    local player = playerOf(id)

    return player and player.ping or 0
end

function GetPlayerIdentifierByType(id, kind)
    local player = playerOf(id)

    if player and kind ~= "discord" then
        return kind .. ":" .. player.license
    end

    return nil
end

function GetPlayerIdentifiers(id)
    local player = playerOf(id)

    return player and { "license:" .. player.license } or {}
end

function GetPlayerRoutingBucket(id)
    local player = playerOf(id)

    return player and player.bucket or 0
end

function SetPlayerRoutingBucket(id, bucket)
    local player = playerOf(id)

    if player then
        player.bucket = bucket

        if entities[player.ped] then
            entities[player.ped].bucket = bucket
        end
    end
end

function GetPlayerTimeOnline(id)
    local player = playerOf(id)

    return player and (__now - player.joinedAt) // 1000 or 0
end

function GetPlayerInvincible(id)
    local player = playerOf(id)

    return player and player.invincible or false
end

function IsPlayerUsingSuperJump(id)
    local player = playerOf(id)

    return player and player.superJump or false
end

function GetPlayerWeaponDamageModifier(id)
    local player = playerOf(id)

    return player and player.weaponMod or 1.0
end

function GetPlayerMeleeWeaponDamageModifier(id)
    local player = playerOf(id)

    return player and player.meleeMod or 1.0
end

function GetPlayerWeaponDefenseModifier(id)
    local player = playerOf(id)

    return player and player.defenseMod or 1.0
end

function IsPlayerAceAllowed()
    return false
end

function GetPlayers()
    local list = {}

    for id in pairs(players) do
        list[#list + 1] = tostring(id)
    end

    return list
end

function GetNumPlayerIndices()
    return World.playerCount
end

function DropPlayer(id, reason)
    id = tonumber(id)
    Host.count("dropPlayer")

    local key = tostring(reason):gsub("%d+", "#"):sub(1, 80)
    Host.count("drop:" .. key)

    if players[id] then
        players[id].kicked = reason
        World.disconnect(id, reason)
    end
end

function GetEntityCoords(id)
    local entity = entities[id]

    if not entity then
        return vec(0.0, 0.0, 0.0)
    end

    return vec(entity.x, entity.y, entity.z)
end

function GetEntityVelocity(id)
    local entity = entities[id]
    local v = entity and entity.velocity

    return v and vec(v.x, v.y, v.z) or vec(0.0, 0.0, 0.0)
end

function SetEntityCoords(id, x, y, z)
    local entity = entities[id]

    if entity then
        entity.x, entity.y, entity.z = x + 0.0, y + 0.0, z + 0.0
        entity.movedByServer = __now

        if entity.vehicle ~= 0 and entities[entity.vehicle] then
            local vehicle = entities[entity.vehicle]
            vehicle.x, vehicle.y, vehicle.z = entity.x, entity.y, entity.z
        end
    end
end

function GetEntityHeading(id)
    local entity = entities[id]

    return entity and entity.h or 0.0
end

function SetEntityHeading(id, heading)
    local entity = entities[id]

    if entity then
        entity.h = heading + 0.0
    end
end

function GetEntityHealth(id)
    local entity = entities[id]

    return entity and entity.health or 0
end

function GetPedArmour(id)
    local entity = entities[id]

    return entity and entity.armour or 0
end

function GetEntityModel(id)
    local entity = entities[id]

    return entity and entity.model or 0
end

function GetEntityType(id)
    local entity = entities[id]

    return entity and entity.kind or 0
end

function DoesEntityExist(id)
    return entities[id] ~= nil
end

function IsEntityVisible(id)
    local entity = entities[id]

    return entity ~= nil and entity.visible
end

function GetEntityCollisionDisabled(id)
    local entity = entities[id]

    return entity ~= nil and entity.noCollision
end

function GetEntityAttachedTo(id)
    local entity = entities[id]

    return entity and entity.attached or 0
end

function GetEntityPopulationType(id)
    local entity = entities[id]

    return entity and entity.pop or 0
end

function GetEntityRoutingBucket(id)
    local entity = entities[id]

    return entity and entity.bucket or 0
end

function SetEntityRoutingBucket(id, bucket)
    local entity = entities[id]

    if entity then
        entity.bucket = bucket
    end
end

function GetVehiclePedIsIn(id, last)
    local entity = entities[id]

    if not entity then
        return 0
    end

    if entity.vehicle ~= 0 then
        return entity.vehicle
    end

    return last and entity.lastVehicle or 0
end

function GetPedInVehicleSeat(id, seat)
    local entity = entities[id]

    return entity and entity.seats and entity.seats[seat] or 0
end

function GetVehicleType(id)
    local entity = entities[id]

    return entity and entity.vtype or "automobile"
end

function GetVehicleNumberPlateText(id)
    local entity = entities[id]

    return entity and entity.plate or ""
end

function SetVehicleNumberPlateText(id, plate)
    local entity = entities[id]

    if entity then
        entity.plate = plate
    end
end

function NetworkGetEntityOwner(id)
    local entity = entities[id]

    return entity and entity.owner or -1
end

function NetworkGetFirstEntityOwner(id)
    local entity = entities[id]

    return entity and entity.firstOwner or -1
end

function NetworkGetNetworkIdFromEntity(id)
    return id
end

function NetworkGetEntityFromNetworkId(id)
    return entities[id] and id or 0
end

function IsPedAPlayer(id)
    local entity = entities[id]

    return entity ~= nil and entity.player ~= nil
end

function GetSelectedPedWeapon(id)
    local entity = entities[id]

    return entity and entity.weapon or UNARMED
end

function DeleteEntity(id)
    Host.count("deleteEntity")
    World.removeEntity(id)
end

local function serverCreate(kind, model, x, y, z)
    local id = World.newEntity(kind, rawtype(model) == "string" and joaat(model) or model, x, y, z, -1, 7)

    Host.count("serverEntities")
    trigger("entityCreated", "", id)

    return id
end

function CreateObject(model, x, y, z)
    return serverCreate(3, model, x, y, z)
end

function CreateObjectNoOffset(model, x, y, z)
    return serverCreate(3, model, x, y, z)
end

function CreatePed(_, model, x, y, z)
    return serverCreate(1, model, x, y, z)
end

function CreatePedInsideVehicle(vehicle, _, model)
    local entity = entities[vehicle]

    return serverCreate(1, model, entity and entity.x or 0.0, entity and entity.y or 0.0, entity and entity.z or 0.0)
end

function CreateVehicleServerSetter(model, _, x, y, z)
    return serverCreate(2, model, x, y, z)
end

local function listKind(kind)
    local list = {}

    for id, entity in pairs(entities) do
        if entity.kind == kind then
            list[#list + 1] = id
        end
    end

    return list
end

function GetAllObjects()
    return listKind(3)
end

function GetAllPeds()
    return listKind(1)
end

function GetAllVehicles()
    return listKind(2)
end

local function counted(name)
    return function()
        Host.count("native:" .. name)
    end
end

for _, name in ipairs({
    "GiveWeaponToPed", "RemoveWeaponFromPed", "SetPedAmmo", "GiveWeaponComponentToPed", "RemoveWeaponComponentFromPed",
    "SetEntityOrphanMode", "SetPedIntoVehicle", "SetRoutingBucketEntityLockdownMode", "SetRoutingBucketPopulationEnabled",
    "SetGameType", "SetMapName", "StopResource", "ExecuteCommand", "FreezeEntityPosition", "SetPedArmour", "RemoveAllPedWeapons",
    "SetCurrentPedWeapon", "TaskWarpPedIntoVehicle", "SetEntityDistanceCullingRadius", "FlagServerAsPrivate",
}) do
    _G[name] = counted(name)
end

local convars = { onesync = "on" }

function GetConvar(name, fallback)
    return convars[name] or fallback
end

function GetConvarInt(name, fallback)
    return tonumber(convars[name]) or fallback
end

function SetConvar(name, value)
    convars[name] = tostring(value)
end

SetConvarReplicated = SetConvar

function GetCurrentResourceName()
    return "raven_core"
end

function GetInvokingResource()
    return nil
end

function GetResourceState(name)
    return (name == "oxmysql" or name == "raven_core" or name == "es_extended") and "started" or "missing"
end

function GetResourceMetadata(_, key)
    return key == "version" and "3.0.0" or nil
end

function GetNumResourceMetadata()
    return 0
end

function GetResourcePath()
    return __root
end

function LoadResourceFile(_, path)
    local content = __read_file(path)

    if content == "@@missing@@" then
        return nil
    end

    return content
end

function io.readdir(path)
    local listing = __list_dir(path)

    if listing == "@@missing@@" then
        return nil
    end

    return {
        lines = function()
            return listing:gmatch("[^\n]+")
        end,
        close = function() end,
    }
end

function RegisterCommand(name, fn)
    Host.commands[name] = fn
end

function PerformHttpRequest(_, cb)
    Host.count("httpRequests")

    if cb then
        SetTimeout(50, function()
            cb(204, "", {})
        end)
    end
end

function IsDuplicityVersion()
    return true
end

function GetGameTimer()
    return __now
end

function GetHostId()
    return 0
end

exports = setmetatable({}, {
    __call = function(_, name, fn)
        Host.exports[name] = fn
    end,
    __index = function(_, resource)
        return setmetatable({}, {
            __index = function(_, name)
                return function(_, ...)
                    local fn = (resource == "raven_core" or (resource == "es_extended" and name == "getSharedObject")) and Host.exports[name]

                    if fn then
                        return fn(...)
                    end

                    Host.count(("export:%s.%s"):format(resource, name))
                end
            end,
        })
    end,
})

local sqlPending, sqlId = {}, 0

local function sqlRequest(kind, query, parameters, done)
    sqlId = sqlId + 1
    sqlPending[sqlId] = done

    if rawtype(query) == "table" then
        query = json.encode(query)
    end

    __sql_send(sqlId, kind, query, parameters and json.encode(parameters) or "[]")
end

function __sql_done(id, ok, payload, now)
    __now = now

    local done = sqlPending[id]
    sqlPending[id] = nil

    if done then
        done(ok, payload)
    end
end

local function sqlResult(payload)
    if payload == "null" or payload == "" then
        return nil
    end

    return json.decode(payload)
end

local function sqlMethod(kind)
    local method = {}

    function method.await(query, parameters)
        local co = coroutine.running()

        sqlRequest(kind, query, parameters, function(ok, payload)
            step(co, ok, payload)
        end)

        local ok, payload = yield(AWAIT)

        if not ok then
            error(payload, 0)
        end

        return sqlResult(payload)
    end

    return setmetatable(method, {
        __call = function(_, query, parameters, cb)
            if rawtype(parameters) == "function" then
                cb, parameters = parameters, nil
            end

            sqlRequest(kind, query, parameters, function(ok, payload)
                if not ok then
                    return Host.reportError("sql: " .. tostring(payload))
                end

                if cb then
                    step(create(cb), sqlResult(payload))
                end
            end)
        end,
    })
end

local readyCallbacks = {}
local isReady = false

MySQL = {
    query = sqlMethod("query"),
    scalar = sqlMethod("scalar"),
    single = sqlMethod("single"),
    update = sqlMethod("update"),
    insert = sqlMethod("insert"),
    prepare = sqlMethod("prepare"),
    transaction = sqlMethod("transaction"),
    rawExecute = sqlMethod("rawExecute"),
    ready = function(cb)
        if isReady then
            return CreateThread(cb)
        end

        readyCallbacks[#readyCallbacks + 1] = cb
    end,
}

function __mysql_ready()
    isReady = true

    for i = 1, #readyCallbacks do
        CreateThread(readyCallbacks[i])
    end
end

function __load_script(path)
    local content = __read_file(path)

    if content == "@@missing@@" then
        return Host.reportError("missing script " .. path)
    end

    local chunk, err = load(content, "@" .. path)

    if not chunk then
        return Host.reportError(err)
    end

    step(create(chunk))
end

local sampleLines, sampleFunctions, sampleTotal = {}, {}, 0

function Host.samples()
    local function top(source, limit)
        local list = {}

        for key, count in pairs(source) do
            list[#list + 1] = { at = key, pct = math.floor(count / math.max(1, sampleTotal) * 1000) / 10, samples = count }
        end

        table.sort(list, function(a, b)
            return a.samples > b.samples
        end)

        for i = #list, limit + 1, -1 do
            list[i] = nil
        end

        return list
    end

    return { total = sampleTotal, lines = top(sampleLines, 45), functions = top(sampleFunctions, 30) }
end

if json.decode(__options).sample == 1 then
    local getinfo = debug.getinfo

    Host.sampleHook = function()
        local info = getinfo(2, "Sl")

        if info then
            local line = info.short_src .. ":" .. tostring(info.currentline)
            local fn = info.short_src .. ":" .. tostring(info.linedefined)

            sampleTotal = sampleTotal + 1
            sampleLines[line] = (sampleLines[line] or 0) + 1
            sampleFunctions[fn] = (sampleFunctions[fn] or 0) + 1
        end
    end
end

local unknown = {}

setmetatable(_G, {
    __index = function(_, key)
        if not unknown[key] then
            unknown[key] = true
            Host.count("undefinedGlobal:" .. tostring(key))
        end

        return nil
    end,
})
