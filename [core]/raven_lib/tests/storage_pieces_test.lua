--@ Items with a number of uses go through a storage like any other name, on the player functions of the core as they are
local host = load_module("raven_core/tests/itemuses_host.lua")

local ITEMS <const> = { can = { "Can", 2 }, vest = { "Vest", 5 }, bread = { "Bread", 1, 5 } }
local store, scans

local function boot(uses)
    host.boot({ items = ITEMS, uses = uses })
    scans = {}

    ESX.GetConfig = function() return {} end
    ESX.GetItems = function() return ESX.Items end
    ESX.GetWeaponLabel = function(name) return name end
    json = { encode = function() return "{}" end, decode = function() return {} end }
    promise = { new = function() local p = {} function p:resolve(value) self.value = value end return p end }
    Citizen = { Await = function(p) return p.value end }
    Wait = function() end
    CreateThread = function() end
    MySQL.ready = function(run) run() end
    MySQL.single = { await = function() end }
    MySQL.update = { await = function() return 1 end }
    MySQL.query = { await = function(sql, params)
        if sql:find("LIKE", 1, true) then
            scans[#scans + 1] = params
        end
        return {}
    end }
    exports = { raven_core = {
        getSharedObject = function() return ESX end,
        itemAllowed = function(_, ...) return ESX.ItemAllowed(...) end,
        ledgerHolder = function() end,
        ledgerContext = function() end,
    }, raven_inventory = { isLocked = function() return false end } }

    load_module("raven_lib/shared/domain/storage.lua")
    load_module("raven_lib/adapters/storage.lua")
    load_module("raven_lib/storage.lua")
    store = RavenStorage.new({ table = "raven_trunk", key = "plate" })
end

local function rules(more)
    local out = RavenStorage.rules({ items = { type = "blacklist", list = {} } })
    for key, value in pairs(more or {}) do out[key] = value end
    return out
end

local USES <const> = { can = { uses = 5 }, vest = { uses = 8, carry = 1 } }

test("a_piece_keeps_what_is_left_on_the_way_in_and_out", function()
    boot(USES)
    local p = host.join(1, { can__0_2 = 1, can__0_5 = 1 })
    eq({ store:move(p, "A", "put", "items", "can__0_2", 1, rules()) }, { true, nil, 1 })
    eq(store:peek("A").items, { can__0_2 = 1 })
    eq(host.bag(p), { can__0_5 = 1 })
    eq({ store:move(p, "A", "take", "items", "can__0_2", 1, rules()) }, { true, nil, 1 })
    eq(store:peek("A").items, {})
    eq(host.bag(p), { can__0_5 = 1, can__0_2 = 1 })
end)

test("the_main_name_from_a_client_can_not_be_stored", function()
    boot(USES)
    local p = host.join(1, { can__0_0 = 1, can__0_5 = 1 })
    eq(store:move(p, "A", "put", "items", "can", 1, rules()), false)
    eq(store:moveMost(p, "A", "put", "items", "can", 2, rules()), false)
    eq(host.bag(p), { can__0_0 = 1, can__0_5 = 1 })
    eq(store:peek("A").items, {})
end)

test("one_for_each_person_holds_when_taking_out", function()
    boot(USES)
    local p = host.join(1, { vest__0_8 = 1 })
    store:add("A", "items", "vest__0_3", 2)
    store:add("A", "items", "vest", 1)
    eq({ store:move(p, "A", "take", "items", "vest__0_3", 1, rules({ exact = true })) }, { false, "player_limit" })
    eq({ store:moveMost(p, "A", "take", "items", "vest__0_3", 2, rules({ exact = true })) }, { false, "player_limit" })
    eq(store:move(p, "A", "take", "items", "vest", 1, rules()), false)
    eq(store:peek("A").items, { vest__0_3 = 2, vest = 1 })
    p.removeInventoryItem("vest", 1)
    eq({ store:moveMost(p, "A", "take", "items", "vest__0_3", 2, rules({ exact = true })) }, { true, "player_limit", 1 })
    eq(host.bag(p), { vest__0_3 = 1 })
end)

test("a_rule_for_the_item_holds_for_its_pieces", function()
    boot(USES)
    local p = host.join(1, { can__0_2 = 1 })
    eq({ store:move(p, "A", "put", "items", "can__0_2", 1, rules({ items = RavenStorage.rule({ type = "blacklist", list = { "can" } }) })) }, { false, "not_allowed" })
    eq(store:move(p, "A", "put", "items", "can__0_2", 1, rules({ items = RavenStorage.rule({ type = "whitelist", list = { "can" } }) })), true)
    ESX.SetItemRules("item", "can", { store = "none" })
    p.addInventoryItem("can", 1)
    eq({ store:move(p, "A", "put", "items", "can__0_5", 1, rules()) }, { false, "bound" })
end)

test("removing_an_item_everywhere_takes_all_its_pieces", function()
    boot(USES)
    store:add("A", "items", "can__0_2", 2)
    store:add("A", "items", "can", 1)
    store:add("A", "items", "bread", 1)
    store:add("B", "items", "vest__0_2", 1)
    eq(store:purge("items", "can", true), { stores = 1, total = 3 })
    eq(scans[1], { "", '%"can"%', '%"can\\_\\_%' })
    eq(store:purge("items", "can"), { stores = 1, total = 3 })
    eq(store:peek("A").items, { bread = 1 })
    eq(store:peek("B").items, { vest__0_2 = 1 })
end)

test("without_uses_nothing_is_different", function()
    boot({})
    local p = host.join(1, { can = 2, bread = 1 })
    eq({ store:move(p, "A", "put", "items", "can", 2, rules()) }, { true, nil, 2 })
    eq(store:peek("A").items, { can = 2 })
    store:purge("items", "bread", true)
    eq(#scans[1], 2)
end)
