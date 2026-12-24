local thread, logged, paid

local function player(id, broken)
    return {
        source = id,
        job = { name = "police", grade = 0, grade_salary = 100 },
        metadata = {},
        addAccountMoney = function()
            if broken then error("boom") end
            paid[id] = (paid[id] or 0) + 1
        end,
    }
end

local function boot(players)
    paid, logged = {}, {}
    Config = { Paycheck = { Default = { interval = 0 }, Afk = { Enabled = false }, Notify = false } }
    ESX = { Players = players }
    AddEventHandler = function() end
    exports = function() end
    TriggerEvent = function() end
    CreateThread = function(fn) thread = coroutine.create(fn) end
    Wait = function() coroutine.yield() end
    load_module("raven_core/server/modules/paycheck.lua")
    coroutine.resume(thread)
end

local function round()
    local real = print
    print = function(text) logged[#logged + 1] = text end
    local ok, err = coroutine.resume(thread)
    print = real
    return ok, err
end

test("paycheck: one failing player does not stop the others or later rounds", function()
    boot({ [1] = player(1), [2] = player(2, true), [3] = player(3) })

    for _ = 1, 3 do
        local ok, err = round()
        eq(ok, true, err)
    end

    eq(paid, { [1] = 2, [3] = 2 })
    eq(#logged, 2)
    eq(logged[1]:find("(id 2) could not be paid", 1, true) ~= nil, true)
    eq(logged[1]:find("boom", 1, true) ~= nil, true)
end)
