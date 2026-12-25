load_module("raven_billing/tests/hands.lua")

--@ Runs something that moves money again and again: the power goes out at every single step, the database fails at every single step,
--@ and the player leaves at every moment

local start, open, recover, check = H.start, H.open, H.recover, H.check

local function prepare(op)
    start(function(config)
        config.Features.hold, config.Features.dispute = { hours = 1 }, { hours = 1 }
        config.Features.plan = { least = 100 }
        config.Features.late = { percent = 5, most = 50 }
    end)
    open(1)
    return op.setup()
end

---@param ops table[] { name, setup prepares it, run does it, after looks at how it ended when nothing went wrong }
function H.steps(ops)
    for _, op in ipairs(ops) do
        test("no crash: " .. op[1], function()
            local ids = prepare(op)
            local before = W.total()
            op.run(ids)
            W.run(10 * 1000)
            check(before, op[1])
            if op.after then
                op.after(ids)
            end
        end)

        test("a crash at every step: " .. op[1], function()
            local step, crashed = 0, 0
            repeat
                step = step + 1
                local ids = prepare(op)
                W.saveAll()
                local before = W.total()
                W.steps, W.crashAt = 0, step
                op.run(ids)
                W.run(10 * 1000)
                local down = W.down
                if down then
                    crashed = crashed + 1
                    recover()
                end
                check(before, ("%s, step %d"):format(op[1], step))
            until not down
            assert(crashed >= 4, "there were steps to crash at: " .. crashed)
        end)

        for _, how in ipairs({ "before", "after" }) do
            test(("the database fails %s every write: %s"):format(how, op[1]), function()
                for step = 1, 80 do
                    local ids = prepare(op)
                    local before = W.total()
                    W.steps, W.failAt, W.failHow = 0, step, how
                    op.run(ids)
                    W.run(400 * 1000)
                    local reached = W.steps >= step
                    check(before, ("%s, step %d"):format(op[1], step))
                    if not reached then
                        break
                    end
                end
            end)
        end

        test("the player leaves at every moment: " .. op[1], function()
            for moment = 0, 40 do
                for _, unsaved in ipairs(moment % 3 == 0 and { false, true } or { moment % 2 == 0 }) do
                    local ids = prepare(op)
                    W.saveAll()
                    local before = W.total()
                    op.run(ids)
                    W.run(moment)
                    W.quit(1, unsaved)
                    if moment % 4 < 2 then
                        W.run(3000)
                        W.enter(1, "sara")
                    end
                    W.run(400 * 1000)
                    if not W.players[1] then
                        W.enter(1, "sara")
                        W.run(30 * 1000)
                    end
                    check(before, ("%s, left after %d ms, unsaved %s"):format(op[1], moment, tostring(unsaved)))
                end
            end
        end)
    end
end

return H
