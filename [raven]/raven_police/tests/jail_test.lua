load_module("raven_police/tests/world.lua")
local W = _G.W

local PAGE

local function scene(change)
    W.fresh()
    W.boot(change)
    PAGE = PoliceWire.PAGE
    W.officer(1, "cop", { name = "Kit Arden", grade = 6 })
    W.officer(3, "partner", { name = "Ben Sato", grade = 6, at = 3.0 })
    W.join(2, "thief", { at = 2.0, name = "Nora Vance", card = { sex = "f" } })
    W.names = { thief = "Nora Vance", away = "Mia Holt" }
end

local function clean()
    eq(W.errors, {})
end

local function jail(minutes, options)
    local added, why = W.call(W.out.jail, 2, minutes, options)
    W.run(50)
    return added, why
end

local function left(id)
    return W.out.getJailTime(id or 2)
end

local function near(value, wanted, slack)
    if math.abs(value - wanted) > (slack or 2) then
        eq(value, wanted)
    end
end

local function inside(id)
    local at = W.players[id or 2].coords
    return (at.x - 1680) ^ 2 + (at.y - 2600) ^ 2 < 165 ^ 2
end

--@ The number the window has for somebody
local function who(name)
    for _, row in ipairs(W.page(1, {}, PAGE.prisoners).rows) do
        local prisoner = PoliceWire.prisoner.unpack(row)
        if prisoner.name == name then
            return prisoner.who
        end
    end
end

test("release: only without minutes somebody gets out, a number that takes nothing does nothing", function()
    for _, case in ipairs({ { 0, false, 3600 }, { -3, false, 3600 }, { "x", false, 3600 }, { 0.4, false, 3600 }, { 7.6, true, 3120 }, { 60, true, 0 } }) do
        scene()
        jail(60)
        eq(W.call(W.out.release, 2, { minutes = case[1] }), case[2], tostring(case[1]))
        near(left(), case[3])
        clean()
    end
    scene()
    jail(60)
    eq({ W.call(W.out.release, 2, { minutes = false }), W.out.isJailed(2) }, { true, false })
end)

test("whoever is jailed again by a script that hears of the release stays there, also after a crash", function()
    for _, here in ipairs({ true, false }) do
        scene()
        if not here then
            W.leave(2)
        end
        W.call(W.out.jail, "thief", 60)
        W.run(50)
        local once = false
        AddEventHandler("raven_police:released", function(identifier)
            if not once then
                once = true
                W.out.jail(identifier, 30)
            end
        end)
        W.call(W.out.release, "thief")
        W.run(500)
        W.crash()
        W.seconds(2)
        eq(W.out.isJailed("thief"), true, tostring(here))
        near(W.out.getJailTime("thief"), 1800, 5)
        clean()
    end
end)

test("prisoners are in the dimension of the jail, and in the one of everybody afterwards", function()
    scene()
    W.players[2].bucket = 7
    jail(10)
    eq(W.players[2].bucket, 0)
    W.players[2].bucket = 9
    W.seconds(5)
    eq({ W.players[2].bucket, inside() }, { 0, true })
    scene(function(config)
        config.Jail.bucket = 40
    end)
    jail(10)
    eq(W.players[2].bucket, 40)
    W.call(W.out.release, 2)
    W.run(50)
    eq({ W.players[2].bucket, inside() }, { 0, false })
    clean()
end)

test("a config from before 1.5.1 still moves a prisoner into the dimension of the jail", function()
    scene()
    local native = SetPlayerRoutingBucket
    Config.FrameworkDimension = nil
    SetPlayerRoutingBucket = function(id, bucket) W.players[id].bucket = bucket end
    W.players[2].bucket = 7
    jail(10)
    SetPlayerRoutingBucket = native
    eq({ W.players[2].bucket, inside(), left() > 0 }, { 0, true, true })
    clean()
end)

test("another character of the same player can be carried", function()
    scene()
    jail(60)
    eq(W.forbidden[2], true)
    W.leave(2)
    W.join(2, "brother", { at = 5.0 })
    W.seconds(2)
    eq({ W.out.isJailed(2), W.forbidden[2] }, { false, nil })
    clean()
end)

test("whoever was let out before they ever came in stays where they are", function()
    scene()
    W.call(W.out.jail, "away", 30)
    W.run(100)
    W.call(W.out.release, "away")
    W.run(100)
    W.moves = {}
    W.join(5, "away", { at = 900.0 })
    W.seconds(5)
    eq({ #W.moves, W.players[5].coords.x, W.rows.jail.away.inside }, { 0, 900.0, false })
    clean()
end)

test("more time counts from what is left right now", function()
    scene(function(config)
        config.Jail.save = 600
    end)
    jail(18, { place = "station" })
    W.minutes(9)
    eq({ jail(10, { place = "station" }), W.rows.jail.thief.place }, { 10, "station" })
    clean()
end)

test("into jail: moved, dressed, out of the handcuffs, and out again when the time is over", function()
    scene()
    W.cuff(2)
    W.carried[1] = 2
    eq(jail(10, { by = 1, charges = { "theft" } }), 10)
    eq({ inside(), W.players[2].outfit.torso_1, W.out.isCuffed(2), W.carried[1], W.forbidden[2] }, { true, 38, false, nil, true })
    local shown = PoliceWire.jail.unpack(W.last("jail", 2)[1])
    eq({ shown.place, shown.left, shown.total, shown.charges }, { 1, 600, 600, { 4 } })
    W.minutes(5)
    near(left(), 300)
    W.minutes(5)
    W.seconds(5)
    eq({ W.out.isJailed(2), inside(), W.players[2].outfit, W.forbidden[2], W.last("jail", 2)[1] }, { false, false, nil, nil, false })
    eq({ W.rows.jail.thief.inside, W.told(2), W.events_of("released")[1] }, { false, "jail_over", { "thief", 2, "time", nil, n = 4 } })
    clean()
end)

test("whoever gets out is brought back, again and again when their game does not listen", function()
    scene()
    jail(10)
    W.go(2, 0)
    W.seconds(5)
    eq(inside(), true)
    W.players[2].deaf = true
    W.go(2, 0)
    local moves = #W.moves
    W.seconds(10)
    eq(#W.moves - moves >= 2 and #W.moves - moves <= 4, true)
    clean()
end)

test("nobody lets themself out, whatever they send", function()
    scene()
    jail(10)
    for code = 1, #PoliceWire.PAGES do
        eq(W.page(2, { who = 1, minutes = 5, reason = "please", targets = "2" }, code), false)
    end
    W.events["raven_police:hello"](2)
    W.run(100)
    near(left(), 600, 5)
    --@ An officer in jail
    W.call(W.out.jail, 1, 10)
    eq({ W.page(1, { who = 1, reason = "please" }, PAGE.free), W.told(1) }, { false, "you_in_jail" })
    W.op(1, "open")
    eq(W.told(1), "you_in_jail")
    clean()
end)

test("away: the time waits for them, or runs when the config says so", function()
    scene()
    jail(10)
    W.minutes(2)
    W.leave(2)
    W.minutes(60)
    near(left("thief"), 480)
    W.join(2, "thief", { at = 0.0 })
    W.run(50)
    eq(inside(), true)
    W.minutes(8)
    W.seconds(5)
    eq(W.out.isJailed(2), false)

    scene(function(config)
        config.Jail.offline = "run"
    end)
    jail(10)
    W.leave(2)
    W.minutes(5)
    near(left("thief"), 300)
    W.minutes(10)
    eq({ left("thief"), W.page(1, {}, PAGE.prisoners).rows }, { 0, {} })
    W.join(2, "thief", { at = 1690.0 })
    W.go(2, 1690, 2604)
    W.seconds(5)
    eq({ inside(), W.rows.jail.thief.inside, #W.events_of("released") }, { false, false, 1 })
    clean()
end)

test("a restart keeps them where they are, a crash loses a minute at most", function()
    scene()
    jail(30, { charges = { "theft" } })
    W.minutes(10)
    W.go(2, 1700, 2600)
    W.restart()
    near(left(), 1200, 3)
    eq({ #W.moves, W.players[2].outfit ~= nil }, { 0, true })
    W.minutes(5)
    W.seconds(30)
    W.crash()
    W.minutes(20)
    eq(left("thief") >= 870 and left("thief") <= 930, true)
    W.join(2, "thief")
    W.seconds(2)
    eq({ inside(), W.players[2].outfit ~= nil }, { true, true })
    clean()
end)

test("their clothes come when their skin is there", function()
    scene()
    W.players[2].skin = false
    jail(10)
    eq(W.players[2].outfit, nil)
    W.players[2].skin = true
    W.seconds(2)
    eq(W.players[2].outfit.torso_1, 38)
    W.fire("onResourceStop", "raven_police")
    eq(W.players[2].outfit, nil)
    clean()
end)

test("who dies in jail gets up in jail", function()
    scene()
    jail(10)
    W.players[2].down = true
    W.go(2, 1700, 2600)
    W.seconds(10)
    eq(W.players[2].down, true)
    W.seconds(10)
    eq({ W.players[2].down, inside() }, { false, true })
    --@ Waking up in the hospital brings them back
    W.go(2, 300)
    W.seconds(5)
    eq(inside(), true)
    clean()
end)

test("charged again inside: the time is added up to the most, and a cell is not for long times", function()
    scene()
    eq(jail(15, { place = "station" }), 15)
    eq(W.rows.jail.thief.place, "station")
    eq(jail(15), 15)
    eq({ W.rows.jail.thief.place, inside() }, { "prison", true })
    near(left(), 1800)
    eq(jail(100), 90)
    near(left(), 7200)
    eq(jail(100), 0)
    eq({ W.call(W.out.jail, 2, 5, { place = "station" }) }, { 0 })
    local list, count = {}, 0
    for _, row in pairs(W.rows.records) do
        count, list[#list + 1] = count + 1, row.kind
    end
    eq({ count, W.rows.jail.thief.place }, { 5, "prison" })
    clean()
end)

test("letting out: with a reason and a name, once, and never the own time", function()
    scene()
    jail(30)
    local number = who("Nora Vance")
    eq({ W.page(1, { who = number, reason = "" }, PAGE.free), W.told(1) }, { false, "need_reason" })
    for _, officer in ipairs({ 1, 3 }) do
        W.events["raven_police:page"](officer, 1, PAGE.free, { who = number, reason = "Good behaviour" })
    end
    W.seconds(5)
    eq({ W.out.isJailed(2), inside(), W.told(1), W.told(3), #W.events_of("released") }, { false, false, "freed", "not_jailed", 1 })
    local lines = {}
    for _, row in pairs(W.rows.records) do
        lines[row.kind] = { row.byName, row.note, row.minutes }
    end
    eq(lines[3], { "Kit Arden", "Good behaviour", 30 })
    clean()
end)

test("a shorter time, and one that takes everything", function()
    scene()
    jail(30)
    local number = who("Nora Vance")
    eq(W.page(1, { who = number, minutes = 10, reason = "Helped us" }, PAGE.shorten).ok, true)
    near(left(), 1200)
    eq({ W.page(1, { who = number, minutes = -10, reason = "Helped us" }, PAGE.shorten), left() > 1190 }, { false, true })
    eq(W.page(1, { who = number, minutes = 500, reason = "Helped us" }, PAGE.shorten).ok, true)
    W.run(50)
    eq(W.out.isJailed(2), false)
    clean()
end)

test("let out while they are away: they stand outside when they come back, also after a restart", function()
    scene()
    jail(30)
    local number = who("Nora Vance")
    W.leave(2)
    eq(W.page(1, { who = number, reason = "Good behaviour" }, PAGE.free).ok, true)
    W.run(100)
    eq({ W.rows.jail.thief.inside, W.rows.jail.thief.left, W.out.isJailed("thief") }, { true, 0, false })
    W.restart()
    W.join(2, "thief")
    W.go(2, 1690, 2604)
    W.seconds(5)
    eq({ inside(), W.rows.jail.thief.inside, #W.events_of("released") }, { false, false, 0 })
    W.minutes(1)
    clean()
end)

test("another character of the same player is not in jail", function()
    scene()
    jail(30)
    W.leave(2)
    W.join(2, "brother", { at = 5.0, name = "Leo Vance" })
    W.events["raven_police:hello"](2)
    W.seconds(5)
    eq({ W.out.isJailed(2), W.last("jail", 2)[1], W.players[2].coords.x, W.players[2].outfit }, { false, false, 5.0, nil })
    W.leave(2)
    W.join(2, "thief")
    W.seconds(1)
    eq({ W.out.isJailed(2), inside() }, { true, true })
    clean()
end)

test("raven_hold starts again and still may not carry them", function()
    scene()
    jail(30)
    W.forbidden = {}
    W.fire("onResourceStart", "raven_hold")
    W.seconds(2)
    eq(W.forbidden, { [2] = true })
    clean()
end)

test("nothing runs while nobody is in jail", function()
    scene()
    W.minutes(1)
    local before = W.threads()
    jail(5)
    W.seconds(5)
    eq(W.threads(), before + 1)
    W.minutes(8)
    eq(W.threads(), before)
    clean()
end)

test("a script puts somebody away who is not here, and lets them out", function()
    scene()
    eq({ W.call(W.out.jail, "away", 20) }, { 20 })
    eq({ left("away"), W.out.isJailed("away") }, { 1200, true })
    eq({ W.call(W.out.jail, "stranger", 20) }, { false, "nobody" })
    eq({ W.call(W.out.jail, 2, "x") }, { false, "bad_minutes" })
    eq({ W.call(W.out.jail, 2, 10, { charges = { "nonsense" } }) }, { false, "bad_charges" })
    eq({ W.call(W.out.jail, 2, 100, { place = "station" }) }, { 100 })
    eq({ W.call(W.out.release, "away", { minutes = 5 }), left("away") }, { true, 900 })
    eq({ W.call(W.out.release, "away"), left("away"), W.call(W.out.release, "away") }, { true, 0, false })
    clean()
end)

test("a hook can say no to jail", function()
    scene()
    Config.Hooks.WillJail = function()
        return false, "Not today"
    end
    eq({ jail(10) }, { false, "Not today" })
    eq({ W.page(1, { targets = "2", charges = "4", jail = true }, PAGE.charge), W.told(1) }, { false, "Not today" })
    eq(W.out.isJailed(2), false)
    clean()
end)

test("a warrant: with a reason, on the card and with the owner, and jail ends it", function()
    scene()
    local people = W.page(1, { text = "nora" }, PAGE.people)
    local found = PoliceWire.found.unpack(people.rows[1])
    eq({ #people.rows, found.name, found.id, found.kind }, { 1, "Nora Vance", 2, nil })
    eq({ W.page(1, { who = found.who, kind = 1, reason = " ", days = 3 }, PAGE.warrant), W.told(1) }, { false, "need_reason" })
    eq({ W.page(1, { who = found.who, kind = 9, reason = "Robbed a bank", days = 3 }, PAGE.warrant), W.page(1, { who = 999, kind = 1, reason = "Robbed", days = 3 }, PAGE.warrant) }, { false, false })
    eq(W.page(1, { who = found.who, kind = 1, reason = "Robbed a bank", days = 3 }, PAGE.warrant).ok, true)
    eq({ W.out.isWanted(2), W.out.isWanted("thief"), W.out.isWanted(1) }, { "warrant", "warrant", false })
    W.go(1, 0)
    W.act(1, "card", 2)
    eq(PoliceWire.card.unpack(W.last("card", 1)[1]).wanted, 1)
    W.officer(5, "mayor", { job = "council", grade = 9 })
    W.act(5, "card", 2)
    eq(PoliceWire.card.unpack(W.last("card", 5)[1]).wanted, nil)
    W.garage["RAVEN 1"] = { owner = "thief" }
    W.car(5000, { at = 2.0 })
    W.act(1, "owner", nil, 5000)
    eq({ W.told(1) }, { "owner_warrant", { "Nora Vance" } })
    W.page(1, { targets = "2", charges = "4", jail = true }, PAGE.charge)
    W.seconds(1)
    eq(W.out.isWanted(2), false)
    for _, row in pairs(W.rows.wanted) do
        eq({ row.byName, row.endedName, row.ended ~= nil }, { "Kit Arden", "Kit Arden", true })
    end
    clean()
end)

test("a warrant needs the records too, as a feature and as a right", function()
    local function ask(change)
        scene(change)
        local ok = W.page(1, { who = PoliceNumbers.of("thief"), kind = 1, reason = "Robbed a bank", days = 3 }, PAGE.warrant)
        return ok and true or false, W.out.isWanted(2)
    end
    eq({ ask() }, { true, "warrant" })
    eq({ ask(function(config)
        config.Features.records = false
    end) }, { false, false })
    eq({ ask(function(config)
        config.Jobs = { police = { [0] = { "wanted", "board" } } }
    end) }, { false, false })
end)

test("one search at a time for each officer, and the last one gets its answer", function()
    scene()
    local real, running, most, asked = Config.DatabaseSearch, 0, 0, {}
    Config.DatabaseSearch = function(text, limit)
        running, asked[#asked + 1] = running + 1, text
        most = math.max(most, running)
        Wait(400)
        running = running - 1
        return real(text, limit)
    end
    for i, text in ipairs({ "No", "Nor", "Nora", "Nora V" }) do
        W.events["raven_police:page"](1, i, PoliceWire.PAGE.people, { text = text })
        W.run(60)
    end
    W.seconds(3)
    local last = W.last("paged", 1)
    eq({ most, asked, last[1], #last[2].rows }, { 1, { "No", "Nora V" }, 4, 1 })
    clean()
end)

test("nobody writes or ends their own warrant", function()
    scene()
    local mine = PoliceWire.found.unpack(W.page(3, { text = "1" }, PAGE.people).rows[1]).who
    eq({ W.page(1, { who = mine, kind = 1, reason = "Just me", days = 3 }, PAGE.warrant), W.told(1) }, { false, "not_yourself" })
    eq(W.page(3, { who = mine, kind = 1, reason = "Took a bribe", days = 3 }, PAGE.warrant).ok, true)
    eq({ W.page(1, { who = mine, kind = 1 }, PAGE.lift), W.told(1), W.out.isWanted(1) }, { false, "not_yourself", "warrant" })
    clean()
end)

test("an officer who goes to jail loses the window on the server too", function()
    scene()
    W.op(1, "open")
    W.call(W.out.jail, 1, 10)
    W.run(100)
    eq(W.last("board", 1)[1], false)
    local before = W.count("board", 1)
    W.out.addCase("steal", vector3(500.0, 0.0, 0.0))
    W.seconds(5)
    eq(W.count("board", 1), before)
    clean()
end)

test("a warrant runs out by itself, a new one takes the place of the old one, both kinds can stand", function()
    scene()
    local number = PoliceWire.found.unpack(W.page(1, { text = "2" }, PAGE.people).rows[1]).who
    W.page(1, { who = number, kind = 1, reason = "First one", days = 1 }, PAGE.warrant)
    W.page(1, { who = number, kind = 2, reason = "Seen nearby", days = 5 }, PAGE.warrant)
    W.page(1, { who = number, kind = 1, reason = "Second one", days = 1 }, PAGE.warrant)
    local person = W.page(1, { who = number }, PAGE.person)
    eq({ #person.wanted, PoliceWire.wanted.unpack(person.wanted[1]).reason, PoliceWire.wanted.unpack(person.wanted[2]).till }, { 2, "Second one", nil })
    eq(W.page(1, {}, PAGE.people).counts, { 1, 1 })
    W.restart()
    eq(W.out.isWanted(2), "warrant")
    W.minutes(1441)
    eq(W.out.isWanted(2), "watch")
    number = PoliceWire.found.unpack(W.page(1, { kind = 2 }, PAGE.people).rows[1]).who
    eq(#W.page(1, { kind = 1 }, PAGE.people).rows, 0)
    eq(W.page(1, { who = number, kind = 2 }, PAGE.lift).ok, true)
    eq({ W.page(1, { who = number, kind = 2 }, PAGE.lift), W.told(1), W.out.isWanted(2) }, { false, "not_wanted", false })
    clean()
end)

test("the page of a person: sums, records page by page, and no identifier anywhere", function()
    scene(function(config)
        config.Records.page = 20
    end)
    for i = 1, 25 do
        W.call(W.out.jail, 2, 5, { charges = { "theft" }, note = "Line " .. i })
    end
    W.go(1, W.players[2].coords.x, W.players[2].coords.y)
    W.page(1, { targets = "2", charges = "4" }, PAGE.charge)
    W.seconds(1)
    local people = W.page(1, {}, PAGE.people)
    eq(#people.rows, 1)
    local number = PoliceWire.found.unpack(people.rows[1]).who
    local person = W.page(1, { who = number }, PAGE.person)
    eq({ person.person.name, person.person.job, person.person.id, person.totals.times, person.totals.fines, person.totals.owed }, { "Nora Vance", nil, 2, 26, 10000, 10000 })
    eq({ #person.rows, person.more }, { 20, true })
    local first = PoliceWire.record.unpack(person.rows[1])
    eq({ first.kind, first.charges, first.fine, first.owed, first.bill, first.by }, { 1, { 4 }, 10000, 10000, 1, "Kit Arden" })
    local more = W.page(1, { who = number, before = PoliceWire.record.unpack(person.rows[20]).id }, PAGE.person)
    eq({ #more.rows, more.more, more.person }, { 6, false, nil })
    local function clear(value)
        if type(value) == "table" then
            for _, entry in pairs(value) do
                clear(entry)
            end
        else
            eq(value == "thief" or value == "cop", false)
        end
    end
    clear({ people, person, more, W.page(1, {}, PAGE.prisoners) })
    eq({ W.page(1, { who = 500 }, PAGE.person), W.told(1) }, { false, "no_data" })
    local record = W.call(W.out.getRecord, "thief")
    eq({ record.name, record.times, #record.records, record.records[1].charges }, { "Nora Vance", 26, 20, { "theft" } })
    clean()
end)

test("whoever has the window open hears that a prisoner came or left, without the cases when they may not see them", function()
    scene(function(config)
        config.Jobs.guard = { [0] = { "release" } }
    end)
    W.officer(5, "guard", { job = "guard", grade = 0 })
    W.op(5, "open")
    local board = W.last("board", 5)[1]
    eq({ board.cases, board.officers, board.me[2], board.me[1 + 8] }, { {}, {}, false, true })
    local before = W.count("board", 5)
    W.out.addCase("steal", vector3(500.0, 0.0, 0.0))
    W.seconds(5)
    eq(W.count("board", 5), before)
    jail(10)
    W.seconds(1)
    eq({ W.count("board", 5), W.last("board", 5)[1].jail }, { before + 1, true })
    W.setJob(5, "unemployed")
    W.run(100)
    eq(W.last("board", 5)[1], false)
    clean()
end)

test("a rank that goes up while the window is open sees more at once", function()
    scene()
    W.setJob(1, "police", 0)
    W.op(1, "open")
    eq(W.last("board", 1)[1].me[1 + 4], false)
    W.setJob(1, "police", 6)
    W.run(100)
    local board = W.last("board", 1)[1]
    eq({ board.full, board.me[1 + 4], board.me[1 + 9] }, { true, true, true })
    clean()
end)
