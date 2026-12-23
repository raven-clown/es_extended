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
function RegisterCommand(command, onPress) world.input = { command, nil, onPress } end
function RegisterKeyMapping(_, _, _, key) world.input[2] = key end
function TriggerEvent(name, text, kind)
    if name == "esx:showNotification" then world.notes[#world.notes + 1] = { text, kind } end
end
function GetResourceState(name) return name == "raven_notify" and world.without and "missing" or "started" end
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
}

exports = {
    esx_textui = {
        TextUI = function(_, text) world.text = "old " .. text end,
        HideUI = function() world.text = nil end,
    },
    raven_notify = {
        prompt = function(_, note) world.text = note.text end,
        hidePrompt = function() world.text = nil end,
        progress = function(_, options) world.bar = options return world.result end,
    },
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
    local before = #world.threads
    assert(coroutine.resume(world.scan))
    for i = before + 1, #world.threads do
        assert(coroutine.resume(world.threads[i]))
    end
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

test("the_text_ui_shows_the_prompt_without_raven_notify", function()
    load()
    world.without = true
    stand(HOME)
    eq(world.text, "old [E] Personal vault")
    stand(vector3(0.0, 0.0, 0.0))
    eq(world.text, nil)
end)

test("the_bar_of_a_vault_says_whether_it_ran_to_the_end", function()
    load()
    world.result = true
    eq(Config.Hooks.Progress("Opening", 3000), true)
    eq(world.bar, { label = "Opening", duration = 3000, freeze = true })
    world.result = false
    eq(Config.Hooks.Progress("Opening", 3000), false)
    world.result = nil
    eq(Config.Hooks.Progress("Opening", 3000), false, "another bar is running")
end)

test("the_hooks_can_swap_the_text_and_show_another_one_on_the_way_out", function()
    load()
    local seen = {}
    RavenPoints.showText = function(text, point) seen[#seen + 1] = "show " .. text .. " " .. point.key end
    RavenPoints.hideText = function(point) seen[#seen + 1] = "hide " .. point.key end
    RavenPoints.entered = function(point) seen[#seen + 1] = "entered " .. point.key end
    RavenPoints.exited = function(point) seen[#seen + 1] = "exited " .. point.key end
    stand(HOME)
    stand(vector3(0.0, 0.0, 0.0))
    stand(vector3(0.0, 0.0, 0.0))
    eq(seen, { "show [E] Personal vault personal", "entered personal", "hide personal", "exited personal" })
end)

test("a_broken_text_hook_does_not_stop_the_points", function()
    load()
    local printed = 0
    local real = print
    print = function() printed = printed + 1 end
    RavenPoints.showText = function() error("no such resource") end
    stand(HOME)
    print = real
    eq(printed, 1)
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
    world.handlers["raven_vault:opened"]("player:x", "police", { i = {} }, "0 / 500")
    eq({ world.container.id, world.container.icon, world.container.title }, { "vault:player:x", Config.Vaults.police.icon or "lucide:vault", Config.Vaults.police.label .. "  0 / 500" })
    eq(world.container.block.items, { type = Config.Vaults.police.rules.items.type, list = Config.Vaults.police.rules.items.list })
    world.handlers["raven_vault:update"]("player:x", {}, "1 / 500")
    eq({ world.patched[1], world.patched[3] }, { "vault:player:x", Config.Vaults.police.label .. "  1 / 500" })
    world.handlers["raven_vault:update"]("player:x", {})
    eq(world.patched[3], nil)
    world.handlers["raven_inventory:containerAction"]("vault:player:x", "put", "items", "bread", 1)
    eq(world.sent[#world.sent], { "raven_vault:action", "put", "items", "bread", 1 })
    world.handlers["raven_inventory:containerClosed"]("vault:player:x")
    eq(world.sent[#world.sent], { "raven_vault:close" })
end)

test("the_server_closing_it_says_why", function()
    load()
    world.handlers["raven_vault:opened"]("player:x", "police", {})
    world.handlers["raven_vault:closed"](RavenNotice.new(Config.Locale).pack("too_far", "error"))
    eq(world.closed, true)
    eq(world.notes, { { Config.Locale.too_far, "error" } })
end)

test("a_refused_container_tells_the_server", function()
    load()
    world.refuse = true
    world.handlers["raven_vault:opened"]("player:x", "police", {})
    eq(world.sent, { { "raven_vault:close" } })
end)
