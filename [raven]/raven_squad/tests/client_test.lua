local world

local V = {}
V.__index = V
local function vec(x, y, z) return setmetatable({ x = x, y = y, z = z }, V) end

local function boot(change)
    world = { exported = {}, events = {}, threads = {}, now = 10000, blips = {}, count = 0, near = {}, sent = {}, dressed = 0 }
    local function set(field)
        return function(blip, value) world.blips[blip][field] = value end
    end
    vector3 = vec
    GetCurrentResourceName = function() return "raven_squad" end
    AddEventHandler = function(name, fn) world.events[name] = fn end
    RegisterNetEvent = AddEventHandler
    TriggerServerEvent = function(name) world.sent[#world.sent + 1] = name end
    GetGameTimer = function() return world.now end
    PlayerId = function() return 0 end
    GetPlayerServerId = function() return 1 end
    GetPlayerFromServerId = function(id) return world.near[id] and id or -1 end
    GetPlayerPed = function(player) return player + 100 end
    DoesEntityExist = function(ped) return world.near[ped - 100] and 1 or false end
    GetEntityCoords = function(ped) return vec(world.near[ped - 100], 0.0, 0.0) end
    GetEntityHeading = function() return 45.4 end
    GetVehiclePedIsIn = function() return 0 end
    IsRadarHidden = function() return world.hidden and 1 or false end
    IsPauseMenuActive = function() return false end
    AddBlipForCoord = function(x)
        world.count = world.count + 1
        world.blips[world.count] = { x = x }
        return world.count
    end
    RemoveBlip = function(blip) world.blips[blip] = nil end
    SetBlipCoords = set("x")
    SetBlipSprite = function(blip, sprite) world.dressed = world.dressed + 1 world.blips[blip].sprite = sprite end
    SetBlipScale, SetBlipColour, SetBlipAlpha, SetBlipDisplay = set("scale"), set("color"), set("alpha"), set("display")
    SetBlipAsShortRange, SetBlipFlashes, SetBlipCategory, SetBlipRotation = set("short"), set("flash"), set("category"), set("rotation")
    ShowHeadingIndicatorOnBlip, SetBlipShowCone = set("arrow"), set("cone")
    BeginTextCommandSetBlipName = function() end
    AddTextComponentSubstringPlayerName = function(text) world.text = text end
    EndTextCommandSetBlipName = function(blip) world.blips[blip].text = world.text end
    RegisterFontFile, RegisterFontId = function(file) world.font = file end, function() end
    CreateThread = function(fn)
        local thread = coroutine.create(fn)
        world.threads[#world.threads + 1] = thread
        assert(coroutine.resume(thread))
    end
    Wait = function(ms) world.waits = ms coroutine.yield() end
    exports = setmetatable({}, { __call = function(_, name, fn) world.exported[name] = fn end })
    Config = nil
    for _, path in ipairs({
        "raven_lib/adapters/hooks.lua", "raven_squad/config/config.general.lua", "raven_squad/config/config.blips.lua",
        "raven_squad/config/squads/jobs.lua", "raven_squad/config/squads/teams.lua",
        "raven_squad/shared/domain/wire.lua", "raven_squad/shared/domain/book.lua",
        "raven_squad/config/functions/config.functions.client.lua", "raven_squad/shared/domain/board.lua",
    }) do
        load_module(path)
    end
    --@ The numbers below are places in the list of these squads
    Config.Squads.gang = nil
    if change then change(Config) end
    load_module("raven_squad/client/blips.lua")
    load_module("raven_squad/client/main.lua")
end

local function fire(name, ...) world.events["raven_squad:" .. name](...) end

local function at(id, x, change)
    local record = { x = x, y = 0.0, z = 0.0, heading = 90.0, kind = 1, dead = false }
    for key, value in pairs(change or {}) do record[key] = value end
    return SquadWire.pack(id, record)
end

local function step(ms)
    world.now = world.now + ms
    assert(coroutine.resume(world.threads[1]))
end

local AMBULANCE <const>, POLICE <const>, TEAM <const> = 1, 2, 3

test("members_get_a_blip_and_the_own_player_none", function()
    boot()
    eq(world.sent, { "raven_squad:ready" })
    fire("show", POLICE)
    fire("move", POLICE, at(1, 5.0) .. at(2, 10.0), true, { 1, "Me", 2, "Bob ~r~<b>" })
    eq({ world.count, #world.exported.getMembers() }, { 1, 1 })
    local blip = world.blips[1]
    eq({ blip.x, blip.sprite, blip.color, blip.cone, blip.arrow, blip.rotation, blip.text, blip.category, blip.display }, { 10.0, 1, 38, true, false, 90, "[PD] Bob rb", 7, 2 })
    fire("hide", POLICE)
    eq(world.blips, {})
end)

test("the_picture_follows_the_vehicle_and_who_is_down", function()
    boot()
    fire("show", AMBULANCE)
    fire("move", AMBULANCE, at(2, 10.0, { kind = SquadWire.kind("heli") }), true)
    eq({ world.blips[1].sprite, world.blips[1].arrow }, { 422, true })
    fire("move", AMBULANCE, at(2, 10.0, { kind = SquadWire.kind("train") }))
    eq(world.blips[1].sprite, 1)
    fire("move", AMBULANCE, at(2, 10.0, { dead = true }))
    eq({ world.blips[1].sprite, world.blips[1].color, world.blips[1].arrow, world.blips[1].rotation }, { 84, 40, false, 0 })
    eq(world.dressed, 3)
    fire("move", AMBULANCE, at(2, 11.0, { dead = true }))
    eq(world.dressed, 3)
    fire("move", AMBULANCE, SquadWire.pack(2))
    eq(world.blips, {})
end)

test("a_blip_moves_smoothly_and_jumps_after_a_teleport", function()
    boot()
    fire("show", POLICE)
    fire("move", POLICE, at(2, 0.0), true)
    fire("move", POLICE, at(2, 100.0))
    eq(world.blips[1].x, 0.0)
    step(575)
    eq(math.floor(world.blips[1].x + 0.5), 50)
    step(2000)
    eq(world.blips[1].x, 100.0)
    fire("move", POLICE, at(2, 5000.0))
    eq(world.blips[1].x, 5000.0)
    boot(function(config) config.Smooth = false end)
    fire("show", POLICE)
    fire("move", POLICE, at(2, 0.0), true)
    fire("move", POLICE, at(2, 100.0))
    eq({ world.blips[1].x, #world.threads }, { 100.0, 0 })
end)

test("a_member_close_by_is_read_from_the_game", function()
    boot()
    fire("show", POLICE)
    fire("move", POLICE, at(2, 0.0), true)
    world.near[2] = 3.0
    step(600)
    eq({ world.blips[1].x, world.blips[1].rotation }, { 3.0, 45 })
    fire("move", POLICE, at(2, 8.0))
    step(50)
    eq(world.blips[1].x, 3.0)
    world.near[2] = nil
    step(600)
    eq({ world.blips[1].x, world.blips[1].rotation }, { 3.0, 90 })
    step(1000)
    eq(world.blips[1].x, 8.0)
end)

test("a_member_close_by_who_teleports_away_is_found_again", function()
    for wait = 0, 550, 50 do
        boot()
        fire("show", POLICE)
        fire("move", POLICE, at(2, 0.0), true)
        world.near[2] = 3.0
        step(600)
        for _ = 50, wait, 50 do step(50) end
        fire("move", POLICE, at(2, 5000.0))
        world.near[2] = nil
        step(50)
        step(600)
        eq({ world.blips[1].x, world.blips[1].rotation }, { 5000.0, 90 })
    end
end)

test("nothing_is_done_while_no_map_shows", function()
    boot()
    eq(world.waits, 300)
    fire("show", POLICE)
    fire("move", POLICE, at(2, 0.0), true)
    step(50)
    eq(world.waits, 50)
    world.hidden = true
    step(50)
    eq(world.waits, 300)
end)

test("a_squad_of_a_script_has_its_own_label_and_color", function()
    boot(function(config) config.Font = { file = "f", name = "My Font" } end)
    fire("show", 12, { TEAM, "[RED]", 6, "red" })
    fire("move", 12, at(2, 0.0), true, { 2, "50% Bob" })
    eq({ world.blips[1].color, world.blips[1].text, world.font }, { 6, "<font face='My Font'>[RED] 50% Bob</font>", "f" })
    eq(world.exported.getMembers()[1].squad, "red")
    fire("move", 12, "", false, { 2, "Rob" })
    eq(world.blips[1].text, "<font face='My Font'>[RED] Rob</font>")
    fire("move", 12, "", false, { 2, ("\u{E01}"):rep(60) })
    eq({ #world.blips[1].text <= 99, world.blips[1].text:sub(-7), utf8.len(world.blips[1].text) ~= nil }, { true, "</font>", true })
end)

test("two_squads_make_one_blip", function()
    boot()
    fire("show", POLICE)
    fire("show", 12, { TEAM, "[RED]", 6, "red" })
    fire("move", POLICE, at(2, 0.0), true)
    fire("move", 12, at(2, 0.0), true)
    eq({ world.count, world.blips[1].color }, { 1, 6 })
    fire("hide", 12)
    eq({ world.count, world.blips[1].color }, { 1, 38 })
end)

test("the_own_blip_and_a_label_without_name", function()
    boot(function(config)
        config.ShowSelf = true
        config.Squads.police.name = false
    end)
    fire("show", POLICE)
    fire("move", POLICE, at(1, 0.0), true)
    eq(world.blips[1].text, "[PD]")
end)
