local Trade = load_module("raven_economy/server/trade.lua")

local ITEMS = {
    fish = { label = "Fish", weight = 1 },
    crab = { label = "Crab", weight = 2 },
    gem = { label = "Gem", weight = 5, limit = 3 },
    bread = { label = "Bread", weight = 1 },
}

local function player(inv, acc, opts)
    opts = opts or {}
    local p = { inv = inv, acc = acc, calls = 0 }
    local function weight()
        local w = 0
        for name, n in pairs(p.inv) do
            w = w + ITEMS[name].weight * n
        end
        return w
    end
    p.count = function(name)
        return p.inv[name] or 0
    end
    p.removeItem = function(name, n)
        p.calls = p.calls + 1
        if (opts.failRemove or {})[name] or (p.inv[name] or 0) < n then
            return false
        end
        p.inv[name] = p.inv[name] - n
        return true
    end
    p.addItem = function(name, n, _, force)
        p.calls = p.calls + 1
        if (opts.failAdd or {})[name] then
            return nil
        end
        if not force and (opts.limitAdd or {})[name] then
            return "limit"
        end
        if (opts.throwAdd or {})[name] then
            error("boom")
        end
        p.inv[name] = (p.inv[name] or 0) + n
    end
    p.money = function(name)
        return p.acc[name]
    end
    p.removeMoney = function(name, n)
        if (opts.failMoney or {})[name] then
            return nil
        end
        p.acc[name] = p.acc[name] - n
    end
    p.addMoney = function(name, n)
        if (opts.failMoney or {})[name] then
            return nil
        end
        if (opts.halfMoney or {})[name] then
            p.acc[name] = p.acc[name] + n // 2
            return true
        end
        p.acc[name] = p.acc[name] + n
    end
    p.weight = weight
    p.maxWeight = function()
        return opts.max or 100
    end
    return p
end

local SELL = { { t = "item", name = "fish", count = 1 } }
local PAY = { { t = "account", name = "money", count = 25 } }

test("totals_multiply_by_times_and_merge_the_same_name", function()
    local side = { { t = "item", name = "fish", count = 3 }, { t = "account", name = "money", count = 10 }, { t = "item", name = "fish", count = 2 } }
    eq(Trade.totals(side, 4), { { t = "item", name = "fish", count = 20 }, { t = "account", name = "money", count = 40 } })
end)

test("totals_refuse_overflow", function()
    eq(Trade.totals({ { t = "account", name = "money", count = 600000000 } }, 2), nil)
    eq(Trade.totals({ { t = "item", name = "fish", count = 600000000 }, { t = "item", name = "fish", count = 600000000 } }, 1), nil)
end)

test("sell_takes_items_and_pays_money", function()
    local p = player({ fish = 10 }, { money = 0 })
    eq(Trade.run(p, Trade.totals(SELL, 4), Trade.totals(PAY, 4), ITEMS), true)
    eq(p.inv.fish, 6)
    eq(p.acc.money, 100)
end)

test("three_items_for_one_with_money", function()
    local give = { { t = "item", name = "fish", count = 3 }, { t = "item", name = "crab", count = 2 }, { t = "account", name = "money", count = 150 } }
    local get = { { t = "item", name = "bread", count = 1 } }
    local p = player({ fish = 7, crab = 4 }, { money = 400 })
    eq(Trade.run(p, Trade.totals(give, 2), Trade.totals(get, 2), ITEMS), true)
    eq(p.inv, { fish = 1, crab = 0, bread = 2 })
    eq(p.acc.money, 100)
end)

test("missing_input_changes_nothing", function()
    local p = player({ fish = 3 }, { money = 0 })
    eq({ Trade.run(p, Trade.totals(SELL, 4), Trade.totals(PAY, 4), ITEMS) }, { false, "missing", "fish" })
    eq(p.inv.fish, 3)
    eq(p.acc.money, 0)
    eq(p.calls, 0)
end)

test("not_enough_money_changes_nothing", function()
    local p = player({}, { money = 20 })
    eq({ Trade.run(p, Trade.totals(PAY, 1), Trade.totals(SELL, 1), ITEMS) }, { false, "missing", "money" })
    eq(p.acc.money, 20)
end)

test("unknown_account_or_item_fails_before_any_change", function()
    local p = player({ fish = 5 }, { money = 0 })
    eq({ Trade.run(p, Trade.totals(SELL, 1), { { t = "account", name = "black_money", count = 5 } }, ITEMS) }, { false, "failed", "black_money" })
    eq({ Trade.run(p, Trade.totals(SELL, 1), { { t = "item", name = "nope", count = 1 } }, ITEMS) }, { false, "failed", "nope" })
    eq(p.calls, 0)
end)

test("weight_counts_what_is_taken_first", function()
    local p = player({ fish = 98 }, { money = 0 }, { max = 100 })
    local give = { { t = "item", name = "fish", count = 10 } }
    local get = { { t = "item", name = "crab", count = 5 } }
    eq(Trade.run(p, Trade.totals(give, 1), Trade.totals(get, 1), ITEMS), true)
    eq(p.inv, { fish = 88, crab = 5 })
    eq({ Trade.run(p, Trade.totals({ { t = "item", name = "fish", count = 1 } }, 1), Trade.totals({ { t = "item", name = "crab", count = 2 } }, 1), ITEMS) }, { false, "full" })
end)

test("item_limit_is_respected", function()
    local p = player({ gem = 2, fish = 5 }, { money = 0 })
    eq({ Trade.run(p, Trade.totals(SELL, 2), Trade.totals({ { t = "item", name = "gem", count = 1 } }, 2), ITEMS) }, { false, "full", "gem" })
    eq(Trade.run(p, Trade.totals(SELL, 1), Trade.totals({ { t = "item", name = "gem", count = 1 } }, 1), ITEMS), true)
    eq(p.inv.gem, 3)
end)

test("failed_give_refunds_every_input", function()
    local give = { { t = "item", name = "fish", count = 2 }, { t = "account", name = "money", count = 50 } }
    local get = { { t = "item", name = "crab", count = 1 }, { t = "item", name = "bread", count = 1 } }
    local p = player({ fish = 4 }, { money = 100 }, { failAdd = { bread = true } })
    local ok, why, name, broken = Trade.run(p, Trade.totals(give, 1), Trade.totals(get, 1), ITEMS)
    eq({ ok, why, name }, { false, "failed", "bread" })
    eq(broken, {})
    eq(p.inv, { fish = 4, crab = 0 })
    eq(p.acc.money, 100)
end)

test("core_limit_on_give_refunds_and_says_full", function()
    local give = { { t = "item", name = "fish", count = 2 }, { t = "account", name = "money", count = 50 } }
    local get = { { t = "item", name = "bread", count = 1 } }
    local p = player({ fish = 4 }, { money = 100 }, { limitAdd = { bread = true, fish = true } })
    local ok, why, name, broken = Trade.run(p, Trade.totals(give, 1), Trade.totals(get, 1), ITEMS)
    eq({ ok, why, name }, { false, "full", "bread" })
    eq(broken, {})
    eq(p.inv, { fish = 4 })
    eq(p.acc.money, 100)
end)

test("error_while_giving_still_refunds", function()
    local p = player({ fish = 4 }, { money = 0 }, { throwAdd = { bread = true } })
    local ok, why = Trade.run(p, Trade.totals(SELL, 1), Trade.totals({ { t = "item", name = "bread", count = 1 } }, 1), ITEMS)
    eq({ ok, why }, { false, "failed" })
    eq(p.inv.fish, 4)
    eq(p.inv.bread, nil)
end)

test("failed_take_puts_back_what_was_taken", function()
    local give = { { t = "item", name = "fish", count = 2 }, { t = "item", name = "crab", count = 1 } }
    local p = player({ fish = 4, crab = 3 }, { money = 0 }, { failRemove = { crab = true } })
    eq({ Trade.run(p, Trade.totals(give, 1), Trade.totals(PAY, 1), ITEMS) }, { false, "failed", "crab", {} })
    eq(p.inv, { fish = 4, crab = 3 })
    eq(p.acc.money, 0)
end)

test("money_is_checked_by_balance_not_return_value", function()
    local p = player({ fish = 1 }, { money = 0 }, { halfMoney = { money = true } })
    local ok, why = Trade.run(p, Trade.totals(SELL, 1), Trade.totals({ { t = "account", name = "money", count = 10 } }, 1), ITEMS)
    eq({ ok, why }, { false, "failed" })
    eq(p.inv.fish, 1)
    eq(p.acc.money, 0)
end)

test("decimal_balance_does_not_fail_a_good_trade", function()
    local p = player({ fish = 1 }, { money = 0.1 }, {})
    local ok = Trade.run(p, Trade.totals(SELL, 1), Trade.totals({ { t = "account", name = "money", count = 10 } }, 1), ITEMS)
    eq(ok, true)
    eq(p.inv.fish, 0)
end)

test("refund_that_cannot_complete_is_reported", function()
    local give = { { t = "account", name = "black_money", count = 10 } }
    local get = { { t = "item", name = "bread", count = 1 } }
    local p = player({}, { black_money = 10 }, { failAdd = { bread = true } })
    p.addMoney = function()
        return false
    end
    local ok, why, name, broken = Trade.run(p, Trade.totals(give, 1), Trade.totals(get, 1), ITEMS)
    eq({ ok, why, name }, { false, "failed", "bread" })
    eq(broken, { { t = "account", name = "black_money", count = 10, sign = 1 } })
end)

local function inventory(state, answer)
    local asked = 0
    GetResourceState = function(name)
        return name == "raven_inventory" and state or "missing"
    end
    exports = setmetatable({}, {
        __index = function(_, name)
            if name ~= "raven_inventory" then
                return {}
            end
            return {
                isLocked = function(_, src)
                    asked = asked + 1
                    return answer(src)
                end,
            }
        end,
    })
    return function()
        return asked
    end
end

test("locked_inventory_refuses_trade", function()
    local asked = inventory("started", function(src) return src == 4 end)
    eq(Trade.inventoryLocked(4), true)
    eq(Trade.inventoryLocked(5), false)
    eq(asked(), 2)
end)

test("stopped_inventory_is_not_asked", function()
    local asked = inventory("stopped", function() return true end)
    eq(Trade.inventoryLocked(4), false)
    eq(asked(), 0)
end)

test("inventory_error_does_not_block", function()
    local asked = inventory("started", function() error("boom") end)
    eq(Trade.inventoryLocked(4), false)
    eq(asked(), 1)
end)

test("only_true_locks", function()
    inventory("started", function() return 1 end)
    eq(Trade.inventoryLocked(4), false)
end)

local TICKETS <const> = { t = "tickets", name = "tickets", count = 3 }

local BREAD <const> = { t = "item", name = "bread", count = 1 }

test("nothing_is_handed_out_before_the_tickets_are_there", function()
    local p = player({ fish = 1 }, { money = 0 })
    local seen
    p.addTickets = function(n)
        seen = { n, p.inv.fish, p.inv.bread }
        return n
    end
    eq(Trade.run(p, SELL, { BREAD, TICKETS }, ITEMS), true)
    eq({ seen, p.inv.bread }, { { 3, 0 }, 1 })
    p.inv.fish = 1
    p.addTickets = function() return 0, "tickets_full" end
    eq({ Trade.run(p, SELL, { BREAD, TICKETS }, ITEMS) }, { false, "tickets_full", "tickets", {} })
    eq(p.inv, { fish = 1, bread = 1 })
end)

test("a_bag_filled_while_the_tickets_are_saved_ends_the_trade", function()
    local p = player({ fish = 1 }, { money = 0 }, { max = 10 })
    local tickets = 0
    p.addTickets = function(n)
        tickets, p.inv.crab = tickets + n, 5
        return n
    end
    p.removeTickets = function(n)
        tickets = tickets - n
        return n
    end
    eq({ Trade.run(p, SELL, { BREAD, TICKETS }, ITEMS) }, { false, "full", nil, {} })
    eq({ tickets, p.inv.fish, p.inv.bread }, { 0, 1, nil })
end)

test("the_gang_keeps_the_tickets_of_somebody_who_left_and_the_rest_is_reported", function()
    local p = player({ fish = 1 }, { money = 0 })
    local tickets, left = 0, false
    p.addTickets = function(n) tickets, left = tickets + n, true return n end
    p.removeTickets = function(n) tickets = tickets - n return n end
    p.gone = function() return left end
    eq({ Trade.run(p, SELL, { BREAD, TICKETS }, ITEMS) }, { true, nil, nil, { { t = "item", name = "bread", count = 1, sign = 1 } } })
    eq({ tickets, p.inv.fish, p.inv.bread }, { 3, 0 })
end)

test("a_wrong_answer_for_the_tickets_moves_nothing_more_and_is_reported", function()
    for _, answer in ipairs({ true, "3", -1, 1.5, 4, 0 / 0 }) do
        local p = player({ fish = 1 }, { money = 0 })
        local asked = false
        p.addTickets = function() return answer end
        p.removeTickets = function(n) asked = true return n end
        local ok, why, _, broken = Trade.run(p, SELL, { TICKETS }, ITEMS)
        eq({ ok, why, p.inv.fish, asked }, { false, "unclear", 0, false }, tostring(answer))
        eq(broken, { { t = "tickets", name = "tickets", count = 3, sign = -1 }, { t = "item", name = "fish", count = 1, sign = 1 } })
    end
    local p = player({ fish = 1 }, { money = 0 })
    p.addTickets = function() error("boom") end
    eq({ Trade.run(p, SELL, { TICKETS }, ITEMS) }, { false, "failed", "tickets", {} })
    eq(p.inv.fish, 1)
end)

test("the_inputs_stay_away_while_tickets_can_not_be_taken_back", function()
    local p = player({ fish = 1 }, { money = 0 })
    p.addTickets = function() return 2, "tickets_full" end
    p.removeTickets = function() return 0 end
    local ok, why, _, broken = Trade.run(p, SELL, { TICKETS }, ITEMS)
    eq({ ok, why, p.inv.fish }, { false, "tickets_full", 0 })
    eq(broken, { { t = "tickets", name = "tickets", count = 2, sign = -1 }, { t = "item", name = "fish", count = 1, sign = 1 } })
end)

test("tickets_that_do_not_fit_all_are_taken_back_with_the_rest", function()
    local p = player({ fish = 1 }, { money = 0 })
    local back
    p.addTickets = function() return 2, "tickets_full" end
    p.removeTickets = function(n)
        back = { n, p.inv.fish }
        return n
    end
    eq({ Trade.run(p, SELL, { TICKETS }, ITEMS) }, { false, "tickets_full", "tickets", {} })
    eq({ back, p.inv.fish }, { { 2, 0 }, 1 }, "the tickets are taken before the items go back")
end)

test("no_gang_to_give_them_to_changes_nothing", function()
    local p = player({ fish = 1 }, { money = 0 })
    eq({ Trade.run(p, SELL, { TICKETS }, ITEMS) }, { false, "failed", "tickets" })
    eq(p.calls, 0)
end)

test("nothing_is_put_into_the_hands_of_somebody_who_left", function()
    local p = player({ fish = 1 }, { money = 0 })
    p.addTickets = function() return 0 end
    p.gone = function() return true end
    local ok, why, _, broken = Trade.run(p, SELL, { TICKETS }, ITEMS)
    eq({ ok, why, p.inv.fish }, { false, "failed", 0 })
    eq(broken, { { t = "item", name = "fish", count = 1, sign = 1 } })
end)
