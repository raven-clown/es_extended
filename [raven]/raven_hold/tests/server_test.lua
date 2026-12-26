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

function GetGameTimer() return world.time end
function GetCurrentResourceName() return "raven_hold" end
function GetInvokingResource() return world.caller end
function GetResourceState(name) return world.running[name] and "started" or "missing" end
function CreateThread(fn)
    local thread = coroutine.create(fn)
    local ok, wait = coroutine.resume(thread)
    assert(ok, wait)
    if coroutine.status(thread) ~= "dead" then
        world.threads[#world.threads + 1] = { thread, world.time + (wait or 0) }
    end
end
function Wait(ms) coroutine.yield(ms) end
function SetTimeout(ms, fn) world.timeouts[#world.timeouts + 1] = { world.time + ms, fn } end
function AddEventHandler(name, fn) world.handlers[name] = fn end
function RegisterNetEvent(name, fn) world.handlers[name] = fn end
function AddStateBagChangeHandler(_, _, fn) world.bags[#world.bags + 1] = fn end
function GetPlayerFromStateBagName(name) return tonumber(name:match("^player:(%d+)$")) or 0 end
function TriggerClientEvent(name, target, ...) world.sent[#world.sent + 1] = { name, target, ... } end
function GetPlayerName(id) return world.players[id] and "Account" .. id end
function GetPlayerPed(id) return world.players[id] and id + 100 or 0 end
function GetEntityCoords(ped) return world.players[ped - 100].at end
function GetEntityHealth(ped) return world.players[ped - 100].health end
function GetVehiclePedIsIn(ped) return world.players[ped - 100].vehicle or 0 end
function GetEntityAttachedTo(ped) return world.players[ped - 100].attached or 0 end
function GetPlayerRoutingBucket(id) return world.players[id].bucket or 0 end
function SetPlayerRoutingBucket(id, bucket) world.players[id].bucket = bucket end
--@ The game of the player moves them, so one that hangs does nothing
function SetEntityCoords(ped, x, y, z)
    world.fetched[#world.fetched + 1] = ped - 100
    if not world.players[ped - 100].hangs then
        world.players[ped - 100].at = vector3(x, y, z)
    end
end
function Player(id) return { state = world.players[id].state } end

exports = setmetatable({
    raven_core = {
        getSharedObject = function() return { DiscordLog = function(_, title, _, message) world.logs[#world.logs + 1] = { title, message } end } end,
        getFields = function(_, id)
            local p = world.players[id]
            return p and { name = "Name" .. id, job = p.job, dropping = p.dropping } or nil
        end,
        --@ The core refuses the dead by their health before the handler hears of it
        secureEvent = function(_, name, options, fn)
            world.events[name] = function(id, ...)
                if options.alive and world.players[id].health <= 0 then
                    return
                end
                fn(id, ...)
            end
            return true
        end,
        setAntiCheatExempt = function(_, id, ms, check)
            world.exempt[id] = math.max(world.exempt[id] or 0, world.time + ms)
            world.checks[check or "all"] = true
        end,
        setDimension = function(_, id, bucket, options)
            assert(not world.nodims, "No such export setDimension")
            if world.closed == bucket and not options.force then
                return false, "access"
            end
            world.players[id].bucket = bucket
            world.handlers["esx:dimensionChanged"](id, bucket)
            return true
        end,
        report = function(_, id, reason, detail)
            world.flags[#world.flags + 1] = { id, reason, detail }
            return true
        end,
    },
}, { __call = function(_, name, fn) world.api[name] = fn end })

local function load(tweak)
    world = {
        time = 100000, running = { raven_core = true }, threads = {}, timeouts = {}, handlers = {}, bags = {}, sent = {}, logs = {}, events = {}, exempt = {}, checks = {},
        flags = {}, api = {}, players = {}, warnings = {}, fetched = {},
    }
    for id = 1, 6 do
        world.players[id] = { at = vector3(id * 1.0, 0.0, 0.0), health = 200, state = {}, job = { name = "unemployed", grade = 0 } }
    end
    Console = setmetatable({ loaded = function(count) world.loaded = count end }, { __index = function(_, kind)
        return function(part, text, ...)
            world.warnings[#world.warnings + 1] = ("%s %s %s"):format(kind, part, text:format(...))
        end
    end })
    local manifest = __read("raven_hold/fxmanifest.lua")
    for _, block in ipairs({ "shared_scripts", "server_scripts" }) do
        for path in manifest:match(block .. "%s*(%b{})"):gmatch('"([^"]+)"') do
            if path ~= "@raven_core/console.lua" then
                if path == "server/people.lua" and tweak then
                    tweak(Config)
                end
                load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_hold/" .. path)
            end
        end
    end
end

--@ Lets time pass in steps, with everything that is due in between
local function pass(ms)
    local till = world.time + ms
    while world.time < till do
        world.time = math.min(world.time + 20, till)
        local due = world.timeouts
        world.timeouts = {}
        for _, entry in ipairs(due) do
            if entry[1] <= world.time then
                entry[2]()
            else
                world.timeouts[#world.timeouts + 1] = entry
            end
        end
        local threads = world.threads
        world.threads = {}
        for _, entry in ipairs(threads) do
            if entry[2] <= world.time then
                local ok, wait = coroutine.resume(entry[1])
                assert(ok, wait)
                entry[2] = world.time + (wait or 0)
            end
            if coroutine.status(entry[1]) ~= "dead" then
                world.threads[#world.threads + 1] = entry
            end
        end
    end
end

local function send(id, name, ...) world.events["raven_hold:" .. name](id, ...) end
local function die(id) world.players[id].health = 0 end
local function near(id, other) world.players[id].at = vector3(world.players[other].at.x + 1.0, world.players[other].at.y, 0.0) end
local function drop(id)
    source = id
    world.players[id] = nil
    world.handlers.playerDropped()
end

--@ The last event of this name that went to a player, without name and player
local function last(name, id)
    for i = #world.sent, 1, -1 do
        local entry = world.sent[i]
        if entry[1] == "raven_hold:" .. name and entry[2] == id then
            return { table.unpack(entry, 3) }
        end
    end
end

local function said(id)
    local entry = last("notify", id)
    if entry then
        local _, _, key = RavenNotice.new(Config.Locale).read(table.unpack(entry))
        return key
    end
end

local function carries(id, target)
    eq((world.api.getCarried(id)), target, "who " .. id .. " carries")
    if target then
        local carried, by = world.api.isCarried(target)
        eq({ carried, by }, { true, id })
    end
end

local BODY, ARMS, PIGGYBACK, SHOULDER = 1, 2, 3, 4

test("a body is picked up, both sides hear it, and put down again", function()
    load()
    die(2)
    send(1, "carry", 2, BODY)
    carries(1, 2)
    eq(last("state", 1), { 1, 2, BODY })
    eq(last("state", 2), { 2, 1, BODY })
    eq(select(2, world.api.getCarried(1)), "body")
    send(1, "release")
    carries(1, nil)
    eq(last("state", 1), { 0 })
    eq(last("state", 2), { 0 })
    eq(world.logs[1][1], "Carried a player")
    eq(world.logs[2][1], "Carrying ended")
end)

test("a living player is asked, and nothing happens before they accept", function()
    load()
    send(1, "carry", 2, PIGGYBACK)
    carries(1, nil)
    eq(said(1), "asked")
    local question = last("question", 2)
    eq({ question[2], question[3] }, { PIGGYBACK, "Name1" })
    send(2, "answer", question[1], true)
    carries(1, 2)
    eq(last("question", 2), {}, "the prompt is gone")
end)

test("a refusal and no answer end the question, and both need a pause before the next one", function()
    load()
    send(1, "carry", 2, ARMS)
    send(2, "answer", last("question", 2)[1], false)
    eq(said(1), "refused")
    carries(1, nil)
    send(1, "carry", 2, ARMS)
    eq(said(1), "wait")
    pass(17000)
    send(1, "carry", 2, ARMS)
    eq(said(1), "asked")
    pass(7000)
    eq(said(1), "no_answer")
    eq(last("question", 2), {})
    carries(1, nil)
end)

test("an answer counts only from who was asked, for this question and in time", function()
    load()
    send(1, "carry", 2, ARMS)
    local id = last("question", 2)[1]
    send(1, "answer", id, true)
    send(3, "answer", id, true)
    send(2, "answer", id + 1, true)
    send(2, "answer", nil, true)
    carries(1, nil)
    send(2, "answer", id, "true")
    carries(1, nil)
    eq(said(1), "refused", "only a real true is a yes")
    pass(20000)
    send(1, "carry", 2, ARMS)
    id = last("question", 2)[1]
    world.time = world.time + 6600
    send(2, "answer", id, true)
    carries(1, nil)
end)

test("a living target can not be picked up without a yes, whatever the client sends", function()
    load()
    for _, pose in ipairs({ ARMS, PIGGYBACK, SHOULDER }) do
        send(1, "carry", 2, pose)
        carries(1, nil)
    end
    send(1, "carry", 2, BODY)
    eq(said(1), "not_dead")
    carries(1, nil)
end)

test("the state of a client does not make it dead while no resource sets it on the server", function()
    load()
    world.players[2].state.isDead = true
    send(1, "carry", 2, BODY)
    eq(said(1), "not_dead")
    world.running.raven_ambulance = true
    send(1, "carry", 2, BODY)
    carries(1, 2)
end)

test("with raven_ambulance the state decides and not the health", function()
    load()
    world.running.raven_ambulance = true
    die(2)
    send(1, "carry", 2, BODY)
    eq(said(1), "not_dead")
    world.players[1].state.isDead = true
    world.players[3].state.isDead = true
    send(1, "carry", 3, BODY)
    eq(said(1), "you_dead")
    carries(1, nil)
end)

test("nobody carries from far away, and very far is reported", function()
    load()
    die(2)
    world.players[2].at = vector3(10.0, 0.0, 0.0)
    send(1, "carry", 2, BODY)
    eq(said(1), "too_far")
    eq(#world.flags, 0)
    world.players[2].at = vector3(500.0, 0.0, 0.0)
    send(1, "carry", 2, BODY)
    carries(1, nil)
    eq({ world.flags[1][1], world.flags[1][2] }, { 1, "hold" })
    near(2, 1)
    world.players[2].bucket = 5
    send(1, "carry", 2, BODY)
    eq(said(1), "too_far", "another dimension")
end)

test("the distance is measured again with the answer", function()
    load()
    send(1, "carry", 2, ARMS)
    world.players[1].at = vector3(60.0, 0.0, 0.0)
    send(2, "answer", last("question", 2)[1], true)
    carries(1, nil)
    eq(said(1), "too_far")
    eq(said(2), "not_here")
end)

test("everything else is looked at again with the answer as well", function()
    for why, change in pairs({
        is_dead = function() world.players[2].state.isDead = true end,
        you_dead = function() world.players[1].state.isDead = true end,
        in_vehicle = function() world.players[1].vehicle = 7 end,
        target_vehicle = function() world.players[2].vehicle = 7 end,
        cuffed = function() Config.Hooks.IsCuffed = function(id) return id == 1 end end,
        not_here = function() Config.Hooks.WillCarry = function(_, _, what) return not what.agreed end end,
    }) do
        load()
        world.running.raven_ambulance = true
        send(1, "carry", 2, ARMS)
        change()
        send(2, "answer", last("question", 2)[1], true)
        carries(1, nil)
        eq(said(1), why)
    end
end)

test("the dead carry nobody", function()
    load()
    die(1)
    die(2)
    send(1, "carry", 2, BODY)
    eq(#world.sent, 0, "the core refused it")
    local done, why = world.api.carry(1, 2)
    eq({ done, why }, { false, "you_dead" })
end)

test("one carrier has one player, and one player has one carrier", function()
    load()
    die(2)
    die(3)
    send(1, "carry", 2, BODY)
    near(3, 1)
    send(1, "carry", 3, BODY)
    eq(said(1), "busy")
    carries(1, 2)
    near(4, 1)
    send(4, "carry", 1, ARMS)
    eq(said(4), "target_busy")
    local list = 0
    for id = 1, 6 do
        list = list + (world.api.isCarrying(id) and 1 or 0)
    end
    eq(list, 1)
end)

test("two requests at once: a hook that waits does not let both through", function()
    load()
    die(2)
    Config.Hooks.WillCarry = function() Wait(1000) return true end
    near(3, 1)
    send(1, "carry", 2, BODY)
    send(3, "carry", 2, BODY)
    send(1, "carry", 2, BODY)
    pass(1500)
    carries(1, 2)
    eq(world.api.isCarrying(3), false)
    eq(said(3), "takeover_wait")
    eq(said(1), "busy")
end)

test("a living player who is carried is not taken over and does not carry", function()
    load()
    send(1, "carry", 2, ARMS)
    send(2, "answer", last("question", 2)[1], true)
    near(3, 1)
    pass(20000)
    send(3, "carry", 2, ARMS)
    eq(said(3), "taken")
    die(4)
    near(4, 2)
    send(2, "carry", 4, BODY)
    eq(said(2), "busy")
    carries(1, 2)
end)

test("one question for a player at a time, on both sides", function()
    load()
    near(3, 2)
    send(1, "carry", 2, ARMS)
    send(3, "carry", 2, ARMS)
    eq(said(3), "target_asked")
    send(1, "carry", 3, ARMS)
    eq(said(1), "wait")
    send(2, "carry", 3, ARMS)
    eq(said(2), "wait")
end)

test("nonsense from a client is reported and does nothing", function()
    load()
    die(2)
    for _, bad in ipairs({ { "2", BODY }, { 2.5, BODY }, { -1, BODY }, { 2, "body" }, { 2, 0 / 0 }, { nil, BODY }, { 2, nil }, { {}, {} } }) do
        send(1, "carry", bad[1], bad[2])
    end
    eq(#world.flags, 8)
    eq(world.api.isCarrying(1), false)
    send(1, "carry", 1, BODY)
    send(1, "carry", 99, BODY)
    eq(said(1), "gone")
    send(1, "carry", 2, 50)
    eq(said(1), "off")
    carries(1, nil)
end)

test("jobs on duty need no answer, off duty and below the grade they do", function()
    load(function(config) config.Jobs = { "ambulance", police = 2 } end)
    world.players[1].job = { name = "ambulance", grade = 0, onDuty = true }
    send(1, "carry", 2, SHOULDER)
    carries(1, 2)
    send(1, "release")
    world.players[1].job.onDuty = false
    send(1, "carry", 2, SHOULDER)
    carries(1, nil)
    eq(said(1), "asked")
    world.players[4].job = { name = "police", grade = 1 }
    send(4, "carry", 5, SHOULDER)
    eq(said(4), "asked")
    world.players[6].job = { name = "police", grade = 2 }
    near(3, 6)
    send(6, "carry", 3, SHOULDER)
    carries(6, 3)
end)

test("a body is taken over after the pause, and only its new carrier has it", function()
    load()
    die(2)
    near(3, 1)
    send(1, "carry", 2, BODY)
    send(3, "carry", 2, BODY)
    eq(said(3), "takeover_wait")
    pass(5000)
    world.sent = {}
    send(3, "carry", 2, BODY)
    carries(3, 2)
    eq(world.api.isCarrying(1), false)
    eq(last("state", 1), { 0 })
    eq(said(1), "taken_over")
    local heard = {}
    for _, entry in ipairs(world.sent) do
        if entry[1] == "raven_hold:state" and entry[2] == 2 then
            heard[#heard + 1] = { entry[3], entry[4] }
        end
    end
    eq(heard, { { 2, 3 } }, "the body hears only of the new carrier")
end)

test("a body is not taken out of a vehicle or from a job the config guards", function()
    load(function(config) config.Features.takeover = { pause = 0, jobs = false } end)
    die(2)
    near(3, 1)
    send(1, "carry", 2, BODY)
    world.players[1].vehicle = 9
    send(3, "carry", 2, BODY)
    eq(said(3), "taken")
    world.players[1].vehicle = nil
    world.players[1].job = { name = "police", grade = 0 }
    send(3, "carry", 2, BODY)
    eq(said(3), "taken")
    world.players[1].job = { name = "miner", grade = 0 }
    send(3, "carry", 2, BODY)
    carries(3, 2)
end)

test("who takes over has to stand at the carrier, not where the body was picked up", function()
    load()
    die(2)
    near(3, 2)
    send(1, "carry", 2, BODY)
    world.players[1].at = vector3(300.0, 0.0, 0.0)
    world.players[2].attached = 101
    pass(6000)
    send(3, "carry", 2, BODY)
    eq(said(3), "too_far")
    near(3, 1)
    send(3, "carry", 2, BODY)
    carries(3, 2)
end)

local ENDS = {
    carrier_dead = function() die(1) end,
    woke_up = function() world.players[2].health = 150 end,
    apart = function() world.players[2].at = vector3(90.0, 0.0, 0.0) end,
    cuffed = function() Config.Hooks.IsCuffed = function(id) return id == 1 end end,
    zone = function() end,
}

test("it ends by itself when the carrier dies, the body wakes up, they are apart, in cuffs or in a zone", function()
    for reason, change in pairs(ENDS) do
        load(function(config)
            config.Zones = reason == "zone" and { { coords = vector3(200.0, 0.0, 0.0), radius = 5.0 } } or {}
        end)
        local seen
        Config.Hooks.Released = function(_, _, what) seen = what.reason end
        die(2)
        send(1, "carry", 2, BODY)
        pass(5000)
        carries(1, 2)
        change()
        if reason == "zone" then
            world.players[1].at, world.players[2].at = vector3(201.0, 0.0, 0.0), vector3(201.0, 0.0, 0.0)
        end
        pass(3500)
        carries(1, nil)
        eq(seen, reason)
        eq(last("state", 2), { 0 })
    end
end)

local function alone(config) config.Features.follow = false end

--@ 1 carries 2 for a while, a body or somebody who said yes
local function carrying(pose, tweak)
    load(tweak)
    if pose == BODY then
        die(2)
    end
    send(1, "carry", 2, pose)
    if pose ~= BODY then
        send(2, "answer", last("question", 2)[1], true)
    end
    pass(5000)
    carries(1, 2)
end

test("who is carried goes along into another dimension", function()
    for _, pose in ipairs({ BODY, ARMS }) do
        for _, way in ipairs({ "core", "native", "nodims" }) do
            carrying(pose)
            world.nodims = way == "nodims"
            world.players[1].bucket = 7
            if way == "core" then
                world.handlers["esx:dimensionChanged"](1, 7)
            end
            pass(way == "core" and 400 or 1000)
            eq(world.players[2].bucket, 7, way)
            pass(10000)
            carries(1, 2)
            eq(world.flags, {})
        end
    end
end)

test("who may not enter that dimension stays, and so does everybody without the switch", function()
    carrying(BODY)
    world.closed = 7
    world.players[1].bucket = 7
    pass(1000)
    carries(1, nil)
    eq(world.players[2].bucket, nil)
    carrying(BODY, alone)
    world.players[1].bucket = 7
    pass(1000)
    carries(1, nil)
    eq(world.players[2].bucket, nil)
end)

test("a player who was moved away from their carrier is not brought back", function()
    carrying(BODY)
    world.players[2].bucket = 7
    pass(1000)
    carries(1, nil)
    eq(world.players[2].bucket, 7)
    carrying(BODY)
    world.players[2].at = vector3(3000.0, 0.0, 0.0)
    pass(4000)
    carries(1, nil)
    eq(world.fetched, {})
end)

test("nobody is taken into another dimension when it is over anyway", function()
    for _, change in ipairs({
        function() die(1) end,
        function() world.players[2].health = 200 end,
        function() Config.Hooks.IsCuffed = function(id) return id == 1 end end,
        function() world.caller = "raven_match" world.api.forbid(1, true) end,
        function() world.api.release(1) end,
    }) do
        carrying(BODY)
        world.players[1].bucket = 7
        world.handlers["esx:dimensionChanged"](1, 7)
        change()
        pass(2000)
        carries(1, nil)
        eq(world.players[2].bucket, nil)
    end
end)

test("who is carried goes along when their carrier is suddenly somewhere else", function()
    for _, pose in ipairs({ BODY, ARMS }) do
        for _, far in ipairs({ 90.0, 3000.0 }) do
            for _, slow in ipairs({ 0, 2500 }) do
                carrying(pose)
                world.players[2].attached = slow > 0 and 101 or nil
                world.players[1].at = vector3(far, 0.0, 0.0)
                pass(slow)
                world.players[2].attached = nil
                pass(1500)
                eq(world.players[2].at.x, far)
                eq(world.fetched, { 2 }, "once")
                pass(10000)
                carries(1, 2)
                eq(world.flags, {})
            end
        end
    end
end)

test("the game of who was brought along has a moment to put them together again", function()
    carrying(BODY)
    world.players[2].hangs = true
    world.players[1].at = vector3(90.0, 0.0, 0.0)
    world.players[2].attached = 101
    pass(1000)
    world.players[2].attached = nil
    pass(3500)
    carries(1, 2)
    world.players[2].at = vector3(90.0, 0.0, 0.0)
    pass(5000)
    carries(1, 2)
    carrying(BODY)
    world.players[1].at = vector3(3000.0, 0.0, 0.0)
    pass(1000)
    for i = 1, 4 do
        world.players[1].at = vector3(3000.0 + i * 8.5, 0.0, 0.0)
        pass(900)
    end
    carries(1, 2)
end)

--@ A portal: the dimension at once, the new place when the game of the carrier has told it
local function portal(bucket, x)
    world.players[1].bucket = bucket
    world.handlers["esx:dimensionChanged"](1, bucket)
    SetTimeout(400, function()
        if world.players[1] then
            world.players[1].at = vector3(x, 0.0, 0.0)
        end
    end)
end

test("a portal takes both to the same place in the same dimension", function()
    for _, pose in ipairs({ BODY, ARMS }) do
        carrying(pose)
        portal(7, 1500.0)
        pass(2500)
        eq({ world.players[2].bucket, world.players[2].at.x }, { 7, 1500.0 })
        pass(10000)
        carries(1, 2)
        portal(0, 5.0)
        pass(10000)
        carries(1, 2)
        eq({ world.players[2].bucket, world.players[2].at.x }, { 0, 5.0 })
        eq(world.flags, {})
    end
end)

test("who is put down right behind a portal is not left alone at the old place", function()
    for _, wait in ipairs({ 260, 300, 600, 900, 1500 }) do
        carrying(BODY)
        portal(7, 1500.0)
        pass(wait)
        send(1, "release")
        pass(10000)
        carries(1, nil)
        eq({ world.players[2].bucket, world.players[2].at.x }, { 7, 1500.0 }, wait)
        eq(world.flags, {})
    end
end)

test("who can not follow their carrier through a portal goes back", function()
    local function ends(change, hangs)
        carrying(BODY)
        world.players[2].hangs = hangs
        portal(7, 1500.0)
        pass(300)
        change()
        pass(12000)
        eq(world.api.isCarried(2), false)
        eq(world.flags, {})
        return { world.players[2].bucket, world.players[2].at.x }
    end
    eq(ends(function() drop(1) end), { 0, 2.0 }, "left")
    eq(ends(function() end, true), { 0, 2.0 }, "apart")
    eq(ends(function() world.caller = "raven_match" world.api.forbid(1, true) end), { 0, 2.0 }, "forbidden")
    eq(ends(function() world.api.release(1) end), { 0, 2.0 }, "script")
    eq(ends(function() world.api.release(2) world.players[2].at = vector3(800.0, 0.0, 0.0) end), { 7, 800.0 }, "a script has them")
    eq(ends(function() world.api.release(2) world.players[2].bucket = 9 end), { 9, 2.0 }, "a script has them")
end)

test("the old place the server has of who is attached does not leave them alone there", function()
    carrying(BODY)
    world.players[2].attached = 101
    world.players[1].at = vector3(200.0, 0.0, 0.0)
    pass(6000)
    portal(7, 1500.0)
    pass(300)
    send(1, "release")
    world.players[2].attached = nil
    pass(500)
    world.players[2].at = vector3(200.0, 0.0, 0.0)
    pass(5000)
    eq({ world.players[2].bucket, world.players[2].at.x }, { 7, 1500.0 })
    eq(world.flags, {})
end)

test("a script that teleports a while after the dimension leaves nobody behind either", function()
    for _, wait in ipairs({ 2300, 2700, 3600 }) do
        carrying(BODY)
        world.players[1].bucket = 7
        pass(wait - 100)
        world.players[1].at = vector3(1500.0, 0.0, 0.0)
        pass(100)
        send(1, "release")
        pass(8000)
        eq({ world.players[2].bucket, world.players[2].at.x }, { 7, 1500.0 }, wait)
    end
end)

test("who was put down next to their carrier in the new dimension stays there", function()
    for _, finish in ipairs({ function() send(1, "release") end, function() world.api.release(1) end }) do
        carrying(BODY)
        world.players[1].bucket = 7
        pass(3000)
        finish()
        world.players[1].at = vector3(14.0, 0.0, 0.0)
        pass(5000)
        eq({ world.players[2].bucket, world.players[2].at.x }, { 7, 2.0 })
        eq(world.fetched, {})
    end
end)

test("a second portal works while the server has an old place of who is attached", function()
    carrying(BODY)
    world.players[2].attached = 101
    world.players[1].bucket = 7
    pass(100)
    world.players[1].at = vector3(60.0, 0.0, 0.0)
    pass(10000)
    world.players[1].bucket = 8
    pass(3000)
    carries(1, 2)
    eq(world.players[2].bucket, 8)
end)

test("the way back is forgotten once both are there", function()
    carrying(BODY)
    world.players[1].bucket = 7
    pass(7000)
    drop(1)
    pass(5000)
    eq(world.players[2].bucket, 7)
end)

test("dimensions one after the other are followed", function()
    carrying(BODY)
    world.players[1].bucket = 7
    pass(1000)
    world.players[1].bucket = 8
    pass(1000)
    world.players[1].bucket = 9
    pass(1000)
    carries(1, 2)
    eq(world.players[2].bucket, 9)
end)

test("a carrier who hops about does not keep somebody who is not there", function()
    for _, way in ipairs({ "place", "dimension" }) do
        carrying(BODY)
        world.players[2].hangs = true
        world.players[2].at = vector3(5000.0, 0.0, 0.0)
        for i = 1, 20 do
            if way == "place" then
                world.players[1].at = vector3(i % 2 * 35.0, 0.0, 0.0)
            else
                world.players[1].bucket = i % 2
                world.handlers["esx:dimensionChanged"](1, i % 2)
            end
            pass(1000)
        end
        carries(1, nil)
        eq(world.exempt[2] < world.time, true)
    end
end)

test("who was brought along has the exemption for long enough, and it ends", function()
    carrying(BODY)
    world.players[2].hangs = true
    world.players[1].at = vector3(3000.0, 0.0, 0.0)
    pass(1000)
    local left = world.exempt[2] - world.time
    eq(left > 4000 and left <= 5000, true)
    local ends = world.exempt[2]
    pass(3000)
    eq(world.exempt[2], ends)
end)

test("an old teleport of the carrier brings nobody back who was moved later", function()
    carrying(BODY)
    world.players[1].at, world.players[2].at = vector3(3000.0, 0.0, 0.0), vector3(3000.0, 0.0, 0.0)
    pass(2000)
    world.players[2].at = vector3(5000.0, 0.0, 0.0)
    pass(4000)
    carries(1, nil)
    eq(world.fetched, {})
end)

test("who can not be brought along is put down, once and without a report", function()
    carrying(BODY)
    world.players[2].hangs = true
    world.players[1].at = vector3(3000.0, 0.0, 0.0)
    pass(10000)
    carries(1, nil)
    eq(world.fetched, { 2 })
    pass(10000)
    eq(world.flags, {})
    carrying(BODY)
    world.players[2].hangs = true
    world.players[1].at = vector3(3000.0, 0.0, 0.0)
    pass(1000)
    world.players[1].at = vector3(6000.0, 0.0, 0.0)
    pass(500)
    send(1, "release")
    world.players[2].at = vector3(3000.0, 0.0, 0.0)
    pass(10000)
    eq(world.flags, {}, "the place they were brought to counts")
end)

test("a carrier who only runs or drives off brings nobody along", function()
    carrying(BODY)
    for i = 1, 6 do
        world.players[1].at = vector3(i * 9.0, 0.0, 0.0)
        pass(1000)
    end
    carries(1, nil)
    eq(world.fetched, {})
    carrying(BODY)
    world.players[1].vehicle = 9
    for i = 1, 6 do
        world.players[1].at = vector3(i * 80.0, 0.0, 0.0)
        pass(1000)
    end
    carries(1, nil)
    eq(world.fetched, {})
end)

test("one look too far apart is lag, and who is attached is never too far", function()
    load(alone)
    die(2)
    send(1, "carry", 2, BODY)
    pass(6000)
    local at = world.players[1].at
    world.players[1].at = vector3(90.0, 0.0, 0.0)
    pass(2000)
    world.players[1].at = at
    pass(3000)
    world.players[1].at = vector3(90.0, 0.0, 0.0)
    pass(2000)
    carries(1, 2)
    world.players[1].at = vector3(900.0, 0.0, 0.0)
    world.players[2].attached = 101
    pass(20000)
    carries(1, 2)
    world.players[2].attached = 103
    pass(3000)
    carries(1, nil)
end)

test("a body goes along in a vehicle, a living player is put down", function()
    load()
    die(2)
    send(1, "carry", 2, BODY)
    world.players[1].vehicle = 9
    pass(10000)
    carries(1, 2)
    send(3, "carry", 4, ARMS)
    send(4, "answer", last("question", 4)[1], true)
    carries(3, 4)
    world.players[3].vehicle = 9
    pass(1000)
    carries(3, nil)
    eq(world.api.isCarried(4), false)
end)

test("a player who dies in the arms of somebody is put down", function()
    load()
    send(1, "carry", 2, ARMS)
    send(2, "answer", last("question", 2)[1], true)
    die(2)
    pass(1000)
    carries(1, nil)
end)

test("leaving the game or the character ends it on either side, and frees the other", function()
    for _, who in ipairs({ 1, 2 }) do
        load()
        die(2)
        send(1, "carry", 2, BODY)
        drop(who)
        eq(world.api.isCarrying(1), false)
        eq(world.api.isCarried(2), false)
        eq(last("state", 3 - who), { 0 })
        pass(5000)
        eq(#world.threads, 0, "nothing keeps running")
        load()
        die(2)
        send(1, "carry", 2, BODY)
        world.handlers["esx:playerLogout"](who)
        eq(world.api.isCarrying(1), false)
    end
end)

test("leaving ends a question as well", function()
    load()
    send(1, "carry", 2, ARMS)
    drop(1)
    eq(last("question", 2), {})
    load()
    send(1, "carry", 2, ARMS)
    drop(2)
    eq(said(1), "no_answer")
    near(3, 1)
    send(1, "carry", 3, ARMS)
    eq(said(1), "asked")
end)

test("the anti-cheat leaves only the carried player alone, only the movement, and only while it lasts", function()
    load()
    die(2)
    send(1, "carry", 2, BODY)
    eq(world.exempt[1], nil)
    for _ = 1, 30 do
        pass(1000)
        assert(world.exempt[2] > world.time, "covered the whole time")
    end
    send(1, "release")
    local ends = world.exempt[2]
    pass(10000)
    eq(world.exempt[2], ends)
    assert(ends < world.time, "ran out by itself")
    eq(world.checks, { movement = true })
end)

test("who is away again and again is let go", function()
    load()
    die(2)
    send(1, "carry", 2, BODY)
    pass(6000)
    local at = world.players[2].at
    for _ = 1, 4 do
        world.players[2].at = vector3(90.0, 0.0, 0.0)
        pass(2000)
        world.players[2].at = at
        pass(1000)
    end
    carries(1, nil)
end)

test("the anti-cheat is not held back for who is far away, not even at the start", function()
    for _, wait in ipairs({ 1000, 6000 }) do
        load()
        die(2)
        send(1, "carry", 2, BODY)
        pass(wait)
        local ends = world.exempt[2]
        world.players[2].at = vector3(3000.0, 0.0, 0.0)
        pass(3000)
        eq(world.exempt[2], ends)
        carries(1, nil)
        pass(4000)
        eq({ world.flags[1][1], world.flags[1][2], #world.flags }, { 2, "hold", 1 })
    end
end)

test("a carrier who runs off at once is not too far away while the game puts them together", function()
    load()
    die(2)
    send(1, "carry", 2, BODY)
    for _ = 1, 4 do
        world.players[1].at = vector3(world.players[1].at.x + 7.0, 0.0, 0.0)
        pass(1000)
    end
    world.players[2].at = world.players[1].at
    pass(3000)
    carries(1, 2)
end)

test("who is far away right after they were put down is reported, everybody else is not", function()
    local function ends(change, body)
        load()
        if body then
            die(2)
        end
        send(1, "carry", 2, body and BODY or ARMS)
        if not body then
            send(2, "answer", last("question", 2)[1], true)
        end
        pass(5000)
        send(1, "release")
        change()
        pass(4000)
        return #world.flags
    end
    local function jump() world.players[2].at = vector3(3000.0, 0.0, 0.0) end
    eq(ends(jump), 1)
    eq(ends(function() end), 0)
    eq(ends(function() world.players[2].at = vector3(60.0, 0.0, 0.0) end), 0)
    eq(ends(function() jump() world.players[2].attached = 101 end), 0, "the server has not heard of the end yet")
    eq(ends(function() jump() world.players[2].bucket = 4 end), 0, "a script moved them")
    eq(ends(function() jump() world.players[2].health = 200 end, true), 0, "they got up in a hospital")
    eq(ends(function() drop(2) end), 0)
    eq(ends(function() pass(4500) jump() end), 1, "as long as the anti-cheat can look away")
    eq(ends(function()
        for i = 1, 6 do
            world.players[2].at = vector3(60.0 * i, 0.0, 0.0)
            pass(1000)
        end
    end), 0, "in a fast car")
end)

test("who stays behind while their carrier is suddenly somewhere else is not reported", function()
    for _, after in ipairs({ 0, 5000 }) do
        load(alone)
        die(2)
        send(1, "carry", 2, BODY)
        pass(5000)
        world.players[1].at = vector3(600.0, 0.0, 0.0)
        pass(after)
        send(1, "release")
        pass(10000)
        eq(world.flags, {})
    end
end)

test("who was moved together with their carrier is not reported", function()
    load()
    die(2)
    send(1, "carry", 2, BODY)
    pass(5000)
    world.players[1].at = vector3(600.0, 0.0, 0.0)
    world.players[2].at = vector3(600.0, 0.0, 0.0)
    send(1, "release")
    pass(10000)
    eq(world.flags, {})
end)

test("who comes off their carrier a moment after a script moved them is not reported", function()
    for _, put in ipairs({ true, false }) do
        load(alone)
        die(2)
        send(1, "carry", 2, BODY)
        world.players[2].attached = 101
        pass(5000)
        world.players[1].at = vector3(600.0, 0.0, 0.0)
        pass(1000)
        world.players[2].attached = nil
        if put then
            send(1, "release")
        end
        pass(12000)
        eq(world.api.isCarried(2), false)
        eq(world.flags, {})
    end
end)

test("a new place that comes late reports nobody", function()
    load()
    die(2)
    send(1, "carry", 2, BODY)
    world.players[2].attached = 101
    world.players[1].at = vector3(500.0, 0.0, 0.0)
    pass(5000)
    send(1, "release")
    world.players[2].attached = nil
    pass(2500)
    world.players[2].at = vector3(500.0, 0.0, 0.0)
    pass(10000)
    eq(world.flags, {})
end)

test("who was carried is followed however it ended, but not when they were moved or got up", function()
    local function flags(finish)
        load()
        die(2)
        send(1, "carry", 2, BODY)
        pass(5000)
        finish()
        pass(1000)
        eq(world.api.isCarried(2), false)
        world.players[2].at = vector3(3000.0, 0.0, 0.0)
        pass(10000)
        return #world.flags
    end
    eq(flags(function() die(1) end), 1, "carrier_dead")
    eq(flags(function() Config.Hooks.IsCuffed = function(id) return id == 1 end end), 1, "cuffed")
    eq(flags(function() drop(1) end), 1, "left")
    eq(flags(function() world.api.release(1) end), 0, "script")
    eq(flags(function() world.caller = "raven_match" world.api.forbid(2, true) end), 0, "forbidden")
    eq(flags(function() world.players[2].health = 150 end), 0, "woke_up")
    load()
    send(1, "carry", 2, ARMS)
    send(2, "answer", last("question", 2)[1], true)
    pass(5000)
    world.players[1].vehicle = 9
    pass(1000)
    world.players[2].at = vector3(3000.0, 0.0, 0.0)
    pass(5000)
    eq(#world.flags, 1, "vehicle")
end)

test("a new carrying does not hide where somebody went, on either side of it", function()
    load()
    die(2)
    send(1, "carry", 2, BODY)
    pass(5000)
    send(1, "release")
    world.players[2].at = vector3(3000.0, 0.0, 0.0)
    near(3, 2)
    send(3, "carry", 2, BODY)
    carries(3, 2)
    eq({ #world.flags, world.flags[1][1] }, { 1, 2 })
    load()
    die(4)
    send(1, "carry", 2, ARMS)
    send(2, "answer", last("question", 2)[1], true)
    pass(5000)
    send(1, "release")
    near(4, 2)
    send(2, "carry", 4, BODY)
    carries(2, 4)
    world.players[2].at = vector3(3000.0, 0.0, 0.0)
    pass(2000)
    eq(world.flags[1][1], 2)
end)

test("a body picked up again at once is not reported while the server has its old place", function()
    load()
    die(2)
    send(1, "carry", 2, BODY)
    world.players[2].attached = 101
    world.players[1].at = vector3(800.0, 0.0, 0.0)
    pass(5000)
    send(1, "release")
    world.players[2].attached = nil
    pass(500)
    send(1, "carry", 2, BODY)
    carries(1, 2)
    eq(world.flags, {})
end)

test("staying attached is no excuse in the end, a door of the map is no jump", function()
    load()
    die(2)
    send(1, "carry", 2, BODY)
    pass(5000)
    send(1, "release")
    world.players[2].attached = 999
    world.players[2].at = vector3(3000.0, 0.0, 0.0)
    pass(10000)
    eq(#world.flags, 1)
    load()
    die(2)
    send(1, "carry", 2, BODY)
    pass(5000)
    send(1, "release")
    pass(4000)
    world.players[2].at = vector3(300.0, 0.0, 0.0)
    pass(5000)
    eq(world.flags, {})
end)

test("a body that was too far away is not picked up where its carrier had it", function()
    load()
    die(2)
    send(1, "carry", 2, BODY)
    pass(5000)
    world.players[2].at = vector3(90.0, 0.0, 0.0)
    pass(3500)
    eq(world.api.isCarrying(1), false)
    send(1, "carry", 2, BODY)
    eq(said(1), "too_far")
end)

test("raven_ambulance is asked who is down, whatever the state says", function()
    load()
    world.running.raven_ambulance = true
    local down = { [2] = true }
    exports.raven_ambulance = { isDown = function(_, id) return down[id] == true end }
    send(1, "carry", 2, BODY)
    carries(1, 2)
    world.players[3].state.isDead = true
    near(4, 3)
    send(4, "carry", 3, BODY)
    eq(said(4), "not_dead")
    exports.raven_ambulance = nil
end)

test("who was just put down is not reported for the old place the server has of them", function()
    load()
    send(1, "carry", 2, ARMS)
    send(2, "answer", last("question", 2)[1], true)
    world.players[2].attached = 101
    world.players[1].at = vector3(200.0, 0.0, 0.0)
    pass(5000)
    send(1, "release")
    world.players[2].attached = nil
    near(3, 1)
    send(2, "carry", 3, ARMS)
    eq(said(2), "too_far")
    eq(world.flags, {})
end)

test("a body that a script moved is not picked up where it was", function()
    load()
    die(2)
    send(1, "carry", 2, BODY)
    pass(5000)
    world.api.release(2)
    send(1, "carry", 2, BODY)
    carries(1, 2)
    pass(5000)
    send(1, "release")
    world.players[2].at = vector3(3000.0, 0.0, 0.0)
    send(1, "carry", 2, BODY)
    eq(said(1), "too_far", "the server has a new place")
    load()
    die(2)
    send(1, "carry", 2, BODY)
    world.players[2].attached = 101
    world.players[1].at = vector3(200.0, 0.0, 0.0)
    pass(5000)
    world.api.release(2)
    send(1, "carry", 2, BODY)
    eq(said(1), "too_far", "a script ended it")
end)

test("away every other look is let go in the end, and a short check counts the same time", function()
    load()
    die(2)
    send(1, "carry", 2, BODY)
    pass(6000)
    local at = world.players[2].at
    for _ = 1, 4 do
        world.players[2].at = vector3(90.0, 0.0, 0.0)
        pass(1000)
        world.players[2].at = at
        pass(1000)
    end
    carries(1, nil)
    load(function(config) config.Limits.check = 200 end)
    die(2)
    send(1, "carry", 2, BODY)
    world.players[2].at = vector3(90.0, 0.0, 0.0)
    pass(2000)
    carries(1, 2)
    pass(1500)
    carries(1, nil)
end)

test("a state that is put back at once wakes nobody", function()
    load()
    world.running.raven_ambulance = true
    world.players[2].state.isDead = true
    send(1, "carry", 2, BODY)
    world.players[2].state.isDead = false
    for _, bag in ipairs(world.bags) do
        bag("player:2", "isDead", false)
    end
    SetTimeout(0, function() world.players[2].state.isDead = true end)
    pass(500)
    carries(1, 2)
end)

test("a body that was just put down is where its carrier stood, also while the server has its old place", function()
    load()
    die(2)
    send(1, "carry", 2, BODY)
    world.players[2].attached = 101
    world.players[1].at = vector3(200.0, 0.0, 0.0)
    pass(5000)
    send(1, "release")
    pass(500)
    send(1, "carry", 2, BODY)
    carries(1, 2)
    eq(world.flags, {})
    send(1, "release")
    world.players[2].attached = nil
    world.players[2].at = vector3(200.0, 0.0, 0.0)
    pass(6000)
    world.players[1].at = vector3(400.0, 0.0, 0.0)
    send(1, "carry", 2, BODY)
    eq(#world.flags, 1, "not for long")
end)

test("a living player is where they are, whoever just put them down", function()
    load()
    world.players[1].job = { name = "police", grade = 0 }
    send(1, "carry", 2, ARMS)
    pass(5000)
    send(1, "release")
    world.players[2].at = vector3(60.0, 0.0, 0.0)
    send(1, "carry", 2, ARMS)
    eq(said(1), "too_far")
    eq(#world.flags, 0)
end)

test("a body that wakes up is let go in every pose, a living player who dies stays in one for both", function()
    load(function(config) config.Poses[1].who = "any" end)
    die(2)
    send(1, "carry", 2, BODY)
    world.players[2].health = 150
    pass(1000)
    carries(1, nil)
    send(1, "carry", 2, BODY)
    send(2, "answer", last("question", 2)[1], true)
    die(2)
    pass(1000)
    carries(1, 2)
end)

test("who loses their character while a hook waits does not begin", function()
    for _, who in ipairs({ 1, 2 }) do
        load()
        die(2)
        Config.Hooks.WillCarry = function() Wait(1000) end
        CreateThread(function() world.api.carry(1, 2, "body") end)
        world.players[who].dropping = true
        pass(2000)
        eq(world.api.isCarrying(1), false)
    end
end)

test("a mistake during a look ends that carrying and the others are still looked after", function()
    load()
    die(2)
    die(4)
    send(1, "carry", 2, BODY)
    send(3, "carry", 4, BODY)
    local attached = GetEntityAttachedTo
    GetEntityAttachedTo = function(ped)
        assert(ped ~= 102, "broken")
        return attached(ped)
    end
    pass(2000)
    GetEntityAttachedTo = attached
    carries(1, nil)
    carries(3, 4)
    eq(#world.warnings, 1)
    die(3)
    pass(1000)
    carries(3, nil)
end)

test("a question that ended while the hook for the name waits is not shown any more", function()
    load()
    Config.Hooks.Name = function() Wait(1000) end
    CreateThread(function() world.api.carry(1, 2, "arms") end)
    drop(1)
    pass(2000)
    eq(last("question", 2), {})
end)

local function forbid(caller, id, on)
    world.caller = caller
    local done = world.api.forbid(id, on)
    world.caller = nil
    return done
end

test("who is forbidden neither carries nor is carried, not for scripts and not by force", function()
    load()
    die(2)
    eq(forbid("raven_match", 2, true), true)
    send(1, "carry", 2, BODY)
    eq(said(1), "forbidden")
    eq({ world.api.carry(1, 2, "body", { force = true }) }, { false, "forbidden" })
    die(4)
    near(4, 1)
    forbid("raven_match", 1, true)
    eq({ world.api.carry(1, 4, "body", { force = true }) }, { false, "forbidden" })
    near(4, 3)
    send(3, "carry", 4, BODY)
    carries(3, 4)
    forbid("raven_match", 1, false)
    forbid("raven_match", 2, false)
    send(1, "carry", 2, BODY)
    carries(1, 2)
end)

test("forbidding ends what is going on, on both sides", function()
    for _, who in ipairs({ 1, 2 }) do
        load()
        local reason
        Config.Hooks.Released = function(_, _, what) reason = what.reason end
        die(2)
        send(1, "carry", 2, BODY)
        forbid("raven_match", who, true)
        carries(1, nil)
        eq({ last("state", 1), last("state", 2), reason, said(1) }, { { 0 }, { 0 }, "forbidden", "forbidden" })
        load()
        send(1, "carry", 2, ARMS)
        local id = last("question", 2)[1]
        forbid("raven_match", who, true)
        eq({ last("question", 2), said(1) }, { {}, "forbidden" })
        send(2, "answer", id, true)
        carries(1, nil)
    end
end)

test("a player forbidden while a hook waits, with the answer or during a takeover, does not begin", function()
    load()
    send(1, "carry", 2, ARMS)
    Config.Hooks.WillCarry = function() Wait(1000) end
    CreateThread(function() send(2, "answer", last("question", 2)[1], true) end)
    forbid("raven_match", 2, true)
    pass(2000)
    carries(1, nil)
    eq(said(1), "forbidden")
    load(function(config) config.Features.takeover = { pause = 0 } end)
    die(2)
    near(3, 1)
    send(1, "carry", 2, BODY)
    Config.Hooks.Released = function() forbid("raven_match", 2, true) end
    send(3, "carry", 2, BODY)
    carries(3, nil)
    eq({ said(3), last("state", 2) }, { "forbidden", { 0 } })
end)

test("every resource takes back only its own, and none stays after a stop or after the player left", function()
    load()
    die(2)
    forbid("one", 2, true)
    forbid("one", 2, true)
    forbid("two", 2, true)
    forbid("one", 2, false)
    forbid("three", 2, false)
    eq(select(2, world.api.carry(1, 2)), "forbidden")
    world.handlers.onResourceStop("one")
    eq(select(2, world.api.carry(1, 2)), "forbidden")
    world.handlers.onResourceStop("two")
    eq(world.api.carry(1, 2), true)
    world.api.release(1)
    forbid("one", 2, true)
    world.handlers["esx:playerLogout"](2)
    eq(select(2, world.api.carry(1, 2)), "forbidden", "another character of the same player")
    local player = world.players[2]
    drop(2)
    world.players[2] = player
    eq(world.api.carry(1, 2), true)
    eq({ forbid("one", 99, true), forbid("one", "x", true) }, { false, false })
end)

test("nothing runs while nobody is carried, and one loop is enough for many", function()
    load()
    eq(#world.threads, 0)
    die(2)
    die(4)
    send(1, "carry", 2, BODY)
    send(3, "carry", 4, BODY)
    eq(#world.threads, 1)
    send(1, "release")
    send(3, "release")
    pass(2000)
    eq(#world.threads, 0)
    send(1, "carry", 2, BODY)
    eq(#world.threads, 1)
end)

test("who is carried gets off alive but not dead", function()
    load()
    die(2)
    send(1, "carry", 2, BODY)
    send(2, "release")
    eq(said(2), "cannot_free")
    carries(1, 2)
    send(3, "release")
    carries(1, 2)
    send(3, "carry", 4, ARMS)
    send(4, "answer", last("question", 4)[1], true)
    send(4, "release")
    carries(3, nil)
end)

test("features.free decides whether who was not asked gets off", function()
    load(function(config) config.Features.free = { forced = false } end)
    world.players[1].job = { name = "police", grade = 0 }
    send(1, "carry", 2, SHOULDER)
    send(2, "release")
    eq(said(2), "cannot_free")
    carries(1, 2)
    send(3, "carry", 4, ARMS)
    send(4, "answer", last("question", 4)[1], true)
    send(4, "release")
    carries(3, nil)
end)

test("nobody begins in a zone, except the jobs it lets", function()
    load(function(config) config.Zones = { { coords = vector3(0.0, 0.0, 0.0), radius = 50.0, jobs = { "ambulance" } } } end)
    die(2)
    send(1, "carry", 2, BODY)
    eq(said(1), "zone")
    world.players[1].job = { name = "ambulance", grade = 0 }
    send(1, "carry", 2, BODY)
    pass(5000)
    carries(1, 2)
end)

test("WillCarry refuses with a text, counts for scripts, and a mistake in it refuses too", function()
    load()
    die(2)
    Config.Hooks.WillCarry = function(playerId, targetId, what)
        eq({ playerId, targetId, what.pose, what.dead }, { 1, 2, "body", true })
        return false, "Not in a match"
    end
    send(1, "carry", 2, BODY)
    eq(last("notify", 1)[1], "Not in a match")
    local done, why = world.api.carry(1, 2, "body", { force = true })
    eq({ done, why }, { false, "Not in a match" })
    Config.Hooks.WillCarry = function() error("typo") end
    send(1, "carry", 2, BODY)
    carries(1, nil)
end)

test("Carried and Released tell what happened", function()
    load()
    local heard = {}
    Config.Hooks.Carried = function(a, b, what) heard[#heard + 1] = { "carried", a, b, what.takeover } end
    Config.Hooks.Released = function(a, b, what) heard[#heard + 1] = { what.reason, a, b } end
    die(2)
    near(3, 1)
    send(1, "carry", 2, BODY)
    pass(5000)
    send(3, "carry", 2, BODY)
    world.api.release(2)
    eq(heard, { { "carried", 1, 2 }, { "taken", 1, 2 }, { "carried", 3, 2, 1 }, { "script", 3, 2 } })
end)

test("a hook that picks somebody up while a body changes hands leaves one carrying", function()
    load(function(config) config.Features.takeover = { pause = 0 } end)
    die(2)
    near(3, 1)
    near(4, 1)
    send(1, "carry", 2, BODY)
    local once = false
    Config.Hooks.Released = function()
        if not once then
            once = true
            world.api.carry(4, 2)
        end
    end
    send(3, "carry", 2, BODY)
    carries(4, 2)
    eq(world.api.isCarrying(3), false)
    eq(said(3), "taken")
end)

test("the export follows the same rules, and force leaves out the question and the pause", function()
    load()
    local done, why = world.api.carry(1, 2, "arms")
    eq({ done, why }, { true, "asked" })
    eq({ world.api.carry(1, 2, "arms", { force = true }) }, { true })
    carries(1, 2)
    eq({ world.api.carry(1, 3, "nope") }, { false, "no_pose" })
    eq({ world.api.carry("x", 3) }, { false, "gone" })
    die(4)
    near(5, 3)
    eq({ world.api.carry(3, 4) }, { true })
    eq(select(2, world.api.getCarried(3)), "body", "the first pose that fits")
    eq({ world.api.carry(5, 4, "body", { force = true }) }, { true })
    carries(5, 4)
    world.players[6].at = vector3(700.0, 0.0, 0.0)
    eq({ world.api.carry(3, 6, "arms", { force = true }) }, { false, "too_far" })
    eq(world.api.release(4), true)
    eq(world.api.release(4), false)
    eq(world.api.release("nobody"), false)
end)

test("the state that changes is looked at right away", function()
    load()
    world.running.raven_ambulance = true
    world.players[2].state.isDead = true
    send(1, "carry", 2, BODY)
    world.players[2].state.isDead = false
    for _, bag in ipairs(world.bags) do
        bag("player:2", "isDead", false)
    end
    pass(100)
    carries(1, nil)
end)

local function rot(options)
    load(function(config) config.Features.rot = options end)
end

test("an old body harms its carrier, but no job of the config and no fresh body", function()
    rot({ after = 60 })
    die(2)
    source = 2
    world.handlers["esx:onPlayerDeath"]()
    pass(50000)
    send(1, "carry", 2, BODY)
    pass(5000)
    eq(last("rot", 1), nil)
    pass(6000)
    eq(last("rot", 1), { true })
    world.players[1].job = { name = "ambulance", grade = 0 }
    pass(1000)
    eq(last("rot", 1), { false })
end)

test("saying to have died long ago does not make a body old", function()
    rot({ after = 60 })
    source = 2
    world.handlers["esx:onPlayerDeath"]()
    pass(100000)
    die(2)
    send(1, "carry", 2, BODY)
    pass(5000)
    eq(last("rot", 1), nil)
    pass(56000)
    eq(last("rot", 1), { true }, "without a time it counts from the first carrying")
end)

test("rot is off by default and listens to nothing", function()
    load()
    eq(world.handlers["esx:onPlayerDeath"], nil)
    die(2)
    send(1, "carry", 2, BODY)
    pass(700000)
    eq(last("rot", 1), nil)
end)

local function off(name, value)
    load(function(config) config.Features[name] = value or false end)
end

test("bodies off", function()
    off("bodies")
    die(2)
    send(1, "carry", 2, BODY)
    eq(said(1), "off")
    eq({ world.api.carry(1, 2, nil, { force = true }) }, { false, "no_pose" })
    eq(world.loaded, 4)
end)

test("living off", function()
    off("living")
    send(1, "carry", 2, ARMS)
    eq(said(1), "off")
    eq(world.events["raven_hold:answer"], nil)
    eq({ world.api.carry(1, 2, "arms", { force = true }) }, { false, "no_pose" })
end)

test("jobs off", function()
    off("jobs")
    world.players[1].job = { name = "police", grade = 5 }
    send(1, "carry", 2, ARMS)
    eq(said(1), "asked")
    carries(1, nil)
end)

test("free off", function()
    off("free")
    send(1, "carry", 2, ARMS)
    send(2, "answer", last("question", 2)[1], true)
    send(2, "release")
    carries(1, 2)
end)

test("takeover off", function()
    off("takeover")
    die(2)
    near(3, 1)
    send(1, "carry", 2, BODY)
    pass(60000)
    send(3, "carry", 2, BODY)
    eq(said(3), "taken")
    carries(1, 2)
end)

test("vehicle off", function()
    off("vehicle")
    die(2)
    send(1, "carry", 2, BODY)
    world.players[1].vehicle = 9
    pass(1000)
    carries(1, nil)
end)

test("zones off", function()
    load(function(config)
        config.Features.zones = false
        config.Zones = { { coords = vector3(0.0, 0.0, 0.0), radius = 50.0 } }
    end)
    die(2)
    send(1, "carry", 2, BODY)
    carries(1, 2)
end)

test("the config as it comes has no complaint", function()
    load()
    eq(world.warnings, {})
    eq(world.loaded, 5)
end)

local ESCORT <const> = 5

--@ Player 2 is in handcuffs
local function cuffs(tweak)
    local worn = { [2] = true }
    load(function(config)
        config.Hooks.IsCuffed = function(playerId) return worn[playerId] == true end
        if tweak then
            tweak(config)
        end
    end)
    return worn
end

test("a pose for handcuffs begins only through the export, and only for somebody who has them", function()
    cuffs()
    send(1, "carry", 2, ESCORT)
    eq({ said(1), last("question", 2) }, { "off", nil })
    eq({ world.api.carry(1, 3, "escort", { force = true }) }, { false, "not_cuffed" })
    eq({ world.api.carry(2, 1, "escort", { force = true }) }, { false, "cuffed" })
    eq({ world.api.carry(1, 2, "escort", { force = true }) }, { true })
    eq({ world.api.getCarried(1) }, { 2, "escort" })
    eq(last("state", 2), { 2, 1, ESCORT })
end)

test("who is walked along can not get off, the officer lets go", function()
    cuffs()
    world.api.carry(1, 2, "escort", { force = true })
    send(2, "release")
    eq(said(2), "cannot_free")
    carries(1, 2)
    send(1, "release")
    carries(1, nil)
end)

test("it ends when the handcuffs come off, in a vehicle and when they die", function()
    local why
    for reason, change in pairs({
        uncuffed = function(worn) worn[2] = nil end,
        vehicle = function() world.players[1].vehicle = 9 end,
        died = function() die(2) end,
    }) do
        local worn = cuffs(function(config)
            config.Hooks.Released = function(_, _, what) why = what.reason end
        end)
        world.api.carry(1, 2, "escort", { force = true })
        pass(3000)
        carries(1, 2)
        change(worn)
        pass(1200)
        carries(1, nil)
        eq(why, reason)
    end
end)

test("walking somebody along does not need the switch for carrying the living", function()
    cuffs(function(config) config.Features.living = false end)
    eq({ world.api.carry(1, 2, "escort", { force = true }) }, { true })
end)

test("raven_police is asked who is in handcuffs, without it nobody is", function()
    load()
    local asked = {}
    rawset(exports, "raven_police", { isCuffed = function(_, id)
        asked[#asked + 1] = id
        return id == 2
    end })
    eq({ Config.Hooks.IsCuffed(2), #asked }, { false, 0 })
    world.running.raven_police = true
    eq({ Config.Hooks.IsCuffed(2), Config.Hooks.IsCuffed(1), asked }, { true, false, { 2, 1 } })
    exports.raven_police = nil
end)
