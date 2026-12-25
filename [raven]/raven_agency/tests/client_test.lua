local world

local V = {}
V.__index = V
V.__sub = function(a, b)
    return setmetatable({ x = a.x - b.x }, V)
end
V.__len = function(v)
    return math.abs(v.x)
end

local function boot()
    world = { events = {}, commands = {}, nui = {}, sent = {}, page = {}, timers = {}, now = 100000, others = {} }
    AddEventHandler = function(name, fn)
        world.events[name] = fn
    end
    RegisterNetEvent = AddEventHandler
    TriggerServerEvent = function(name, ...)
        world.sent[#world.sent + 1] = { name:gsub("raven_agency:", ""), ... }
    end
    RegisterCommand = function(name, fn)
        world.commands[name] = fn
    end
    RegisterKeyMapping = function() end
    RegisterNUICallback = function(name, fn)
        world.nui[name] = fn
    end
    SendNUIMessage = function(message)
        world.page[#world.page + 1] = message
    end
    SetNuiFocus = function(on)
        world.focus = on
    end
    SetTimeout = function(ms, fn)
        world.timers[#world.timers + 1] = { at = world.now + ms, fn = fn }
    end
    GetGameTimer = function()
        return world.now
    end
    IsPauseMenuActive = function()
        return false
    end
    GetControlInstructionalButton = function()
        return "t_E"
    end
    joaat = function()
        return 1
    end
    vector3 = function(x)
        return setmetatable({ x = x }, V)
    end
    vec3 = vector3
    PlayerId = function()
        return 0
    end
    PlayerPedId = function()
        return 0
    end
    GetPlayerPed = function(player)
        return player
    end
    GetPlayerServerId = function(player)
        return player + 1000
    end
    GetActivePlayers = function()
        local out = { 0 }
        for player in ipairs(world.others) do
            out[#out + 1] = player
        end
        return out
    end
    GetEntityCoords = function(ped)
        return vector3(world.others[ped] or 0.0)
    end
    GetCurrentResourceName = function()
        return "raven_agency"
    end
    PlaySoundFrontend = function() end
    GetResourceState = function()
        return "missing"
    end
    TriggerEvent = function() end
    Config = nil
    for _, path in ipairs({
        "raven_lib/shared/domain/row.lua", "raven_lib/adapters/hooks.lua", "raven_agency/config/config.general.lua", "raven_agency/config/config.locale.lua",
        "raven_agency/config/config.events.lua", "raven_agency/config/config.features.lua", "raven_agency/config/config.agencies.lua", "raven_agency/config/config.duty.lua",
        "raven_agency/config/config.members.lua", "raven_agency/shared/domain/features.lua", "raven_agency/shared/domain/settings.lua", "raven_agency/shared/domain/book.lua",
        "raven_agency/shared/domain/wire.lua", "raven_agency/config/functions/config.functions.client.lua", "raven_agency/client/keys.lua", "raven_agency/client/screen.lua",
        "raven_agency/client/invite.lua", "raven_agency/client/window.lua",
    }) do
        load_module(path)
    end
    world.nui.ready({}, function() end)
    AgencyWindow.agency("police")
end

local function wait(ms)
    world.now = world.now + ms
    local due = {}
    for i = #world.timers, 1, -1 do
        if world.timers[i].at <= world.now then
            table.insert(due, 1, table.remove(world.timers, i).fn)
        end
    end
    for _, fn in ipairs(due) do
        fn()
    end
end

local function fire(name, ...)
    world.events["raven_agency:" .. name](...)
end

--@ How often the server was told, and the last one
local function sent(name)
    local count, last = 0, nil
    for _, message in ipairs(world.sent) do
        if message[1] == name then
            count, last = count + 1, message
        end
    end
    return count, last
end

local function press(name)
    world.commands["+raven_agency_" .. name]()
end

local function board()
    return { setup = { mark = "a", grades = {} }, crew = {}, now = 1 }
end

local function ask()
    fire("invited", "Police", "Cadet", "Mara", 20)
end

test("the keys of an invitation count once somebody had the time to see it", function()
    boot()
    ask()
    press("yes")
    wait(300)
    press("yes")
    eq({ sent("reply"), AgencyInvite.open() }, { 0, true })
    wait(800)
    press("yes")
    local count, last = sent("reply")
    eq({ count, last[2] }, { 1, true })
end)

test("the press that answers does nothing else", function()
    boot()
    ask()
    wait(1200)
    press("no")
    eq(AgencyInvite.open(), true)
    wait(200)
    eq(AgencyInvite.open(), true)
    press("yes")
    eq((sent("reply")), 1)
    wait(400)
    eq(AgencyInvite.open(), false)
end)

test("the nearest players are sent, never more than fit", function()
    boot()
    for i = 1, 60 do
        world.others[i] = 100.0 - i
    end
    local text = AgencyInvite.around()
    eq({ text:sub(1, 14), select(2, text:gsub("%d+", "")), #text <= 200 }, { "1060,1059,1058", 32, true })
    AgencyWindow.open()
    fire("answer", 1, board())
    world.nui.ask({ name = "near", options = { ids = "1" } }, function() end)
    local _, last = sent("ask")
    eq(last[4], { ids = text })
end)

test("closed and opened again before the first answer: the second one counts", function()
    boot()
    AgencyWindow.open()
    AgencyWindow.close()
    AgencyWindow.open()
    fire("answer", 1, board())
    eq({ AgencyWindow.isOpen(), (sent("close")) }, { false, 0 })
    fire("answer", 2, board())
    eq({ AgencyWindow.isOpen(), world.focus, (sent("close")) }, { true, true, 0 })
end)

test("an answer that comes long after it was given up tells the server that nothing is open", function()
    boot()
    AgencyWindow.open()
    wait(10000)
    eq(AgencyWindow.isOpen(), false)
    fire("answer", 1, board())
    eq({ AgencyWindow.isOpen(), (sent("close")) }, { false, 1 })
    AgencyWindow.open()
    wait(10000)
    AgencyWindow.open()
    fire("answer", 3, board())
    fire("answer", 2, board())
    eq({ AgencyWindow.isOpen(), (sent("close")) }, { true, 1 })
end)

test("an answer for an agency they are not in any more opens nothing", function()
    boot()
    AgencyWindow.open()
    AgencyWindow.agency("ambulance")
    fire("answer", 1, board())
    eq({ AgencyWindow.isOpen(), (sent("close")) }, { false, 1 })
end)
