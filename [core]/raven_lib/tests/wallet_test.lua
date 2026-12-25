load_module("raven_lib/shared/domain/marks.lua")

local Marks = RavenMarks
local waits, printed

Console = setmetatable({}, { __index = function()
    return function(_, text, ...)
        printed[#printed + 1] = text:format(...)
    end
end })
function Wait(ms)
    waits[#waits + 1] = ms
    if coroutine.isyieldable() then
        coroutine.yield()
    end
end

promise = { new = function()
    return { resolve = function(self) self.done = true end }
end }
Citizen = { Await = function(p)
    while not p.done do
        coroutine.yield()
    end
end }

load_module("raven_lib/adapters/locks.lua")
load_module("raven_lib/adapters/wallet.lua")

test("a number is newer than every one before, also within a second", function()
    local first = Marks.stamp(0, 1000)
    local second = Marks.stamp(first, 1000)
    eq({ second - first, Marks.at(first), Marks.at(second), Marks.stamp(second, 900) - second }, { 1, 1000, 1000, 1 })
    eq(Marks.from(1000), first)
end)

test("marks come and go", function()
    local marks = Marks.with(Marks.with({}, 5), -6)
    eq({ marks, Marks.has(marks, 5), Marks.has(marks, 6), Marks.without(marks, 5) }, { { 5, -6 }, true, false, { -6 } })
    eq(Marks.with(marks, 5), { -6, 5 }, "never twice")
    eq(Marks.read({ 1, "2", 3.0, 4.5, {}, "x" }), { 1, 2, 3 })
    eq(Marks.read("x"), {})
end)

test("what to do with a payment that was left behind", function()
    local function next(state, here, marks, age)
        return Marks.next(5, state, { here = here, marks = marks }, age or 0, 900)
    end
    eq({ next(Marks.BEGUN, true, { 5 }), next(Marks.BEGUN, false, { 5 }) }, { "credit", "credit" })
    eq({ next(Marks.BEGUN, true, {}), next(Marks.BEGUN, false, {}, 899), next(Marks.BEGUN, false, {}, 900) }, { "cancel", "wait", "cancel" })
    eq({ next(Marks.OWED, true, {}), next(Marks.OWED, false, {}, 99999), next(Marks.OWED, false, { -5 }) }, { "give", "wait", "close" })
    eq({ next(Marks.DONE, true, { 5 }), next(Marks.CANCELLED, true, { 5 }) }, { "wait", "wait" })
end)

--@ Somebody with 100 in cash and 500 in the bank. The account named stuck never changes
local function someone(stuck)
    waits, printed = {}, {}
    local self = { source = 1, identifier = "sara", have = { money = 100, bank = 500 }, list = {} }
    function self.money(account) return self.have[account] end
    function self.take(account, amount)
        if account == stuck then
            return true
        end
        self.have[account] = self.have[account] - amount
    end
    function self.give(account, amount)
        if account == stuck then
            error("no")
        end
        self.have[account] = self.have[account] + amount
    end
    function self.marks() return self.list end
    function self.mark(marks) self.list = marks end
    return self
end

local function wallet(player, saved)
    local saves = { count = 0 }
    return RavenWallet.new({
        player = function() return not player.gone and player or nil end,
        save = function() saves.count = saves.count + 1 end,
        saved = function() return saved(saves.count) end,
    }), saves
end

test("several accounts change together, with the mark", function()
    local sara = someone()
    local w = wallet(sara, function() end)
    eq(w.touch(sara, { { "money", -100 }, { "bank", -50 }, { "bank", 0 } }, 7, "x"), true)
    eq({ sara.have, sara.list }, { { money = 0, bank = 450 }, { 7 } })
end)

test("too little changes nothing", function()
    local sara = someone()
    eq(wallet(sara, function() end).touch(sara, { { "money", -100 }, { "bank", -501 } }, 7, "x"), false)
    eq({ sara.have, sara.list }, { { money = 100, bank = 500 }, {} })
end)

test("a framework that does nothing takes the first change back too", function()
    local sara = someone("bank")
    sara.list = { 3 }
    eq(wallet(sara, function() end).touch(sara, { { "money", -100 }, { "bank", -50 } }, 7, "x"), false)
    eq({ sara.have, sara.list }, { { money = 100, bank = 500 }, { 3 } })
    eq(wallet(sara, function() end).touch(sara, { { "bank", 50 } }, 7, "x"), false)
    eq({ #printed, sara.list }, { 1, { 3 } }, "an error is said")
end)

test("saved means the row in the database says so", function()
    local sara = someone()
    local w, saves = wallet(sara, function(count) return count == 2 and { 7 } or {} end)
    eq({ w.saved("sara", 7), saves.count }, { true, 2 })
    w, saves = wallet(sara, function() error("gone") end)
    eq({ w.saved("sara", 7), saves.count }, { false, 3 })
    sara.gone = true
    w, saves = wallet(sara, function() return { 7 } end)
    eq({ w.saved("sara", 7), w.saved("sara", 8), saves.count }, { true, false, 0 })
end)

test("a mark is taken away alone", function()
    local sara = someone()
    sara.list = { 7, 8 }
    local w = wallet(sara, function() end)
    w.unmark("sara", 7)
    w.unmark("sara", 9)
    eq(sara.list, { 8 })
    sara.gone = true
    w.unmark("sara", 8)
end)

local function threads(...)
    waits = {}
    local list = { ... }
    for i, fn in ipairs(list) do
        list[i] = coroutine.create(fn)
    end
    for _ = 1, 50 do
        for _, thread in ipairs(list) do
            if coroutine.status(thread) ~= "dead" then
                assert(coroutine.resume(thread))
            end
        end
    end
    for _, thread in ipairs(list) do
        eq(coroutine.status(thread), "dead", "nobody waits forever")
    end
end

test("one after the other, whatever order the keys are named in", function()
    local locks, order = RavenLocks.new(), {}
    local function work(name, keys)
        return function()
            local got = locks.run(keys, function(value)
                order[#order + 1] = name .. " in"
                Wait(1)
                Wait(1)
                order[#order + 1] = name .. " out"
                return value
            end, name)
            eq(got, name)
        end
    end
    threads(work("a", { "x", "y" }), work("b", { "y", "x", "x" }), work("c", { "y" }))
    eq(order, { "a in", "a out", "c in", "c out", "b in", "b out" }, "never two at once")
    eq({ locks.busy("x"), locks.busy("y") }, { false, false })
end)

test("an error lets go of the keys", function()
    local locks, reached = RavenLocks.new(), false
    threads(function()
        local ok, problem = pcall(locks.run, { "x" }, function()
            Wait(1)
            error("broken", 0)
        end)
        eq({ ok, problem }, { false, "broken" })
    end, function()
        eq(locks.busy("x"), true)
        locks.run({ "x" }, function() reached = true end)
    end)
    eq({ reached, locks.busy("x") }, { true, false })
end)
