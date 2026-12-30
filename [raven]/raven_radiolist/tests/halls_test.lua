local kit = load_module("raven_radiolist/tests/kit.lua")
local fire, tick, ask, told, request, pass = kit.fire, kit.tick, kit.ask, kit.told, kit.request, kit.pass
local world
local ROOM <const> = 1006767

--@ The channel of a room
local function at(frequency)
    return 1000000 + math.floor(frequency * 100 + 0.5)
end

local function boot(change, ...)
    world = kit.boot(function(config)
        world = kit.world
        if change then change(config) end
    end, ...)
end

--@ The messages of the last round to one player: { event, ... }
local function got(id, event)
    for _, message in ipairs(world.sent) do
        if message[2] == id and message[1] == "raven_radiolist:" .. event then
            return table.pack(table.unpack(message, 3))
        end
    end
end

--@ What only this player was told: own, fold and moved
local function whispered(id, event)
    local last
    for _, message in ipairs(world.window) do
        if message[1] == event and message[2] == id then last = message end
    end
    return last and { table.unpack(last, 3, last.n) }
end

test("radio rooms server: made, seen in the open windows, joined and left", function()
    boot()
    eq({ request(2, "open") }, { true, "Bob", 0 })
    eq({ request(1, "open") }, { true, "Ann", 0 })
    tick()
    eq(got(1, "rooms")[1], {})
    eq(got(1, "rooms")[2], { 1, 0, 2, 0, 4, 0 })
    eq(got(2, "rooms")[2], {})
    eq(request(2, "create", "67.67"), true)
    eq({ world.voice[2], world.exported.getRoom("67.67").owner }, { ROOM, 2 })
    eq(whispered(2, "own"), { { ROOM } })
    tick()
    eq(got(1, "some")[1], { ROOM, 1, 0, "" })
    eq(request(1, "enter", "67,67"), true)
    tick()
    eq(got(2, "some")[2], { ROOM, 2 })
    eq(world.exported.getRoom(ROOM).members, { 1, 2 })
    ask(1, 0)
    tick()
    eq(got(2, "some")[2], { ROOM, 1 })
    eq(told(), "")
end)

test("radio rooms server: the password stays on the server, and wrong ones have to wait", function()
    boot()
    eq(request(2, "create", "67.67", "hemlig-7431"), true)
    request(1, "open")
    tick()
    eq(got(1, "rooms")[1], { ROOM, 1, 1, "" })
    eq({ (request(1, "enter", "67.67")), (request(1, "enter", "67.67", "")) }, { "room_password", "room_password" })
    for _ = 1, 2 do eq((request(1, "enter", "67.67", "guess")), "room_wrong") end
    eq({ request(1, "enter", "67.67", "guess") }, { "room_wait", 5 })
    eq((request(1, "enter", "67.67", "hemlig-7431")), "room_wait")
    pass(5000)
    eq(request(1, "enter", "67.67", "hemlig-7431"), true)
    eq(world.voice[1], ROOM)
    local function search(value, path)
        if type(value) == "table" then
            for key, one in pairs(value) do search(one, path .. "." .. tostring(key)) end
        elseif type(value) == "string" and value:find("hemlig", 1, true) then
            error("the password is in " .. path)
        end
    end
    search({ world.sent, world.window, world.notices, world.logs, world.said, world.exported.getRooms(), world.exported.getRoom(ROOM) }, "out")
end)

test("radio rooms server: the voice resource asks the rules whichever way somebody comes", function()
    boot()
    request(2, "create", "67", "abc")
    eq({ world.guards[at(67)](1), world.guards[at(67)](2) }, { false, true })
    ask(1, 67)
    eq(told(), "room_password")
    kit.sneak(1, at(67))
    eq(world.voice[1], nil)
    eq(request(2, "delete", at(67)), true)
    kit.sneak(1, at(67))
    tick()
    eq({ world.voice[1], told() }, { nil, "lost_channel" })
    eq({ world.guards[at(67)], world.voice[2] }, {})
end)

test("radio rooms server: frequencies that can not be one", function()
    boot(function(config) config.Rooms.perPlayer = 0 end)
    world.voice[3], world.state[3] = 80, 80
    for text, why in pairs({ ["1"] = "room_fixed", ["901"] = "room_fixed", ["0.5"] = "bad_frequency", ["1000"] = "bad_frequency", abc = "bad_frequency", ["80"] = "room_taken" }) do
        eq((request(2, "create", text)), why, text)
    end
    for _, bad in ipairs({ {}, true, 0 / 0 }) do eq((request(2, "create", bad)), "bad_frequency") end
    eq(request(2, "create", "50"), true)
    eq((request(1, "create", "50")), "room_taken")
    eq((request(1, "enter", "50.50")), "room_none")
    eq((request(1, "enter", "901")), "restricted")
    world.exported.allowChannel(3, 60)
    eq((request(1, "create", "60")), "room_taken")
end)

test("radio rooms server: a number of rooms for each player and for everybody", function()
    boot(function(config) config.Rooms.most = 2 end)
    eq({ request(2, "create", "50"), (request(2, "create", "51")) }, { true, "room_yours" })
    eq(request(1, "create", "52"), true)
    eq((request(3, "create", "53")), "room_most")
end)

test("radio rooms server: a room of a job", function()
    boot(function(config) config.Rooms.notJobs = { "baker" } end)
    world.players[1].label = "Police Department"
    eq((request(2, "create", "50", false, true)), "room_no_lock")
    eq(request(1, "create", "50", false, true), true)
    eq({ world.exported.getRoom("50").job, world.exported.getRoom("50").label }, { "police", "Police Department" })
    eq((request(2, "enter", "50")), "room_job")
    world.players[2].job = "police"
    eq(request(2, "enter", "50"), true)
    tick()
    world.players[2].job = "baker"
    fire("esx:setJob", nil, 2)
    tick()
    eq({ world.voice[2], told() }, { nil, "lost_channel" })
    world.players[1].job = "baker"
    fire("esx:setJob", nil, 1)
    tick()
    eq({ world.voice[1], told() }, { nil, "lost_channel" })
    eq((request(1, "delete", at(50))), "room_not_yours")
end)

test("radio rooms server: the owner changes everything, nobody else does", function()
    boot()
    request(2, "create", "50", "abc")
    request(3, "enter", "50", "abc")
    tick()
    eq((request(3, "change", at(50), { frequency = "51" })), "room_not_yours")
    eq((request(3, "delete", at(50))), "room_not_yours")
    eq((request(2, "change", at(999), {})), "room_none")
    for _, bad in ipairs({ "x", 5, false }) do eq((request(2, "change", at(50), bad)), "refused") end
    request(3, "open")
    request(3, "look", at(50))
    tick()
    eq(request(2, "change", at(50), { frequency = "67.67" }), true)
    eq({ world.voice[2], world.voice[3], world.guards[at(50)] }, { ROOM, ROOM })
    eq(whispered(3, "moved"), { at(50), ROOM })
    tick()
    eq(got(3, "some")[3], { at(50) })
    eq((request(1, "enter", "67.67")), "room_password")
    eq(request(2, "change", ROOM, { password = false }), true)
    eq(request(1, "enter", "67.67"), true)
    eq((request(2, "change", ROOM, { frequency = "nonsense" })), "bad_frequency")
    eq((request(2, "change", ROOM, { frequency = "1" })), "room_fixed")
    eq(request(2, "change", ROOM, { frequency = "67.67" }), true)
    eq(told(), "")
end)

test("radio rooms server: somebody a script let in goes along to another frequency", function()
    boot()
    request(2, "create", "50", "abc")
    world.invoking = "event"
    world.exported.setChannel(3, at(50))
    world.invoking = nil
    tick()
    request(2, "change", at(50), { frequency = "51", password = "new" })
    tick()
    eq({ world.voice[3], told() }, { at(51), "" })
    fire("onResourceStop", nil, "event")
    tick()
    eq(world.voice[3], at(51))
end)

test("radio rooms server: a deleted room leaves nobody talking", function()
    boot()
    request(2, "create", "50")
    request(1, "enter", "50")
    tick()
    eq(request(2, "delete", at(50)), true)
    eq({ world.voice[1], world.voice[2], told() }, { nil, nil, "room_gone" })
    tick()
    eq((request(1, "enter", "50")), true)
    eq(world.exported.getRoom("50"), nil)
end)

test("radio rooms server: the next one owns the room, and an empty one goes away", function()
    boot()
    request(2, "create", "50", "abc")
    request(1, "enter", "50", "abc")
    tick()
    request(1, "open")
    ask(2, 0)
    tick()
    eq({ world.exported.getRoom("50").owner, told() }, { 1, "room_owner" })
    eq(whispered(1, "own"), { { at(50) } })
    world.voice[1], world.players[1] = nil, nil
    fire("playerDropped", 1)
    tick()
    eq(world.exported.getRoom("50").owner, nil)
    pass(59000)
    tick()
    eq(world.exported.getRoom("50") ~= nil, true)
    pass(2000)
    tick()
    eq({ world.exported.getRoom("50"), world.guards[at(50)] }, {})
end)

test("radio rooms server: a restart of the voice resource changes no owner and closes no room", function()
    boot()
    request(2, "create", "50", "abc")
    request(1, "enter", "50", "abc")
    tick()
    world.runs, world.voice, world.state = false, {}, {}
    fire("onResourceStop", nil, "pma-voice")
    tick()
    pass(300000)
    tick()
    world.runs, world.guards = true, {}
    fire("onServerResourceStart", nil, "pma-voice")
    eq(type(world.guards[at(50)]), "function")
    pass(4000)
    ask(1, 50)
    ask(2, 50)
    tick()
    pass(20000)
    tick()
    eq({ world.voice[1], world.voice[2], world.exported.getRoom("50").owner, told() }, { at(50), at(50), 2, "" })
end)

test("radio rooms server: a restart of this resource keeps the rooms and everybody in them", function()
    boot()
    request(2, "create", "67.67", "abc")
    request(1, "enter", "67.67", "abc")
    tick()
    fire("onResourceStop", nil, "raven_radiolist")
    eq(next(world.guards), nil)
    local before = world
    boot(nil, { "1", "2", "3" }, before)
    world.voice, world.state = before.voice, before.state
    eq(type(world.guards[ROOM]), "function")
    tick()
    pass(4000)
    fire("esx:setJob", nil, 1)
    fire("esx:setJob", nil, 2)
    tick()
    eq({ world.voice[1], world.voice[2], world.exported.getRoom(ROOM).owner, world.exported.getRoom(ROOM).members, told() }, { ROOM, ROOM, 2, { 1, 2 }, "" })
    eq((request(3, "enter", "67.67")), "room_password")
    eq(world.convars.raven_radiolist_rooms, "")
end)

test("radio rooms server: who sees who is in a room", function()
    boot()
    request(2, "create", "50", "abc")
    tick()
    request(1, "open")
    eq((request(1, "look", at(50))), "room_closed")
    eq((request(1, "look", 7)), "room_closed")
    eq((request(1, "look", 3)), "room_closed")
    eq({ request(1, "look", 4), request(1, "look", 0) }, { true, true })
    request(1, "enter", "50", "abc")
    eq(request(1, "look", at(50)), true)
    tick()
    eq(got(1, "people")[2], { 1, "Ann", 0, 0, 2, "Bob", 0, 0 })
    fire("raven_radiolist:quiet", 2, 1)
    world.talking[1] = true
    kit.listen()
    tick()
    eq({ got(1, "person")[2], got(1, "talk")[2] }, { { 2, "Bob", 1, 0 }, { 1 } })
    for _, bad in ipairs({ 4, -1, "1", 1.5 }) do fire("raven_radiolist:quiet", 2, bad) end
    eq(#tick(), 0)
    ask(1, 0)
    tick()
    request(2, "change", at(50), { password = "other" })
    eq(whispered(1, "fold"), { at(50) })
    fire("raven_radiolist:closed", 1)
    ask(2, 0)
    eq(#tick(), 0)
end)

test("radio rooms server: too many requests, and one that waits at a time", function()
    boot(function(config) config.Hooks.WillCreateRoom = function() coroutine.yield() return true end end)
    source = 2
    local waiting = coroutine.create(function() fire("raven_radiolist:ask", 2, 7001, "create", "50") end)
    assert(coroutine.resume(waiting))
    eq((request(2, "create", "51")), "room_slow")
    assert(coroutine.resume(waiting))
    eq({ (kit.answer(2, 7001)), world.voice[2] }, { true, at(50) })
    for i = 1, 40 do fire("raven_radiolist:ask", 3, 8000 + i, "open") end
    eq({ (kit.answer(3, 8001)), (kit.answer(3, 8040)) }, { true, "room_slow" })
    for _, bad in ipairs({ "drop", 5, {} }) do fire("raven_radiolist:ask", 1, 9000, bad) end
    fire("raven_radiolist:ask", 1, "x", "open")
    eq(kit.answer(1, 9000), nil)
end)

test("radio rooms server: a frequency two players want while the hook of one waits", function()
    boot(function(config) config.Hooks.WillCreateRoom = function(id) if id == 2 then coroutine.yield() end return true end end)
    local waiting = coroutine.create(function() fire("raven_radiolist:ask", 2, 7001, "create", "50") end)
    assert(coroutine.resume(waiting))
    eq(request(1, "create", "50"), true)
    assert(coroutine.resume(waiting))
    eq({ (kit.answer(2, 7001)), world.voice[2] }, { "room_taken" })
end)

test("radio rooms server: the hooks say no", function()
    boot(function(config)
        config.Hooks.WillCreateRoom = function(_, room) return room.frequency ~= "50", "Not this one" end
        config.Hooks.WillChangeRoom = function() return false end
        config.Hooks.WillDeleteRoom = function() return false, "room_no_change" end
    end)
    eq((request(2, "create", "50")), "Not this one")
    request(2, "create", "51")
    eq({ (request(2, "change", at(51), { password = "x" })), (request(2, "delete", at(51))) }, { "room_no_change", "room_no_change" })
end)

test("radio rooms server: every switch is also off on the server", function()
    boot(function(config) config.Features.window = false end)
    eq({ (request(2, "open")), (request(2, "create", "50")), (request(2, "enter", "50")) }, { "room_off", "room_off", "room_off" })
    ask(2, 50)
    eq(world.voice[2], 50)
    eq(#tick(), 0)
    boot(function(config)
        for _, name in ipairs({ "password", "settings", "jobRooms", "people", "mute", "avatars" }) do config.Features[name] = false end
    end)
    eq((request(2, "create", "50", "abc")), "room_no_password")
    eq((request(2, "create", "50", false, true)), "room_no_lock")
    eq(request(2, "create", "50"), true)
    tick()
    request(2, "open")
    eq({ (request(2, "look", at(50))), (request(2, "change", at(50), {})), (request(2, "delete", at(50))), (request(2, "picture", 3)) }, { "room_closed", "room_off", "room_off", "picture_off" })
    boot(function(config) config.Features.create = false end)
    eq((request(2, "create", "50")), "room_off")
    eq(world.exported.createRoom({ frequency = "50" }), at(50))
end)

test("radio rooms server: the rooms of a script", function()
    boot()
    world.invoking = "event"
    eq({ world.exported.createRoom({ frequency = "70.50", password = "abc", label = "Race" }) }, { 1007050 })
    eq({ world.exported.createRoom({ frequency = "70.50" }) }, { nil, "room_taken" })
    world.exported.setChannel(3, 1007050)
    world.invoking = nil
    tick()
    eq({ world.voice[3], world.exported.getRoom("70.50").label }, { 1007050, "Race" })
    eq((request(1, "enter", "70.50")), "room_password")
    pass(1e6)
    tick()
    eq(world.exported.changeRoom("70.50", { frequency = "71" }), true)
    eq(world.voice[3], at(71))
    fire("onResourceStop", nil, "event")
    tick()
    eq({ world.exported.getRoom("71"), world.voice[3] }, {})
end)

test("radio rooms server: a script makes its room again after a restart while people are in it", function()
    boot()
    world.invoking = "event"
    world.exported.createRoom({ frequency = "70.50", password = "abc" })
    world.exported.createRoom({ frequency = "71" })
    world.invoking = nil
    request(1, "enter", "70.50", "abc")
    request(3, "enter", "71")
    tick()
    fire("onResourceStop", nil, "raven_radiolist")
    local before = world
    boot(nil, { "1", "2", "3" }, before)
    world.voice, world.state = before.voice, before.state
    eq({ world.exported.getRoom("70.50"), world.exported.getRoom("71") }, {})
    world.invoking = "event"
    eq({ world.exported.createRoom({ frequency = "70.50", password = "abc" }) }, { 1007050 })
    eq({ world.exported.createRoom({ frequency = "71" }) }, { 1007100 })
    world.invoking = nil
    pass(8000)
    fire("esx:setJob", nil, 1)
    fire("esx:setJob", nil, 3)
    tick()
    eq({ world.voice[1], world.voice[3], told() }, { 1007050, 1007100, "" })
    eq((request(2, "enter", "70.50")), "room_password")
end)

test("radio rooms server: a script with another password after a restart starts from nothing", function()
    boot()
    world.invoking = "event"
    world.exported.createRoom({ frequency = "70.50", password = "abc" })
    world.invoking = nil
    request(1, "enter", "70.50", "abc")
    request(1, "enter", "60")
    tick()
    fire("onResourceStop", nil, "raven_radiolist")
    boot(nil, { "1", "2", "3" }, world)
    world.invoking = "event"
    world.exported.createRoom({ frequency = "70.50", password = "new" })
    eq((request(1, "enter", "70.50")), "room_password")
end)

test("radio rooms server: a script makes a room while the voice resource is away", function()
    boot()
    local members = Config.VoiceMembers
    world.runs, Config.VoiceMembers = false, function() error("No such export getPlayersInRadioChannel") end
    eq({ world.exported.createRoom({ frequency = "70.50" }) }, { 1007050 })
    world.runs, Config.VoiceMembers = true, members
    fire("onServerResourceStart", nil, "pma-voice")
    eq(type(world.guards[1007050]), "function")
end)

test("radio rooms server: a number somebody talks on is still no room, for a script neither", function()
    boot()
    ask(1, 50)
    tick()
    eq({ world.exported.createRoom({ frequency = "50" }) }, { nil, "room_taken" })
end)

test("radio rooms server: a new password keeps who came in this moment", function()
    boot()
    request(2, "create", "50", "abc")
    tick()
    eq(request(1, "enter", "50", "abc"), true)
    eq(request(2, "change", at(50), { password = "new" }), true)
    tick()
    eq({ world.voice[1], told() }, { at(50), "" })
end)

test("radio rooms server: an owner who does not come back after a restart of the voice resource", function()
    boot()
    request(2, "create", "50")
    request(1, "enter", "50")
    tick()
    world.runs, world.voice, world.state = false, {}, {}
    fire("onResourceStop", nil, "pma-voice")
    tick()
    world.runs, world.guards = true, {}
    fire("onServerResourceStart", nil, "pma-voice")
    ask(1, 50)
    ask(2, 60)
    tick()
    eq(world.exported.getRoom(at(50)).owner, 2)
    pass(90000)
    tick()
    eq({ world.exported.getRoom(at(50)).owner, told() }, { 1, "room_owner" })
    eq(request(2, "create", "61"), true)
end)

test("radio rooms server: who lost the job of their room makes another one", function()
    boot(function(config) config.Rooms.empty = false end)
    request(1, "create", "50", false, true)
    tick()
    world.players[1].job = "baker"
    fire("esx:setJob", nil, 1)
    tick()
    eq((request(1, "delete", at(50))), "room_not_yours")
    eq(request(1, "create", "51"), true)
    tick()
    eq({ world.exported.getRoom(at(50)), world.exported.getRoom("51").owner }, { nil, 1 })
end)

test("radio rooms server: a window that closed while a hook gave the name hears nothing", function()
    local waits = true
    boot(function(config) config.Hooks.Name = function(id) if id == 2 and waits then coroutine.yield() end end end)
    local waiting = coroutine.create(function() fire("raven_radiolist:ask", 2, 7001, "open") end)
    assert(coroutine.resume(waiting))
    fire("raven_radiolist:closed", 2)
    assert(coroutine.resume(waiting))
    waits = false
    request(1, "create", "50")
    tick()
    eq({ got(2, "rooms"), got(2, "some") }, {})
end)

test("radio rooms server: a room that goes away while a hook thinks takes nobody", function()
    boot(function(config) config.Hooks.CanJoin = function(id) if id == 2 then coroutine.yield() end return true end end)
    request(1, "create", "50")
    tick()
    local waiting = coroutine.create(function() fire("raven_radiolist:ask", 2, 7001, "enter", "50") end)
    assert(coroutine.resume(waiting))
    request(1, "delete", at(50))
    assert(coroutine.resume(waiting))
    eq({ (kit.answer(2, 7001)), world.voice[2] }, { "room_none" })
end)

--@ Players 1, 2 and 3 are on 50, and the voice resource takes its time with the first one while the room moves to 51
local function moving()
    boot()
    request(2, "create", "50")
    request(1, "enter", "50")
    request(3, "enter", "50")
    tick()
    world.hold = function(id, channel) return id == 1 and channel == at(51) end
    local waiting = coroutine.create(function() fire("raven_radiolist:ask", 2, 7001, "change", at(50), { frequency = "51" }) end)
    assert(coroutine.resume(waiting))
    return waiting
end

test("radio rooms server: who leaves while a room gets another frequency stays away", function()
    local waiting = moving()
    kit.join(3, 0)
    tick()
    assert(coroutine.resume(waiting))
    tick()
    eq({ world.voice[1], world.voice[2], world.voice[3] }, { at(51), at(51) })
end)

test("radio rooms server: who is looked at while a room gets another frequency goes along", function()
    local waiting = moving()
    fire("esx:setJob", nil, 3)
    tick()
    eq((request(1, "create", "50")), "room_taken")
    assert(coroutine.resume(waiting))
    tick()
    eq({ world.voice[1], world.voice[2], world.voice[3], told() }, { at(51), at(51), at(51), "" })
    kit.sneak(3, at(50))
    tick()
    eq(world.voice[3], nil)
end)

test("radio rooms server: a room that is deleted while it gets another frequency leaves nobody behind", function()
    local waiting = moving()
    world.exported.deleteRoom(at(51))
    assert(coroutine.resume(waiting))
    tick()
    eq({ next(world.voice), world.exported.getRooms() }, { nil, {} })
end)

test("radio rooms server: a character that logs out leaves the room to the others", function()
    boot(function(config) config.Rooms.owner = "delete" end)
    request(2, "create", "50")
    request(1, "enter", "50")
    tick()
    fire("esx:playerLogout", nil, 2)
    tick()
    eq({ world.exported.getRoom("50"), world.voice[1], told() }, { nil, nil, "room_gone" })
end)

local function webp(side)
    local body = "WEBPVP8X" .. string.pack("<I4", 10) .. "\0\0\0\0" .. string.pack("<I3I3", side - 1, side - 1) .. ("\0"):rep(20)
    return "RIFF" .. string.pack("<I4", #body) .. body
end

local function http(method, path, body, headers)
    local answer = {}
    world.http({ method = method, path = path, headers = headers or { ["Content-Length"] = body and tostring(#body) }, setDataHandler = function(run) run(body) end },
        { writeHead = function(status, head) answer.status, answer.head = status, head end, send = function(text) answer.body = text end })
    return answer
end

--@ What the page of a player does before it may send a small copy: it lets the server load a link and fetches it
local function fetched(id)
    local png = "\x89PNG\r\n\x1a\n\0\0\0\13IHDR" .. string.pack(">I4I4", 640, 480) .. ("\0"):rep(20)
    local key
    local thread = coroutine.create(function() key = select(2, request(id, "link", "https://i.imgur.com/a.png")) end)
    assert(coroutine.resume(thread))
    world.requests[#world.requests].run(200, png)
    eq(http("GET", "/in/" .. key).status, 200)
end

test("radio pictures: no upload without a link the server loaded, and one for each", function()
    boot()
    local small = webp(192)
    eq((request(2, "ticket", #small)), "link_gone")
    fetched(2)
    eq((request(1, "ticket", #small)), "link_gone")
    eq({ (request(2, "ticket", #small)), (request(2, "ticket", #small)) }, { true, "link_gone" })
    fetched(2)
    pass(61000)
    eq((request(2, "ticket", #small)), "link_gone")
end)

test("radio pictures: given ones, and what is no picture", function()
    boot()
    eq(request(2, "picture", 3), true)
    eq({ world.exported.getPicture(2), world.kvp["face:license:2"] }, { 3, "3" })
    for _, bad in ipairs({ 13, -1, 1.5, "x", "abcdefghij12", {}, "phone" }) do
        local why = request(2, "picture", bad)
        eq(why == "picture_off" or why == "picture_phone", true, tostring(bad))
    end
    eq(world.exported.getPicture(2), 3)
    request(2, "picture", 0)
    eq({ world.exported.getPicture(2), world.kvp["face:license:2"] }, { 0 })
end)

test("radio pictures: the phone is only asked when it can answer", function()
    boot()
    world.phone = {}
    eq((request(2, "picture", "phone")), "picture_phone")
    world.phone.pictures = { [2] = "abc123" }
    eq(request(2, "picture", "phone"), true)
    request(2, "create", "50")
    request(2, "open")
    request(2, "look", at(50))
    tick()
    eq(got(2, "people")[2], { 2, "Bob", 0, "phone/abc123" })
end)

test("radio pictures: a link goes through the server and only a small copy is kept", function()
    boot()
    eq({ (request(2, "link", "http://imgur.com/a.png")), (request(2, "link", "https://evil.net/a.png")) }, { "link_https", "link_host" })
    eq(#world.requests, 0)
    local png = "\x89PNG\r\n\x1a\n\0\0\0\13IHDR" .. string.pack(">I4I4", 640, 480) .. ("\0"):rep(20)
    local answers = {}
    local thread = coroutine.create(function() answers = { request(2, "link", "https://i.imgur.com/a.png") } end)
    assert(coroutine.resume(thread))
    eq({ world.requests[1].url, world.requests[1].options.followLocation }, { "https://i.imgur.com/a.png", false })
    world.requests[1].run(200, png)
    local key = answers[2]
    eq(#key, 32)
    local loaded = http("GET", "/in/" .. key)
    eq({ loaded.status, loaded.body == png, loaded.head["Content-Type"] }, { 200, true, "image/png" })
    eq(http("GET", "/in/" .. key).status, 404)
    local small = webp(192)
    eq((request(2, "ticket", 1e9)), "link_big")
    eq((request(2, "ticket", 33 * 1024)), "link_big")
    local _, ticket = request(2, "ticket", #small)
    eq(http("POST", "/up/" .. ("0"):rep(32), small).status, 404)
    local kept = http("POST", "/up/" .. ticket, small)
    eq(kept.status, 200)
    local name = world.exported.getPicture(2)
    eq({ #name, world.files["pictures/" .. name .. ".webp"] == small }, { 12, true })
    eq(http("GET", "/p/" .. name .. ".webp").body == small, true)
    eq(http("POST", "/up/" .. ticket, small).status, 404)
    request(2, "picture", 1)
    eq(next(world.files), nil)
end)

test("radio pictures: an upload that is not what it said", function()
    boot()
    local small = webp(192)
    for body, status in pairs({ [webp(500)] = 400, ["<html>" .. ("x"):rep(100)] = 400 }) do
        fetched(2)
        local _, ticket = request(2, "ticket", #body)
        eq(http("POST", "/up/" .. ticket, body).status, status)
    end
    fetched(2)
    local _, ticket = request(2, "ticket", #small)
    eq(http("POST", "/up/" .. ticket, small, { ["Content-Length"] = "9999" }).status, 413)
    fetched(2)
    _, ticket = request(2, "ticket", #small)
    eq(http("POST", "/up/" .. ticket, small, { ["Transfer-Encoding"] = "chunked" }).status, 411)
    fetched(2)
    _, ticket = request(2, "ticket", #small)
    pass(31000)
    eq(http("POST", "/up/" .. ticket, small).status, 404)
    eq({ next(world.files), http("GET", "/p/../fxmanifest.lua").status, http("GET", "/").status }, { nil, 404, 404 })
end)

test("radio pictures: a site that takes too long keeps its place until it is done", function()
    boot(function(config) config.Pictures.atOnce = 1 end)
    local why
    local first = coroutine.create(function() why = request(2, "link", "https://imgur.com/a.png") end)
    assert(coroutine.resume(first))
    pass(8000)
    eq(why, "link_slow")
    eq((request(1, "link", "https://imgur.com/b.png")), "picture_busy")
    world.requests[1].run(200, "late")
    local second = coroutine.create(function() request(1, "link", "https://imgur.com/b.png") end)
    assert(coroutine.resume(second))
    eq(#world.requests, 2)
    pass(8000)
    eq((request(3, "link", "https://imgur.com/c.png")), "picture_busy")
    pass(120000)
    local third = coroutine.create(function() request(3, "link", "https://imgur.com/c.png") end)
    assert(coroutine.resume(third))
    eq(#world.requests, 3)
end)

test("radio rooms server: who looked into a room that is gone sees nobody on the next one", function()
    boot()
    request(1, "open")
    request(2, "create", "50")
    tick()
    request(1, "look", at(50))
    tick()
    request(2, "delete", at(50))
    eq(whispered(1, "fold"), { at(50) })
    request(3, "create", "50", "abc")
    tick()
    tick()
    eq({ got(1, "people"), got(1, "person") }, {})
end)

test("radio rooms server: the hook for channels is asked for a new room too", function()
    boot(function(config) config.Hooks.CanJoin = function() return false, "Not now" end end)
    eq({ (request(2, "create", "50")), world.voice[2], world.exported.getRoom("50") }, { "Not now" })
end)

test("radio rooms server: the hook for channels is asked when a room gets another frequency", function()
    boot(function(config)
        config.Hooks.CanJoin = function(playerId, channel)
            if channel == at(60) or channel == at(61) and playerId == 3 then return false, "Not there" end
        end
    end)
    request(2, "create", "50")
    request(3, "enter", "50", false)
    tick()
    eq({ (request(2, "change", at(50), { frequency = "60" })), world.voice[2] }, { "Not there", at(50) })
    eq((request(2, "change", at(50), { frequency = "61" })), true)
    tick()
    eq({ world.voice[2], world.voice[3] }, { at(61) })
end)

test("radio rooms server: somebody in a room whose state says nothing is found", function()
    boot()
    request(2, "create", "50", "abc")
    tick()
    world.voice[3] = at(50)
    for _ = 1, 200 do
        assert(coroutine.resume(world.threads[3]))
        tick()
    end
    eq({ world.voice[2], world.voice[3] }, { at(50) })
end)

test("radio rooms server: a voice resource that can not take a question away keeps the old one, without a word", function()
    boot()
    world.older = true
    request(2, "create", "50")
    request(2, "change", at(50), { frequency = "51" })
    request(2, "delete", at(51))
    eq(world.said, {})
    world.put(3, at(50))
    world.put(3, at(51))
    eq(world.voice[3], nil)
    request(2, "create", "50")
    eq(request(3, "enter", "50", false), true)
    eq(world.voice[3], at(50))
end)

test("radio rooms server: the rules another script gave a channel stay", function()
    boot()
    local mine = function() return false end
    world.guards[50] = mine
    request(2, "create", "50")
    request(2, "delete", at(50))
    eq(world.guards[50], mine)
end)
