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
function GetCurrentResourceName() return "raven_trunk" end
function GetInvokingResource() return "raven_garage" end
function CreateThread() end
function Wait() end
function AddEventHandler(name, fn) world.handlers[name] = fn end
function RegisterNetEvent(name, fn) world.handlers[name] = fn or world.handlers[name] end
function TriggerEvent(name, ...) world.events[#world.events + 1] = { name, ... } end
function TriggerClientEvent(name, target, ...) world.sent[#world.sent + 1] = { name, target, ... } end
function GetResourceState(name) return world.running[name] and "started" or "missing" end
function GetPlayerPed(id) return world.peds[id] or 0 end
function DoesEntityExist(entity) return world.entities[entity] ~= nil end
function GetEntityHealth(entity) return world.entities[entity].health or 200 end
function GetEntityCoords(entity) return world.entities[entity].coords end
function NetworkGetEntityFromNetworkId(netId) return world.net[netId] or 0 end
function GetEntityType(entity) return world.entities[entity].type or 2 end
function GetVehiclePedIsIn(ped) return world.entities[ped].vehicle or 0 end
function GetEntityRoutingBucket(entity) return world.entities[entity].bucket or 0 end
function GetPlayerRoutingBucket() return 0 end
function GetVehicleNumberPlateText(entity) return world.entities[entity].plate end
function GetEntityModel(entity) return world.entities[entity].model or 1 end
function GetVehicleType(entity) return world.entities[entity].vtype or "automobile" end
function GetVehicleDoorLockStatus(entity) return world.entities[entity].lock or 1 end
function joaat(name)
    local hash = 0
    for i = 1, #name do
        hash = (hash * 31 + name:byte(i)) & 0xFFFFFFFF
    end
    return hash
end

promise = { new = function() local p = {} function p:resolve(v) self.value = v end return p end }
Citizen = { Await = function(p) return p.value end }
json = {
    encode = function(t) world.saved[#world.saved + 1] = t return "{}" end,
    decode = function() return {} end,
}

MySQL = {
    ready = function(cb) cb() end,
    query = { await = function() return {} end },
    single = { await = function() return nil end },
    update = { await = function() return 1 end },
    scalar = { await = function(_, params) return world.owners[params[1]] end },
}

local function player(id, identifier)
    local p = { source = id, identifier = identifier, job = { name = "unemployed", grade = 0 }, items = { bread = 5 }, admin = false }
    p.isAdmin = function() return p.admin end
    p.getName = function() return "Player" .. id end
    p.getInventoryItem = function(name) return { name = name, count = p.items[name] or 0 } end
    p.canCarryItem = function() return true end
    p.addInventoryItem = function(name, n) p.items[name] = (p.items[name] or 0) + n return true end
    p.removeInventoryItem = function(name, n) p.items[name] = (p.items[name] or 0) - n return true end
    p.getMaxWeight = function() return 30 end
    p.getWeight = function() return 0 end
    p.getAccount = function() return { money = 0 } end
    p.flushInventory = function() end
    return p
end

local ESX = {
    Items = { bread = { name = "bread", label = "Bread", weight = 1 }, vip = { name = "vip", label = "VIP", weight = 0 }, water = { name = "water", label = "Water", weight = 1 } },
    Math = { Trim = function(s) return (s:gsub("^%s*(.-)%s*$", "%1")) end },
    GetConfig = function() return {} end,
    GetItems = function() return {} end,
    GetWeaponLabel = function(name) return name end,
    DiscordLog = function(_, title, _, message, actor, extra)
        world.logs[#world.logs + 1] = { title, message }
        world.about = { actor, extra and extra.refs, extra and extra.target }
    end,
    GetPlayerFromId = function(id) return world.players[id] end,
}

exports = setmetatable({
    raven_core = {
        getSharedObject = function() return ESX end,
        ledgerHolder = function() end,
        ledgerContext = function() end,
        itemAllowed = function() return true end,
    },
    raven_inventory = { isLocked = function() return false end },
    raven_garage = {
        ownerOf = function(_, plate) return world.owners[plate] end,
        isIssued = function() return world.issued end,
        isLocked = function() return false end,
        isShell = function() return false end,
        keyHolder = function(_, plate) return world.holders[plate] end,
        groupOf = function(_, plate) return world.holders[plate] and "gang:1" or nil end,
    },
}, { __call = function(_, name, fn) world.api[name] = fn end })

local function scripts(manifest, block)
    local list = {}
    for path in manifest:match(block .. "%s*(%b{})"):gmatch('"([^"]+)"') do
        list[#list + 1] = path
    end
    return list
end

local function load(tweak)
    world = {
        time = 100000, handlers = {}, events = {}, sent = {}, logs = {}, saved = {}, api = {}, running = {},
        holders = {}, owners = { ["ABC 123"] = "char:one" }, issued = true, peds = { [1] = 101, [2] = 102 }, net = { [7] = 500 },
        players = { [1] = player(1, "char:one"), [2] = player(2, "char:two") },
        entities = {
            [101] = { coords = vector3(0.0, 0.0, 0.0) },
            [102] = { coords = vector3(0.0, 0.0, 0.0) },
            [500] = { coords = vector3(2.0, 0.0, 0.0), plate = " abc 123 " },
        },
    }
    Config, RavenStorage, RavenStorageRules, RavenStorageAdapter = nil, nil, nil, nil
    local manifest = __read("raven_trunk/fxmanifest.lua")
    for _, block in ipairs({ "shared_scripts", "server_scripts" }) do
        for _, path in ipairs(scripts(manifest, block)) do
            if path ~= "@oxmysql/lib/MySQL.lua" and path ~= "@raven_core/console.lua" then
                load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_trunk/" .. path)
            end
        end
        if tweak and block == "shared_scripts" then
            tweak()
        end
    end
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
        if s[1] == "raven_trunk:notify" then
            out[#out + 1] = said(s[3], s[4])
        end
    end
    return out
end

test("the_owner_opens_the_trunk_and_moves_items", function()
    load()
    fire(1, "raven_trunk:open", 7)
    local opened = last("raven_trunk:opened")
    eq({ opened[2], opened[3], opened[6] }, { 1, "ABC 123", 7 })
    fire(1, "raven_trunk:action", "put", "items", "bread", 3)
    eq(world.players[1].items.bread, 2)
    eq(last("raven_trunk:update")[2], 1)
    local moved = world.events[#world.events]
    eq(moved, { "raven_trunk:moved", 1, "ABC 123", "put", "items", "bread", 3 })
    fire(1, "raven_trunk:action", "take", "items", "bread", 1)
    eq(world.players[1].items.bread, 3)
    eq(world.logs[#world.logs], { "Trunk take", "Player1 [1] took bread x1 from trunk ABC 123" })
end)

test("who_owes_a_bill_puts_no_cash_away_but_everything_else_works", function()
    load()
    local asked = {}
    exports.raven_billing = { isBlocked = function(_, playerId, act, amount)
        asked[#asked + 1] = { playerId, act, amount }
        return true, "You owe $500"
    end }
    local will = Config.Hooks.WillMove
    eq(will(1, "ABC 123", "put", "accounts", "money", 400, "char:one"), true, "raven_billing is not here")
    world.running.raven_billing = true
    eq({ will(1, "ABC 123", "put", "accounts", "money", 400, "char:one") }, { false, "You owe $500" })
    eq(asked, { { 1, "trunk", 400 } })
    eq(will(1, "ABC 123", "put", "accounts", "black_money", 400, "char:one"), true)
    eq(will(1, "ABC 123", "take", "accounts", "money", 400, "char:one"), true)
    eq(will(1, "ABC 123", "put", "items", "bread", 1, "char:one"), true)
    eq(#asked, 1)
    exports.raven_billing = nil
    eq(will(1, "ABC 123", "put", "accounts", "money", 400, "char:one"), true, "raven_billing gives no answer")
end)

test("a_stranger_cannot_open_an_owned_trunk", function()
    load()
    fire(2, "raven_trunk:open", 7)
    eq(last("raven_trunk:opened"), nil)
    eq(notices(), { Config.Locale.no_access })
end)

test("police_open_a_locked_trunk_and_an_unlocked_job_does_not", function()
    load()
    world.players[2].job = { name = "police", grade = 0 }
    world.entities[500].lock = 2
    fire(2, "raven_trunk:open", 7)
    eq(last("raven_trunk:opened")[2], 2)
    eq(world.logs[#world.logs], { "Trunk open", "Player2 [2] opened trunk ABC 123 (job)" })
    eq({ world.about[1], world.about[2] }, { 2, { "raven_trunk:ABC 123" } })
    eq(world.about[3] ~= nil, true, "whose trunk it is")
    world.players[2].job = { name = "unemployed", grade = 0 }
    fire(2, "esx:setJob", 2)
    eq({ last("raven_trunk:closed")[2], said(last("raven_trunk:closed")[3]) }, { 2, Config.Locale.no_access })
end)

test("an_admin_opens_any_trunk", function()
    load()
    world.players[2].admin = true
    fire(2, "raven_trunk:open", 7)
    eq(world.logs[#world.logs], { "Trunk open", "Player2 [2] opened trunk ABC 123 (admin)" })
end)

test("a_forged_plate_is_refused_and_logged", function()
    load()
    world.running.raven_garage = true
    world.issued = false
    world.players[2].job = { name = "police", grade = 0 }
    fire(2, "raven_trunk:open", 7)
    eq(last("raven_trunk:opened"), nil)
    eq(world.logs[#world.logs][1], "Trunk copy")
end)

test("a_gang_vehicle_opens_only_for_who_took_it_out_last", function()
    load(function() Config.Access.unlocked = true end)
    world.running.raven_garage = true
    world.holders["ABC 123"] = "char:two"
    fire(1, "raven_trunk:open", 7)
    eq({ last("raven_trunk:opened"), notices() }, { nil, { Config.Locale.no_access } })
    fire(2, "raven_trunk:open", 7)
    eq(last("raven_trunk:opened")[2], 2)
    world.holders["ABC 123"] = "gang:1"
    world.api.forgetOwner("ABC 123")
    eq(last("raven_trunk:closed")[2], 2)
    world.sent = {}
    fire(2, "raven_trunk:open", 7)
    eq(last("raven_trunk:opened"), nil)
end)

test("admins_and_police_search_a_gang_vehicle_until_it_is_off", function()
    load()
    world.running.raven_garage = true
    world.holders["ABC 123"] = "gang:1"
    world.players[2].job = { name = "police", grade = 0 }
    fire(2, "raven_trunk:open", 7)
    eq(last("raven_trunk:opened")[2], 2)
    fire(2, "raven_trunk:close")
    world.sent = {}
    Config.Access.gangs = false
    world.players[2].admin = true
    fire(2, "raven_trunk:open", 7)
    eq(last("raven_trunk:opened"), nil)
end)

test("too_far_wrong_bucket_and_in_a_vehicle_are_refused", function()
    load()
    world.entities[500].coords = vector3(20.0, 0.0, 0.0)
    fire(1, "raven_trunk:open", 7)
    world.entities[500].coords = vector3(2.0, 0.0, 0.0)
    world.entities[500].bucket = 3
    fire(1, "raven_trunk:open", 7)
    world.entities[500].bucket = 0
    world.entities[101].vehicle = 500
    fire(1, "raven_trunk:open", 7)
    eq(notices(), { Config.Locale.too_far, Config.Locale.no_vehicle, Config.Locale.no_vehicle })
end)

test("walking_away_closes_on_the_next_move", function()
    load()
    fire(1, "raven_trunk:open", 7)
    world.entities[101].coords = vector3(50.0, 0.0, 0.0)
    fire(1, "raven_trunk:action", "put", "items", "bread", 1)
    eq({ last("raven_trunk:closed")[2], said(last("raven_trunk:closed")[3]) }, { 1, Config.Locale.too_far })
    eq(world.players[1].items.bread, 5)
end)

test("one_trunk_serves_one_player_at_a_time", function()
    load()
    world.players[2].admin = true
    fire(1, "raven_trunk:open", 7)
    fire(2, "raven_trunk:open", 7)
    eq(notices(), { Config.Locale.busy })
    fire(1, "playerDropped")
    fire(2, "raven_trunk:open", 7)
    eq(last("raven_trunk:opened")[2], 2)
end)

test("a_dead_player_opens_no_trunk", function()
    load()
    world.entities[GetPlayerPed(1)].health = 0
    fire(1, "raven_trunk:open", 7)
    eq(last("raven_trunk:opened"), nil)
end)

test("death_and_logout_close_the_trunk", function()
    load()
    fire(1, "raven_trunk:open", 7)
    fire(1, "esx:onPlayerDeath")
    eq(last("raven_trunk:closed")[2], 1)
    fire(1, "raven_trunk:open", 7)
    world.sent = {}
    fire(0, "esx:playerLogout", 1)
    eq(last("raven_trunk:closed")[2], 1)
end)

test("a_linked_trunk_takes_what_fits_and_the_rest_goes_to_the_player", function()
    load()
    eq(world.api.link(1, "abc 123", 1, "bike"), true)
    eq(world.api.getLink(1), "ABC 123")
    local toTrunk, given = world.api.store(1, "bread", 8)
    eq({ toTrunk, given, world.players[1].items.bread }, { 5, 3, 8 })
    world.api.unlink(1)
    eq(world.api.getLink(1), nil)
end)

test("a_link_ends_when_the_vehicle_is_no_longer_theirs", function()
    load()
    world.api.link(1, "ABC 123", 1, "bike")
    world.owners["ABC 123"] = "char:two"
    world.api.forgetOwner("ABC 123")
    eq(world.api.getLink(1), nil)
    local toTrunk, given = world.api.store(1, "bread", 2)
    eq({ toTrunk, given }, { 0, 2 })
end)

test("capacity_follows_plate_then_model_then_type", function()
    load()
    local usage = world.api.usage({
        { plate = "one", model = "sandking", type = "automobile" },
        { plate = "two", model = "unknown", type = "bike" },
        { plate = "three", type = "submarine" },
        { plate = "four" },
    })
    eq({ usage.ONE.capacity, usage.TWO.capacity, usage.THREE.capacity, usage.FOUR.capacity }, { 500, 5, 0, 50 })
    eq(world.api.openRemote(1, "three", { type = "submarine" }), false)
end)

test("a_garage_opens_a_trunk_from_a_menu_and_may_allow_taking_only", function()
    load()
    eq(world.api.openRemote(1, "ABC 123", { coords = vector3(0.0, 0.0, 0.0), takeOnly = true }), true)
    fire(1, "raven_trunk:action", "put", "items", "bread", 1)
    eq(world.players[1].items.bread, 5)
    eq(notices(), { Config.Locale.not_allowed })
end)

test("contents_can_be_read_added_taken_and_moved_by_exports", function()
    load()
    eq(world.api.addItem("abc 123", "items", "bread", 4), true)
    eq(world.api.isEmpty("ABC 123"), false)
    eq(world.api.removeItem("ABC 123", "items", "bread", 9), false)
    eq(world.api.removeItem("ABC 123", "items", "bread", 4), true)
    eq(world.api.isEmpty("ABC 123"), true)
    eq(world.api.addItem("ABC 123", "items", "bread", 0), false)
end)

test("a_trunk_without_a_limit_takes_everything_and_says_no_number", function()
    load(function()
        Config.Capacity.plates["ABC 123"] = -1
    end)
    fire(1, "raven_trunk:open", 7)
    eq({ last("raven_trunk:opened")[3], last("raven_trunk:opened")[5] }, { "ABC 123" })
    world.players[1].items.bread = 90000
    fire(1, "raven_trunk:action", "put", "items", "bread", 90000)
    eq(world.players[1].items.bread, 0)
    local usage = world.api.usage({ { plate = "ABC 123" } })["ABC 123"]
    eq({ usage.unlimited, usage.used, usage.capacity > usage.used }, { true, 90000, true })
    world.api.link(1, "ABC 123")
    eq({ world.api.store(1, "bread", 500) }, { 500, 0 })
end)

test("a_trunk_with_every_slot_used_takes_more_of_the_same_and_nothing_new", function()
    load(function()
        Config.Capacity.slots = { default = 9, plates = { ["ABC 123"] = 1 } }
    end)
    world.players[1].items.water = 2
    fire(1, "raven_trunk:open", 7)
    eq(last("raven_trunk:opened")[8], 1)
    fire(1, "raven_trunk:action", "put", "items", "bread", 1)
    fire(1, "raven_trunk:action", "put", "items", "water", 1)
    eq({ notices(), world.players[1].items.water }, { { Config.Locale.storage_slots }, 2 })
    fire(1, "raven_trunk:action", "put", "items", "bread", 1)
    eq(world.players[1].items.bread, 3)
    local usage = world.api.usage({ { plate = "ABC 123" }, { plate = "XYZ 1" } })
    eq({ usage["ABC 123"].slots, usage["ABC 123"].slotsUsed, usage["XYZ 1"].slots, usage["XYZ 1"].slotsUsed }, { 1, 1, 9, 0 })
end)
