local handlers = {}
function AddEventHandler(name, fn) handlers[name] = fn end
function GetGameTimer() return 0 end

local live = { bread = { label = "Bread" } }
function joaat(text) return #text end
json = { encode = function(v)
    local names = {}
    for _, item in ipairs(v[1]) do
        names[#names + 1] = item.name .. item.label
    end
    return table.concat(names)
end }
Config = {
    Limits = {},
    EventRoute = { itemsRefreshed = "items" },
    FrameworkItems = function() return live end,
    FrameworkWeapons = function() return {} end,
    FrameworkAccounts = function() return {} end,
    FrameworkJobs = function() return {} end,
}
AdminCore = {}
AdminActions = {}

load_module("raven_admin/server/actions/players.lua")

test("the_catalog_is_cached_between_calls", function()
    eq(AdminCore.catalog().labels.items.bread, "Bread")
    live = { bread = { label = "Loaf" }, fish = { label = "Fish" } }
    eq(AdminCore.catalog().labels.items.bread, "Bread")
    eq(AdminCore.catalog().sets.items.fish, nil)
end)

test("the_core_item_refresh_rebuilds_the_catalog", function()
    local before = AdminCore.catalog().version
    handlers.items()
    eq(AdminCore.catalog().labels.items.bread, "Loaf")
    eq(AdminCore.catalog().sets.items.fish, true)
    eq(AdminCore.catalog().version ~= before, true, "the panel gets the new list")
end)

test("a_label_that_only_changed_its_case_counts_as_new", function()
    local before = AdminCore.catalog().version
    live = { bread = { label = "LOAF" }, fish = { label = "Fish" } }
    handlers.items()
    local after = AdminCore.catalog().version
    eq(after ~= before, true)
    handlers.items()
    eq(AdminCore.catalog().version, after, "the same lists keep their number")
end)
