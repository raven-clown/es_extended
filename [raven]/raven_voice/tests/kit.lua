--@ A small server and a small game for the tests, with a clock that only moves when a test moves it

local kit = {}

local FILES = {
    config = {
        "raven_voice/config/config.general.lua", "raven_voice/config/config.features.lua", "raven_voice/config/config.radio.lua",
        "raven_voice/config/config.look.lua", "raven_voice/config/config.locale.lua", "raven_voice/config/config.events.lua",
        "raven_voice/shared/domain/settings.lua",
    },
    server = {
        "raven_voice/config/functions/config.functions.server.lua", "raven_voice/shared/domain/pool.lua", "raven_voice/shared/domain/rooms.lua",
        "raven_voice/shared/domain/wish.lua", "raven_voice/shared/domain/seats.lua", "raven_voice/shared/voice.lua", "raven_voice/server/players.lua",
        "raven_voice/server/channels.lua", "raven_voice/server/radio.lua", "raven_voice/server/calls.lua", "raven_voice/server/mute.lua",
        "raven_voice/server/main.lua",
    },
    client = {
        "raven_voice/config/functions/config.functions.client.lua", "raven_voice/shared/domain/ranges.lua", "raven_voice/shared/domain/reach.lua",
        "raven_voice/shared/domain/hear.lua", "raven_voice/shared/voice.lua", "raven_voice/client/voice.lua", "raven_voice/client/page.lua",
        "raven_voice/client/range.lua", "raven_voice/client/targets.lua", "raven_voice/client/radio.lua", "raven_voice/client/calls.lua",
        "raven_voice/client/own.lua", "raven_voice/client/main.lua",
    },
}

local world

--@ The seconds go with the clock of the test
os = setmetatable({ time = function() return 1700000000 + world.time // 1000 end }, { __index = os })

local function resume(thread)
    local ok, wait = coroutine.resume(thread)
    if not ok then
        error(wait, 0)
    end
    if coroutine.status(thread) ~= "dead" then
        world.timers[#world.timers + 1] = { at = world.time + math.max(1, wait or 0), fn = function() resume(thread) end }
    end
end

local function run(fn, ...)
    local args = table.pack(...)
    resume(coroutine.create(function() fn(table.unpack(args, 1, args.n)) end))
end

--@ Moves the clock, one step after the other
function kit.pass(ms)
    local till = world.time + ms
    while true do
        local best = nil
        for i = 1, #world.timers do
            if world.timers[i].at <= till and (not best or world.timers[i].at < world.timers[best].at) then
                best = i
            end
        end
        if not best then
            break
        end
        local timer = table.remove(world.timers, best)
        world.time = math.max(world.time, timer.at)
        timer.fn()
    end
    world.time = till
end

function kit.fire(name, ...)
    for _, fn in ipairs(world.events[name] or {}) do
        run(fn, ...)
    end
end

--@ An event from the game of a player
function kit.net(id, name, ...)
    if not world.net[name] then
        error(name .. " is not open to players")
    end
    source = id
    for _, fn in ipairs(world.events[name] or {}) do
        local args = table.pack(...)
        resume(coroutine.create(function()
            source = id
            fn(table.unpack(args, 1, args.n))
        end))
    end
    source = nil
end

--@ An export, the way a script calls it: under the name of a resource
function kit.call(resource, name, ...)
    local fn = nil
    for _, handler in ipairs(world.events[("__cfx_export_%s_%s"):format(resource, name)] or {}) do
        handler(function(given) fn = given end)
    end
    if not fn then
        error("No such export " .. name .. " in resource " .. resource)
    end
    local before = world.invoking
    world.invoking = world.caller or "some_script"
    local result = table.pack(pcall(fn, ...))
    world.invoking = before
    if not result[1] then
        error(result[2], 0)
    end
    return table.unpack(result, 2, result.n)
end

local function common(options, server)
    world = {
        time = 1000, timers = {}, events = {}, net = {}, exported = {}, sent = {}, lines = {}, convars = {}, commands = {}, keys = {}, told = {},
        page = {}, kvp = options.kvp or {}, bags = options.bags or {}, watchers = {}, folders = options.folders or {}, running = options.running or {},
        mumble = {}, players = {}, licenses = {}, invoking = nil,
    }
    for name, value in pairs(options.convars or {}) do
        world.convars[name] = value
    end
    kit.world = world
    GetCurrentResourceName = function() return "raven_voice" end
    GetInvokingResource = function() return world.invoking end
    IsDuplicityVersion = function() return server end
    GetGameTimer = function() return world.time end
    GetConvar = function(name, usual) return world.convars[name] or usual end
    GetConvarInt = function(name, usual) return math.tointeger(tonumber(world.convars[name])) or usual end
    SetConvar = function(name, value) world.convars[name] = value end
    SetConvarReplicated = SetConvar
    AddConvarChangeListener = function(_, fn) world.convarChanged = fn end
    AddEventHandler = function(name, fn)
        world.events[name] = world.events[name] or {}
        table.insert(world.events[name], fn)
    end
    RegisterNetEvent = function(name, fn)
        world.net[name] = true
        if fn then AddEventHandler(name, fn) end
    end
    TriggerEvent = function(name, ...)
        world.told[#world.told + 1] = { name, ... }
        for _, fn in ipairs(world.events[name] or {}) do fn(...) end
    end
    SetTimeout = function(ms, fn) world.timers[#world.timers + 1] = { at = world.time + math.max(1, ms), fn = function() run(fn) end } end
    CreateThread = function(fn) world.timers[#world.timers + 1] = { at = world.time, fn = function() run(fn) end } end
    Wait = function(ms) coroutine.yield(ms) end
    RegisterCommand = function(name, fn, restricted) world.commands[name] = { fn = fn, restricted = restricted } end
    GetResourceState = function(name) return world.running[name] and "started" or "missing" end
    GetNumResources = function() return #world.folders end
    GetResourceByFindIndex = function(i) return world.folders[i + 1] end
    AddStateBagChangeHandler = function(key, bag, fn)
        world.watchers[key] = world.watchers[key] or {}
        table.insert(world.watchers[key], { bag = bag, fn = fn })
    end
    local function state(id)
        world.bags[id] = world.bags[id] or {}
        local bag = world.bags[id]
        return setmetatable({ set = function(_, key, value)
            world.writes = (world.writes or 0) + 1
            for _, watcher in ipairs(world.watchers[key] or {}) do
                if watcher.bag == "" or watcher.bag == nil or watcher.bag == "player:" .. id then
                    run(watcher.fn, "player:" .. id, key, value)
                end
            end
            bag[key] = value
        end }, { __index = bag })
    end
    kit.state = state
    Player = function(id) return { state = state(id) } end
    exports = setmetatable({}, {
        __call = function(_, name, fn) AddEventHandler("__cfx_export_raven_voice_" .. name, function(set) set(fn) end) end,
    })
    Console = setmetatable({}, { __index = function(_, category)
        return function(part, text, ...)
            if category == "loaded" then return end
            if category == "each" then
                category, part, text = part, text, (...)
                world.lines[#world.lines + 1] = category .. " " .. part .. ": " .. text:format(select(2, ...))
                return
            end
            world.lines[#world.lines + 1] = category .. " " .. part .. ": " .. text:format(...)
        end
    end })
    json = { encode = function(value) return value end, decode = function(value) return value end }
    Config = nil
    load_module("raven_lib/adapters/hooks.lua")
    for _, file in ipairs(FILES.config) do load_module(file) end
    if options.config then options.config(Config) end
end

---@param options? table { convars, players = { id, ... }, bags, folders, config = fn(Config) }
function kit.server(options)
    options = options or {}
    common(options, true)
    for _, id in ipairs(options.players or {}) do world.players[id] = "Player " .. id end
    GetPlayers = function()
        local ids = {}
        for id in pairs(world.players) do ids[#ids + 1] = tostring(id) end
        table.sort(ids, function(a, b) return tonumber(a) < tonumber(b) end)
        return ids
    end
    DoesPlayerExist = function(id) return world.players[tonumber(id)] ~= nil end
    GetPlayerName = function(id) return world.players[tonumber(id)] end
    GetPlayerIdentifierByType = function(id, kind) return world.licenses[id] or world.players[tonumber(id)] and kind .. ":" .. id or nil end
    MumbleSetPlayerMuted = function(id, on) world.mumble[id] = on end
    msgpack = { pack_args = function(...)
        world.packed = (world.packed or 0) + 1
        return table.pack(...)
    end }
    TriggerClientEvent = function(name, id, ...)
        world.count = (world.count or 0) + 1
        if not world.quiet then world.sent[#world.sent + 1] = { name, id, ... } end
    end
    TriggerClientEventInternal = function(name, id, payload) TriggerClientEvent(name, id, table.unpack(payload, 1, payload.n)) end
    for _, file in ipairs(FILES.server) do load_module(file) end
    if options.hooks then options.hooks(Config.Hooks) end
    return world
end

--@ Comes to the server, with the game listening unless late is set
function kit.join(id, late)
    world.players[id] = "Player " .. id
    source = id
    for _, fn in ipairs(world.events.playerJoining) do fn() end
    source = nil
    if not late then kit.net(id, "raven_voice:ready") end
end

function kit.leave(id)
    source = id
    for _, fn in ipairs(world.events.playerDropped) do fn() end
    source = nil
    world.players[id] = nil
    world.bags[id] = nil
end

--@ What was sent since the last time, as "event:player" with the values behind it
function kit.take(filter)
    local out = {}
    for _, entry in ipairs(world.sent) do
        if not filter or entry[1] == filter then out[#out + 1] = entry end
    end
    world.sent = {}
    return out
end

--@ A game. people = { [serverId] = distance }
---@param options? table { convars, kvp, running, config, people, state }
function kit.client(options)
    options = options or {}
    common(options, false)
    world.people = options.people or {}
    world.target, world.targets, world.chosen, world.ears, world.volume, world.effect = 1, { [1] = { channels = {}, players = {} }, [2] = { channels = {}, players = {} } }, nil, {}, {}, {}
    world.sits, world.toServer, world.connected, world.calls = nil, {}, options.connected ~= false, 0
    world.bags[1] = { assignedChannel = 11 }
    for key, value in pairs(options.state or {}) do world.bags[1][key] = value end
    LocalPlayer = { state = kit.state(1) }
    PlayerId = function() return 0 end
    PlayerPedId = function() return 100 end
    GetPlayerServerId = function(player) return player == 0 and 1 or player end
    GetPlayerPed = function(player) return player end
    GetActivePlayers = function()
        local ids = { 0 }
        for id in pairs(world.people) do ids[#ids + 1] = id end
        return ids
    end
    GetEntityCoords = function(ped)
        return setmetatable({ x = ped == 100 and 0 or world.people[ped] or 9999 }, {
            __sub = function(a, b) return setmetatable({ x = a.x - b.x }, { __len = function(v) return math.abs(v.x) end }) end,
        })
    end
    MumbleIsConnected = function() return world.connected and 1 or false end
    MumbleIsPlayerTalking = function() return world.talks and 1 or false end
    MumbleSetTalkerProximity = function(distance) world.reach = distance end
    MumbleGetTalkerProximity = function() return world.reach end
    MumbleGetVoiceChannelFromServerId = function(id)
        if id == 1 then return world.sits or -1 end
        return world.lost and world.lost[id] and -1 or id + 10
    end
    MumbleSetVoiceChannel = function(channel) world.sits = channel end
    MumbleSetVoiceTarget = function(target) world.target = target end
    MumbleClearVoiceTarget = function(target) world.targets[target] = { channels = {}, players = {} } end
    MumbleClearVoiceTargetChannels = function(target) world.targets[target].channels = {} end
    MumbleClearVoiceTargetPlayers = function(target) world.targets[target].players = {} end
    MumbleAddVoiceTargetChannel = function(target, channel) world.calls = world.calls + 1 world.targets[target].channels[channel] = true end
    MumbleRemoveVoiceTargetChannel = function(target, channel) world.calls = world.calls + 1 world.targets[target].channels[channel] = nil end
    MumbleAddVoiceTargetPlayerByServerId = function(target, id) world.targets[target].players[id] = true end
    MumbleRemoveVoiceTargetPlayerByServerId = function(target, id) world.targets[target].players[id] = nil end
    MumbleAddVoiceChannelListen = function(channel) world.ears[channel] = true end
    MumbleRemoveVoiceChannelListen = function(channel) world.ears[channel] = nil end
    MumbleSetVolumeOverrideByServerId = function(id, volume) world.volume[id] = volume ~= -1.0 and volume or nil end
    MumbleSetSubmixForServerId = function(id, effect) world.effect[id] = effect ~= -1 and effect or nil end
    MumbleSetServerAddress = function(address, port) world.address = { address, port } end
    MumbleSetAudioInputIntent = function(intent) world.intent = intent end
    CreateAudioSubmix = function(name) return name == "Radio" and 21 or 22 end
    for _, name in ipairs({ "SetAudioSubmixEffectRadioFx", "SetAudioSubmixEffectParamInt", "SetAudioSubmixOutputVolumes", "AddAudioSubmixOutput", "RequestAnimDict",
        "RemoveAnimDict", "StopAnimTask", "SetControlNormal" }) do _G[name] = function() end end
    TaskPlayAnim = function(_, dict, name) world.moves = dict .. "/" .. name end
    HasAnimDictLoaded = function() return true end
    DoesAnimDictExist = function(dict) return dict ~= "nothing" end
    IsEntityPlayingAnim = function() return world.moves ~= nil end
    IsPedInAnyVehicle = function() return world.drives end
    IsPedShooting = function() return world.shoots end
    IsPlayerDead = function() return world.dead end
    IsPauseMenuActive = function() return world.paused and 1 or false end
    NetworkIsInSpectatorMode = function() return world.watches and 1 or false end
    GetRenderingCam = function() return world.camera or -1 end
    GetHashKey = function(name) return name end
    RegisterKeyMapping = function(name, _, _, key) world.keys[name] = key end
    TriggerServerEvent = function(name, ...) world.toServer[#world.toServer + 1] = { name, ... } end
    SendNUIMessage = function(message) world.page[#world.page + 1] = message end
    RegisterNUICallback = function(name, fn) world.nui = world.nui or {} world.nui[name] = fn end
    GetResourceKvpString = function(key) return world.kvp[key] end
    SetResourceKvp = function(key, value) world.kvp[key] = value end
    GetResourceKvpFloat = function(key) return world.kvp[key] or 0.0 end
    SetResourceKvpFloat = SetResourceKvp
    GetResourceKvpInt = function(key) return world.kvp[key] or 0 end
    SetResourceKvpInt = SetResourceKvp
    for _, file in ipairs(FILES.client) do load_module(file) end
    if options.hooks then options.hooks(Config.Hooks) end
    kit.pass(1)
    return world
end

function kit.command(name, ...)
    run(world.commands[name].fn, 0, { ... })
end

--@ Everything the page was told put together
function kit.shown()
    local all = {}
    for _, message in ipairs(world.page) do
        if message.action == "set" then
            for key, value in pairs(message) do all[key] = value end
        end
    end
    all.action = nil
    return all
end

function kit.openPage()
    local answer
    world.nui.ready({}, function(data) answer = data end)
    answer.now.action = "set"
    world.page[#world.page + 1] = answer.now
    return answer
end

--@ The game copies what goes through an event, the tests do not
function kit.copy(map)
    local out = {}
    for key, value in pairs(map) do out[key] = value end
    return out
end

return kit
