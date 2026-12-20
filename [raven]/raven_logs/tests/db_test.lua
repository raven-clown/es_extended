local timers

local function scheduler()
    timers = {}
    promise = {
        new = function()
            local p = {}
            function p:resolve(v)
                self.value = v
            end
            return p
        end,
    }
    Citizen = {
        Await = function(p)
            if p.value == nil then
                local due = timers
                timers = {}
                for _, fn in ipairs(due) do
                    fn()
                end
            end
            return p.value
        end,
    }
    CreateThread = function(fn)
        coroutine.wrap(fn)()
    end
    SetTimeout = function(_, fn)
        timers[#timers + 1] = fn
    end
    load_module("raven_logs/server/lib/db.lua")
end

test("an_answer_is_passed_on", function()
    scheduler()
    eq({ LogDb.bounded(function(a, b) return a + b end, 2, 3) }, { true, 5 })
end)

test("an_error_is_passed_on", function()
    scheduler()
    local ok, err = LogDb.bounded(function() error("boom") end)
    eq(ok, false)
    eq(tostring(err):find("boom", 1, true) ~= nil, true)
end)

test("a_query_that_never_returns_counts_as_failed", function()
    scheduler()
    local ok, err = LogDb.bounded(function() coroutine.yield() end)
    eq(ok, false)
    eq(err, "the database did not answer")
end)
