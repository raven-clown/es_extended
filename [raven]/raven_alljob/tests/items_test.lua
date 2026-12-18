local handlers = {}
function AddEventHandler(name, fn) handlers[name] = fn end
function GetGameTimer() return 0 end

local live = { work_stone = { label = "Stone", weight = 1, limit = 40 } }
local ESX = {
    Items = { work_stone = { label = "Stone", weight = 1, limit = 40 } },
    GetItems = function() return live end,
}
exports = { raven_core = { getSharedObject = function() return ESX end } }

local Items = load_module("raven_alljob/server/items.lua")

test("the_core_item_refresh_updates_the_cached_definitions", function()
    eq(Items.info("work_stone").limit, 40)
    live = { work_stone = { label = "Rock", weight = 2, limit = 25 } }
    eq(Items.info("work_stone").limit, 40)
    handlers["esx:itemsRefreshed"]()
    eq(Items.info("work_stone").limit, 25)
    eq(Items.info("work_stone").weight, 2)
    eq(Items.label("work_stone"), "Rock")
end)

test("esx_ready_still_resyncs", function()
    live = { work_stone = { label = "Stone", weight = 1, limit = 60 } }
    handlers["esx:ready"]()
    eq(Items.info("work_stone").limit, 60)
end)

test("an_empty_refresh_keeps_the_known_items", function()
    live = {}
    handlers["esx:itemsRefreshed"]()
    eq(Items.info("work_stone").limit, 60)
end)
