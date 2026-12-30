local PAGES <const> = { "raven_admin", "raven_crafting", "raven_economy", "raven_gameshop", "raven_gangsystem", "raven_inventory", "raven_market" }

local bag

local function client(resource)
    bag = {
        { name = "bread", count = 3, weight = 1 },
        { name = "can__1_2", base = "can", count = 1, weight = 2 },
        { name = "can__1_5", base = "can", count = 2, weight = 2 },
    }
    Config = {}
    exports = { raven_core = {
        getSharedObject = function()
            return {
                GetPlayerData = function() return { inventory = bag, accounts = {}, loadout = {}, maxWeight = 30 } end,
                GetWeaponList = function() return {} end,
            }
        end,
        GetItemCatalog = function()
            return { bread = { "Bread" }, can = { "Can" }, can__1_2 = { "Can", 2, -1, "can" }, can__1_5 = { "Can", 2, -1, "can" } }
        end,
    } }
    load_module(resource .. "/config/functions/config.framework.client.lua")
end

test("every page has the same bar and hears of new pieces", function()
    for _, resource in ipairs(PAGES) do
        eq(__read(resource .. "/web/src/lib/uses.js"), __read("ui/uses.js"), resource)
        eq(__read(resource .. "/web/src/components/UsesBar.svelte"), __read("ui/UsesBar.svelte"), resource)
        if resource ~= "raven_inventory" then
            eq(__read(resource .. "/web/src/lib/pieces.svelte.js"), __read("ui/pieces.svelte.js"), resource)
        end
        eq(__read(resource .. "/fxmanifest.lua"):find('"@raven_core/lib/itempieces.lua"', 1, true) ~= nil, true, resource)
    end
end)

test("the pages count every piece for the main name, and a piece for itself", function()
    for _, resource in ipairs({ "raven_crafting", "raven_gameshop" }) do
        client(resource)
        local held = Config.FrameworkHeld()
        eq({ held["item:bread"], held["item:can"], held["item:can__1_2"], held["item:can__1_5"] }, { 3, 3, 1, 2 }, resource)
    end
    client("raven_market")
    local carried = Config.FrameworkBag()
    eq({ carried.weight, carried.have.can, carried.have.can__1_5, carried.have.bread }, { 9, 3, 2, 3 })
    client("raven_ambulance")
    eq({ Config.FrameworkCount("can"), Config.FrameworkCount("can__1_2"), Config.FrameworkCount("bread"), Config.FrameworkCount("fish") }, { 3, 1, 3, 0 })
    client("raven_skin")
    eq({ Config.FrameworkItemCount("can"), Config.FrameworkItemCount("can__1_2"), Config.FrameworkItemCount("bread") }, { 3, 1, 3 })
end)

test("the main name of an item that lost its uses counts with its old pieces", function()
    client("raven_crafting")
    bag[#bag + 1] = { name = "can", count = 4, weight = 2 }
    eq(Config.FrameworkHeld()["item:can"], 7)
end)

test("only the main name can be picked as a prize", function()
    client("raven_gangsystem")
    local names = {}
    for _, thing in ipairs(Config.FrameworkGoods()) do
        names[#names + 1] = thing.name
    end
    table.sort(names)
    eq(names, { "bread", "can" })
end)
