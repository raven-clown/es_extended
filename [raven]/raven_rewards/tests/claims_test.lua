load_module("raven_rewards/tests/world.lua")
local W = _G.W
local TODAY <const>, CALENDAR <const>, STREAK <const> = 1, 2, 3
local ANNA <const>, OTHER <const> = "char1:anna", "char2:anna"

local function begin(change, setup)
    W.fresh()
    W.change, W.setup = nil, setup
    W.boot(change or function() end)
end

local function claim(playerId, kind, slot, track)
    local ok, _, why = W.click(playerId, "claim", kind, slot, track or 0)
    return ok, why
end

local function clean()
    eq(W.errors, {})
end

local function rows(state)
    local count = 0
    for _, row in pairs(W.claims) do
        count = count + (row.state == state and 1 or 0)
    end
    return count
end

local function cars(identifier)
    local count = 0
    for _, car in pairs(W.cars) do
        count = count + (car.owner == identifier and 1 or 0)
    end
    return count
end

test("a reward is given once it is reached, and once a day", function()
    begin()
    local anna = W.enter(1, ANNA)
    W.run(3000000)
    eq({ claim(1, TODAY, 60) }, { false, "not_yet" })
    W.run(700000)
    eq({ claim(1, TODAY, 60) }, { true })
    eq({ anna.items.bread, #anna.marks, rows(3) }, { 4, 0, 1 })
    eq({ claim(1, TODAY, 60) }, { false, "had" })
    eq(anna.items.bread, 4)
    eq(W.users[ANNA].items.bread, 4)
    W.hours(23)
    eq({ claim(1, TODAY, 60) }, { false, "not_yet" })
    W.hours(1.1)
    eq({ claim(1, TODAY, 60) }, { true })
    eq({ anna.items.bread, rows(3) }, { 8, 2 })
    clean()
end)

test("every kind of thing arrives, all of it once", function()
    begin()
    local anna = W.enter(1, ANNA)
    W.hours(2.1)
    eq({ claim(1, TODAY, 120) }, { true })
    eq({ anna.items.bread, anna.money.money, anna.weapons.WEAPON_BAT ~= nil, W.points[ANNA] }, { 2, 100, true, 50 })
    local _, car = next(W.cars)
    eq({ car.owner, car.model, car.garage, car.type, car.expires // 60 }, { ANNA, "sultan", "main", "car", (os.time() + 7 * 86400) // 60 })
    local told = W.heard[#W.heard]
    eq({ told.name, told.args[1], told.args[2].kind, told.args[2].minutes, #told.args[2].things }, { "raven_rewards:claimed", 1, "today", 120, 5 })
    eq(W.logs, { "Reward taken" })
    clean()
end)

test("many clicks in one moment give it once", function()
    begin()
    local anna = W.enter(1, ANNA)
    W.hours(1.1)
    local sent = {}
    for i = 1, 20 do
        sent[i] = W.send(1, "claim", TODAY, 60, 0)
    end
    W.run(20000)
    local yes = 0
    for _, request in ipairs(sent) do
        yes = yes + (W.answer(request) and 1 or 0)
    end
    eq({ yes, anna.items.bread, rows(3), rows(1) }, { 1, 4, 1, 0 })
    clean()
end)

test("another character of the account gets nothing twice", function()
    begin()
    W.enter(1, ANNA)
    W.hours(1.1)
    eq({ claim(1, TODAY, 60) }, { true })
    W.quit(1)
    W.run(3000)
    local other = W.enter(2, OTHER)
    W.run(1000)
    local ok, page = W.click(2, "look")
    eq({ ok, page.seconds >= 3960, page.today }, { true, true, { 60 } })
    eq({ claim(2, TODAY, 60) }, { false, "had" })
    eq(other.items.bread, nil)
    clean()
end)

test("a character of its own counts on its own when the config says so", function()
    begin(function(config)
        config.Owner = "character"
    end)
    W.enter(1, ANNA)
    W.hours(1.1)
    eq({ claim(1, TODAY, 60) }, { true })
    W.quit(1)
    W.enter(2, OTHER)
    W.run(1000)
    eq({ claim(2, TODAY, 60) }, { false, "not_yet" })
    W.hours(1.1)
    eq({ claim(2, TODAY, 60) }, { true })
    clean()
end)

test("a full bag refuses and loses nothing", function()
    begin()
    local anna = W.enter(1, ANNA)
    W.hours(2.1)
    W.limit = 1
    eq({ claim(1, TODAY, 120) }, { false, "no_space" })
    eq({ anna.items.bread, anna.money.money, cars(ANNA), W.points[ANNA], rows(1), rows(3) }, { nil, 0, 0, nil, 0, 0 })
    W.limit = nil
    eq({ claim(1, TODAY, 120) }, { true })
    eq({ anna.items.bread, cars(ANNA), W.points[ANNA] }, { 2, 1, 50 })
    clean()
end)

test("a framework that gives half gives nothing, and it can be taken later", function()
    for _, how in ipairs({ "hand", "break" }) do
        begin()
        local anna = W.enter(1, ANNA)
        W.hours(2.1)
        W.refuse = how
        eq({ claim(1, TODAY, 120) }, { false, "failed" })
        eq({ anna.items.bread or 0, anna.money.money, anna.weapons.WEAPON_BAT, #anna.marks, rows(1) }, { 0, 0, nil, 0, 0 })
        W.refuse = nil
        eq({ claim(1, TODAY, 120) }, { true })
        eq({ anna.items.bread, anna.money.money }, { 2, 100 })
        clean()
    end
end)

test("what the garage or the other script can not take now is refused before anything is given", function()
    begin()
    local anna = W.enter(1, ANNA)
    W.hours(2.1)
    W.state.raven_garage = "stopped"
    eq({ claim(1, TODAY, 120) }, { false, "no_garage" })
    W.state.raven_garage, W.state.raven_gameshop = "started", "missing"
    eq({ claim(1, TODAY, 120) }, { false, "not_ready" })
    eq({ anna.items.bread, rows(1) }, { nil, 0 })
    clean()
end)

test("the rest comes later when the other script says no in the middle", function()
    begin()
    local anna = W.enter(1, ANNA)
    W.hours(2.1)
    W.refuse = "points"
    eq({ claim(1, TODAY, 120) }, { false, "waits" })
    eq({ anna.items.bread, cars(ANNA), W.points[ANNA], rows(1) }, { 2, 1, nil, 1 })
    local _, page = W.click(1, "look")
    eq(page.today, { -120 })
    W.refuse = nil
    W.run(61000)
    eq({ anna.items.bread, cars(ANNA), W.points[ANNA], rows(1), rows(3) }, { 2, 1, 50, 0, 1 })
    eq(W.said[#W.said].key, "arrived")
    clean()
end)

test("premium needs the pass: a group, a gift, or a script", function()
    begin(function(config)
        config.Premium = { groups = { "vip" } }
    end)
    local anna = W.enter(1, ANNA)
    W.hours(3.1)
    eq({ claim(1, TODAY, 180) }, { false, "no_premium" })
    eq({ claim(1, CALENDAR, 1, 1) }, { false, "no_premium" })
    anna.group = "vip"
    eq({ claim(1, TODAY, 180) }, { true })
    anna.group = "user"
    eq({ claim(1, CALENDAR, 1, 1) }, { false, "no_premium" })
    eq(W.call(W.out.givePremium, 1, 1), true)
    eq({ claim(1, CALENDAR, 1, 1) }, { true })
    eq(anna.money.bank, 77)
    W.hours(25)
    eq(W.call(W.out.hasPremium, 1), false)
    Config.Hooks.Premium = function()
        return true
    end
    eq(W.call(W.out.hasPremium, 1), true)
    clean()
end)

test("premium is added up, kept over a restart, and taken away", function()
    begin()
    W.enter(1, ANNA)
    W.run(1000)
    local from = os.time()
    local done = 0
    for _ = 1, 3 do
        CreateThread(function()
            local ok = W.out.givePremium(1, 10)
            done = done + (ok and 1 or 0)
        end)
    end
    W.run(1000)
    eq({ done, (W.people.anna.premium - from) // 86400 }, { 3, 30 })
    W.quit(1)
    W.crash()
    eq(W.call(W.out.givePremium, "anna", 5), true)
    W.enter(1, ANNA)
    W.run(1000)
    eq({ W.call(W.out.hasPremium, 1), (W.people.anna.premium - from) // 86400 }, { true, 35 })
    eq({ W.call(W.out.takePremium, 1), W.call(W.out.hasPremium, 1) }, { true, false })
    eq({ W.call(W.out.givePremium, 1, 0), W.call(W.out.givePremium, 9, 5), W.call(W.out.givePremium, 1, "x") }, { false, false, false })
    clean()
end)

test("premium takes an id as text, and changes nothing when the database is away", function()
    begin()
    W.enter(1, ANNA)
    W.run(1000)
    eq({ W.call(W.out.givePremium, "1", "30"), W.call(W.out.hasPremium, 1), W.people["1"] }, { true, true, nil })
    eq({ W.call(W.out.givePremium, "7", 30), W.call(W.out.givePremium, 7, 30), W.call(W.out.givePremium, nil, 30) }, { false, false, false })
    local till = W.people.anna.premium
    W.quit(1)
    W.run(5000)
    W.failAt = W.steps + 1
    eq({ W.call(W.out.givePremium, "anna", 5), W.people.anna.premium, #W.console }, { false, till, 1 })
    eq({ W.call(W.out.givePremium, "anna", 5), W.people.anna.premium }, { true, till + 5 * 86400 })
    eq({ W.call(W.out.takePremium, "anna"), W.people.anna.premium }, { true, 0 })
end)

test("the calendar counts days somebody was there, a new round begins it again", function()
    begin(function(config)
        config.Round = { every = 7, start = "2026-12-28" }
    end)
    local anna = W.enter(1, ANNA)
    W.run(1000)
    eq({ claim(1, CALENDAR, 1) }, { true })
    eq({ claim(1, CALENDAR, 2) }, { false, "not_yet" })
    W.quit(1)
    W.hours(48)
    anna = W.enter(1, ANNA)
    W.run(1000)
    eq({ claim(1, CALENDAR, 2) }, { true })
    eq({ claim(1, CALENDAR, 1006) }, { false, "not_yet" })
    W.hours(6)
    eq({ claim(1, CALENDAR, 1006) }, { true })
    eq({ anna.items.bread, anna.money.bank }, { 1, 1010 })
    W.quit(1)
    W.hours(24 * 6)
    anna = W.enter(1, ANNA)
    W.run(1000)
    local _, page = W.click(1, "look")
    eq({ page.days, page.calendar, page.length }, { 1, {}, 7 })
    eq({ claim(1, CALENDAR, 1) }, { true })
    eq(anna.items.bread, 2)
    clean()
end)

test("days in a row give their bonus, and start over after a missed day", function()
    begin()
    local anna = W.enter(1, ANNA)
    W.hours(24)
    eq({ claim(1, STREAK, 2) }, { true })
    eq({ claim(1, STREAK, 2) }, { false, "had" })
    W.hours(24)
    eq({ claim(1, STREAK, 3) }, { true })
    eq(anna.money.bank, 12)
    --@ The steps begin again after the last one
    W.hours(48)
    eq({ claim(1, STREAK, 5) }, { true })
    W.quit(1)
    W.hours(48)
    anna = W.enter(1, ANNA)
    W.run(1000)
    local _, page = W.click(1, "look")
    eq({ page.streak, page.steps }, { 1, {} })
    eq({ claim(1, STREAK, 5) }, { false, "not_yet" })
    W.hours(24)
    eq({ claim(1, STREAK, 2) }, { true })
    clean()
end)

test("what is off is refused", function()
    begin(function(config)
        config.Features = { today = false, calendar = { premium = false }, streak = false }
    end)
    W.enter(1, ANNA)
    W.hours(26)
    eq({ claim(1, TODAY, 60) }, { false, "not_here" })
    eq({ claim(1, STREAK, 2) }, { false, "not_here" })
    eq({ claim(1, CALENDAR, 1, 1) }, { false, "not_here" })
    eq({ claim(1, CALENDAR, 1) }, { true })
    clean()
end)

test("numbers the window never sends give nothing", function()
    begin()
    local anna = W.enter(1, ANNA)
    W.hours(3)
    for _, ask in ipairs({ { "1", 60, 0 }, { 1, 60.5, 0 }, { 1, "60", 0 }, { 1, 60 }, { {}, {}, {} }, { 1, -60, 0 }, { 1, 0, 0 }, { 9, 60, 0 }, { 1, 60, 7 }, { 1, math.maxinteger, 0 }, { 3, math.mininteger, 0 }, { 0 / 0, 1, 0 } }) do
        local ok = W.click(1, "claim", ask[1], ask[2], ask[3])
        eq(ok, false)
    end
    eq({ next(anna.items), next(W.claims), #W.flags }, { nil, nil, 6 })
    W.events["raven_rewards:do"](1, "x", 1)
    W.events["raven_rewards:do"](1, 1, 99)
    W.events["raven_rewards:do"](1)
    W.run(100)
    eq(#W.flags, 9)
    clean()
end)

test("not while they are down, held, or without a character", function()
    begin()
    local anna = W.enter(1, ANNA)
    W.hours(1.1)
    anna.dead = true
    eq({ claim(1, TODAY, 60) }, { false, "dead" })
    anna.dead, W.locked = nil, true
    eq({ claim(1, TODAY, 60) }, { false, "locked" })
    W.locked = nil
    eq({ W.call(W.out.claim, 7, "today", { minutes = 60 }) }, { false, "offline" })
    clean()
end)

test("a hook can say no, and why", function()
    begin()
    local anna, asked = W.enter(1, ANNA), nil
    W.hours(1.1)
    Config.Hooks.WillClaim = function(_, what)
        asked = what
        what.things[1].count = 500
        return false, "Not on a Monday"
    end
    eq({ claim(1, TODAY, 60) }, { false, "Not on a Monday" })
    eq({ asked.kind, asked.minutes, rows(1) }, { "today", 60, 0 })
    Config.Hooks.WillClaim = function(_, what)
        what.things[1].count = 500
    end
    eq({ claim(1, TODAY, 60) }, { true })
    eq(anna.items.bread, 4)
    clean()
end)

test("scripts can ask and take for a player", function()
    begin()
    local anna = W.enter(1, ANNA)
    W.hours(1.1)
    local list = W.call(W.out.getToday, 1)
    eq({ #list, list[1].state, list[2].state, list[1].things[1].name }, { 5, "ready", "open", "bread" })
    eq({ W.call(W.out.claim, 1, "today", { minutes = 60 }) }, { true })
    eq({ W.call(W.out.claim, 1, "calendar", { days = 1 }) }, { true })
    eq({ W.call(W.out.claim, 1, "mail", { days = 1 }) }, { false, "not_here" })
    eq({ W.call(W.out.claim, 1, "today") }, { false, "not_here" })
    eq({ W.call(W.out.getToday, 1)[1].state, anna.items.bread }, { "taken", 5 })
    local seen = W.call(W.out.getProgress, 1)
    eq({ seen.seconds >= 3960, seen.days, seen.streak, seen.premium }, { true, 1, 1, false })
    eq(#W.call(W.out.getRewards).calendar, 4)
    clean()
end)

--@ The power goes at every step of a claim. Afterwards they have all of it once or can still take it, points of a script that remembers
--@ nothing may be missing but are never there twice
test("a crash at any step gives a reward once and loses nothing", function()
    begin()
    W.enter(1, ANNA)
    W.hours(2.1)
    W.call(RewardPeople.round, true)
    local from = W.steps
    eq({ claim(1, TODAY, 120) }, { true })
    local steps = W.steps - from
    assert(steps > 12, "there have to be steps")
    for at = 1, steps do
        begin()
        W.enter(1, ANNA)
        W.hours(2.1)
        W.call(RewardPeople.round, true)
        W.crashAt = W.steps + at
        W.click(1, "claim", TODAY, 120, 0)
        eq(W.down, true, "step " .. at)
        W.crash()
        local anna = W.enter(1, ANNA)
        W.run(5000)
        local ok, _, why = W.click(1, "claim", TODAY, 120, 0)
        assert(ok or why == "had", ("step %d: %s"):format(at, tostring(why)))
        eq({ anna.items.bread, anna.money.money, cars(ANNA), rows(1), rows(3), #anna.marks }, { 2, 100, 1, 0, 1, 0 }, "step " .. at)
        assert((W.points[ANNA] or 0) <= 50, "points twice at step " .. at)
        clean()
    end
end)

test("a database that fails at any step gives a reward once and loses nothing", function()
    for _, how in ipairs({ "before", "after" }) do
        begin()
        W.enter(1, ANNA)
        W.hours(2.1)
        local from = W.steps
        claim(1, TODAY, 120)
        for at = 1, W.steps - from do
            begin()
            local anna = W.enter(1, ANNA)
            W.hours(2.1)
            W.failAt, W.failHow = W.steps + at, how
            W.click(1, "claim", TODAY, 120, 0)
            W.run(200000)
            local ok, _, why = W.click(1, "claim", TODAY, 120, 0)
            assert(ok or why == "had", ("%s %d: %s"):format(how, at, tostring(why)))
            eq({ anna.items.bread, anna.money.money, cars(ANNA), rows(1), rows(3), #anna.marks }, { 2, 100, 1, 0, 1, 0 }, how .. " " .. at)
            assert((W.points[ANNA] or 0) <= 50, "points twice")
            clean()
        end
    end
end)

test("leaving at any step gives a reward once and loses nothing", function()
    begin()
    W.enter(1, ANNA)
    W.hours(2.1)
    local from = W.steps
    claim(1, TODAY, 120)
    for at = 1, W.steps - from do
        for _, lost in ipairs({ false, true }) do
            begin()
            W.enter(1, ANNA)
            W.hours(2.1)
            W.lost = lost
            W.during = { W.steps + at, function()
                W.quit(1)
            end }
            W.send(1, "claim", TODAY, 120, 0)
            W.run(20000)
            W.lost, W.during = nil, nil
            local anna = W.enter(1, ANNA)
            W.run(5000)
            local ok, _, why = W.click(1, "claim", TODAY, 120, 0)
            local name = ("step %d %s: %s"):format(at, tostring(lost), tostring(why))
            assert(ok or why == "had", name)
            eq({ anna.items.bread, anna.money.money, cars(ANNA), rows(1), rows(3), #anna.marks }, { 2, 100, 1, 0, 1, 0 }, name)
            assert((W.points[ANNA] or 0) <= 50, "points twice")
            clean()
        end
    end
end)

test("a plate that somebody else got is changed, and the car comes", function()
    begin()
    W.enter(1, ANNA)
    W.hours(4.1)
    local new = exports.raven_garage.addVehicle
    exports.raven_garage.addVehicle = function(_, _, plate)
        W.cars[plate] = { owner = "char1:ben" }
        exports.raven_garage.addVehicle = new
        return false
    end
    eq({ claim(1, TODAY, 240) }, { false, "no_garage" })
    eq({ claim(1, TODAY, 240) }, { true })
    eq(cars(ANNA), 1)
    clean()
end)

test("another character does not get what is on its way to the first one", function()
    begin()
    W.enter(1, ANNA)
    W.hours(2.1)
    W.refuse = "points"
    claim(1, TODAY, 120)
    W.quit(1)
    W.refuse = nil
    local other = W.enter(1, OTHER)
    W.run(70000)
    eq({ claim(1, TODAY, 120) }, { false, "other_character" })
    eq({ other.items.bread, W.points[OTHER], rows(1) }, { nil, nil, 1 })
    W.quit(1)
    W.enter(1, ANNA)
    W.run(3000)
    eq({ W.points[ANNA], rows(1) }, { 50, 0 })
    clean()
end)

test("a script that stops while it is asked holds nobody up", function()
    begin()
    W.enter(1, ANNA)
    local ben = W.enter(2, "char1:ben")
    W.hours(2.1)
    W.refuse = "points"
    claim(1, TODAY, 120)
    claim(2, TODAY, 120)
    W.refuse = nil
    local give, asked = exports.raven_gameshop.addPoints, 0
    exports.raven_gameshop.addPoints = function(self, playerId, count)
        asked = asked + 1
        if asked == 1 then
            coroutine.yield({})
        end
        return give(self, playerId, count)
    end
    W.run(120000)
    exports.raven_gameshop.addPoints = give
    --@ Nobody knows about the first one, so it is told and not given again. The other one has theirs
    eq({ asked, (W.points[ANNA] or 0) + (W.points["char1:ben"] or 0), rows(1), rows(3), #W.console }, { 2, 50, 0, 2, 1 })
    eq({ claim(1, TODAY, 60) }, { true })
    eq({ claim(2, TODAY, 60), ben.source }, { true, 2 })
    eq(W.errors, {})
end)

test("points do not go to another character who has the id by now", function()
    begin()
    W.enter(1, ANNA)
    W.hours(2.1)
    local step = Config.DatabaseStep
    Config.DatabaseStep = function(id, number)
        step(id, number)
        local anna = W.players[1] and W.players[1].identifier == ANNA
        if anna and number % 2 == 1 and W.claims[id].things[(number + 1) // 2] then
            W.quit(1)
            W.enter(1, OTHER)
        end
    end
    W.send(1, "claim", TODAY, 120, 0)
    W.run(20000)
    eq(W.points[OTHER], nil)
    clean()
end)

test("a reward that is taken back late is never given twice", function()
    begin()
    local anna = W.enter(1, ANNA)
    W.hours(1.1)
    local cancel, step, late = Config.DatabaseCancel, Config.DatabaseStep, nil
    Config.DatabaseCancel = function(id)
        late = id
        error("the database did not answer", 0)
    end
    --@ The first command to take it back runs in the middle of whatever comes next
    Config.DatabaseStep = function(id, number)
        if late then
            cancel(late)
            late = nil
        end
        step(id, number)
    end
    W.refuse = "hand"
    eq((claim(1, TODAY, 60)), false)
    W.refuse = nil
    W.run(61000)
    eq({ anna.items.bread or 0, rows(1) }, { 0, 1 })
    Config.DatabaseCancel = cancel
    W.run(61000)
    eq({ anna.items.bread or 0, rows(1) }, { 0, 0 })
    eq({ claim(1, TODAY, 60) }, { true })
    local got = anna.items.bread
    W.restart()
    eq({ claim(1, TODAY, 60) }, { false, "had" })
    eq(W.players[1].items.bread, got)
end)

test("what arrives late says what it was for", function()
    begin(function(config)
        config.Today = { { minutes = 60, premium = true, give = { custom = "points", count = 5 } } }
        config.Calendar.normal = { { days = 1, give = { custom = "points", count = 5 } }, { hours = 1, give = { { item = "bread" }, { custom = "points", count = 5 } } } }
    end)
    W.enter(1, ANNA)
    W.call(W.out.givePremium, 1, 3)
    W.hours(1.1)
    for slot, wanted in pairs({ [1001] = { "calendar", nil, 1, false }, [1] = { "calendar", 1, nil, false }, [60] = { "today", nil, nil, true } }) do
        local action = Config.CustomActions.points.give
        Config.CustomActions.points.give = function()
            error("it broke")
        end
        Config.CustomActions.points.again = true
        claim(1, slot == 60 and TODAY or 2, slot)
        Config.CustomActions.points.give = action
        W.heard = {}
        W.run(61000)
        local what = W.heard[#W.heard].args[2]
        eq({ what.kind, what.days, what.hours, what.premium }, wanted, tostring(slot))
    end
    eq(W.errors, {})
end)

test("a thing the framework does not know is told and never given", function()
    W.fresh()
    W.unknown = { bread = true }
    W.boot(function() end)
    eq(W.console, { "the framework does not know bread, nobody can take a reward with it" })
    W.enter(1, ANNA)
    W.hours(1.1)
    eq({ claim(1, TODAY, 60) }, { false, "gone" })
    eq(rows(1), 0)
    clean()
end)
