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

local world

function GetGameTimer() return world.time end
function GetConvar(_, default) return default end
function GetCurrentResourceName() return "raven_stealjobs" end
function GetResourceState(name) return (name == "raven_minigames" or name == "raven_police" and world.board or name == "raven_core" and world.core) and "started" or "missing" end
function RegisterCommand(name, fn, restricted) world.commands[name] = restricted and fn end
GlobalState = { set = function(_, name, value) world.state[name] = value end }
function CreateThread(fn) world.threads[#world.threads + 1] = coroutine.create(fn) end
function Wait(ms) coroutine.yield(ms) end
function AddEventHandler(name, fn) world.handlers[name] = fn end
function RegisterNetEvent(name, fn) world.handlers[name] = fn end
function TriggerClientEvent(name, target, ...) world.sent[#world.sent + 1] = { name, target, ... } end
function GetPlayers()
    local out = {}
    for id in pairs(world.players) do
        out[#out + 1] = tostring(id)
    end
    return out
end
function GetPlayerName(id) return world.players[id] and "Player" .. id end
function GetPlayerPed(id) return world.players[tonumber(id)] and tonumber(id) + 100 or 0 end
function GetEntityCoords(ped) return world.coords[ped - 100] end
function GetEntityHealth(ped) return world.dead[ped - 100] and 0 or 200 end
function GetVehiclePedIsIn(ped) return world.driving[ped - 100] and 9 or 0 end
function GetPlayerRoutingBucket() return 0 end
function Player() return { state = {} } end

Citizen = { CreateThreadNow = function(fn)
    local thread = coroutine.create(fn)
    assert(coroutine.resume(thread))
    if coroutine.status(thread) ~= "dead" then
        world.threads[#world.threads + 1] = thread
    end
end }

MySQL = {
    ready = function(cb) Citizen.CreateThreadNow(cb) end,
    query = { await = function(sql) return sql:find("SELECT") and world.rows or {} end },
    update = { await = function(sql, values)
        if world.dbDown then
            error("no database")
        end
        world.writes[#world.writes + 1] = { sql:match("^%u+"), table.unpack(values) }
        return 1
    end },
}

local now = 1800000000
os.time = function(date) return date and 0 or now + math.floor((world.time - 100000) / 1000) end

local ITEMS = { copper = { label = "Copper", weight = 1 }, pliers = { label = "Pliers", weight = 1 }, gas = { label = "Gas", weight = 1 }, ring = { label = "Ring", weight = 1 } }

local function player(id, identifier)
    local p = { source = id, identifier = identifier, job = { name = "unemployed", grade = 0 }, items = {}, money = {}, max = 30 }
    p.getName = function() return "Name" .. id end
    p.getInventoryItem = function(name) return ITEMS[name] and { name = name, count = p.items[name] or 0 } or nil end
    p.addInventoryItem = function(name, n) p.items[name] = (p.items[name] or 0) + n return true end
    p.removeInventoryItem = function(name, n)
        if (p.items[name] or 0) < n then
            return false
        end
        p.items[name] = p.items[name] - n
        return true
    end
    p.getAccount = function(name) return { money = p.money[name] or 0 } end
    p.addAccountMoney = function(name, n) p.money[name] = (p.money[name] or 0) + n return true end
    p.hasWeapon = function() return false end
    p.getWeight = function()
        local sum = 0
        for _, count in pairs(p.items) do
            sum = sum + count
        end
        return sum
    end
    p.getMaxWeight = function() return p.max end
    return p
end

local ESX = {
    GetConfig = function() return { { name = "money" } } end,
    GetItems = function() return ITEMS end,
    GetWeaponFromHash = function() return nil end,
    DiscordLog = function(_, title, _, message) world.logs[#world.logs + 1] = { title, message } end,
    GetPlayerFromId = function(id) return world.players[id] end,
    GetExtendedPlayers = function(_, name)
        local out = {}
        for id, p in pairs(world.players) do
            if p.job.name == name then
                out[#out + 1] = id
            end
        end
        table.sort(out)
        return out
    end,
}

exports = setmetatable({
    raven_core = {
        flag = function() world.banned = true end,
        report = function(_, id, reason, detail)
            --@ An older core has only flag
            if world.oldCore then
                error("No such export report in resource raven_core")
            end
            world.flags = world.flags or {}
            table.insert(world.flags, { id, reason, detail })
            return true
        end,
        getSharedObject = function() return ESX end,
        meetsRequirement = function() return false end,
        isReady = function() return true end,
        isItemGuarded = function(_, id) return world.guarded[id] == true end,
    },
    raven_police = {
        addCase = function(_, ...)
            table.insert(world.board, { ... })
            return not world.board.refuses and #world.board
        end,
    },
    raven_minigames = {
        start = function()
            world.games = world.games + 1
            coroutine.yield(1)
            if world.onGame then
                world.onGame()
            end
            return world.game
        end,
        stop = function() world.stopped = true end,
    },
}, { __call = function(_, name, fn) world.api[name] = fn end })

Console = {}
for _, kind in ipairs({ "error", "warning", "cheat", "save" }) do
    Console[kind] = function(part, text, ...) world.console[#world.console + 1] = kind .. " " .. part .. " " .. text:format(...) end
end
function Console.time(ms) return ms end
function Console.loaded(count, what) world.loaded[what] = count end

local HERE, THERE <const> = { 10.0, 10.0, 30.0 }, { 300.0, 10.0, 30.0 }

local function load(jobs, tweak, rows)
    world = {
        time = 100000, handlers = {}, sent = {}, logs = {}, api = {}, threads = {}, console = {}, loaded = {}, games = 0, game = true, rows = rows or {}, writes = {},
        commands = {}, state = {}, dead = {}, guarded = {}, driving = {}, players = { [1] = player(1, "char:one"), [2] = player(2, "char:two") },
        coords = { [1] = vector3(table.unpack(HERE)), [2] = vector3(table.unpack(HERE)) },
    }
    Config, StealBook, StealRules, StealCooldowns, StealPolice, RavenSpots, RavenNearby, RavenHooks = nil, nil, nil, nil, nil, nil, nil, nil
    local manifest = __read("raven_stealjobs/fxmanifest.lua")
    for _, block in ipairs({ "shared_scripts", "server_scripts" }) do
        for path in manifest:match(block .. "%s*(%b{})"):gmatch('"([^"]+)"') do
            if path == "config/jobs/*.lua" then
                for _, job in ipairs(jobs) do
                    local def = { duration = 1000, points = { vector3(table.unpack(HERE)), vector3(table.unpack(THERE)) }, gives = { item = "copper", count = 2 } }
                    for key, value in pairs(job) do
                        def[key] = value
                    end
                    AddJob(def)
                end
                if tweak then
                    tweak()
                end
            elseif path ~= "@oxmysql/lib/MySQL.lua" and path ~= "@raven_core/console.lua" then
                load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_stealjobs/" .. path)
            end
        end
    end
    world.roll = 0.5
    math.random = function(most) return most or world.roll end
    world.boot, world.threads = world.threads, {}
end

local function fire(id, name, ...)
    source = id
    world.time = world.time + 100
    world.handlers[name](...)
end

local function step()
    local alive = false
    for i = 1, #world.threads do
        local thread = world.threads[i]
        if coroutine.status(thread) ~= "dead" then
            alive = true
            local ok, ms = coroutine.resume(thread)
            assert(ok, ms)
            world.time = world.time + (tonumber(ms) or 0)
        end
    end
    return alive
end

local function finish()
    for _ = 1, 200 do
        if not step() then
            return
        end
    end
    error("a theft never ended")
end

local function later(seconds) world.time = world.time + seconds * 1000 end

local function sent(name, id)
    local out = {}
    for _, row in ipairs(world.sent) do
        if row[1] == "raven_stealjobs:" .. name and (not id or row[2] == id) then
            out[#out + 1] = row
        end
    end
    return out
end

local function told(id)
    local out = {}
    for _, row in ipairs(sent("notify", id or 1)) do
        local text, _, key = RavenNotice.new(Config.Locale).read(table.unpack(row, 3))
        out[#out + 1] = key or text
    end
    return out
end

local function steal(id, job, place)
    later(5)
    fire(id or 1, "raven_stealjobs:start", job or 1, place or 1)
end

local function ended(id)
    local list = sent("ended", id or 1)
    return list[#list] and { list[#list][3], list[#list][4], list[#list][5] }
end

test("a_theft_takes_the_time_of_the_server_and_then_gives", function()
    load({ { name = "cable", cooldown = 60 } })
    local me = world.players[1]
    steal()
    eq({ #sent("started", 1), me.items.copper }, { 1, nil })
    finish()
    eq(me.items.copper, 2)
    eq(sent("working", 1)[1], { "raven_stealjobs:working", 1, 1000 })
    eq(ended(), { 1, 60, 1 })
    eq(world.logs[1][1], "Stolen")
    eq({ world.loaded.jobs, world.loaded.points }, { 1, 2 })
end)

test("the_cooldown_of_the_place_is_for_everybody_and_only_there", function()
    load({ { name = "cable", cooldown = 60 } })
    steal()
    finish()
    steal(2)
    eq(sent("cool", 2)[1][5] > 50, true)
    eq(sent("cool", 2)[1][6], true)
    world.coords[2] = vector3(table.unpack(THERE))
    steal(2, 1, 2)
    finish()
    eq(world.players[2].items.copper, 2)
    later(60)
    steal()
    finish()
    eq(world.players[1].items.copper, 4)
end)

test("the_cooldown_of_the_player_is_only_theirs", function()
    load({ { name = "cable", cooldown = { player = 60 } } })
    steal()
    finish()
    steal()
    eq(#sent("cool", 1), 1)
    steal(2)
    finish()
    eq(world.players[2].items.copper, 2)
end)

test("the_cooldown_of_the_server_is_everywhere_and_groups_share_it", function()
    load({ { name = "a", cooldown = { server = 60, group = "x" } }, { name = "b", cooldown = { server = 60, group = "x" } } })
    steal()
    world.coords[2] = vector3(table.unpack(THERE))
    steal(2, 2, 2)
    eq(told(2), { "in_use" })
    finish()
    steal(2, 2, 2)
    eq(#sent("cool", 2), 1)
    eq(world.players[2].items.copper, nil)
end)

test("two_players_can_not_do_the_same_place_at_once", function()
    load({ { name = "cable", cooldown = 60 } })
    steal(1)
    steal(2)
    eq(told(2), { "in_use" })
    finish()
    eq({ world.players[1].items.copper, world.players[2].items.copper }, { 2, nil })
end)

test("a_prop_of_the_map_is_the_same_place_a_little_off", function()
    load({ { name = "bins", points = false, models = { "prop_bin_01a" }, cooldown = { point = 60, player = 1 } } })
    steal(1, 1, vector3(10.3, 10.0, 29.5))
    finish()
    eq(world.players[1].items.copper, 2)
    steal(2, 1, vector3(10.0, 10.2, 29.5))
    eq(#sent("cool", 2), 1)
    steal(2, 1, vector3(11.4, 10.0, 29.5))
    finish()
    eq(world.players[2].items.copper, 2)
end)

test("coords_from_far_away_are_refused_and_printed", function()
    load({ { name = "bins", points = false, models = { "prop_bin_01a" }, cooldown = { player = 1 }, blocks = { coords = vector3(500.0, 0.0, 0.0), radius = 50.0 } } })
    steal(1, 1, vector3(100.0, 10.0, 30.0))
    eq({ told(), #world.console }, { { "too_far" }, 1 })
    world.core = true
    steal(1, 1, vector3(100.0, 10.0, 30.0))
    eq({ #world.console, world.flags }, { 1, { { 1, "stealjobs", "wanted to do bins from 90 metres away" } } })
    world.oldCore = true
    steal(1, 1, vector3(100.0, 10.0, 30.0))
    eq({ #world.console, world.banned }, { 2 })
    steal(1, 1, vector3(510.0, 0.0, 0.0))
    steal(1, 1, vector3(0 / 0, 0.0, 0.0))
    steal(1, 1, 1)
    steal(1, 1, "x")
    eq(told(), { "too_far", "too_far", "too_far", "no_place", "no_place", "no_place", "no_place" })
    eq(#sent("refused", 1), 7)
end)

test("nonsense_from_a_client_starts_nothing", function()
    load({ { name = "cable", cooldown = 60 } })
    for _, args in ipairs({ { 99, 1 }, { "1", 1 }, { 1, 99 }, { 1, 1.5 }, {}, { 1, vector3(10.0, 10.0, 30.0) } }) do
        later(5)
        fire(1, "raven_stealjobs:start", table.unpack(args))
    end
    eq(#sent("started", 1), 0)
end)

test("walking_away_ends_it_without_anything", function()
    load({ { name = "cable", cooldown = 60 } })
    steal()
    step()
    world.coords[1] = vector3(20.0, 10.0, 30.0)
    finish()
    eq({ told(), ended(), world.players[1].items.copper }, { { "too_far" }, { 3, 0, 0 }, nil })
    world.coords[1] = vector3(table.unpack(HERE))
    fire(1, "raven_stealjobs:start", 1, 1)
    eq(told()[2], "rest")
    steal()
    eq(#sent("started", 1), 2)
end)

test("dying_getting_guarded_or_a_vehicle_ends_it", function()
    for _, how in ipairs({ { "dead", "dead" }, { "guarded", "guarded" }, { "driving", "in_vehicle" } }) do
        load({ { name = "cable", cooldown = 60 } })
        steal()
        step()
        world[how[1]][1] = true
        finish()
        eq(told(), { how[2] })
    end
end)

test("letting_the_key_go_only_counts_with_holding", function()
    load({ { name = "cable", cooldown = 60, holding = true, cancel = false }, { name = "other", cooldown = 60, cancel = false } })
    steal(1, 1)
    fire(1, "raven_stealjobs:stop")
    eq(ended(), nil)
    fire(1, "raven_stealjobs:stop", true)
    eq({ ended()[1], told() }, { 3, { "let_go" } })
    steal(1, 2)
    fire(1, "raven_stealjobs:stop", true)
    fire(1, "raven_stealjobs:stop")
    finish()
    eq(ended(), { 1, 60, 1 })
end)

test("giving_up_can_start_the_cooldown", function()
    load({ { name = "cable", cooldown = { point = 60, onCancel = true } } })
    steal()
    fire(1, "raven_stealjobs:stop")
    eq(ended(), { 3, 60, 0 })
    finish()
    eq(world.players[1].items.copper, nil)
end)

test("needs_are_there_break_or_are_used_up", function()
    load({ { name = "cable", cooldown = { player = 1 }, needs = { { item = "pliers", keep = true, breaks = 60 }, { item = "gas", take = "start" } } } })
    local me = world.players[1]
    steal()
    eq(told(), { "missing_item" })
    me.items = { pliers = 1, gas = 2 }
    steal()
    eq(me.items.gas, 1)
    finish()
    eq(me.items, { pliers = 0, gas = 1, copper = 2 })
end)

test("a_full_bag_does_not_start_and_a_bonus_without_room_stays", function()
    load({ { name = "cable", cooldown = { player = 1 }, bonus = { { item = "ring", count = 5, chance = 100 } } } })
    local me = world.players[1]
    me.max = 1
    steal()
    eq(told(), { "full" })
    me.max = 4
    steal()
    finish()
    eq({ me.items.copper, me.items.ring }, { 2, nil })
    me.items, me.max = {}, 30
    steal()
    finish()
    eq(me.items.ring, 5)
end)

test("a_bag_that_fills_up_meanwhile_gives_nothing", function()
    load({ { name = "cable", cooldown = 60 } })
    steal()
    world.players[1].max = 1
    finish()
    eq({ told(), ended()[1], world.players[1].items.copper }, { { "full" }, 3, nil })
end)

test("the_chance_decides_and_a_failure_costs", function()
    load({ { name = "cable", cooldown = 60, chance = 40, needs = { item = "gas", take = "failed" }, onFail = { item = "ring" }, after = { failed = { duration = 2000 } } }, { name = "z", cooldown = 60 } })
    local me = world.players[1]
    me.items.gas = 1
    steal()
    for _ = 1, 3 do
        step()
    end
    eq({ ended()[1], me.items }, { 2, { gas = 0, ring = 1 } })
    eq(world.logs[1][1], "Theft failed")
    fire(1, "raven_stealjobs:start", 2, 1)
    eq(told(), { "busy" })
    finish()
    steal(1, 2)
    eq(#sent("started", 1), 2)
end)

test("a_game_first_and_a_lost_one_fails_at_once", function()
    load({ { name = "cable", cooldown = 60, game = "ring" } })
    steal()
    eq(#sent("working", 1), 0)
    world.game = false
    finish()
    eq({ ended()[1], #sent("working", 1), world.games }, { 2, 0, 1 })
end)

test("giving_up_or_leaving_during_a_game_is_a_loss", function()
    local JOB <const> = { name = "cable", cooldown = 60, game = "ring", needs = { item = "gas" } }
    load({ JOB })
    world.players[1].items.gas = 1
    steal()
    step()
    fire(1, "raven_stealjobs:stop")
    eq({ world.stopped, ended() }, { true, nil })
    finish()
    eq({ ended(), world.players[1].items.gas, world.players[1].items.copper }, { { 2, 60, 0 }, 0, nil })
    load({ JOB })
    world.players[1].items.gas = 1
    steal()
    step()
    source = 1
    world.players[1] = nil
    world.handlers.playerDropped()
    finish()
    eq(world.api.getCooldown(2, "cable", 1) > 50, true)
end)

test("leaving_during_a_game_costs_what_losing_costs", function()
    load({ { name = "cable", cooldown = 60, game = "ring", needs = { item = "gas" } } })
    local me = world.players[1]
    me.items.gas = 1
    steal()
    step()
    world.handlers["esx:playerDropped"](1)
    source, world.players[1] = 1, nil
    world.handlers.playerDropped()
    finish()
    eq({ me.items.gas, me.items.copper, world.logs[1][1] }, { 0, nil, "Theft failed" })
    eq(world.api.getCooldown(2, "cable", 1) > 50, true)
end)

test("a_game_that_never_came_gives_back_what_the_start_took", function()
    load({ { name = "cable", cooldown = 60, game = "ring", needs = { item = "gas", take = "start" } } })
    local me = world.players[1]
    me.items.gas, world.game = 1, nil
    steal()
    eq(me.items.gas, 0)
    finish()
    eq({ told(), me.items.gas }, { { "game_failed" }, 1 })
    steal()
    step()
    world.handlers.onResourceStop("raven_minigames")
    finish()
    eq(me.items.gas, 1)
end)

test("a_game_that_fails_to_open_again_and_again_is_lost", function()
    load({ { name = "cable", cooldown = 60, game = "ring", needs = { item = "gas" } } })
    local me = world.players[1]
    me.items.gas, world.game = 1, nil
    for _ = 1, 2 do
        steal()
        finish()
    end
    eq({ told(), me.items.gas }, { { "game_failed", "game_failed" }, 1 })
    source = 1
    world.handlers.playerDropped()
    steal()
    finish()
    eq({ ended()[1], me.items.gas }, { 2, 0 })
    me.items.gas = 1
    later(700)
    steal()
    finish()
    eq({ ended()[1], me.items.gas }, { 3, 1 })
end)

test("without_free_failures_the_first_one_is_lost", function()
    load({ { name = "cable", cooldown = { point = 60, onFail = false }, game = "ring" } }, function() Config.GameFailures = { free = 0, refill = 600000 } end)
    world.game = nil
    for _ = 1, 2 do
        steal()
        finish()
        eq(ended()[1], 2)
    end
end)

test("a_game_the_server_can_not_start_is_always_free", function()
    load({ { name = "cable", cooldown = 60, game = "ring", needs = { item = "gas" } } })
    world.players[1].items.gas = 1
    Config.Hooks.PlayGame = function() return nil end
    for _ = 1, 5 do
        steal()
        finish()
    end
    eq({ #told(), ended()[1], world.players[1].items.gas }, { 5, 3, 1 })
end)

--@ IsDead waits from now on until the returned function is called
local function slow()
    local waits = true
    Config.Hooks.IsDead = function()
        while waits do
            coroutine.yield(1)
        end
        return false
    end
    return function() waits = false end
end

test("a_theft_that_ended_while_a_hook_waited_gives_nothing", function()
    load({ { name = "cable", cooldown = 60, needs = { item = "gas" } } })
    local me = world.players[1]
    me.items.gas = 1
    steal()
    step()
    step()
    local go = slow()
    step()
    step()
    fire(1, "raven_stealjobs:stop")
    go()
    finish()
    eq({ me.items.copper, me.items.gas, ended()[1] }, { nil, 1, 3 })
end)

test("two_starts_that_wait_do_not_get_past_the_limit", function()
    load({ { name = "cable", cooldown = 60, atOnce = 1 } })
    world.coords[2] = vector3(table.unpack(THERE))
    local go = slow()
    later(5)
    for id = 1, 2 do
        world.threads[id] = coroutine.create(function() fire(id, "raven_stealjobs:start", 1, id) end)
    end
    step()
    go()
    finish()
    eq(#sent("started", 1) + #sent("started", 2), 1)
end)

test("a_lost_game_can_end_it_and_one_that_did_not_start_costs_nothing", function()
    load({ { name = "cable", cooldown = 60, game = { name = "ring", lost = "stop", at = "end" } } })
    world.game = false
    steal()
    finish()
    eq({ ended()[1], #sent("working", 1), told() }, { 3, 1, { "game_lost" } })
    world.game = nil
    steal()
    finish()
    eq(told()[2], "game_failed")
end)

test("losing_can_not_be_avoided_by_walking_away", function()
    load({ { name = "cable", cooldown = 60, game = "ring", needs = { item = "gas" } } })
    world.players[1].items.gas = 1
    world.game = false
    world.onGame = function() world.coords[1] = vector3(500.0, 0.0, 0.0) end
    steal()
    finish()
    eq({ ended(), world.players[1].items.gas }, { { 2, 60, 0 }, 0 })
end)

test("police_have_to_be_there_and_on_duty", function()
    load({ { name = "cable", cooldown = 60, police = 1 } })
    steal()
    eq(told(), { "need_police" })
    world.players[2].job = { name = "police", grade = 0, onDuty = false }
    steal()
    eq(#told(), 2)
    world.players[2].job.onDuty = true
    steal()
    eq(#sent("started", 1), 1)
    world.api.setPolice(0)
    eq(world.api.getPolice(), 0)
    world.api.setPolice()
    eq(world.api.getPolice(), 1)
end)

test("officers_hear_about_it_and_a_hook_can_take_over", function()
    load({ { name = "cable", cooldown = { player = 1 }, alert = { on = { "success" }, delay = 500 } } })
    world.players[2].job = { name = "police", grade = 0 }
    steal()
    finish()
    eq(sent("alert"), { { "raven_stealjobs:alert", 2, 1, vector3(10.0, 10.0, 30.0) } })
    Config.Hooks.Alert = function() return true end
    steal()
    finish()
    eq(#sent("alert"), 1)
end)

test("with_raven_police_an_alert_is_a_case_and_a_message_only_when_the_board_refuses", function()
    for _, refuses in ipairs({ false, true }) do
        load({ { name = "cable", label = "Cables", cooldown = { player = 1 }, alert = { on = { "success" }, delay = 500 } } })
        world.players[2].job = { name = "police", grade = 0 }
        world.board = { refuses = refuses }
        steal()
        finish()
        eq({ world.board[1], #sent("alert") }, { { "steal", vector3(10.0, 10.0, 30.0), { title = "Cables" } }, refuses and 1 or 0 })
    end
end)

test("jobs_hooks_and_disabled_jobs", function()
    load({ { name = "cable", cooldown = 60, notJobs = { police = true } } })
    world.players[1].job.name = "police"
    steal()
    world.players[1].job.name = "unemployed"
    Config.Hooks.WillSteal = function() return false, "You are too young" end
    steal()
    Config.Hooks.WillSteal = nil
    eq(world.api.setEnabled("cable", false), true)
    steal()
    eq(told(), { "no_access", "You are too young", "unavailable" })
    world.api.setEnabled("cable", true)
    steal()
    eq(#sent("started", 1), 1)
end)

test("only_so_many_at_once", function()
    load({ { name = "cable", cooldown = 60, atOnce = 1 } })
    world.coords[2] = vector3(table.unpack(THERE))
    steal(1)
    steal(2, 1, 2)
    eq(told(2), { "too_many" })
    finish()
    steal(2, 1, 2)
    eq(#sent("started", 2), 1)
end)

test("an_item_nobody_knows_turns_the_job_off", function()
    load({ { name = "cable", cooldown = 60, gives = { item = "moon" } } })
    eq(world.console, { "warning config job cable is turned off, these do not exist: moon" })
    steal()
    eq(told(), { "unavailable" })
end)

test("a_prop_that_is_gone_comes_back_with_its_cooldown", function()
    load({ { name = "cable", cooldown = 60, gone = true } })
    eq(world.state.raven_stealjobs, { ["1"] = { 1, 2 } })
    steal()
    finish()
    eq(world.state.raven_stealjobs, { ["1"] = { 2 } })
    steal(2)
    eq(told(2), { "moved" })
    later(61)
    coroutine.resume(world.boot[1])
    coroutine.resume(world.boot[1])
    eq(world.state.raven_stealjobs, { ["1"] = { 1, 2 } })
end)

test("a_player_who_leaves_frees_the_place", function()
    load({ { name = "cable", cooldown = 60, atOnce = 1 } })
    steal()
    source = 1
    world.players[1] = nil
    world.handlers.playerDropped()
    steal(2)
    eq(#sent("started", 2), 1)
    eq(world.api.getTheft(1), nil)
    finish()
end)

test("looking_tells_only_who_is_there", function()
    load({ { name = "cable", cooldown = 60 } })
    steal()
    finish()
    fire(2, "raven_stealjobs:look", 1, 1)
    eq(sent("cool", 2)[1][5] > 50, true)
    world.coords[2] = vector3(table.unpack(THERE))
    fire(2, "raven_stealjobs:look", 1, 1)
    eq(#sent("cool", 2), 1)
end)

test("players_close_by_get_the_cooldown_too", function()
    load({ { name = "cable", cooldown = 60, effects = { work = { sound = "x" } } } })
    steal()
    finish()
    eq({ sent("nearby", 2)[1], sent("nearby", 2)[2] }, { { "raven_stealjobs:nearby", 2, 1, 1, 1, 0, 1000 }, { "raven_stealjobs:nearby", 2, 1, 1, 1, 1, 60 } })
end)

test("long_cooldowns_are_written_and_come_back", function()
    load({ { name = "cable", cooldown = { point = 1000, player = 10 }, gone = true } })
    steal()
    finish()
    world.writes = {}
    world.handlers.onResourceStop("raven_stealjobs")
    eq({ #world.writes, world.writes[1][1], world.writes[1][2] }, { 1, "INSERT", "point|cable|100:100:300" })
    local rows = { { name = world.writes[1][2], ends = world.writes[1][3] } }
    load({ { name = "cable", cooldown = { point = 1000, player = 10 }, gone = true } }, nil, rows)
    eq(world.state.raven_stealjobs, { ["1"] = { 2 } })
    eq(world.api.getCooldown(2, "cable", 1) > 900, true)
end)

test("cooldowns_start_over_by_command_and_leave_the_database", function()
    load({ { name = "cable", cooldown = { point = 1000, player = 500 }, gone = true } })
    steal()
    finish()
    StealCooldowns.flush()
    world.writes = {}
    eq(world.api.resetCooldown(1, "cable"), 1)
    eq(world.api.resetCooldown(nil, "nothing"), 0)
    world.commands.stealreset(1, { "all", "cable" })
    eq(told(), { "reset" })
    StealCooldowns.flush()
    eq({ #world.writes, world.writes[1][1], #world.writes[1] }, { 1, "DELETE", 3 })
    eq(world.state.raven_stealjobs, { ["1"] = { 1, 2 } })
    steal()
    eq(#sent("started", 1), 2)
end)

test("a_database_that_is_down_is_tried_again", function()
    load({ { name = "cable", cooldown = 1000 } })
    steal()
    finish()
    world.writes, world.dbDown = {}, true
    StealCooldowns.flush()
    world.dbDown = false
    StealCooldowns.flush()
    eq({ #world.writes, #world.console }, { 1, 1 })
end)

test("a_stop_while_the_database_is_slow_loses_nothing", function()
    load({ { name = "cable", cooldown = 1000 } })
    steal()
    finish()
    StealCooldowns.flush()
    StealCooldowns.reset()
    StealCooldowns.set("player|cable|new", 1000)
    world.writes = {}
    local update = MySQL.update.await
    MySQL.update.await = function() coroutine.yield() end
    coroutine.resume(coroutine.create(StealCooldowns.flush))
    MySQL.update.await = update
    StealCooldowns.flush(true)
    table.sort(world.writes, function(a, b) return a[1] > b[1] end)
    eq({ #world.writes, world.writes[1][1], world.writes[1][2], world.writes[2][1] }, { 2, "INSERT", "player|cable|new", "DELETE" })
end)

test("a_game_resource_that_stops_ends_the_theft", function()
    load({ { name = "cable", cooldown = 60, game = "ring" } })
    steal()
    step()
    world.handlers.onResourceStop("raven_minigames")
    eq({ ended()[1], told() }, { 3, { "game_failed" } })
    finish()
    eq(world.players[1].items.copper, nil)
end)

test("a_hook_that_waits_can_not_start_two", function()
    load({ { name = "cable", cooldown = 60 } })
    local thread = coroutine.create(function() steal() end)
    Config.Hooks.WillSteal = function() coroutine.yield() return true end
    coroutine.resume(thread)
    steal()
    eq(told(), { "busy" })
    fire(1, "raven_stealjobs:stop")
    coroutine.resume(thread)
    eq({ #sent("started", 1), told()[2] }, { 0, "refused" })
    Config.Hooks.WillSteal = nil
    steal()
    eq(#sent("started", 1), 1)
end)
