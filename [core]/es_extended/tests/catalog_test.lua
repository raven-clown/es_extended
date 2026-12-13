ESX = {}
load_module("[core]/es_extended/shared/modules/catalog.lua")

local items = {
    bread = { name = "bread", label = "Bread", weight = 1, limit = 10 },
    water = { name = "water", label = "น้ำ", weight = 0.5 },
}

test("compact_catalog_keeps_label_weight_and_limit", function()
    eq(ESX.CompactCatalog(items), { bread = { "Bread", 1, 10 }, water = { "น้ำ", 0.5 } })
end)

test("version_ignores_key_order_and_integer_or_float_weights", function()
    local a = ESX.CatalogVersion({ bread = { "Bread", 1, 10 }, water = { "น้ำ", 0.5 } })
    local b = ESX.CatalogVersion({ water = { "น้ำ", 0.5 }, bread = { "Bread", 1.0, 10.0 } })
    eq(a, b)
    eq(#a, 8)
end)

test("version_changes_when_a_label_changes", function()
    local a = ESX.CatalogVersion({ bread = { "Bread", 1 } })
    local b = ESX.CatalogVersion({ bread = { "Bread loaf", 1 } })
    eq(a ~= b, true)
end)

test("expand_fills_label_and_weight_from_the_catalog", function()
    local inv = ESX.ExpandInventory({ bread = 3, unknown = 2, water = 0 }, ESX.CompactCatalog(items))
    table.sort(inv, function(x, y) return x.name < y.name end)
    eq(inv, {
        { name = "bread", count = 3, label = "Bread", weight = 1, limit = 10 },
        { name = "unknown", count = 2, label = "unknown", weight = 0 },
    })
end)

test("expand_without_a_catalog_uses_names", function()
    eq(ESX.ExpandInventory({ bread = 1 }), { { name = "bread", count = 1, label = "bread", weight = 0 } })
end)

test("relabel_updates_entries_once_the_catalog_arrives", function()
    local inv = ESX.ExpandInventory({ bread = 1 })
    eq(ESX.RelabelInventory(inv, ESX.CompactCatalog(items)), true)
    eq(inv[1], { name = "bread", count = 1, label = "Bread", weight = 1, limit = 10 })
    eq(ESX.RelabelInventory(inv, ESX.CompactCatalog(items)), false)
end)

test("relabel_picks_up_a_limit_change_alone", function()
    local inv = ESX.ExpandInventory({ bread = 1 }, ESX.CompactCatalog(items))
    eq(ESX.RelabelInventory(inv, { bread = { "Bread", 1, 20 } }), true)
    eq(inv[1].limit, 20)
end)

test("version_of_a_malformed_catalog_errors_instead_of_passing", function()
    eq(pcall(ESX.CatalogVersion, { bread = 5 }), false)
end)
