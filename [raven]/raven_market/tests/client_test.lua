local world

function vector3(x, y, z)
    return { x = x, y = y, z = z }
end
function GetConvar(_, value) return value end
function GetCurrentResourceName() return "raven_market" end
function GetInvokingResource() return world.caller end
function AddEventHandler(name, fn)
    local before = world.handlers[name]
    world.handlers[name] = before and function(...)
        before(...)
        fn(...)
    end or fn
end
function RegisterNetEvent(name, fn)
    world.net[name] = true
    AddEventHandler(name, fn)
end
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
function joaat(name) return name end
function GetDisplayNameFromVehicleModel(name) return name:upper() end
function GetLabelText(code) return code == "BALLER2" and "Baller" or "NULL" end
function IsModelInCdimage(name) return name ~= "nocar" end
function GetVehicleClassFromName() return 2 end

local function boot(change, gangs)
    world = { handlers = {}, net = {}, sent = {}, late = {}, page = {}, nui = {}, out = {}, points = {}, notes = {}, keys = {}, hooks = {} }
    exports = setmetatable({}, { __call = function(_, name, fn) world.out[name] = fn end })
    Config = nil
    for _, file in ipairs({ "shared/domain/notice", "shared/domain/row", "shared/domain/things", "adapters/hooks" }) do
        load_module("raven_lib/" .. file .. ".lua")
    end
    for _, file in ipairs({ "config.general", "config.locale", "config.events", "config.features", "config.places", "goods/shops", "goods/gangs" }) do
        load_module("raven_market/config/" .. file .. ".lua")
    end
    if change then
        change(Config)
    end
    for _, file in ipairs({ "features", "price", "goods", "cart", "places", "wire", "book" }) do
        load_module("raven_market/shared/domain/" .. file .. ".lua")
    end
    RavenPoints = {
        add = function(p) world.points[#world.points + 1] = p end, clear = function() world.points = {} end, refreshBlips = function() world.blips = (world.blips or 0) + 1 end,
        input = function(name, _, key, fn) world.keys[key] = { name = name, press = fn } end, active = function() return world.active end,
    }
    load_module("raven_market/config/functions/config.functions.client.lua")
    Config.Hooks.Notify = function(text, kind, code) world.notes[#world.notes + 1] = { text, kind, code } end
    Config.Hooks.Bought = function(what) world.bought = what end
    Config.FrameworkLoaded = function() return true end
    Config.FrameworkJob = function(job) return job or { name = "none", grade = 0 } end
    Config.FrameworkItemLabel = function(name) return "The " .. name end
    Config.FrameworkItemWeight = function(name) return name == "food_bread" and 2 or 1, name == "food_bread" and 40 or nil end
    world.bag = { weight = 7, max = 30, have = { food_bread = 3, tool_phone = 1 } }
    Config.FrameworkBag = function() return world.bag end
    Config.GangsHere = function() return world.gangs end
    world.gangs = gangs
    load_module("raven_market/client/window.lua")
    load_module("raven_market/client/main.lua")
    world.handlers.onClientResourceStart("raven_market")
end

--@ An event of the server: the game only delivers it to a resource that registered it
local function server(name, ...)
    if not world.net[name] then
        error(name .. " comes from the server and is not registered", 2)
    end
    world.handlers[name](...)
end

local function stand(name)
    world.active = { key = name }
end

local function seen()
    local out = {}
    for _, p in ipairs(world.points) do
        if p.canSee() then
            out[p.key] = true
        end
    end
    return out
end

local function openShop()
    stand("general")
    world.keys.E.press(world.active)
    server("raven_market:window", 1, { 900, 5000, { 2 } })
end

local function openGang(index, page)
    stand(Config.Places[index].name)
    world.keys.E.press(world.active)
    server("raven_market:window", index, { { MarketWire.gangs.pack({ id = 7, name = "Vagos", tickets = 40, level = 1, may = true }) }, 7, page })
end

local ONE <const> = { { n = 1, times = 1 } }
local MINE <const> = { { id = 7, type = "gang", tag = "LSV" } }

test("places show only for who may use them", function()
    boot()
    eq(seen(), { general = true })
    boot(nil, MINE)
    eq(seen(), { general = true, gang_shop = true, gang_welfare = true, gang_rewards = true })
    boot(nil, {})
    eq(seen(), { general = true, gang_rewards = true })
    boot(nil, { { id = 7, type = "mc", tag = "LSV" } })
    eq(seen(), { general = true, gang_rewards = true })
    boot()
    server("esx:setJob", { name = "police", grade = 1, onDuty = false })
    eq(seen(), { general = true })
    server("esx:setJob", { name = "police", grade = 1, onDuty = true })
    eq(seen(), { general = true, police = true })
end)

test("a new gang shows its places", function()
    boot(nil, {})
    eq(seen().gang_shop, nil)
    world.gangs = MINE
    world.handlers["raven_gangsystem:gang"]()
    eq(seen().gang_shop, true)
end)

test("the page gets words for the numbers", function()
    boot()
    openShop()
    eq(world.sent[1], { "raven_market:open", 1, n = 2 })
    local page = world.page[1]
    eq({ page.screen, page.title, page.cash, page.bank, page.tax, page.pay }, { "shop", "General store", 900, 5000, 5, { cash = true, bank = true } })
    eq(page.goods[1], { n = 1, kind = "item", name = "food_bread", label = "The food_bread", count = 1, price = 15, max = 100, category = "food", weight = 2, limit = 40 })
    eq({ page.bag.weight, page.bag.max, page.bag.have[1], page.lines }, { 7, 30, { 1, 3 }, 20 })
    eq(page.goods[2].n, 3)
    eq(#page.goods, 6)
    eq(world.focus, true)
end)

test("goods for another job are shut", function()
    boot(function(config)
        config.Shops.general.goods[1].jobs = { police = 1 }
    end)
    openShop()
    eq(world.page[1].goods[1].shut, true)
    eq(world.page[1].goods[2].shut, nil)
end)

test("a click goes to the server, and its answer back to the page", function()
    boot()
    openShop()
    local box = world.nui.buy({ lines = { { n = 1, times = 3.0 }, { n = 3, times = 2 } }, way = "bank" })
    local sent = world.sent[#world.sent]
    eq(sent, { "raven_market:do", sent[2], MarketWire.DOES.buy, { 1, 3, 3, 2 }, 2, n = 5 })
    server("raven_market:answer", sent[2], true)
    eq(box, { count = 1, value = { ok = true } })
    eq({ #world.bought.goods, world.bought.goods[1] }, { 2, { kind = "item", name = "food_bread", count = 3 } })
    world.bought = nil
    box = world.nui.buy({ lines = ONE, way = "cash" })
    local notice = RavenNotice.new(Config.Locale)
    server("raven_market:answer", world.sent[#world.sent][2], false, notice.pack("no_cash", "error", 12500))
    eq(box.value, { ok = false, text = "You are $12,500 short in cash" })
    eq(world.bought, nil)
end)

test("a cart with something wrong in it never leaves the client", function()
    boot()
    openShop()
    local before = #world.sent
    for _, lines in ipairs({ {}, { { n = 99, times = 1 } }, { { n = 1 } }, { "x" }, { { n = 1, times = 1.5 } } }) do
        eq(world.nui.buy({ lines = lines }).value, { ok = false })
    end
    eq(world.nui.buy({}).value, { ok = false })
    eq(#world.sent, before)
end)

test("the page hears once about a bag that changed several times", function()
    boot()
    openShop()
    local before = #world.page
    world.bag = { weight = 9, max = 30, have = { food_bread = 4 } }
    for _ = 1, 3 do
        world.handlers["esx:addInventoryItem"]("food_bread", 4)
    end
    eq(#world.late, 1)
    world.late[1]()
    eq({ #world.page, world.page[#world.page].bag }, { before + 1, { weight = 9, max = 30, have = { { 1, 4 } } } })
end)

test("the bag also changes when the core sends the item events from the server", function()
    for _, name in ipairs({ "esx:addInventoryItem", "esx:removeInventoryItem" }) do
        boot()
        openShop()
        server(name, "food_bread", 4)
        eq(#world.late, 1, name)
    end
end)

test("without an answer the page hears it once", function()
    boot()
    openShop()
    local box = world.nui.buy({ lines = ONE, way = "cash" })
    world.late[#world.late]()
    eq(box, { count = 1, value = { ok = false, text = Config.Locale.database } })
    server("raven_market:answer", world.sent[#world.sent][2], true)
    eq(box.count, 1)
end)

test("fast clicks never go over the limit of the server", function()
    boot()
    openShop()
    --@ The way the core counts: burst at once, then one every refill ms
    local now, tokens, seen = 0, Config.RateLimit.burst, 0
    local later = {}
    GetGameTimer = function() return now end
    local real = SetTimeout
    SetTimeout = function(ms, fn) later[#later + 1] = { at = now + ms, fn = fn } end
    local before = #world.sent
    for step = 1, 400 do
        now = step * 50
        for i = #later, 1, -1 do
            if later[i].at <= now then
                table.remove(later, i).fn()
            end
        end
        tokens = math.min(Config.RateLimit.burst, tokens + 50 / Config.RateLimit.refill)
        for _ = before + seen + 1, #world.sent do
            tokens, seen = tokens - 1, seen + 1
            eq(tokens >= 0, true, "request " .. seen)
        end
        if step <= 30 then
            world.nui.buy({ lines = ONE, way = "cash" })
        end
    end
    eq(seen, 30)
    GetGameTimer, SetTimeout = function() return 0 end, real
end)

test("an answer for something the player does not look at any more is still told", function()
    boot(nil, MINE)
    openGang(3, nil)
    world.nui.tell({ text = "Not now" })
    world.nui.tell({ text = "It is yours", ok = true })
    world.nui.tell({ text = 5 })
    eq(world.notes, { { "Not now", "error" }, { "It is yours", "success" } })
end)

test("a request of another popup never leaves the client", function()
    boot(nil, MINE)
    openShop()
    local before = #world.sent
    for _, name in ipairs({ "gangbuy", "sign", "take", "reward", "gang" }) do
        eq(world.nui[name]({ n = 1, id = 7 }).value, { ok = false })
    end
    eq(#world.sent, before)
end)

test("walking away closes, and who walked on before the answer sees nothing", function()
    boot()
    openShop()
    world.points[1].onExit()
    eq(world.focus, false)
    eq(world.sent[#world.sent][1], "raven_market:close")
    world.keys.E.press(world.active)
    stand("police")
    local pages = #world.page
    server("raven_market:window", 1, { 1, 1, {} })
    eq(#world.page, pages)
end)

test("closing answers everybody who waits", function()
    boot()
    openShop()
    local box = world.nui.buy({ lines = ONE, way = "cash" })
    world.nui.close({ idle = true })
    eq(box.value, { ok = false })
    eq(world.notes[1][3], "idle_closed")
end)

test("another key only for one place", function()
    boot(function(config)
        config.Places[1].key = "g"
    end)
    eq({ world.keys.G.name, world.keys.E.name }, { "raven_market_g", "raven_market" })
    eq(world.points[1].text, "[G] Shop")
    stand("general")
    world.keys.E.press(world.active)
    eq(#world.sent, 0)
    world.keys.G.press(world.active)
    eq(#world.sent, 1)
end)

test("the gang shop names vehicles", function()
    boot(nil, MINE)
    openGang(3, true)
    local page = world.page[1]
    eq({ page.gangs[1].name, page.gang, page.gangs[1].tickets }, { "Vagos", 7, 40 })
    local car = page.goods[#page.goods]
    eq({ car.kind, car.label, car.class, car.to, car.level }, { "vehicle", "Baller", 2, "both", 3 })
end)

test("the welfare and the rewards in words", function()
    boot(nil, MINE)
    openGang(4, { signs = 1, mine = false, why = "welfare_days", names = { { "Bo", 5 } }, store = { { 1, "food_bread", 4 } }, levels = { { 3, true, false, false, { { 1, "food_bread", 50 } } }, { 9, false, true, "Cartel", {} } } })
    local page = world.page[1].page
    eq(page.why, Config.Locale.welfare_days)
    eq({ page.names[1].name, page.store[1].label, page.store[1].id, page.levels[1].goods[1].label, page.levels[2].tier }, { "Bo", "The food_bread", 1, "The food_bread", "Cartel" })
    world.nui.close({})
    openGang(5, { MarketWire.rewards.pack({ id = 3, kind = 4, name = "baller2", count = 1, place = 1, board = "Kills" }) })
    eq({ world.page[#world.page].page[1].thing.label, world.page[#world.page].page[1].id }, { "Baller", 3 })
    server("raven_market:gangs", {}, 7, {})
    eq(world.page[#world.page].page, {})
end)

test("block closes and keeps closed until everybody let go", function()
    boot()
    openShop()
    world.caller = "handcuffs"
    world.out.block(true)
    eq(world.out.isOpen(), false)
    eq(world.out.open("general"), false)
    world.handlers.onResourceStop("handcuffs")
    eq(world.out.open("general"), true)
    eq(world.out.open("nope"), false)
end)

test("getPlaces tells what the player can see", function()
    boot()
    eq(#world.out.getPlaces(), 1)
end)
