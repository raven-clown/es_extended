load_module("raven_process/tests/world.lua")

local function recipe(over)
    local out = {
        name = "flour", takes = { { item = "rice", count = 2 } }, gives = { { item = "flour", count = 1 } }, duration = 10000, most = 10, extra = 0,
        fuel = { item = "wood", count = 1, every = 2 },
    }
    for key, value in pairs(over or {}) do
        out[key] = value
    end
    return out
end

local function place(over, own)
    local out = { name = "oven", way = "furnace", furnaces = 3, points = { W.at(), W.at(100) }, recipes = { recipe(own) } }
    for key, value in pairs(over or {}) do
        out[key] = value
    end
    return out
end

local live

local function start(over, own, items, change)
    W.fresh()
    W.character("anna", items or { rice = 20, wood = 5 })
    W.boot({ place(over, own) }, change)
    live = W.enter(1, "anna")
end

local function act(name, ...)
    W.send(1, name, 1, 1, ...)
    W.run(300)
end

local function fill(rounds, slot)
    act("fill", slot or 1, 1, rounds or 10)
end

--@ Everything there is, counted in raw rice: in the bag and in the furnaces
local function rice()
    local sum = (live.items.rice or 0) + 2 * (live.items.flour or 0)
    for _, row in ipairs(W.rows) do
        sum = sum + 2 * (row.rounds - row.taken)
    end
    return sum
end

test("filling takes everything at once, and it burns without anybody looking", function()
    start()
    fill(5)
    eq(live.items, { rice = 10, wood = 2 })
    eq(#W.rows, 1)
    eq(W.rows[1].state, ProcessFurnace.BURNS)
    eq(ProcessClock.size(), 0, "no clock runs for a furnace")
    act("take", 1)
    eq(W.said(1), "not_ready")
    W.run(25000)
    act("take", 1)
    eq(live.items, { rice = 10, wood = 2, flour = 2 })
    W.run(60000)
    act("take", 1)
    eq(live.items, { rice = 10, wood = 2, flour = 5 })
    eq(W.rows, {})
    eq(live.meta, {}, "no number is left on the player")
    eq(W.errors, {})
end)

test("it goes on while the player and the server are away", function()
    start()
    fill(10)
    W.quit(1)
    W.run(20000)
    W.again()
    W.run(100000)
    live = W.enter(1, "anna")
    act("take", 1)
    eq(live.items, { flour = 10 })
    eq(W.rows, {})
end)

test("stopping gives what is done and the rest of the raw goods, burning fuel is gone", function()
    start()
    fill(10)
    W.run(24000)
    act("empty", 1)
    eq(live.items, { rice = 16, wood = 3, flour = 2 })
    eq(W.rows, {})
end)

test("the button twice, and many times, is one", function()
    start()
    for _ = 1, 5 do
        W.send(1, "fill", 1, 1, 1, 1, 5)
    end
    W.run(500)
    eq(#W.rows, 1)
    eq(live.items, { rice = 10, wood = 2 })
    W.run(60000)
    for _ = 1, 5 do
        W.send(1, "take", 1, 1, 1)
        W.send(1, "empty", 1, 1, 1)
    end
    W.run(500)
    eq(live.items, { rice = 10, wood = 2, flour = 5 })
    act("take", 1)
    eq(W.said(1), "furnace_empty")
end)

test("two takes that both read the furnace give once", function()
    start()
    fill(5)
    W.run(60000)
    local first = Config.DatabaseFurnaces
    local row = W.copy(W.rows[1])
    local wins = 0
    for turn = 1, 2 do
        W.call(function()
            wins = wins + (Config.DatabaseOwe(row, 1000 + turn, 5, true) and 1 or 0)
        end)
    end
    eq(wins, 1)
    eq(Config.DatabaseFurnaces, first)
end)

test("a full furnace is not filled again, others at the place are", function()
    start()
    fill(2)
    fill(2)
    eq(W.said(1), "furnace_used")
    fill(2, 2)
    eq(#W.rows, 2)
    eq(live.items, { rice = 12, wood = 3 })
end)

test("odd numbers, far away, dead, handcuffs and a car", function()
    start()
    local bad = { { "fill", 0, 1, 1 }, { "fill", 4, 1, 1 }, { "fill", 1, 2, 1 }, { "fill", 1, 1, 11 }, { "fill", 1, 1, -1 }, { "fill", 1, 1, 0.5 }, { "take", 7 }, { "take", 1.5 }, { "empty" }, { "start", 1, 1 } }
    for i, args in ipairs(bad) do
        act(table.unpack(args))
        eq(#W.reports, i, "case " .. i)
    end
    eq(W.rows, {})
    for why, change in pairs({
        too_far = function() live.coords = W.at(8) end, dead = function() live.dead = true end, guarded = function() live.cuffed = true end,
        vehicle = function() live.vehicle = 4 end,
    }) do
        start()
        fill(2)
        W.run(30000)
        change()
        act("take", 1)
        eq(W.said(1), why)
        act("empty", 1)
        fill(2, 2)
        act("open")
        eq(live.items, { rice = 16, wood = 4 }, why)
        eq(#W.rows, 1)
        eq(W.reports, {})
    end
    start()
    live.coords = W.at(300)
    fill(1)
    eq(#W.reports, 1)
    eq(W.rows, {})
end)

test("a bag without room keeps the rest in the furnace", function()
    start()
    fill(10)
    W.run(200000)
    live.max = 4
    act("take", 1)
    eq(live.items, { flour = 4 })
    eq(W.rows[1].taken, 6 - 2)
    act("take", 1)
    eq(W.said(1), "full")
    live.max = 200
    act("take", 1)
    eq(live.items, { flour = 10 })
    eq(W.rows, {})
end)

test("stopping without room for everything leaves the furnace alone", function()
    start()
    fill(10)
    W.run(24000)
    live.max = 5
    act("empty", 1)
    eq(W.said(1), "full")
    eq(live.items, {})
    eq(W.rows[1].state, ProcessFurnace.BURNS)
end)

test("a refused part leaves everything where it was", function()
    start()
    W.refuse = "take:wood"
    fill(4)
    eq(live.items, { rice = 20, wood = 5 })
    eq(W.rows, {})
    eq(live.meta, {})
    W.refuse = nil
    fill(4)
    W.run(60000)
    W.refuse = "give:flour"
    act("take", 1)
    eq(live.items, { rice = 12, wood = 3 })
    eq(W.rows[1].taken, 0)
    eq(W.rows[1].state, ProcessFurnace.BURNS)
    eq(live.meta, {})
end)

test("a recipe that left the config gives the raw goods back", function()
    start()
    fill(4)
    W.quit(1)
    W.places = { place(nil, { name = "bran", gives = { { item = "bran" } } }) }
    W.again()
    live = W.enter(1, "anna")
    act("take", 1)
    eq(live.items, { rice = 20, wood = 5 })
    eq(W.said(1), "gone_recipe")
    eq(W.rows, {})
end)

--@ The server comes back with another config, and a day later somebody looks
local function later(own, over)
    W.quit(1)
    W.places = { place(over, own) }
    W.again()
    W.run(200000)
    live = W.enter(1, "anna")
end

--@ What the console says while fn runs
local function heard(kind, fn)
    local out, before = {}, Console
    Console = setmetatable({ [kind] = function(_, text, ...)
        out[#out + 1] = text:format(...)
    end }, { __index = before })
    fn()
    Console = before
    return table.concat(out, " | ")
end

test("a recipe that takes something else now gives the raw goods back", function()
    start()
    fill(10)
    later({ takes = { { item = "rice", count = 25 } }, gives = { { item = "flour", count = 10 } } })
    act("take", 1)
    eq(live.items, { rice = 20, wood = 5 })
    eq(W.said(1), "gone_recipe")
    eq(W.rows, {})

    start()
    fill(10)
    W.run(35000)
    act("take", 1)
    later({ rates = { { takes = { { item = "rice", count = 25 } }, gives = { { item = "flour", count = 10 } } }, { takes = { { item = "rice", count = 2 } } } } })
    act("take", 1)
    eq({ live.items.rice, live.items.flour }, { 14, 3 }, "what was taken out before is not given again")
end)

test("a recipe that takes the same goes on after the config changed", function()
    start()
    fill(4)
    later({ duration = 99000, fuel = false, takes = { { item = "rice", count = 1 }, { item = "rice", count = 1 } } })
    act("take", 1)
    eq(live.items, { rice = 12, wood = 3, flour = 4 })
end)

test("raw goods the server does not have any more do not close a furnace for good", function()
    start(nil, { takes = { { item = "rice", count = 2 }, { item = "iron", count = 1 } } }, { rice = 8, iron = 4, wood = 2 })
    fill(4)
    local iron = W.ITEMS.iron
    W.ITEMS.iron = nil
    local ok, why = pcall(function()
        later({ name = "bran" })
        local said = heard("warning", function()
            act("take", 1)
        end)
        eq(live.items, { rice = 8, wood = 2 })
        eq(W.rows, {})
        eq(said:find("anna", 1, true) and said:find("iron x4", 1, true) and true, true, said)
    end)
    W.ITEMS.iron = iron
    assert(ok, why)
end)

test("a clock that was set back doubles nothing", function()
    start()
    fill(10)
    W.run(65000)
    act("take", 1)
    eq({ live.items.flour, W.rows[1].taken }, { 6, 6 })
    W.epoch = W.epoch - 3600
    act("take", 1)
    eq(W.said(1), "not_ready")
    act("empty", 1)
    W.epoch = W.epoch + 3600
    eq({ live.items.rice, live.items.flour, W.rows }, { 8, 6, {} })
end)

test("the console names furnaces nobody can reach any more", function()
    for _, change in ipairs({ { over = { name = "other" } }, { over = { way = "steady" } }, { off = true } }) do
        start()
        fill(2)
        W.quit(1)
        W.places = { place(change.over) }
        local said = heard("warning", function()
            W.again(function(config)
                config.Features.furnace = not change.off
            end)
            W.run(100)
        end)
        eq(said:find("1 filled furnaces are at oven", 1, true) ~= nil, true, said)
    end
end)

test("a hook that never answers does not close the furnaces", function()
    start()
    for _, name in ipairs({ "WillWork", "Faster" }) do
        local hook = Config.Hooks[name]
        Config.Hooks[name] = function()
            Citizen.Await(promise.new())
        end
        fill(2)
        eq(#W.rows, 0)
        W.run(31000)
        Config.Hooks[name] = hook
        eq(#W.rows, name == "Faster" and 1 or 0, name)
        act("open")
        eq(W.said(1) ~= "busy" and W.got("furnaces", 1) ~= nil, true)
    end
    eq(W.errors, {})
end)

test("a rate and a choice of a furnace are kept in the row", function()
    local own = {
        rates = { { takes = { { item = "rice", count = 3 } } }, { takes = { { item = "rice", count = 5 } }, duration = 20000 } },
        choices = { { gives = { { item = "bran" } } }, { gives = { { item = "stone" } } } },
    }
    start(nil, own)
    act("fill", 1, 4, 2)
    eq({ W.rows[1].recipe, W.rows[1].duration, W.rows[1].rounds, live.items.rice }, { "flour/5/stone", 20000, 2, 10 })
    act("fill", 2, 5, 1)
    eq(#W.reports, 1, "there is no fifth")
    W.run(60000)
    act("take", 1)
    eq({ live.items.stone, live.items.flour }, { 2, 2 })
end)

test("without the arrows a furnace takes the first recipe somebody may make", function()
    local list = { recipe({ name = "gold", jobs = "miner" }), recipe(), recipe({ name = "bran" }) }
    start({ recipes = list }, nil, nil, function(config)
        config.Features.arrows = false
    end)
    act("fill", 1, 3, 2)
    eq({ #W.rows, W.said(1), #W.reports }, { 0, "no_access", 0 })
    act("fill", 1, 2, 2)
    eq({ #W.rows, W.rows[1].recipe }, { 1, "flour" })
end)

test("a bonus without room is left out of a furnace, or everything waits in it", function()
    local own = { bonus = { { item = "gold", count = 4 } } }
    start(nil, own)
    fill(3)
    W.run(60000)
    act("take", 1)
    eq({ live.items.flour, live.items.gold, #W.rows }, { 1, 4, 1 }, "a whole round first")
    act("take", 1)
    eq({ live.items.flour, live.items.gold, #W.rows, W.said(1) }, { 3, 5, 0, "bonus_lost" })
    own.bonusFull = "stop"
    start(nil, own)
    fill(3)
    W.run(60000)
    act("take", 1)
    act("take", 1)
    eq({ live.items.flour, live.items.gold, W.rows[1].taken, W.said(1) }, { 1, 4, 1, "full" })
end)

test("raw goods that come back are not counted as made", function()
    start()
    fill(10)
    W.run(24000)
    act("empty", 1)
    eq(live.items.rice, 16)
    eq(W.out.getOutput(1), 2)
end)

test("the dice of a furnace are thrown when it is filled", function()
    start(nil, { gives = { { item = "flour", count = { 1, 3 } }, { item = "bran", count = 1, chance = 40 } } })
    fill(10)
    W.run(200000)
    local row, kind = W.copy(W.rows[1]), nil
    act("take", 1)
    local got = W.copy(live.items)
    for _ = 1, 3 do
        W.rows, live.items = { W.copy(row) }, {}
        act("take", 1)
        eq(live.items, got, "asking again changes nothing")
    end
    eq(kind, nil)
end)

--@ What is tried at every step: nobody may ever have more or less than before

local function begin(kind)
    start()
    if kind ~= "fill" then
        fill(10)
        W.run(34000)
    end
    --@ The core saves everybody now and then, so the row of the player is up to date before it starts
    W.users.anna = { items = W.copy(live.items), money = W.copy(live.money), meta = W.copy(live.meta), job = live.job, grade = live.grade, max = live.max }
    W.steps = 0
end

local function run(kind)
    if kind == "fill" then
        W.send(1, "fill", 1, 1, 1, 1, 6)
    else
        W.send(1, kind, 1, 1, 1)
    end
    W.run(1000)
end

local function check(where)
    act("open")
    eq(rice(), 20, where .. " goods")
    for _, row in ipairs(W.rows) do
        eq(row.state, ProcessFurnace.BURNS, where .. " state")
    end
    eq(live.meta, {}, where .. " numbers")
    W.run(200000)
    for _ = 1, 2 do
        act("take", 1)
    end
    eq(rice(), 20, where .. " goods at the end")
    eq(W.rows, {}, where .. " empty at the end")
end

local KINDS <const> = { "fill", "take", "empty" }
local count = {}
for _, kind in ipairs(KINDS) do
    begin(kind)
    run(kind)
    count[kind] = W.steps
end

test("there are steps to try", function()
    for _, kind in ipairs(KINDS) do
        eq(count[kind] >= 6, true, kind .. " has " .. count[kind])
    end
end)

test("the server dies at every step", function()
    for _, kind in ipairs(KINDS) do
        for at = 1, count[kind] do
            begin(kind)
            W.crashAt = at
            run(kind)
            eq(W.down, true, kind .. " " .. at)
            W.again()
            live = W.enter(1, "anna")
            check(("%s crashed at %d"):format(kind, at))
        end
    end
end)

test("the database fails at every step, before or after it wrote", function()
    for _, kind in ipairs(KINDS) do
        for _, how in ipairs({ "before", "after" }) do
            for at = 1, count[kind] do
                begin(kind)
                W.failAt, W.failHow = at, how
                run(kind)
                W.failAt = nil
                check(("%s failed %s %d"):format(kind, how, at))
            end
        end
    end
end)

test("the database fails and then the server dies", function()
    for _, kind in ipairs(KINDS) do
        for at = 1, count[kind] do
            begin(kind)
            W.failAt, W.failHow = at, "after"
            run(kind)
            W.down = true
            W.run(0)
            W.again()
            live = W.enter(1, "anna")
            check(("%s failed and crashed %d"):format(kind, at))
        end
    end
end)

test("the player leaves at every step, saved or not", function()
    for _, kind in ipairs(KINDS) do
        for _, lost in ipairs({ false, true }) do
            for at = 1, count[kind] do
                begin(kind)
                W.during = { at, function()
                    W.quit(1, lost)
                end }
                run(kind)
                W.during = nil
                live = W.enter(1, "anna")
                check(("%s left %s %d"):format(kind, tostring(lost), at))
            end
        end
    end
end)

test("the core can not save: nothing is called done until it could", function()
    for _, kind in ipairs(KINDS) do
        begin(kind)
        W.noSave = true
        run(kind)
        W.down = true
        W.run(0)
        W.again()
        live = W.enter(1, "anna")
        check(kind .. " without a save")
    end
end)

test("goods that are dropped or a step away in the middle do not get lost", function()
    for _, kind in ipairs(KINDS) do
        for at = 1, count[kind] do
            begin(kind)
            W.during = { at, function()
                live.coords = W.at(9)
            end }
            run(kind)
            W.during, live.coords = nil, W.at()
            check(("%s walked away %d"):format(kind, at))
        end
    end
    for at = 1, count.fill do
        begin("fill")
        local before
        W.during = { at, function()
            before = live.items.rice or 0
            live.items.rice = nil
        end }
        run("fill")
        W.during = nil
        live.items.rice = (live.items.rice or 0) + (before or 0)
        check("fill dropped " .. at)
    end
end)

test("switched off, and without a table of furnaces, nothing opens", function()
    start(nil, nil, nil, function(config)
        config.Features.furnace = false
    end)
    fill(1)
    eq(W.rows, {})
    start(nil, nil, nil, function(config)
        config.Features.stop = false
    end)
    fill(2)
    act("empty", 1)
    eq(#W.rows, 1)
    eq(#W.reports, 1)
end)

test("a place without logs writes none, the others do", function()
    for _, log in ipairs({ true, false }) do
        start({ log = log }, nil, nil, function(config)
            config.Logs["Furnace filled"] = "green"
        end)
        fill(2)
        W.run(30000)
        act("take", 1)
        eq(#W.logs, log and 2 or 0)
    end
end)

test("scripts read, fill and empty furnaces", function()
    start()
    eq(W.call(W.out.fill, 1, "oven", 2, "flour", 3), true)
    W.run(12000)
    local list = W.call(W.out.getFurnaces, 1, "oven")
    eq({ list[1].slot, list[1].ready, list[1].rounds }, { 2, 1, 3 })
    eq(W.call(W.out.take, 1, "oven", 2, true), true)
    eq(live.items.flour, 1)
    eq(rice(), 20)
end)
