local world

local function boot(players, change, present)
    world = { present = present and players, exported = {}, events = {}, threads = {}, now = 10000, sent = {}, players = players, said = {}, members = {}, reads = 0 }
    GetCurrentResourceName = function() return "raven_squad" end
    GetInvokingResource = function() return world.invoking end
    GetResourceState = function(name) return (world.missing or {})[name] and "missing" or "started" end
    AddEventHandler = function(name, fn)
        world.events[name] = world.events[name] or {}
        table.insert(world.events[name], fn)
    end
    RegisterNetEvent = AddEventHandler
    msgpack = { pack_args = function(...) return table.pack(...) end }
    TriggerClientEventInternal = function(event, playerId, payload) world.sent[#world.sent + 1] = { event, playerId, table.unpack(payload, 1, payload.n) } end
    TriggerClientEvent = function(event, playerId, ...) world.sent[#world.sent + 1] = { event, playerId, ... } end
    GetGameTimer = function() return world.now end
    GetPlayerName = function(id) return world.players[id] and "Account" .. id or nil end
    GetPlayers = function()
        local out = {}
        for id in pairs(world.present or {}) do out[#out + 1] = tostring(id) end
        return out
    end
    GetPlayerPed = function(id) return world.players[id] and not world.players[id].noPed and id + 100 or 0 end
    DoesEntityExist = function() return true end
    GetEntityCoords = function(ped)
        world.reads = world.reads + 1
        return { x = world.players[ped - 100].x or 10.0, y = 5.0, z = 0.0 }
    end
    GetVehiclePedIsIn = function(ped) return world.players[ped - 100].vehicle and ped + 100 or 0 end
    GetVehicleType = function(vehicle) return world.players[vehicle - 200].vehicle end
    GetEntityHeading = function(entity) return entity > 200 and 90.0 or 0.0 end
    GetEntityHealth = function(ped) return world.players[ped - 100].health or 200 end
    GetPlayerRoutingBucket = function(id) return world.players[id].bucket or 0 end
    Player = function(id) return { state = { isDead = world.players[id].dead } } end
    Console = {
        warning = function(_, text, ...) world.said[#world.said + 1] = text:format(...) end,
        error = function(_, text, ...) world.said[#world.said + 1] = text:format(...) end,
        loaded = function(count, what) world.loaded = { count, what } end,
    }
    CreateThread = function(fn)
        local thread = coroutine.create(fn)
        world.threads[#world.threads + 1] = thread
        assert(coroutine.resume(thread))
    end
    Wait = function() coroutine.yield() end
    exports = setmetatable({}, {
        __call = function(_, name, fn) world.exported[name] = fn end,
        __index = function(_, name)
            if name == "raven_playersname" then
                return { getName = function(_, id) return world.players[id].alias or world.players[id].name end }
            end
            return { getFields = function(_, id)
                local p = world.players[id]
                return p and p.job and { name = p.name, group = p.group or "user", job = { name = p.job, grade = p.grade or 0, onDuty = p.onDuty }, dropping = p.dropping } or nil
            end }
        end,
    })
    Config = nil
    for _, path in ipairs({
        "raven_lib/adapters/hooks.lua", "raven_squad/config/config.general.lua", "raven_squad/config/config.blips.lua",
        "raven_squad/config/config.events.lua", "raven_squad/config/squads/jobs.lua", "raven_squad/config/squads/teams.lua",
        "raven_squad/shared/domain/wire.lua", "raven_squad/shared/domain/book.lua",
        "raven_squad/config/functions/config.framework.server.lua", "raven_squad/config/functions/config.functions.server.lua",
        "raven_squad/shared/domain/roster.lua", "raven_squad/shared/domain/changes.lua",
    }) do
        load_module(path)
    end
    --@ The numbers below are places in the list of these squads
    world.gang, Config.Squads.gang = Config.Squads.gang, nil
    Config.Hooks.OnMember = function(...) world.members[#world.members + 1] = { ... } end
    if change then change(Config) end
    for _, path in ipairs({ "look", "squads", "main" }) do
        load_module("raven_squad/server/" .. path .. ".lua")
    end
end

local function fire(name, player, ...)
    source = player
    for _, fn in ipairs(world.events[name] or {}) do fn(...) end
end

local function ready(...)
    for _, id in ipairs({ ... }) do fire("raven_squad:ready", id) end
end

local function run(thread, ms)
    world.now = world.now + (ms or 1000)
    assert(coroutine.resume(world.threads[thread]))
end

--@ What each player was sent since the last call, places as { id = x }, -id for one who is gone
local function got(event)
    local out = {}
    for _, s in ipairs(world.sent) do
        if s[1] == "raven_squad:" .. event then
            local value = s[3]
            if event == "move" then
                value = { squad = s[3], whole = s[5] == true or nil, names = s[6] and #s[6] / 2 or nil }
                for _, record in ipairs(SquadWire.unpack(s[4])) do value[record.id] = record.gone and "gone" or record.x end
            elseif event == "show" then
                value = { s[3], s[4] }
            end
            out[s[2]] = value
        end
    end
    world.sent = {}
    return out
end

--@ The names in the last move of a player
local function names(player)
    local out = {}
    for _, s in ipairs(world.sent) do
        if s[1] == "raven_squad:move" and s[2] == player then
            out = {}
            for i = 1, #(s[6] or {}), 2 do out[s[6][i]] = s[6][i + 1] end
        end
    end
    return out
end

local AMBULANCE <const>, POLICE <const>, TEAM <const> = 1, 2, 3

test("the_police_sees_the_police_and_nobody_else_does", function()
    boot({ { job = "police", name = "Ann" }, { job = "police", name = "Bob", x = 20.0 }, { job = "unemployed", name = "Cat" }, { job = "ambulance", name = "Dan" } })
    eq(world.loaded, { 3, "squads" })
    ready(1, 2, 3, 4)
    run(1)
    local moves = got("move")
    eq({ moves[1], moves[2], moves[3] }, { { squad = POLICE, whole = true, names = 2, [1] = 10.0, [2] = 20.0 }, { squad = POLICE, whole = true, names = 2, [1] = 10.0, [2] = 20.0 }, nil })
    run(1)
    eq(got("move"), {})
    world.players[2].x = 40.0
    run(1)
    eq(got("move"), { { squad = POLICE, [2] = 40.0 }, { squad = POLICE, [2] = 40.0 } })
end)

test("nothing_is_sent_before_the_client_asks", function()
    boot({ { job = "police", name = "Ann" }, { job = "police", name = "Bob" } })
    fire("esx:playerLoaded", 0, 1)
    fire("esx:playerLoaded", 0, 2)
    run(1)
    eq({ #world.sent, world.reads }, { 0, 0 })
    ready(1)
    eq(got("show")[1], { POLICE, nil })
    run(1)
    eq(names(1), { "Ann", "Bob" })
    world.sent = {}
    ready(1)
    eq(got("show"), {})
end)

test("someone_alone_on_a_squad_costs_nothing", function()
    boot({ { job = "police", name = "Ann" }, { job = "unemployed", name = "Bob", x = 20.0 } })
    ready(1, 2)
    run(1)
    eq(world.reads, 0)
    got("move")
    world.players[2].job = "police"
    fire("esx:setJob", 0, 2)
    run(1)
    eq(got("move"), { { squad = POLICE, names = 2, [1] = 10.0, [2] = 20.0 }, { squad = POLICE, whole = true, names = 2, [1] = 10.0, [2] = 20.0 } })
    world.players[2].job = "unemployed"
    fire("esx:setJob", 0, 2)
    eq(got("hide"), { [2] = POLICE })
    run(1)
    eq(got("move"), { [1] = { squad = POLICE, [1] = "gone", [2] = "gone" } })
end)

test("off_duty_takes_a_member_off_the_map", function()
    boot({ { job = "police", name = "Ann" }, { job = "police", name = "Bob" }, { job = "police", name = "Cat", onDuty = false } })
    ready(1, 2, 3)
    run(1)
    eq(got("move")[3], nil)
    world.players[2].onDuty = false
    fire("esx:setDuty", 0, 2, false)
    eq(world.exported.getMembers("police"), { 1 })
    eq(world.exported.getSquads(2), {})
end)

test("a_member_who_leaves_the_server_is_gone_for_the_others", function()
    boot({ { job = "police", name = "Ann" }, { job = "police", name = "Bob" }, { job = "police", name = "Cat" } })
    ready(1, 2, 3)
    run(1)
    got("move")
    fire("playerDropped", 3)
    world.players[3] = nil
    run(1)
    local moves = got("move")
    eq(moves, { { squad = POLICE, [3] = "gone" }, { squad = POLICE, [3] = "gone" } })
    eq(world.members[#world.members], { 3, "police", false })
end)

test("leaving_the_character_ends_what_the_job_gave", function()
    boot({ { job = "police", name = "Ann" }, { job = "police", name = "Bob" } })
    ready(1, 2)
    got("show")
    fire("esx:playerLogout", 0, 1)
    eq({ world.exported.getMembers("police"), got("hide") }, { { 2 }, { POLICE } })
end)

test("members_in_another_dimension_are_not_shown", function()
    boot({ { job = "police", name = "Ann" }, { job = "police", name = "Bob" }, { job = "police", name = "Cat", bucket = 4 } })
    ready(1, 2, 3)
    run(1)
    eq(names(3), { [3] = "Cat" })
    eq(got("move"), { { squad = POLICE, whole = true, names = 2, [1] = 10.0, [2] = 10.0 }, { squad = POLICE, whole = true, names = 2, [1] = 10.0, [2] = 10.0 }, { squad = POLICE, whole = true, names = 1, [3] = 10.0 } })
    world.players[2].bucket = 4
    run(1)
    eq(got("move"), { { squad = POLICE, [2] = "gone" }, { squad = POLICE, whole = true, names = 2, [2] = 10.0, [3] = 10.0 }, { squad = POLICE, names = 1, [2] = 10.0 } })
    boot({ { job = "police", name = "Ann" }, { job = "police", name = "Bob", bucket = 4 } }, function(config) config.SameDimension = false end)
    ready(1, 2)
    run(1)
    eq(got("move")[1], { squad = POLICE, whole = true, names = 2, [1] = 10.0, [2] = 10.0 })
end)

test("vehicle_heading_and_who_is_down", function()
    boot({ { job = "police", name = "Ann", vehicle = "heli" }, { job = "police", name = "Bob", dead = true }, { job = "police", name = "Cat", health = 0 }, { job = "police", noPed = true } })
    ready(2, 3, 4, 1)
    run(1)
    local out = {}
    for _, record in ipairs(SquadWire.unpack(world.sent[#world.sent][4])) do out[record.id] = { record.kind, record.heading, record.dead } end
    eq(out, { { "heli", 90.0, false }, { "default", 0.0, true }, { "default", 0.0, true } })
    boot({ { job = "police", name = "Ann" }, { job = "police", name = "Bob", dead = true } }, function(config) config.Squads.police.dead.show = false end)
    ready(2, 1)
    run(1)
    eq(names(1), { "Ann" })
    eq(got("move")[1], { squad = POLICE, whole = true, names = 1, [1] = 10.0 })
end)

test("viewers_see_a_squad_without_being_on_it", function()
    boot({ { job = "police", name = "Ann" }, { job = "ambulance", name = "Bob" }, { job = "unemployed", name = "Cat", group = "admin" } }, function(config)
        config.Squads.police.viewers = { squads = { "ambulance" }, groups = { "admin" } }
        config.Squads.police.seeEachOther = false
    end)
    ready(1, 2, 3)
    run(1)
    local moves = got("move")
    eq({ moves[1], moves[2], moves[3] }, { nil, { squad = POLICE, whole = true, names = 1, [1] = 10.0 }, { squad = POLICE, whole = true, names = 1, [1] = 10.0 } })
end)

test("a_script_makes_a_squad_and_it_ends_with_the_script", function()
    boot({ { job = "police", name = "Ann" }, { job = "unemployed", name = "Bob" } })
    ready(1, 2)
    world.sent = {}
    world.invoking = "arena"
    eq({ world.exported.createSquad("red", { like = "team", label = "[RED]", color = 6 }), world.exported.createSquad("red", { like = "team" }), world.exported.createSquad("x", { like = "nothing" }), world.exported.createSquad("y") }, { true, false, false, false })
    eq({ world.exported.addMember("red", 1), world.exported.addMember("red", "2"), world.exported.addMember("red", 9), world.exported.addMember("blue", 1) }, { true, true, false, false })
    eq(got("show")[2], { 4, { TEAM, "[RED]", 6, "red" } })
    eq({ world.exported.isMember("red", 2), world.exported.getSquads(1), world.exported.removeSquad("police") }, { true, { "police", "red" }, false })
    run(1)
    world.sent = {}
    fire("onResourceStop", 0, "other")
    eq(#world.sent, 0)
    fire("onResourceStop", 0, "arena")
    eq(got("hide"), { 4, 4 })
    eq({ world.exported.getMembers("red"), world.exported.removeSquad("red") }, { {}, false })
end)

test("gangs_have_a_squad_to_make_theirs_from", function()
    boot({ { job = "unemployed", name = "Ann" }, { job = "unemployed", name = "Bob" } }, function(config) config.Squads.gang = world.gang end)
    ready(1, 2)
    world.invoking = "raven_gangsystem"
    eq(world.exported.createSquad("gang:1", { like = "gang", label = "[HWK]", color = 17 }), true)
    eq({ world.exported.addMember("gang:1", 1), world.exported.addMember("gang:1", 2) }, { true, true })
    eq({ world.exported.getSquads(1), world.exported.getMembers("gang:1") }, { { "gang:1" }, { 1, 2 } })
end)

test("a_script_does_not_take_away_what_the_job_gives", function()
    boot({ { job = "police", name = "Ann" }, { job = "unemployed", name = "Bob" } })
    ready(1, 2)
    world.invoking = "arena"
    world.exported.addMember("police", 1)
    world.exported.addMember("police", 2)
    world.exported.addViewer("ambulance", 2)
    world.exported.removeMember("police", 1)
    eq(world.exported.getMembers("police"), { 1, 2 })
    world.sent = {}
    fire("onResourceStop", 0, "arena")
    eq(world.exported.getMembers("police"), { 1 })
    eq(#world.sent, 2)
end)

test("a_new_name_is_sent_once", function()
    boot({ { job = "police", name = "Ann" }, { job = "police", name = "Bob" } })
    ready(1, 2)
    run(1)
    run(2)
    world.sent = {}
    run(1)
    eq(#world.sent, 0)
    world.players[2].alias = "Red 4"
    run(2)
    run(1)
    eq({ names(1), names(2), #world.sent }, { { [2] = "Red 4" }, { [2] = "Red 4" }, 2 })
    world.sent = {}
    run(1)
    eq(#world.sent, 0)
end)

test("a_squad_without_names_sends_none", function()
    boot({ { job = "police", name = "Ann" }, { job = "police", name = "Bob" } }, function(config) config.Squads.police.name = false end)
    ready(1, 2)
    run(1)
    eq(got("move")[1], { squad = POLICE, whole = true, [1] = 10.0, [2] = 10.0 })
end)

test("hooks_decide_who_is_on_and_who_shows", function()
    boot({ { job = "police", name = "Ann" }, { job = "police", name = "Bob" }, { job = "police", name = "Cat" } }, function(config)
        config.Hooks.IsMember = function(playerId, _, fits) return fits and playerId ~= world.without end
        config.Hooks.Hidden = function(playerId) return playerId == 2 end
    end)
    world.without = 3
    ready(1, 2, 3)
    run(1)
    eq(names(1), { "Ann" })
    eq(got("move")[1], { squad = POLICE, whole = true, names = 1, [1] = 10.0 })
    world.without = nil
    eq({ world.exported.refresh(3), world.exported.refresh(77) }, { true, false })
    eq(world.exported.getMembers("police"), { 1, 2, 3 })
end)

test("a_broken_squad_does_not_stop_the_others", function()
    boot({ { job = "police", name = "Ann" }, { job = "police", name = "Bob" }, { job = "ambulance", name = "Cat" }, { job = "ambulance", name = "Dan" } })
    ready(1, 2, 3, 4)
    local read = GetEntityCoords
    GetEntityCoords = function(ped) if ped == 101 then error("broken") end return read(ped) end
    run(1)
    eq(got("move")[3], { squad = AMBULANCE, whole = true, names = 2, [3] = 10.0, [4] = 10.0 })
    eq(#world.said, 1)
end)

test("a_restart_finds_everyone_at_once", function()
    boot({ { job = "police", name = "Ann" }, { job = "police", name = "Bob" }, { job = "unemployed", name = "Cat" } }, nil, true)
    eq({ world.exported.getMembers("police"), #world.sent }, { { 1, 2 }, 0 })
end)

test("a_hook_that_waits_does_not_bring_back_an_old_answer", function()
    local waiting
    boot({ { job = "police", name = "Ann" }, { job = "police", name = "Bob" } }, function(config)
        config.Hooks.IsMember = function(_, squad, fits)
            if waiting and squad == "police" and fits then coroutine.yield() end
            return fits
        end
    end)
    waiting = true
    local old = coroutine.create(function() fire("esx:setJob", 0, 1) end)
    assert(coroutine.resume(old))
    world.players[1].job = "unemployed"
    fire("esx:setJob", 0, 1)
    assert(coroutine.resume(old))
    eq({ coroutine.status(old), world.exported.getMembers("police") }, { "dead", {} })
    local gone = coroutine.create(function() fire("esx:setJob", 0, 2) end)
    assert(coroutine.resume(gone))
    fire("playerDropped", 2)
    world.players[2] = nil
    assert(coroutine.resume(gone))
    eq(world.exported.getMembers("police"), {})
end)

test("a_name_that_waits_keeps_the_script_that_asked", function()
    boot({ { job = "unemployed", name = "Ann" } }, function(config)
        config.Hooks.Name = function() coroutine.yield() return "Ann" end
    end)
    world.invoking = "arena"
    local add = coroutine.create(function() world.exported.addMember("team", 1) end)
    assert(coroutine.resume(add))
    world.invoking = nil
    assert(coroutine.resume(add))
    eq(world.exported.getMembers("team"), { 1 })
    fire("onResourceStop", 0, "arena")
    eq(world.exported.getMembers("team"), {})
end)

test("a_hook_with_a_mistake_puts_nobody_on_a_squad", function()
    boot({ { job = "police", name = "Ann" } }, function(config)
        config.Hooks.IsMember = function() error("mistake") end
    end)
    ready(1)
    eq({ world.exported.getMembers("police"), #world.said }, { {}, 3 })
end)

test("who_saw_a_squad_through_a_removed_one_sees_it_no_more", function()
    boot({ { job = "police", name = "Ann" }, { job = "unemployed", name = "Bob" } }, function(config)
        config.Squads.police.viewers = { squads = { "red" } }
    end)
    ready(1, 2)
    world.invoking = "arena"
    world.exported.createSquad("red", { like = "team" })
    world.exported.addMember("red", 2)
    eq(got("show")[2] ~= nil, true)
    world.exported.removeSquad("red")
    run(1)
    eq({ got("hide")[2], got("move")[2] }, { POLICE, nil })
end)

test("a_new_character_starts_on_no_squad_of_a_script", function()
    boot({ { job = "unemployed", name = "Ann" }, { job = "unemployed", name = "Bob" } })
    ready(1, 2)
    world.exported.addMember("team", 1)
    fire("esx:playerLogout", 0, 1)
    fire("esx:playerLoaded", 0, 1)
    eq({ world.exported.getSquads(1), got("hide") }, { {}, { TEAM } })
end)
