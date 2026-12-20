json = { encode = function() return "{}" end, decode = function() return {} end }
function GetGameTimer() return 0 end
function GetCurrentResourceName() return "test" end
function CreateThread() end
promise = { new = function() local p = {} function p:resolve(v) self.value = v end return p end }
Citizen = { Await = function(p) return p.value end }
MySQL = {
    ready = function(cb) cb() end,
    query = { await = function() return {} end },
    single = { await = function() return nil end },
    update = { await = function() return 1 end },
}

local handlers = {}
function AddEventHandler(name, fn) handlers[name] = fn end

local live = {}
ESX = {
    Items = {},
    GetItems = function() return live end,
    GetWeaponLabel = function(n) return n end,
    GetConfig = function() return {} end,
}
exports = { raven_core = { getSharedObject = function() return ESX end } }

load_module("raven_lib/shared/domain/storage.lua")
load_module("raven_lib/adapters/storage.lua")
load_module("raven_lib/storage.lua")
local store = RavenStorage.new({ table = "t_items", key = "id" })
local data = { items = { bread = 4 }, weapons = {}, accounts = {} }

test("weight_follows_items_loaded_after_a_cold_start", function()
    eq(store:used(data, "weight"), 0)
    live = { bread = { name = "bread", label = "Bread", weight = 2, limit = -1 } }
    handlers["esx:ready"]()
    eq(store:used(data, "weight"), 8)
end)

test("an_empty_refresh_keeps_the_known_items", function()
    live = {}
    handlers["esx:ready"]()
    eq(store:used(data, "weight"), 8)
end)

test("a_core_item_refresh_resyncs_the_items", function()
    live = { bread = { name = "bread", label = "Fresh Bread", weight = 3, limit = 10 } }
    handlers["esx:itemsRefreshed"]()
    eq(store:used(data, "weight"), 12)
    eq(RavenStorage.item("bread").label, "Fresh Bread")
    eq(RavenStorage.item("bread").limit, 10)
end)
