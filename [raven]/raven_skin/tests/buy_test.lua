load_module("raven_skin/tests/world.lua")

local ANNA <const>, BEN <const> = "char1:anna", "char1:ben"

local function start(change, cash, bank)
    W.fresh()
    W.character(ANNA, cash or 1000, bank or 1000)
    W.character(BEN, 1000, 1000)
    W.boot(change)
    return W.enter(1, ANNA)
end

local function clean()
    eq(W.errors, {})
end

test("a player buys, pays once and keeps it", function()
    local anna = start()
    W.open(1, "clothes")
    eq({ W.buy(1, { torso_1 = 5, torso_2 = 2, pants_1 = 3 }) }, { true })
    eq({ anna.money.money, anna.skin.torso_1, anna.skin.torso_2, anna.skin.pants_1 }, { 750, 5, 2, 3 })
    eq({ W.users[ANNA].money.money, W.users[ANNA].skin.torso_1 }, { 750, 5 })
    W.run(1000)
    eq({ anna.note, W.users[ANNA].note }, { {}, {} })
    eq(W.logs, { "Clothes bought" })
    clean()
end)

test("the price comes from the server, for each part that is different", function()
    local anna = start()
    W.open(1, "clothes")
    eq({ W.buy(1, { torso_1 = 1, torso_2 = 0, tshirt_1 = 4 }, 2) }, { true })
    eq({ anna.money.money, anna.money.bank }, { 1000, 900 })
    eq({ W.buy(1, { torso_1 = 1, tshirt_1 = 4 }) }, { false, "nothing_changed", "error" })
end)

test("a shop can have one price for everything, and its own ways to pay", function()
    local anna = start()
    W.open(1, "barber")
    eq({ W.buy(1, { hair_1 = 4, hair_color_1 = 7 }, 1) }, { false, "no_pay", "error" })
    eq({ W.buy(1, { hair_1 = 4, hair_color_1 = 7 }, 2) }, { true })
    eq(anna.money.bank, 950)
end)

test("what is free needs no money", function()
    local anna = start(nil, 0, 0)
    W.open(1, "clothes")
    eq({ W.buy(1, { arms = 5 }) }, { true })
    eq({ anna.skin.arms, W.users[ANNA].skin.arms }, { 5, 5 })
    eq({ W.buy(1, { torso_1 = 5 }) }, { false, "no_cash", "error", 150 })
    eq(anna.skin.torso_1, 1)
end)

test("a shop sells only its own parts, and the panel can not send anything else", function()
    local anna = start()
    W.open(1, "clothes")
    eq({ W.buy(1, { hair_1 = 5 }) }, { false, "refused", "error" })
    eq({ W.click(1, "buy", { 1, "x" }, 1) }, { false, "refused", "error" })
    eq({ W.click(1, "buy", "torso", 1) }, { false, "refused", "error" })
    eq({ W.click(1, "buy", { 9999, 1 }, 1) }, { false, "refused", "error" })
    eq({ #W.flags, anna.money.money }, { 4, 1000 })
end)

test("without an open shop nothing is sold", function()
    local anna = start()
    eq(W.click(1, "buy", {}, 1), nil)
    eq({ W.last("shut", 1) ~= nil, anna.money.money }, { true, 1000 })
end)

test("too far, dead, another job or somebody in the bag: no shop", function()
    local anna = start()
    W.open(1, "far")
    eq(W.said[#W.said].key, "too_far")
    W.open(1, "police")
    eq(W.said[#W.said].key, "not_for_you")
    anna.dead = true
    W.open(1, "clothes")
    eq(W.said[#W.said].key, "dead")
    anna.dead, W.locked = nil, true
    W.open(1, "clothes")
    eq(W.said[#W.said].key, "locked")
    eq({ W.last("window", 1), W.core[1] }, {})
end)

test("everything is looked at again when they pay", function()
    local anna = start()
    W.open(1, "clothes")
    anna.coords = vector3(80.0, 0.0, 0.0)
    eq({ W.buy(1, { torso_1 = 5 }) }, { false, "too_far", "error" })
    anna.coords = vector3(0.0, 0.0, 0.0)
    W.locked = true
    eq({ W.buy(1, { torso_1 = 5 }) }, { false, "locked", "error" })
    eq({ anna.money.money, anna.skin.torso_1 }, { 1000, 1 })
end)

test("who loses the job loses the shop", function()
    local anna = start()
    anna.job, anna.grade = "police", 2
    W.open(1, "police")
    eq(W.last("window", 1) ~= nil, true)
    anna.duty = false
    W.fire("esx:setDuty", 1)
    eq({ W.last("shut", 1) ~= nil, W.core[1] }, { true })
end)

test("a click twice buys once", function()
    local anna = start()
    W.open(1, "clothes")
    local raw = SkinParts.pack({ torso_1 = 5 })
    W.events["raven_skin:do"](1, 77, SkinWire.DOES.buy, raw, 1)
    W.events["raven_skin:do"](1, 77, SkinWire.DOES.buy, raw, 1)
    W.events["raven_skin:do"](1, 78, SkinWire.DOES.buy, raw, 1)
    W.run(3000)
    eq({ anna.money.money, W.last("answer", 1).args[1], W.last("answer", 1).args[3] }, { 850, 78, "nothing_changed" })
    clean()
end)

test("a hook can refuse, and one that waits does not open a hole", function()
    W.fresh()
    W.character(ANNA, 1000)
    W.hooks = function(hooks)
        hooks.WillBuy = function(_, what)
            if what.price == 100 then
                return false, "Closed today"
            end
            Wait(500)
        end
    end
    W.boot()
    local anna = W.enter(1, ANNA)
    W.open(1, "clothes")
    eq({ W.buy(1, { pants_1 = 5 }) }, { false, "Closed today", "error" })
    SetTimeout(200, function()
        anna.money.money = 10
    end)
    eq({ W.buy(1, { torso_1 = 5 }) }, { false, "no_cash", "error", 140 })
    eq({ anna.money.money, anna.skin.torso_1 }, { 10, 1 })
end)

test("a framework that takes less or nothing sells nothing", function()
    for _, how in ipairs({ "take", "half", "note" }) do
        local anna = start()
        W.refuse = how
        W.open(1, "clothes")
        eq({ W.buy(1, { torso_1 = 5 }) }, { false, "failed", "error" }, how)
        eq({ anna.money.money, anna.skin.torso_1, anna.note }, { 1000, 1, {} }, how)
    end
end)

--@ Money and clothes together, or none of it
local function both(where)
    local row = W.users[ANNA]
    local paid, has = row.money.money == 850, row.skin.torso_1 == 5
    eq({ paid = row.money.money == 850 or row.money.money == 1000, same = paid == has }, { paid = true, same = true }, where)
    return paid
end

test("the power can go at every step: paid and dressed, or none of it", function()
    local steps, sold = 0, 0
    repeat
        steps = steps + 1
        start()
        W.open(1, "clothes")
        W.crashAt = W.steps + steps
        W.buy(1, { torso_1 = 5 })
        W.run(1000)
        local over = not W.down
        W.crash()
        W.enter(1, ANNA)
        W.run(5000)
        W.quit(1)
        sold = sold + (both("crash at " .. steps) and 1 or 0)
        eq(W.users[ANNA].note, {}, "note after a crash at " .. steps)
    until over
    eq({ steps > 6, sold > 1, sold < steps }, { true, true, true })
end)

test("the database can fail at every step, before or after it wrote", function()
    for _, how in ipairs({ "before", "after" }) do
        local steps, over = 0, false
        repeat
            steps = steps + 1
            local anna = start()
            W.open(1, "clothes")
            local at = W.steps + steps
            W.failAt, W.failHow = at, how
            local ok = W.buy(1, { torso_1 = 5 })
            eq(ok, anna.skin.torso_1 == 5, how .. " " .. steps)
            eq(ok, anna.money.money == 850, how .. " " .. steps)
            W.run(130000)
            over = W.steps < at
            W.quit(1)
            both(how .. " " .. steps)
            eq(W.users[ANNA].note, {}, how .. " note " .. steps)
        until over
        eq(steps > 6, true)
    end
end)

test("a dead database sells nothing, and a crash after it changes nothing", function()
    local anna = start()
    W.open(1, "clothes")
    W.dead = true
    eq({ W.buy(1, { torso_1 = 5 }) }, { false, "database", "error" })
    eq({ anna.money.money, anna.skin.torso_1, anna.note }, { 1000, 1, {} })
    W.crash()
    W.enter(1, ANNA)
    W.run(5000)
    W.quit(1)
    eq({ W.users[ANNA].money.money, W.users[ANNA].skin.torso_1 }, { 1000, 1 })
end)

test("clothes that could not be written are written later", function()
    local anna = start()
    W.open(1, "clothes")
    local write = Config.FrameworkSaveSkin
    Config.FrameworkSaveSkin = function()
        return false
    end
    eq({ W.buy(1, { torso_1 = 5 }) }, { true })
    eq({ anna.skin.torso_1, W.users[ANNA].skin.torso_1, W.users[ANNA].money.money, anna.note.wait ~= nil }, { 5, 1, 850, true })
    --@ Another purchase on top of it keeps both
    eq({ W.buy(1, { pants_1 = 9 }) }, { true })
    Config.FrameworkSaveSkin = write
    W.run(61000)
    eq({ W.users[ANNA].skin.torso_1, W.users[ANNA].skin.pants_1, anna.note, anna.money.money }, { 5, 9, {}, 750 })
    clean()
end)

test("somebody who leaves in the middle has both or none", function()
    for at = 1, 8 do
        start()
        W.open(1, "clothes")
        W.during = { W.steps + at, function()
            W.quit(1)
        end }
        W.events["raven_skin:do"](1, 900 + at, SkinWire.DOES.buy, SkinParts.pack({ torso_1 = 5 }), 1)
        W.run(5000)
        if not W.players[1] then
            W.during = nil
            W.enter(4, ANNA)
            W.run(5000)
            W.quit(4)
        else
            W.quit(1)
        end
        both("left at " .. at)
        clean()
    end
end)

--@ Characters

test("a new character gets one creator, and it is written even when nothing was changed", function()
    W.fresh()
    W.character(ANNA, 0, 0)
    W.users[ANNA].skin = false
    W.boot()
    local anna = W.enter(1, ANNA)
    eq(W.fire("esx:skin:newCharacter", 1), true)
    W.run(500)
    eq({ W.last("window", 1).args[1], W.core[1].sliders }, { -3 })
    eq({ W.buy(1, {}) }, { true })
    eq({ W.users[ANNA].skin.sex, anna.money.money, W.core[1] }, { 0, 0 })
    eq(W.last("shut", 1) ~= nil, true)
    eq(W.logs, { "Character created" })
end)

test("the creator does not go away before it is done", function()
    W.fresh()
    W.character(ANNA)
    W.users[ANNA].skin = false
    W.boot()
    W.enter(1, ANNA)
    W.fire("esx:skin:newCharacter", 1)
    W.run(500)
    W.shut(1)
    W.run(500)
    eq({ W.out.isOpen(1), W.core[1] ~= nil }, { "creation", true })
    eq(W.out.close(1), false)
    W.open(1, "clothes")
    eq(W.out.isOpen(1), "creation")
    --@ After its time it opens again
    W.run(3700000)
    eq(W.out.isOpen(1), "creation")
    W.fire("onResourceStop", "raven_skin")
    eq(W.core[1], { sliders = true })
end)

test("scripts hear whether a character is new or made again, also after the creator had to open once more", function()
    for _, again in ipairs({ false, true }) do
        W.fresh()
        W.character(ANNA)
        W.boot()
        W.enter(1, ANNA)
        local heard = {}
        AddEventHandler("raven_skin:created", function(...) heard[#heard + 1] = { ... } end)
        Config.Hooks.Created = function(...) heard[#heard + 1] = { ... } end
        eq({ W.out.openCreation(1, again) }, { true })
        eq(W.last("window", 1).args[8], again or nil)
        W.shut(1)
        W.run(500)
        eq({ W.out.isOpen(1), W.last("window", 1).args[8] }, { "creation", again or nil })
        eq({ W.buy(1, { torso_1 = 5 }) }, { true })
        eq(heard, { { 1, again }, { 1, again } })
        eq({ W.users[ANNA].skin.torso_1, W.out.isOpen(1) }, { 5, false })
    end
end)

local function newcomer()
    W.fresh()
    W.character(ANNA)
    W.users[ANNA].skin = false
    W.boot()
    local anna = W.enter(1, ANNA)
    W.fire("esx:skin:newCharacter", 1)
    W.run(500)
    return anna
end

test("closing while the first look is written leaves no second creator", function()
    for at = 1, 6 do
        newcomer()
        W.during = { W.steps + at, function()
            W.shut(1)
        end }
        W.events["raven_skin:do"](1, 700 + at, SkinWire.DOES.buy, SkinParts.pack({ hair_1 = 3 }), 1)
        W.run(20000)
        W.during = nil
        eq({ W.out.isOpen(1), W.core[1], W.users[ANNA].skin.hair_1 }, { false, nil, 3 }, "closed at " .. at)
    end
end)

test("a second click while the first look is written opens nothing again", function()
    newcomer()
    local wear = Config.FrameworkWear
    Config.FrameworkWear = function(...)
        Wait(1000)
        return wear(...)
    end
    W.events["raven_skin:do"](1, 810, SkinWire.DOES.buy, SkinParts.pack({ hair_1 = 3 }), 1)
    W.run(100)
    W.shut(1)
    W.events["raven_skin:do"](1, 811, SkinWire.DOES.buy, SkinParts.pack({ hair_1 = 4 }), 1)
    W.run(20000)
    eq({ W.out.isOpen(1), W.core[1], W.users[ANNA].skin.hair_1 }, { false, nil, 3 })
end)

test("closing while a first look could not be written opens the creator again", function()
    newcomer()
    Config.FrameworkWear = function()
        Wait(200)
        return false
    end
    W.events["raven_skin:do"](1, 800, SkinWire.DOES.buy, SkinParts.pack({ hair_1 = 3 }), 1)
    W.run(100)
    W.shut(1)
    W.run(5000)
    eq({ W.out.isOpen(1), W.core[1].sliders }, { "creation" })
end)

test("whoever dies in the creator gets it back alive, never the sliders", function()
    local anna = newcomer()
    anna.dead = true
    W.shut(1)
    W.run(60000)
    eq({ W.out.isOpen(1), W.core[1] }, { false })
    anna.dead = nil
    W.run(3000)
    eq({ W.out.isOpen(1), W.core[1].sliders }, { "creation" })
end)

test("a late close belongs to the panel it came from, not to the next one", function()
    newcomer()
    local first = W.last("window", 1).args[2]
    W.run(3700000)
    eq(W.count("window", 1), 2)
    W.shut(1, first)
    W.run(20000)
    eq({ W.count("window", 1), W.out.isOpen(1) }, { 2, "creation" })

    start()
    W.call(W.out.open, 1, "clothes")
    first = W.last("window", 1).args[2]
    W.out.close(1)
    W.call(W.out.open, 1, "clothes")
    for _, wrong in ipairs({ first, false, "x" }) do
        W.shut(1, wrong or -1)
        W.run(100)
        eq(W.out.isOpen(1), "clothes")
    end
    W.shut(1)
    W.run(100)
    eq({ W.out.isOpen(1), W.core[1] }, { false })
end)

test("a new character gets the creator although something else is open or on its way", function()
    for _, wait in ipairs({ 500, 0 }) do
        W.fresh()
        W.character(ANNA)
        W.users[ANNA].skin = false
        W.boot()
        W.enter(1, ANNA)
        CreateThread(function()
            W.out.openWardrobe(1)
        end)
        W.run(wait)
        W.fire("esx:skin:newCharacter", 1)
        W.run(1000)
        eq({ W.out.isOpen(1), W.core[1].sliders, W.last("window", 1).args[1] }, { "creation", nil, -3 }, wait)
    end
end)

test("a first look that a crash kept in the note is not made twice", function()
    W.fresh()
    W.character(ANNA)
    W.users[ANNA].skin = false
    W.users[ANNA].note = { wait = { id = 5, skin = { sex = 1, hair_1 = 3 } } }
    W.boot()
    W.enter(1, ANNA)
    eq(W.fire("esx:skin:newCharacter", 1), true)
    W.run(4000)
    eq({ W.out.isOpen(1), W.users[ANNA].skin.hair_1, W.users[ANNA].skin.sex }, { false, 3, 1 })
end)

test("without the creator raven_core makes the character", function()
    W.fresh()
    W.character(ANNA)
    W.boot(function(config)
        config.Features.creation = false
    end)
    W.enter(1, ANNA)
    eq(W.fire("esx:skin:newCharacter", 1), false)
end)

test("the locks have to be there before anything opens", function()
    W.fresh()
    W.character(ANNA, 1000)
    W.dead = true
    W.boot()
    W.enter(1, ANNA)
    W.open(1, "clothes")
    eq({ W.said[#W.said].key, W.last("window", 1) }, { "not_ready" })
end)

test("a shop closes after its time, when somebody dies, and when the resource stops", function()
    start()
    W.open(1, "clothes")
    W.run(920000)
    eq({ W.out.isOpen(1), W.core[1], W.said[#W.said].key }, { false, nil, "time_over" })
    W.open(1, "clothes")
    source = 1
    W.fire("esx:onPlayerDeath")
    eq({ W.out.isOpen(1), W.core[1] }, { false })
    W.open(1, "clothes")
    W.fire("onResourceStop", "raven_skin")
    eq(W.core[1], nil)
end)
