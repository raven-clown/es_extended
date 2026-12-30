local kit = load_module("raven_radiolist/tests/game_kit.lua")
local fire, nui, got, sent, step = kit.fire, kit.nui, kit.got, kit.sent, kit.step
local world
local ROOM <const>, FACE <const> = 1006767, "abcdefghijkl"

local function boot(...)
    world = kit.boot(...)
    return nui("ready")
end

local function open()
    world.commands.radio(0, {})
    return got("window")
end

--@ What the page asks, and how the server answers it
local function ask(data, ...)
    local answer
    world.sent = {}
    world.nui.ask(data, function(value) answer = value end)
    local question = sent("ask")[1]
    if question and select("#", ...) > 0 then
        fire("raven_radiolist:answer", question[1], ...)
    end
    return answer, question
end

local function code(key, ...)
    return (RavenNotice.new(Config.Locale).pack(key, "error", ...))
end

test("radio rooms window: what the page knows from the start", function()
    local setup = boot().window
    eq({ setup.min, setup.max, setup.decimals, setup.avatars, setup.side }, { "1", "999.99", 2, 12, 192 })
    eq(setup.api, "http://10.0.0.5:30120/raven_radiolist")
    eq(setup.hosts, nil)
    eq(boot(function(config) config.Features.window = false end).window, nil)
    eq(boot(function(config) config.Pictures.url = "https://radio.example.com/x" end).window.api, "https://radio.example.com/x")
end)

test("radio rooms window: opens at once, and the own name comes with the answer", function()
    boot()
    local window = open()
    eq({ window.id, window.job, window.channel, window.phone }, { 1, "Police", 0, false })
    local question = sent("ask")[1]
    eq(question[2], "open")
    fire("raven_radiolist:answer", question[1], false, "Ann", FACE)
    local me = got("me")
    eq({ me.name, me.picture }, { "Ann", "http://10.0.0.5:30120/raven_radiolist/p/" .. FACE .. ".webp" })
    nui("close")
    eq({ #sent("closed"), world.focus }, { 1, false })
    fire("raven_radiolist:rooms", {}, {})
    eq(got("rooms"), nil)
end)

test("radio rooms window: the rooms and the people in them", function()
    boot(function(config) config.Hooks.ShowName = function(_, name) return name:upper() end end)
    open()
    fire("raven_radiolist:rooms", { ROOM, 3, 3, "Bakery", 1000500, 1, 0, "" }, { 1, 5 })
    local page = got("rooms")
    eq(page.rooms[1], { channel = ROOM, text = "67.67", count = 3, password = true, job = true, label = "Bakery" })
    eq(page.rooms[2], { channel = 1000500, text = "5", count = 1, password = false, job = false })
    eq(page.fixed[1], { channel = 1, count = 5, text = "1", label = Config.Channels.list[1].label })
    fire("raven_radiolist:some", {}, { ROOM, 2 }, { 1000500 })
    page = got("some")
    eq({ page.counts[1].count, page.gone }, { 2, { 1000500 } })
    fire("raven_radiolist:people", ROOM, { 7, "Bob", 1, 4, 8, "Cid", 2, "phone/abc" }, { 7 })
    page = got("people")
    eq(page.people[1], { id = 7, name = "BOB", muted = true, deaf = false, picture = 4 })
    eq({ page.people[2].deaf, page.people[2].picture, page.talking }, { true, 0, { 7 } })
    world.phone = "https://phone/"
    fire("raven_radiolist:person", ROOM, { 8, "Cid", 0, "phone/abc" }, { 7 })
    page = got("person")
    eq({ page.people[1].picture, page.gone }, { "https://phone/abc", { 7 } })
    fire("raven_radiolist:moved", ROOM, 1000550)
    eq(got("moved").text, "5.50")
end)

test("radio rooms window: every question reaches the server with nothing the page made up", function()
    boot()
    open()
    local _, question = ask({ action = "create", frequency = "67.67", password = "abc", lock = "yes" })
    eq({ table.unpack(question, 2) }, { "create", "67.67", "abc", false })
    _, question = ask({ action = "change", channel = ROOM, lock = true })
    eq({ table.unpack(question, 2) }, { "change", ROOM, { lock = true } })
    _, question = ask({ action = "change", channel = ROOM, password = false, frequency = "5" })
    eq(question[4], { frequency = "5", password = false })
    _, question = ask({ action = "enter", frequency = "5" })
    eq({ table.unpack(question, 2) }, { "enter", "5", false })
    eq(ask({ action = "eval" }).why, Config.Locale.refused)
    nui("close")
    eq(ask({ action = "delete", channel = ROOM }).why, Config.Locale.refused)
end)

test("radio rooms window: answers, and none", function()
    boot()
    open()
    eq(ask({ action = "look", channel = ROOM }, false), {})
    local wait = ask({ action = "enter", frequency = "5" }, code("room_wait"), 12)
    eq({ wait.why, wait.code }, { "Too many wrong passwords, wait 12 seconds", "room_wait" })
    eq(ask({ action = "link", url = "https://imgur.com/a.png" }, false, "key").value, "key")
    eq(ask({ action = "picture", value = FACE }, false, FACE).value, "http://10.0.0.5:30120/raven_radiolist/p/" .. FACE .. ".webp")
    local answer
    world.nui.ask({ action = "link", url = "x" }, function(value) answer = value end)
    local late = world.timers[#world.timers]
    eq(late.ms, 18000)
    late.fn()
    eq(answer.why, Config.Locale.room_no_answer)
    answer = nil
    fire("raven_radiolist:answer", sent("ask")[1][1], false, "key")
    eq(answer, nil)
end)

test("radio rooms window: stays open in a room, and says nothing twice", function()
    boot(function(config) config.ListAtStart = "hidden" end)
    open()
    world.changed(ROOM)
    local tuned = got("tuned")
    eq({ tuned.channel, tuned.text, world.exported.isOpen(), #world.told }, { ROOM, "67.67", true, 0 })
    eq(world.kvp.channel, nil)
    nui("close")
    world.changed(0)
    eq(world.told, { Config.Locale.left })
    world.changed(ROOM)
    eq(world.told[2], "Radio channel 67.67")
    boot(function(config) config.Rooms.closeOnJoin = true end)
    open()
    world.changed(ROOM)
    eq(world.exported.isOpen(), false)
end)

test("radio rooms window: why the server took no channel stands in it", function()
    boot()
    open()
    fire("raven_radiolist:notice", RavenNotice.new(Config.Locale).pack("restricted", "error"))
    eq({ got("error").text, #world.told }, { Config.Locale.restricted, 0 })
end)

test("radio rooms window: the list shows the frequency", function()
    boot()
    kit.list(ROOM, { 1, 0, "Ann" })
    eq(got("list").channel, "67.67")
end)

test("radio rooms window: the command goes to a room without the window", function()
    boot()
    world.commands.radio(0, { "67.67", "abc" })
    local question = sent("ask")[1]
    eq({ table.unpack(question, 2) }, { "enter", "67.67", "abc" })
    fire("raven_radiolist:answer", question[1], code("room_wrong"))
    eq(world.told, { "Wrong password" })
    eq(world.exported.isOpen(), false)
    world.commands.radio(0, { "0" })
    eq(kit.asked(), 0)
end)

test("radio rooms window: another job while it is open", function()
    boot()
    open()
    world.me = { group = "user", job = { name = "unemployed", label = "Nobody", grade = 0 } }
    step()
    local page = got("job")
    eq({ page.action, page.job }, { "job" })
    step()
    eq(got("job"), nil)
end)

test("radio quiet: nobody hears a player whose microphone is off", function()
    boot()
    open()
    world.sent, world.ran = {}, {}
    nui("quiet", { muted = true })
    eq({ RadioQuiet.muted(), RadioQuiet.deaf(), world.ran[1] }, { true, false, "-radiotalk" })
    eq({ got("quiet").muted, sent("quiet") }, { true, { { 1 } } })
    fire("pma-voice:radioActive", true)
    eq(#world.ran, 2)
    nui("quiet", { muted = false })
    fire("pma-voice:radioActive", true)
    eq(#world.ran, 2)
    eq(#sent("quiet"), 0)
    step()
    eq(sent("quiet"), { { 0 } })
end)

test("radio quiet: many clicks are one message, and the last one counts", function()
    boot()
    open()
    world.sent = {}
    for i = 1, 9 do nui("quiet", { muted = i % 2 == 1 }) end
    eq(sent("quiet"), { { 1 } })
    step()
    eq(#sent("quiet"), 0)
    nui("quiet", { deaf = true })
    eq(sent("quiet"), { { 3 } })
end)

test("radio quiet: the sound is off and comes back as it was, with either voice resource", function()
    boot()
    open()
    nui("quiet", { deaf = true })
    eq({ world.volume, world.bits }, { 0, 0 })
    fire("onClientResourceStart", "pma-voice")
    nui("quiet", { deaf = false })
    eq(world.volume, 60)
    world.raven = true
    nui("quiet", { deaf = true })
    eq({ world.volume, world.bits }, { 60, 1024 })
    fire("onResourceStop", "raven_radiolist")
    eq(world.bits, 0)
end)

test("radio quiet: a new character hears everything, and a switch that is off does nothing", function()
    boot()
    nui("quiet", { muted = true, deaf = true })
    fire("esx:onPlayerLogout")
    eq({ RadioQuiet.muted(), RadioQuiet.deaf(), world.volume }, { false, false, 60 })
    boot(function(config) config.Features.mute, config.Features.deafen = false, false end)
    nui("quiet", { muted = true, deaf = true })
    eq({ RadioQuiet.muted(), RadioQuiet.deaf(), world.exported.setMuted(true) }, { false, false, false })
end)
