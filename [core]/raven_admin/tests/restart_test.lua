local Restart = load_module("[core]/raven_admin/server/lib/restart.lua")

test("times_are_parsed_sorted_and_bad_ones_dropped", function()
    eq(Restart.parse({ "18:00", "6:30", "25:00", "x", "06:30", "00:00" }), { 0, 390, 1080 })
end)

test("seconds_until_the_next_time_today_or_tomorrow", function()
    local list = Restart.parse({ "06:00", "18:00" })
    eq(Restart.untilNext(list, { hour = 5, min = 59, sec = 30 }), 30)
    eq(Restart.untilNext(list, { hour = 6, min = 0, sec = 0 }), 12 * 3600)
    eq(Restart.untilNext(list, { hour = 20, min = 0, sec = 0 }), 10 * 3600)
    eq(Restart.untilNext({}, { hour = 1, min = 0, sec = 0 }), nil)
end)

test("one_warning_per_mark_and_skipped_marks_are_not_repeated", function()
    local marks, done = { 30, 15, 5, 1 }, {}
    eq(Restart.warn(40 * 60, marks, done), nil)
    eq(Restart.warn(30 * 60, marks, done), 30)
    eq(Restart.warn(29 * 60, marks, done), nil)
    eq(Restart.warn(4 * 60, marks, done), 5)
    eq(done[15], true)
    eq(Restart.warn(4 * 60 - 1, marks, done), nil)
    eq(Restart.warn(60, marks, done), 1)
end)

test("a_short_manual_restart_warns_once_at_once", function()
    local done = {}
    eq(Restart.warn(180, { 30, 15, 5, 1 }, done), 5)
    eq(Restart.warn(170, { 30, 15, 5, 1 }, done), nil)
end)
