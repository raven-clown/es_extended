local events, registered, sent, bags, locks, gone = {}, {}, {}, {}, {}, {}
local timer, firstOwner = 0, 1

local vector = {}
vector.__sub = function()
    return setmetatable({}, vector)
end
vector.__len = function()
    return 1.0
end

function RegisterNetEvent(name, fn)
    events[name] = fn
end

function AddEventHandler() end

function CreateThread() end

function TriggerClientEvent(name, _, a, b)
    sent[#sent + 1] = { name, a, b }
end

function GetGameTimer()
    return timer
end

function GetPlayerPed()
    return 100
end

function GetEntityCoords()
    return setmetatable({}, vector)
end

function GetPlayerRoutingBucket()
    return 0
end

function GetEntityRoutingBucket()
    return 0
end

function NetworkGetEntityFromNetworkId(id)
    return id
end

function NetworkGetFirstEntityOwner()
    return firstOwner
end

function DoesEntityExist(e)
    return not gone[e]
end

function GetEntityType()
    return 2
end

function GetEntityModel()
    return 7
end

function GetVehicleNumberPlateText()
    return " ab1 "
end

function GetVehicleDoorLockStatus()
    return 1
end

function SetVehicleDoorsLocked(e, value)
    locks[e] = value
end

function GetResourceState()
    return "missing"
end

function Entity(e)
    local state = bags[e] or {}
    bags[e] = state
    state.set = function(self, key, value)
        self[key] = value
    end
    return { state = state }
end

json = {
    decode = function()
        return { model = 7 }
    end,
}

local identifier = "a"

exports = setmetatable({
    raven_core = {
        getSharedObject = function()
            return {
                GetPlayerFromId = function()
                    return { identifier = identifier }
                end,
            }
        end,
    },
}, {
    __call = function(_, name, fn)
        registered[name] = fn
    end,
})

local onQuery

MySQL = {
    single = {
        await = function()
            if onQuery then
                onQuery()
            end
            return { owner = "a", vehicle = "{}" }
        end,
    },
}

load_module("raven_lib/shared/domain/notice.lua")
load_module("raven_lib/adapters/hooks.lua")
for _, file in ipairs({
    "config/config.general.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "config/config.extensions.lua",
    "config/config.database.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "shared/domain/rights.lua",
}) do
    load_module("raven_keys/" .. file)
end
Config.Extensions.garage = "owned_vehicles"
load_module("raven_keys/bridge/garage.lua")
load_module("raven_keys/server/main.lua")

local function press(as)
    identifier = as
    timer = timer + 100000
    sent = {}
    source = 1
    events["raven_keys:toggle"]({ 11 })
end

local function said(row)
    return { RavenNotice.new(Config.Locale).read(table.unpack(row, 2)) }
end

test("a_copied_plate_on_another_players_vehicle_stays_shut", function()
    firstOwner = 9
    press("a")
    eq(locks[11], nil)
    eq(#sent, 1)
    eq(said(sent[1]), { Config.Locale.not_issued, "error", "not_issued" })
    firstOwner = 1
end)

test("the_owner_locks_their_vehicle", function()
    press("a")
    eq(locks[11], 2)
    eq(sent[1], { "raven_keys:done", 11, true })
    eq(said(sent[2]), { "Locked AB1", "info", "locked" })
end)

test("a_stranger_is_told_there_is_no_vehicle", function()
    press("b")
    eq(#sent, 1)
    eq(said(sent[1]), { Config.Locale.none, "error", "none" })
end)

test("exports_answer_from_the_same_table", function()
    eq(registered.hasKey("a", "ab1"), true)
    eq(registered.hasKey("b", "ab1"), false)
end)

test("a_vehicle_deleted_during_the_lookup_is_left_alone", function()
    locks, onQuery = {}, function()
        gone[11] = true
    end
    timer = timer + 100000
    press("a")
    eq(locks[11], nil)
    gone, onQuery = {}, nil
end)

test("a_hook_can_stop_the_lock_and_say_why", function()
    locks, gone = {}, {}
    local asked
    Config.Hooks.WillToggle = function(playerId, entity, plate, locked)
        asked = { playerId, entity, plate, locked }
        return false, "far"
    end
    press("a")
    eq(type(asked), "table")
    eq({ asked[1], asked[2], asked[3] }, { 1, 11, "AB1" })
    eq(locks[11], nil)
    eq(#sent, 1)
    Config.Hooks.WillToggle = nil
end)

test("a_given_key_and_what_it_opened_are_written_down", function()
    locks, bags = {}, {}
    local written = {}
    GetResourceState = function() return "started" end
    GetInvokingResource = function() return "a_shop" end
    exports.raven_logs = { log = function(_, entry) written[#written + 1] = entry end }
    eq(registered.giveKey("b", "ab1", 60), true)
    press("b")
    eq(registered.removeKey("b", "ab1"), true)
    press("a")
    GetResourceState = function() return "missing" end
    exports.raven_logs = nil
    eq(#written, 3, "opening their own car is off in the config")
    eq({ written[1].event, written[1].target, written[1].actor, written[1].refs }, { "keys:key_given", "b", nil, { "plate:AB1" } })
    eq({ written[2].event, written[2].message, written[2].actor, written[2].refs }, { "keys:key_used", "locked AB1 (given)", 1, { "plate:AB1" } })
    eq({ written[3].event, written[3].message }, { "keys:key_taken", "b lost the key for AB1 to a_shop" })
end)

test("keep_inside_uses_the_lock_that_holds_people_in", function()
    locks, bags = {}, {}
    Config.KeepInside = true
    press("a")
    eq(locks[11], 4)
    Config.KeepInside = false
end)
