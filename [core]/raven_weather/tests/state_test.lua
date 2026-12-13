load_module("[core]/raven_weather/shared/clock.lua")
local State = load_module("[core]/raven_weather/server/state.lua")
local Cycle = load_module("[core]/raven_weather/server/cycle.lua")

local cfg = {
    Weather = "extrasunny",
    Types = { "EXTRASUNNY", "RAIN", "clouds", "RAIN" },
    Blackout = false,
    Clock = { Hour = 8, Minute = 30, DayStart = 360, NightStart = 1080, DayMs = 5000, NightMs = 1000 },
    Cycle = { Enabled = true },
}

test("types_are_upper_cased_and_deduplicated", function()
    local valid, ordered = State.types(cfg.Types)
    eq(ordered, { "EXTRASUNNY", "RAIN", "CLOUDS" })
    eq(valid.CLOUDS, true)
end)

test("new_state_uses_config_when_nothing_was_saved", function()
    local s = State.new(cfg, nil, 100)
    eq(s.weather, "EXTRASUNNY")
    eq(s.clock, { minutes = 510, at = 100, freeze = false })
    eq(s.blackout, false)
    eq(s.cycle, true)
end)

test("saved_values_win_including_false", function()
    local on = State.new({ Types = cfg.Types, Blackout = true, Clock = { Freeze = true }, Cycle = { Enabled = true } }, { blackout = false, freeze = false, cycle = false, weather = "rain", minutes = 1500 }, 7)
    eq(on.blackout, false)
    eq(on.clock.freeze, false)
    eq(on.cycle, false)
    eq(on.weather, "RAIN")
    eq(on.clock.minutes, 60)
end)

test("unknown_saved_weather_falls_back_to_config", function()
    local s = State.new(cfg, { weather = "LAVA" }, 0)
    eq(s.weather, "EXTRASUNNY")
end)

test("set_weather_reports_real_changes_only", function()
    local s = State.new(cfg, nil, 0)
    local ok, changed = State.setWeather(s, "extrasunny")
    eq({ ok, changed }, { true, false })
    eq(s.seq, 0)
    ok, changed = State.setWeather(s, "rain")
    eq({ ok, changed }, { true, true })
    eq(s.seq, 1)
    eq(State.setWeather(s, "SNOW"), false)
    eq(State.setWeather(s, 5), false)
    eq(s.weather, "RAIN")
end)

test("set_time_and_freeze_rebase_the_clock", function()
    local s = State.new(cfg, nil, 0)
    eq(State.setTime(s, 10, 25, 0), false)
    eq(State.setTime(s, 10, 20, 15), true)
    eq(s.clock, { minutes = 1215, at = 10, freeze = false })
    eq(State.setFreeze(s, 70, true), true)
    eq(s.clock.minutes, 1275)
    eq(s.clock.freeze, true)
    eq(State.setFreeze(s, 80, "yes"), false)
    eq(State.public(s, 9999).hour, 21)
end)

test("payload_carries_everything_a_client_needs", function()
    local s = State.new(cfg, nil, 50)
    State.setBlackout(s, true)
    eq(State.payload(s, 15), {
        weather = "EXTRASUNNY", blackout = true, minutes = 510, at = 50, freeze = false,
        day = 5000, night = 1000, dayStart = 360, nightStart = 1080, blend = 15, seq = 1,
    })
end)

test("saved_snapshot_records_the_running_time", function()
    local s = State.new(cfg, nil, 0)
    local snap = State.saved(s, 60)
    eq(snap.minutes, 522)
    eq(snap.weather, "EXTRASUNNY")
end)

test("toggle_parses_command_arguments", function()
    eq(State.toggle(nil, true), false)
    eq(State.toggle("on", false), true)
    eq(State.toggle("off", true), false)
    eq(State.toggle("maybe", true), nil)
end)

local function fixed(values)
    local i = 0
    return function()
        i = i + 1
        return values[i]
    end
end

test("cycle_pick_follows_weights_in_name_order", function()
    local valid = { CLEAR = true, CLOUDS = true, RAIN = true }
    local entry = { next = { RAIN = 1, CLEAR = 3, CLOUDS = 2 } }
    eq(Cycle.pick("CLEAR", entry, valid, fixed({ 1 })), "CLEAR")
    eq(Cycle.pick("CLEAR", entry, valid, fixed({ 3 })), "CLEAR")
    eq(Cycle.pick("CLEAR", entry, valid, fixed({ 4 })), "CLOUDS")
    eq(Cycle.pick("CLEAR", entry, valid, fixed({ 6 })), "RAIN")
end)

test("cycle_pick_skips_unknown_and_empty_weights", function()
    local valid = { CLEAR = true }
    eq(Cycle.pick("RAIN", { next = { LAVA = 5, CLEAR = 0 } }, valid, fixed({ 1 })), "RAIN")
    eq(Cycle.pick("RAIN", nil, valid, fixed({ 1 })), "RAIN")
end)

test("cycle_seconds_reads_ranges_and_single_values", function()
    eq(Cycle.seconds({ minutes = 3 }, 30, fixed({})), 180)
    eq(Cycle.seconds({ minutes = { 5, 10 } }, 30, function(a, b) return b end), 600)
    eq(Cycle.seconds(nil, 30, fixed({})), 1800)
    eq(Cycle.seconds({ minutes = { 10, 2 } }, 30, fixed({})), 600)
end)
