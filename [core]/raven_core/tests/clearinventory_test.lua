local function commands()
    local registered = {}
    Config = {}
    Core = {}
    ESX = { RegisterCommand = function(name, _, fn) registered[type(name) == "table" and name[1] or name] = fn end }
    TranslateCap = function(key) return key end
    Translate = TranslateCap
    load_module("raven_core/server/modules/commands.lua")
    return registered
end

test("clearinventory_empties_every_item_of_the_target", function()
    local cmd = commands().clearinventory
    local cleared, events = {}, {}
    local target = {
        inventory = {
            bread = { name = "bread", count = 3 },
            water = { name = "water", count = 1 },
            aed = { name = "aed", count = 0 },
        },
    }
    target.setInventoryItem = function(name, count)
        cleared[#cleared + 1] = name .. "=" .. count
        target.inventory[name] = nil
        return true
    end
    TriggerEvent = function(name, who) events[#events + 1] = { name, who == target } end

    cmd(nil, { playerId = target })

    table.sort(cleared)
    eq(cleared, { "bread=0", "water=0" })
    eq(events, { { "esx:playerInventoryCleared", true } })
end)
