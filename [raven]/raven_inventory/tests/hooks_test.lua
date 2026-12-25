local asked

local function start(answer)
    asked = {}
    exports = { raven_core = answer and { isMoneyGuarded = function(_, ...)
        asked[#asked + 1] = { ... }
        return answer(...)
    end } or nil }
    Config = {}
    load_module("raven_inventory/config/functions/config.functions.server.lua")
end

local function move(act, kind, name, amount)
    return { Config.Hooks.WillSearchMove(1, 2, act, kind, name, amount) }
end

test("cash_that_is_put_on_somebody_asks_the_guards_for_the_one_who_gives_it", function()
    start(function(_, _, amount) return amount > 100, "bills first" end)
    eq(move("put", "accounts", "money", 400), { false, "bills first" })
    eq(move("put", "accounts", "money", 100), { true })
    eq(asked, { { 1, "money", 400, 2 }, { 1, "money", 100, 2 } })
end)

test("taking_and_everything_that_is_no_cash_asks_nobody", function()
    start(function() return true, "bills first" end)
    eq(move("take", "accounts", "money", 400), { true })
    eq(move("put", "accounts", "black_money", 400), { true })
    eq(move("put", "items", "money", 400), { true })
    eq(move("put", "weapon", "WEAPON_BAT", 1), { true })
    eq(asked, {})
end)

test("a_core_without_guards_changes_nothing", function()
    start()
    eq(move("put", "accounts", "money", 400), { true })
    exports.raven_core = {}
    eq(move("put", "accounts", "money", 400), { true })
    start(function() error("stopped") end)
    eq(move("put", "accounts", "money", 400), { true })
end)
