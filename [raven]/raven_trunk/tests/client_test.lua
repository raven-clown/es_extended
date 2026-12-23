local V = {}
V.__index = V
V.__sub = function(a, b)
    return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, V)
end
V.__len = function(a)
    return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z)
end

function vector3(x, y, z)
    return setmetatable({ x = x, y = y, z = z }, V)
end

local world

function GetCurrentResourceName() return "raven_trunk" end
function AddEventHandler(name, fn) world.handlers[name] = fn end
function RegisterNetEvent(name, fn) world.handlers[name] = fn or world.handlers[name] end
function RegisterCommand(command, onPress) world.input = { command, nil, onPress } end
function RegisterKeyMapping(_, _, _, key) world.input[2] = key end
function TriggerEvent(name, text, kind)
    if name == "esx:showNotification" then world.notes[#world.notes + 1] = { text, kind } end
end
function TriggerServerEvent(name, ...) world.sent[#world.sent + 1] = { name, ... } end
function PlayerPedId() return 1 end
function IsPedInAnyVehicle() return world.driving end
function IsEntityDead() return false end
function IsPauseMenuActive() return false end
function GetEntityCoords(entity) return world.coords[entity] end
function GetEntityBoneIndexByName() return -1 end
function GetModelDimensions() return vector3(0.0, -2.0, 0.0) end
function GetEntityModel() return 1 end
function GetVehicleNumberPlateText() return " abc 1 " end
function GetIsDoorValid() return world.boot ~= false end
function GetOffsetFromEntityInWorldCoords(entity, _, y) local c = world.coords[entity] return vector3(c.x, c.y + y, c.z) end
function GetGamePool() return world.vehicles end
function NetworkGetEntityIsNetworked() return true end
function VehToNet(vehicle) return vehicle + 1000 end
function NetworkDoesEntityExistWithNetworkId() return true end
function NetToVeh(netId) return netId - 1000 end
function DoesEntityExist() return true end
function SetVehicleDoorOpen(vehicle) world.doors[vehicle] = "open" end
function SetVehicleDoorShut(vehicle) world.doors[vehicle] = "shut" end

local ESX = {
    Game = { GetVehiclesInArea = function() return world.vehicles end },
}

exports = {
    raven_core = { getSharedObject = function() return ESX end },
    raven_inventory = {
        isOpen = function() return world.busy end,
        openContainer = function(_, data) world.container = data return not world.refuse end,
        patchContainer = function(_, id, snapshot, title) world.patched = { id, snapshot, title } end,
        close = function() world.closed = true end,
    },
}

local function scripts(manifest, block)
    local list = {}
    for path in manifest:match(block .. "%s*(%b{})"):gmatch('"([^"]+)"') do
        list[#list + 1] = path
    end
    return list
end

local function load()
    world = {
        handlers = {}, sent = {}, notes = {}, doors = {}, vehicles = { 20 },
        coords = { [1] = vector3(0.0, -3.0, 0.0), [20] = vector3(0.0, 0.0, 0.0) },
    }
    Config = nil
    local manifest = __read("raven_trunk/fxmanifest.lua")
    for _, block in ipairs({ "shared_scripts", "client_scripts" }) do
        for _, path in ipairs(scripts(manifest, block)) do
            load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_trunk/" .. path)
        end
    end
end

local function press()
    world.input[3]()
end

test("the_key_asks_for_the_trunk_behind", function()
    load()
    eq({ world.input[1], world.input[2] }, { "raven_trunk", "H" })
    press()
    eq(world.sent, { { "raven_trunk:open", 1020 } })
end)

test("nothing_behind_says_so", function()
    load()
    world.coords[1] = vector3(0.0, 30.0, 0.0)
    press()
    eq(world.sent, {})
    eq(world.notes, { { Config.Locale.no_vehicle, "error" } })
end)

test("the_key_does_nothing_in_a_vehicle_or_with_the_inventory_open", function()
    load()
    world.driving = true
    press()
    world.driving, world.busy = false, true
    press()
    eq(world.sent, {})
end)

test("an_opened_trunk_shows_in_the_inventory_and_passes_moves_back", function()
    load()
    world.handlers["raven_trunk:opened"]("ABC", { i = {} }, "0 / 50", 1020, nil, 12)
    eq({ world.container.id, world.container.title, world.container.icon, world.container.slots }, { "trunk:ABC", "ABC  0 / 50", "mdi:car-back", 12 })
    eq(world.doors[20], "open")
    world.handlers["raven_trunk:update"]("ABC", { i = { bread = 1 } }, "1 / 50")
    eq({ world.patched[1], world.patched[3] }, { "trunk:ABC", "ABC  1 / 50" })
    world.handlers["raven_inventory:containerAction"]("trunk:ABC", "put", "items", "bread", 1)
    eq(world.sent[#world.sent], { "raven_trunk:action", "put", "items", "bread", 1 })
    world.handlers["raven_inventory:containerClosed"]("trunk:ABC")
    eq(world.sent[#world.sent], { "raven_trunk:close" })
    eq(world.doors[20], "shut")
end)

test("the_server_closing_it_shuts_the_door_and_says_why", function()
    load()
    world.handlers["raven_trunk:opened"]("ABC", {}, nil, 1020)
    world.handlers["raven_trunk:closed"](RavenNotice.new(Config.Locale).pack("too_far", "error"))
    eq({ world.doors[20], world.closed }, { "shut", true })
    eq(world.notes, { { Config.Locale.too_far, "error" } })
end)

test("a_refused_container_tells_the_server", function()
    load()
    world.refuse = true
    world.handlers["raven_trunk:opened"]("ABC", {}, nil, 1020)
    eq(world.sent, { { "raven_trunk:close" } })
end)
