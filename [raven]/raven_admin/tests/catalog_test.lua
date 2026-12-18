local handlers = {}
function AddEventHandler(name, fn) handlers[name] = fn end
function GetGameTimer() return 0 end

local live = { bread = { label = "Bread" } }
local ESX = {
    GetItems = function() return live end,
    GetWeaponList = function() return {} end,
    GetConfig = function() return {} end,
    GetJobs = function() return {} end,
}
Config = { Limits = {} }
AdminCore = { ESX = ESX }
AdminActions = {}

load_module("raven_admin/server/actions/players.lua")

test("the_catalog_is_cached_between_calls", function()
    eq(AdminCore.catalog().labels.items.bread, "Bread")
    live = { bread = { label = "Loaf" }, fish = { label = "Fish" } }
    eq(AdminCore.catalog().labels.items.bread, "Bread")
    eq(AdminCore.catalog().sets.items.fish, nil)
end)

test("the_core_item_refresh_rebuilds_the_catalog", function()
    handlers["esx:itemsRefreshed"]()
    eq(AdminCore.catalog().labels.items.bread, "Loaf")
    eq(AdminCore.catalog().sets.items.fish, true)
end)
