local Duty = load_module("[core]/raven_admin/server/lib/duty.lua")

test("time_on_duty_is_counted_inside_the_window_only", function()
    local rows = {
        { license = "a", started_at = 50, ended_at = 150 },
        { license = "a", started_at = 200, ended_at = 260 },
        { license = "b", started_at = 120, ended_at = nil },
        { license = "c", started_at = 10, ended_at = 90 },
    }
    local out = Duty.totals(rows, 100, 300)
    eq(out.a, 110)
    eq(out.b, 180)
    eq(out.c, nil)
end)

test("a_shift_that_ended_before_it_started_counts_zero", function()
    local out = Duty.totals({ { license = "a", started_at = 200, ended_at = 150 } }, 0, 300)
    eq(out.a, nil)
end)

test("audit_rows_keep_who_did_what_to_whom", function()
    local row = Duty.audit({
        id = 1700000000 * 100000 + 7,
        event = "admin:ban",
        title = "Ban",
        message = "Cheating",
        actor = { name = "Staff", license = "license:s", src = 3, coords = { x = 1 } },
        target = { name = "Bad", char = "Bad Guy", license = "license:b" },
        fields = { { name = "Until", value = "permanent" } },
        shot = "abc.jpg",
    })
    eq(row.time, 1700000000)
    eq(row.event, "ban")
    eq(row.by, { name = "Staff", license = "license:s" })
    eq(row.target, { name = "Bad", char = "Bad Guy", license = "license:b" })
    eq(row.fields[1].value, "permanent")
    eq(row.shot, nil)
end)
