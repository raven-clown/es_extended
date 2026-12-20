--@ Hands logs to raven_logs. While raven_logs is not running they wait here, the oldest dropped past the limit
local Forward = {}
LogForward = Forward

local TARGET <const> = "raven_logs"
local held, head, tail, lost = {}, 1, 0, 0
local wanted, registered = nil, false
local minutes = {}

local function hash(text)
    local h = 2166136261
    for i = 1, #text do
        h = ((h ~ text:byte(i)) * 16777619) & 0xFFFFFFFF
    end
    return ("%08x"):format(h)
end

---A category name raven_logs keeps as it is, different for every old name
function Forward.category(prefix, name)
    local safe = (name:lower():gsub("[^a-z0-9_%-]+", "_"))
    if name:find("[\128-\255]") or not safe:find("[a-z0-9]") then
        return prefix .. hash(name)
    end
    if #prefix + #safe > 32 then
        return prefix .. safe:sub(1, 32 - #prefix - 9) .. "_" .. hash(name)
    end
    return prefix .. safe
end

---The channels and built in log settings to ask raven_logs for, again after each of its restarts
function Forward.wants(list)
    wanted, registered = list, false
end

local function running()
    return GetResourceState(TARGET) == "started"
end

local function register()
    if registered or not wanted then
        return
    end
    registered = true
    local ok, err = pcall(function()
        for _, route in ipairs(wanted.routes or {}) do
            exports.raven_logs:route(route.name, route.def)
        end
        for _, builtin in ipairs(wanted.builtins or {}) do
            exports.raven_logs:builtin(builtin.event, builtin.def)
        end
    end)
    if not ok then
        print(("^1[%s] could not set up raven_logs, is it 1.5.0 or newer? %s^7"):format(GetCurrentResourceName(), tostring(err)))
    end
end

local function deliver(input)
    if not running() then
        return false
    end
    register()
    local ok, id = pcall(function()
        return exports.raven_logs:log(input)
    end)
    if not ok then
        print(("^1[%s] raven_logs refused a log: %s^7"):format(GetCurrentResourceName(), tostring(id)))
        return true
    end
    return true, id
end

--@ The player may be gone by the time a waiting log is delivered
local function remember(src)
    if type(src) ~= "number" or src <= 0 then
        return src
    end
    local name = GetPlayerName(src)
    if not name then
        return nil
    end
    return { name = name, license = GetPlayerIdentifierByType(src, "license") }
end

function Forward.flush()
    while head <= tail do
        if not deliver(held[head]) then
            return false
        end
        held[head] = nil
        head = head + 1
    end
    held, head, tail = {}, 1, 0
    if lost > 0 then
        print(("^1[%s] raven_logs was not running for too long, %d logs were dropped^7"):format(GetCurrentResourceName(), lost))
        lost = 0
    end
    return true
end

function Forward.ready()
    if running() then
        register()
        Forward.flush()
    end
end

---@return integer|nil id nil when the log waits, was folded or was refused
function Forward.send(input, limit)
    if not input then
        return nil
    end
    if head <= tail then
        Forward.flush()
    end
    if head > tail then
        local done, id = deliver(input)
        if done then
            return id
        end
    end
    input.actor, input.target = remember(input.actor), remember(input.target)
    tail = tail + 1
    held[tail] = input
    if tail - head + 1 > (tonumber(limit) or 500) then
        held[head] = nil
        head = head + 1
        lost = lost + 1
    end
    return nil
end

function Forward.allow(src, perMinute, now)
    local used = minutes[src]
    if not used or now - used.since >= 60 then
        used = { since = now, count = 0 }
        minutes[src] = used
    end
    used.count = used.count + 1
    return used.count <= perMinute
end

function Forward.forget(src)
    minutes[src] = nil
end

AddEventHandler("onResourceStop", function(name)
    if name == TARGET then
        registered = false
    end
end)

AddEventHandler("onResourceStart", function(name)
    if name == TARGET then
        SetTimeout(0, Forward.ready)
    end
end)

return Forward
