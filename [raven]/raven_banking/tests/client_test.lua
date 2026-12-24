local world

local V = {}
V.__index = V
V.__sub = function(a, b)
    return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, V)
end
V.__len = function(a)
    return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z)
end
function vector3(x, y, z)
    return setmetatable({ x = x, y = y, z = z }, V)
end

function GetCurrentResourceName() return "raven_banking" end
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
function CreateThread() end
function SetTimeout(_, fn) world.late[#world.late + 1] = fn end
function Wait() end
function GetGameTimer() return 0 end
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
function PlayerPedId() return 1 end
function GetHashKey(name) return name end
function GetGamePool() return world.objects end
function GetEntityModel(entity) return entity.model end
function GetEntityCoords(entity) return entity == 1 and vector3(0.0, 0.0, 0.0) or entity.coords end
function AddStateBagChangeHandler(_, _, fn) world.bag = fn end

local function boot(change)
    world = { handlers = {}, sent = {}, late = {}, page = {}, nui = {}, out = {}, points = {}, notes = {}, objects = {} }
    GlobalState = {}
    exports = setmetatable({}, { __call = function(_, name, fn) world.out[name] = fn end })
    Config = nil
    for _, file in ipairs({ "shared/domain/notice", "shared/domain/row", "shared/domain/things", "adapters/hooks" }) do
        load_module("raven_lib/" .. file .. ".lua")
    end
    for _, file in ipairs({ "general", "locale", "events", "accounts", "channels" }) do
        load_module("raven_banking/config/config." .. file .. ".lua")
    end
    Config.Places = {
        { name = "atm", channel = "atm", points = vector3(0.0, 0.0, 0.0), models = { "prop_atm_01" } },
        { name = "bank", channel = "branch", label = "The bank", points = vector3(9.0, 0.0, 0.0), jobs = { police = 0 } },
    }
    if change then
        change(Config)
    end
    for _, file in ipairs({ "number", "limits", "move", "wire", "book" }) do
        load_module("raven_banking/shared/domain/" .. file .. ".lua")
    end
    RavenPoints = {
        add = function(p) world.points[#world.points + 1] = p return p end, remove = function() end, clear = function() world.points = {} end,
        refreshBlips = function() end, active = function() return world.active end,
        input = function(_, _, _, fn) world.press = fn end,
    }
    load_module("raven_banking/config/functions/config.functions.client.lua")
    Config.Hooks.Notify = function(text, kind, code) world.notes[#world.notes + 1] = { text, kind, code } end
    Config.Hooks.PlaceName = function() return "Vespucci Boulevard" end
    Config.FrameworkLoaded = function() return true end
    Config.FrameworkJob = function(job) return job or { name = "none", grade = 0 } end
    for _, file in ipairs({ "window", "scan", "main" }) do
        load_module("raven_banking/client/" .. file .. ".lua")
    end
    world.handlers.onClientResourceStart("raven_banking")
end

local MAIN <const>, OWN <const> = 1000482033, 1100332113

local function pack(balance)
    return { BankWire.accounts.pack({ number = MAIN, kind = 1, color = 1, balance = balance or 500, name = "" }), BankWire.accounts.pack({ number = OWN, kind = 2, color = 3, balance = 70, name = "Boat" }) }
end

local function open()
    world.active = world.points[1]
    world.press(world.active)
    world.handlers["raven_banking:show"](1, 1, 1, pack(), 900)
end

local function last()
    return world.sent[#world.sent]
end

test("the key asks the server, and the page gets words for the numbers", function()
    boot()
    eq(#world.points, 2)
    open()
    eq({ world.sent[1][1], world.sent[1][2], world.sent[1][3] }, { "raven_banking:use", 1, 1 })
    local page = world.page[1]
    eq({ page.action, page.screen, page.title, page.cash }, { "open", "atm", "ATM", 900 })
    eq({ page.accounts[1].name, page.accounts[1].main, page.accounts[2].name, page.accounts[2].label }, { "Main account", true, "Boat", "Savings account" })
    eq(page.kinds, {}, "nothing can be opened at an ATM")
    eq(page.rules.open, false)
    eq(world.focus, true)
end)

test("a player who walked on does not get the window", function()
    boot()
    world.active = nil
    world.handlers["raven_banking:show"](1, 1, 1, pack(), 900)
    eq(world.page, {})
    eq(last()[1], "raven_banking:leave")
end)

test("a request gets its own answer, once", function()
    boot()
    open()
    local first = world.nui.withdraw({ number = MAIN, amount = 100 })
    local ask = last()
    eq({ ask[1], ask[3], ask[4], ask[5] }, { "raven_banking:move", BankWire.DOES.withdraw, MAIN, 100 })
    local second = world.nui.people({})
    world.handlers["raven_banking:answer"](ask[2], true, 77, nil, 2500, 10)
    eq({ first.count, first.value.ok, first.value.text, first.value.fee }, { 1, true, "You took out $2,500", 10 })
    eq(second.count, nil)
    world.handlers["raven_banking:answer"](ask[2], true, 77, nil, 2500, 10)
    for _, fn in ipairs(world.late) do
        fn()
    end
    eq(first.count, 1)
    eq({ second.count, second.value.ok }, { 1, false }, "the server never answered")
end)

test("branches are on the map with their name", function()
    boot(function(config)
        config.Places[2].blip = { sprite = 108, color = 2 }
        config.Places[1].blip = { sprite = 1, name = "Cash", enable = false }
    end)
    for _, point in ipairs(world.points) do
        local blip = point.blip
        eq({ blip.enable, blip.name }, point.key == "bank" and { true, "The bank" } or { false, "Cash" })
    end
end)

test("amounts in texts have the sign of the config", function()
    boot(function(config)
        config.Currency = "%฿"
    end)
    world.handlers["raven_banking:notify"](RavenNotice.new(Config.Locale).pack("received", "success", 2500, "Omar B."))
    eq(world.notes[1][1], "%฿2,500 arrived from Omar B.")
end)

test("a no comes as a text", function()
    boot()
    open()
    local box = world.nui.withdraw({ number = MAIN, amount = 60000 })
    world.handlers["raven_banking:answer"](last()[2], false, RavenNotice.new(Config.Locale).pack("most", "error", 50000))
    eq(box.value.ok, false)
    assert(box.value.text:find("50,000", 1, true), box.value.text)
end)

test("what the page sends is made into numbers and texts first", function()
    boot()
    open()
    world.nui.transfer({ number = "x", amount = {}, to = "1.5", note = 5 })
    local ask = last()
    eq({ ask[4] == nil, ask[5] == nil, ask[6], ask[7] == nil }, { true, true, "", true })
    local count = #world.sent
    eq(world.nui.number({ number = "123" }).value.ok, false)
    eq(#world.sent, count, "a number that can not be one is not asked for")
end)

test("the history has places, streets and people", function()
    boot()
    open()
    local box = world.nui.history({ number = MAIN })
    local pack_row = BankWire.history.pack
    world.handlers["raven_banking:answer"](last()[2], true, {
        pack_row({ id = 170000000000001, kind = BankMove.KIND.withdraw, amount = -50, after = 10, channel = 1, place = 1, x = 5, y = 6, who = 0 }),
        pack_row({ id = 170000000000000, kind = BankMove.KIND.transfer, amount = 50, after = 60, channel = 2, place = 2, x = 0, y = 0, who = "Omar B.", other = OWN, person = "Omar B.", note = "rent" }),
        pack_row({ id = 169000000000000, kind = BankMove.KIND.script, amount = 5, channel = 0, place = 0, x = 0, y = 0 }),
    }, true, { 6, 55, 50 }, 7, 1798000000)
    local rows = box.value.rows
    eq({ rows[1].where, rows[1].who == nil, rows[1].at }, { "ATM, Vespucci Boulevard", true, 1700000000 })
    eq({ rows[2].where, rows[2].who, rows[2].other, rows[2].note }, { "The bank", "Omar B.", "110-0-33211-3", "rent" })
    eq({ rows[3].where, rows[3].who, rows[3].after }, {})
    eq({ box.value.more, box.value.days, box.value.count, box.value.today }, { true, { 6, 55, 50 }, 7, 1798000000 })
end)

test("closing answers everybody who waits and tells the server", function()
    boot()
    open()
    local box = world.nui.people({})
    world.nui.close({ idle = true })
    eq({ box.count, box.value.ok, world.focus }, { 1, false, false })
    eq(last()[1], "raven_banking:leave")
    eq(world.notes[1][3], "idle_closed")
    eq(world.nui.withdraw({ number = MAIN, amount = 1 }).value.ok, false)
end)

test("a script can keep it closed until it lets go or stops", function()
    boot()
    open()
    world.caller = "my_cuffs"
    world.out.block(true)
    eq(world.out.isOpen(), false)
    eq(world.press(world.points[1]), false)
    world.handlers.onResourceStop("my_cuffs")
    eq(world.press(world.points[1]), true)
end)

test("ATMs staff found show up once", function()
    boot()
    world.bag(nil, nil, { { 1, 4, 30.0, 0.0, 0.0 } })
    world.bag(nil, nil, { { 1, 4, 30.0, 0.0, 0.0 }, { 1, 5, 60.0, 0.0, 0.0 }, { 77, 6, 0.0, 0.0, 0.0 } })
    eq(#world.points, 4)
    world.handlers["esx:playerLoaded"]({ job = { name = "police", grade = 1 } })
    eq(#world.points, 4)
    eq(world.points[1].canSee(), true)
    world.handlers["esx:setJob"]({ name = "none", grade = 0 })
    local bank
    for _, point in ipairs(world.points) do
        bank = point.key == "bank" and point or bank
    end
    eq(bank.canSee(), false)
end)

test("the scan sends what stands around", function()
    boot()
    world.objects = { { model = "prop_atm_01", coords = vector3(5.0, 0.0, 1.0) }, { model = "prop_atm_01", coords = vector3(500.0, 0.0, 1.0) }, { model = "prop_bin", coords = vector3(1.0, 0.0, 1.0) } }
    world.handlers["raven_banking:scan"]()
    eq(last()[2], { 1, 5.0, 0.0, 2.0 })
end)
