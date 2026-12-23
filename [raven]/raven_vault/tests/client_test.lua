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
function GetCurrentResourceName() return "raven_vault" end
function AddEventHandler(name, fn) world.handlers[name] = fn end
function RegisterNetEvent(name, fn) world.handlers[name] = fn or world.handlers[name] end
function TriggerServerEvent(name, ...) world.sent[#world.sent + 1] = { name, ... } end
function RegisterCommand(command, onPress)
    world.input = { command, nil, onPress }
    world.commands = world.commands or {}
    world.commands[command] = onPress
end
function RegisterKeyMapping(_, _, _, key) world.input[2] = key end
function TriggerEvent(name, text, kind)
    if name == "esx:showNotification" then world.notes[#world.notes + 1] = { text, kind } end
end
function GetResourceState(name) return name == "raven_notify" and world.without and "missing" or "started" end
function CreateThread(fn) world.threads[#world.threads + 1] = coroutine.create(fn) end
function Wait() coroutine.yield() end
function PlayerPedId() return 1 end
function GetEntityCoords() return world.pos end
function IsEntityDead() return false end
function IsPedInAnyVehicle() return false end
function IsPauseMenuActive() return false end
function AddBlipForCoord() world.blips = world.blips + 1 return world.blips end
function RemoveBlip() world.blips = world.blips - 1 end
function SetBlipSprite() end
function SetBlipColour() end
function SetBlipScale() end
function SetBlipDisplay() end
function SetBlipAsShortRange() end
function BeginTextCommandSetBlipName() end
function AddTextComponentSubstringPlayerName() end
function EndTextCommandSetBlipName() end

local ESX = {
    GetPlayerData = function() return { job = world.job } end,
    IsPlayerLoaded = function() return true end,
}

exports = {
    esx_textui = {
        TextUI = function(_, text) world.text = "old " .. text end,
        HideUI = function() world.text = nil end,
    },
    raven_notify = {
        prompt = function(_, note) world.text = note.text end,
        hidePrompt = function() world.text = nil end,
        progress = function(_, options) world.bar = options return world.result end,
    },
    raven_core = { getSharedObject = function() return ESX end },
    raven_inventory = {
        isOpen = function() return world.busy end,
        openContainer = function(_, data) world.container = data return not world.refuse end,
        patchContainer = function(_, id, snapshot, title) world.patched = { id, snapshot, title } end,
        close = function() world.closed = true end,
        openPicker = function(_, data) world.picker = data return not world.refuse end,
        dropContainer = function(_, id) world.dropped = id end,
        setContainerInfo = function(_, id, data) world.info = { id, data } end,
        setContainerPage = function(_, id, page, data) world.page = { id, page, data } end,
    },
}

local function scripts(manifest, block)
    local list = {}
    for path in manifest:match(block .. "%s*(%b{})"):gmatch('"([^"]+)"') do
        list[#list + 1] = path
    end
    return list
end

local HOME = vector3(-1082.07, -247.79, 37.76)
local ARMORY = vector3(451.83, -973.23, 30.69)

local function load(tweak)
    world = { time = 100000, handlers = {}, sent = {}, notes = {}, threads = {}, blips = 0, pos = vector3(0.0, 0.0, 0.0), job = { name = "unemployed", grade = 0 } }
    Config, RavenPoints, RavenPointsRules, RavenPointsAdapter = nil, nil, nil, nil
    local manifest = __read("raven_vault/fxmanifest.lua")
    for _, block in ipairs({ "shared_scripts", "client_scripts" }) do
        for _, path in ipairs(scripts(manifest, block)) do
            load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_vault/" .. path)
            if tweak then
                tweak(path)
            end
        end
    end
    world.handlers.onClientResourceStart("raven_vault")
    world.scan = world.threads[1]
end

local function stand(pos)
    world.pos = pos
    local before = #world.threads
    assert(coroutine.resume(world.scan))
    for i = before + 1, #world.threads do
        assert(coroutine.resume(world.threads[i]))
    end
end

local function press()
    world.input[3]()
end

test("standing_at_a_vault_shows_the_prompt_and_the_key_opens_it", function()
    load()
    eq({ world.input[1], world.input[2] }, { "raven_vault", "E" })
    eq(world.blips, 1)
    stand(HOME)
    eq(world.text, "[E] Personal vault")
    press()
    eq(world.sent, { { "raven_vault:visit", "personal", 1 } })
end)

test("the_text_ui_shows_the_prompt_without_raven_notify", function()
    load()
    world.without = true
    stand(HOME)
    eq(world.text, "old [E] Personal vault")
    stand(vector3(0.0, 0.0, 0.0))
    eq(world.text, nil)
end)

test("the_bar_of_a_vault_says_whether_it_ran_to_the_end", function()
    load()
    world.result = true
    eq(Config.Hooks.Progress("Opening", 3000), true)
    eq(world.bar, { label = "Opening", duration = 3000, freeze = true })
    world.result = false
    eq(Config.Hooks.Progress("Opening", 3000), false)
    world.result = nil
    eq(Config.Hooks.Progress("Opening", 3000), false, "another bar is running")
end)

test("the_hooks_can_swap_the_text_and_show_another_one_on_the_way_out", function()
    load()
    local seen = {}
    RavenPoints.showText = function(text, point) seen[#seen + 1] = "show " .. text .. " " .. point.key end
    RavenPoints.hideText = function(point) seen[#seen + 1] = "hide " .. point.key end
    RavenPoints.entered = function(point) seen[#seen + 1] = "entered " .. point.key end
    RavenPoints.exited = function(point) seen[#seen + 1] = "exited " .. point.key end
    stand(HOME)
    stand(vector3(0.0, 0.0, 0.0))
    stand(vector3(0.0, 0.0, 0.0))
    eq(seen, { "show [E] Personal vault personal", "entered personal", "hide personal", "exited personal" })
end)

test("a_broken_text_hook_does_not_stop_the_points", function()
    load()
    local printed = 0
    local real = print
    print = function() printed = printed + 1 end
    RavenPoints.showText = function() error("no such resource") end
    stand(HOME)
    print = real
    eq(printed, 1)
    press()
    eq(world.sent, { { "raven_vault:visit", "personal", 1 } })
end)

test("a_job_vault_shows_only_to_its_job", function()
    load()
    stand(ARMORY)
    press()
    eq(world.sent, {})
    world.handlers["esx:setJob"]({ name = "police", grade = 0 })
    stand(ARMORY)
    press()
    eq(world.sent, { { "raven_vault:open", "police", 1 } })
end)

test("loading_a_character_takes_its_job", function()
    load()
    world.handlers["esx:playerLoaded"]({ job = { name = "ambulance", grade = 0 } })
    stand(vector3(306.45, -601.41, 43.28))
    press()
    eq(world.sent, { { "raven_vault:open", "ambulance", 1 } })
end)

test("the_hook_and_an_open_inventory_stop_the_key", function()
    load()
    stand(HOME)
    world.busy = true
    press()
    world.busy = false
    Config.Hooks.CanOpen = function() return false end
    press()
    eq(world.sent, {})
end)

test("an_opened_vault_shows_in_the_inventory_and_passes_moves_back", function()
    load()
    world.handlers["raven_vault:opened"]("player:x", "police", { i = {} }, "0 / 500")
    eq({ world.container.id, world.container.icon, world.container.title }, { "vault:player:x", Config.Vaults.police.icon or "lucide:vault", Config.Vaults.police.label .. "  0 / 500" })
    eq(world.container.block.items, { type = Config.Vaults.police.rules.items.type, list = Config.Vaults.police.rules.items.list })
    world.handlers["raven_vault:update"]("player:x", {}, "1 / 500")
    eq({ world.patched[1], world.patched[3] }, { "vault:player:x", Config.Vaults.police.label .. "  1 / 500" })
    world.handlers["raven_vault:update"]("player:x", {})
    eq(world.patched[3], nil)
    world.handlers["raven_inventory:containerAction"]("vault:player:x", "put", "items", "bread", 1)
    eq(world.sent[#world.sent], { "raven_vault:action", "put", "items", "bread", 1 })
    world.handlers["raven_inventory:containerClosed"]("vault:player:x")
    eq(world.sent[#world.sent], { "raven_vault:close" })
end)

test("the_server_closing_it_says_why", function()
    load()
    world.handlers["raven_vault:opened"]("player:x", "police", {})
    world.handlers["raven_vault:closed"](RavenNotice.new(Config.Locale).pack("too_far", "error"))
    eq(world.closed, true)
    eq(world.notes, { { Config.Locale.too_far, "error" } })
end)

test("a_refused_container_tells_the_server", function()
    load()
    world.refuse = true
    world.handlers["raven_vault:opened"]("player:x", "police", {})
    eq(world.sent, { { "raven_vault:close" } })
end)

local function last()
    return world.sent[#world.sent]
end

local function opened(id, key, info)
    world.handlers["raven_vault:opened"](id, key, { i = {} }, "0 / 500", nil, nil, info)
end

local function panel(cid, act, data)
    world.handlers["raven_inventory:containerPanel"](cid, act, data or {})
end

local function two()
    load()
    opened("player:me", "personal", { s = 1, n = 11, r = 15, l = 0, q = true, c = true, t = true })
    opened("family:1", "family", { s = 2, n = 12, r = 7, l = 1, o = "Malee", d = true, c = true, t = true, m = "Garage crew" })
end

test("an_older_inventory_config_opens_the_one_vault_of_a_place_as_before", function()
    load(function(path)
        if path == "config/functions/config.inventory.client.lua" then
            local old = Config.Inventory
            Config.Inventory = { events = { action = old.events.action, closed = old.events.closed }, isOpen = old.isOpen, open = old.open, update = old.update, close = old.close }
        end
    end)
    stand(HOME)
    press()
    eq(last(), { "raven_vault:open", "personal", 1 })
    opened("player:me", "personal", { s = 1, n = 3, r = 15 })
    eq({ world.container.all, world.container.part }, { false, false })
end)

test("a_place_of_its_own_shows_to_whom_it_has_something_for", function()
    local spot = vector3(5.0, 5.0, 5.0)
    load(function(path)
        if path == "config/config.vaults.lua" then
            Config.Points = { { label = "Depot", vaults = { "police", "nothing" }, coords = spot, radius = 2.0 } }
        end
    end)
    stand(spot)
    eq(world.text, nil)
    world.handlers["esx:setJob"]({ name = "police", grade = 0 })
    stand(spot)
    eq(world.text, "[E] Depot")
    press()
    eq(last(), { "raven_vault:visit", false, 1 })
end)

test("two_vaults_stand_next_to_each_other_and_moves_name_theirs", function()
    two()
    eq({ world.container.id, world.container.slot, world.container.slots }, { "vault:family:1", 2, 60 })
    local info = world.container.info
    eq({ info.name, info.owner, info.mine, info.leave, info.delete, info.rename, info.level }, { "Garage crew", "Malee", false, true, false, false, 1 })
    eq(info.rights, { put = true, take = true, history = true, manage = false, craft = false })
    eq(info.levels[2], { capacity = 4000, slots = 100, price = { { kind = "accounts", name = "money", count = 500000 } } })

    local act = world.handlers["raven_inventory:containerAction"]
    act("vault:family:1", "take", "items", "bread", 5, { part = true })
    eq(last(), { "raven_vault:action", "take", "items", "bread", 5, 12, true })
    act("vault:player:me", "pass", "items", "bread", 5, { part = true, to = "vault:family:1" })
    eq(last(), { "raven_vault:action", "pass", "items", "bread", 5, 11, true, 12 })
    act("vault:player:me", "pass", "items", "bread", 5, { to = "vault:other" })
    eq(#world.sent, 2, "a target that is not open")

    world.handlers["raven_inventory:containerAll"]("vault:player:me", "put", { { kind = "items", name = "bread", count = 5 }, { kind = "weapon", name = "WEAPON_BAT", count = 0 } })
    eq(last(), { "raven_vault:all", "put", { { 1, "bread" }, { 3, "WEAPON_BAT" } }, 11 })

    world.handlers["raven_vault:update"]("player:me", { d = 1 }, "3 / 500")
    eq(world.patched, { "vault:player:me", { d = 1 }, "Personal vault  3 / 500" })
end)

test("without_levels_the_screen_gets_no_upgrades", function()
    load(function(path)
        if path == "config/config.general.lua" then
            Config.Features = { levels = false }
        end
    end)
    opened("family:1", "family", { s = 1, n = 12, r = 31, l = 0, q = true, d = true })
    eq({ world.container.info.levels, world.container.info.start.capacity, world.container.slots }, { nil, 1000, 40 })
end)

test("what_is_turned_off_is_not_on_the_screen", function()
    load(function(path)
        if path == "config/config.general.lua" then
            Config.Features = { share = false, names = false, delete = false, levels = false, craft = false }
            Config.History.enabled = false
        end
    end)
    opened("family:1", "family", { s = 1, n = 12, r = 31, l = 0, q = true, d = true })
    local info = world.container.info
    eq({ info.share, info.rename, info.leave, info.delete, info.levels, info.rights.history, info.crafting }, { nil, false, false, false, nil, false, false })
end)

test("the_list_says_which_limit_counts_and_what_is_in_use", function()
    load()
    world.handlers["raven_vault:list"]({ { k = "family", m = "Home", b = true } }, { { k = "personal", c = 1 }, { k = "family", c = 0, j = 1 } })
    local new = world.picker.new
    eq({ world.picker.rows[1].full, new[1].count, new[1].most, new[2].count, new[2].most }, { true, 1, 2, 1, 1 })
end)

test("an_invitation_is_accepted_once_and_only_in_time", function()
    load()
    local accept = world.commands.vaultaccept
    accept()
    eq(#world.sent, 0)
    world.handlers["raven_vault:invited"]("family", "Malee", "Home")
    eq(world.notes[1], { "Malee wants to share Home with you. Accept with [Y]", "info" })
    accept()
    accept()
    eq(world.sent, { { "raven_vault:accept" } })
    world.handlers["raven_vault:invited"]("family", "Malee")
    world.time = world.time + 20000
    accept()
    eq(#world.sent, 1)
end)

test("the_move_hook_hears_both_sides_of_a_move_between_vaults", function()
    two()
    local seen = {}
    Config.Hooks.WillMove = function(act, _, name, _, key)
        seen[#seen + 1] = act .. " " .. name .. " " .. key
        return name ~= "gold", "not_allowed"
    end
    world.handlers["raven_inventory:containerAction"]("vault:player:me", "pass", "items", "bread", 1, { to = "vault:family:1" })
    eq(seen, { "take bread personal", "put bread family" })
    local before = #world.sent
    world.handlers["raven_inventory:containerAll"]("vault:player:me", "take", { { kind = "items", name = "gold", count = 1 } })
    eq(#world.sent, before)
    eq(world.notes, { { Config.Locale.not_allowed, "error" } })
    world.handlers["raven_inventory:containerAll"]("vault:player:me", "take", { { kind = "items", name = "gold", count = 1 }, { kind = "items", name = "bread", count = 1 } })
    eq(last(), { "raven_vault:all", "take", { { 1, "bread" } }, 11 })
end)

test("closing_one_of_two_keeps_the_other_and_closing_the_window_lets_go_of_both", function()
    two()
    local closed = {}
    Config.Hooks.Closed = function(id) closed[#closed + 1] = id end
    panel("vault:player:me", "close")
    eq(last(), { "raven_vault:close", 11 })
    world.handlers["raven_vault:gone"](11)
    eq({ world.dropped, closed }, { "vault:player:me", { "player:me" } })
    world.handlers["raven_inventory:containerAction"]("vault:family:1", "take", "items", "bread", 1)
    eq(last(), { "raven_vault:action", "take", "items", "bread", 1, 12 })

    two()
    Config.Hooks.Closed = function() end
    world.handlers["raven_inventory:containerClosed"]("vault:player:me")
    world.handlers["raven_inventory:containerClosed"]("vault:family:1")
    eq(world.sent, { { "raven_vault:close" } })
end)

test("the_list_shows_what_the_config_knows_and_picks_by_number", function()
    load()
    world.handlers["raven_vault:list"]({ { k = "personal", u = 12, z = 2, l = 0 }, { k = "family", m = "Home", l = 1, o = "Malee" } }, { { k = "personal", c = 1 }, { k = "family", c = 1, f = true } })
    local rows, new = world.picker.rows, world.picker.new
    eq({ rows[1].label, rows[1].capacity, rows[1].slots, rows[1].used, rows[1].slotsUsed }, { "Personal vault", 500, nil, 12, 2 })
    eq({ rows[2].name, rows[2].owner, rows[2].capacity, rows[2].slots, rows[2].level }, { "Home", "Malee", 2000, 60, 1 })
    eq({ new[1].key, new[1].count, new[1].most, new[1].locked, new[1].price }, { "personal", 1, 2, false, { { kind = "accounts", name = "money", count = 50000 } } })
    eq(new[2].locked, true)

    panel("raven_vault:list", "pick", { index = 2, slot = 1 })
    eq(last(), { "raven_vault:pick", 2, 1 })
    panel("raven_vault:list", "pick", { index = 9, slot = 1 })
    panel("raven_vault:list", "create", { key = "police", slot = 1 })
    eq(#world.sent, 1)
    panel("raven_vault:list", "create", { key = "personal", name = "Loot", slot = 1 })
    eq(last(), { "raven_vault:create", "personal", "Loot", 1 })
    Config.Hooks.CanOpen = function() return false, "no_access" end
    panel("raven_vault:list", "pick", { index = 1, slot = 1 })
    eq({ #world.sent, world.notes }, { 2, { { Config.Locale.no_access, "error" } } })
end)

test("the_list_knows_which_vault_is_open", function()
    two()
    panel("vault:player:me", "list")
    eq(last(), { "raven_vault:look" })
    world.handlers["raven_vault:list"]({ { k = "personal", n = 11 }, { k = "family" } }, {})
    eq({ world.picker.rows[1].id, world.picker.rows[2].id }, { "vault:player:me", "row:2" })
end)

test("a_vault_that_comes_after_the_window_was_closed_is_sent_back", function()
    load()
    world.handlers["raven_vault:list"]({ { k = "personal" } }, {})
    panel("raven_vault:list", "pick", { index = 1, slot = 1 })
    world.handlers["raven_inventory:containerClosed"]("raven_vault:list")
    eq(#world.sent, 1, "nothing was open on the server")
    opened("player:me", "personal", { s = 1, n = 21, r = 15 })
    eq({ world.container, last() }, { nil, { "raven_vault:close", 21 } })
    opened("player:me", "personal", { s = 1, n = 22, r = 15 })
    eq(world.container.id, "vault:player:me", "only the late one")

    load()
    world.handlers["raven_vault:list"]({ { k = "personal" } }, {})
    panel("raven_vault:list", "pick", { index = 1, slot = 1 })
    world.handlers["raven_inventory:containerClosed"]("raven_vault:list")
    stand(HOME)
    press()
    opened("player:me", "personal", { s = 1, n = 23, r = 15 })
    eq(world.container.id, "vault:player:me", "asked for again")
end)

test("the_pages_ask_the_server_and_get_names_and_kinds", function()
    two()
    panel("vault:family:1", "history", { before = 0 })
    eq(last(), { "raven_vault:manage", 12, "history", 0 })
    panel("vault:family:1", "history", { before = 40, person = 2, act = 1 })
    eq(last(), { "raven_vault:manage", 12, "history", 40, 2, 1 })
    world.handlers["raven_vault:history"](12, { { 9, 1700, 1, 2, 3, "WEAPON_BAT", 1 } }, { { 1, "Malee" } }, nil, true)
    eq(world.page, { "vault:family:1", "history", { rows = { { n = 9, at = 1700, who = 1, act = 2, kind = "weapon", name = "WEAPON_BAT", amount = 1 } }, names = { { 1, "Malee" } }, more = false, first = true } })

    panel("vault:family:1", "share", { target = 7 })
    eq(last(), { "raven_vault:manage", 12, "share", 7 })
    panel("vault:family:1", "rights", { member = 3, right = 16, on = true })
    eq(last(), { "raven_vault:manage", 12, "rights", 3, 16, true })
    panel("vault:player:me", "rename", {})
    eq(last(), { "raven_vault:manage", 11, "rename", "" })
    panel("vault:player:me", "upgrade", { level = 0 })
    eq(last(), { "raven_vault:manage", 11, "upgrade", 0 })
    local before = #world.sent
    panel("vault:player:me", "wipe", {})
    eq(#world.sent, before)
    world.handlers["raven_vault:people"](12, { { 3, "Anan", 7, true } }, "Malee")
    eq(world.page, { "vault:family:1", "people", { owner = "Malee", rows = { { n = 3, name = "Anan", rights = 7, me = true } } } })
end)

test("a_new_level_or_name_reaches_the_open_vault", function()
    two()
    world.handlers["raven_vault:info"](11, { r = 15, l = 2, m = "Loot", q = true })
    eq({ world.info[1], world.info[2].info.name, world.info[2].info.level }, { "vault:player:me", "Loot", 2 })
    world.info = nil
    world.handlers["raven_vault:info"](99, { r = 15, l = 2 })
    eq(world.info, nil)
end)

test("what_stayed_is_told_with_its_names", function()
    two()
    world.handlers["raven_vault:stayed"](nil, { { "items", "bread" }, { "items", "water" } }, 5)
    eq(world.notes[1][1], Config.Locale.some_stayed:format(5) .. ": bread, water, ...")
    world.handlers["raven_vault:stayed"](RavenNotice.new(Config.Locale).pack("storage_full", "error"), {}, 1)
    eq(world.notes[2][1], Config.Locale.storage_full)
end)
