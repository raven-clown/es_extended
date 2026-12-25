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
function GetInvokingResource() return "other_script" end
function GetResourceState() return "started" end
function CreateThread(fn) world.threads[#world.threads + 1] = fn end
function Wait() end
function AddEventHandler(name, fn) world.handlers[name] = fn end
function RegisterNetEvent(name, fn) world.handlers[name] = fn or world.handlers[name] end
function TriggerEvent() end
function TriggerClientEvent(name, target, ...) world.sent[#world.sent + 1] = { name, target, ... } end
function GetPlayerName(id) return world.players[id] and "Player" .. id end
function GetPlayerPed(id) return world.players[id] and id + 100 or 0 end
function GetEntityCoords(ped) return world.coords[ped - 100] end
function DoesEntityExist(ped) return ped ~= 0 end
function GetEntityHealth() return 200 end
function GetPlayerRoutingBucket() return 0 end

promise = { new = function() local p = {} function p:resolve(v) self.value = v end return p end }
Citizen = {
    Await = function(p) return p.value end,
    CreateThreadNow = function(fn) coroutine.wrap(fn)() end,
}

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

local texts = {}
json = {
    encode = function(value)
        texts[#texts + 1] = copy(value)
        return "json" .. #texts
    end,
    decode = function(raw) return copy(texts[tonumber(raw:match("%d+"))]) end,
}
MySQL = {
    ready = function(cb) cb() end,
    query = { await = function() return {} end },
    single = { await = function() return nil end },
    update = { await = function() return 1 end },
}
Console = setmetatable({}, { __index = function(_, kind)
    return function(_, text, ...)
        if kind == "error" or kind == "warning" then
            world.errors[#world.errors + 1] = tostring(text):format(...)
        end
    end
end })

local HERE <const> = { 10.0, 10.0, 10.0 }
local WEIGHTS <const> = { bread = 1, wood = 5, stone = 2, gold = 1 }

local function player(id, identifier)
    local p = { source = id, identifier = identifier, job = { name = "unemployed", grade = 0 }, items = {}, money = { money = 0, black_money = 0 }, limits = {}, weapons = {}, max = 1000 }
    local function weight()
        local sum = 0
        for name, count in pairs(p.items) do
            sum = sum + WEIGHTS[name] * count
        end
        return sum
    end
    p.isAdmin = function() return p.admin == true end
    p.getName = function() return "Player" .. id end
    p.getInventoryItem = function(name) return { name = name, count = p.items[name] or 0 } end
    p.canCarryItem = function(name, n)
        return weight() + WEIGHTS[name] * n <= p.max and (p.items[name] or 0) + n <= (world.items[name].limit or math.huge)
    end
    p.addInventoryItem = function(name, n) p.items[name] = (p.items[name] or 0) + n return true end
    p.removeInventoryItem = function(name, n)
        if p.stuck == name then return false end
        p.items[name] = (p.items[name] or 0) - n
        return true
    end
    p.getAccount = function(name) return p.money[name] and { money = p.money[name] } end
    p.addAccountMoney = function(name, n) p.money[name] = p.money[name] + n return true end
    p.removeAccountMoney = function(name, n) p.money[name] = p.money[name] - n return true end
    p.hasWeapon = function(name) return p.weapons[name] ~= nil end
    p.getWeapon = function(name) return 1, p.weapons[name] end
    p.addWeapon = function(name, ammo) p.weapons[name] = { name = name, ammo = ammo, components = {}, tintIndex = 0 } end
    p.removeWeapon = function(name) p.weapons[name] = nil end
    p.flushInventory = function() world.flushes = world.flushes + 1 end
    return p
end

local ESX = {
    GetConfig = function() return {} end,
    GetItems = function() return world.items end,
    GetWeaponLabel = function(name) return name end,
    DiscordLog = function(_, title, _, message) world.logs[#world.logs + 1] = { title, message } end,
    GetPlayerFromId = function(id) return world.players[id] end,
    RegisterCommand = function(_, _, fn) world.command = fn end,
}
setmetatable(ESX, { __index = function(_, key)
    if key == "Items" then return world.items end
end })

exports = setmetatable({
    raven_core = {
        getSharedObject = function() return ESX end,
        ledgerHolder = function() end,
        ledgerContext = function() end,
        itemAllowed = function(_, _, name, _, personal) return name ~= world.bound or personal == true end,
        meetsRequirement = function(_, playerId, require) return require.groups.vip == nil or world.vip[playerId] == true end,
    },
    raven_inventory = { isLocked = function() return false end },
    --@ world.gangs = { [id] = { name, level, people = { [identifier] = rights }, left = { [thing] = how many } } }
    raven_gangsystem = {
        getVaultGangs = function(_, identifier)
            local out = {}
            for id, gang in pairs(world.gangs or {}) do
                if gang.people[identifier] then
                    out[#out + 1] = { id = id, name = gang.name, vaults = { "gang" } }
                end
            end
            return out
        end,
        vaultRights = function(_, id, identifier) return world.gangs[id].people[identifier] end,
        vaultLevel = function(_, id) return world.gangs[id].level end,
        vaultLeft = function(_, id, _, _, _, name)
            local left = world.gangs[id].left
            if left == "broken" then
                error("no answer")
            end
            return left and left[name] or false
        end,
        tookFromVault = function(_, id, ...)
            local gang = world.gangs[id]
            gang.took = gang.took or {}
            gang.took[#gang.took + 1] = { ... }
        end,
    },
}, { __call = function(_, name, fn) world.api[name] = fn end })

--@ Rows by id, so a second start of the resource reads what the first one saved
local function database()
    local db = world.db
    local function down(fn)
        return function(...)
            db.calls = (db.calls or 0) + 1
            if db.waits and coroutine.isyieldable() then
                coroutine.yield()
            end
            if db.down then
                error("the database is away")
            end
            for _, row in ipairs(db.refuses and type((...)) == "table" and (...) or {}) do
                if type(row) == "table" and db.refuses(row) then
                    error("Data too long")
                end
            end
            return copy(fn(...))
        end
    end
    local function rowsWhere(match)
        local out = {}
        for _, row in pairs(db.owned) do
            if match(row) then
                out[#out + 1] = row
            end
        end
        return out
    end
    Config.DatabaseLoad = down(function(id) return db.store[id] end)
    Config.DatabaseLoadMany = down(function(ids)
        local out = {}
        for _, id in ipairs(ids) do
            out[#out + 1] = db.store[id]
        end
        return out
    end)
    Config.DatabaseSave = down(function(rows)
        for _, row in ipairs(rows) do
            db.store[row[1]] = { id = row[1], items = row[2], accounts = row[3], weapons = row[4] }
        end
    end)
    Config.DatabaseDelete = down(function(ids)
        for _, id in ipairs(ids) do
            db.store[id] = nil
        end
    end)
    Config.DatabaseOwnedCreate = down(function() end)
    Config.DatabaseOwnedShared = down(function()
        return rowsWhere(function(row) return row.owner:sub(1, 1) == "@" end)
    end)
    Config.DatabaseOwnedOf = down(function(identifier)
        return rowsWhere(function(row)
            return row.owner == identifier or db.members[row.id] and db.members[row.id][identifier] ~= nil
        end)
    end)
    Config.DatabaseOwnedOne = down(function(id)
        return rowsWhere(function(row) return row.id == id end)
    end)
    Config.DatabaseMembers = down(function(ids)
        local out = {}
        for _, id in ipairs(ids) do
            for identifier, member in pairs(db.members[id] or {}) do
                out[#out + 1] = { vault = id, identifier = identifier, name = member[1], rights = member[2] }
            end
        end
        return out
    end)
    Config.DatabaseOwnedSave = down(function(rows)
        for _, r in ipairs(rows) do
            db.owned[r[1]] = { id = r[1], type = r[2], owner = r[3], owner_name = r[4], name = r[5], level = r[6], made = r[7] }
        end
    end)
    Config.DatabaseMembersSave = down(function(rows)
        for _, r in ipairs(rows) do
            db.members[r[1]] = db.members[r[1]] or {}
            db.members[r[1]][r[2]] = { r[3], r[4] }
        end
    end)
    Config.DatabaseMembersDelete = down(function(id, identifiers)
        for _, identifier in ipairs(identifiers) do
            db.members[id][identifier] = nil
        end
    end)
    Config.DatabaseOwnedDelete = down(function(id)
        db.owned[id], db.members[id] = nil, nil
    end)
    Config.DatabaseOwnedRename = down(function(old, new, owner)
        local row = db.owned[old]
        if row then
            db.owned[old], db.owned[new] = nil, row
            row.id, row.owner = new, owner or row.owner
        end
    end)
    Config.DatabaseRename = down(function(old, new)
        db.store[new], db.store[old] = db.store[old], nil
        return db.store[new] and 1 or 0
    end)
    Config.DatabaseHistoryAdd = down(function(rows)
        for _, r in ipairs(rows) do
            db.history[#db.history + 1] = { n = #db.history + 1, vault = r[1], at = r[2], identifier = r[3], name = r[4], act = r[5], kind = r[6], item = r[7], amount = r[8] }
        end
    end)
    Config.DatabaseHistoryRead = down(function(vault, before, limit, identifier, act)
        local out = {}
        for i = #db.history, 1, -1 do
            local row = db.history[i]
            if row.vault == vault and (before == 0 or row.n < before) and (not identifier or row.identifier == identifier) and (not act or row.act == act) and #out < limit then
                out[#out + 1] = row
            end
        end
        return out
    end)
    Config.DatabaseHistoryPeople = down(function(vault)
        local out, seen = {}, {}
        for i = #db.history, 1, -1 do
            local row = db.history[i]
            if row.vault == vault and not seen[row.identifier] then
                seen[row.identifier] = true
                out[#out + 1] = { identifier = row.identifier, name = row.name }
            end
        end
        return out
    end)
    Config.DatabaseHistoryForget = down(function(vault, limit)
        local gone = 0
        for i = #db.history, 1, -1 do
            if db.history[i].vault == vault and gone < limit then
                table.remove(db.history, i)
                gone = gone + 1
            end
        end
        return gone
    end)
    Config.DatabaseHistoryClean = down(function(before, limit)
        local gone = 0
        for i = #db.history, 1, -1 do
            if db.history[i].at < before and gone < limit then
                table.remove(db.history, i)
                gone = gone + 1
            end
        end
        return gone
    end)
end

local OPEN <const> = { items = { type = "blacklist", list = {} }, weapons = { type = "blacklist", list = {} }, accounts = { type = "blacklist", list = {} } }

local function vaults()
    return {
        personal = {
            label = "Personal vault", shared = false, capacity = 20, slots = 2, rules = copy(OPEN),
            create = { most = 2, price = { { account = "money", count = 100 }, { item = "wood", count = 2 } } },
            levels = {
                { capacity = 40, price = { account = "money", count = 50 } },
                { slots = 0, price = { { account = "money", count = 60 } }, require = { groups = { vip = true } } },
            },
        },
        family = {
            label = "Family vault", shared = false, automatic = false, rules = copy(OPEN),
            create = { most = 1 },
            share = { most = 2, ask = false, rights = { "put", "take", "history", "manage" }, default = { "put", "take" } },
        },
        police = {
            label = "Armory", shared = true, id = "society:police", jobs = { police = 0 }, take = { police = 1 }, manage = { police = 3 }, rules = copy(OPEN),
            create = { most = 1 }, history = { police = 2 },
            levels = { { capacity = 500, price = {} } },
            locations = { { coords = vector3(table.unpack(HERE)), radius = 2.0 } },
        },
        plain = { label = "Plain", shared = false, id = "plain", capacity = 5, rules = copy(OPEN) },
        gang = { label = "Gang vault", group = true, capacity = 10, levels = { { capacity = 30 } }, rules = copy(OPEN) },
    }
end

local function blocks(manifest, block)
    for path in manifest:match(block .. "%s*(%b{})"):gmatch('"([^"]+)"') do
        if path ~= "@oxmysql/lib/MySQL.lua" and path ~= "@raven_core/console.lua" then
            load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_vault/" .. path)
        end
        if path == "config/config.database.lua" then
            database()
        end
    end
end

local function boot(tweak)
    world.handlers, world.api, world.threads = {}, {}, {}
    Config, RavenStorage, RavenStorageRules, RavenStorageAdapter = nil, nil, nil, nil
    local manifest = __read("raven_vault/fxmanifest.lua")
    blocks(manifest, "shared_scripts")
    Config.Vaults = vaults()
    Config.Points = { { label = "Storage", vaults = { "personal", "family", "police", "gang" }, coords = vector3(table.unpack(HERE)), radius = 2.0 } }
    Config.Mode = "count"
    if tweak then
        tweak()
    end
    blocks(manifest, "server_scripts")
end

local function start(tweak)
    world = {
        time = 100000, sent = {}, logs = {}, errors = {}, vip = {}, flushes = 0, coords = {}, players = {},
        items = {},
        db = { store = {}, owned = {}, members = {}, history = {} },
    }
    for name, weight in pairs(WEIGHTS) do
        world.items[name] = { name = name, label = name, weight = weight }
    end
    for id, name in ipairs({ "char:one", "char:two", "char:three", "char:four" }) do
        world.players[id] = player(id, name)
        world.coords[id] = vector3(table.unpack(HERE))
    end
    boot(tweak)
end

local function threads()
    local list = world.threads
    world.threads = {}
    return list
end

local function fire(id, name, ...)
    source = id
    world.time = world.time + 5000
    world.handlers["raven_vault:" .. name](...)
end

local function last(name, id)
    for i = #world.sent, 1, -1 do
        local s = world.sent[i]
        if s[1] == "raven_vault:" .. name and (id == nil or s[2] == id) then
            return s
        end
    end
end

local function count(name)
    local n = 0
    for _, s in ipairs(world.sent) do
        n = n + (s[1] == "raven_vault:" .. name and 1 or 0)
    end
    return n
end

local function told(id)
    local s = last("notify", id)
    if not s then
        return nil
    end
    local _, _, key = RavenNotice.new(Config.Locale).read(table.unpack(s, 3))
    return key
end

local function why(message)
    local _, _, key = RavenNotice.new(Config.Locale).read(message)
    return key
end

local function opened(id)
    local s = last("opened", id)
    return s and { id = s[3], key = s[4], count = s[6], info = s[9], n = s[9].n }
end

local function hold(id, name, amount)
    world.players[id].items[name] = amount
end

local function family(id, name)
    fire(id, "visit", false, 1)
    fire(id, "create", "family", name, 1)
    return opened(id)
end

test("the_shipped_config_has_no_mistakes", function()
    start(function()
        Config = nil
        load_module("raven_vault/config/config.general.lua")
        load_module("raven_vault/config/config.vaults.lua")
        load_module("raven_vault/config/config.locale.lua")
        load_module("raven_vault/config/config.events.lua")
    end)
    eq(world.errors, {})
end)

test("a_place_lists_what_a_player_may_open_and_create", function()
    start()
    world.players[1].job = { name = "police", grade = 0 }
    fire(1, "visit", false, 1)
    local list = last("list")
    eq({ list[3][1].k, list[3][2].k, #list[3] }, { "personal", "police", 2 })
    eq({ list[4][1].k, list[4][1].c, list[4][2].k, #list[4], list[5] }, { "personal", 0, "family", 2, true })
    world.players[1].job.grade = 3
    fire(1, "visit", false, 1)
    eq(last("list")[4][3].k, "police")
end)

test("the_only_vault_of_a_place_opens_at_once", function()
    start()
    fire(1, "visit", false, 1)
    eq({ opened(1).id, opened(1).info.c, last("list") }, { "player:char:one", true })
end)

test("a_place_with_nothing_for_a_player_says_so", function()
    start(function()
        Config.Points[1].vaults = { "police" }
    end)
    fire(1, "visit", false, 1)
    eq(told(1), "nothing_here")
end)

test("a_place_too_far_away_or_unknown_opens_nothing", function()
    start()
    world.coords[1] = vector3(0.0, 0.0, 0.0)
    fire(1, "visit", false, 1)
    eq({ told(1), last("list"), last("opened") }, { "too_far" })
    fire(1, "visit", false, 9)
    fire(1, "visit", "nothing", 1)
    fire(1, "visit", {}, 1)
    fire(1, "pick", 1, 1)
    fire(1, "create", "personal", nil, 1)
    eq({ last("list"), last("opened"), world.errors }, { nil, nil, {} })
end)

test("creating_takes_the_whole_price_and_stops_at_the_most", function()
    start()
    world.players[1].money.money = 1000
    hold(1, "wood", 5)
    fire(1, "visit", false, 1)
    fire(1, "create", "personal", "  My ~r~ box ", 1)
    eq({ world.players[1].money.money, world.players[1].items.wood }, { 900, 3 })
    eq({ opened(1).info.m, opened(1).key, opened(1).info.d }, { "My r box", "personal", true })
    for _, fn in ipairs(threads()) do
        if fn == Registry.flush then fn() end
    end
    eq(world.db.owned[opened(1).id].owner, "char:one")
    fire(1, "create", "personal", nil, 1)
    fire(1, "create", "personal", nil, 1)
    eq({ told(1), world.players[1].money.money, #world.api.personalIds("char:one") }, { "too_many", 800, 4 })
end)

test("a_price_that_can_not_be_paid_takes_nothing", function()
    start()
    fire(1, "visit", false, 1)
    world.players[1].money.money = 1000
    fire(1, "create", "personal", nil, 1)
    eq({ told(1), world.players[1].money.money }, { "missing_thing", 1000 })
    hold(1, "wood", 5)
    world.players[1].stuck = "wood"
    fire(1, "create", "personal", nil, 1)
    eq({ told(1), world.players[1].money.money, world.players[1].items.wood }, { "unavailable", 1000, 5 })
    eq(#world.api.vaultsOf("char:one", "personal"), 0)
end)

test("a_mistake_in_a_price_makes_nothing_cheaper", function()
    start(function()
        Config.Vaults.personal.create.price[1].count = "many"
    end)
    world.players[1].money.money = 1000
    hold(1, "wood", 5)
    fire(1, "visit", false, 1)
    fire(1, "create", "personal", nil, 1)
    eq({ told(1), world.players[1].items.wood }, { "unavailable", 5 })
end)

test("a_name_is_checked_before_anything_is_paid", function()
    start(function()
        Config.Names.blocked = { "admin" }
    end)
    fire(1, "visit", false, 1)
    for _, name in ipairs({ "x", ("y"):rep(60), "The Admin box", 5 }) do
        fire(1, "create", "family", name, 1)
        eq(told(1), "bad_name")
    end
    eq(#world.api.vaultsOf("char:one"), 0)
end)

test("two_presses_and_a_hook_that_waits_pay_once", function()
    start()
    world.players[1].money.money = 1000
    hold(1, "wood", 10)
    fire(1, "visit", false, 1)
    local asked = 0
    Config.Hooks.WillCreate = function()
        asked = asked + 1
        fire(1, "create", "personal", nil, 1)
        return true
    end
    fire(1, "create", "personal", nil, 1)
    eq({ asked, world.players[1].money.money }, { 1, 900 })
    Config.Hooks.WillCreate = function()
        world.players[1].money.money = 0
    end
    fire(1, "create", "personal", nil, 1)
    eq({ told(1), world.players[1].items.wood }, { "missing_thing", 8 })
end)

test("a_shared_vault_opens_for_the_people_in_it_and_nobody_else", function()
    start()
    local box = family(1, "Home")
    fire(2, "visit", false, 1)
    eq(opened(2).id, "player:char:two")
    fire(1, "manage", box.n, "share", 2)
    eq({ told(1), told(2) }, { "member_added", "shared_with" })
    eq(last("people", 1)[4], { { 1, "Player2", 3 } })
    fire(2, "visit", false, 1)
    fire(2, "pick", 2, 1)
    eq({ opened(2).id, opened(2).info.r, opened(2).info.o }, { box.id, 3, "Player1" })
    fire(3, "visit", false, 1)
    eq(opened(3).id, "player:char:three")
    eq(world.api.openVault(3, "family", box.id), false)
    eq(told(3), "no_access")
end)

test("sharing_needs_someone_close_by_and_stops_at_the_most", function()
    start()
    local box = family(1)
    world.coords[2] = vector3(100.0, 0.0, 0.0)
    fire(1, "manage", box.n, "share", 2)
    eq(told(1), "not_near")
    fire(1, "manage", box.n, "share", 1)
    eq(told(1), "not_near")
    fire(1, "manage", box.n, "share", 3)
    fire(1, "manage", box.n, "share", 3)
    eq(told(1), "member_already")
    fire(1, "manage", box.n, "share", 4)
    world.coords[2] = vector3(table.unpack(HERE))
    fire(1, "manage", box.n, "share", 2)
    eq(told(1), "member_most")
end)

test("taking_someone_out_closes_the_window_at_once", function()
    start()
    local box = family(1)
    fire(1, "manage", box.n, "share", 2)
    fire(2, "visit", false, 1)
    fire(2, "pick", 2, 1)
    local theirs = opened(2)
    hold(2, "bread", 5)
    fire(1, "manage", box.n, "remove", 1)
    eq({ last("closed", 2)[1], why(last("closed", 2)[3]) }, { "raven_vault:closed", "no_access" })
    fire(2, "action", "put", "items", "bread", 1, theirs.n)
    eq(world.players[2].items.bread, 5)
end)

test("a_member_taken_out_while_a_hook_waits_moves_nothing", function()
    start()
    local box = family(1)
    fire(1, "manage", box.n, "share", 2)
    fire(2, "visit", false, 1)
    fire(2, "pick", 2, 1)
    hold(2, "bread", 5)
    Config.Hooks.WillMove = function()
        fire(1, "manage", box.n, "remove", 1)
        return true
    end
    fire(2, "action", "put", "items", "bread", 1, opened(2).n)
    eq(world.players[2].items.bread, 5)
end)

test("rights_decide_what_a_member_can_do", function()
    start()
    local box = family(1)
    fire(1, "manage", box.n, "share", 2, 1)
    fire(2, "visit", false, 1)
    fire(2, "pick", 2, 1)
    local n = opened(2).n
    hold(2, "bread", 5)
    fire(2, "action", "put", "items", "bread", 2, n)
    fire(2, "action", "take", "items", "bread", 1, n)
    eq({ world.players[2].items.bread, told(2) }, { 3, "not_allowed" })
    for _, call in ipairs({ { "share", 3 }, { "rights", 1, 8, true }, { "remove", 1 }, { "rename", "Mine" }, { "delete" }, { "history", 0 } }) do
        fire(2, "manage", n, table.unpack(call))
        eq(told(2), "not_yours", call[1])
    end
    fire(1, "manage", box.n, "rights", 1, 2, true)
    eq(last("info", 2)[4].r, 3)
    fire(2, "action", "take", "items", "bread", 1, n)
    eq(world.players[2].items.bread, 4)
end)

test("someone_who_manages_can_not_hand_out_managing_or_touch_the_others_who_do", function()
    start()
    local box = family(1)
    fire(1, "manage", box.n, "share", 2, 15)
    fire(1, "manage", box.n, "share", 3, 15)
    fire(2, "visit", false, 1)
    fire(2, "pick", 2, 1)
    local n = opened(2).n
    fire(2, "manage", n, "remove", 2)
    eq(told(2), "not_yours")
    fire(1, "manage", box.n, "remove", 2)
    fire(2, "manage", n, "share", 4, 15)
    eq(told(2), "not_yours")
    fire(2, "manage", n, "share", 4, 3)
    eq(told(2), "member_added")
    fire(2, "manage", n, "delete")
    eq(told(2), "not_yours")
end)

test("nobody_gives_away_a_right_they_do_not_have", function()
    start()
    local box = family(1)
    fire(1, "manage", box.n, "share", 2, 11)
    fire(2, "visit", false, 1)
    fire(2, "pick", 2, 1)
    local n = opened(2).n
    Config.Hooks.WillShare = function()
        fire(1, "manage", box.n, "rights", 1, 2, false)
        return true
    end
    fire(2, "manage", n, "share", 4, 3)
    eq({ told(2), #world.api.vaultInfo(box.id).members }, { "not_yours", 1 }, "lost while the hook ran")
    Config.Hooks.WillShare = nil

    local function theirs()
        fire(1, "manage", box.n, "people")
        return last("people", 1)[4][2][3]
    end
    fire(2, "manage", n, "share", 4)
    eq({ told(2), theirs() }, { "member_added", 1 })
    fire(2, "manage", n, "rights", 2, 2, true)
    eq({ told(2), theirs() }, { "not_yours", 1 })
    fire(1, "manage", box.n, "rights", 2, 2, true)
    fire(2, "manage", n, "rights", 2, 1, false)
    eq(theirs(), 2, "what someone has can stay")
end)

test("two_quick_clicks_change_two_rights", function()
    start()
    local box = family(1)
    fire(1, "manage", box.n, "share", 2, 1)
    fire(1, "manage", box.n, "rights", 1, 2, true)
    fire(1, "manage", box.n, "rights", 1, 4, true)
    fire(1, "manage", box.n, "rights", 1, 4, true)
    eq(last("people", 1)[4][1][3], 7)
    for _, wrong in ipairs({ { 3, true }, { 64, true }, { 0, true }, { 1.5, true }, { 1 }, { "1", false } }) do
        fire(1, "manage", box.n, "rights", 1, table.unpack(wrong))
    end
    eq(world.api.vaultInfo(box.id).members[1].rights, 7)
end)

test("a_right_the_config_no_longer_offers_does_not_lock_a_member", function()
    start()
    local box = family(1)
    fire(1, "manage", box.n, "share", 2, 7)
    Vault.types.family.kind.share.offer = 3
    fire(1, "manage", box.n, "rights", 1, 2, false)
    eq(world.api.vaultInfo(box.id).members[1].rights, 5)
    fire(1, "manage", box.n, "rights", 1, 8, true)
    eq(told(1), "not_yours")
end)

local function crafting()
    Config.Vaults.family.share.rights = { "put", "take", "craft", "history", "manage" }
end

test("a_member_with_only_the_craft_right_uses_things_but_takes_none_out", function()
    start(crafting)
    local box = family(1, "Home")
    hold(1, "bread", 10)
    fire(1, "action", "put", "items", "bread", 10, box.n)
    fire(1, "manage", box.n, "share", 2, 16)
    fire(1, "manage", box.n, "share", 3, 7)
    eq(world.api.usableVaults(1, "family"), { { id = box.id, label = "Home" } })
    eq(world.api.usableVaults(2, "family"), { { id = box.id, label = "Home" } })
    eq({ world.api.usableVaults(3, "family"), world.api.usableVaults(4, "family"), world.api.usableVaults(9, "family"), world.api.usableVaults(1, "nothing") }, { {}, {}, {}, {} })
    eq(world.api.usableVaults(2, "personal"), { { id = "player:char:two" } })
    eq(world.api.takeFor(2, "family", box.id, "items", "bread", 4), true)
    eq(world.api.returnFor(2, "family", box.id, "items", "bread", 1), true)
    eq({ world.api.takeFor(3, "family", box.id, "items", "bread", 1), world.api.takeFor(4, "family", box.id, "items", "bread", 1), world.api.takeFor(2, "personal", box.id, "items", "bread", 1), world.api.takeFor(2, "family", nil, "items", "bread", 1) }, { false, false, false, false })
    fire(2, "visit", false, 1)
    fire(2, "pick", 2, 1)
    fire(2, "action", "take", "items", "bread", 1, opened(2).n)
    eq({ told(2), Vault.store:peek(box.id).items.bread }, { "not_allowed", 7 })
    fire(1, "manage", box.n, "rights", 1, 16, false)
    eq({ world.api.usableVaults(2, "family"), world.api.takeFor(2, "family", box.id, "items", "bread", 1) }, { {}, false })
end)

test("what_a_script_used_stands_apart_in_the_history", function()
    start(crafting)
    local box = family(1)
    hold(1, "bread", 5)
    fire(1, "action", "put", "items", "bread", 5, box.n)
    world.api.takeFor(1, "family", box.id, "items", "bread", 3, true)
    world.api.returnFor(1, "family", box.id, "items", "bread", 1, true)
    fire(1, "manage", box.n, "history", 0)
    local rows = last("history", 1)[4]
    eq({ rows[1][4], rows[1][7], rows[2][4], rows[2][7], rows[3][4], rows[3][7] }, { 4, 1, 3, 3, 1, 5 })
    fire(1, "manage", box.n, "history", 0, nil, 3)
    eq(#last("history", 1)[4], 1)
end)

test("craft_can_be_off_or_for_some_grades", function()
    start(function()
        Config.Vaults.personal.craft = false
        Config.Vaults.police.craft = { police = 2 }
    end)
    eq({ world.api.canTake(1, "personal"), world.api.usableVaults(1, "personal") }, { nil, {} })
    world.players[1].job = { name = "police", grade = 1 }
    eq(world.api.canTake(1, "police"), nil)
    world.players[1].job.grade = 2
    eq(world.api.canTake(1, "police"), "society:police")
end)

test("a_deleted_vault_takes_nothing_back", function()
    start(crafting)
    local box = family(1)
    hold(1, "bread", 1)
    fire(1, "action", "put", "items", "bread", 1, box.n)
    eq(world.api.takeFor(1, "family", box.id, "items", "bread", 1), true)
    fire(1, "manage", box.n, "delete")
    eq({ told(1), world.api.returnFor(1, "family", box.id, "items", "bread", 1) }, { "deleted", false })
end)

test("a_grade_lost_while_a_hook_waits_moves_nothing", function()
    start()
    world.players[1].job = { name = "police", grade = 1 }
    fire(1, "open", "police", 1)
    hold(1, "bread", 2)
    fire(1, "action", "put", "items", "bread", 2, opened(1).n)
    Config.Hooks.WillMove = function()
        world.players[1].job = { name = "police", grade = 0 }
        return true
    end
    fire(1, "action", "take", "items", "bread", 1, opened(1).n)
    eq({ told(1), world.players[1].items.bread }, { "not_allowed", 0 })
end)

test("another_grade_changes_what_the_screen_offers", function()
    start()
    world.players[1].job = { name = "police", grade = 0 }
    fire(1, "open", "police", 1)
    world.handlers[Config.EventRoute.setJob](1)
    eq(count("info"), 0, "nothing changed")
    world.players[1].job = { name = "police", grade = 3 }
    world.handlers[Config.EventRoute.setJob](1)
    eq({ count("info"), last("info", 1)[4].r }, { 1, 31 })
end)

test("without_a_history_nobody_is_told_they_may_read_it", function()
    start(function()
        Config.History.enabled = false
    end)
    eq(family(1).info.r, 27)
end)

test("bound_items_stay_out_of_a_vault_others_can_be_let_into", function()
    start()
    local box = family(1)
    fire(1, "look")
    fire(1, "pick", 1, 2)
    local mine = opened(1)
    world.bound = "gold"
    hold(1, "gold", 2)
    fire(1, "action", "put", "items", "gold", 1, box.n)
    eq({ told(1), world.players[1].items.gold }, { "bound", 2 })
    fire(1, "action", "put", "items", "gold", 2, mine.n)
    eq(world.players[1].items.gold, 0)
    fire(1, "action", "pass", "items", "gold", 2, mine.n, nil, box.n)
    eq({ told(1), Vault.store:peek(mine.id).items.gold }, { "bound", 2 })
end)

test("cash_a_bill_needs_goes_into_no_other_vault_either", function()
    start()
    local box = family(1)
    fire(1, "look")
    fire(1, "pick", 1, 2)
    local mine = opened(1)
    world.players[1].money = { money = 1000, black_money = 0 }
    fire(1, "action", "put", "accounts", "money", 1000, mine.n)
    local blocked = true
    exports.raven_billing = { isBlocked = function() return blocked, "You owe $500" end }
    fire(1, "action", "pass", "accounts", "money", 400, mine.n, nil, box.n)
    local first = { Vault.store:peek(mine.id).accounts.money, Vault.store:peek(box.id).accounts.money or 0 }
    blocked = false
    fire(1, "action", "pass", "accounts", "money", 400, mine.n, nil, box.n)
    exports.raven_billing = nil
    eq(first, { 1000, 0 })
    eq({ Vault.store:peek(mine.id).accounts.money, Vault.store:peek(box.id).accounts.money }, { 600, 400 })
end)

test("a_member_can_leave", function()
    start()
    local box = family(1)
    fire(1, "manage", box.n, "share", 2)
    fire(2, "visit", false, 1)
    fire(2, "pick", 2, 1)
    fire(2, "manage", opened(2).n, "leave")
    eq({ told(2), last("closed", 2) ~= nil }, { "left_vault", true })
    eq(#world.api.vaultsOf("char:two", "family"), 0)
end)

test("a_job_vault_belongs_to_the_job_and_its_grades", function()
    start()
    local cop = world.players[1]
    cop.job = { name = "police", grade = 0 }
    fire(1, "open", "police", 1)
    hold(1, "bread", 3)
    fire(1, "action", "put", "items", "bread", 3, opened(1).n)
    fire(1, "action", "take", "items", "bread", 1, opened(1).n)
    eq(told(1), "not_allowed")
    eq(opened(1).info.r, 1)
    fire(1, "manage", opened(1).n, "upgrade", 0)
    eq(told(1), "not_yours")
    cop.job.grade = 3
    fire(1, "manage", opened(1).n, "upgrade", 0)
    eq({ told(1), last("info")[4].l, last("info")[4].r }, { "upgraded", 1, 31 })
    fire(1, "visit", false, 1)
    fire(1, "create", "police", "Evidence", 1)
    eq({ opened(1).key, opened(1).info.m, opened(1).info.o }, { "police", "Evidence" })
    world.players[2].job = { name = "police", grade = 1 }
    fire(2, "visit", false, 1)
    eq(#last("list", 2)[3], 3)
    cop.job = { name = "unemployed", grade = 0 }
    world.handlers[Config.EventRoute.setJob](1)
    eq(why(last("closed", 1)[3]), "no_access")
end)

test("weight_and_slots_of_the_level_count_and_the_reason_is_told", function()
    start()
    hold(1, "bread", 50)
    hold(1, "stone", 5)
    hold(1, "gold", 5)
    fire(1, "visit", false, 1)
    local n = opened(1).n
    fire(1, "action", "put", "items", "bread", 21, n)
    eq({ told(1), world.players[1].items.bread }, { "storage_full", 50 })
    fire(1, "action", "put", "items", "bread", 5, n)
    fire(1, "action", "put", "items", "stone", 1, n)
    fire(1, "action", "put", "items", "gold", 1, n)
    eq({ told(1), world.players[1].items.gold }, { "storage_slots", 5 })
    fire(1, "action", "put", "items", "bread", 45, n, true)
    eq({ told(1), world.players[1].items.bread, last("update")[5] }, { "part_moved", 31, "20 / 20" })
    world.players[1].money.money = 200
    fire(1, "manage", n, "upgrade", 0)
    eq({ told(1), last("info")[4].l, last("update")[5], world.players[1].money.money }, { "upgraded", 1, "20 / 40", 150 })
    fire(1, "manage", n, "upgrade", 1)
    eq({ told(1), world.players[1].money.money }, { "not_allowed_upgrade", 150 })
    world.vip[1] = true
    fire(1, "manage", n, "upgrade", 1)
    fire(1, "action", "put", "items", "gold", 1, n)
    eq({ world.players[1].items.gold, world.players[1].money.money }, { 4, 90 })
end)

test("levels_turned_off_take_nothing_away_and_come_back", function()
    start()
    hold(1, "bread", 50)
    world.players[1].money.money = 200
    fire(1, "visit", false, 1)
    fire(1, "manage", opened(1).n, "upgrade", 0)
    fire(1, "action", "put", "items", "bread", 30, opened(1).n)
    Vault.store:flush()
    Registry.flush()

    boot(function() Config.Features = { levels = false } end)
    fire(1, "visit", false, 1)
    local n = opened(1).n
    eq({ opened(1).info.l, told(1) }, { 0, "upgraded" })
    fire(1, "manage", n, "upgrade", 0)
    eq({ told(1), world.players[1].money.money }, { "not_yours", 150 })
    fire(1, "action", "put", "items", "bread", 1, n)
    eq({ told(1), world.players[1].items.bread }, { "storage_full", 20 })
    fire(1, "action", "take", "items", "bread", 5, n)
    eq(world.players[1].items.bread, 25)
    Vault.store:flush()
    Registry.flush()

    boot()
    fire(1, "visit", false, 1)
    eq(opened(1).info.l, 1)
    fire(1, "action", "put", "items", "bread", 15, opened(1).n)
    eq(world.players[1].items.bread, 10)
end)

test("a_locale_file_from_before_still_gets_a_reason_it_has", function()
    start(function()
        Config.Locale.storage_slots, Config.Locale.player_limit = nil, nil
    end)
    for _, name in ipairs({ "bread", "stone", "gold" }) do
        hold(1, name, 1)
    end
    fire(1, "visit", false, 1)
    local n = opened(1).n
    for _, name in ipairs({ "bread", "stone", "gold" }) do
        fire(1, "action", "put", "items", name, 1, n)
    end
    eq({ told(1), world.players[1].items.gold }, { "storage_full", 1 })
end)

test("two_people_who_upgrade_at_once_pay_for_one_level", function()
    start(function()
        Config.Vaults.family.levels = { { capacity = 10, price = { account = "money", count = 10 } }, { capacity = 20, price = { account = "money", count = 10 } } }
    end)
    local box = family(1)
    fire(1, "manage", box.n, "share", 2, 15)
    fire(2, "visit", false, 1)
    fire(2, "pick", 2, 1)
    world.players[1].money.money, world.players[2].money.money = 100, 100
    Config.Hooks.WillUpgrade = function(playerId)
        if playerId == 1 then
            fire(2, "manage", opened(2).n, "upgrade", 0)
        end
        return true
    end
    fire(1, "manage", box.n, "upgrade", 0)
    eq({ world.players[1].money.money, world.players[2].money.money, told(1) }, { 100, 90, "upgraded_already" })
end)

test("the_bag_has_a_weight_and_a_limit_too", function()
    start()
    world.items.gold.limit = 3
    world.db.store["player:char:one"] = { id = "player:char:one", items = json.encode({ gold = 10, wood = 30 }), accounts = {}, weapons = {} }
    world.players[1].max = 23
    fire(1, "visit", false, 1)
    local n = opened(1).n
    fire(1, "action", "take", "items", "gold", 5, n)
    eq(told(1), "player_limit")
    fire(1, "action", "take", "items", "gold", 5, n, true)
    eq({ told(1), world.players[1].items.gold }, { "part_moved", 3 })
    fire(1, "action", "take", "items", "wood", 5, n)
    eq(told(1), "player_full")
    fire(1, "action", "take", "items", "wood", 30, n, true)
    eq({ world.players[1].items.wood, Vault.store:peek("player:char:one").items.wood }, { 4, 26 })
end)

test("everything_moves_that_fits_and_the_rest_is_named", function()
    start()
    hold(1, "bread", 5)
    hold(1, "stone", 30)
    hold(1, "gold", 4)
    fire(1, "visit", false, 1)
    local n, updates, flushes = opened(1).n, count("update"), world.flushes
    fire(1, "all", "put", { { 1, "bread" }, { 1, "stone" }, { 1, "gold" }, { 1, "bread" } }, n)
    eq({ world.players[1].items.bread, world.players[1].items.stone, world.players[1].items.gold }, { 0, 15, 4 })
    eq({ last("stayed")[4], last("stayed")[5] }, { { { "items", "stone" }, { "items", "gold" } }, 2 })
    eq({ count("update") - updates, world.flushes - flushes }, { 1, 1 })
    eq(world.logs[#world.logs], { "Vault put", "Player1 [1] put bread x5, stone x15 into player:char:one" })
    fire(1, "all", "take", { { 1, "bread" }, { 1, "stone" } }, n)
    eq({ world.players[1].items.bread, world.players[1].items.stone }, { 5, 30 })
    fire(1, "all", "take", { { 1, "bread" } }, n)
    eq(told(1), "none_moved")
    fire(1, "all", "take", { { 7, "bread" } }, n)
    fire(1, "all", "take", "bread", n)
    eq(world.errors, {})
end)

test("two_vaults_stand_side_by_side_and_things_go_between_them", function()
    start()
    local box = family(1)
    fire(1, "look")
    fire(1, "pick", 1, 2)
    local mine = opened(1)
    eq({ mine.id, mine.info.s, last("closed") }, { "player:char:one", 2 })
    hold(1, "bread", 30)
    fire(1, "action", "put", "items", "bread", 30, box.n)
    fire(1, "action", "pass", "items", "bread", 25, box.n, nil, mine.n)
    eq(told(1), "storage_full")
    fire(1, "action", "pass", "items", "bread", 25, box.n, true, mine.n)
    eq({ Vault.store:peek(box.id).items.bread, Vault.store:peek(mine.id).items.bread }, { 10, 20 })
    fire(1, "all", "pass", { { 1, "bread" } }, mine.n, box.n)
    eq({ Vault.store:peek(box.id).items.bread, Vault.store:peek(mine.id).items.bread }, { 30, nil })
    fire(1, "action", "pass", "items", "bread", 1, box.n, nil, box.n)
    fire(1, "action", "pass", "items", "bread", 1, box.n, nil, 999)
    eq(Vault.store:peek(box.id).items.bread, 30)
    fire(1, "close", box.n)
    eq(last("gone")[3], box.n)
    hold(1, "stone", 1)
    fire(1, "action", "put", "items", "stone", 1)
    eq(Vault.store:peek(mine.id).items.stone, 1)
end)

test("the_same_vault_does_not_open_twice_and_two_can_be_turned_off", function()
    start()
    local box = family(1)
    fire(1, "look")
    eq({ last("list")[3][1].n, last("list")[3][2].n }, { nil, box.n }, "the list marks the open one")
    local n = count("opened")
    fire(1, "pick", 2, 2)
    eq(count("opened"), n)
    start(function()
        Config.Points[1].two = false
    end)
    family(1)
    fire(1, "look")
    n = count("opened")
    fire(1, "pick", 1, 2)
    eq({ count("opened"), last("list")[5] }, { n })
end)

test("walking_away_closes_both", function()
    start()
    family(1)
    fire(1, "look")
    fire(1, "pick", 1, 2)
    world.coords[1] = vector3(0.0, 0.0, 0.0)
    world.handlers[Config.EventRoute.setJob](1)
    eq({ count("gone"), count("closed"), Vault.sessions[1] }, { 1, 1 })
end)

test("history_says_who_took_what_and_can_be_narrowed", function()
    start()
    local box = family(1)
    fire(1, "manage", box.n, "share", 2, 7)
    fire(2, "visit", false, 1)
    fire(2, "pick", 2, 1)
    hold(1, "bread", 9)
    fire(1, "action", "put", "items", "bread", 4, box.n)
    fire(1, "action", "put", "items", "bread", 5, box.n)
    fire(2, "action", "take", "items", "bread", 3, opened(2).n)
    fire(2, "manage", opened(2).n, "history", 0)
    local page = last("history", 2)
    eq({ #page[4], page[4][1][4], page[4][1][6], page[4][1][7], page[4][2][7] }, { 2, 2, "bread", 3, 9 })
    eq(page[5], { { 1, "Player2" }, { 2, "Player1" } })
    fire(2, "manage", opened(2).n, "history", 0, 2)
    eq({ #last("history")[4], last("history")[4][1][3] }, { 1, 2 })
    fire(2, "manage", opened(2).n, "history", 0, nil, 2)
    eq(last("history")[4][1][3], 1)
    fire(2, "manage", opened(2).n, "history", 0, 77)
    fire(2, "manage", opened(2).n, "history", -1)
    for _, sent in ipairs(world.sent) do
        for _, value in ipairs(sent[1] == "raven_vault:history" and sent[5] or sent[1] == "raven_vault:people" and sent[4] or {}) do
            eq(tostring(value[2]):find("char:"), nil)
        end
    end
end)

test("history_is_for_the_grades_of_the_config_and_can_be_off", function()
    start()
    world.players[1].job = { name = "police", grade = 1 }
    fire(1, "open", "police", 1)
    fire(1, "manage", opened(1).n, "history", 0)
    eq(told(1), "not_yours")
    start(function()
        Config.Vaults.family.history = false
    end)
    local box = family(1)
    hold(1, "bread", 1)
    fire(1, "action", "put", "items", "bread", 1, box.n)
    History.flush()
    eq({ opened(1).info.r, #world.db.history }, { 27, 0 })
end)

test("old_history_goes_and_the_rest_stays", function()
    start()
    world.db.history = { { n = 1, at = os.time() - 86400 * 20 }, { n = 2, at = os.time() } }
    History.clean()
    eq({ #world.db.history, world.db.history[1].n }, { 1, 2 })
end)

test("only_an_empty_vault_can_be_deleted", function()
    start()
    local box = family(1)
    fire(1, "manage", box.n, "share", 2)
    fire(2, "visit", false, 1)
    fire(2, "pick", 2, 1)
    hold(1, "bread", 1)
    fire(1, "action", "put", "items", "bread", 1, box.n)
    fire(1, "manage", box.n, "delete")
    eq(told(1), "not_empty")
    fire(1, "action", "take", "items", "bread", 1, box.n)
    Config.Hooks.WillDelete = function()
        hold(2, "stone", 1)
        fire(2, "action", "put", "items", "stone", 1, opened(2).n)
    end
    fire(1, "manage", box.n, "delete")
    eq({ told(1), Vault.store:peek(box.id).items.stone }, { "not_empty", 1 })
    Config.Hooks.WillDelete = nil
    fire(1, "action", "take", "items", "stone", 1, box.n)
    Registry.flush()
    fire(1, "manage", box.n, "delete")
    Registry.flush()
    eq({ told(1), last("closed", 2) ~= nil, world.db.owned[box.id], world.db.store[box.id] }, { "deleted", true })
    fire(1, "visit", false, 1)
    eq(opened(1).id, "player:char:one")
end)

test("everything_is_there_again_after_a_restart", function()
    start()
    local box = family(1, "Home")
    fire(1, "manage", box.n, "share", 2, 3)
    hold(1, "bread", 4)
    fire(1, "action", "put", "items", "bread", 4, box.n)
    world.api.flush()
    boot()
    fire(2, "visit", false, 1)
    eq(last("list", 2)[3][2], { k = "family", m = "Home", l = 0, o = "Player1", u = 4, z = 1 })
    fire(2, "pick", 2, 1)
    fire(2, "action", "take", "items", "bread", 4, opened(2).n)
    eq(world.players[2].items.bread, 4)
end)

test("without_the_database_nothing_opens_is_paid_or_gets_lost", function()
    start()
    world.db.down = true
    world.players[1].money.money = 1000
    hold(1, "wood", 5)
    fire(1, "visit", false, 1)
    eq({ told(1), last("list"), last("opened") }, { "unavailable" })
    eq(world.api.personalIds("char:one"), nil)
    world.db.down = false
    fire(1, "visit", false, 1)
    local box = family(1, "Home")
    fire(1, "manage", box.n, "share", 2)
    hold(1, "bread", 3)
    fire(1, "action", "put", "items", "bread", 3, box.n)
    world.db.down = true
    world.api.flush()
    eq(world.db.owned[box.id], nil)
    fire(1, "manage", box.n, "history", 0)
    eq(told(1), "unavailable")
    world.db.down = false
    world.api.flush()
    eq({ world.db.owned[box.id].name, world.db.members[box.id]["char:two"][1], json.decode(world.db.store[box.id].items).bread, #world.db.history }, { "Home", "Player2", 3, 1 })
end)

test("a_member_taken_out_while_the_database_is_away_stays_out", function()
    start()
    local box = family(1)
    fire(1, "manage", box.n, "share", 2)
    world.api.flush()
    world.db.down = true
    fire(1, "manage", box.n, "remove", 1)
    world.api.flush()
    world.db.down = false
    world.api.flush()
    eq(world.db.members[box.id]["char:two"], nil)
end)

test("one_row_the_database_refuses_keeps_no_other_from_being_saved", function()
    start()
    local ids = {}
    for i = 1, 3 do
        ids[i] = world.api.createVault("family", "char:" .. i, "Box " .. i)
        world.api.addMember(ids[i], "char:four", "Four")
    end
    world.db.refuses = function(row) return row[1] == ids[2] end
    world.api.flush()
    eq({ world.db.owned[ids[1]] ~= nil, world.db.owned[ids[2]], world.db.owned[ids[3]] ~= nil }, { true, nil, true })
    eq({ world.db.members[ids[1]] ~= nil, world.db.members[ids[2]], world.db.members[ids[3]] ~= nil }, { true, nil, true })
    local late = world.api.createVault("family", "char:late", "Late")
    world.api.flush()
    world.api.flush()
    eq(world.db.owned[late] ~= nil, true)
    world.db.refuses = nil
    world.api.flush()
    eq({ world.db.owned[ids[2]].name, world.db.members[ids[2]]["char:four"][1] }, { "Box 2", "Four" })
end)

test("a_long_name_of_a_person_is_cut_where_the_column_ends", function()
    start()
    world.players[1].getName = function() return ("ก"):rep(120) end
    local box = family(1)
    hold(1, "bread", 1)
    fire(1, "action", "put", "items", "bread", 1, box.n)
    world.api.flush()
    eq({ utf8.len(world.db.owned[box.id].owner_name), utf8.len(world.db.history[1].name) }, { 80, 80 })
    eq({ OwnedRules.clip("Mali"), OwnedRules.clip("a\xffb"), OwnedRules.clip(nil) }, { "Mali", "a?b" })
end)

test("a_line_the_database_refuses_leaves_the_others", function()
    start()
    local box = family(1)
    for _, name in ipairs({ "bread", "stone", "gold" }) do
        hold(1, name, 1)
        fire(1, "action", "put", "items", name, 1, box.n)
    end
    world.db.refuses = function(row) return row[7] == "stone" end
    eq(History.flush(), true)
    eq({ #world.db.history, world.db.history[1].item, world.db.history[2].item }, { 2, "bread", "gold" })
end)

test("a_stop_sends_everything_without_waiting_for_an_answer", function()
    start()
    local ids = {}
    for i = 1, 150 do
        ids[i] = world.api.createVault("family", "char:" .. i, "Box")
        world.api.addMember(ids[i], "char:four", "Four")
    end
    local gone = world.api.createVault("family", "char:gone", "Gone")
    Registry.delete(Registry.get(gone))
    for i = 1, 150 do
        History.add(ids[i], "char:four", "Four", "put", "items", "bread", 1)
    end
    world.db.waits, world.db.calls = true, 0
    world.handlers.onResourceStop("raven_vault")
    eq(world.db.calls, 2 + 2 + 1 + 2)
end)

test("a_vault_that_does_not_open_after_it_was_created_is_in_the_list", function()
    start()
    fire(1, "visit", false, 1)
    local lists = count("list")
    Config.Hooks.CanOpen = function() return false end
    fire(1, "create", "family", "Home", 1)
    eq({ count("list") - lists, last("list")[3][2].m }, { 1, "Home" })
end)

test("without_a_limit_a_player_still_sees_every_vault_they_have", function()
    start(function()
        Config.Vaults.family.create.most = nil
    end)
    for i = 1, 99 do
        world.api.createVault("family", "char:one", "Box " .. i)
    end
    fire(1, "visit", false, 1)
    eq(#last("list")[3], 100)
    fire(1, "create", "family", "The last", 1)
    fire(1, "create", "family", "One more", 1)
    eq({ told(1), #world.api.vaultsOf("char:one", "family") }, { "too_many", 100 })
end)

test("only_so_many_weapons_go_with_one_press", function()
    start(function()
        Config.Vaults.personal.capacity = nil
    end)
    local box = family(1)
    fire(1, "look")
    fire(1, "pick", 1, 2)
    local mine = opened(1)
    for _ = 1, 130 do
        Vault.store:add(box.id, "weapon", "WEAPON_BAT", 1, { ammo = 0 })
    end
    fire(1, "all", "pass", { { 3, "WEAPON_BAT" } }, box.n, mine.n)
    eq({ #Vault.store:peek(box.id).weapons.WEAPON_BAT, #Vault.store:peek(mine.id).weapons.WEAPON_BAT }, { 30, 100 })
    eq({ last("stayed")[4], last("stayed")[5] }, { { { "weapon", "WEAPON_BAT" } }, 1 })
    History.flush()
    eq({ #world.db.history, world.db.history[1].amount }, { 2, 100 })
end)

test("asking_whether_something_fits_reads_the_database_once", function()
    start()
    world.api.fits("player:char:nobody", "items", "bread", 1)
    local calls = world.db.calls
    for _ = 1, 5 do
        eq(world.api.fits("player:char:nobody", "items", "bread", 1), true)
        eq(world.api.fits("plain:char:one", "items", "bread", 1, "plain"), true)
    end
    eq(world.db.calls - calls, 1, "the contents of the second vault")
end)

test("a_deleted_vault_loses_its_history", function()
    start()
    local box = family(1)
    hold(1, "bread", 1)
    fire(1, "action", "put", "items", "bread", 1, box.n)
    fire(1, "action", "take", "items", "bread", 1, box.n)
    History.flush()
    eq(#world.db.history, 2)
    threads()
    fire(1, "manage", box.n, "delete")
    for _, fn in ipairs(threads()) do
        fn()
    end
    eq({ #world.db.history, world.db.owned[box.id] }, { 0 })
end)

test("a_new_identifier_takes_created_vaults_and_memberships_along", function()
    start()
    local box = family(1, "Home")
    local theirs = world.api.createVault("family", "char:three", "Theirs")
    world.api.addMember(theirs, "char:one", "Player1", 3)
    world.api.flush()
    eq(world.api.moveOwner("char:one", "char:new"), 2)
    eq(why(last("closed", 1)[3]), "no_access")
    world.api.flush()
    eq({ world.db.owned[box.id].owner, world.db.members[theirs]["char:new"], world.db.members[theirs]["char:one"] }, { "char:new", { "Player1", 3 } })
    eq({ #world.api.vaultsOf("char:one", "family"), #world.api.vaultsOf("char:new", "family") }, { 0, 2 })
    eq({ world.api.moveOwner("char:one", "char:one"), world.api.moveOwner("", "char:new"), world.api.moveOwner(nil, 5) }, { false, false, false })
end)

test("an_old_locale_file_shows_texts_and_not_keys", function()
    start(function()
        Config.Locale = { too_far = "Trop loin" }
        load_module("raven_vault/shared/domain/texts.lua")
    end)
    eq({ Config.Locale.created, Config.Locale.too_far, Config.Locale.storage_slots }, { "%s is yours now", "Trop loin" })
end)

test("leaving_the_server_closes_and_keeps_everything", function()
    start()
    local box = family(1)
    hold(1, "bread", 2)
    fire(1, "action", "put", "items", "bread", 2, box.n)
    source = 1
    world.handlers.playerDropped()
    world.players[1] = nil
    eq({ Vault.sessions[1], Vault.store:viewerCount(box.id) }, { nil, 0 })
    fire(1, "action", "take", "items", "bread", 2, box.n)
    eq(Vault.store:peek(box.id).items.bread, 2)
end)

test("leaving_while_a_hook_waits_creates_nothing", function()
    start()
    fire(1, "visit", false, 1)
    Config.Hooks.WillCreate = function()
        world.players[1] = nil
    end
    fire(1, "create", "family", nil, 1)
    eq(#world.api.vaultsOf("char:one"), 0)
end)

test("staff_look_into_a_created_vault_and_show_as_staff", function()
    start()
    local box = family(1)
    world.players[3].admin = true
    world.command(world.players[3], { playerId = world.players[1], vault = "family", number = "1" })
    eq({ opened(3).id, opened(3).info.r }, { box.id, 23 })
    hold(3, "bread", 1)
    fire(3, "action", "put", "items", "bread", 1, opened(3).n)
    fire(3, "manage", opened(3).n, "rename", "Ours now")
    eq(told(3), "not_yours")
    fire(1, "manage", box.n, "history", 0)
    eq(last("history", 1)[5], { { 1, "" } })
    world.command(world.players[3], { playerId = world.players[1], vault = "family", number = "2" })
    eq(told(3), "nothing_here")
end)

test("a_vault_without_the_new_options_keeps_nothing_and_works_as_before", function()
    start()
    eq(world.api.openVault(1, "plain"), true)
    hold(1, "bread", 9)
    fire(1, "action", "put", "items", "bread", 6)
    eq(told(1), "storage_full")
    fire(1, "action", "put", "items", "bread", 5)
    Registry.flush()
    eq({ opened(1).id, next(world.db.owned), world.api.personalId("char:one", "plain") }, { "plain:char:one", nil, "plain:char:one" })
    fire(1, "manage", opened(1).n, "rename", "Mine")
    eq(told(1), "not_yours")
    eq(world.api.openVault(2, "plain", "plain:char:one"), false)
end)

test("an_old_database_file_leaves_the_new_parts_off", function()
    start()
    Config.DatabaseOwnedCreate = nil
    local create = Config.DatabaseOwnedCreate
    eq(create, nil)
    load_module("raven_vault/server/registry.lua")
    eq({ Registry.on, Registry.load("char:one"), Registry.prepare() }, { false, true, true })
end)

test("other_scripts_can_do_it_all_too", function()
    start()
    local id = world.api.createVault("family", "char:one", "Clan")
    eq(world.api.addMember(id, "char:two", "Player2"), true)
    eq({ world.api.addMember(id, "char:one"), world.api.addMember("nothing", "char:two"), world.api.setLevel(id, 1) }, { false, false, false })
    local info = world.api.vaultInfo(id)
    eq({ info.owner, info.name, info.members[1].rights, info.vault }, { "char:one", "Clan", 3, "family" })
    eq(world.api.openVault(2, "family", id), true)
    eq(world.api.removeMember(id, "char:two"), true)
    eq(last("closed", 2) ~= nil, true)
    eq({ world.api.createVault("plain", "char:one"), world.api.createVault("family") }, {})
    eq(world.api.getStorageId(1, "family"), nil)
    eq(world.api.personalId("char:one", "family"), nil)
end)

local function asking()
    Config.Vaults.family.share.ask = nil
end

local function onlyOne()
    Config.Vaults.family.perPlayer = 1
    Config.Vaults.family.create.most = 3
end

test("someone_who_is_asked_gets_in_only_after_saying_yes", function()
    start(asking)
    local box = family(1, "Home")
    fire(1, "manage", box.n, "share", 2)
    eq({ told(1), last("invited", 2) }, { "invite_sent", { "raven_vault:invited", 2, "family", "Player1", "Home" } })
    eq(next(Registry.get(box.id).members), nil)
    fire(1, "manage", box.n, "share", 2)
    eq(told(1), "invite_waits")
    fire(3, "accept")
    eq(next(Registry.get(box.id).members), nil)
    fire(2, "accept")
    eq({ told(1), told(2), Registry.get(box.id).members["char:two"].rights }, { "member_added", "joined", 3 })
    fire(1, "manage", box.n, "share", 3)
    world.time = world.time + 20000
    fire(3, "accept")
    eq(Registry.get(box.id).members["char:three"], nil)
end)

test("an_invitation_is_worth_nothing_once_the_one_who_asked_may_not_any_more", function()
    start(asking)
    local box = family(1)
    fire(1, "manage", box.n, "share", 2)
    world.players[1] = nil
    fire(2, "accept")
    eq({ told(2), next(Registry.get(box.id).members) }, { "invite_gone" })

    start(function() asking() onlyOne() end)
    box = family(1)
    fire(1, "manage", box.n, "share", 2)
    family(2)
    fire(2, "accept")
    eq({ told(2), next(Registry.get(box.id).members) }, { "join_limit" })
end)

test("one_family_vault_per_person_counts_the_one_they_joined", function()
    start(onlyOne)
    local box = family(1)
    fire(1, "manage", box.n, "share", 2)
    fire(2, "visit", false, 1)
    eq(last("list", 2)[4][2], { k = "family", c = 0, j = 1 })
    fire(2, "create", "family", nil, 1)
    eq(told(2), "too_many")
    local other = family(3)
    fire(3, "manage", other.n, "share", 2)
    eq(told(3), "member_limit")
    fire(3, "manage", other.n, "share", 1)
    eq(told(3), "member_limit")
    fire(1, "manage", box.n, "remove", 1)
    fire(3, "manage", other.n, "share", 2)
    eq(told(3), "member_added")
    fire(1, "visit", false, 1)
    fire(1, "create", "family", nil, 1)
    eq(told(1), "too_many")
end)

test("how_many_vaults_of_others_someone_is_in_has_a_limit_of_its_own", function()
    start(function() Config.Vaults.family.share.joins = 1 end)
    local one, three = family(1), family(3)
    fire(1, "manage", one.n, "share", 2)
    fire(3, "manage", three.n, "share", 2)
    eq(told(3), "member_limit")
    eq(family(2).key, "family")
end)

local function busy(users)
    return function() Config.Vaults.police.users = users end
end

local function officers()
    for id = 1, 3 do
        world.players[id].job = { name = "police", grade = 3 }
    end
end

test("only_as_many_as_the_config_says_use_a_vault_at_once", function()
    start(busy(1))
    officers()
    fire(1, "open", "police", 1)
    eq(opened(1).key, "police")
    fire(2, "open", "police", 1)
    eq({ opened(2), told(2) }, { nil, "in_use" })
    fire(2, "visit", false, 1)
    eq({ last("list", 2)[3][2].k, last("list", 2)[3][2].b }, { "police", true })
    fire(1, "open", "police", 1)
    eq(count("opened"), 2, "the one who has it opens it again")
    fire(1, "close")
    fire(2, "open", "police", 1)
    eq(opened(2).key, "police")
end)

test("two_who_open_at_the_same_moment_do_not_both_get_the_last_place", function()
    start(busy(1))
    officers()
    Config.Hooks.CanOpen = function(id)
        if id == 1 then
            Config.Hooks.CanOpen = nil
            fire(2, "open", "police", 1)
        end
        return true
    end
    fire(1, "open", "police", 1)
    eq({ opened(1), opened(2).key, told(1) }, { nil, "police", "in_use" })
end)

test("a_craft_counts_as_using_the_vault", function()
    start(busy(1))
    officers()
    local id = "society:police"
    eq(world.api.holdVault(1, "police", id), true)
    fire(2, "open", "police", 1)
    eq({ opened(2), told(2) }, { nil, "in_use" })
    eq({ world.api.holdVault(2, "police", id), world.api.canTake(2, "police") }, { false })
    fire(1, "open", "police", 1)
    eq(opened(1).key, "police", "the same player counts once")
    fire(1, "action", "put", "items", "bread", 1, opened(1).n)
    fire(1, "close")
    world.api.releaseVault(1, id)
    fire(2, "open", "police", 1)
    eq(opened(2).key, "police")
    eq(world.api.holdVault(1, "police", id), false)
    eq(world.api.takeFor(1, "police", id, "items", "bread", 1), false)
end)

test("a_craft_lets_go_when_the_player_or_the_script_is_gone", function()
    for _, gone in ipairs({
        function() source = 1 world.handlers.playerDropped() end,
        function() world.handlers.onResourceStop("other_script") end,
    }) do
        start(busy(1))
        officers()
        eq(world.api.holdVault(1, "police", "society:police"), true)
        gone()
        eq(world.api.holdVault(2, "police", "society:police"), true)
    end
end)

test("crafting_can_be_left_out_of_the_limit_and_without_one_everybody_uses_it", function()
    for _, users in ipairs({ { most = 1, crafting = false }, false }) do
        start(busy(users))
        officers()
        fire(1, "open", "police", 1)
        eq({ world.api.holdVault(2, "police", "society:police"), world.api.holdVault(3, "police", "society:police") }, { true, true })
    end
    fire(2, "open", "police", 1)
    eq(opened(2).key, "police")
end)

test("a_vault_nobody_does_anything_with_closes", function()
    start(busy({ most = 1, idle = 60 }))
    officers()
    hold(1, "bread", 5)
    local loops, wait = {}, Wait
    for i, fn in ipairs(threads()) do
        loops[i] = coroutine.create(fn)
    end
    local function second()
        Wait = coroutine.yield
        for _, co in ipairs(loops) do
            if coroutine.status(co) == "suspended" then
                assert(coroutine.resume(co))
            end
        end
        Wait = wait
    end
    second()
    fire(1, "open", "police", 1)
    world.time = world.time + 50000
    fire(1, "action", "put", "items", "bread", 1, opened(1).n)
    world.time = world.time + 50000
    second()
    eq(last("closed", 1), nil)
    world.time = world.time + 10000
    second()
    eq(why(last("closed", 1)[3]), "idle_closed")
end)

test("with_everything_off_a_created_vault_still_opens", function()
    start()
    local box = family(1, "Home")
    fire(1, "manage", box.n, "share", 2)
    fire(1, "close")
    world.api.flush()
    boot(function()
        Config.Features = { create = false, share = false, levels = false, names = false, craft = false, delete = false, users = false }
    end)
    eq(world.errors, {})
    fire(1, "visit", false, 1)
    eq({ last("list", 1)[3][2].m, last("list", 1)[4] }, { "Home", {} })
    fire(1, "pick", 2, 1)
    local n = opened(1).n
    eq(opened(1).id, box.id)
    for _, call in ipairs({ { "share", 3 }, { "rename", "Mine" }, { "delete" }, { "upgrade", 0 } }) do
        fire(1, "manage", n, table.unpack(call))
        eq(told(1), "not_yours", call[1])
    end
    fire(1, "create", "family", nil, 1)
    fire(2, "visit", false, 1)
    eq({ opened(2).id, world.api.usableVaults(1, "family") }, { "player:char:two", {} })
end)

test("moving_a_vault_takes_its_level_and_owner_along", function()
    start()
    world.players[1].money.money = 50
    fire(1, "visit", false, 1)
    fire(1, "manage", opened(1).n, "upgrade", 0)
    fire(1, "close")
    world.api.flush()
    world.api.moveVault("player:char:one", "player:char:new")
    eq({ world.db.owned["player:char:new"].owner, world.db.owned["player:char:new"].level }, { "char:new", 1 })
    eq(Registry.get("player:char:new").level, 1)
end)

test("what_nobody_needs_is_let_go_and_read_again", function()
    start()
    local box = family(1, "Home")
    fire(1, "close")
    world.api.flush()
    Registry.evict(function() return false end, function() return false end)
    eq(Registry.get(box.id), nil)
    fire(1, "visit", false, 1)
    eq(last("list", 1)[3][2].m, "Home")
end)

local FULL <const> = { "put", "take", "craft", "history" }

--@ One gang with two members, and a second one with one
local function gangs(tweak)
    start(tweak)
    world.gangs = {
        [5] = { name = "Hawks", level = 0, people = { ["char:one"] = FULL, ["char:two"] = { "put" } } },
        [8] = { name = "Moths", level = 0, people = { ["char:three"] = FULL } },
    }
end

local function gangVault(id)
    fire(id, "visit", false, 1)
    local list = last("list", id)
    for i, row in ipairs(list and list[3] or {}) do
        if row.k == "gang" then
            fire(id, "pick", i, 1)
        end
    end
    local now = opened(id)
    return now and now.key == "gang" and now or nil
end

test("members_of_a_group_open_the_same_vault_and_others_do_not", function()
    gangs()
    hold(1, "bread", 4)
    local one = gangVault(1)
    eq({ one.id, one.info.m, one.info.r }, { "gang:gang:5", "Hawks", 23 })
    fire(1, "action", "put", "items", "bread", 3, one.n)
    local two = gangVault(2)
    eq({ two.id, two.info.r, two.count }, { "gang:gang:5", 1, "3 / 10" })
    eq({ gangVault(3).id, gangVault(4) }, { "gang:gang:8", nil })
    eq({ world.api.openVault(4, "gang"), world.api.openVault(3, "gang", "gang:gang:5"), world.api.openVault(3, "gang") }, { false, false, true })
    eq({ next(world.db.owned), world.api.getVault("gang:gang:5").items.bread }, { nil, 3 })
end)

test("the_rights_of_a_group_count_for_every_move_and_end_at_once", function()
    gangs()
    world.api.addItem("gang:gang:5", "items", "bread", 5)
    local two = gangVault(2)
    fire(2, "action", "take", "items", "bread", 1, two.n)
    eq({ told(2), world.players[2].items.bread }, { "not_allowed", nil })
    world.gangs[5].people["char:two"] = { "take" }
    fire(2, "action", "take", "items", "bread", 1, two.n)
    eq(world.players[2].items.bread, 1)
    world.gangs[5].people["char:two"] = nil
    fire(2, "action", "take", "items", "bread", 1, two.n)
    eq({ world.players[2].items.bread, why(last("closed", 2)[3]) }, { 1, "no_access" })
end)

test("nobody_runs_the_vault_of_a_group", function()
    gangs()
    world.gangs[5].people["char:one"] = { "put", "take", "manage", "nonsense" }
    local one = gangVault(1)
    eq(one.info.r, 3)
    for _, call in ipairs({ { "upgrade", 0 }, { "rename", "Mine" }, { "delete" } }) do
        fire(1, "manage", one.n, table.unpack(call))
        eq(told(1), "not_yours", call[1])
    end
end)

test("the_group_says_how_big_its_vault_is", function()
    gangs()
    hold(1, "bread", 100)
    local one = gangVault(1)
    fire(1, "action", "put", "items", "bread", 11, one.n)
    eq({ told(1), one.info.l }, { "storage_full", 0 })
    world.gangs[5].level = 1
    fire(1, "action", "put", "items", "bread", 11, one.n)
    eq(world.api.getVault(one.id).items.bread, 11)
    world.gangs[5].level = 99
    eq(world.api.groupVaults("gang:5")[1].capacity, 30)
    world.gangs[5].level = "wrong"
    eq(world.api.groupVaults("gang:5")[1].capacity, 10)
end)

test("an_open_vault_hears_of_a_new_size", function()
    gangs()
    gangVault(1)
    world.gangs[5].level = 1
    world.handlers[Config.EventRoute.setJob](1)
    eq({ last("info", 1)[4].l, last("info", 1)[4].r }, { 1, 23 })
    local before = count("info")
    world.handlers[Config.EventRoute.setJob](1)
    eq(count("info"), before)
end)

test("a_limit_of_a_day_stops_what_is_taken_by_hand", function()
    gangs()
    world.api.addItem("gang:gang:5", "items", "bread", 9)
    world.api.addItem("gang:gang:5", "weapon", "WEAPON_BAT", 1)
    world.gangs[5].left = { bread = 3, WEAPON_BAT = 0 }
    local one = gangVault(1)
    fire(1, "action", "take", "items", "bread", 5, one.n)
    eq({ world.players[1].items.bread, told(1), world.gangs[5].took }, { 3, "day_part", { { "char:one", "gang", "items", "bread", 3 } } })
    world.gangs[5].left.bread = 0
    fire(1, "action", "take", "items", "bread", 1, one.n)
    eq({ world.players[1].items.bread, told(1) }, { 3, "day_limit" })
    fire(1, "all", "take", { { 1, "bread" }, { 3, "weapon_bat" } }, one.n)
    eq({ world.players[1].items.bread, world.players[1].weapons.WEAPON_BAT, #world.gangs[5].took }, { 3, nil, 1 })
    world.gangs[5].left = nil
    fire(1, "action", "take", "weapon", "WEAPON_BAT", 1, one.n)
    eq({ world.players[1].weapons.WEAPON_BAT ~= nil, world.gangs[5].took[2] }, { true, { "char:one", "gang", "weapon", "WEAPON_BAT", 1 } })
end)

test("a_move_into_another_vault_counts_for_the_limit_too", function()
    gangs()
    world.api.addItem("gang:gang:5", "items", "bread", 9)
    world.gangs[5].left = { bread = 2 }
    fire(1, "visit", false, 1)
    fire(1, "pick", 1, 1)
    local bag = opened(1)
    fire(1, "pick", 2, 2)
    local box = opened(1)
    eq({ bag.key, box.key }, { "personal", "gang" })
    fire(1, "action", "pass", "items", "bread", 5, box.n, nil, bag.n)
    eq({ world.api.getVault(bag.id).items.bread, world.gangs[5].took[1][5] }, { 2, 2 })
end)

test("a_limit_that_does_not_answer_lets_nothing_out", function()
    gangs()
    world.api.addItem("gang:gang:5", "items", "bread", 9)
    local one = gangVault(1)
    world.gangs[5].left = "broken"
    fire(1, "action", "take", "items", "bread", 5, one.n)
    eq(world.players[1].items.bread, nil)
end)

test("bound_things_stay_out_of_the_vault_of_a_group", function()
    gangs()
    world.bound = "gold"
    hold(1, "gold", 1)
    local one = gangVault(1)
    fire(1, "action", "put", "items", "gold", 1, one.n)
    eq(told(1), "bound")
end)

test("a_craft_uses_the_vault_of_a_group_with_the_right_for_it", function()
    gangs()
    world.api.addItem("gang:gang:5", "items", "wood", 1)
    eq({ world.api.usableVaults(1, "gang"), world.api.usableVaults(2, "gang") }, { { { id = "gang:gang:5", label = "Hawks" } }, {} })
    eq({ world.api.canTake(1, "gang"), world.api.canTake(2, "gang") }, { "gang:gang:5", nil })
    world.gangs[5].left = { wood = 0 }
    eq({ world.api.takeFor(2, "gang", "gang:gang:5", "items", "wood", 1), world.api.takeFor(3, "gang", "gang:gang:5", "items", "wood", 1) }, { false, false })
    eq(world.api.takeFor(1, "gang", "gang:gang:5", "items", "wood", 1), true)
end)

test("a_group_that_is_gone_leaves_no_vault_behind", function()
    gangs()
    eq({ world.api.groupVaults("gang:5")[1].empty, world.api.groupKinds().gang.label }, { true, "Gang vault" })
    hold(1, "bread", 4)
    local one = gangVault(1)
    fire(1, "action", "put", "items", "bread", 4, one.n)
    local row = world.api.groupVaults("gang:5")[1]
    eq({ row.id, row.key, row.used, row.empty }, { "gang:gang:5", "gang", 4, false })
    world.api.flush()
    eq({ #world.db.history, world.db.store["gang:gang:5"] ~= nil }, { 1, true })
    threads()
    eq(world.api.dropGroup("gang:5"), true)
    eq({ last("closed", 1) ~= nil, world.db.store["gang:gang:5"], world.api.groupVaults("gang:5")[1].empty }, { true, nil, true })
    for _, thread in ipairs(threads()) do
        thread()
    end
    eq({ #world.db.history, world.api.dropGroup(nil), world.api.dropGroup("") }, { 0, false, false })
end)

test("a_group_whose_vault_can_not_be_read_keeps_it", function()
    gangs()
    world.db.down = true
    eq({ world.api.groupVaults("gang:5"), world.api.dropGroup("gang:5") }, { nil, false })
end)

test("staff_look_into_the_vault_of_a_group", function()
    gangs()
    world.players[4].admin = true
    world.command(world.players[4], { playerId = world.players[1], vault = "gang" })
    local four = opened(4)
    eq({ four.id, last("opened", 4)[8] }, { "gang:gang:5", "Gang vault - Hawks" })
    world.api.addItem("gang:gang:5", "items", "bread", 2)
    world.gangs[5].left = { bread = 0 }
    fire(4, "action", "take", "items", "bread", 2, four.n)
    eq(world.players[4].items.bread, 2)
end)

test("the_vault_of_a_group_leaves_out_what_does_not_go_with_it", function()
    gangs(function()
        Config.Vaults.gang.create, Config.Vaults.gang.share = { most = 1 }, { most = 2 }
        Config.Vaults.police.group = true
    end)
    eq(#world.errors, 3)
    eq({ gangVault(1).id, world.api.createVault("gang", "char:one") }, { "gang:gang:5", nil })
end)

test("without_a_script_for_groups_there_is_no_vault_of_a_group", function()
    gangs(function()
        Config.Vaults.personal.create = nil
    end)
    local state = GetResourceState
    GetResourceState = function(name) return name == "raven_gangsystem" and "missing" or "started" end
    eq({ gangVault(1), world.api.openVault(1, "gang"), world.api.usableVaults(1, "gang") }, { nil, false, {} })
    GetResourceState = state
end)
