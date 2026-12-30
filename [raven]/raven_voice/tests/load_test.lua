local kit = load_module("raven_voice/tests/kit.lua")

local PLAYERS, SIZE = 2000, 20

--@ What the same moves cost when every pair gets its own event, the way pma-voice does it
local function pairwise(size)
    -- the others hear of each one, and each one gets the list
    return size * (size - 1) // 2 + size
end

local function city()
    local world = kit.server()
    world.quiet = true
    for id = 1, PLAYERS do kit.join(id) end
    world.count = 0
    return world
end

test("2000_players_join_100_channels_at_once", function()
    local world = city()
    local began = os.clock()
    for id = 1, PLAYERS do kit.call("pma-voice", "setPlayerRadio", id, (id - 1) // SIZE + 1) end
    kit.pass(60)
    local ms = (os.clock() - began) * 1000
    local before = pairwise(SIZE) * PLAYERS // SIZE
    print(("     2000 joins: %d events instead of %d, %.0f ms in the test"):format(world.count, before, ms))
    eq(world.count, PLAYERS)
    eq(kit.state(2000).radioChannel, 100)
end)

test("2000_players_change_channel_one_after_the_other", function()
    local world = city()
    for id = 1, PLAYERS do kit.call("pma-voice", "setPlayerRadio", id, (id - 1) // SIZE + 1) end
    kit.pass(60)
    world.count, world.packed = 0, 0
    local began = os.clock()
    for id = 1, PLAYERS do
        kit.net(id, "pma-voice:setPlayerRadio", (id - 1) // SIZE + 201)
        kit.pass(3)
    end
    kit.pass(60)
    local ms = (os.clock() - began) * 1000
    print(("     2000 moves in 6 s: %d events, %d packed, %.2f ms each in the test"):format(world.count, world.packed, ms / PLAYERS))
    -- everybody gets their list, and the two channels hear of the moves about every 50 ms
    eq(world.count < 12000, true, "events")
end)

test("everybody_talks_on_the_radio", function()
    local world = city()
    for id = 1, PLAYERS do kit.call("pma-voice", "setPlayerRadio", id, (id - 1) // SIZE + 1) end
    kit.pass(60)
    world.count, world.packed = 0, 0
    local began = os.clock()
    for id = 1, PLAYERS do kit.net(id, "pma-voice:setTalkingOnRadio", true) end
    for id = 1, PLAYERS do kit.net(id, "pma-voice:setTalkingOnRadio", false) end
    local ms = (os.clock() - began) * 1000
    print(("     4000 times a key went down or up: %d events, packed %d times, %.3f ms each in the test"):format(world.count, world.packed, ms / 4000))
    eq({ world.count, world.packed }, { PLAYERS * 2 * (SIZE - 1), PLAYERS * 2 })
end)

test("a_day_of_players_leaves_nothing_behind", function()
    local world = city()
    for id = PLAYERS + 1, PLAYERS + 6000 do
        kit.leave(id - PLAYERS)
        kit.join(id)
        kit.call("pma-voice", "setPlayerRadio", id, id % 50 + 1)
    end
    kit.pass(130000)
    local highest = 0
    for id in pairs(world.players) do highest = math.max(highest, kit.state(id).assignedChannel) end
    print(("     8000 players came, 2000 are here, the highest voice channel is %d"):format(highest))
    eq(highest <= PLAYERS + 129, true)
    local members = 0
    for channel = 1, 50 do
        for id in pairs(kit.call("pma-voice", "getPlayersInRadioChannel", channel)) do
            members = members + 1
            eq(world.players[id] ~= nil, true)
        end
    end
    eq(members, 2000)
end)
