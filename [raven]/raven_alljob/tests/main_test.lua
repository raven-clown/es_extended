local world

vector3 = function(x, y, z) return { x = x, y = y, z = z } end
vec3 = vector3
json = json or { decode = function() return {} end, encode = function() return "{}" end }

local function scripts(manifest, block)
    local list = {}
    for path in manifest:match(block .. "%s*(%b{})"):gmatch('"([^"]+)"') do
        list[#list + 1] = path
    end
    return list
end

local function run(manifest, block, skip)
    for _, path in ipairs(scripts(manifest, block)) do
        if path ~= "@oxmysql/lib/MySQL.lua" and path ~= "@raven_core/console.lua" and path ~= skip then
            load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_alljob/" .. path)
        end
    end
end

local CATALOG <const> = {
    work_stone = { label = "Stone", weight = 1, limit = -1 },
    coin_exp = { label = "Coin", weight = 0, limit = -1 },
    gloves = { label = "Gloves", weight = 0, limit = -1 },
    card_vip = { label = "VIP", weight = 0, limit = -1 },
}

local function xplayer(id)
    local p = { source = id, identifier = "char:" .. id, inv = { gloves = 1, card_vip = 1 } }
    p.getName = function() return "Player" .. id end
    p.getInventoryItem = function(name) return { name = name, count = p.inv[name] or 0 } end
    p.addInventoryItem = function(name, n) p.inv[name] = (p.inv[name] or 0) + n return true end
    p.removeInventoryItem = function(name, n) p.inv[name] = (p.inv[name] or 0) - n end
    p.getWeight = function() return 0 end
    p.getMaxWeight = function() return world.maxWeight end
    return p
end

local function load(tweak)
    world = { time = 100000, answers = {}, handlers = {}, sent = {}, logs = {}, maxWeight = 100, rows = {}, players = { [1] = xplayer(1) }, threads = {} }
    Config = nil
    GetGameTimer = function() return world.time end
    GetResourceState = function() return "missing" end
    GetResourceKvpString = function() return nil end
    GetCurrentResourceName = function() return "raven_alljob" end
    CreateThread = function(fn) world.threads[#world.threads + 1] = fn end
    Wait = function() end
    joaat = function(name) return #tostring(name) end
    promise = { new = function() local p = {} p.resolve = function(_, v) p.v = v end return p end }
    Citizen = { Await = function(p) return p.v end }
    AddEventHandler = function(name, fn) world.handlers[name] = fn end
    RegisterNetEvent = AddEventHandler
    TriggerClientEvent = function(...) world.sent[#world.sent + 1] = { ... } end
    GetPlayerPed = function(id) return id end
    GetPlayerName = function(id) return "Player" .. id end
    GetEntityCoords = function() return world.pos end
    GetVehiclePedIsIn = function() return 0 end
    GetEntityHealth = function() return 200 end
    MySQL = {
        query = setmetatable({ await = function() return world.rows end }, { __call = function() end }),
        scalar = { await = function() end },
    }
    exports = { raven_core = { getSharedObject = function()
        return {
            GetPlayerFromId = function(id) return world.players[id] end,
            GetItems = function() return CATALOG end,
            DiscordLog = function(_, title, colour, message) world.logs[#world.logs + 1] = { title, colour, message } end,
            RegisterServerCallback = function(name, fn) world.answers[name] = fn end,
        }
    end } }
    setmetatable(exports, { __call = function() end })
    local manifest = __read("raven_alljob/fxmanifest.lua")
    for _, path in ipairs(scripts(manifest, "shared_scripts")) do
        load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_alljob/" .. path)
        if path == "config/config.jobs.lua" then
            Config.Jobs = {
                { id = "mine", label = "Mine", coords = vector3(0.0, 0.0, 0.0), radius = 25.0, item = "work_stone", amount = 2, duration = 2000, xp = 100, needs = { { item = "gloves", breaks = 100 } }, bonus = { { item = "coin_exp", amount = 1, chance = 100 } } },
                { id = "deep", label = "Deep", coords = vector3(500.0, 0.0, 0.0), radius = 25.0, item = "work_stone", amount = 1, vip = true, needs = { "gloves", "lamp" }, requires = { mine = 5 } },
                { id = "hidden", label = "Hidden", coords = vector3(900.0, 0.0, 0.0), radius = 25.0, item = "work_stone", secret = true, requires = { mine = 9 } },
            }
            if tweak then
                tweak()
            end
        end
    end
    run(manifest, "server_scripts")
    AllJobStore.init()
    load_module("raven_alljob/client/view.lua")
    world.catalog = AllJobCatalog.build(Config)
    world.view = AllJobView.new(world.catalog, function(name) return CATALOG[name] and CATALOG[name].label or name end, Config)
    world.pos = vector3(0.0, 0.0, 0.0)
end

local function ask(name, ...)
    world.time = world.time + 1500
    local out
    world.answers["raven_alljob:" .. name](1, function(...) out = table.pack(...) end, ...)
    return table.unpack(out, 1, out.n)
end

local function stand(index)
    local p = world.catalog.jobs.mine.points[index]
    world.pos = vector3(p.x, p.y, 0.0)
end

local function said(...)
    local text, _, key = RavenNotice.new(Config.Locale).read(...)
    return key or text
end

test("the_board_is_rebuilt_from_numbers", function()
    load()
    world.rows = { { track = "mine", xp = 150, gathered = 7 } }
    local sent = ask("board")
    eq(#sent.jobs, 2)
    eq(sent.xp, { 150, 7, 0, 0, 0, 0 })
    eq(sent.jobs[1], { 1, false })
    eq(sent.jobs[2], { 2, { { 2, 2 }, { 3, 1, 2 } } })
    local board = world.view.board(sent)
    local mine, deep = board.jobs[1], board.jobs[2]
    eq({ mine.id, mine.label, mine.itemLabel, mine.bonusLabel, mine.level, mine.into, mine.gathered, mine.locked }, { "mine", "Mine", "Stone", "Coin", 2, 50, 7, false })
    eq(deep.locked, true)
    eq(deep.reasons, {
        { kind = "item", item = "lamp", label = "lamp" },
        { kind = "level", job = "mine", label = "Mine", level = 5, have = 2 },
    })
    eq({ board.vip, board.levels, board.current }, { true, true, nil })
    eq(ask("board") ~= 1, true)
    world.time = world.time - 1500
    eq(ask("board"), 1)
end)

test("a_gather_pays_out_and_the_client_reads_it", function()
    load()
    local job = world.catalog.jobs.mine
    local entered = ask("enter", "mine")
    eq({ entered.xp, entered.gathered, entered.waits }, { 0, 0, {} })
    eq(AllJobWire.readTrunk(entered.trunk), { state = "off", final = true })
    local session = world.view.session(job, entered.xp, entered.gathered)
    eq({ session.label, session.itemLabel, session.progress.level, session.duration }, { "Mine", "Stone", 1, 2000 })
    stand(1)
    local started = ask("start", "mine", 1)
    eq(started.duration, 2000)
    world.time = world.time + 600
    local out = ask("finish", started.token)
    eq({ out.xp, out.gained, out.gathered }, { 100, 100, 2 })
    eq(AllJobWire.readGiven(job, out.given, function(n) return n end), {
        { item = "work_stone", label = "work_stone", trunk = 0, player = 2, lost = 0 },
        { item = "coin_exp", label = "coin_exp", trunk = 0, player = 1, lost = 0 },
    })
    eq(out.broke, { 1 })
    eq(AllJobWire.needOf(job, 1), "gloves")
    eq(world.view.leveled(out.xp - out.gained, out.xp), true)
    eq({ world.players[1].inv.work_stone, world.players[1].inv.gloves }, { 2, 0 })
    eq(world.logs[1][1], "Broke")
    eq(ask("start", "mine", 1), { locked = { { 2, 1 } } })
end)

test("a_refusal_is_the_number_of_a_text", function()
    load()
    eq(said(ask("start", "mine", 1)), "err_failed")
    ask("enter", "mine")
    world.pos = vector3(0.0, 0.0, 0.0)
    stand(1)
    world.pos.x = world.pos.x + 6.0
    local answer = ask("start", "mine", 1)
    eq(math.type(answer), "integer")
    eq(said(answer), "err_far")
    stand(1)
    world.maxWeight = 0
    local started = ask("start", "mine", 1)
    world.time = world.time + 600
    eq(said(ask("finish", started.token).err), "err_full")
end)

test("the_hooks_can_stop_a_gather_and_change_what_it_gives", function()
    load()
    ask("enter", "mine")
    stand(1)
    Config.Hooks.WillGather = function() return false, "Not today" end
    eq(said(ask("start", "mine", 1)), "Not today")
    Config.Hooks.WillGather = function() return false, "err_tool" end
    eq(said(ask("start", "mine", 1)), "err_tool")
    Config.Hooks.WillGather = nil
    Config.Hooks.GatherItems = function(_, _, items) return { { item = items[1].item, count = 5 }, { item = "gloves", count = 0 } } end
    local started = ask("start", "mine", 1)
    world.time = world.time + 600
    eq(ask("finish", started.token).given, { { 0, 0, 5, 0 } })
end)

test("a_kind_of_log_can_be_turned_off", function()
    load()
    Config.Logs = { ["Lost"] = false, ["Broke"] = "red" }
    Config.FrameworkLog("Lost", "x")
    Config.FrameworkLog("Broke", "y")
    eq(world.logs, { { "Broke", "red", "y" } })
end)

test("a_trunk_status_keeps_its_words_and_a_rule_of_your_own", function()
    load()
    local W = AllJobWire
    eq(W.readTrunk(W.trunk.pack({ state = "wrong", why = "boat" })), { state = "wrong", why = "boat" })
    eq(W.readTrunk(W.trunk.pack({ state = "wrong", why = "my_rule" })), { state = "wrong", why = "my_rule" })
    eq(W.trunk.pack({ state = "wrong", why = "boat" }), { 4 - 1, 7 })
    eq(W.readTrunk(W.trunk.pack({ state = "linked", plate = "A 1", used = 5, capacity = 5, mode = "weight", where = "garage" })), { state = "linked", plate = "A 1", used = 5, capacity = 5, mode = "weight", where = "garage", full = true })
end)

test("a_spot_is_used_before_a_hook_that_waits_can_hold_it_open", function()
    load(function()
        Config.Jobs[1].needs = { "gloves" }
        Config.Jobs[1].respawn = 60000
    end)
    ask("enter", "mine")
    stand(1)
    local again
    Config.Hooks.GatherItems = function()
        again = said(ask("start", "mine", 1))
        return {}
    end
    local started = ask("start", "mine", 1)
    world.time = world.time + 600
    eq(said(ask("finish", started.token)), "err_failed")
    eq(again, "err_growing")
    Config.Hooks.GatherItems = nil
    eq(type(ask("start", "mine", 1)), "table", "a gather that gave nothing leaves the spot free")
end)

test("a_vip_rule_that_waits_does_not_pay_a_spot_twice", function()
    load(function()
        Config.Jobs[1].needs = { "gloves" }
        Config.Jobs[1].respawn = 60000
    end)
    ask("enter", "mine")
    stand(1)
    local started, inner = ask("start", "mine", 1), nil
    local vip = Config.Hooks.HasVip
    Config.Hooks.HasVip = function(...)
        if inner == nil then
            inner = false
            local again = ask("start", "mine", 1)
            world.time = world.time + 600
            inner = ask("finish", again.token)
        end
        return vip(...)
    end
    world.time = world.time + 600
    eq(said(ask("finish", started.token)), "err_growing")
    eq({ inner.gathered, world.players[1].inv.work_stone }, { 2, 2 })
end)
