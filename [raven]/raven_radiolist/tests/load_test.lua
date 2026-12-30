local kit = load_module("raven_radiolist/tests/kit.lua")

local PLAYERS <const>, ROOMS <const>, WINDOWS <const> = 2000, 200, 500
local JOBS <const> = { "police", "baker", "ambulance", "farmer" }

--@ How long the part takes that is not the test: the small voice resource of the kit looks through everybody, this one keeps lists
local function voiceWithLists(world)
    local on, list = {}, {}
    local put, join = world.put, kit.join
    local function follow(id)
        local now = world.voice[id]
        if on[id] ~= now then
            if on[id] then list[on[id]][id] = nil end
            if now then
                list[now] = list[now] or {}
                list[now][id] = true
            end
            on[id] = now
        end
    end
    world.put = function(id, channel)
        --@ The change is told at the end of the real one, so the list has to be right before
        local changed = world.changed
        world.changed = function(bag)
            follow(id)
            changed(bag)
        end
        put(id, channel)
        world.changed = changed
        follow(id)
    end
    local before = getmetatable(exports).__index
    setmetatable(exports, {
        __call = getmetatable(exports).__call,
        __index = function(self, name)
            local found = before(self, name)
            if name == "pma-voice" then
                found.getPlayersInRadioChannel = function(_, channel)
                    local out = {}
                    for id in pairs(list[channel] or {}) do out[id] = world.talking[id] == true end
                    return out
                end
            end
            return found
        end,
    })
    return join
end

local function frequencyOf(room)
    return ("%d.%02d"):format(100 + room, room % 100)
end

local asked = 0
local function ask(world, id, ...)
    asked = asked + 1
    world.now = world.now + 7
    kit.fire("raven_radiolist:ask", id, asked, ...)
end

local function city()
    local world = kit.boot(function(config) config.Features.logs = false end)
    for id = 1, PLAYERS do
        world.players[id] = { name = "Player " .. id, job = JOBS[id % #JOBS + 1] }
    end
    voiceWithLists(world)
    return world
end

local function fill(world)
    for room = 1, ROOMS do ask(world, room, "create", frequencyOf(room)) end
    for id = ROOMS + 1, PLAYERS do ask(world, id, "enter", frequencyOf((id - 1) % ROOMS + 1)) end
end

--@ What the simulated server writes down for the tests, so only the resource itself is measured
local function forget(world)
    for _, name in ipairs({ "window", "notices", "moves", "joins", "logs", "sent" }) do world[name] = {} end
    for i = #world.threads, 9, -1 do world.threads[i] = nil end
end

local function people(world)
    local rooms, members = world.exported.getRooms(), 0
    for _, room in ipairs(rooms) do members = members + #room.members end
    return { #rooms, members }
end

local function timed(run)
    local began = os.clock()
    run()
    return (os.clock() - began) * 1000
end

test("radio rooms load: 2000 players come into 200 rooms while 500 windows are open", function()
    local world = city()
    for id = PLAYERS - WINDOWS + 1, PLAYERS do ask(world, id, "open") end
    kit.tick()
    local ms = timed(function() fill(world) end)
    local flush = timed(kit.tick)
    eq(people(world), { ROOMS, PLAYERS })
    local windows = 0
    for _, message in ipairs(world.sent) do
        if message[1] == "raven_radiolist:some" then windows = windows + 1 end
    end
    print(("     2000 players into 200 rooms: %.3f ms each, then %d events to 500 windows in one round of %.1f ms"):format(ms / PLAYERS, windows, flush))
    eq(windows, WINDOWS)
    kit.tick()
    eq(#world.sent, 0, "a quiet round")
end)

test("radio rooms load: 500 windows look into rooms where everybody starts and stops to talk", function()
    local world = city()
    fill(world)
    kit.tick()
    for id = 1, WINDOWS do
        ask(world, id, "open")
        ask(world, id, "look", 1000000 + math.floor(tonumber(frequencyOf((id - 1) % 50 + 1)) * 100 + 0.5))
    end
    kit.tick()
    local events, ms = 0, 0
    for round = 1, 20 do
        for id = 1, PLAYERS do world.talking[id] = (id // ROOMS + round) % 4 == 0 end
        ms = ms + timed(kit.listen) + timed(kit.tick)
        events = events + #world.sent
    end
    print(("     10 s with 500 windows on 50 rooms: %d events, %.2f ms for each half second"):format(events, ms / 20))
    eq(events <= WINDOWS * 20, true, "one event for a window at most")
end)

test("radio rooms load: 6000 players come and go and leave nothing behind", function()
    local world = city()
    fill(world)
    kit.tick()
    forget(world)
    collectgarbage()
    local before = collectgarbage("count")
    local ms = timed(function()
        for id = PLAYERS + 1, PLAYERS + 6000 do
            local old = id - PLAYERS
            world.voice[old] = nil
            kit.fire("playerDropped", old)
            world.players[old] = nil
            world.state[old], world.talking[old] = nil, nil
            world.players[id] = { name = "Player " .. id, job = JOBS[id % #JOBS + 1] }
            ask(world, id, "open")
            ask(world, id, "enter", frequencyOf((id - 1) % ROOMS + 1))
            ask(world, id, "closed")
            if id % 50 == 0 then
                kit.tick()
                forget(world)
            end
        end
    end)
    kit.tick()
    eq(people(world), { ROOMS, PLAYERS })
    forget(world)
    collectgarbage()
    local grown = collectgarbage("count") - before
    print(("     6000 leave and 6000 come: %.3f ms each, %.0f KB more than before"):format(ms / 6000, grown))
    eq(grown < 1024, true, "memory")
end)
