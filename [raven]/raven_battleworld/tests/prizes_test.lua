load_module("raven_battleworld/tests/world.lua")
local W = _G.W

local PHASE

local function fresh(change, hooks)
    W.fresh()
    W.hooks = hooks
    W.boot(function(config)
        config.Features.prizes = true
        config.Points.least, config.Points.pair = 1, 100
        config.Prizes.least = 1
        config.Prizes.winner = { { account = "money", count = 1000 }, { item = "bread", count = 5 } }
        config.Prizes.mvp = { { account = "money", count = 500 } }
        if change then
            change(config)
        end
    end)
    PHASE = BattleFlow.PHASE
    W.gang(1, "Harbour")
    W.gang(2, "Ember")
end

local function calm()
    eq(W.errors, {}, "mistakes in threads")
end

--@ Side 1 wins 2 : 0 and player 1 is the best. Stops the moment the last one falls
---@return table room, string code
local function decided(options)
    local terms = { mode = 1, a = 1, b = 2, gangs = { 1, 2 }, rank = true, win = 3, draw = 1, lose = 0 }
    for key, value in pairs(options or {}) do
        terms[key] = value
    end
    local room, code = W.fight(2, terms)
    for round = 1, 2 do
        W.till(code, PHASE.fight)
        W.kill(1, 101)
        for _ = 1, 4 do
            W.hit(1, 102, 34, "WEAPON_KNIFE")
            for _ = 1, 20 do
                if room.flow.winner then
                    return room, code
                end
                W.run(5)
            end
        end
        if round == 1 then
            W.till(code, PHASE.field)
        end
    end
    return room, code
end

local function closed(code)
    for _ = 1, 600 do
        if not BattleState.rooms[code] then
            break
        end
        W.run(100)
    end
    W.run(500)
end

local function has(id)
    local live = W.players[id]
    return { live.money.money or 0, live.bag.bread or 0, live.meta.raven_battleworld }
end

test("the winners and the best player get their prize once, and nothing is left of it", function()
    fresh()
    local _, code = decided()
    W.run(3000)
    eq({ has(1), has(2), has(101), has(102) }, { { 1500, 5 }, { 1000, 5 }, { 0, 0 }, { 0, 0 } })
    eq({ W.said(1), W.count("notify", 101) }, { "prize", 0 })
    eq({ #W.prizes, W.prizes[1].state, W.prizes[2].state }, { 2, 3, 3 })
    closed(code)
    W.seconds(130)
    eq({ has(1), has(2) }, { { 1500, 5 }, { 1000, 5 } })
    local list = {}
    for _, event in ipairs(W.heard) do
        list[#list + 1] = event.name == "raven_battleworld:prized" and event.args[1] or nil
    end
    table.sort(list)
    eq(list, { "char1", "char2" })
    calm()
end)

test("without the switch there is none, and a walkover has none either", function()
    fresh(function(config)
        config.Features.prizes = nil
    end)
    decided()
    W.run(3000)
    eq({ #W.prizes, has(1) }, { 0, { 0, 0 } })

    fresh()
    local room = W.fight(2, { mode = 1, a = 1, b = 2, gangs = { 1, 2 }, rank = true, win = 3, draw = 1, lose = 0 })
    W.quit(101)
    W.quit(102)
    W.seconds(60)
    eq({ room.flow.walkover, #W.prizes, has(1) }, { true, 0, { 0, 0 } })
    calm()
end)

test("matches that do not count for the ranking have none, unless the config says so", function()
    fresh()
    decided({ rank = false })
    W.run(3000)
    eq(#W.prizes, 0)
    fresh(function(config)
        config.Prizes.ranked = false
    end)
    decided({ rank = false })
    W.run(3000)
    eq({ #W.prizes, has(2) }, { 2, { 1000, 5 } })
    calm()
end)

test("whoever has no room for it gets it once there is some", function()
    fresh()
    W.enter(2, "char2", { gang = 1, room = 3 })
    decided()
    W.run(3000)
    eq({ has(1), has(2), W.said(2), W.prizes[2].state }, { { 1500, 5 }, { 0, 0 }, "prize_space", 2 })
    eq(W.call(W.out.getPrizes, "char2")[1].things[2], { kind = 1, name = "bread", count = 5 })
    W.seconds(120)
    eq(W.count("notify", 2), 1, "said once")
    W.players[2].room = 100
    W.seconds(61)
    eq({ has(2), W.prizes[2].state, W.said(2) }, { { 1000, 5 }, 3, "prize" })
    calm()
end)

test("whoever left before the end gets it when they come back", function()
    fresh()
    local room = W.fight(2, { mode = 1, a = 1, b = 2, gangs = { 1, 2 }, rank = true, win = 3, draw = 1, lose = 0 })
    W.kill(1, 101)
    W.kill(1, 102)
    W.till(room.code, PHASE.field)
    W.till(room.code, PHASE.fight)
    W.quit(2)
    W.kill(1, 101)
    W.kill(1, 102)
    W.run(3000)
    eq({ W.prizes[2].identifier, W.prizes[2].state }, { "char2", 2 })
    W.enter(2, "char2", { gang = 1 })
    W.run(3000)
    eq({ has(2), W.prizes[2].state }, { { 1000, 5 }, 3 })
    calm()
end)

test("whoever played less than the config asks for has none", function()
    fresh(function(config)
        config.Prizes.rounds = 0.6
    end)
    local room, code = W.fight(3, { mode = 1, a = 1, b = 2, gangs = { 1, 2 }, rank = true, win = 3, draw = 1, lose = 0 })
    W.quit(3)
    for _ = 1, 2 do
        W.till(code, PHASE.fight)
        for id = 101, 103 do
            W.kill(1, id)
        end
        W.run(400)
    end
    W.run(3000)
    eq(room.flow.winner, 1)
    local list = {}
    for i, row in ipairs(W.prizes) do
        list[i] = row.identifier
    end
    table.sort(list)
    eq(list, { "char1", "char2" })
    calm()
end)

test("there are only so many prizes a day for one person", function()
    fresh(function(config)
        config.Prizes.each = 2
    end)
    for _ = 1, 3 do
        local _, code = decided()
        closed(code)
    end
    eq({ #W.prizes, has(1), has(2) }, { 4, { 3000, 10 }, { 2000, 10 } })
    --@ The next day counts from the beginning
    W.epoch = W.epoch + 86400
    local _, code = decided()
    closed(code)
    W.epoch = W.epoch - 86400
    eq({ #W.prizes, has(2) }, { 6, { 3000, 15 } })
    calm()
end)

test("whoever comes back in the moment the match ends does not wait for the next time", function()
    fresh()
    local read, late = Config.DatabasePrizes, true
    Config.DatabasePrizes = function(identifier)
        local rows = read(identifier)
        if late and identifier == "char1" then
            late = false
            --@ This answer is from before the result
            while not W.matches[1] or W.matches[1].state ~= 2 do
                Wait(10)
            end
            Wait(500)
        end
        return rows
    end
    W.enter(1, "char1", { gang = 1 })
    decided()
    W.run(3000)
    eq({ late, has(1), has(2), W.prizes[1].state }, { false, { 1500, 5 }, { 1000, 5 }, 3 })
    calm()
end)

test("matches that end in the same moment are written one after the other", function()
    fresh()
    local write, now, most, done = Config.DatabaseFinish, 0, 0, 0
    Config.DatabaseFinish = function(...)
        now = now + 1
        most = math.max(most, now)
        Wait(50)
        local ok, why = pcall(write, ...)
        now = now - 1
        if not ok then
            error(why, 0)
        end
    end
    for i = 1, 5 do
        local id = Config.DatabaseBegin({ code = "SAME" .. i, mode = 1, arena = "yard", size = 1, need = 1, arms = 1, a = 1, b = 2, nameA = "A", nameB = "B", creator = "", creatorName = "", started = os.time() })
        BattleRecords.finish({ id = id, code = "SAME" .. i, days = {}, mode = 1, ended = os.time() }, {}, {}, {}, function() end, function()
            done = done + 1
        end)
    end
    W.seconds(5)
    eq({ done, most }, { 5, 1 })
    calm()
end)

test("a crash at any moment gives each prize once or not at all with its match", function()
    local seen = {}
    for ms = 0, 900, 15 do
        fresh()
        for id = 1, 2 do
            W.enter(id, "char" .. id, { gang = 1 })
            W.players[id].money.money = 100
            W.save(id)
        end
        decided()
        W.run(ms)
        W.crash()
        local over = W.matches[1].state == 2
        seen[over and (W.prizes[1].state == 3 and "given" or "owed") or "lost"] = true
        for id = 1, 2 do
            W.enter(id, "char" .. id, { gang = 1 })
        end
        W.seconds(70)
        eq({ has(1), has(2) }, over and { { 1600, 5 }, { 1100, 5 } } or { { 100, 0 }, { 100, 0 } }, ("after a crash %d ms later"):format(ms))
        W.quit(1)
        eq({ W.rows.char1.money.money, W.rows.char1.meta.raven_battleworld }, { over and 1600 or 100 }, "what is saved")
        calm()
    end
    eq(seen, { lost = true, owed = true, given = true }, "the crashes hit every step")
end)

test("a database that is away, or loses answers, neither doubles nor loses a prize", function()
    for ms = 0, 400, 20 do
        for _, how in ipairs({ "dead", "lost", "unsaved" }) do
            fresh()
            decided()
            W.run(ms)
            W[how] = how == "lost" and 2 or true
            W.seconds(40)
            W[how] = nil
            W.seconds(200)
            eq({ W.matches[1].state, has(1), has(2) }, { 2, { 1500, 5 }, { 1000, 5 } }, ("%s after %d ms"):format(how, ms))
            for _, row in ipairs(W.prizes) do
                eq(row.state, 3)
            end
            calm()
        end
    end
end)

test("when the framework does not take all of it, nothing of it stays", function()
    fresh()
    W.greedy = "bread"
    decided()
    W.run(3000)
    eq({ has(1), W.said(1), W.prizes[1].state }, { { 0, 0 }, "prize_failed", 2 })
    W.greedy = nil
    W.seconds(61)
    eq({ has(1), W.prizes[1].state }, { { 1500, 5 }, 3 })
    calm()
end)

test("a hook can refuse a prize, and things the server does not have are left out", function()
    fresh(function(config)
        table.insert(config.Prizes.winner, { item = "nothing", count = 1 })
    end, function(hooks)
        hooks.WillPrize = function(identifier, match, things)
            return not (identifier == "char2" and match.code and #things == 2)
        end
    end)
    local told = false
    for _, line in ipairs(W.console) do
        told = told or line:find("does not know nothing", 1, true) ~= nil
    end
    eq(told, true, "said at the start")
    decided()
    W.run(3000)
    eq({ #W.prizes, has(1), has(2) }, { 1, { 1500, 5 }, { 0, 0 } })
    calm()
end)

test("what was won before the switch was turned off is still given", function()
    fresh()
    local room, code = decided()
    W.quit(2)
    W.run(3000)
    eq({ W.prizes[2].identifier, W.prizes[2].state }, { "char2", 2 })
    closed(code)
    W.players = {}
    W.boot(function(config)
        config.Features.prizes = false
    end)
    W.enter(2, "char2", { gang = 1 })
    W.run(3000)
    eq(has(2), { 1000, 5 })
    calm()
end)

test("a config with mistakes is said and never gives something else", function()
    fresh(function(config)
        config.Prizes.winner = { { account = "money", count = -5 }, { item = "bread", account = "money", count = 1 }, { item = "bread", count = 2 }, 7, { count = 3 } }
        config.Prizes.mvp = "all"
        config.Prizes.each = "x"
    end)
    local rules = BattleBook.settings.prizes
    eq({ rules.winner, rules.mvp, rules.each }, { { { kind = 1, name = "bread", count = 2 } }, {}, 3 })
    eq(#W.console, 6)
    fresh(function(config)
        config.Features.points = false
    end)
    eq({ BattleBook.settings.prizes, #W.console }, { false, 1 })
end)
