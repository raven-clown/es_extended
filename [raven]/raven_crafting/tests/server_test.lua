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
function GetCurrentResourceName() return "raven_crafting" end
function GetInvokingResource() return "some_job" end
function GetResourceState(name) return world.started[name] and "started" or "missing" end
function RegisterCommand(name, fn) world.commands[name] = fn end
function joaat(text) return #text end
GlobalState = { set = function(_, name, value) world.state[name] = value end }
function CreateThread(fn) world.threads[#world.threads + 1] = coroutine.create(fn) end
function Wait(ms) coroutine.yield(ms) end
function AddEventHandler(name, fn) world.handlers[name] = fn end
function RegisterNetEvent(name, fn) world.handlers[name] = fn end
function TriggerEvent(...) world.events[#world.events + 1] = { ... } end
function TriggerClientEvent(name, target, ...) world.sent[#world.sent + 1] = { name, target, ... } end
function GetPlayers()
    world.reads = world.reads + 1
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
function GetPlayerRoutingBucket(id) return world.bucket[tonumber(id)] or 0 end
function Player() return { state = {} } end

promise = { new = function() local p = {} function p:resolve(v) self.value = v end return p end }
Citizen = {
    Await = function(p)
        while p.value == nil do
            coroutine.yield(0)
        end
        return p.value
    end,
    CreateThreadNow = function(fn)
        local thread = coroutine.create(fn)
        local ok, err = coroutine.resume(thread)
        if not ok then
            error(err)
        end
        if coroutine.status(thread) ~= "dead" then
            world.threads[#world.threads + 1] = thread
        end
    end,
}

MySQL = {
    ready = function(cb) cb() end,
    query = { await = function(sql, values)
        if sql:find("SELECT") then
            if world.dbDown then
                error("no database")
            end
            return world.rows[values[1]] or {}
        end
        return {}
    end },
    update = { await = function(sql, values)
        if world.dbDown then
            error("no database")
        end
        if sql:find("DELETE", 1, true) then
            world.deleted[#world.deleted + 1] = values
            return 1
        end
        world.saves[#world.saves + 1] = values
        return 1
    end },
}

local BENCH = { 10.0, 10.0, 30.0 }
local ITEMS = {
    iron = { label = "Iron", weight = 1 }, wood = { label = "Wood", weight = 1 }, sword = { label = "Sword", weight = 2 }, gem = { label = "Gem", weight = 0 },
    hammer = { label = "Hammer", weight = 1 }, charm = { label = "Charm", weight = 0 }, ash = { label = "Ash", weight = 0 }, rare = { label = "Rare", weight = 0, limit = 1 },
}

local function player(id, identifier)
    local p = { source = id, identifier = identifier, job = { name = "unemployed", grade = 0 }, items = {}, money = {}, weapons = {}, max = 30 }
    p.getName = function() return "Player" .. id end
    p.getInventoryItem = function(name) return ITEMS[name] and { name = name, count = p.items[name] or 0 } or nil end
    p.addInventoryItem = function(name, n, _, force)
        if p.refuse == name and not force then
            return false
        end
        p.items[name] = (p.items[name] or 0) + n
        return true
    end
    p.removeInventoryItem = function(name, n)
        if p.keep == name or (p.items[name] or 0) < n then
            return false
        end
        p.items[name] = p.items[name] - n
        return true
    end
    p.getAccount = function(name) return { money = p.money[name] or 0 } end
    p.addAccountMoney = function(name, n) p.money[name] = (p.money[name] or 0) + n return true end
    p.removeAccountMoney = function(name, n) p.money[name] = (p.money[name] or 0) - n return true end
    p.hasWeapon = function(name) return p.weapons[name] ~= nil end
    p.getWeapon = function(name) return 1, p.weapons[name] end
    p.addWeapon = function(name, ammo) p.weapons[name] = { ammo = ammo, components = {}, tintIndex = 0 } end
    p.removeWeapon = function(name) p.weapons[name] = nil end
    p.setWeaponTint = function(name, tint) p.weapons[name].tintIndex = tint end
    p.addWeaponComponent = function(name, component) table.insert(p.weapons[name].components, component) end
    p.getWeight = function()
        local sum = 0
        for name, count in pairs(p.items) do
            sum = sum + ITEMS[name].weight * count
        end
        return sum
    end
    p.getMaxWeight = function() return p.max end
    return p
end

local ESX = {
    GetConfig = function() return { { name = "money" }, { name = "bank" } } end,
    GetItems = function() return world.booting and {} or ITEMS end,
    GetWeaponFromHash = function(name) return name ~= "WEAPON_NOTHING" and { name = name } or nil end,
    DiscordLog = function(_, title, _, message) world.logs[#world.logs + 1] = { title, message } end,
    GetPlayerFromId = function(id) return world.players[id] end,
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
        meetsRequirement = function(_, id, require) return world.vip[id] == require.vip end,
        isReady = function() return not world.booting end,
        isItemGuarded = function(_, id) return world.guarded[id] == true end,
    },
    raven_vault = {
        usableVaults = function(_, id, key) return world.vaults[key] and world.may[id] and { { id = key .. ":1" } } or {} end,
        getVault = function(_, id) return world.vaults[id:match("^[^:]+")] end,
        takeFor = function(_, playerId, key, id, bucket, name, count, logged)
            world.logged = logged
            eq({ world.may[playerId], key }, { true, "home" })
            local bag = world.vaults[id:match("^[^:]+")][bucket]
            if world.onVault then
                world.onVault()
            end
            if world.vaultRefuses == name or (bag[name] or 0) < count then
                return false
            end
            bag[name] = bag[name] - count
            return true
        end,
        returnFor = function(_, playerId, key, id, bucket, name, count)
            eq({ playerId, key }, { 1, "home" })
            if world.vaultFull then
                return false
            end
            local bag = world.vaults[id:match("^[^:]+")][bucket]
            bag[name] = (bag[name] or 0) + count
            return true
        end,
        holdVault = function(_, playerId, key, id)
            if world.vaultInUse then
                return false
            end
            world.held[#world.held + 1] = { playerId, key, id }
            return true
        end,
        releaseVault = function(_, playerId, id)
            world.held[#world.held + 1] = { "over", playerId, id }
        end,
    },
    my_exp = {
        add = function(_, ...)
            world.told[#world.told + 1] = { ... }
            if world.onTell then
                world.onTell()
            end
            return world.answer
        end,
    },
    raven_minigames = {
        start = function(_, id, name)
            world.games[#world.games + 1] = name
            if world.onGame then
                world.onGame()
            end
            return world.game
        end,
        stop = function(_, id) world.games[#world.games + 1] = "stop " .. id end,
    },
}, { __call = function(_, name, fn) world.api[name] = fn end })

Console = {}
for _, kind in ipairs({ "error", "warning", "cheat", "save" }) do
    Console[kind] = function(part, text, ...)
        world.console[#world.console + 1] = kind .. " " .. part .. " " .. text:format(...)
    end
end
function Console.time(ms) return ms end
function Console.loaded(count, what) world.loaded[what] = count end

local function scripts(manifest, block)
    local list = {}
    for path in manifest:match(block .. "%s*(%b{})"):gmatch('"([^"]+)"') do
        list[#list + 1] = path
    end
    return list
end

local function run(manifest, block)
    for _, path in ipairs(scripts(manifest, block)) do
        if path ~= "@oxmysql/lib/MySQL.lua" and path ~= "@raven_core/console.lua" and not path:find("*", 1, true) then
            load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_crafting/" .. path)
        end
    end
end

local function load(recipes, tweak, extra, booting)
    world = {
        held = {},
        booting = booting,
        time = 100000, handlers = {}, sent = {}, logs = {}, api = {}, bucket = {}, threads = {}, console = {}, loaded = {}, games = {}, game = true,
        rows = {}, saves = {}, deleted = {}, commands = {}, state = {}, events = {}, told = {}, exp = {}, dead = {}, guarded = {}, vip = {}, may = { [1] = true }, started = { raven_vault = true, raven_minigames = true }, reads = 0,
        vaults = {}, players = { [1] = player(1, "char:one"), [2] = player(2, "char:two") },
        coords = { [1] = vector3(table.unpack(BENCH)), [2] = vector3(table.unpack(BENCH)) },
    }
    Config, CraftBook, CraftRules, RavenStorageRules = nil, nil, nil, nil
    local manifest = __read("raven_crafting/fxmanifest.lua")
    run(manifest, "shared_scripts")
    local def = { name = "bench", points = { { coords = vector3(table.unpack(BENCH)), radius = 1.5 } }, recipes = recipes, duration = 1000 }
    for key, value in pairs(extra or {}) do
        def[key] = value
    end
    AddTable(def)
    if tweak then
        tweak()
    end
    run(manifest, "server_scripts")
    --@ A roll of 50 unless a test says otherwise
    world.roll = 0.5
    math.random = function(most) return most or world.roll end
    world.threads = {}
end

local function fire(id, name, ...)
    source = id
    world.time = world.time + 2000
    world.handlers[name](...)
end

--@ Runs every thread until all of them ended. each runs before every step
local function finish(each)
    for _ = 1, 500 do
        local alive = false
        for _, thread in ipairs(world.threads) do
            if coroutine.status(thread) ~= "dead" then
                alive = true
                if each then
                    each()
                end
                local ok, ms = coroutine.resume(thread)
                if not ok then
                    error(ms)
                end
                world.time = world.time + (tonumber(ms) or 0)
            end
        end
        if not alive then
            return
        end
    end
    error("a craft never ended")
end

local function tick(ms)
    world.time = world.time + (ms or 1000)
    for _, thread in ipairs(world.threads) do
        if coroutine.status(thread) == "suspended" then
            local ok, err = coroutine.resume(thread)
            if not ok then
                error(err)
            end
        end
    end
end

local function start(id, recipe, count, more)
    more = more or {}
    fire(id, "raven_crafting:start", 1, 1, recipe, more.method or 1, count or 1, more.boost, more.protect, more.vault)
end

local function sent(name, id)
    local out = {}
    for _, row in ipairs(world.sent) do
        if row[1] == name and (not id or row[2] == id) then
            out[#out + 1] = row
        end
    end
    return out
end

local function told(id)
    local out = {}
    for _, row in ipairs(sent("raven_crafting:notify", id or 1)) do
        out[#out + 1] = (RavenNotice.new(Config.Locale).read(table.unpack(row, 3)))
    end
    return out
end

local function hold(items, id)
    for name, count in pairs(items) do
        world.players[id or 1].items[name] = count
    end
end

local SWORD <const> = { gives = { item = "sword" }, uses = { item = "iron", count = 2 } }

test("a_craft_takes_the_time_of_the_server_and_then_trades", function()
    load({ SWORD })
    hold({ iron = 5 })
    local me = world.players[1]
    start(1, 1, 2)
    eq(#sent("raven_crafting:started", 1), 1)
    eq({ me.items.iron, me.items.sword }, { 5, nil })
    finish()
    eq({ me.items.iron, me.items.sword }, { 1, 2 })
    eq(world.time >= 104000, true)
    eq(#sent("raven_crafting:made", 1), 2)
    eq(sent("raven_crafting:ended", 1)[1], { "raven_crafting:ended", 1, 2, 0 })
    eq(world.logs, { { "Crafted", "Player1 [1] made sword x2 at bench" } })
    eq(told(), {})
    eq(world.api.getCraft(1), nil)
end)

test("a_craft_ends_when_the_ingredients_are_gone", function()
    load({ SWORD })
    hold({ iron = 3 })
    start(1, 1, 5)
    finish()
    eq({ world.players[1].items.iron, world.players[1].items.sword }, { 1, 1 })
    eq(told(), { "You need 1 more iron" })
    eq(sent("raven_crafting:ended", 1)[1][3], 1)
end)

test("nothing_starts_without_the_ingredients_and_two_crafts_never_run_at_once", function()
    load({ SWORD })
    start(1, 1)
    eq(told(), { "You need 2 more iron" })
    eq(#world.threads, 0)
    hold({ iron = 8 })
    start(1, 1)
    start(1, 1)
    eq(#world.threads, 1)
    eq(told()[2], Config.Locale.busy)
end)

test("bad_numbers_from_a_player_do_nothing", function()
    load({ SWORD })
    hold({ iron = 8 })
    for _, bad in ipairs({ { 9, 1, 1, 1, 1 }, { 1, 9, 1, 1, 1 }, { 1, 1, 9, 1, 1 }, { 1, 1, 1, 9, 1 }, { 1, 1, 1, 1, 0 }, { 1, 1, 1, 1, -3 }, { 1, 1, 1, 1, 1.5 },
        { 1, 1, 1, 1, 1000 }, { "1", 1, 1, 1, 1 }, { {}, {}, {}, {}, {} }, { 1, 1, 1, 1, "2" } }) do
        fire(1, "raven_crafting:start", table.unpack(bad))
    end
    fire(1, "raven_crafting:start")
    fire(1, "raven_crafting:open")
    fire(1, "raven_crafting:open", 1, "x")
    eq({ #world.threads, #world.sent }, { 0, 0 })
    start(1, 1, 1, { boost = { 5 } })
    start(1, 1, 1, { protect = 3 })
    start(1, 1, 1, { vault = 1 })
    eq(told(), { Config.Locale.refused, Config.Locale.refused, Config.Locale.vault_gone })
    eq(#world.threads, 0)
end)

test("walking_away_dying_or_handcuffs_stop_it_without_a_cost", function()
    for _, case in ipairs({
        { function() world.coords[1] = vector3(50.0, 10.0, 30.0) end, "too_far" },
        { function() world.dead[1] = true end, "dead" },
        { function() world.guarded[1] = true end, "guarded" },
        { function() world.players[1].job = { name = "taxi", grade = 0 } end, "no_access" },
    }) do
        load({ SWORD }, nil, { jobs = { unemployed = 0 }, duration = 5000 })
        hold({ iron = 5 })
        start(1, 1)
        finish(case[1])
        eq({ world.players[1].items.iron, world.players[1].items.sword }, { 5, nil })
        eq(told(), { Config.Locale[case[2]] })
        eq(#sent("raven_crafting:ended", 1), 1)
        eq(world.logs, {})
    end
end)

test("access_is_asked_for_the_table_and_the_method", function()
    load({ { gives = { item = "sword" }, uses = { item = "iron" }, methods = { { jobs = { smith = 2 } }, { name = "vip", require = { vip = true } } } } }, nil, { bucket = 3 })
    hold({ iron = 5 })
    start(1, 1)
    world.bucket[1] = 3
    start(1, 1)
    start(1, 1, 1, { method = 2 })
    eq(told(), { Config.Locale.no_access, Config.Locale.no_access, Config.Locale.no_access })
    world.vip[1] = true
    start(1, 1, 1, { method = 2 })
    eq(#world.threads, 1)
end)

test("a_start_from_far_away_is_a_cheat_in_the_console", function()
    load({ SWORD })
    world.coords[1] = vector3(15.0, 10.0, 30.0)
    start(1, 1)
    eq(world.console, {})
    world.coords[1] = vector3(210.0, 10.0, 30.0)
    start(1, 1)
    fire(1, "raven_crafting:open", 1, 1)
    eq(world.console, {
        "cheat tables Player1 (id 1) asked for the table bench from 200 metres away",
        "cheat tables Player1 (id 1) asked for the table bench from 200 metres away",
    })
end)

test("a_start_from_far_away_goes_to_the_anticheat_when_it_runs", function()
    load({ SWORD })
    world.coords[1] = vector3(210.0, 10.0, 30.0)
    world.started.raven_core = true
    start(1, 1)
    eq({ world.flags, world.console }, { { { 1, "crafting", "asked for the table bench from 200 metres away" } }, {} })
    world.oldCore = true
    start(1, 1)
    eq({ #world.flags, #world.console, world.banned }, { 1, 1 })
    Config.FrameworkFlag = nil
    start(1, 1)
    eq(#world.console, 2)
end)

test("a_failure_takes_the_ingredients_and_the_guarantee_counts_it", function()
    load({ { gives = { item = "sword" }, uses = { item = "iron" }, needs = { item = "hammer", onFail = "break" }, onFail = { item = "ash" }, chance = 40,
        guarantee = { name = "swords", after = 2 } } })
    hold({ iron = 5, hammer = 5 })
    start(1, 1, 3)
    finish()
    local mine = world.players[1].items
    eq({ mine.iron, mine.hammer, mine.ash, mine.sword }, { 2, 3, 2, 1 })
    eq({ sent("raven_crafting:made")[1][3], sent("raven_crafting:made")[2][4], sent("raven_crafting:made")[3][3], sent("raven_crafting:made")[3][4] }, { 3, 2, 2, 0 })
    eq(world.api.getPoints(1, "swords"), 0)
    eq(world.logs[1][2], "Player1 [1] made sword x1 at bench, 2 failed")
end)

test("boosters_raise_the_chance_and_a_protection_saves_the_tool", function()
    load({ { gives = { item = "sword" }, uses = { item = "iron" }, needs = { item = "hammer", onFail = "break" }, chance = 30, boost = { item = "gem", chance = 15 },
        protect = { item = "charm" } } })
    hold({ iron = 5, hammer = 1, gem = 5, charm = 2 })
    local mine = world.players[1].items
    start(1, 1, 1, { boost = { 2 } })
    finish()
    eq({ mine.sword, mine.gem, mine.hammer }, { 1, 3, 1 })
    start(1, 1, 1, { boost = { 1 }, protect = 1 })
    finish()
    eq({ mine.sword, mine.gem, mine.hammer, mine.charm, mine.iron }, { 1, 2, 1, 1, 3 })
    eq(sent("raven_crafting:made")[2][3], 4)
end)

test("a_limit_holds_after_a_restart_and_is_written_in_one_query", function()
    local recipe = { gives = { item = "sword" }, uses = { item = "iron" }, limit = { count = 2, hours = 1 } }
    load({ recipe })
    hold({ iron = 9 })
    start(1, 1, 5)
    finish()
    eq(world.players[1].items.sword, 2)
    eq(told(), { "You can do this again in 60 minutes" })
    RavenCounters.flush()
    eq(#world.saves, 1)
    local row = world.saves[1]
    eq({ row[1], row[2], row[3] }, { "char:one", "limit:bench:sword", 2 })
    RavenCounters.flush()
    eq(#world.saves, 1)
    load({ recipe })
    hold({ iron = 9 })
    world.rows["char:one"] = { { name = "limit:bench:sword", points = 2, since = row[4] } }
    start(1, 1)
    eq({ #world.threads, #told() }, { 0, 1 })
end)

test("counters_that_can_not_be_read_stop_the_craft_and_a_failed_save_is_tried_again", function()
    load({ { gives = { item = "sword" }, uses = { item = "iron" }, guarantee = { name = "g", after = 5 }, chance = 10 } })
    hold({ iron = 9 })
    world.dbDown = true
    start(1, 1)
    eq({ #world.threads, told() }, { 0, { Config.Locale.unavailable } })
    world.dbDown = false
    start(1, 1)
    finish()
    world.dbDown = true
    RavenCounters.flush()
    eq(#world.saves, 0)
    world.dbDown = false
    RavenCounters.flush()
    eq({ world.saves[1][2], world.saves[1][3] }, { "g", 1 })
end)

local function vaulted()
    load({ { gives = { item = "sword" }, uses = { { item = "iron", count = 4 }, { item = "wood", count = 1 } }, cost = 100 } }, nil,
        { vaults = { { source = "raven_vault", vault = "home" } } })
    world.vaults.home = { items = { iron = 10, wood = 2 }, accounts = { money = 500 } }
    hold({ iron = 1 })
    world.players[1].money.money = 30
    fire(1, "raven_crafting:open", 1, 1)
end

test("a_vault_gives_what_the_player_does_not_carry", function()
    vaulted()
    eq(sent("raven_crafting:opened", 1)[1], { "raven_crafting:opened", 1, 1, 1, {}, { { 1, false, { 500, 10, 2 }, 6 } } })
    start(1, 1, 1, { vault = 1 })
    finish()
    local me, home = world.players[1], world.vaults.home
    eq({ me.items.iron, me.items.sword, me.money.money }, { 0, 1, 0 })
    eq({ home.items.iron, home.items.wood, home.accounts.money }, { 7, 1, 430 })
    eq(world.logs[1][2], "Player1 [1] made sword x1 at bench, from the vault home:1 of raven_vault: iron x3, money x70, wood x1")
    eq(sent("raven_crafting:stored", 1), { { "raven_crafting:stored", 1, 1, { 430, 7, 1 } } })
end)

test("a_craft_uses_its_vault_from_the_start_to_the_end", function()
    local BOTH <const> = { { 1, "home", "home:1" }, { "over", 1, "home:1" } }
    vaulted()
    start(1, 1, 1, { vault = 1 })
    eq(world.held, { BOTH[1] })
    finish()
    eq(world.held, BOTH)

    vaulted()
    start(1, 1, 1, { vault = 1 })
    world.api.stop(1)
    eq(world.held, BOTH, "stopped")

    vaulted()
    start(1, 1, 1, { vault = 1 })
    source = 1
    world.handlers.playerDropped()
    eq(world.held, BOTH, "left")

    vaulted()
    world.vaultInUse = true
    start(1, 1, 1, { vault = 1 })
    eq({ told(), world.held, world.vaults.home.items.iron }, { { Config.Locale.vault_busy }, {}, 10 })
    world.vaultInUse = nil
    Config.VaultSources.raven_vault.hold, Config.VaultSources.raven_vault.release = nil, nil
    start(1, 1, 1, { vault = 1 })
    finish()
    eq({ world.players[1].items.sword, world.held }, { 1, {} }, "a source without the two")
end)

test("the_window_hears_what_a_vault_has_left_also_after_opening_it_again", function()
    vaulted()
    world.vaults.home.items.wood = 1
    start(1, 1, 1, { vault = 1 })
    fire(1, "raven_crafting:open", 1, 1)
    finish()
    eq(sent("raven_crafting:stored", 1)[1][4], { 430, 7 })
    vaulted()
    hold({ iron = 4, wood = 1 })
    world.players[1].money.money = 100
    start(1, 1, 1, { vault = 1 })
    finish()
    eq(#sent("raven_crafting:stored", 1), 0)
end)

test("opening_a_table_names_what_the_player_can_not_craft", function()
    load({ SWORD, { name = "two", gives = { item = "sword" }, uses = { item = "iron" }, methods = { { jobs = { smith = 2 } }, { name = "vip", require = { vip = true } } } },
        { gives = { item = "plasma" }, uses = { item = "iron" } } })
    fire(1, "raven_crafting:open", 1, 1)
    eq(sent("raven_crafting:opened", 1)[1][7], { { 2, 1, 1 }, { 2, 2, 1 }, { 3, 0, 2 } })
    load({ SWORD })
    fire(1, "raven_crafting:open", 1, 1)
    eq(#sent("raven_crafting:opened", 1)[1], 6)
end)

test("the_window_hears_how_much_of_a_limit_is_used", function()
    load({ { gives = { item = "sword" }, uses = { item = "iron" }, limit = { count = 2, hours = 1 } } })
    hold({ iron = 9 })
    start(1, 1, 2)
    finish()
    local made = sent("raven_crafting:made", 1)
    eq({ made[1][5][1][1], made[1][5][1][2], made[2][5][1][2] }, { 1, 1, 2 })
    eq(made[2][5][1][3] > 3500, true)
end)

test("without_picking_the_vault_only_the_inventory_counts", function()
    vaulted()
    start(1, 1)
    eq(told(), { "You need $70 more in money" })
end)

test("a_vault_that_gives_only_part_gets_it_back", function()
    vaulted()
    world.vaultRefuses = "wood"
    start(1, 1, 1, { vault = 1 })
    finish()
    local me, home = world.players[1], world.vaults.home
    eq({ me.items.iron, me.items.sword, me.money.money }, { 1, nil, 30 })
    eq({ home.items.iron, home.items.wood, home.accounts.money }, { 10, 2, 500 })
    eq(told(), { Config.Locale.vault_gone })
end)

test("losing_access_or_items_while_the_vault_answers_costs_nothing", function()
    for _, change in ipairs({
        function() world.players[1].items.iron = 0 end,
        function() world.players[1].money.money = 0 end,
        function() source = 1 world.handlers.playerDropped() world.players[1] = nil end,
        function() world.players[1].identifier = "char:three" end,
    }) do
        vaulted()
        start(1, 1, 1, { vault = 1 })
        world.onVault = function()
            world.onVault = nil
            change()
        end
        finish()
        local home = world.vaults.home
        eq({ home.items.iron, home.items.wood, home.accounts.money }, { 10, 2, 500 })
        eq(world.players[1] and world.players[1].items.sword, nil)
        eq(not world.players[1] or world.players[1].money.money >= 0, true)
    end
    vaulted()
    start(1, 1, 1, { vault = 1 })
    world.may[1] = false
    finish()
    eq({ world.vaults.home.items.iron, told() }, { 10, { Config.Locale.vault_gone } })
end)

test("a_refused_result_gives_everything_back", function()
    vaulted()
    world.players[1].refuse = "sword"
    start(1, 1, 1, { vault = 1 })
    finish()
    local me, home = world.players[1], world.vaults.home
    eq({ me.items.iron, me.items.sword, me.money.money }, { 1, nil, 30 })
    eq({ home.items.iron, home.items.wood, home.accounts.money }, { 10, 2, 500 })
    eq({ told(), world.logs, world.console }, { { Config.Locale.refused }, {}, {} })
    vaulted()
    world.players[1].refuse = "sword"
    world.vaultFull = true
    start(1, 1, 1, { vault = 1 })
    finish()
    eq(#world.console, 3)
    eq(world.console[1], "error vaults money x70 could not go back into the vault home:1 of raven_vault, it was taken for char:one")
end)

test("a_weapon_comes_back_as_it_was_when_the_result_is_refused", function()
    load({ { gives = { { item = "sword" }, { weapon = "WEAPON_BAT" } }, uses = { weapon = "WEAPON_PISTOL" } } })
    local me = world.players[1]
    me.weapons.WEAPON_PISTOL = { ammo = 7, tintIndex = 3, components = { "clip" } }
    me.refuse = "sword"
    start(1, 1)
    finish()
    eq(me.weapons, { WEAPON_PISTOL = { ammo = 7, tintIndex = 3, components = { "clip" } } })
    me.refuse = nil
    start(1, 1)
    finish()
    eq({ me.weapons.WEAPON_PISTOL, me.weapons.WEAPON_BAT.ammo, me.items.sword }, { nil, 0, 1 })
end)

test("a_full_bag_stops_it_before_anything_is_taken", function()
    load({ SWORD, { gives = { item = "rare" }, uses = { item = "iron" } } })
    hold({ iron = 4, rare = 1 })
    world.players[1].max = 3
    start(1, 1)
    eq(#world.threads, 1)
    world.threads = {}
    fire(1, "raven_crafting:stop")
    start(1, 2)
    eq({ #world.threads, told() }, { 0, { "You have no room for rare" } })
end)

test("a_game_comes_first_and_losing_it_fails_or_stops", function()
    local function play(game, answer)
        load({ { gives = { item = "sword" }, uses = { item = "iron" }, game = game } })
        hold({ iron = 5 })
        world.game = answer
        start(1, 1)
        finish()
        return { world.players[1].items.iron, world.players[1].items.sword or 0, told()[1] }
    end
    eq(play("ring", true), { 4, 1 })
    eq(world.games, { "ring" })
    eq(play("ring", false), { 4, 0 })
    eq(play({ name = "ring", lost = "stop" }, false), { 5, 0, Config.Locale.game_lost })
    eq(play("ring", nil), { 5, 0, Config.Locale.game_failed })
end)

local function gamble(lost, onGame, more, back)
    load({ { gives = { item = "sword" }, uses = { item = "iron" }, onFail = back, game = { name = "ring", lost = lost } } }, nil, more)
    hold({ iron = 5 })
    world.game = false
    world.onGame = onGame
    start(1, 1, 3)
end

local function pressStop()
    source = 1
    world.handlers["raven_crafting:stop"]()
end

test("another_script_stops_a_game_without_a_cost", function()
    gamble("fail", function() world.api.stop(1) end)
    finish()
    eq({ world.games, world.players[1].items.iron, #sent("raven_crafting:made") }, { { "ring", "stop 1" }, 5, 0 })
end)

test("a_lost_game_is_paid_before_the_player_can_do_anything", function()
    gamble("fail")
    local first = true
    finish(function()
        if not first then
            pressStop()
        end
        first = false
    end)
    eq({ world.players[1].items.iron, #sent("raven_crafting:round"), #sent("raven_crafting:made") }, { 4, 0, 1 })
end)

test("a_lost_game_ends_the_row_and_the_next_craft_waits_for_its_time", function()
    gamble("fail", nil, { duration = 8000 })
    finish()
    eq({ world.players[1].items.iron, world.games, #sent("raven_crafting:ended") }, { 4, { "ring" }, 1 })
    start(1, 1)
    eq({ told(), world.games }, { { "You can craft again in 6 seconds" }, { "ring" } })
    world.time = world.time + 8000
    start(1, 1)
    finish()
    eq({ world.players[1].items.iron, #world.games }, { 3, 2 })
end)

test("a_full_bag_loses_the_consolation_and_not_the_loss", function()
    gamble("fail", function()
        world.players[1].max = 1
        world.players[1].items.hammer = 9
    end, nil, { { item = "wood", count = 5 }, { item = "ash" } })
    finish()
    local mine = world.players[1].items
    eq({ mine.iron, mine.wood, mine.ash }, { 4, nil, 1 })
end)

test("a_stop_while_the_vault_answers_puts_back_what_is_out", function()
    vaulted()
    start(1, 1, 1, { vault = 1 })
    local calls = 0
    world.onVault = function()
        calls = calls + 1
        if calls == 2 then
            world.handlers.onResourceStop("raven_crafting")
            coroutine.yield()
        end
    end
    assert(coroutine.resume(world.threads[1]))
    world.time = world.time + 5000
    assert(coroutine.resume(world.threads[1]))
    local home = world.vaults.home
    eq({ calls, home.items.iron, home.items.wood, home.accounts.money }, { 2, 10, 2, 500 })
    vaulted()
    start(1, 1, 1, { vault = 1 })
    finish()
    world.handlers.onResourceStop("raven_crafting")
    eq(world.vaults.home.items.iron, 7, "a craft that is over stays paid")
end)

test("what_leaves_a_vault_is_always_in_one_log", function()
    vaulted()
    start(1, 1, 1, { vault = 1 })
    finish()
    eq({ world.logged, #world.logs }, { true, 1 })
    vaulted()
    Config.Logs["Crafted"] = false
    start(1, 1, 1, { vault = 1 })
    finish()
    eq({ world.logged, #world.logs }, { false, 0 })
end)

test("a_stop_of_the_resource_logs_what_was_made_so_far", function()
    load({ SWORD })
    hold({ iron = 8 })
    start(1, 1, 4)
    for _ = 1, 2 do
        assert(coroutine.resume(world.threads[1]))
        world.time = world.time + 1000
    end
    world.handlers.onResourceStop("raven_crafting")
    eq(world.logs, { { "Crafted", "Player1 [1] made sword x1 at bench" } })
end)

test("a_lost_game_that_can_not_be_paid_still_takes_its_time", function()
    gamble("fail", function() world.players[1].items.iron = 0 end, { duration = 8000 })
    finish()
    hold({ iron = 5 })
    start(1, 1)
    eq({ #world.games, told()[2] }, { 1, "You can craft again in 6 seconds" })
end)

test("stopping_walking_away_or_a_full_bag_during_the_game_does_not_save_the_ingredients", function()
    for _, dodge in ipairs({
        function() pressStop() pressStop() end,
        function() world.coords[1] = vector3(90.0, 0.0, 0.0) end,
        function() world.dead[1] = true end,
        function() world.players[1].max = 0 end,
        function() world.players[1].job = { name = "taxi", grade = 0 } end,
    }) do
        gamble("fail", dodge, { jobs = { unemployed = 0 } })
        world.onGame = function()
            world.onGame = nil
            dodge()
        end
        finish()
        eq(world.players[1].items.iron < 5, true)
    end
    gamble("fail", pressStop)
    finish()
    eq({ world.players[1].items.iron, world.games, #sent("raven_crafting:ended") }, { 4, { "ring", "stop 1" }, 1 })
    gamble("stop", pressStop)
    finish()
    eq({ world.players[1].items.iron, told() }, { 5, { Config.Locale.game_lost } })
end)

test("a_game_won_after_a_stop_ends_without_a_cost", function()
    gamble("fail", pressStop)
    world.game = true
    finish()
    eq({ world.players[1].items.iron, world.players[1].items.sword }, { 5, nil })
end)

test("handcuffs_during_the_game_cost_nothing", function()
    gamble("fail", function() world.guarded[1] = true end)
    finish()
    eq({ world.players[1].items.iron, told() }, { 5, { Config.Locale.guarded } })
end)

test("restarting_the_games_costs_nothing", function()
    gamble("fail", function() world.handlers.onResourceStop("raven_minigames") end)
    finish()
    eq({ world.players[1].items.iron, told(), world.api.getCraft(1) }, { 5, { Config.Locale.game_failed } })
end)

test("the_items_of_a_booting_server_are_not_missing", function()
    load({ SWORD }, nil, nil, true)
    eq(world.console, {})
    world.booting = false
    world.handlers["esx:ready"]()
    hold({ iron = 2 })
    start(1, 1)
    eq({ #world.threads, world.console }, { 1, {} })
end)

test("a_stop_in_the_middle_of_a_save_still_sends_the_rest", function()
    load({ SWORD })
    for i = 1, 450 do
        world.api.setPoints("char:" .. i, "g", i)
    end
    local real, stopped = Config.DatabaseSave, false
    local rows = 0
    Config.DatabaseSave = function(list)
        rows = rows + #list
        if not stopped then
            stopped = true
            RavenCounters.flush(true)
        end
        return real(list)
    end
    RavenCounters.flush()
    eq({ rows, #world.saves }, { 450, 3 })
    eq(world.api.setPoints(("x"):rep(65), "g", 1), false)
end)

test("a_player_who_left_while_the_table_opened_is_not_kept", function()
    load({ SWORD }, nil, { vaults = { { source = "raven_vault", vault = "home" } } })
    world.vaults.home = { items = {}, accounts = {} }
    local real = Config.VaultSources.raven_vault.read
    Config.VaultSources.raven_vault.read = function(...)
        world.players[1] = nil
        return real(...)
    end
    fire(1, "raven_crafting:open", 1, 1)
    for i = 1, 20 do
        local name, value = debug.getupvalue(world.handlers["esx:playerDropped"], i)
        if name == "seen" then
            return eq(value[1], nil)
        end
    end
    error("the test does not find what it looks at")
end)

test("leaving_the_character_ends_the_craft_before_the_save_and_without_a_word", function()
    vaulted()
    start(1, 1, 2, { vault = 1 })
    local left = { stopped = 0 }
    Config.Hooks.Stopped = function() left.stopped = left.stopped + 1 end
    tick()
    world.sent = {}
    --@ The core still knows the player until the save is done
    world.handlers["esx:playerDropped"](1, "esx_player_logout")
    finish()
    local me, home = world.players[1], world.vaults.home
    eq({ me.items.iron, me.items.sword, me.money.money }, { 1, nil, 30 })
    eq({ home.items.iron, home.items.wood, home.accounts.money }, { 10, 2, 500 })
    eq({ told(), #sent("raven_crafting:ended"), left.stopped }, { {}, 0, 1 })
    eq(world.held, { { 1, "home", "home:1" }, { "over", 1, "home:1" } })
    source = 1
    world.handlers.playerDropped()
    eq(left.stopped, 1, "leaving the server afterwards tells it no second time")
end)

test("stopping_ends_it_and_keeps_what_was_made", function()
    load({ SWORD })
    hold({ iron = 9 })
    start(1, 1, 4)
    local steps = 0
    finish(function()
        steps = steps + 1
        if #sent("raven_crafting:made") == 2 then
            source = 1
            world.handlers["raven_crafting:stop"]()
        end
    end)
    eq({ world.players[1].items.sword, world.players[1].items.iron }, { 2, 5 })
    eq(sent("raven_crafting:ended")[1], { "raven_crafting:ended", 1, 2, 0 })
    eq(#world.logs, 1)
end)

test("hooks_say_no_and_change_the_chance_and_the_time", function()
    local seen
    load({ { gives = { item = "sword" }, uses = { item = "iron" }, chance = 10 } }, function()
        Config.Hooks = Config.Hooks or {}
    end)
    hold({ iron = 9 })
    Config.Hooks.WillCraft = function() return false, "Come back later" end
    start(1, 1)
    eq({ told(), #world.threads }, { { "Come back later" }, 0 })
    Config.Hooks.WillCraft = nil
    Config.Hooks.Chance = function() return 500 end
    Config.Hooks.Duration = function() return 7000 end
    Config.Hooks.Crafted = function(id, craft, outcome, given, taken)
        seen = { id, craft.recipe, outcome, given[1].name, taken[1].name, taken[1].count }
    end
    start(1, 1)
    eq(sent("raven_crafting:started")[1][7], 7000)
    finish()
    eq(seen, { 1, "sword", "success", "sword", "iron", 1 })
    Config.Hooks.Chance = function() error("typo") end
    start(1, 1)
    eq(#world.threads, 2)
end)

test("another_script_can_craft_for_a_player_anywhere", function()
    load({ SWORD })
    hold({ iron = 4 })
    world.coords[1] = vector3(900.0, 0.0, 0.0)
    eq({ world.api.craft(1, "bench", "nothing") }, { false, "no_recipe" })
    eq({ world.api.craft(7, "bench", "sword") }, { false, "no_recipe" })
    eq({ world.api.craft(1, "bench", "sword", { count = 2 }) }, { true })
    eq(world.api.getCraft(1), { table = "bench", recipe = "sword", method = "1", count = 2, round = 1, remote = true })
    eq({ world.api.craft(1, "bench", "sword") }, { false, "busy" })
    finish()
    eq(world.players[1].items.sword, 2)
    eq(#sent("raven_crafting:nearby"), 0)
end)

test("points_can_be_read_and_changed_from_outside", function()
    load({ SWORD })
    eq(world.api.addPoints(1, "swords", 3), true)
    eq({ world.api.addPoints(1, "swords", -9) }, { true, 0 })
    eq({ world.api.setPoints("char:offline", "swords", 4) }, { true, 4 })
    eq({ world.api.getPoints("char:offline", "swords"), world.api.getPoints(9, "swords") }, { 4, nil })
    eq({ world.api.setPoints(1, "", 4), world.api.setPoints(1, "x", 0 / 0), world.api.setPoints(1, ("x"):rep(101), 1) }, { false, false, false })
    eq(#world.logs, 3)
end)

test("players_close_by_get_the_effect_from_one_look_at_everyone", function()
    load({ { gives = { item = "sword" }, uses = { item = "iron" }, effects = { success = "shine" } } })
    hold({ iron = 9 })
    world.players[3] = player(3, "char:three")
    world.coords[3] = vector3(500.0, 0.0, 0.0)
    world.players[4] = player(4, "char:four")
    world.coords[4], world.bucket[4] = world.coords[1], 7
    start(1, 1, 2)
    finish()
    local near = sent("raven_crafting:nearby")
    eq(#near, 2)
    eq(near[1], { "raven_crafting:nearby", 2, 1, 1, 1, 1, 1, 1 })
    eq(world.reads, 1)
end)

test("two_tables_never_share_the_list_of_players_close_by", function()
    load({ SWORD })
    world.coords[2] = vector3(500.0, 0.0, 0.0)
    local def = { recipes = { { gives = { item = "sword" }, uses = { item = "iron" }, effects = { success = "shine" } } }, duration = 1000 }
    local function at(name, count, coords)
        local points = {}
        for i = 1, count do
            points[i] = { coords = coords, radius = 1.5 }
        end
        return { name = name, recipes = def.recipes, duration = def.duration, points = points }
    end
    load({ SWORD }, function()
        AddTable(at("desk", 11, vector3(table.unpack(BENCH))))
        AddTable(at("desk1", 1, vector3(500.0, 0.0, 0.0)))
    end)
    world.players[3], world.players[4] = player(3, "char:three"), player(4, "char:four")
    world.coords[3], world.coords[4] = vector3(500.0, 0.0, 0.0), vector3(500.0, 0.0, 0.0)
    hold({ iron = 1 })
    hold({ iron = 1 }, 3)
    fire(1, "raven_crafting:start", 2, 11, 1, 1, 1)
    fire(3, "raven_crafting:start", 3, 1, 1, 1, 1)
    finish()
    local got = {}
    for _, row in ipairs(sent("raven_crafting:nearby")) do
        got[row[3]] = row[2]
    end
    eq({ got[1], got[3] }, { 2, 4 })
end)

test("a_recipe_with_an_unknown_item_is_off_and_named_once", function()
    load({ SWORD, { gives = { item = "plasma" }, uses = { item = "iron" } }, { gives = { weapon = "WEAPON_NOTHING" }, uses = { item = "iron" } } }, nil,
        { vaults = { { source = "no_vault" } } })
    eq(world.console, {
        "warning config there is no vault source no_vault in config.vault.server.lua",
        "warning config table bench: 2 of 3 recipes can not be crafted, these do not exist: WEAPON_NOTHING, plasma",
    })
    eq(world.loaded, { tables = 1, recipes = 3 })
    world.handlers["esx:itemsRefreshed"]()
    eq(#world.console, 2)
    hold({ iron = 9 })
    start(1, 2)
    eq(told(), { Config.Locale.unavailable })
end)

test("too_many_requests_are_dropped", function()
    load({ SWORD })
    for _ = 1, 10 do
        source = 1
        world.handlers["raven_crafting:open"](1, 1)
    end
    eq(#sent("raven_crafting:opened"), 4)
end)

test("two_players_never_get_the_same_thing_out_of_one_vault", function()
    for _, slow in ipairs({ false, true }) do
        vaulted()
        world.may[2] = true
        world.vaults.home.items = { iron = 4, wood = 5 }
        for id = 1, 2 do
            world.players[id].items.iron = 0
            world.players[id].money.money = 100
            fire(id, "raven_crafting:open", 1, 1)
        end
        --@ Another script takes its time to answer, both crafts wait in it together
        world.onVault = slow and function() Wait(50) end or nil
        start(1, 1, 1, { vault = 1 })
        start(2, 1, 1, { vault = 1 })
        finish()
        local one, two, home = world.players[1], world.players[2], world.vaults.home
        eq((one.items.sword or 0) + (two.items.sword or 0), 1)
        eq({ home.items.iron, home.items.wood }, { 0, 4 })
        eq(one.money.money + two.money.money, 100)
        eq(#told(1) + #told(2), 1)
    end
end)

test("the_owner_emptying_the_vault_during_a_craft_costs_the_crafter_nothing", function()
    vaulted()
    start(1, 1, 1, { vault = 1 })
    world.vaults.home.items.iron = 0
    finish()
    eq({ world.players[1].items.iron, world.players[1].money.money, world.vaults.home.items.wood }, { 1, 30, 2 })
    eq(world.players[1].items.sword, nil)
end)

local function parcels(send, more)
    local recipe = { name = "parcel", label = "Parcel", image = "box.png", uses = { item = "iron" }, send = send }
    for key, value in pairs(more or {}) do
        recipe[key] = value
    end
    load({ recipe })
    hold({ iron = 5 })
end

test("a_recipe_without_a_result_tells_another_script_and_counts_as_made", function()
    parcels({ { export = "my_exp:add", args = { 50, "driving" } }, { event = "my:event", on = "failed" }, { clientEvent = "my:page", on = "always" } })
    start(1, 1, 2)
    finish()
    eq(world.players[1].items.iron, 3)
    eq(#world.told, 2)
    local row = world.told[1]
    eq({ row[1], row[2], row[3], row[4].recipe, row[4].table, row[5] }, { 1, 50, "driving", "parcel", "bench", "success" })
    eq({ world.events, #sent("my:page", 1) }, { {}, 2 })
    eq(sent("raven_crafting:ended", 1)[1], { "raven_crafting:ended", 1, 2, 0 })
    eq(world.logs[1][2], "Player1 [1] made parcel x2 at bench")
end)

test("a_script_that_is_not_there_does_not_stop_a_craft", function()
    parcels({ export = "gone:add" }, { gives = { item = "sword" } })
    start(1, 1)
    finish()
    eq({ world.players[1].items.iron, world.players[1].items.sword }, { 4, 1 })
    eq(world.console[1]:find("error send gone:add of parcel failed", 1, true), 1)
end)

test("a_script_that_has_to_agree_can_refuse", function()
    parcels({ export = "my_exp:add", must = true }, { gives = { item = "sword" }, limit = { count = 1, ever = true } })
    world.answer = false
    start(1, 1)
    finish()
    eq({ world.players[1].items.iron, world.players[1].items.sword, told() }, { 5, nil, { Config.Locale.send_refused } })
    world.answer = nil
    start(1, 1)
    finish()
    eq({ world.players[1].items.iron, world.players[1].items.sword, #world.told }, { 4, 1, 2 })
    start(1, 1)
    eq(told()[2], Config.Locale.limit_over)
end)

test("what_was_agreed_to_goes_through_whatever_the_bag_says", function()
    parcels({ export = "my_exp:add", must = true }, { gives = { item = "sword" } })
    world.players[1].refuse = "sword"
    start(1, 1)
    finish()
    eq({ world.players[1].items.iron, world.players[1].items.sword }, { 4, 1 })
    parcels({ export = "my_exp:add", must = true }, { gives = { item = "sword" } })
    world.answer = false
    world.onTell = function() source = 1 world.handlers.playerDropped() world.players[1] = nil end
    start(1, 1)
    finish()
    eq(world.console, { "error trade iron x1 could not go back to char:one (id 1)" })
end)

local function experienced(recipe, have)
    load({ recipe }, function()
        Config.Customs = { exp = { label = "Experience" } }
    end)
    world.exp[1] = have
    Config.CustomActions = { exp = {
        get = function(id) return world.exp[id] end,
        take = function(id, count) world.exp[id] = world.exp[id] - count return not world.expBroken end,
        give = function(id, count) world.exp[id] = world.exp[id] + count end,
    } }
    world.handlers["esx:itemsRefreshed"]()
end

test("experience_of_another_script_is_taken_and_given_like_an_item", function()
    experienced({ gives = { custom = "exp", count = 50 }, uses = { item = "iron" } }, 10)
    hold({ iron = 2 })
    fire(1, "raven_crafting:open", 1, 1)
    eq(sent("raven_crafting:opened", 1)[1][8], { 10 })
    start(1, 1, 2)
    finish()
    eq({ world.exp[1], world.players[1].items.iron }, { 110, 0 })
    eq(sent("raven_crafting:customs", 1)[2], { "raven_crafting:customs", 1, 1, { 110 } })
    experienced({ gives = { item = "sword" }, uses = { custom = "exp", count = 100 } }, 150)
    start(1, 1, 2)
    finish()
    eq({ world.exp[1], world.players[1].items.sword }, { 50, 1 })
    eq(told(), { "You need 50 more exp" })
end)

test("a_limit_of_the_whole_server_is_never_passed_by_two_at_once", function()
    load({ { gives = { item = "sword" }, uses = { item = "iron" }, limit = { count = 1, every = "day", per = "server" } } })
    hold({ iron = 5 })
    hold({ iron = 5 }, 2)
    start(1, 1)
    start(2, 1)
    finish()
    eq((world.players[1].items.sword or 0) + (world.players[2].items.sword or 0), 1)
    eq(#told(1) + #told(2), 1)
    RavenCounters.flush()
    eq({ world.saves[1][1], world.saves[1][2], world.saves[1][3] }, { "#server", "limit:bench:sword", 1 })
end)

test("a_refused_craft_gives_its_place_in_the_limit_back", function()
    load({ { gives = { item = "sword" }, uses = { { item = "iron" }, { item = "wood" } }, limit = { count = 1, ever = true, per = "server" } } }, nil,
        { vaults = { { source = "raven_vault", vault = "home" } } })
    world.vaults.home = { items = { wood = 1 } }
    hold({ iron = 2 })
    fire(1, "raven_crafting:open", 1, 1)
    world.vaultRefuses = "wood"
    start(1, 1, 1, { vault = 1 })
    finish()
    eq(world.api.getLimits(1, "bench")[1].used, 0)
    world.vaultRefuses = nil
    start(1, 1, 1, { vault = 1 })
    finish()
    eq({ world.players[1].items.sword, world.api.getLimits(2, "bench", "sword")[1].left }, { 1, -1 })
end)

test("a_limit_of_a_job_counts_for_everyone_in_it", function()
    load({ { gives = { item = "sword" }, uses = { item = "iron" }, limit = { { count = 1, hours = 1, per = "job" }, { count = 5, hours = 1 } } } })
    hold({ iron = 5 })
    hold({ iron = 5 }, 2)
    start(1, 1)
    finish()
    start(2, 1)
    eq(told(2), { "It was done as often as it can be, again in 60 minutes" })
    world.players[2].job = { name = "smith", grade = 0 }
    start(2, 1)
    finish()
    eq(world.players[2].items.sword, 1)
end)

test("limits_can_be_started_over_for_one_player_or_everybody", function()
    load({ { gives = { item = "sword" }, uses = { item = "iron" }, limit = { count = 1, ever = true } } })
    hold({ iron = 9 })
    hold({ iron = 9 }, 2)
    start(1, 1)
    start(2, 1)
    finish()
    eq(world.api.resetLimits(1, "bench", "sword"), 1)
    eq(world.deleted, { { "limit:bench:sword", "char:one" } })
    start(1, 1)
    start(2, 1)
    finish()
    eq({ world.players[1].items.sword, world.players[2].items.sword }, { 2, 1 })
    world.commands.craftreset(1, { "all", "bench" })
    eq(told(1)[1], "1 limits reset")
    start(2, 1)
    finish()
    eq(world.players[2].items.sword, 2)
    eq({ world.api.resetLimits(nil, "nothing"), world.api.resetLimits(9, "bench") }, { 0, 0 })
end)

test("a_closed_table_or_recipe_says_when_it_opens", function()
    load({ { gives = { item = "sword" }, uses = { item = "iron" }, open = { before = "2020-01-01" } }, { name = "b", gives = { item = "sword" }, uses = { item = "iron" }, open = { after = "2099-01-01" } } })
    hold({ iron = 5 })
    start(1, 1)
    start(1, 2)
    eq(told()[1], Config.Locale.closed_over)
    eq(told()[2]:find("it opens in %d+ minutes") ~= nil, true)
    eq({ world.api.isOpen("bench"), world.api.isOpen("bench", "sword"), world.api.isOpen("bench", "none") }, { true, false })
    fire(1, "raven_crafting:open", 1, 1)
    local hours = sent("raven_crafting:opened", 1)[1][9]
    eq({ hours[1], hours[2][1], hours[2][3] }, { { 1, 1, false }, 2, false })
    eq(world.players[1].items.iron, 5)
end)

test("a_table_that_moves_is_only_used_where_it_is", function()
    local points = {}
    for i = 1, 4 do
        points[i] = { coords = vector3(table.unpack(BENCH)) }
    end
    load({ SWORD }, nil, { points = points, roam = { show = 1, minutes = 30 } })
    hold({ iron = 9 })
    local at = world.api.getSpots("bench")
    eq({ #at, world.state.raven_crafting }, { 1, { ["1"] = at } })
    local other = at[1] % 4 + 1
    fire(1, "raven_crafting:start", 1, other, 1, 1, 1)
    fire(1, "raven_crafting:open", 1, other)
    eq(told(), { Config.Locale.moved, Config.Locale.moved })
    eq(world.api.moveSpots("bench"), true)
    eq(world.api.getSpots("bench")[1] ~= at[1], true)
    fire(1, "raven_crafting:start", 1, world.api.getSpots("bench")[1], 1, 1, 1)
    finish()
    eq(world.players[1].items.sword, 1)
    eq(world.api.getSpots("nothing"), nil)
end)

local function taser(more)
    local limit = { count = 1, ever = true, whileJob = true }
    for key, value in pairs(more or {}) do
        limit[key] = value
    end
    load({ { gives = { weapon = "WEAPON_BAT" }, limit = limit, jobs = { police = 0 } } })
    world.players[1].job = { name = "police", grade = 0 }
end

local function hire(name)
    local last = world.players[1].job
    world.players[1].job = { name = name, grade = 0 }
    world.handlers["esx:setJob"](1, world.players[1].job, last)
end

test("a_free_item_is_handed_out_once_until_the_player_leaves_the_job", function()
    taser()
    start(1, 1)
    finish()
    eq(world.players[1].weapons.WEAPON_BAT ~= nil, true)
    world.players[1].weapons.WEAPON_BAT = nil
    start(1, 1)
    eq(told(), { Config.Locale.limit_over })
    hire("police")
    eq(world.api.getLimits(1, "bench")[1].used, 1)
    hire("taxi")
    start(1, 1)
    eq(told()[2], Config.Locale.no_access)
    hire("police")
    start(1, 1)
    finish()
    eq(world.players[1].weapons.WEAPON_BAT ~= nil, true)
end)

test("who_leaves_the_job_gives_it_back_when_the_config_says_so", function()
    taser({ takeBack = true })
    start(1, 1)
    finish()
    hire("taxi")
    eq({ world.players[1].weapons.WEAPON_BAT, told() }, { nil, { "You left the job and gave back WEAPON_BAT" } })
    world.players[1].weapons.WEAPON_BAT = { ammo = 0 }
    hire("police")
    hire("taxi")
    eq(world.players[1].weapons.WEAPON_BAT ~= nil, true)
end)

test("only_what_was_made_in_the_job_is_taken_back_and_only_once", function()
    local limit = { count = 5, ever = true, whileJob = true, takeBack = true, tries = true, name = "kit" }
    load({
        { gives = { item = "sword" }, uses = { item = "iron" }, limit = limit, chance = 60, jobs = { police = 0 }, methods = { {}, { name = "b" }, { name = "c" } } },
        { gives = { item = "gem", count = 2 }, uses = { item = "iron" }, limit = limit, jobs = { police = 0 } },
    })
    world.players[1].job = { name = "police", grade = 0 }
    hold({ iron = 9, sword = 3, gem = 3 })
    start(1, 1)
    finish()
    world.roll = 0.9
    start(1, 1, 2)
    finish()
    eq({ world.players[1].items.sword, world.api.getLimits(1, "bench")[1].used }, { 4, 3 })
    hire("taxi")
    eq({ world.players[1].items.sword, world.players[1].items.gem, world.players[1].items.iron }, { 3, 3, 6 })
    eq(told(), { Config.Locale.taken_back:format("sword") })
    hire("police")
    eq(world.api.getLimits(1, "bench")[1].used, 0)
end)

test("what_is_not_there_stays_owed_until_it_is_reset", function()
    taser({ takeBack = true })
    start(1, 1)
    finish()
    world.players[1].weapons.WEAPON_BAT = nil
    hire("taxi")
    hire("police")
    start(1, 1)
    eq(told(), { Config.Locale.limit_over })
    eq(world.api.resetLimits(1, "bench"), 1)
    start(1, 1)
    finish()
    eq(world.players[1].weapons.WEAPON_BAT ~= nil, true)
    hire("taxi")
    eq({ world.players[1].weapons.WEAPON_BAT, world.api.getPoints(1, "back:bench:weapon:WEAPON_BAT") }, { nil, 0 })
end)

test("leaving_the_job_while_another_script_answers_leaves_nothing_behind", function()
    local limit = { count = 1, ever = true, whileJob = true, takeBack = true }
    load({ { gives = { item = "sword" }, uses = { item = "iron" }, limit = limit, jobs = { police = 0 },
        vaults = { { source = "raven_vault", vault = "home" } } } })
    world.players[1].job = { name = "police", grade = 0 }
    world.vaults.home = { items = { iron = 5 }, accounts = {} }
    world.onVault = function() hire("taxi") end
    fire(1, "raven_crafting:open", 1, 1)
    start(1, 1, 1, { vault = 1 })
    finish()
    eq({ world.players[1].items.sword, world.vaults.home.items.iron }, { nil, 5 })
    hire("police")
    eq(world.api.getLimits(1, "bench")[1].used, 0)

    load({ { gives = { item = "sword" }, uses = { item = "iron" }, limit = limit, jobs = { police = 0 }, send = { export = "my_exp:add", must = true } } })
    world.players[1].job = { name = "police", grade = 0 }
    hold({ iron = 1 })
    world.onTell = function() hire("taxi") end
    start(1, 1)
    finish()
    eq(world.players[1].items.sword, 0)
end)

test("a_stop_of_the_resource_while_another_script_answers_gives_everything_back", function()
    load({ { gives = { item = "sword" }, uses = { item = "iron" }, limit = { count = 1, ever = true }, send = { export = "my_exp:add", must = true } } })
    hold({ iron = 5 })
    local after
    world.onTell = function()
        world.handlers.onResourceStop("raven_crafting")
        after = { world.players[1].items.iron, world.api.getLimits(1, "bench")[1].used }
    end
    start(1, 1)
    finish()
    eq(after, { 5, 0 })
end)

local function never()
    while true do
        Wait(1000)
    end
end

--@ Runs until everything waits for the script that stops, then a little longer
local function stopWhileItAnswers(resource, step)
    for _ = 1, 8 do
        step(500)
    end
    world.handlers.onResourceStop(resource)
    for _ = 1, 4 do
        step(500)
    end
end

test("a_script_that_stops_while_it_answers_ends_the_craft", function()
    load({ { gives = { item = "sword" }, uses = { item = "iron" }, limit = { count = 1, ever = true }, send = { export = "my_exp:add", must = true } } })
    hold({ iron = 5 })
    world.onTell = never
    start(1, 1)
    stopWhileItAnswers("other", tick)
    eq({ world.players[1].items.iron, world.api.getCraft(1) ~= nil }, { 4, true })
    stopWhileItAnswers("my_exp", tick)
    eq({ world.players[1].items.iron, world.players[1].items.sword, world.api.getCraft(1) }, { 5 })
    eq(world.api.getLimits(1, "bench")[1].used, 0)
    eq(world.console, { "error send my_exp:add of sword failed: my_exp stopped before it answered" })

    world.console = {}
    start(1, 1)
    for _ = 1, 8 do
        tick(500)
    end
    source = 1
    world.handlers.playerDropped()
    world.players[1] = nil
    stopWhileItAnswers("my_exp", tick)
    eq(world.console[2], "error trade iron x1 could not go back to char:one (id 1)")
end)

test("a_vault_that_stops_while_it_answers_ends_the_craft_and_the_opening", function()
    load({ { gives = { item = "sword" }, uses = { item = "iron" }, limit = { count = 1, ever = true }, vaults = { { source = "raven_vault", vault = "home" } } } })
    world.vaults.home = { items = { iron = 5 }, accounts = {} }
    fire(1, "raven_crafting:open", 1, 1)
    world.onVault = never
    start(1, 1, 1, { vault = 1 })
    stopWhileItAnswers("raven_vault", tick)
    eq({ world.api.getCraft(1), world.players[1].items.sword, world.vaults.home.items.iron }, { [3] = 5 })
    eq({ told(), world.api.getLimits(1, "bench")[1].used }, { { Config.Locale.vault_gone }, 0 })
end)

test("a_stop_while_a_vault_answers_does_not_use_up_the_limit", function()
    load({ { gives = { item = "sword" }, uses = { item = "iron" }, limit = { count = 1, ever = true }, vaults = { { source = "raven_vault", vault = "home" } } } })
    world.vaults.home = { items = { iron = 5 }, accounts = {} }
    fire(1, "raven_crafting:open", 1, 1)
    local used
    world.onVault = function()
        world.handlers.onResourceStop("raven_crafting")
        used = world.api.getLimits(1, "bench")[1].used
    end
    start(1, 1, 1, { vault = 1 })
    finish()
    eq(used, 0)
end)

test("a_new_job_only_reads_the_counters_when_a_limit_cares", function()
    load({ { gives = { item = "sword" }, uses = { item = "iron" }, limit = { count = 1, ever = true, whileJob = true }, jobs = { police = 0 } } })
    local asked = 0
    local await = MySQL.query.await
    MySQL.query.await = function(...)
        asked = asked + 1
        return await(...)
    end
    world.players[1].job = { name = "taxi", grade = 0 }
    hire("miner")
    local before = asked
    hire("police")
    hire("taxi")
    MySQL.query.await = await
    eq({ before, asked > 0 }, { 0, true })
end)

test("a_mistake_in_a_function_of_the_config_never_keeps_what_a_vault_gave", function()
    experienced({ gives = { item = "sword" }, uses = { { custom = "exp", count = 1 }, { item = "iron" } }, limit = { count = 1, ever = true },
        vaults = { { source = "raven_vault", vault = "home" } } }, 5)
    world.vaults.home = { items = { iron = 5 }, accounts = {} }
    world.onVault = function()
        Config.CustomActions.exp.get = function() error("broken") end
    end
    fire(1, "raven_crafting:open", 1, 1)
    start(1, 1, 1, { vault = 1 })
    finish()
    eq({ world.vaults.home.items.iron, world.exp[1], world.players[1].items.sword }, { 5, 5, nil })
    eq(world.api.getLimits(1, "bench")[1].used, 0)
end)

test("the_window_counts_only_what_the_player_still_has", function()
    load({ { gives = { item = "sword" }, uses = { item = "iron" }, limit = { count = 3, ever = true, owned = true } } })
    hold({ iron = 9 })
    start(1, 1, 2)
    finish()
    world.players[1].items.sword = 0
    start(1, 1)
    finish()
    local made = sent("raven_crafting:made", 1)
    eq({ made[2][5][1][2], made[3][5][1][2] }, { 2, 1 })
end)

local function queue(people, tweak, extra)
    extra = extra or {}
    extra.people = people
    load({ SWORD }, tweak, extra)
    world.players[3] = player(3, "char:three")
    world.coords[3] = world.coords[1]
    for id = 1, 3 do
        hold({ iron = 9 }, id)
    end
end

local function opened(id)
    return #sent("raven_crafting:opened", id)
end

test("a_table_for_two_makes_the_third_wait_in_line", function()
    queue(2)
    for id = 1, 3 do
        fire(id, "raven_crafting:open", 1, 1)
    end
    eq({ opened(1), opened(2), opened(3) }, { 1, 1, 0 })
    eq(told(3), { Config.Locale.in_line:format(1) })
    eq(world.api.getQueue("bench"), { users = { 1, 2 }, line = { 3 } })
    fire(3, "raven_crafting:start", 1, 1, 1, 1, 1)
    eq(told(3)[2], Config.Locale.in_use)
    fire(1, "raven_crafting:close")
    tick()
    eq(sent("raven_crafting:turn"), { { "raven_crafting:turn", 3, 1, 1 } })
    fire(1, "raven_crafting:open", 1, 1)
    eq({ opened(1), told(1) }, { 1, { Config.Locale.in_line:format(1) } })
    fire(3, "raven_crafting:open", 1, 1)
    eq(opened(3), 1)
end)

test("who_does_not_take_their_turn_loses_it", function()
    queue(1)
    for id = 1, 3 do
        fire(id, "raven_crafting:open", 1, 1)
    end
    eq(told(3), { Config.Locale.in_line:format(2) })
    fire(1, "raven_crafting:close")
    tick()
    eq(told(3)[2], Config.Locale.in_line:format(1))
    tick(16000)
    eq(sent("raven_crafting:turn")[2], { "raven_crafting:turn", 3, 1, 1 })
    eq(world.api.getQueue("bench"), { users = { 3 }, line = {} })
end)

test("a_turn_without_a_window_is_over_with_the_craft", function()
    for _, iron in ipairs({ 9, 0 }) do
        queue(1)
        world.players[2].items.iron = iron
        for id = 1, 3 do
            fire(id, "raven_crafting:open", 1, 1)
        end
        fire(1, "raven_crafting:close")
        tick()
        start(2, 1)
        for _ = 1, 4 do
            tick()
        end
        eq(world.players[2].items.sword, iron > 0 and 1 or nil)
        eq(#sent("raven_crafting:turn", 3), 1)
    end
end)

test("nobody_is_late_who_just_crafted_or_was_alone", function()
    queue(1)
    fire(1, "raven_crafting:open", 1, 1)
    world.time = world.time + 900000
    fire(2, "raven_crafting:open", 1, 1)
    eq({ #sent("raven_crafting:late"), opened(2) }, { 0, 0 })
    tick(250000)
    start(1, 1)
    for _ = 1, 4 do
        tick()
    end
    eq(world.players[1].items.sword, 1)
    tick(250000)
    eq(#sent("raven_crafting:late"), 0)
    tick(60000)
    eq({ #sent("raven_crafting:late", 1), #sent("raven_crafting:turn", 2) }, { 1, 1 })
    queue(1, nil, { idle = false })
    fire(1, "raven_crafting:open", 1, 1)
    fire(2, "raven_crafting:open", 1, 1)
    tick(9000000)
    eq(#sent("raven_crafting:late"), 0)
end)

test("only_a_craft_that_came_to_an_end_keeps_a_place_for_longer", function()
    for _, again in ipairs({
        function() fire(1, "raven_crafting:open", 1, 1) end,
        function() world.players[1].items.iron = 0 start(1, 1) end,
        function() start(1, 1) tick() fire(1, "raven_crafting:stop") end,
    }) do
        queue(1)
        fire(1, "raven_crafting:open", 1, 1)
        fire(2, "raven_crafting:open", 1, 1)
        for _ = 1, 4 do
            tick(80000)
            if #sent("raven_crafting:late", 1) == 0 then
                again()
            end
        end
        tick()
        eq({ #sent("raven_crafting:late", 1), #sent("raven_crafting:turn", 2) }, { 1, 1 })
    end
end)

test("the_line_hears_when_the_table_moves_or_somebody_leaves", function()
    queue(1)
    for id = 1, 3 do
        fire(id, "raven_crafting:open", 1, 1)
    end
    source = 2
    world.handlers.playerDropped()
    eq(told(3), { Config.Locale.in_line:format(2), Config.Locale.in_line:format(1) })
    RavenSpots.at = function() return false end
    fire(1, "raven_crafting:close")
    tick()
    eq({ told(3)[3], #sent("raven_crafting:turn") }, { Config.Locale.moved, 0 })
end)

test("walking_away_or_leaving_the_server_gives_the_place_away", function()
    queue(1)
    fire(1, "raven_crafting:open", 1, 1)
    fire(2, "raven_crafting:open", 1, 1)
    fire(3, "raven_crafting:open", 1, 1)
    tick()
    world.coords[1] = vector3(900.0, 0.0, 0.0)
    world.coords[2] = vector3(900.0, 0.0, 0.0)
    tick()
    eq(sent("raven_crafting:turn"), { { "raven_crafting:turn", 3, 1, 1 } })
    source = 3
    world.handlers.playerDropped()
    eq(world.api.getQueue("bench"), { users = {}, line = {} })
end)

test("leaving_the_character_gives_the_table_to_the_next", function()
    queue(1)
    fire(1, "raven_crafting:open", 1, 1)
    fire(2, "raven_crafting:open", 1, 1)
    world.handlers["esx:playerDropped"](1, "esx_player_logout")
    tick()
    eq(sent("raven_crafting:turn"), { { "raven_crafting:turn", 2, 1, 1 } })
end)

test("a_craft_keeps_the_place_after_its_window_closed", function()
    queue(1)
    fire(1, "raven_crafting:open", 1, 1)
    start(1, 1)
    fire(1, "raven_crafting:close")
    fire(2, "raven_crafting:open", 1, 1)
    eq({ opened(2), world.api.getQueue("bench") }, { 0, { users = { 1 }, line = { 2 } } })
    finish()
    eq(#sent("raven_crafting:turn", 2), 1)
end)

test("a_window_that_never_closes_is_closed_when_others_wait", function()
    queue(1)
    fire(1, "raven_crafting:open", 1, 1)
    fire(2, "raven_crafting:open", 1, 1)
    tick(200000)
    eq(#sent("raven_crafting:late"), 0)
    tick(200000)
    eq({ #sent("raven_crafting:late", 1), #sent("raven_crafting:turn", 2) }, { 1, 1 })
end)

test("the_time_of_a_table_gives_the_place_to_the_next", function()
    queue(1, nil, { time = 60, idle = false })
    fire(1, "raven_crafting:open", 1, 1)
    fire(2, "raven_crafting:open", 1, 1)
    tick(50000)
    start(1, 1)
    eq(#sent("raven_crafting:late"), 0)
    for _ = 1, 5 do
        tick(11000)
    end
    eq({ sent("raven_crafting:late", 1), #sent("raven_crafting:turn", 2), world.players[1].items.sword }, { { { "raven_crafting:late", 1, 1, true } }, 1, 1 })
end)

test("a_time_for_who_keeps_others_waiting_begins_with_the_line", function()
    queue(1, nil, { time = { seconds = 60, waiting = true }, idle = false })
    fire(1, "raven_crafting:open", 1, 1)
    world.time = world.time + 900000
    fire(2, "raven_crafting:open", 1, 1)
    tick(30000)
    eq(#sent("raven_crafting:late"), 0)
    tick(31000)
    eq({ #sent("raven_crafting:late", 1), #sent("raven_crafting:turn", 2) }, { 1, 1 })
end)

test("without_a_line_the_table_is_only_in_use", function()
    queue(1, function() Config.Queue.enable = false end)
    fire(1, "raven_crafting:open", 1, 1)
    fire(2, "raven_crafting:open", 1, 1)
    eq({ told(2), world.api.getQueue("bench").line }, { { Config.Locale.in_use }, {} })
    queue(1, function() Config.Window.enable = false end)
    fire(1, "raven_crafting:open", 1, 1)
    fire(2, "raven_crafting:open", 1, 1)
    eq({ opened(1), opened(2) }, { 1, 1 })
    start(1, 1)
    start(2, 1)
    eq(told(2), { Config.Locale.in_use })
    finish()
    start(2, 1)
    finish()
    eq({ world.players[1].items.sword, world.players[2].items.sword }, { 1, 1 })
end)

test("players_close_by_hear_when_the_work_begins_and_ends", function()
    load({ { gives = { item = "sword" }, uses = { item = "iron" }, effects = { work = { { sound = "a", nearby = false }, { sound = "b" } } } } })
    Config.Hooks.Duration = function() return 4000 end
    hold({ iron = 9 })
    start(1, 1)
    finish()
    local function near()
        local out = {}
        for i, row in ipairs(sent("raven_crafting:nearby")) do
            out[i] = { row[8], row[9] }
        end
        return out
    end
    eq(near(), { { 0, 4000 }, { 1 } })
    start(1, 1)
    tick(10)
    fire(1, "raven_crafting:stop")
    eq(near()[4], { 5 })
    start(1, 1)
    tick(10)
    world.handlers["esx:playerDropped"](1, "esx_player_logout")
    eq(near()[6], { 5 }, "the work does not go on without the player")
    source = 1
    world.handlers.playerDropped()
    eq(#near(), 6)
end)

test("players_close_by_hear_a_stop_without_any_work", function()
    load({ { gives = { item = "sword" }, uses = { item = "iron" }, effects = { stop = { sound = "a" } } } })
    hold({ iron = 9 })
    start(1, 1)
    tick(10)
    fire(1, "raven_crafting:stop")
    eq(#sent("raven_crafting:nearby"), 1)
    start(1, 1)
    finish()
    eq(#sent("raven_crafting:nearby"), 1)
end)

test("a_limit_of_what_the_player_still_has_replaces_what_is_gone", function()
    taser({ owned = true })
    start(1, 1)
    finish()
    eq(world.api.getLimits(1, "bench")[1].used, 1)
    world.players[1].weapons.WEAPON_BAT = nil
    eq(world.api.getLimits(1, "bench")[1].used, 0)
    fire(1, "raven_crafting:open", 1, 1)
    eq(sent("raven_crafting:opened", 1)[1][5], {})
    start(1, 1)
    finish()
    eq(world.players[1].weapons.WEAPON_BAT ~= nil, true)
end)

test("a_new_character_starts_without_the_counts_of_a_deleted_one", function()
    taser()
    start(1, 1)
    finish()
    world.handlers["esx:playerLoaded"](1, {}, false)
    eq(world.api.getLimits(1, "bench")[1].used, 1)
    world.handlers["esx:playerLoaded"](1, {}, true)
    eq(world.api.getLimits(1, "bench")[1].used, 0)
end)
