local Clock = load_module("raven_weather/shared/domain/clock.lua")

local flat = Clock.normalize({ DayMs = 2000, NightMs = 2000, DayStart = 360, NightStart = 1080 })
local split = Clock.normalize({ DayMs = 5000, NightMs = 1000, DayStart = 360, NightStart = 1080 })

test("normalize_fills_defaults_and_floors_rates", function()
    eq(Clock.normalize(nil), { day = 2000, night = 2000, dayStart = 360, nightStart = 1200 })
    eq(Clock.normalize({ DayMs = 5, NightMs = 1 }).day, 100)
    eq(Clock.normalize({ DayMs = 5, NightMs = 1 }).night, 100)
    eq(Clock.normalize({ DayStart = 2000 }).dayStart, 360)
end)

test("same_start_for_day_and_night_runs_one_rate", function()
    local r = Clock.normalize({ DayMs = 3000, NightMs = 500, DayStart = 600, NightStart = 600 })
    eq(r.night, 3000)
    eq(Clock.advance(0, 3000 * 1440, r), 0)
    eq(Clock.advance(100, 3000 * 10, r), 110)
end)

test("flat_rate_matches_the_old_single_speed_clock", function()
    local s = { minutes = 12 * 60, at = 1000, freeze = false }
    eq({ Clock.at(s, 1000, flat) }, { 12, 0, 0 })
    eq({ Clock.at(s, 1060, flat) }, { 12, 30, 0 })
    eq({ Clock.at(s, 1001, flat) }, { 12, 0, 30 })
end)

test("day_runs_slower_than_night", function()
    local s = { minutes = 12 * 60, at = 0, freeze = false }
    eq({ Clock.at(s, 60, split) }, { 12, 12, 0 })
    local n = { minutes = 22 * 60, at = 0, freeze = false }
    eq({ Clock.at(n, 60, split) }, { 23, 0, 0 })
end)

test("crossing_from_day_into_night_switches_rate_at_the_boundary", function()
    local s = { minutes = 17 * 60 + 50, at = 0, freeze = false }
    eq({ Clock.at(s, 50, split) }, { 18, 0, 0 })
    eq({ Clock.at(s, 60, split) }, { 18, 10, 0 })
end)

test("crossing_midnight_and_into_day", function()
    local s = { minutes = 23 * 60 + 30, at = 0, freeze = false }
    eq({ Clock.at(s, 30, split) }, { 0, 0, 0 })
    local d = { minutes = 5 * 60 + 50, at = 0, freeze = false }
    eq({ Clock.at(d, 10 + 50, split) }, { 6, 10, 0 })
end)

test("whole_cycles_are_skipped_without_drift", function()
    local cycle = (1080 - 360) * 5000 + (1440 - 720) * 1000
    eq(Clock.advance(500, cycle * 1000, split), 500)
    eq(Clock.advance(500, cycle * 1000 + 5000, split), 501)
end)

test("frozen_clock_stays_put", function()
    local s = { minutes = 6 * 60 + 15, at = 0, freeze = true }
    eq({ Clock.at(s, 99999, split) }, { 6, 15, 0 })
end)

test("rebase_keeps_the_shown_time", function()
    local s = { minutes = 12 * 60, at = 1000, freeze = false }
    local r = Clock.rebase(s, 1060, split)
    eq(r.minutes, 12 * 60 + 12)
    eq(r.at, 1060)
    eq({ Clock.at(r, 1060, split) }, { Clock.at(s, 1060, split) })
end)

test("set_validates_hour_and_minute", function()
    local s = { minutes = 0, at = 0, freeze = false }
    eq(Clock.set(s, 5, 18, 45), { minutes = 18 * 60 + 45, at = 5, freeze = false })
    eq(Clock.set(s, 5, 24, 0), nil)
    eq(Clock.set(s, 5, 10, 60), nil)
    eq(Clock.set(s, 5, 10.5, 0), nil)
    eq(Clock.set(s, 5, "x", 0), nil)
    eq(Clock.set(s, 5, 7).minutes, 420)
end)

test("rate_follows_day_and_night", function()
    eq(Clock.rate(720, split), 5000)
    eq(Clock.rate(1100, split), 1000)
    eq(Clock.rate(100, split), 1000)
    eq(Clock.rate(360, split), 5000)
    eq(Clock.rate(1080, split), 1000)
end)

test("day_window_may_wrap_midnight", function()
    local r = Clock.normalize({ DayMs = 4000, NightMs = 1000, DayStart = 1200, NightStart = 120 })
    eq(Clock.rate(1300, r), 4000)
    eq(Clock.rate(60, r), 4000)
    eq(Clock.rate(600, r), 1000)
end)

test("drift_takes_the_short_way_round", function()
    eq(Clock.drift(10, 1430), 20)
    eq(Clock.drift(1430, 10), -20)
    eq(Clock.drift(600, 590), 10)
end)

test("split_rounds_seconds_into_the_next_minute", function()
    eq({ Clock.split(59.9999) }, { 1, 0, 0 })
    eq({ Clock.split(1439.9999) }, { 0, 0, 0 })
end)
