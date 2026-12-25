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
function GetInvokingResource() return "raven_admin" end
function GetResourceState(name)
    if name == "raven_billing" then
        return world.billing and "started" or "missing"
    end
    return world.gone and "stopped" or "started"
end
function CreateThread() end
function Wait() end
function AddEventHandler(name, fn) world.handlers[name] = fn end
function RegisterNetEvent(name, fn) world.handlers[name] = fn or world.handlers[name] end
function TriggerEvent() end
function TriggerClientEvent(name, target, ...) world.sent[#world.sent + 1] = { name, target, ... } end
function GetPlayerName(id) return world.players[id] and "Player" .. id end
function GetPlayerPed(id) return world.players[id] and id + 100 or 0 end
function GetEntityCoords(ped) return world.coords[ped - 100] end
function DoesEntityExist(ped) return ped ~= 0 end
function GetEntityHealth(ped) return world.dead == ped - 100 and 0 or 200 end
function GetPlayerRoutingBucket(id) return world.bucket[id] or 0 end

promise = { new = function() local p = {} function p:resolve(v) self.value = v end return p end }
Citizen = { Await = function(p) return p.value end }
local function copy(value)
    if type(value) ~= "table" then
        return value
    end
    local out = {}
    for key, entry in pairs(value) do
        out[key] = copy(entry)
    end
    return out
end

json = {
    encode = function(value) return copy(value) end,
    decode = function(value) return type(value) == "table" and copy(value) or {} end,
}

MySQL = {
    ready = function(cb) cb() end,
    query = { await = function() return {} end },
    single = { await = function() return nil end },
    update = { await = function() return 1 end },
}

local ARMORY = { 451.83, -973.23, 30.69 }
local HOME = { -1082.07, -247.79, 37.76 }

local function player(id, identifier)
    local p = { source = id, identifier = identifier, job = { name = "unemployed", grade = 0 }, items = { bread = 5 }, admin = false }
    p.isAdmin = function() return p.admin end
    p.getName = function() return "Player" .. id end
    p.getInventoryItem = function(name) return { name = name, count = p.items[name] or 0 } end
    p.canCarryItem = function() return true end
    p.addInventoryItem = function(name, n) p.items[name] = (p.items[name] or 0) + n return true end
    p.removeInventoryItem = function(name, n) p.items[name] = (p.items[name] or 0) - n return true end
    p.money = {}
    p.getAccount = function(name) return { money = p.money[name] or 0 } end
    p.addAccountMoney = function(name, n) p.money[name] = (p.money[name] or 0) + n return true end
    p.removeAccountMoney = function(name, n) p.money[name] = (p.money[name] or 0) - n return true end
    p.flushInventory = function() end
    return p
end

local ESX = {
    Items = { bread = { name = "bread", label = "Bread", weight = 1 }, key = { name = "key", label = "Vault key", weight = 0 } },
    GetConfig = function() return {} end,
    GetItems = function() return {} end,
    GetWeaponLabel = function(name) return name end,
    DiscordLog = function(_, title, _, message, actor, extra)
        world.logs[#world.logs + 1] = { title, message }
        world.about = { actor, extra and extra.refs, extra and extra.target }
    end,
    GetPlayerFromId = function(id) return world.players[id] end,
    RegisterCommand = function(name, group, fn) world.command = { name, group, fn } end,
}

exports = setmetatable({
    raven_core = {
        getSharedObject = function() return ESX end,
        ledgerHolder = function() end,
        ledgerContext = function() end,
        itemAllowed = function() return true end,
    },
    raven_inventory = { isLocked = function() return false end },
}, { __call = function(_, name, fn) world.api[name] = fn end })

local function scripts(manifest, block)
    local list = {}
    for path in manifest:match(block .. "%s*(%b{})"):gmatch('"([^"]+)"') do
        list[#list + 1] = path
    end
    return list
end

local function run(manifest, block)
    for _, path in ipairs(scripts(manifest, block)) do
        if path ~= "@oxmysql/lib/MySQL.lua" and path ~= "@raven_core/console.lua" then
            load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_vault/" .. path)
        end
    end
end

local function load(tweak)
    world = {
        time = 100000, handlers = {}, sent = {}, logs = {}, api = {}, bucket = {},
        players = { [1] = player(1, "char:one"), [2] = player(2, "char:two") },
        coords = { [1] = vector3(table.unpack(HOME)), [2] = vector3(table.unpack(HOME)) },
    }
    Config, RavenStorage, RavenStorageRules, RavenStorageAdapter = nil, nil, nil, nil
    local manifest = __read("raven_vault/fxmanifest.lua")
    run(manifest, "shared_scripts")
    if tweak then
        tweak()
    end
    run(manifest, "server_scripts")
end

local function fire(id, name, ...)
    source = id
    world.time = world.time + 2000
    world.handlers[name](...)
end

local function last(name)
    for i = #world.sent, 1, -1 do
        if world.sent[i][1] == name then
            return world.sent[i]
        end
    end
end

local function said(...)
    return (RavenNotice.new(Config.Locale).read(...))
end

local function notices()
    local out = {}
    for _, s in ipairs(world.sent) do
        if s[1] == "raven_vault:notify" then
            out[#out + 1] = said(s[3], s[4])
        end
    end
    return out
end

local function police(id, grade)
    world.players[id].job = { name = "police", grade = grade }
    world.coords[id] = vector3(table.unpack(ARMORY))
end

test("a_personal_vault_opens_at_its_place_and_moves_items", function()
    load()
    fire(1, "raven_vault:open", "personal", 1)
    eq({ last("raven_vault:opened")[2], last("raven_vault:opened")[3] }, { 1, "player:char:one" })
    fire(1, "raven_vault:action", "put", "items", "bread", 3)
    eq(world.players[1].items.bread, 2)
    eq(last("raven_vault:update")[3], "player:char:one")
    fire(1, "raven_vault:action", "take", "items", "bread", 1)
    eq(world.players[1].items.bread, 3)
    eq(world.logs[#world.logs], { "Vault take", "Player1 [1] took bread x1 from player:char:one" })
    eq(world.about, { 1, { "raven_vault:player:char:one" } })
end)

test("standing_somewhere_else_is_refused", function()
    load()
    world.coords[1] = vector3(0.0, 0.0, 0.0)
    fire(1, "raven_vault:open", "personal", 1)
    eq(last("raven_vault:opened"), nil)
    eq(notices(), { Config.Locale.too_far })
end)

test("a_job_vault_needs_the_job_and_a_grade_to_take", function()
    load()
    world.coords[1] = vector3(table.unpack(ARMORY))
    fire(1, "raven_vault:open", "police", 1)
    eq(notices(), { Config.Locale.no_access })
    police(1, 0)
    fire(1, "raven_vault:open", "police", 1)
    eq(last("raven_vault:opened")[3], "society:police")
    fire(1, "raven_vault:action", "put", "items", "bread", 2)
    fire(1, "raven_vault:action", "take", "items", "bread", 1)
    eq(world.players[1].items.bread, 3)
    eq(notices()[#notices()], Config.Locale.not_allowed)
    police(2, 2)
    fire(2, "raven_vault:open", "police", 1)
    fire(2, "raven_vault:action", "take", "items", "bread", 1)
    eq(world.players[2].items.bread, 6)
end)

test("another_script_can_ask_whether_a_player_may_take_from_a_vault", function()
    load(function()
        Config.Vaults.personal.bucket = 4
    end)
    eq(world.api.canTake(1, "personal"), nil)
    world.bucket[1] = 4
    eq({ world.api.canTake(1, "personal"), world.api.canTake("1") }, { "player:char:one", "player:char:one" })
    eq({ world.api.canTake(1, "police"), world.api.canTake(9, "personal"), world.api.canTake(1, "nothing") }, {})
    police(1, 1)
    eq(world.api.canTake(1, "police"), nil)
    police(1, 2)
    eq(world.api.canTake(1, "police"), "society:police")
    Config.Hooks.CanOpen = function() return false end
    eq(world.api.canTake(1, "police"), nil)
    load(function()
        Config.Vaults.personal.cost = 100
    end)
    eq(world.api.canTake(1, "personal"), nil)
end)

test("taking_for_a_player_follows_the_rules_the_hooks_and_the_log", function()
    load()
    local id = "player:char:one"
    world.api.addItem(id, "items", "bread", 5)
    world.api.addItem(id, "accounts", "money", 50)
    local moves = {}
    Config.Hooks.OnMove = function(_, _, _, act, _, name, amount) moves[#moves + 1] = act .. " " .. name .. " " .. amount end
    eq(world.api.takeFor(1, "personal", id, "items", "bread", 2), true)
    eq(world.api.getVault(id).items.bread, 3)
    eq(world.api.takeFor(1, "personal", id, "items", "bread", 1, true), true)
    world.api.addItem(id, "items", "bread", 1)
    eq(world.logs, { { "Vault script take", "Player1 [1] took bread x2 from player:char:one with raven_admin" } })
    moves = { moves[1] }
    eq(world.api.returnFor(1, "personal", id, "items", "bread", 2), true)
    eq({ world.api.getVault(id).items.bread, moves }, { 5, { "take bread 2", "put bread 2" } })
    eq({
        world.api.takeFor(1, "personal", id, "items", "bread", 9), world.api.takeFor(2, "personal", id, "items", "bread", 1),
        world.api.takeFor(1, "personal", id, "weapon", "WEAPON_BAT", 1), world.api.takeFor(1, "personal", id, "items", "bread", -1),
        world.api.takeFor(1, "police", "society:police", "items", "bread", 1),
    }, { false, false, false, false, false })
    world.gone = true
    eq(world.api.takeFor(1, "personal", id, "items", "bread", 1), false, "the script stopped while the hook waited")
    world.gone = nil
    Config.Hooks.WillMove = function(_, _, _, act) return act ~= "take" end
    eq(world.api.takeFor(1, "personal", id, "items", "bread", 1), false)
    eq(world.api.getVault(id).items.bread, 5)
end)

test("what_a_vault_does_not_store_is_neither_counted_nor_taken", function()
    load(function()
        Config.Vaults.personal.rules = { items = { type = "blacklist", list = { "bread" } } }
    end)
    local id = "player:char:one"
    world.api.addItem(id, "items", "bread", 5)
    eq(world.api.getVault(id).items.bread, 5)
    eq(world.api.getVault(id, "personal").items.bread, nil)
    eq(world.api.takeFor(1, "personal", id, "items", "bread", 1), false)
end)

test("a_vault_may_ask_for_an_item_and_a_routing_bucket", function()
    load(function()
        Config.Vaults.personal.item = "key"
        Config.Vaults.personal.bucket = 4
    end)
    world.bucket[1] = 4
    fire(1, "raven_vault:open", "personal", 1)
    eq(notices(), { Config.Locale.need_item:format("key") })
    world.players[1].items.key = 1
    world.bucket[1] = 0
    fire(1, "raven_vault:open", "personal", 1)
    eq(notices()[#notices()], Config.Locale.too_far)
    world.bucket[1] = 4
    fire(1, "raven_vault:open", "personal", 1)
    eq(last("raven_vault:opened")[2], 1)
end)

test("losing_the_job_or_dying_closes_it", function()
    load()
    police(1, 0)
    fire(1, "raven_vault:open", "police", 1)
    world.players[1].job = { name = "unemployed", grade = 0 }
    fire(1, "esx:setJob", 1)
    eq({ last("raven_vault:closed")[2], said(last("raven_vault:closed")[3]) }, { 1, Config.Locale.no_access })
    police(1, 0)
    fire(1, "raven_vault:open", "police", 1)
    world.sent = {}
    fire(1, "esx:onPlayerDeath")
    eq(last("raven_vault:closed")[2], 1)
end)

test("a_dead_player_opens_nothing_unless_the_config_lets_them", function()
    load()
    world.dead = 1
    fire(1, "raven_vault:open", "personal", 1)
    eq(last("raven_vault:opened"), nil)
    Config.UseWhileDead = true
    world.time = world.time + 5000
    fire(1, "raven_vault:open", "personal", 1)
    eq(last("raven_vault:opened")[2], 1)
end)

test("walking_away_closes_on_the_next_move", function()
    load()
    fire(1, "raven_vault:open", "personal", 1)
    world.coords[1] = vector3(0.0, 0.0, 0.0)
    fire(1, "raven_vault:action", "put", "items", "bread", 1)
    eq({ last("raven_vault:closed")[2], said(last("raven_vault:closed")[3]) }, { 1, Config.Locale.too_far })
    eq(world.players[1].items.bread, 5)
end)

test("the_hook_can_refuse", function()
    load()
    Config.Hooks.CanOpen = function(_, key, id)
        eq({ key, id }, { "personal", "player:char:one" })
        return false
    end
    fire(1, "raven_vault:open", "personal", 1)
    eq(last("raven_vault:opened"), nil)
    eq(notices(), { Config.Locale.no_access })
end)

test("who_owes_a_bill_puts_no_cash_away_but_everything_else_works", function()
    load(function() Config.Vaults.personal.rules.accounts = nil end)
    local asked = {}
    exports.raven_billing = { isBlocked = function(_, playerId, act, amount)
        asked[#asked + 1] = { playerId, act, amount }
        return amount > 100, "You owe $500"
    end }
    world.billing = true
    world.players[1].money = { money = 1000, black_money = 1000 }
    fire(1, "raven_vault:open", "personal", 1)
    fire(1, "raven_vault:action", "put", "accounts", "money", 400)
    eq({ world.players[1].money.money, notices() }, { 1000, { "You owe $500" } })
    fire(1, "raven_vault:action", "put", "accounts", "money", 100)
    fire(1, "raven_vault:action", "put", "accounts", "black_money", 400)
    fire(1, "raven_vault:action", "put", "items", "bread", 1)
    fire(1, "raven_vault:action", "take", "accounts", "money", 100)
    eq({ world.players[1].money, world.players[1].items.bread }, { { money = 1000, black_money = 600 }, 4 })
    eq(asked, { { 1, "vault", 400 }, { 1, "vault", 100 } })
    world.billing = nil
    fire(1, "raven_vault:action", "put", "accounts", "money", 400)
    eq({ world.players[1].money.money, #asked }, { 600, 2 })
    world.billing, exports.raven_billing = true, nil
    fire(1, "raven_vault:action", "put", "accounts", "money", 100)
    eq(world.players[1].money.money, 500, "raven_billing gives no answer")
end)

test("a_script_opens_a_vault_from_anywhere", function()
    load()
    world.coords[1] = vector3(0.0, 0.0, 0.0)
    eq(world.api.openVault(1, "personal"), true)
    eq(world.api.openVault(1, "nothing"), false)
    eq(world.api.openVault("nobody", "personal"), false)
    eq(world.api.getStorageId(1, "police"), "society:police")
    eq(world.api.getStorageId(1), "player:char:one")
    eq(world.api.personalId("char:x"), "player:char:x")
    eq(world.api.personalIds("char:x"), { "player:char:x" })
end)

test("contents_are_read_and_changed_by_exports", function()
    load()
    local id = "player:char:one"
    eq(world.api.fits(id, "items", "bread", 500), true)
    eq(world.api.fits(id, "items", "bread", 501), false)
    eq(world.api.addItem(id, "items", "bread", 4), true)
    eq(world.api.removeItem(id, "items", "bread", 9), false)
    eq(world.api.removeItem(id, "items", "bread", 1), true)
    eq(world.api.moveVault(id, "player:char:new"), 1)
    eq(world.api.wipeVault("player:char:new"), true)
end)

test("an_admin_looks_into_another_players_vault", function()
    load()
    eq({ world.command[1], world.command[2] }, { "vaultinspect", "admin" })
    world.players[1].admin = true
    world.coords[1] = vector3(0.0, 0.0, 0.0)
    world.command[3](world.players[1], { playerId = world.players[2] })
    local opened = last("raven_vault:opened")
    eq({ opened[2], opened[3], opened[4], opened[6], opened[7], opened[8] }, { 1, "player:char:two", "personal", "0 / 500", true, "Personal vault - Player2" })
    eq(world.logs[#world.logs], { "Vault inspect", "Player1 [1] opened the personal vault of Player2 [2]" })
    eq(world.about, { 1, { "raven_vault:player:char:two" }, 2 })
    world.command[3](world.players[1], { playerId = world.players[2], vault = "police" })
    eq(notices(), { Config.Locale.no_access })
    world.command[3](false, {})
    world.players[1].admin = false
    fire(1, "raven_vault:action", "put", "items", "bread", 1)
    eq(said(last("raven_vault:closed")[3]), Config.Locale.no_access)
end)

local function inspect()
    world.players[1].admin = true
    world.command[3](world.players[1], { playerId = world.players[2] })
end

test("an_admin_puts_only_what_the_vault_takes_and_takes_out_anything", function()
    load(function()
        Config.Vaults.personal.rules.items = { type = "blacklist", list = { "bread" } }
    end)
    eq(world.api.addItem("player:char:two", "items", "bread", 2), true)
    inspect()
    fire(1, "raven_vault:action", "put", "accounts", "money", 100)
    fire(1, "raven_vault:action", "put", "items", "bread", 1)
    eq(notices(), { Config.Locale.not_allowed, Config.Locale.not_allowed })
    eq(world.players[1].items.bread, 5)
    fire(1, "raven_vault:action", "take", "items", "bread", 2)
    eq(world.players[1].items.bread, 7)
end)

test("each_viewer_keeps_their_own_header_and_gets_the_new_count", function()
    load()
    inspect()
    eq(last("raven_vault:opened")[8], "Personal vault - Player2")
    fire(2, "raven_vault:open", "personal", 1)
    eq(last("raven_vault:opened")[8], nil)
    world.sent = {}
    fire(2, "raven_vault:action", "put", "items", "bread", 3)
    local headers = {}
    for _, s in ipairs(world.sent) do
        if s[1] == "raven_vault:update" then
            headers[s[2]] = s[5]
        end
    end
    eq(headers, { "3 / 500", "3 / 500" })
end)

test("an_admin_takes_out_an_account_only_this_vault_has", function()
    load(function()
        Config.Vaults.personal.rules.accounts = { type = "whitelist", list = { "black_money", "bank" } }
    end)
    eq(world.api.addItem("player:char:two", "accounts", "bank", 100), true)
    inspect()
    fire(1, "raven_vault:action", "take", "accounts", "bank", 100)
    eq(notices(), {})
    eq(world.players[1].money.bank, 100)
end)

test("a_change_made_by_a_script_updates_the_count_on_an_open_personal_vault", function()
    load()
    fire(1, "raven_vault:open", "personal", 1)
    eq(world.api.addItem("player:char:one", "items", "bread", 5), true)
    eq(last("raven_vault:update")[5], "5 / 500")
end)

test("pressing_twice_takes_the_cost_once", function()
    load(function() Config.Vaults.personal.cost = { item = "bread", count = 1 } end)
    source = 1
    world.handlers["raven_vault:open"]("personal", 1)
    world.time = world.time + 60
    world.handlers["raven_vault:open"]("personal", 1)
    eq(world.players[1].items.bread, 4)
    fire(1, "raven_vault:close")
    fire(1, "raven_vault:open", "personal", 1)
    eq(world.players[1].items.bread, 3, "a new visit is paid again")
end)

test("a_press_while_the_hook_waits_does_nothing_and_walking_off_costs_nothing", function()
    load(function() Config.Vaults.personal.cost = { item = "bread", count = 1 } end)
    local asked = 0
    Config.Hooks.CanOpen = function()
        asked = asked + 1
        if asked == 1 then
            world.handlers["raven_vault:open"]("personal", 1)
            world.coords[1] = vector3(0.0, 0.0, 0.0)
        end
        return true
    end
    fire(1, "raven_vault:open", "personal", 1)
    eq({ asked, world.players[1].items.bread, last("raven_vault:opened") }, { 1, 5, nil })
    eq(notices(), { Config.Locale.too_far })
end)
