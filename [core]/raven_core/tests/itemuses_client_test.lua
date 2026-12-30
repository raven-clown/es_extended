local net, fired, notes, kvp, sent

local CATALOG <const> = { can = { "Can", 2, -1 }, bread = { "Bread", 1, 5 } }
local RULES <const> = { can = { uses = 3, low = 0.25, ending = "empty", first = "least", stack = true } }

local function boot()
    net, fired, notes, kvp, sent = {}, {}, {}, {}, {}
    Config = { InventoryNotifyLimit = 8, CatalogRefreshSpread = 0 }
    Core = {}
    ESX = {
        PlayerData = {},
        UI = { ShowInventoryItemNotification = function(...) notes[#notes + 1] = { ... } end },
        SecureNetEvent = function(name, fn) net[name] = fn end,
        RegisterClientCallback = function() end,
        SetPlayerData = function(key, val) ESX.PlayerData[key] = val end,
    }
    GlobalState = {}
    json = { encode = function(value) return value end, decode = function(value) return value ~= "null" and value or nil end }
    GetResourceKvpString = function(key) return kvp[key] end
    SetResourceKvp = function(key, value) kvp[key] = value end
    SetTimeout = function() end
    CreateThread = function() end
    AddStateBagChangeHandler = function() end
    RegisterNetEvent = function(name, fn) net[name] = fn end
    AddEventHandler = function() end
    TriggerEvent = function(name, ...) fired[#fired + 1] = { name, ... } end
    TriggerServerEvent = function(...) sent[#sent + 1] = { ... } end
    local now = 0
    GetGameTimer = function() return now end
    Wait = function(ms) now = now + ms end
    vector3 = function() end
    exports = setmetatable({}, { __call = function(self, name, fn) rawset(self, name, fn) end })
    load_module("raven_core/shared/modules/itemuses.lua")
    load_module("raven_core/shared/modules/catalog.lua")
    load_module("raven_core/client/modules/catalog.lua")
    assert(load(__read("raven_core/client/modules/events.lua"):gsub("`[%w_]+`", "0"), "@events.lua"))()
end

local function login(counts, rules)
    rules = rules == nil and RULES or rules or nil
    local families = {}
    for base, raw in pairs(rules or {}) do
        families[base] = ItemUses.family(base, raw, function() end)
    end
    net["esx:itemCatalog"](ESX.CatalogVersion(CATALOG, rules and families), CATALOG, rules and families)
    net["esx:playerLoad"]({ inventory = counts }, false, {})
    fired, notes = {}, {}
end

local function events(name)
    local out = {}
    for _, event in ipairs(fired) do
        if event[1] == name then out[#out + 1] = { event[2], event[3] } end
    end
    return out
end

test("the_client_makes_the_names_from_the_rules", function()
    boot()
    login({ can__0_2 = 1, bread = 1 })
    eq({ exports.GetItemInfo("can__0_2") }, { "Can", 2, -1, "can" })
    eq({ exports.GetItemInfo("bread") }, { "Bread", 1, 5 })
    eq({ exports.GetItemInfo("nope") }, {})
    for _, entry in ipairs(ESX.PlayerData.inventory) do
        eq({ entry.label, entry.base }, entry.name == "bread" and { "Bread" } or { "Can", "can" })
    end
end)

test("a_use_is_no_news_and_a_new_one_is_told_under_the_name_of_the_item", function()
    boot()
    login({ can__0_3 = 1 })
    net["esx:inventorySync"]({ 1, "can__0_3", 0, "can__0_2", 1 })
    eq(notes, {})
    eq(events("esx:removeInventoryItem"), { { "can__0_3", 0 } })
    eq(events("esx:addInventoryItem"), { { "can__0_2", 1 } })
    fired = {}
    net["esx:inventorySync"]({ 2, "can__0_3", 1, "bread", 2 })
    eq(notes, { { true, "Bread", 2, "bread" }, { true, "Can", 1, "can" } })
    eq(events("esx:addInventoryItem"), { { "can__0_3", 1 }, { "bread", 2 }, { "can", 2 } })
    fired = {}
    net["esx:inventoryFull"](2, { can__0_1 = 1 })
    eq(events("esx:removeInventoryItem")[#events("esx:removeInventoryItem")], { "can", 1 })
end)

test("the_stored_list_is_read_with_its_rules_and_not_without_them", function()
    boot()
    login({})
    local version, stored = kvp["esx:items:version"], kvp
    boot()
    kvp = stored
    GlobalState["esx:items"] = version
    eq(Core.AwaitItemCatalog(1), true)
    eq({ exports.GetItemInfo("can__0_1") }, { "Can", 2, -1, "can" })
    eq(sent, {})
    boot()
    kvp = { ["esx:items:version"] = version, ["esx:items:data"] = CATALOG }
    GlobalState["esx:items"] = version
    eq(Core.ItemCatalog(), nil)
end)

test("other_resources_ask_for_the_pieces_once_for_each_version", function()
    boot()
    login({})
    local pieces, version = exports.GetItemPieces()
    eq(pieces.can__0_1, { base = "can", tier = 0, left = 1, max = 3, state = "worn", pictures = { "can" } })
    eq({ exports.GetItemPieces(version) }, { nil, version })
    boot()
    login({}, false)
    eq(exports.GetItemPieces(), {})
    eq(exports.GetItemWorks("bread"), nil)
end)
