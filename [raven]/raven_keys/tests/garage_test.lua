local timer, queries, plates, models, first = 0, {}, {}, {}, {}
local rows, handlers = {}, {}

function AddEventHandler(name, fn)
    handlers[name] = fn
end

function GetEntityType()
    return 2
end

function GetGameTimer()
    return timer
end

function GetEntityModel(e)
    return models[e]
end

function GetHashKey(name)
    return name == "adder" and -1216765807 or 0
end

function NetworkGetFirstEntityOwner(e)
    return first[e] or 1
end

function DoesEntityExist(e)
    return plates[e] ~= nil
end

function GetVehicleNumberPlateText(e)
    return plates[e]
end

function GetResourceState()
    return "started"
end

json = {
    decode = function(text)
        if text == "adder" then
            return { model = "adder" }
        end
        local n = tonumber(text)
        if not n then
            error("bad json")
        end
        return { model = n }
    end,
}

load_module("raven_keys/shared/domain/rights.lua")

local function garage(name)
    timer, queries, plates, models, rows, first, handlers = 0, {}, {}, {}, {}, {}, {}
    Config = { Extensions = { garage = name, garageCache = 30 } }
    function Config.DatabaseVehicle(plate)
        queries[#queries + 1] = plate
        return rows[plate]
    end
    load_module("raven_keys/bridge/garage.lua")
end

test("unknown_garage_name_stops_the_resource", function()
    Config = { Extensions = { garage = "typo" } }
    eq(pcall(load_module, "raven_keys/bridge/garage.lua"), false)
end)

test("raven_garage_is_asked_through_its_exports", function()
    exports = {
        raven_garage = {
            keyOf = function(_, identifier, plate)
                return { role = "owner", owner = identifier, plate = plate }
            end,
            isIssued = function(_, entity)
                return entity == 5
            end,
        },
    }
    garage("raven_garage")
    eq(Garage.key("a", "AB1"), { role = "owner", owner = "a", plate = "AB1" })
    eq(Garage.fits(5, "AB1", 1), true)
    eq(Garage.fits(6, "AB1", 1), false)
    eq(queries, {})
end)

test("owned_vehicles_gives_the_owner_a_key_and_caches_the_row", function()
    garage("owned_vehicles")
    rows.AB1 = { owner = "a", vehicle = "adder" }
    eq(Garage.key("a", "AB1"), { role = "owner", owner = "a" })
    eq(Garage.key("b", "AB1"), nil)
    eq(#queries, 1)
    timer = 30000
    Garage.key("a", "AB1")
    eq(#queries, 2)
end)

test("a_missing_plate_is_cached_too", function()
    garage("owned_vehicles")
    eq(Garage.key("a", "NONE"), nil)
    eq(Garage.key("a", "NONE"), nil)
    eq(#queries, 1)
end)

test("owned_vehicles_refuses_another_model_with_the_same_plate", function()
    garage("owned_vehicles")
    rows.AB1 = { owner = "a", vehicle = "adder" }
    plates[1], models[1] = "AB1", 42
    plates[2], models[2] = "AB1", -1216765807
    eq(Garage.fits(1, "AB1", 1), false)
    eq(Garage.fits(2, "AB1", 1), true)
end)

test("owned_vehicles_keeps_to_one_vehicle_per_plate", function()
    garage("owned_vehicles")
    rows.AB1 = { owner = "a", vehicle = "7" }
    plates[1], models[1] = "AB1", 7
    plates[2], models[2] = "AB1", 7
    eq(Garage.fits(1, "AB1", 1), true)
    eq(Garage.fits(2, "AB1", 1), false)
    plates[1] = nil
    eq(Garage.fits(2, "AB1", 1), true)
end)

test("a_row_without_a_readable_model_fits_nothing", function()
    garage("owned_vehicles")
    rows.AB1 = { owner = "a", vehicle = "not json" }
    plates[1], models[1] = "AB1", 7
    eq(Garage.fits(1, "AB1", 1), false)
end)

test("a_cached_owner_is_read_again_before_getting_a_key", function()
    garage("owned_vehicles")
    rows.AB1 = { owner = "a", vehicle = "7" }
    eq(Garage.key("a", "AB1"), { role = "owner", owner = "a" })
    rows.AB1 = { owner = "b", vehicle = "7" }
    eq(Garage.key("a", "AB1"), nil)
    eq(#queries, 2)
    eq(Garage.key("b", "AB1"), { role = "owner", owner = "b" })
end)

test("a_vehicle_another_player_spawned_is_refused", function()
    garage("owned_vehicles")
    rows.AB1 = { owner = "a", vehicle = "7" }
    plates[1], models[1], first[1] = "AB1", 7, 9
    eq(Garage.fits(1, "AB1", 1), false)
end)

test("vehicles_the_server_spawned_are_accepted", function()
    for _, server in ipairs({ -1, 0, 65535 }) do
        garage("owned_vehicles")
        rows.AB1 = { owner = "a", vehicle = "7" }
        plates[1], models[1], first[1] = "AB1", 7, server
        eq(Garage.fits(1, "AB1", 4), true)
    end
end)

test("a_known_vehicle_stays_open_after_the_owner_reconnects", function()
    garage("owned_vehicles")
    rows.AB1 = { owner = "a", vehicle = "7" }
    plates[1], models[1], first[1] = "AB1", 7, 1
    eq(Garage.fits(1, "AB1", 1), true)
    eq(Garage.fits(1, "AB1", 5), true)
end)

test("sweep_forgets_a_vehicle_that_is_gone", function()
    garage("owned_vehicles")
    rows.AB1 = { owner = "a", vehicle = "7" }
    plates[1], models[1], first[1] = "AB1", 7, 1
    eq(Garage.fits(1, "AB1", 1), true)
    plates[1] = nil
    Garage.sweep()
    plates[1], first[1] = "AB1", 9
    eq(Garage.fits(1, "AB1", 1), false)
end)

test("a_spawner_who_left_is_still_remembered", function()
    garage("owned_vehicles")
    rows.AB1 = { owner = "a", vehicle = "7" }
    plates[1], models[1], first[1] = "AB1", 7, 9
    handlers.entityCreated(1)
    first[1] = -1
    eq(Garage.fits(1, "AB1", 1), false)
end)

test("a_removed_vehicle_is_forgotten", function()
    garage("owned_vehicles")
    rows.AB1 = { owner = "a", vehicle = "7" }
    plates[1], models[1], first[1] = "AB1", 7, 9
    handlers.entityCreated(1)
    handlers.entityRemoved(1)
    first[1] = 1
    eq(Garage.fits(1, "AB1", 1), true)
end)

test("raven_garage_does_not_watch_spawns", function()
    garage("raven_garage")
    eq(handlers, {})
end)
