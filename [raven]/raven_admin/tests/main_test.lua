local world

local function xplayer(id)
    local p = { source = id, identifier = "char:" .. id, job = { name = "police", grade = 2 }, inv = { bread = 2 }, bank = 100, guns = { WEAPON_BAT = 0 }, calls = {} }
    p.getName = function() return "Char" .. id end
    p.getGroup = function() return "user" end
    p.setGroup = function(group) p.newGroup = group end
    p.setCoords = function(coords) p.coords = coords end
    p.setJob = function(job, grade) p.job = { name = job, grade = grade } end
    p.getInventory = function()
        local out = {}
        for name, count in pairs(p.inv) do
            out[#out + 1] = { name = name, label = name:upper(), count = count }
        end
        return out
    end
    p.getInventoryItem = function(name) return { count = p.inv[name] or 0 } end
    p.addInventoryItem = function(name, n, reason, force)
        p.calls[#p.calls + 1] = { name, n, reason, force }
        p.inv[name] = (p.inv[name] or 0) + n
        return true
    end
    p.removeInventoryItem = function(name, n) p.inv[name] = p.inv[name] - n end
    p.getAccounts = function() return { { name = "bank", label = "Bank", money = p.bank } } end
    p.setAccountMoney = function(_, n) p.bank = n end
    p.addAccountMoney = function(_, n) p.bank = p.bank + n end
    p.getLoadout = function()
        local out = {}
        for name, ammo in pairs(p.guns) do
            out[#out + 1] = { name = name, label = name, ammo = ammo }
        end
        return out
    end
    p.hasWeapon = function(name) return p.guns[name] ~= nil end
    p.addWeapon = function(name, ammo) p.guns[name] = ammo end
    p.removeWeapon = function(name) p.guns[name] = nil end
    p.flushInventory = function() p.flushed = true end
    return p
end

local function scripts(block)
    local list = {}
    for path in __read("raven_admin/fxmanifest.lua"):match(block .. "%s*(%b{})"):gmatch('"([^"]+)"') do
        if path ~= "@oxmysql/lib/MySQL.lua" and path ~= "@raven_core/console.lua" then
            list[#list + 1] = path:sub(1, 1) == "@" and path:sub(2) or "raven_admin/" .. path
        end
    end
    return list
end

local function answer(sql)
    for _, rule in ipairs(world.rows) do
        if sql:find(rule[1], 1, true) then
            return rule[2]
        end
    end
    return {}
end

local function flat(v)
    if type(v) ~= "table" then
        return tostring(v)
    end
    local keys, out = {}, {}
    for k in pairs(v) do
        keys[#keys + 1] = k
    end
    table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
    for i, k in ipairs(keys) do
        out[i] = tostring(k) .. "=" .. flat(v[k])
    end
    return "{" .. table.concat(out, ",") .. "}"
end

local function load()
    world = {
        time = 100000, handlers = {}, sent = {}, logs = {}, rows = {}, sql = {}, commands = {}, dropped = {}, bags = {},
        players = { [1] = xplayer(1), [2] = xplayer(2) }, started = {}, calls = {},
    }
    Config, Locale = nil, nil
    json = { encode = flat, decode = function(v) return world.saved and world.saved[v] or {} end }
    os.time = function() return 1700000000 end
    joaat = function(name) return type(name) == "string" and #name or 77 end
    vector3 = function(x, y, z) return { x = x, y = y, z = z } end
    vector4 = function(x, y, z, w) return { x = x, y = y, z = z, w = w } end
    GetGameTimer = function() return world.time end
    GetConvar = function(_, fallback) return fallback end
    GetResourceState = function(name) return world.started[name] and "started" or "missing" end
    GetCurrentResourceName = function() return "raven_admin" end
    GetInvokingResource = function() return "raven_core" end
    GetResourceKvpString = function() return nil end
    SetResourceKvp = function() end
    GlobalState = {}
    CreateThread = function() end
    SetTimeout = function() end
    Wait = function() end
    AddEventHandler = function(name, fn) world.handlers[name] = fn end
    RegisterNetEvent = AddEventHandler
    TriggerEvent = function() end
    TriggerClientEvent = function(...) world.sent[#world.sent + 1] = table.pack(...) end
    RegisterCommand = function(name, fn) world.commands[name] = fn end
    GetPlayers = function() return { "1", "2" } end
    GetPlayerName = function(id) return world.players[tonumber(id)] and "Player" .. tonumber(id) or nil end
    GetPlayerTimeOnline = function() return 10 end
    GetNumPlayerTokens = function() return 0 end
    GetPlayerIdentifiers = function(id) return { "license:" .. (tostring(id):rep(40)) } end
    GetPlayerIdentifierByType = function(id) return "license:" .. (tostring(id):rep(40)) end
    GetPlayerRoutingBucket = function() return 0 end
    IsPrincipalAceAllowed = function() return false end
    IsPlayerAceAllowed = function(id) return id == 1 end
    GetPlayerPed = function(id) return tonumber(id) end
    GetEntityCoords = function() return { x = 1.0, y = 2.0, z = 3.0 } end
    GetEntityHeading = function() return 90.0 end
    DropPlayer = function(id, why) world.dropped[#world.dropped + 1] = { id, why } end
    Player = function(id)
        world.bags[id] = world.bags[id] or {}
        local bag = world.bags[id]
        return { state = setmetatable({ set = function(_, k, v) bag[k] = v end }, { __index = bag }) }
    end
    local function call(sql, params)
        world.sql[#world.sql + 1] = { sql, params }
        return answer(sql)
    end
    MySQL = {
        query = { await = call },
        insert = { await = function(sql, params) call(sql, params) return 9 end },
        update = { await = function(sql, params) call(sql, params) return 1 end },
    }
    local ESX = {
        GetPlayerFromId = function(id) return world.players[id] end,
        GetPlayerFromIdentifier = function(identifier)
            for _, xPlayer in pairs(world.players) do
                if xPlayer.identifier == identifier then
                    return xPlayer
                end
            end
        end,
        GetExtendedPlayers = function(_, _, ids)
            return ids and { 1, 2 } or { world.players[1], world.players[2] }
        end,
        GetItems = function() return { bread = { label = "Bread" }, aed = { label = "AED" } } end,
        GetWeaponList = function() return { { name = "WEAPON_BAT", label = "Bat" }, { name = "WEAPON_PISTOL", label = "Pistol", ammo = {} } } end,
        GetWeaponLabel = function(name) return name end,
        GetConfig = function(key) return key == "Accounts" and { { name = "bank", label = "Bank" } } or 9999 end,
        GetJobs = function() return { police = { label = "Police", grades = { ["2"] = { label = "Officer" } } } } end,
        DoesJobExist = function(job) return job == "police" or job == "taxi" end,
        RegisterServerCallback = function(_, fn) world.call = fn end,
    }
    local function record(resource)
        return setmetatable({}, { __index = function(_, name)
            return function(_, ...)
                world.calls[#world.calls + 1] = { resource, name, ... }
                local reply = world.replies and world.replies[name]
                if type(reply) == "function" then
                    return reply(...)
                end
                return reply
            end
        end })
    end
    exports = setmetatable({
        raven_core = setmetatable({ getSharedObject = function() return ESX end }, getmetatable(record("raven_core"))),
        raven_logs = { log = function(_, entry) world.logs[#world.logs + 1] = entry end },
        raven_vault = record("raven_vault"),
        raven_garage = record("raven_garage"),
        raven_trunk = record("raven_trunk"),
    }, { __call = function() end })
    world.started.raven_logs = true
    world.started.raven_core = true
    for _, block in ipairs({ "shared_scripts", "server_scripts" }) do
        for _, path in ipairs(scripts(block)) do
            load_module(path)
        end
    end
    AdminStore.init()
    AdminPlayers.boot()
    load_module("raven_admin/client/view.lua")
    world.sent, world.sql, world.logs, world.calls = {}, {}, {}, {}
end

local function ask(name, payload, src)
    world.time = world.time + 60000
    local out
    world.call(src or 1, function(res) out = res end, name, payload)
    return out
end

local function license(id)
    return "license:" .. (tostring(id):rep(40))
end

local function said(...)
    local text, kind, key = RavenNotice.new(Locale).read(...)
    return { key, kind, text }
end

test("the_panel_opens_from_the_role_and_what_the_client_already_knows", function()
    load()
    local res = ask("open", { version = 0 })
    eq({ res.ok, res.role, res.reasons, res.limits, res.roles }, { true, "owner", nil, nil, nil })
    eq(#res.items, 2)
    local view = AdminView.open(res, 1)
    eq({ view.me.id, view.me.label, view.me.rank, view.me.all, view.me.license }, { 1, "Owner", 100, true, license(1) })
    eq({ view.maxDays, view.limits.items, view.limits.sweep, #view.roles, view.items[1].label }, { 30, 1000, 300, 5, "AED" })
    local again = ask("open", { version = AdminView.version() })
    eq({ again.items, again.weapons, again.jobs }, {})
    eq(AdminView.open(again, 1).items[2].label, "Bread", "the kept lists are used")
end)

test("someone_without_a_role_gets_nothing_and_the_hooks_never_see_them", function()
    load()
    local seen = 0
    Config.Hooks.WillAction = function() seen = seen + 1 return true end
    eq(ask("open", {}, 2), { ok = false, error = "denied" })
    eq(seen, 0)
end)

test("a_hook_can_stop_an_action_and_say_why", function()
    load()
    local after = {}
    Config.Hooks.WillAction = function(_, action)
        if action == "heal" then
            return false, "slow"
        end
        return true
    end
    Config.Hooks.OnAction = function(id, action) after[#after + 1] = { id, action } end
    eq(ask("heal", { license = license(2) }), { ok = false, error = "slow" })
    eq(world.sent, {})
    eq(ask("freeze", { license = license(2), on = true }).ok, true)
    eq(after, { { 1, "freeze" } })
end)

test("a_role_lost_while_the_hook_waited_stops_the_action", function()
    load()
    Config.Hooks.WillAction = function()
        IsPlayerAceAllowed = function() return false end
        return true
    end
    eq(ask("kill", { license = license(2) }).error, "denied")
    eq(world.sent, {})
end)

test("a_gift_reaches_the_player_and_the_notice_is_a_number", function()
    load()
    local res = ask("grant", { target = "one", license = license(2), reason = "event", lines = {
        { kind = "item", name = "aed", count = 60 },
        { kind = "weapon", name = "WEAPON_PISTOL", ammo = 30 },
        { kind = "money", name = "bank", amount = 500 },
    } })
    eq({ res.ok, res.given, res.failed }, { true, 1, 0 })
    local p = world.players[2]
    eq(p.calls, { { "aed", 60, "admin: event", true } }, "staff go past the item limit")
    eq({ p.bank, p.guns.WEAPON_PISTOL ~= nil, p.flushed }, { 600, true, true })
    eq({ world.sent[1][1], world.sent[1][2], type(world.sent[1][3]) }, { "raven_admin:notify", 2, "number" })
    eq(said(world.sent[1][3]), { "Received", "success", Locale.Received })
    eq({ world.logs[1].title, world.logs[1].category, world.logs[1].actor }, { "Give", "admin", 1 })
end)

test("vehicles_and_vaults_go_through_the_resource_file", function()
    load()
    world.started.raven_garage, world.started.raven_vault = true, true
    world.replies = { newPlate = "ABC 123", addVehicle = true, personalId = "personal:char:2", fits = true, addItem = true }
    local res = ask("grant", { target = "one", license = license(2), reason = "event", dest = "vault", lines = {
        { kind = "vehicle", name = "sultan", count = 1, days = 2, vtype = "car" },
        { kind = "item", name = "bread", count = 3 },
    } })
    eq({ res.ok, res.given, res.failed }, { true, 1, 0 })
    eq(world.calls[2], { "raven_garage", "addVehicle", "char:2", "ABC 123", { model = "sultan" }, "car", "main", { expires = 1700000000 + 172800, reason = "admin: event" } })
    eq(world.calls[5], { "raven_vault", "addItem", "personal:char:2", "items", "bread", 3 })
    world.replies.newPlate = function() error("garage broke") end
    res = ask("grant", { target = "one", license = license(2), reason = "event", lines = { { kind = "vehicle", name = "sultan", count = 1, days = 0, vtype = "car" } } })
    eq({ res.ok, res.given, res.failed }, { true, 0, 1 })
end)

test("job_and_money_of_a_player_in_game", function()
    load()
    eq(ask("setJob", { license = license(2), job = "taxi", grade = 1 }).ok, true)
    eq(world.players[2].job, { name = "taxi", grade = 1 })
    eq(ask("money", { license = license(2), account = "bank", mode = "set", amount = 40, reason = "refund" }).money, 40)
    eq(world.players[2].bank, 40)
end)

test("a_ban_runs_its_hooks_and_a_refusal_writes_nothing", function()
    load()
    world.rows = { { "FROM `raven_admin_bans` WHERE `id`", { { id = 9, license = license(2), reason = "cheating" } } } }
    local banned, gone
    Config.Hooks.OnBan = function(ban) banned, gone = ban.id, #world.dropped end
    Config.Hooks.WillBan = function(_, _, _, seconds) return seconds ~= nil end
    eq(ask("ban", { license = license(2), reason = "cheating" }).ok, false)
    eq({ banned, #world.dropped }, { nil, 0 })
    eq(ask("ban", { license = license(2), reason = "cheating", hours = 2 }).ok, true)
    eq({ banned, gone, #world.dropped }, { 9, 1, 1 }, "the player is out before the hook runs")
end)

test("a_ban_needs_the_role_again_after_the_hook", function()
    load()
    world.rows = { { "FROM `raven_admin_bans` WHERE `id`", { { id = 9, license = license(2), reason = "cheating" } } } }
    Config.Hooks.WillBan = function()
        IsPlayerAceAllowed = function() return false end
        return true
    end
    eq(ask("ban", { license = license(2), reason = "cheating", hours = 2 }), { ok = false, error = "denied" })
    eq(#world.dropped, 0)
end)

test("a_second_report_while_the_hook_waits_is_refused", function()
    load()
    world.rows = { { "COUNT(*) AS `n`", { { n = 0 } } } }
    local asked = 0
    Config.Hooks.WillReport = function()
        asked = asked + 1
        if asked == 1 then
            world.commands.report(2, {}, "report the second one")
        end
        return true
    end
    world.commands.report(2, {}, "report someone is stuck here")
    eq(asked, 1)
    eq(said(table.unpack(world.sent[1], 3))[1], "ReportCooldown")
    eq(said(table.unpack(world.sent[2], 3))[1], "ReportSent")
end)

test("a_report_the_hook_refused_does_not_start_the_wait", function()
    load()
    world.rows = { { "COUNT(*) AS `n`", { { n = 0 } } } }
    Config.Hooks.WillReport = function() return false, "ReportShort" end
    world.commands.report(2, {}, "report someone is stuck here")
    Config.Hooks.WillReport = nil
    world.commands.report(2, {}, "report someone is stuck here")
    eq(said(table.unpack(world.sent[1], 3))[1], "ReportShort")
    eq(said(table.unpack(world.sent[2], 3))[1], "ReportSent")
end)

test("the_end_of_a_shift_is_saved_before_the_hook", function()
    load()
    AdminDuty.start(license(1), "Player1", 1)
    local saved
    Config.Hooks.OnDuty = function()
        saved = world.sql[#world.sql][1]:find("SET `ended_at`", 1, true) ~= nil
    end
    eq(AdminDuty.stop(license(1), 1), true)
    eq(saved, true)
end)

test("a_warning_carries_the_words_of_the_staff_member", function()
    load()
    eq(ask("warn", { license = license(2), text = "stop that 100%" }).ok, true)
    eq(said(table.unpack(world.sent[1], 3)), { "Warned", "error", "Staff warning: stop that 100%" })
end)

test("a_warning_text_of_an_older_locale_keeps_the_words", function()
    load()
    Locale.Warned = "100% serious: "
    load_module("raven_admin/shared/wire.lua")
    eq(Locale.Warned:format("stop"), "100% serious: stop")
end)

test("a_report_is_a_number_for_the_player_and_a_short_message_for_staff", function()
    load()
    world.rows = { { "COUNT(*) AS `n`", { { n = 0 } } } }
    local got
    Config.Hooks.OnReport = function(id, src, text) got = { id, src, text } end
    world.commands.report(2, {}, "report someone is stuck here")
    eq(said(table.unpack(world.sent[1], 3)), { "ReportSent", "success", Locale.ReportSent:format(9) })
    eq({ table.unpack(world.sent[2], 1, world.sent[2].n) }, { "raven_admin:report", 1, AdminWire.REPORT.new, 9, "Player2", 2 })
    eq(got, { 9, 2, "someone is stuck here" })
end)

test("flags_travel_as_a_row_and_the_notice_can_be_off", function()
    load()
    source = ""
    world.handlers[Config.EventRoute.playerFlagged](2, "speed", "300 km/h")
    local row = AdminWire.flag.unpack(world.sent[1][3])
    eq({ row.id, row.src, row.name, row.reason, row.detail, row.count, row.online }, { 1, 2, "Player2", "speed", "300 km/h", 1, 2 })
    eq(#world.sent, 1, "nobody is on duty")
end)

test("announcements_carry_the_text_only", function()
    load()
    eq(ask("announce", { text = "Event at the pier" }).ok, true)
    eq({ table.unpack(world.sent[1], 1, world.sent[1].n) }, { "raven_admin:announce", -1, "Player1", "Event at the pier" })
end)

test("a_log_title_can_be_turned_off_and_a_revive_can_be_handled_elsewhere", function()
    load()
    Config.Logs = { Revive = false }
    Config.Hooks.Revive = function() return true end
    eq(ask("revive", { license = license(2) }).ok, true)
    eq({ #world.sent, #world.logs }, { 0, 0 })
    Config.Hooks.Revive = function() error("broken") end
    ask("revive", { license = license(2) })
    eq(world.sent[1], { "raven_admin:revive", 2, n = 2 }, "a broken hook falls back to the game's own revive")
end)

test("purge_counts_players_in_game_and_the_saved_ones_by_page", function()
    load()
    world.rows = { { "FROM `users` WHERE `identifier` > ?", { { identifier = "char:1", data = "one" }, { identifier = "char:7", data = "seven" } } } }
    world.saved = { one = { bread = 2 }, seven = { bread = 5 } }
    local res = ask("purge", { kind = "item", name = "bread", dry = true, places = { players = true, vaults = true } })
    eq(res.result.players, { online = 2, offline = 1, total = 9, skipped = 0 })
    eq(res.result.vaults, nil)
    eq(world.sql[1][2], { "", '%"bread"%' })
end)

test("vehicles_are_returned_to_their_own_garage", function()
    load()
    world.started.raven_garage = true
    world.replies = { setGarage = true }
    GetAllVehicles = function() return {} end
    world.rows = {
        { "SELECT 1 AS `ok`", { { ok = 1 } } },
        { "`stored` = 0", { { plate = "AAA 111", type = "car", parking = "pier" }, { plate = "BBB 222", type = "boat" } } },
    }
    local res = ask("vehicles", { op = "store", all = true, license = license(2), identifier = "char:2" })
    eq({ res.ok, res.done, res.failed }, { true, 2, 0 })
    eq({ world.calls[1][4], world.calls[2][4] }, { "pier", "main" })
end)

test("the_group_of_every_character_goes_and_a_plate_finds_its_owner_without_joining_tables", function()
    load()
    world.rows = {
        { "FROM `raven_admin_chars` WHERE `license`", { { identifier = "char:1" }, { identifier = "char:7" } } },
        { "SELECT `owner`", { { owner = "char:7" } } },
        { "SELECT `license` FROM `raven_admin_chars`", { { license = "license:7" } } },
    }
    Config.DatabaseClearGroup("license:7", "admin")
    eq(world.sql[2], { "UPDATE `users` SET `group` = 'user' WHERE `group` = ? AND `identifier` IN (?, ?)", { "admin", "char:1", "char:7" } })
    eq(Config.DatabasePlateOwners("ABC 123"), { { license = "license:7" } })
    eq(world.sql[4][2], { "char:7" })
    world.rows, world.sql = {}, {}
    eq({ Config.DatabaseClearGroup("license:7", "admin"), #Config.DatabasePlateOwners("ABC 123"), #world.sql }, { 0, 0, 2 })
end)
