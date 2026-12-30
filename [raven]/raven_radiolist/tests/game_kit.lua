--@ The game of one player for the tests: a page, a voice resource and a server that only writes down what it was asked

local kit = {}
local world

local FILES <const> = {
    "raven_lib/adapters/hooks.lua", "raven_lib/shared/domain/notice.lua", "raven_radiolist/config/config.general.lua",
    "raven_radiolist/config/config.channels.lua", "raven_radiolist/config/config.look.lua", "raven_radiolist/config/config.locale.lua",
    "raven_radiolist/config/config.events.lua", "raven_radiolist/config/config.features.lua", "raven_radiolist/config/config.rooms.lua",
    "raven_radiolist/config/config.pictures.lua", "raven_radiolist/shared/domain/tags.lua", "raven_radiolist/shared/domain/rules.lua",
    "raven_radiolist/shared/domain/book.lua", "raven_radiolist/shared/domain/frequency.lua", "raven_radiolist/shared/domain/settings.lua",
    "raven_radiolist/config/functions/config.framework.client.lua", "raven_radiolist/config/functions/config.voice.client.lua",
    "raven_radiolist/config/functions/config.phone.client.lua", "raven_radiolist/config/functions/config.functions.client.lua",
}

--@ As both voice resources have it: raven_voice counts bits, the other one has a volume
local function voice()
    return {
        setVoiceProperty = function(_, key, value) world.props[key] = value end,
        addRadioDisableBit = function(_, bit) world.bits = world.bits | bit end,
        removeRadioDisableBit = function(_, bit) world.bits = world.bits & ~bit end,
        getRadioVolume = function() return world.volume end,
        setRadioVolume = function(_, volume) world.volume = volume end,
    }
end

---@param change fun(config: table)|nil
---@param kvp table|nil What the game kept from the last time
function kit.boot(change, kvp)
    world = { exported = {}, events = {}, net = {}, threads = {}, page = {}, sent = {}, commands = {}, maps = {}, kvp = kvp or {}, nui = {}, state = {}, told = {},
        ran = {}, props = {}, timers = {}, bits = 0, volume = 60, me = { group = "user", job = { name = "police", label = "Police", grade = 0 } } }
    kit.world = world
    GetCurrentResourceName = function() return "raven_radiolist" end
    GetInvokingResource = function() return world.invoking end
    GetResourceState = function(name)
        return (name == "raven_voice" and world.raven or name == "raven_phone" and world.phone) and "started" or "missing"
    end
    GetCurrentServerEndpoint = function() return "10.0.0.5:30120" end
    AddEventHandler = function(name, fn)
        world.events[name] = world.events[name] or {}
        table.insert(world.events[name], fn)
    end
    RegisterNetEvent = function(name, fn)
        world.net[name] = true
        if fn then AddEventHandler(name, fn) end
    end
    TriggerServerEvent = function(name, ...) world.sent[#world.sent + 1] = table.pack(name, ...) end
    TriggerEvent = function(_, text) world.told[#world.told + 1] = text end
    AddStateBagChangeHandler = function(key, bag, fn) world.changed = function(value)
        eq({ key, bag }, { "radioChannel", "player:1" })
        fn(bag, key, value)
        world.state.radioChannel = value
    end end
    LocalPlayer = { state = world.state }
    PlayerId = function() return 0 end
    GetPlayerServerId = function() return 1 end
    IsPauseMenuActive = function() return world.paused and 1 or false end
    IsNuiFocused = function() return world.busy and 1 or false end
    SetNuiFocus = function(on) world.focus = on end
    ExecuteCommand = function(command) world.ran[#world.ran + 1] = command end
    SendNUIMessage = function(message) world.page[#world.page + 1] = message end
    RegisterNUICallback = function(name, fn) world.nui[name] = fn end
    RegisterCommand = function(name, fn) world.commands[name] = fn end
    RegisterKeyMapping = function(name, _, _, key) world.maps[name] = key end
    GetResourceKvpInt = function(key) return world.kvp[key] or 0 end
    SetResourceKvpInt = function(key, value) world.kvp[key] = value end
    SetTimeout = function(ms, fn) world.timers[#world.timers + 1] = { ms = ms, fn = fn } end
    CreateThread = function(fn)
        local thread = coroutine.create(fn)
        world.threads[#world.threads + 1] = thread
        assert(coroutine.resume(thread))
    end
    Wait = function() if coroutine.isyieldable() then coroutine.yield() end end
    exports = setmetatable({}, {
        __call = function(_, name, fn) world.exported[name] = fn end,
        __index = function(_, name)
            if name == "pma-voice" then
                return voice()
            elseif name == "raven_phone" then
                return { getPictureUrl = function(_, picture) return world.phone and world.phone .. picture end }
            end
            return { getSharedObject = function()
                return {
                    IsPlayerLoaded = function() return world.me ~= nil end,
                    GetPlayerData = function() return world.me end,
                    SearchInventory = function() return world.item end,
                }
            end }
        end,
    })
    Config = nil
    for _, path in ipairs(FILES) do
        load_module(path)
    end
    if change then change(Config) end
    for _, name in ipairs({ "page", "quiet", "main", "window", "radio" }) do
        load_module("raven_radiolist/client/" .. name .. ".lua")
    end
    return world
end

--@ What the game and the voice resource raise on the client. Everything else comes from the server, and the game only delivers that to
--@ a resource that registered the event
local LOCAL <const> = { onClientResourceStart = true, onClientResourceStop = true, onResourceStop = true, ["pma-voice:radioActive"] = true }

function kit.fire(name, ...)
    if not LOCAL[name] and not world.net[name] then
        error(name .. " comes from the server and is not registered", 2)
    end
    for _, fn in ipairs(world.events[name] or {}) do fn(...) end
end

function kit.nui(name, data)
    local answer
    world.nui[name](data or {}, function(value) answer = value end)
    return answer
end

function kit.list(...) kit.fire("raven_radiolist:list", ...) end
function kit.talk(...) kit.fire("pma-voice:setTalkingOnRadio", ...) end

--@ The messages the page got since the last call, or the last one with this action
function kit.got(action)
    local page = world.page
    world.page = {}
    if not action then
        return page
    end
    for i = #page, 1, -1 do
        if page[i].action == action then return page[i] end
    end
end

--@ The channel the client asked the server for since the last call
function kit.asked()
    local last = world.sent[#world.sent]
    world.sent = {}
    return last and last[1] == "raven_radiolist:join" and last[2] or nil
end

--@ What the client sent with this event since the last call
function kit.sent(event)
    local out = {}
    for _, one in ipairs(world.sent) do
        if one[1] == "raven_radiolist:" .. event then out[#out + 1] = { table.unpack(one, 2, one.n) } end
    end
    world.sent = {}
    return out
end

--@ Runs every thread that waits once
function kit.step()
    for _, thread in ipairs({ table.unpack(world.threads) }) do
        if coroutine.status(thread) == "suspended" then assert(coroutine.resume(thread)) end
    end
end

return kit
