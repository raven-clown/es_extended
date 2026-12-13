local Clock = load_module("[core]/raven_admin/shared/clock.lua")

test("game_time_runs_from_the_base_at_the_configured_rate", function()
    local s = { minutes = 12 * 60, at = 1000, rate = 2000, freeze = false }
    eq({ Clock.at(s, 1000) }, { 12, 0, 0 })
    eq({ Clock.at(s, 1060) }, { 12, 30, 0 })
    eq({ Clock.at(s, 1001) }, { 12, 0, 30 })
end)

test("game_time_wraps_past_midnight", function()
    local s = { minutes = 23 * 60 + 50, at = 0, rate = 2000, freeze = false }
    eq({ Clock.at(s, 40) }, { 0, 10, 0 })
end)

test("frozen_time_stays_put", function()
    local s = { minutes = 6 * 60 + 15, at = 0, rate = 2000, freeze = true }
    eq({ Clock.at(s, 99999) }, { 6, 15, 0 })
end)

test("setting_a_time_or_freezing_rebases_so_nothing_jumps", function()
    local s = { minutes = 12 * 60, at = 1000, rate = 2000, freeze = false }
    local r = Clock.rebase(s, 1060)
    eq(r.minutes, 12 * 60 + 30)
    eq(r.at, 1060)
    local f = Clock.set(s, 1060, 18, 45)
    eq({ Clock.at(f, 1060) }, { 18, 45, 0 })
end)

test("hours_and_minutes_out_of_range_are_refused", function()
    local s = { minutes = 0, at = 0, rate = 2000, freeze = false }
    eq(Clock.set(s, 0, 24, 0), nil)
    eq(Clock.set(s, 0, 5, 60), nil)
    eq(Clock.set(s, 0, 5.5, 0), nil)
end)
