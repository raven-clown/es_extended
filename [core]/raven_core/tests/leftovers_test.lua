local handlers, world, printed, dropped, realPrint = {}, {}, {}, {}, print

local function boot(entities, actions)
    handlers, printed, dropped = {}, {}, {}
    world = { entities = {}, seats = {}, peds = { [7] = 107, [8] = 108 }, players = { [107] = true, [108] = true }, bans = {} }
    Config = { Accounts = {}, RateLimits = {}, AntiCheat = { Entities = entities, Actions = actions } }
    Core = {}
    ESX = { Players = {} }
    GetGameTimer = function() return 1000 end
    SetTimeout = function() end
    AddEventHandler = function(name, fn)
        handlers[name] = handlers[name] or {}
        table.insert(handlers[name], fn)
    end
    TriggerEvent = function(name, ...)
        for _, fn in ipairs(handlers[name] or {}) do fn(...) end
    end
    RegisterNetEvent = function() end
    TriggerClientEvent = function() end
    GetPlayerName = function(id) return "p" .. id end
    GetResourceState = function() return world.admin or "missing" end
    GetPlayerPed = function(id) return world.peds[id] or 0 end
    IsPedAPlayer = function(ped) return world.players[ped] == true end
    GetPedInVehicleSeat = function(vehicle, seat) return world.seats[vehicle] and world.seats[vehicle][seat] or 0 end
    DoesEntityExist = function(entity) return world.entities[entity] ~= nil end
    GetEntityType = function(entity) return world.entities[entity] end
    DeleteEntity = function(entity)
        world.entities[entity] = nil
        TriggerEvent("entityRemoved", entity)
    end
    DropPlayer = function(id) dropped[#dropped + 1] = { id, #printed } end
    print = function(line)
        printed[#printed + 1] = line
        if line:sub(1, 3) == "ok " or line:sub(1, 5) == "FAIL " then realPrint(line) end
    end
    exports = setmetatable({ raven_admin = { autoBan = function(_, id) world.bans[#world.bans + 1] = id return true end } }, { __call = function() end })
    for _, name in ipairs({ "guard", "leftovers", "punish" }) do
        load_module(("raven_core/server/modules/%s.lua"):format(name))
    end
end

local function spawn(entity, kind, playerId)
    Core.Leftovers.forget(entity)
    if playerId then
        Core.Leftovers.expect(entity, playerId)
    end
    world.entities[entity] = kind
    TriggerEvent("entityCreated", entity)
end

test("nothing_is_tracked_until_it_is_turned_on", function()
    boot({}, { teleport = "kick" })
    eq({ Core.Leftovers, handlers.entityCreated }, {})
    Core.Flag(7, "teleport")
    eq(#dropped, 1)
    boot({ CleanUp = true, Enabled = false })
    eq(Core.Leftovers, nil)
end)

test("a_kick_deletes_only_what_that_player_created", function()
    boot({ CleanUp = true }, { teleport = "kick" })
    spawn(1, 1, 7)
    spawn(2, 2, 7)
    spawn(3, 3, 7)
    spawn(4, 3, 8)
    spawn(5, 2)
    Core.Flag(7, "teleport")
    eq(world.entities, { [4] = 3, [5] = 2 })
    eq(dropped, { { "7", 3 } })
    eq(printed[3], "cheat action: 3 entities that p7 (id 7) created were deleted")
end)

test("a_ban_deletes_too_and_a_log_does_not", function()
    boot({ CleanUp = true }, { explosion = "ban" })
    world.admin = "started"
    spawn(1, 3, 7)
    Core.Flag(7, "teleport")
    eq(world.entities, { [1] = 3 })
    Core.Flag(7, "explosion")
    eq({ world.entities, world.bans }, { { [1] = 3 }, { 7 } }, "the ban is still being written")
    spawn(2, 2, 7)
    world.seats, world.peds[7] = { [2] = { [-1] = 107 } }, nil
    source = 7
    TriggerEvent("playerDropped")
    eq(world.entities, {})
end)

test("a_ban_resource_that_drops_at_once_is_cleaned_up_after", function()
    boot({ CleanUp = true }, { explosion = "ban" })
    world.admin = "started"
    exports.raven_admin.autoBan = function(_, id)
        source = id
        TriggerEvent("playerDropped")
        return true
    end
    spawn(1, 3, 7)
    Core.Flag(7, "explosion")
    eq(world.entities, {})
    exports.raven_admin.autoBan = function() return false, "off" end
    spawn(2, 3, 8)
    Core.Flag(8, "explosion")
    eq({ world.entities, #dropped }, { {}, 1 })
end)

test("what_is_on_its_way_goes_when_it_arrives", function()
    boot({ CleanUp = true })
    spawn(1, 3, 7)
    Core.Leftovers.expect(2, 7)
    Core.Leftovers.expect(3, 8)
    eq(Core.Leftovers.clear(7), 2)
    world.entities = { [2] = 3, [3] = 3 }
    TriggerEvent("entityCreated", 2)
    TriggerEvent("entityCreated", 3)
    eq(world.entities, { [3] = 3 })
    spawn(2, 3, 8)
    eq(world.entities, { [2] = 3, [3] = 3 })
end)

test("staff_the_ban_resource_leaves_alone_keeps_everything", function()
    boot({ CleanUp = true }, { explosion = "ban" })
    world.admin = "started"
    spawn(1, 3, 7)
    Core.Flag(7, "explosion")
    GetGameTimer = function() return 1000 + 30000 end
    source = 7
    TriggerEvent("playerDropped")
    eq(world.entities, { [1] = 3 })
end)

test("a_vehicle_with_somebody_else_in_it_stays", function()
    boot({ CleanUp = true })
    spawn(1, 2, 7)
    spawn(2, 2, 7)
    spawn(3, 2, 7)
    world.seats = { [1] = { [-1] = 107 }, [2] = { [-1] = 107, [2] = 108 }, [3] = { [-1] = 555 } }
    eq({ Core.Leftovers.clear(7), world.entities }, { 2, { [2] = 2 } })
end)

test("a_handle_that_is_used_again_belongs_to_nobody", function()
    boot({ CleanUp = true })
    spawn(1, 3, 7)
    DeleteEntity(1)
    spawn(1, 3)
    Core.Leftovers.expect(2, 7)
    Core.Leftovers.forget(2)
    world.entities[2] = 3
    TriggerEvent("entityCreated", 2)
    eq({ Core.Leftovers.clear(7), world.entities }, { 0, { [1] = 3, [2] = 3 } })
end)

test("only_what_a_client_made_without_a_permission_is_deleted", function()
    boot({ CleanUp = true, Lockdown = "inactive" }, { teleport = "kick" })
    local owners, cancelled = {}, 0
    Config.Functions = { Server = {}, Client = {} }
    CreateThread = function() end
    SetConvar = function() end
    AddStateBagChangeHandler = function() end
    GetEntityModel = function(entity) return entity end
    GetEntityPopulationType = function() return 7 end
    GetVehicleType = function() return "automobile" end
    NetworkGetEntityOwner = function(entity) return owners[entity] end
    NetworkGetFirstEntityOwner = NetworkGetEntityOwner
    CancelEvent = function() cancelled = cancelled + 1 end
    Config.AntiCheat.Entities.Peds = { Mode = "block" }
    joaat = function(name) return #name * 1000 end
    --@ The runner has no hashes in backticks
    assert(load((__read("raven_core/server/modules/anticheat.lua"):gsub("`([^`]+)`", 'joaat("%1")'))))()
    local function make(entity, kind, owner)
        world.entities[entity], owners[entity] = kind, owner
        local before = cancelled
        TriggerEvent("entityCreating", entity)
        if cancelled == before then
            TriggerEvent("entityCreated", entity)
        end
    end
    Core.AuthorizeEntity(7, 12)
    Core.AllowServerEntity(13)
    make(11, 2, 7)
    make(12, 2, 7)
    make(13, 2, 7)
    make(14, 1, 7)
    make(15, 2, 0)
    make(16, 3, 8)
    eq(cancelled, 1)
    eq(Core.Leftovers.clear(7), 1)
    eq(world.entities[11], nil)
    eq({ world.entities[12], world.entities[13], world.entities[15], world.entities[16] }, { 2, 2, 2, 3 })
end)
