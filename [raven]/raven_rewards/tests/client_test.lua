local world

function GetConvar(_, value) return value end
function GetCurrentResourceName() return "raven_rewards" end
function GetInvokingResource() return world.caller end
function AddEventHandler(name, fn)
    local before = world.handlers[name]
    world.handlers[name] = before and function(...)
        before(...)
        fn(...)
    end or fn
end
function RegisterNetEvent(name, fn) AddEventHandler(name, fn) end
function TriggerServerEvent(name, ...) world.sent[#world.sent + 1] = table.pack(name, ...) end
--@ A thread runs until it waits, that is all the client needs
function CreateThread(fn) assert(coroutine.resume(coroutine.create(fn))) end
function Wait() coroutine.yield() end
function SetTimeout(_, fn) world.late[#world.late + 1] = fn end
function GetGameTimer() return 0 end
function DisableControlAction() end
function SendNUIMessage(message) world.page[#world.page + 1] = message end
function SetNuiFocus(on) world.focus = on end
function RegisterNUICallback(name, fn)
    world.nui[name] = function(data)
        local box = {}
        fn(data, function(value)
            box.count, box.value = (box.count or 0) + 1, value
        end)
        return box
    end
end
function RegisterCommand(name, fn) world.commands[name] = fn end
function RegisterKeyMapping(name, _, _, key) world.keys[name] = key end
function joaat(name) return name end
function GetDisplayNameFromVehicleModel(name) return name:upper() end
function GetLabelText(code) return code == "SULTAN" and "Sultan" or "NULL" end
function IsModelInCdimage() return true end
function GetVehicleClassFromName() return 1 end
function PlayerPedId() return 7 end
function RegisterPedheadshotTransparent() world.heads = world.heads + 1 return 3 end
function UnregisterPedheadshot() world.heads = world.heads - 1 end
function IsPedheadshotReady() return world.ready end
function IsPedheadshotValid() return true end
function GetPedheadshotTxdString() return "head_3" end

local function boot(change)
    world = { handlers = {}, sent = {}, late = {}, page = {}, nui = {}, out = {}, notes = {}, keys = {}, commands = {}, heads = 0, ready = true, loaded = true }
    exports = setmetatable({}, { __call = function(_, name, fn) world.out[name] = fn end })
    Config = nil
    for _, file in ipairs({ "shared/domain/notice", "shared/domain/row", "shared/domain/things", "adapters/hooks" }) do
        load_module("raven_lib/" .. file .. ".lua")
    end
    for _, file in ipairs({ "general", "locale", "events", "features", "rewards" }) do
        load_module("raven_rewards/config/config." .. file .. ".lua")
    end
    if change then
        change(Config)
    end
    for _, file in ipairs({ "days", "features", "book", "rules", "wire" }) do
        load_module("raven_rewards/shared/domain/" .. file .. ".lua")
    end
    load_module("raven_rewards/config/functions/config.functions.client.lua")
    Config.Hooks.Notify = function(text, kind, code) world.notes[#world.notes + 1] = { text, kind, code } end
    Config.Hooks.Took = function(kind) world.took = kind end
    Config.FrameworkLoaded = function() return world.loaded end
    Config.FrameworkLabel = function(name) return "The " .. name end
    load_module("raven_rewards/client/window.lua")
    load_module("raven_rewards/client/main.lua")
end

local function page(more)
    local out = { seconds = 100, left = 500, days = 1, played = 100, first = 20815, length = 31, streak = 1, pass = false, still = false, base = 0, today = {}, calendar = {}, steps = {} }
    for key, value in pairs(more or {}) do
        out[key] = value
    end
    return RewardWire.page.pack(out)
end

local function answer(...)
    world.handlers["raven_rewards:answer"](world.sent[#world.sent][2], ...)
end

local function open()
    world.commands.rewards()
    answer(true, page())
end

test("the command asks the server, the answer opens the window, the command closes it", function()
    boot()
    eq(world.keys, { rewards = "" })
    world.commands.rewards()
    eq({ #world.page, world.focus, table.unpack(world.sent[1], 1, 3) }, { 0, nil, "raven_rewards:do", 1, 2 })
    world.commands.rewards()
    eq(#world.sent, 1)
    answer(true, page())
    local message = world.page[1]
    eq({ message.action, message.page.seconds, message.page.length, world.focus, world.out.isOpen() }, { "open", 100, 31, true, true })
    eq({ world.page[2].action, world.page[2].url }, { "face", "https://nui-img/head_3/head_3" })
    world.commands.rewards()
    eq({ world.page[3].action, world.focus, world.out.isOpen(), world.heads }, { "close", false, false, 0 })
end)

test("the page gets words for what the config names", function()
    boot(function(config)
        config.Calendar.normal = { { give = { vehicle = "sultan", days = 3 } }, { hours = 4, label = "Box", image = "crate", give = { { custom = "points", count = 5 }, { item = "bread" } } } }
        config.Features = { today = false, idle = true }
    end)
    open()
    local message = world.page[1]
    eq(message.has, { today = false, calendar = true, streak = true, idle = true })
    eq({ #message.rewards.today, #message.rewards.normal }, { 0, 2 })
    local car, box = message.rewards.normal[1], message.rewards.normal[2]
    eq({ car.slot, car.days, car.things[1].label, car.things[1].class, car.things[1].days }, { 1, 1, "Sultan", 1, 3 })
    eq({ box.slot, box.hours, box.label, box.image, box.things[1].label, box.things[1].image, box.things[2].label }, { 1004, 4, "Box", "crate", "Shop points", "points", "The bread" })
end)

test("a click sends the number of the reward and nothing else", function()
    boot()
    open()
    local box = world.nui.claim({ kind = "calendar", slot = 3, premium = true, things = { "gold" } })
    eq(table.pack(table.unpack(world.sent[2], 1, world.sent[2].n)), table.pack("raven_rewards:do", 2, 1, 2, 3, 1))
    eq(box.count, nil)
    answer(true, page({ calendar = { 100003 } }))
    eq({ box.count, box.value.ok, box.value.page.calendar, world.took }, { 1, true, { 100003 }, "calendar" })
    answer(true, page())
    eq(box.count, 1)
end)

test("a refused reward says why in words", function()
    boot()
    open()
    local notice = RavenNotice.new(Config.Locale)
    local box = world.nui.claim({ kind = "today", slot = 60 })
    answer(false, page(), notice.pack("no_space", "error"))
    eq({ box.value.ok, box.value.text, box.value.waits, world.took }, { false, Config.Locale.no_space, nil, nil })
    box = world.nui.claim({ kind = "today", slot = 60 })
    answer(false, false, notice.pack("waits", "info"))
    eq({ box.value.page, box.value.text, box.value.waits }, { nil, Config.Locale.waits, true })
end)

test("nonsense of the page is not sent", function()
    boot()
    eq(world.nui.claim({ kind = "today", slot = 60 }).value, { ok = false })
    open()
    for _, data in ipairs({ {}, { kind = "mail", slot = 1 }, { kind = "today", slot = "x" }, { kind = "today", slot = 1.5 } }) do
        eq(world.nui.claim(data).value, { ok = false })
    end
    eq(world.nui.claim("x").value, { ok = false })
    eq(#world.sent, 1)
end)

test("whoever waits when the window closes gets an answer, and a late one opens nothing", function()
    boot()
    open()
    local box = world.nui.claim({ kind = "today", slot = 60 })
    world.nui.close({})
    eq({ box.count, box.value.ok }, { 1, false })
    answer(true, page())
    eq({ box.count, world.out.isOpen() }, { 1, false })
    --@ The server never answered
    box = nil
    world.commands.rewards()
    for _, run in ipairs(world.late) do
        run()
    end
    eq({ world.notes[1][1], world.out.isOpen() }, { Config.Locale.database, false })
    world.commands.rewards()
    answer(true, page())
    eq(world.out.isOpen(), true)
end)

test("it stays closed while another script or a hook says so", function()
    boot()
    open()
    world.caller = "my_cuffs"
    world.out.block(true)
    eq({ world.out.isOpen(), world.out.open() }, { false, false })
    world.handlers.onResourceStop("my_cuffs")
    Config.Hooks.CanOpen = function()
        return false, "Not in the church"
    end
    eq({ world.out.open(), world.notes[1][1] }, { false, "Not in the church" })
    Config.Hooks.CanOpen = nil
    eq(world.out.open(), true)
    world.out.block(true)
    answer(true, page())
    eq(world.out.isOpen(), false)
    world.out.block(false)
    world.loaded = false
    eq(world.out.open(), false)
end)

test("the picture of the character is optional and always given back", function()
    boot(function(config)
        config.Look.face = false
    end)
    open()
    eq({ #world.page, world.heads }, { 1, 0 })
    boot()
    open()
    eq(world.heads, 1)
    world.handlers["esx:onPlayerLogout"]()
    eq({ world.heads, world.out.isOpen(), world.focus }, { 0, false, false })
    open()
    world.handlers.onResourceStop("raven_rewards")
    eq({ world.heads, world.focus }, { 0, false })
end)

test("without a command only scripts open it", function()
    boot(function(config)
        config.Open = false
    end)
    eq({ next(world.commands), next(world.keys) }, { nil, nil })
    world.handlers["raven_rewards:open"]()
    answer(true, page())
    eq(world.out.isOpen(), true)
end)
