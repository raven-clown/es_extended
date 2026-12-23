load_module("raven_lib/shared/domain/things.lua")

local T = RavenThings

local function listen()
    local said = {}
    return function(text, ...) said[#said + 1] = text:format(...) end, said
end

test("things_of_a_config_become_whole", function()
    local say, said = listen()
    eq(T.things({ { item = "bread" }, { account = "money", count = 500 }, { weapon = "weapon_bat" } }, say, "gives"), {
        { kind = "item", name = "bread", count = 1 }, { kind = "account", name = "money", count = 500 }, { kind = "weapon", name = "WEAPON_BAT", count = 1, ammo = 0 },
    })
    eq(#said, 0)
    eq(#T.things({ item = "bread", count = 0.5 }, say, "gives"), 0)
    eq(said, { "gives 1 bread: count has to be a whole number from 1" })
end)

test("a_custom_thing_has_to_be_known", function()
    local say, said = listen()
    eq(T.thing({ custom = "exp", count = 5 }, say, { exp = { label = "Experience" } }).label, "Experience")
    eq(T.thing({ custom = "exp", count = 5 }, say), nil)
    eq(#said, 1)
end)

test("open_hours_over_midnight", function()
    local say = listen()
    local slots = T.readOpen({ from = "22:00", to = "04:00" }, say)
    local at = function(hour) return os.time({ year = 2026, month = 12, day = 23, hour = hour, min = 0, sec = 0 }) end
    eq({ T.open(slots, at(23)) }, { true, 5 * 3600 })
    eq({ T.open(slots, at(3)) }, { true, 3600 })
    eq({ T.open(slots, at(12)) }, { false, 10 * 3600 })
    eq(T.open(nil, at(12)), true)
end)

test("jobs_by_grade_by_list_and_everyone", function()
    eq({ T.jobOk(nil, "x", 0), T.jobOk({ police = 2 }, "police", 1), T.jobOk({ police = 2 }, "police", 3), T.jobOk({ police = { 1 } }, "police", 2), T.jobOk({ police = true }, "police", 0) },
        { true, false, true, false, true })
end)
