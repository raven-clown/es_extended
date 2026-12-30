--@ A small server for the tests: a voice resource, three players and a clock that only moves when a test moves it

local kit = {}
local world

local CONFIG <const> = {
    "raven_lib/adapters/hooks.lua", "raven_lib/shared/domain/notice.lua",
    "raven_radiolist/config/config.general.lua", "raven_radiolist/config/config.channels.lua", "raven_radiolist/config/config.locale.lua",
    "raven_radiolist/config/config.events.lua", "raven_radiolist/config/config.features.lua", "raven_radiolist/config/config.rooms.lua",
    "raven_radiolist/config/config.pictures.lua", "raven_radiolist/shared/domain/tags.lua", "raven_radiolist/shared/domain/rules.lua",
    "raven_radiolist/shared/domain/book.lua", "raven_radiolist/shared/domain/frequency.lua", "raven_radiolist/shared/domain/settings.lua",
    "raven_radiolist/config/functions/config.framework.server.lua", "raven_radiolist/config/functions/config.voice.server.lua",
    "raven_radiolist/config/functions/config.phone.server.lua", "raven_radiolist/config/functions/config.storage.server.lua",
    "raven_radiolist/config/functions/config.functions.server.lua",
}
local SERVER <const> = {
    "raven_radiolist/shared/domain/channels.lua", "raven_radiolist/shared/domain/rooms.lua", "raven_radiolist/shared/domain/tries.lua",
    "raven_radiolist/shared/domain/desk.lua", "raven_radiolist/shared/domain/secret.lua", "raven_radiolist/shared/domain/picture.lua",
    "raven_radiolist/server/faces.lua", "raven_radiolist/server/rooms.lua", "raven_radiolist/server/requests.lua",
}
--@ What answers a request of a window
local WINDOW <const> = { ["raven_radiolist:answer"] = true, ["raven_radiolist:own"] = true, ["raven_radiolist:fold"] = true, ["raven_radiolist:moved"] = true }

--@ Tables stay tables, only a copy so nothing is shared by accident
local function copy(value)
    if type(value) ~= "table" then
        return value
    end
    local out = {}
    for key, one in pairs(value) do
        out[key] = copy(one)
    end
    return out
end

local texts = {}
json = {
    encode = function(value)
        texts[#texts + 1] = copy(value)
        return "json:" .. #texts
    end,
    decode = function(text)
        return copy(assert(texts[tonumber(text:match("^json:(%d+)$"))], "no json"))
    end,
}

local function promises()
    promise = { new = function()
        local self = { waiting = {} }
        function self.resolve(_, value)
            self.done, self.value = true, value
            for _, thread in ipairs(self.waiting) do
                assert(coroutine.resume(thread))
            end
        end
        return self
    end }
    Citizen = { CreateThreadNow = CreateThread, Await = function(one)
        if not one.done then
            one.waiting[#one.waiting + 1] = coroutine.running()
            coroutine.yield()
        end
        return one.value
    end }
end

---@param change fun(config: table)|nil
---@param present string[]|nil Players who are here at the start
---@param keep table|nil { convars, kvp, files } of the world before, for a restart
function kit.boot(change, present, keep)
    keep = keep or {}
    world = { guards = {}, joins = {}, notices = {}, opens = {}, released = {}, usable = {}, items = {}, now = 10000, exported = {}, events = {}, threads = {}, sent = {}, said = {}, logs = {}, moves = {}, asked = 0, voice = {}, talking = {}, state = {}, runs = true,
        window = {}, timers = {}, requests = {}, convars = keep.convars or {}, kvp = keep.kvp or {}, files = keep.files or {},
        players = { [1] = { name = "Ann", job = "police", grade = 2 }, [2] = { name = "Bob", job = "baker" }, [3] = { name = "Cid", job = "ambulance" } } }
    kit.world = world
    GetCurrentResourceName = function() return "raven_radiolist" end
    GetResourcePath = function() return "/raven_radiolist" end
    GetResourceState = function(name)
        if name == "pma-voice" then return world.runs and "started" or "stopped" end
        if name == "raven_phone" then return world.phone and "started" or "missing" end
        return "started"
    end
    GetConvar = function(name, usual) return world.convars[name] or usual end
    SetConvar = function(name, value) world.convars[name] = value end
    GetResourceKvpString = function(key) return world.kvp[key] end
    SetResourceKvp = function(key, value) world.kvp[key] = value end
    DeleteResourceKvp = function(key) world.kvp[key] = nil end
    GetPlayerIdentifierByType = function(id, kind) return kind .. ":" .. id end
    SaveResourceFile = function(_, name, data, size) eq(size, #data) world.files[name] = data return 1 end
    LoadResourceFile = function(_, name) return world.files[name] end
    SetHttpHandler = function(fn) world.http = fn end
    PerformHttpRequest = function(url, run, _, _, headers, options) world.requests[#world.requests + 1] = { url = url, run = run, headers = headers, options = options } end
    SetTimeout = function(ms, fn) world.timers[#world.timers + 1] = { at = world.now + ms, fn = fn } end
    os.remove = function(path)
        local name = path:gsub("^/raven_radiolist/", "")
        local there = world.files[name] ~= nil
        world.files[name] = nil
        return there or nil
    end
    AddEventHandler = function(name, fn)
        world.events[name] = world.events[name] or {}
        table.insert(world.events[name], fn)
    end
    RegisterNetEvent = AddEventHandler
    AddStateBagChangeHandler = function(key, _, fn) world.key, world.changed = key, function(bag) fn(bag, key, world.state[tonumber(bag:match("%d+"))]) end end
    msgpack = { pack_args = function(...) return table.pack(...) end }
    TriggerClientEventInternal = function(event, playerId, payload) world.sent[#world.sent + 1] = { event, playerId, table.unpack(payload, 1, payload.n) } end
    TriggerClientEvent = function(event, playerId, ...)
        if WINDOW[event] then
            world.window[#world.window + 1] = table.pack(event:match(":(.+)$"), playerId, ...)
            return
        end
        local list = event == "raven_radiolist:open" and world.opens or event == "raven_radiolist:release" and world.released or world.notices
        list[#list + 1] = { playerId, ... }
    end
    GetGameTimer = function() return world.now end
    GetInvokingResource = function() return world.invoking end
    GetPlayerName = function(id) return world.players[tonumber(id)] and "Account" .. id or nil end
    GetPlayers = function() return present or {} end
    Player = function(id) return { state = { radioChannel = world.state[id] } } end
    Console = {
        warning = function(_, text, ...) world.said[#world.said + 1] = text:format(...) end,
        error = function(_, text, ...) world.said[#world.said + 1] = text:format(...) end,
        loaded = function(count, what) world.loaded = { count, what } end,
    }
    CreateThread = function(fn)
        local thread = coroutine.create(fn)
        world.threads[#world.threads + 1] = thread
        assert(coroutine.resume(thread))
    end
    promises()
    Wait = function() coroutine.yield() end
    exports = setmetatable({}, {
        __call = function(_, name, fn) world.exported[name] = fn end,
        __index = function(_, name)
            if name == "pma-voice" then
                return { setPlayerRadio = function(_, id, channel)
                    if world.hold and world.hold(id, channel) then coroutine.yield() end
                    world.joins[#world.joins + 1] = { id, channel, #world.released }
                    world.put(id, channel)
                end, addChannelCheck = function(_, channel, may) world.guards[channel] = may end,
                removeChannelCheck = function(_, channel)
                    if world.older then error("No such export removeChannelCheck in resource pma-voice") end
                    world.guards[channel] = nil
                end,
                getPlayersInRadioChannel = function(_, channel)
                    world.asked = world.asked + 1
                    local out = {}
                    for id, on in pairs(world.voice) do if on == channel then out[id] = world.talking[id] == true end end
                    return out
                end }
            elseif name == "raven_playersname" then
                return { getName = function(_, id) return world.players[id].alias or world.players[id].name end }
            elseif name == "raven_logs" then
                return { log = function(_, entry) world.logs[#world.logs + 1] = entry end }
            elseif name == "raven_phone" then
                return { getPicture = function(_, id) return assert(world.phone.pictures, "No such export getPicture")[id] end }
            end
            return {
                getSharedObject = function() return { RegisterUsableItem = function(name, run) world.usable[name] = run end } end,
                getItemCount = function(_, id) return world.items[id] end,
                getFields = function(_, id)
                    local p = world.players[id]
                    return p and p.job and { name = p.name, group = p.group or "user", job = { name = p.job, label = p.label, grade = p.grade or 0, onDuty = p.onDuty } } or nil
                end,
            }
        end,
    })
    Config = nil
    for _, path in ipairs(CONFIG) do
        load_module(path)
    end
    Config.Hooks.OnChannel = function(...) world.moves[#world.moves + 1] = table.pack(...) end
    if change then change(Config) end
    --@ The voice resource, as far as it matters here
    world.put = function(id, channel)
        if channel > 0 and world.guards[channel] and not world.guards[channel](id) or world.deaf then channel = 0 end
        world.voice[id], world.state[id] = channel ~= 0 and channel or nil, channel
        world.changed("player:" .. id)
    end
    for _, path in ipairs(SERVER) do
        load_module(path)
    end
    --@ The threads of main.lua are the first ones in the list, whatever the files before it started
    world.others, world.threads = world.threads, {}
    load_module("raven_radiolist/server/main.lua")
    if not world.early then world.now = world.now + 5000 end
    return world
end

function kit.fire(name, player, ...)
    source = player
    for _, fn in ipairs(world.events[name] or {}) do fn(...) end
end

--@ One round of the loop, and what it sent
function kit.tick()
    world.sent = {}
    assert(coroutine.resume(world.threads[1]))
    return world.sent
end

--@ Moves the clock and runs what was waiting for it
function kit.pass(ms)
    world.now = world.now + ms
    local due = {}
    for i = #world.timers, 1, -1 do
        if world.timers[i].at <= world.now then
            table.insert(due, 1, table.remove(world.timers, i))
        end
    end
    for _, timer in ipairs(due) do timer.fn() end
end

--@ The look at who talks in the rooms
function kit.listen()
    for _, thread in ipairs(world.others) do
        if coroutine.status(thread) == "suspended" then
            assert(coroutine.resume(thread))
        end
    end
end

function kit.join(id, channel)
    world.voice[id], world.state[id] = channel > 0 and channel or nil, channel
    world.changed("player:" .. id)
end

function kit.ask(id, channel)
    world.now = world.now + 1000
    kit.fire("raven_radiolist:join", id, channel)
end

--@ A client that goes past the radio, and takes the channel out of its state
function kit.sneak(id, channel, wipe)
    kit.fire("pma-voice:setPlayerRadio", id, channel)
    world.put(id, channel)
    if wipe then
        world.state[id] = 0
        world.changed("player:" .. id)
    end
end

--@ The keys of the messages since the last call
function kit.told()
    local out, notice = {}, RavenNotice.new(Config.Locale)
    for _, message in ipairs(world.notices) do
        out[#out + 1] = select(3, notice.read(table.unpack(message, 2))) or message[2]
    end
    world.notices = {}
    return table.concat(out, ",")
end

function kit.ready(...)
    for _, id in ipairs({ ... }) do kit.fire("raven_radiolist:ready", id) end
end

local number = 0

--@ What a window asks for, and the answer: true when it was done, otherwise the key of the text. The rest follows
function kit.request(id, action, ...)
    number = number + 1
    world.now = world.now + 1000
    kit.fire("raven_radiolist:ask", id, number, action, ...)
    return kit.answer(id, number)
end

function kit.answer(id, wanted)
    for i = #world.window, 1, -1 do
        local message = world.window[i]
        if message[1] == "answer" and message[2] == id and message[3] == wanted then
            table.remove(world.window, i)
            if message[4] == false then
                return true, table.unpack(message, 5, message.n)
            end
            return select(3, RavenNotice.new(Config.Locale).read(message[4])) or message[4], table.unpack(message, 5, message.n)
        end
    end
end

return kit
