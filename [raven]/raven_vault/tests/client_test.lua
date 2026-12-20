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

function GetCurrentResourceName() return "raven_vault" end
function AddEventHandler(name, fn) world.handlers[name] = fn end
function RegisterNetEvent(name, fn) world.handlers[name] = fn or world.handlers[name] end
function TriggerServerEvent(name, ...) world.sent[#world.sent + 1] = { name, ... } end
function CreateThread(fn) world.threads[#world.threads + 1] = coroutine.create(fn) end
function Wait() coroutine.yield() end
function PlayerPedId() return 1 end
function GetEntityCoords() return world.pos end
function IsEntityDead() return false end
function IsPedInAnyVehicle() return false end
function IsPauseMenuActive() return false end
function AddBlipForCoord() world.blips = world.blips + 1 return world.blips end
function RemoveBlip() world.blips = world.blips - 1 end
function SetBlipSprite() end
function SetBlipColour() end
function SetBlipScale() end
function SetBlipDisplay() end
function SetBlipAsShortRange() end
function BeginTextCommandSetBlipName() end
function AddTextComponentSubstringPlayerName() end
function EndTextCommandSetBlipName() end

local ESX = {
    GetPlayerData = function() return { job = world.job } end,
    IsPlayerLoaded = function() return true end,
    RegisterInput = function(command, _, _, key, onPress) world.input = { command, key, onPress } end,
    ShowNotification = function(text, kind) world.notes[#world.notes + 1] = { text, kind } end,
    TextUI = function(text) world.text = text end,
    HideUI = function() world.text = nil end,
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

local HOME = vector3(-1082.07, -247.79, 37.76)
local ARMORY = vector3(451.83, -973.23, 30.69)

local function load()
    world = { handlers = {}, sent = {}, notes = {}, threads = {}, blips = 0, pos = vector3(0.0, 0.0, 0.0), job = { name = "unemployed", grade = 0 } }
    Config, RavenPoints, RavenPointsRules, RavenPointsAdapter = nil, nil, nil, nil
    local manifest = __read("raven_vault/fxmanifest.lua")
    for _, block in ipairs({ "shared_scripts", "client_scripts" }) do
        for _, path in ipairs(scripts(manifest, block)) do
            load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_vault/" .. path)
        end
    end
    world.handlers.onClientResourceStart("raven_vault")
    world.scan = world.threads[1]
end

local function stand(pos)
    world.pos = pos
    assert(coroutine.resume(world.scan))
end

local function press()
    world.input[3]()
end

test("standing_at_a_vault_shows_the_prompt_and_the_key_opens_it", function()
    load()
    eq({ world.input[1], world.input[2] }, { "raven_vault", "E" })
    eq(world.blips, 1)
    stand(HOME)
    eq(world.text, "[E] Personal vault")
    press()
    eq(world.sent, { { "raven_vault:open", "personal", 1 } })
end)

test("a_job_vault_shows_only_to_its_job", function()
    load()
    stand(ARMORY)
    press()
    eq(world.sent, {})
    world.handlers["esx:setJob"]({ name = "police", grade = 0 })
    stand(ARMORY)
    press()
    eq(world.sent, { { "raven_vault:open", "police", 1 } })
end)

test("loading_a_character_takes_its_job", function()
    load()
    world.handlers["esx:playerLoaded"]({ job = { name = "ambulance", grade = 0 } })
    stand(vector3(306.45, -601.41, 43.28))
    press()
    eq(world.sent, { { "raven_vault:open", "ambulance", 1 } })
end)

test("the_hook_and_an_open_inventory_stop_the_key", function()
    load()
    stand(HOME)
    world.busy = true
    press()
    world.busy = false
    Config.Hooks.CanOpen = function() return false end
    press()
    eq(world.sent, {})
end)

test("an_opened_vault_shows_in_the_inventory_and_passes_moves_back", function()
    load()
    world.handlers["raven_vault:opened"]("player:x", { i = {} }, {}, "Police armory  0 / 500", "Police armory", nil, "Police armory")
    eq({ world.container.id, world.container.icon }, { "vault:player:x", "lucide:vault" })
    world.handlers["raven_vault:update"]("player:x", {}, "1 / 500")
    eq({ world.patched[1], world.patched[3] }, { "vault:player:x", "Police armory  1 / 500" })
    world.handlers["raven_vault:update"]("player:x", {})
    eq(world.patched[3], nil)
    world.handlers["raven_inventory:containerAction"]("vault:player:x", "put", "items", "bread", 1)
    eq(world.sent[#world.sent], { "raven_vault:action", "put", "items", "bread", 1 })
    world.handlers["raven_inventory:containerClosed"]("vault:player:x")
    eq(world.sent[#world.sent], { "raven_vault:close" })
end)

test("the_server_closing_it_says_why", function()
    load()
    world.handlers["raven_vault:opened"]("player:x", {}, {}, "t", "l")
    world.handlers["raven_vault:closed"]("You are too far")
    eq(world.closed, true)
    eq(world.notes, { { "You are too far", "error" } })
end)

test("a_refused_container_tells_the_server", function()
    load()
    world.refuse = true
    world.handlers["raven_vault:opened"]("player:x", {}, {}, "t", "l")
    eq(world.sent, { { "raven_vault:close" } })
end)
