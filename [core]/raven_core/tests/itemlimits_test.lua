local queued, ledger, fired

local function boot(items)
    Config = { Accounts = {}, RateLimits = {}, InventorySyncInterval = 50 }
    Core = {}
    ESX = { Items = items or {}, Players = {}, Trace = function() end }
    exports = setmetatable({}, { __call = function() end })
    GetGameTimer = function() return 0 end
    SetTimeout = function() end
    AddEventHandler = function() end
    RegisterNetEvent = function() end
    TriggerClientEvent = function() end
    load_module("raven_core/server/modules/guard.lua")

    queued, ledger, fired = {}, {}, {}
    Core.MarkPlayerDirty = function() end
    Core.Ledger = function(_, kind, name, delta, total, reason) ledger[#ledger + 1] = { name, delta, total, reason } end
    Core.QueueInventorySync = function(_, name, count) queued[#queued + 1] = { name, count } end
    TriggerEvent = function(name, _, item, count) fired[#fired + 1] = { name, item, count } end
end

local add = load_module("raven_core/server/classes/player/functions/addInventoryItem.lua")
local set = load_module("raven_core/server/classes/player/functions/setInventoryItem.lua")
local remove = load_module("raven_core/server/classes/player/functions/removeInventoryItem.lua")
local swap = load_module("raven_core/server/classes/player/functions/canSwapItem.lua")
local carry = load_module("raven_core/server/classes/player/functions/canCarryItem.lua")

local function player(inventory)
    local self = { source = 1, inventory = {}, weight = 0, maxWeight = 10 }

    for name, count in pairs(inventory or {}) do
        local item = ESX.Items[name]
        self.inventory[name] = { name = name, count = count, label = item.label, weight = item.weight, limit = item.limit }
        self.weight = self.weight + item.weight * count
    end

    self.addInventoryItem = function(...) return add(self, ...) end
    self.removeInventoryItem = function(...) return remove(self, ...) end

    return self
end

local function catalog()
    return {
        aed = { name = "aed", label = "AED", weight = 1, limit = 5 },
        bread = { name = "bread", label = "Bread", weight = 1, limit = -1 },
        water = { name = "water", label = "Water", weight = 1 },
        rock = { name = "rock", label = "Rock", weight = 1, limit = 0 },
    }
end

test("add_under_the_limit_works_and_syncs", function()
    boot(catalog())
    local p = player({ aed = 2 })
    eq({ add(p, "aed", 3, "shop") }, { true })
    eq(p.inventory.aed.count, 5)
    eq(queued, { { "aed", 5 } })
    eq(ledger, { { "aed", 3, 5, "shop" } })
    eq(fired, { { "esx:playerDataChanged", "items", "aed" }, { "esx:onAddInventoryItem", "aed", 5 } })
end)

test("add_over_the_limit_is_refused_with_limit", function()
    boot(catalog())
    local p = player({ aed = 4 })
    eq({ add(p, "aed", 2) }, { false, "limit" })
    eq(p.inventory.aed.count, 4)
    eq(p.weight, 4)
    eq(#queued + #ledger + #fired, 0)
end)

test("add_of_a_new_item_over_the_limit_is_refused", function()
    boot(catalog())
    local p = player()
    eq({ add(p, "aed", 6) }, { false, "limit" })
    eq(p.inventory.aed, nil)
    eq({ add(p, "rock", 1) }, { false, "limit" })
end)

test("force_skips_the_limit", function()
    boot(catalog())
    local p = player({ aed = 5 })
    eq({ add(p, "aed", 10, "refund", true) }, { true })
    eq(p.inventory.aed.count, 15)
    eq(queued, { { "aed", 15 } })
end)

test("force_must_be_true_exactly", function()
    boot(catalog())
    local p = player({ aed = 5 })
    eq({ add(p, "aed", 1, nil, 1) }, { false, "limit" })
    eq({ add(p, "aed", 1, nil, "yes") }, { false, "limit" })
end)

test("unlimited_items_are_never_refused", function()
    boot(catalog())
    local p = player()
    eq({ add(p, "bread", 1000) }, { true })
    eq({ add(p, "water", 1000) }, { true })
end)

test("weight_is_not_checked_by_add", function()
    boot(catalog())
    local p = player()
    p.maxWeight = 1
    eq({ add(p, "bread", 50) }, { true })
    eq(p.weight, 50)
end)

test("bad_name_or_count_is_invalid_even_with_force", function()
    boot(catalog())
    local p = player()
    eq({ add(p, "nope", 1) }, { false, "invalid" })
    eq({ add(p, "bread", 0) }, { false, "invalid" })
    eq({ add(p, "bread", -3) }, { false, "invalid" })
    eq({ add(p, "bread", "x") }, { false, "invalid" })
    eq({ add(p, "bread", 0 / 0) }, { false, "invalid" })
    eq({ add(p, "nope", 1, nil, true) }, { false, "invalid" })
    eq({ add(p, "bread", -1, nil, true) }, { false, "invalid" })
end)

test("max_count_guard_is_overflow_even_with_force", function()
    boot(catalog())
    local p = player({ bread = Core.MaxCount - 1 })
    eq({ add(p, "bread", 2) }, { false, "overflow" })
    eq({ add(p, "bread", 2, nil, true) }, { false, "overflow" })
    eq(p.inventory.bread.count, Core.MaxCount - 1)
end)

test("limit_is_read_from_the_current_catalog_not_the_owned_entry", function()
    boot(catalog())
    local p = player({ aed = 3 })
    ESX.Items.aed.limit = 3
    eq({ add(p, "aed", 1) }, { false, "limit" })
end)

test("set_inventory_item_can_go_over_the_limit", function()
    boot(catalog())
    local p = player({ aed = 1 })
    eq(set(p, "aed", 20), true)
    eq(p.inventory.aed.count, 20)
    eq(set(p, "aed", 2), true)
    eq(p.inventory.aed.count, 2)
end)

test("can_carry_keeps_limit_and_weight", function()
    boot(catalog())
    local p = player({ aed = 4 })
    eq(carry(p, "aed", 1), true)
    eq(carry(p, "aed", 2), false)
    eq(carry(p, "bread", 6), true)
    eq(carry(p, "bread", 7), false)
end)

test("can_swap_refuses_when_the_new_item_passes_its_limit", function()
    boot(catalog())
    local p = player({ bread = 2, aed = 4 })
    eq(swap(p, "bread", 1, "aed", 1), true)
    eq(swap(p, "bread", 1, "aed", 2), false)
end)

test("can_swap_of_the_same_item_counts_what_leaves", function()
    boot(catalog())
    local p = player({ aed = 5 })
    eq(swap(p, "aed", 2, "aed", 2), true)
    eq(swap(p, "aed", 2, "aed", 3), false)
end)

test("can_swap_still_checks_weight", function()
    boot(catalog())
    local p = player({ bread = 2 })
    p.maxWeight = 3
    eq(swap(p, "bread", 1, "water", 2), true)
    eq(swap(p, "bread", 1, "water", 3), false)
end)

local getLimit = load_module("raven_core/server/functions/GetItemLimit.lua")

test("get_item_limit_normalises_unlimited_to_nil", function()
    ESX = { Items = catalog() }
    ESX.Items.float = { name = "float", label = "F", weight = 1, limit = 7.0 }
    ESX.Items.text = { name = "text", label = "T", weight = 1, limit = "x" }
    eq(getLimit("aed"), 5)
    eq(math.type(getLimit("float")), "integer")
    eq(getLimit("float"), 7)
    eq(getLimit("rock"), 0)
    eq(getLimit("bread"), nil)
    eq(getLimit("water"), nil)
    eq(getLimit("text"), nil)
    eq(getLimit("nope"), nil)
    eq(getLimit(nil), nil)
end)

local refresh = load_module("raven_core/server/functions/RefreshItems.lua")

local function refreshWith(rows, limits)
    ESX = { Players = {} }
    load_module("raven_core/shared/modules/catalog.lua")
    Core = {}
    Config = { ItemLimits = limits }
    GlobalState = {}
    MySQL = { query = { await = function() return rows end } }
    return refresh()
end

local ROWS = {
    { name = "aed", label = "AED", weight = 1, limit = -1 },
    { name = "bread", label = "Bread", weight = 1, limit = 10 },
    { name = "water", label = "Water", weight = 1, limit = 20 },
}

test("refresh_merges_config_limits_over_the_database", function()
    eq(refreshWith(ROWS, { aed = 50, bread = -1, ghost = 3 }), 3)
    eq(ESX.Items.aed.limit, 50)
    eq(ESX.Items.bread.limit, -1)
    eq(ESX.Items.water.limit, 20)
    eq(ESX.Items.ghost, nil)
    eq(Core.ItemCatalog.aed, { "AED", 1, 50 })
    eq(Core.ItemCatalog.bread, { "Bread", 1, -1 })
    eq(GlobalState["esx:items"], Core.ItemCatalogVersion)
end)

test("refresh_version_changes_with_a_config_limit", function()
    refreshWith(ROWS, {})
    local plain = Core.ItemCatalogVersion
    refreshWith(ROWS, { aed = 50 })
    eq(plain ~= Core.ItemCatalogVersion, true)
end)

test("refresh_ignores_bad_config_values_and_a_missing_table", function()
    refreshWith(ROWS, { aed = "fifty", bread = 0 / 0 })
    eq(ESX.Items.aed.limit, -1)
    eq(ESX.Items.bread.limit, 10)
    refreshWith(ROWS, nil)
    eq(ESX.Items.water.limit, 20)
end)

test("refresh_stores_missing_or_negative_limits_as_minus_one", function()
    refreshWith({ { name = "a", label = "A", weight = 1 }, { name = "b", label = "B", weight = 1, limit = -5 } }, { c = 2 })
    eq(ESX.Items.a.limit, -1)
    eq(ESX.Items.b.limit, -1)
end)

test("refresh_updates_items_of_online_players", function()
    refreshWith(ROWS, {})
    local p = { inventory = { aed = { name = "aed", count = 2, label = "old", weight = 3, limit = -1 }, bread = { name = "bread", count = 1, label = "Bread", weight = 1, limit = 10 } }, weight = 7 }
    ESX.Players[1] = p
    Config.ItemLimits = { aed = 50 }
    MySQL.query.await = function()
        return { { name = "aed", label = "AED", weight = 2, limit = -1 }, { name = "bread", label = "Bread", weight = 1, limit = 10 } }
    end
    refresh()
    eq(p.inventory.aed, { name = "aed", count = 2, label = "AED", weight = 2, limit = 50 })
    eq(p.weight, 5)
end)

local function reloadWith(file)
    Config = { ItemLimits = { aed = 5 } }
    Core = {}
    ESX = { Trace = function() end }
    GetCurrentResourceName = function() return "raven_core" end
    LoadResourceFile = function(res, path)
        eq(res, "raven_core")
        eq(path, "config/itemlimits.lua")
        return file
    end
    exports = setmetatable({}, { __call = function() end })
    load_module("raven_core/server/modules/itemlimits.lua")
    return Core.ReloadItemLimits()
end

test("reload_reads_the_config_file_again", function()
    eq(reloadWith("Config.ItemLimits = { aed = 50, bread = math.floor(7.9) }"), true)
    eq(Config.ItemLimits, { aed = 50, bread = 7 })
end)

test("reload_keeps_old_limits_on_a_syntax_error", function()
    local ok, err = reloadWith("Config.ItemLimits = { aed = ")
    eq(ok, false)
    eq(type(err), "string")
    eq(Config.ItemLimits, { aed = 5 })
end)

test("reload_keeps_old_limits_on_a_runtime_error_or_no_table", function()
    eq((reloadWith("error('boom')")), false)
    eq(Config.ItemLimits, { aed = 5 })
    eq((reloadWith("Config.ItemLimits = 3")), false)
    eq(Config.ItemLimits, { aed = 5 })
    eq((reloadWith(nil)), false)
    eq(Config.ItemLimits, { aed = 5 })
end)

test("reload_does_not_touch_the_rest_of_config", function()
    Config = { ItemLimits = {}, MaxWeight = 24 }
    LoadResourceFile = function() return "Config.MaxWeight = 1 Config.ItemLimits = { aed = 2 }" end
    Core.ReloadItemLimits()
    eq(Config.MaxWeight, 24)
    eq(Config.ItemLimits, { aed = 2 })
end)

test("get_item_limit_export_answers", function()
    local registered = {}
    Config = { ItemLimits = {} }
    Core = {}
    ESX = { Items = catalog() }
    exports = setmetatable({}, { __call = function(_, name, fn) registered[name] = fn end })
    ESX.GetItemLimit = getLimit
    load_module("raven_core/server/modules/itemlimits.lua")
    eq(registered.getItemLimit("aed"), 5)
    eq(registered.getItemLimit("bread"), nil)
end)
