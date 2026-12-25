--@ The game of one player: who is near is told to the server, and phones nearby get quieter with every step away

local world
local POINT = {}
local function point(x, y)
    return setmetatable({ x = x, y = y or 0.0 }, POINT)
end
POINT.__sub = function(a, b) return point(a.x - b.x, a.y - b.y) end
POINT.__len = function(a) return math.sqrt(a.x * a.x + a.y * a.y) end

function GetGameTimer() return world.time end
function PlayerId() return 0 end
function PlayerPedId() return 0 end
function GetPlayerPed(player) return player end
function GetEntityCoords(ped) return world.at[ped] or point(0.0) end
function GetPlayerServerId(player) return player + 100 end
function GetPlayerFromServerId(id) return world.at[id - 100] and id - 100 or -1 end
function GetActivePlayers()
    local out = { 0 }
    for player in pairs(world.at) do
        out[#out + 1] = player
    end
    table.sort(out)
    return out
end
function GetGameplayCamRot() return { z = 0.0 } end
function RegisterNetEvent(name, fn) world.net[name:gsub("raven_phone:", "")] = fn end
function TriggerServerEvent(name, ...) world.sent[#world.sent + 1] = { ... } end

local function go(thread)
    local ok, wait = coroutine.resume(thread)
    if not ok then
        error(wait, 0)
    end
    if coroutine.status(thread) ~= "dead" then
        world.threads[#world.threads + 1] = { thread, world.time + wait }
    end
end
function CreateThread(fn) go(coroutine.create(fn)) end
function Wait(ms) coroutine.yield(ms) end

local function pass(ms)
    local stop = world.time + ms
    while true do
        local at
        for i, entry in ipairs(world.threads) do
            if entry[2] <= stop and (not at or entry[2] < world.threads[at][2]) then
                at = i
            end
        end
        if not at then
            break
        end
        local entry = table.remove(world.threads, at)
        world.time = entry[2]
        go(entry[1])
    end
    world.time = stop
end

local function start()
    world = { time = 0, at = {}, net = {}, sent = {}, threads = {}, page = {}, voice = {}, reach = {} }
    Config = nil
    for _, name in ipairs({ "sounds", "calls", "music" }) do
        Config = Config or {}
        load_module("raven_phone/config/config." .. name .. ".lua")
    end
    Config.VoiceHear = function(id, volume) world.voice[id] = volume or false end
    Config.VoiceReach = function(ids, gone) world.reach[#world.reach + 1] = { ids, gone } end
    PhoneAround = nil
    load_module("raven_phone/client/around.lua")
    PhoneAround.send = function(what, data) world.page[#world.page + 1] = data end
end

local function level(id)
    for i = #world.page, 1, -1 do
        if world.page[i].id == id then
            return world.page[i].level
        end
    end
end

test("who_is_near_is_told_once_and_again_when_it_changes", function()
    start()
    world.at = { [1] = point(5.0), [2] = point(80.0) }
    PhoneAround.start("call", 14.0, 24, "harbor", 60)
    pass(3000)
    eq(world.sent, { { "call", "101", "harbor", 60 } })
    world.at[2] = point(6.0)
    pass(1000)
    eq(world.sent[2], { "call", "101,102", "harbor", 60 })
    PhoneAround.stop("call")
    eq(world.sent[3], { "call", "" })
    pass(5000)
    eq({ #world.sent, #world.threads }, { 3, 0 })
end)

test("alone_nothing_is_sent", function()
    start()
    PhoneAround.start("call", 14.0, 24, "harbor", 60)
    pass(3000)
    PhoneAround.stop("call")
    PhoneAround.once(14.0, 24, "drop", 60)
    eq(world.sent, {})
end)

test("a_phone_gets_quieter_with_every_step_and_is_gone_at_the_end", function()
    start()
    world.at[1] = point(1.0)
    world.net.near(101, "call", { "harbor", 60 })
    local before = level("101call")
    for _, far in ipairs({ 4.0, 8.0, 12.0 }) do
        world.at[1] = point(far)
        pass(400)
        local now = level("101call")
        eq(now < before and now > 0, true)
        before = now
    end
    world.at[1] = point(15.0)
    pass(400)
    eq(level("101call"), 0)
    world.at[1] = point(3.0)
    pass(400)
    eq(level("101call") > 0, true)
end)

test("it_stops_at_once_when_it_is_answered_or_the_player_is_gone", function()
    start()
    world.at = { [1] = point(2.0), [2] = point(3.0) }
    world.net.near(101, "call", { "harbor", 60 })
    world.net.near(102, "call", { "harbor", 60 })
    pass(300)
    world.net.near(101, "call", false)
    pass(200)
    eq(level("101call"), 0)
    world.at[2] = nil
    pass(200)
    eq(level("102call"), 0)
    world.net.near(102, "call", false)
    pass(400)
    eq(#world.threads, 0)
end)

test("of_many_phones_only_the_nearest_play", function()
    start()
    for i = 1, 9 do
        world.at[i] = point(i + 0.0)
        world.net.near(100 + i, "call", { "harbor", 60 })
    end
    pass(400)
    local playing = 0
    for i = 1, 9 do
        if (level(("%dcall"):format(100 + i)) or 0) > 0 then
            playing = playing + 1
        end
    end
    eq({ playing, level("101call") > 0, level("109call") or 0 }, { Config.Around.heard, true, 0 })
end)

test("the_voice_of_a_speaker_fades_and_goes_back_to_normal", function()
    start()
    world.at[1] = point(1.0)
    world.net.near(101, "speaker", { 300 })
    pass(200)
    local close = world.voice[300]
    world.at[1] = point(6.0)
    pass(200)
    eq(world.voice[300] < close and world.voice[300] > 0, true)
    world.at[1] = point(9.0)
    pass(200)
    eq(world.voice[300], false)
    world.at[1] = point(2.0)
    pass(200)
    eq(world.voice[300] > 0, true)
    world.net.near(101, "speaker", false)
    pass(400)
    eq({ world.voice[300], #world.threads }, { false, 0 })
end)

test("the_own_voice_reaches_who_stands_at_a_speaker_and_nobody_after", function()
    start()
    world.net.reach({ 7, 8 })
    pass(1500)
    world.net.reach({ 8 })
    eq(world.reach[#world.reach], { { 8 }, { [7] = true } })
    world.net.reach({})
    eq(world.reach[#world.reach], { {}, { [8] = true } })
    pass(3000)
    eq(#world.threads, 0)
end)

test("music_goes_on_where_it_is_and_changes_without_a_break", function()
    start()
    world.at = { [1] = point(5.0) }
    PhoneAround.start("music", 16.0, 24, "aaaaaaaaaaa", 60, 10)
    pass(2100)
    world.at[2] = point(6.0)
    pass(1000)
    eq({ world.sent[1], world.sent[2][2], math.floor(world.sent[2][5]) }, { { "music", "101", "aaaaaaaaaaa", 60, 10.0 }, "101,102", 12 })
    PhoneAround.start("music", 16.0, 24, "bbbbbbbbbbb", 60, 0)
    eq({ #world.sent, world.sent[3][2], world.sent[3][3] }, { 3, "101,102", "bbbbbbbbbbb" })
    PhoneAround.stop("music")
    eq(world.sent[4], { "music", "" })
end)

test("music_nearby_is_told_to_the_page_with_its_place_and_ends", function()
    start()
    world.at = { [1] = point(4.0), [2] = point(5.0), [3] = point(6.0) }
    for id = 1, 3 do
        world.net.near(100 + id, "music", { "aaaaaaaaaaa", 60, 30.0 })
    end
    pass(400)
    eq({ level("101music") > 0, level("102music") > 0, level("103music") }, { true, true, nil })
    local first = world.page[1]
    eq({ first.song, first.volume, first.at }, { "aaaaaaaaaaa", 60, 30.0 })
    pass(5000)
    world.net.near(101, "music", { "bbbbbbbbbbb", 60, 0.0 })
    pass(400)
    eq(world.page[#world.page].song, "bbbbbbbbbbb")
    world.net.near(101, "music", false)
    pass(400)
    eq({ level("101music"), level("103music") > 0 }, { 0, true })
end)
