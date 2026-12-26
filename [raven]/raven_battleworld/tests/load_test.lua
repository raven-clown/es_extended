load_module("raven_battleworld/tests/world.lua")
local W = _G.W

--@ 2,000 people on the server, 60 of them in one match, 20 with the window open

test("60 people fight while 2,000 are on the server", function()
    W.fresh()
    W.boot()
    W.keep = false
    for id = 1000, 2939 do
        W.enter(id)
    end
    W.run(500)
    W.keep = nil
    local room, code = W.fight(30, { need = 5 })
    for id = 1000, 1019 do
        W.client(id, "open")
    end
    for i = 1, 30 do
        W.act(i, "table", true)
    end
    --@ Two of the council look after it
    W.act(900, "watch", code)
    W.enter(901, "council two", { job = "council" })
    W.act(901, "watch", code)
    W.run(1000)
    eq({ W.out.getCouncil(900), W.out.getCouncil(901) }, { code, code })

    local function measure(seconds, run)
        W.sent, W.traffic = {}, 0
        local before = os.clock()
        for _ = 1, seconds do
            run()
        end
        return (os.clock() - before) * 1000 / seconds, W.traffic / seconds, W.sent
    end

    --@ Nothing happens: nothing is sent
    local idle, quiet = measure(20, function()
        W.run(1000)
    end)

    --@ Everybody swings twice a second and changes the weapon now and then
    local turn = 0
    local busy, sent, messages = measure(20, function()
        for _ = 1, 2 do
            turn = turn + 1
            for i = 1, 30 do
                local one, other = i, 101 + (i + turn) % 30
                if turn % 5 == 0 then
                    W.arm(one, turn % 10 == 0 and "WEAPON_KNIFE" or "WEAPON_HAMMER")
                    W.arm(other, turn % 10 == 0 and "WEAPON_KNIFE" or "WEAPON_HAMMER")
                end
                if turn % 5 > 1 then
                    local with = turn % 10 < 5 and "WEAPON_KNIFE" or "WEAPON_HAMMER"
                    W.hit(one, other, 1, with)
                    W.hit(other, one, 1, with)
                end
            end
            W.run(500)
        end
    end)
    print(("     quiet %.2f ms and %.1f messages a second, fighting %.2f ms and %.1f messages a second"):format(idle, quiet, busy, sent))
    eq(room.flow.fighting(), true)
    eq(W.errors, {})
    eq(quiet, 0.0, "messages while nothing happens")
    --@ Five looks a second for 60 people, the table of 30 of them twice a second, and what the council sees
    eq(sent <= 60 * 5 + 30 * 2 + 5 + 2 * 10, true, "messages while fighting")
    for _, message in ipairs(messages) do
        eq(message.to < 1000 or message.to == nil, true, "somebody outside got " .. message.name)
    end
    --@ Far away from what a slow machine needs, only a mistake gets there
    eq(busy < 200, true, "ms of one second")
    W.act(900, "cancel", code)
end)

--@ Bytes of a message on its way, about
local function weigh(value)
    local kind = type(value)
    if math.type(value) == "integer" then
        local size = math.abs(value)
        return size < 128 and 1 or size < 32768 and 3 or 5
    elseif kind == "number" then
        return 9
    elseif kind == "string" then
        return #value + 1
    elseif kind == "table" then
        local sum = 3
        for key, entry in pairs(value) do
            sum = sum + weigh(entry) + (math.type(key) == "integer" and 0 or weigh(key))
        end
        return sum
    end
    return 1
end

test("50 people watch 60 others from outside while 2,000 are on the server", function()
    W.fresh()
    W.boot()
    W.keep = false
    for id = 1000, 2939 do
        W.enter(id)
    end
    W.run(500)
    W.keep = nil
    local room, code = W.fight(30, { need = 5 })
    for i = 1, 30 do
        W.act(i, "table", true)
        W.arm(i, "WEAPON_KNIFE")
        W.arm(100 + i, "WEAPON_KNIFE")
    end
    W.seconds(31)
    for id = 1000, 1049 do
        W.act(id, "sit", code)
    end
    eq(#W.call(W.out.getSpectators, code), 50)
    local turn = 0
    local function fight(times)
        for _ = 1, times do
            turn = turn + 1
            for i = 1, 30 do
                local other = 101 + (i + turn) % 30
                W.hit(turn % 2 == 0 and i or other, turn % 2 == 0 and other or i, 1, "WEAPON_KNIFE")
            end
            W.run(500)
        end
    end
    --@ They see it half a minute later
    fight(62)
    W.sent = {}
    local before = os.clock()
    fight(40)
    local ms, sum, count, changes = (os.clock() - before) * 1000 / 20, 0, 0, 0
    for _, message in ipairs(W.sent) do
        if message.to == 1000 then
            eq(message.name, "raven_battleworld:tape")
            sum, count = sum + weigh(message.args), count + 1
            for _, row in ipairs(message.args[1]) do
                changes = changes + (row[2] == BattleWire.TAPE.live and 1 or 0)
            end
        end
    end
    print(("     %.2f ms a second, one viewer gets %.1f KB in %.1f messages a second, the tape holds %d entries"):format(ms, sum / 20 / 1024, count / 20, BattleStands.of(1000).tape.size()))
    eq({ room.flow.fighting(), W.errors }, { true, {} })
    --@ Everybody loses 20 percent in this time, in steps of five
    eq(changes >= 4, true, "health and armour on the tape")
    eq({ sum / 20 < 6 * 1024, count / 20 <= 4.1, BattleStands.of(1000).tape.size() < 3000, ms < 200 }, { true, true, true, true })
end)
