function vector3(x, y, z) return { x = x, y = y, z = z } end
load_module("raven_lib/shared/domain/notice.lua")
load_module("raven_lib/shared/domain/row.lua")
load_module("raven_lib/adapters/hooks.lua")
load_module("raven_economy/shared/catalog.lua")
load_module("raven_economy/shared/domain/view.lua")
load_module("raven_economy/shared/domain/tickets.lua")
load_module("raven_economy/server/period.lua")
load_module("raven_economy/server/usage.lua")
EconomyTrade = {}

Config = {
    Locale = {},
    Accounts = {},
    Reset = { utcOffset = 0 },
    Shops = {
        {
            id = "s",
            points = { { coords = { x = 0, y = 0, z = 0 } } },
            offers = { { sell = "fish", price = 5, id = "fish" }, { sell = "bread", price = 2, id = "bread" } },
        },
    },
}

local handlers, exported = {}, {}
function AddEventHandler(name, fn) handlers[name] = fn end
function AddStateBagChangeHandler() end
function RegisterCommand() end
function GetGameTimer() return 0 end
function Wait() end
function SetTimeout() end
local printed = print
print = function() end

local live = { bread = { name = "bread", label = "Bread", weight = 1, limit = -1 } }
local ESX = {
    GetItems = function() return live end,
    RegisterServerCallback = function() end,
    GetPlayerFromId = function(id) return { identifier = "char1:a", source = id } end,
}
exports = setmetatable({ raven_core = { getSharedObject = function() return ESX end } }, {
    __call = function(_, name, fn) exported[name] = fn end,
})
MySQL = {
    ready = function(cb) cb() end,
    query = { await = function() return {} end },
}

load_module("raven_economy/config/config.events.lua")
load_module("raven_economy/config/config.database.lua")
load_module("raven_economy/config/functions/config.framework.server.lua")
load_module("raven_economy/server/main.lua")
print = printed

test("an_offer_for_an_unknown_item_is_skipped_at_start", function()
    eq(exported.getRemaining(1, "s", "fish"), nil)
    eq(exported.getRemaining(1, "s", "bread") ~= nil, true)
end)

test("the_core_item_refresh_brings_back_offers_for_new_items", function()
    live = {
        bread = { name = "bread", label = "Bread", weight = 1, limit = -1 },
        fish = { name = "fish", label = "Fish", weight = 1, limit = -1 },
    }
    handlers["esx:itemsRefreshed"]()
    eq(exported.getRemaining(1, "s", "fish") ~= nil, true)
end)

test("the_core_item_refresh_drops_offers_for_removed_items", function()
    live = { fish = { name = "fish", label = "Fish", weight = 1, limit = -1 } }
    local lines = {}
    print = function(text) lines[#lines + 1] = text end
    local ok, err = pcall(function()
        handlers["esx:itemsRefreshed"]()
        handlers["esx:itemsRefreshed"]()
    end)
    print = printed
    eq(ok, true, tostring(err))
    eq(exported.getRemaining(1, "s", "bread"), nil)
    eq(lines, { "warning config: shop s: 1 of 2 offers are left out, these items do not exist: bread" }, "told once")
end)
