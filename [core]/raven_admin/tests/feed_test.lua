local Feed = load_module("[core]/raven_admin/server/lib/feed.lua")

local function flag(license, reason, detail)
    return { license = license, src = 1, name = "P", reason = reason, detail = detail }
end

test("repeats_of_one_flag_fold_into_one_row_inside_the_window", function()
    local f = Feed.new(10, 60)
    local a = Feed.push(f, flag("l1", "speed", "12 m/s"), 100)
    local b = Feed.push(f, flag("l1", "speed", "15 m/s"), 130)
    eq(a.id, b.id)
    eq(b.count, 2)
    eq(b.detail, "15 m/s")
    eq(b.time, 130)
    eq(b.first, 100)
    eq(#Feed.list(f), 1)
end)

test("a_new_window_or_reason_starts_a_new_row", function()
    local f = Feed.new(10, 60)
    local a = Feed.push(f, flag("l1", "speed"), 100)
    local b = Feed.push(f, flag("l1", "speed"), 200)
    local c = Feed.push(f, flag("l1", "godmode"), 200)
    local d = Feed.push(f, flag("l2", "speed"), 200)
    eq(a.id ~= b.id, true)
    eq(#Feed.list(f), 4)
    eq(Feed.list(f)[1].id, d.id)
    eq(c.count, 1)
end)

test("the_buffer_keeps_only_the_newest", function()
    local f = Feed.new(3, 60)
    for i = 1, 5 do
        Feed.push(f, flag("l" .. i, "speed"), i)
    end
    local list = Feed.list(f)
    eq(#list, 3)
    eq(list[1].license, "l5")
    eq(list[3].license, "l3")
end)

test("evicted_rows_leave_no_fold_entry_behind", function()
    local f = Feed.new(2, 60)
    for i = 1, 6 do
        Feed.push(f, flag("l" .. i, "speed"), i)
    end
    local n = 0
    for _ in pairs(f.open) do
        n = n + 1
    end
    eq(n, 2)
end)

test("rows_can_be_marked_handled", function()
    local f = Feed.new(10, 60)
    local a = Feed.push(f, flag("l1", "speed"), 1)
    eq(Feed.handle(f, a.id, "Staff"), true)
    eq(Feed.list(f)[1].handled, "Staff")
    eq(Feed.handle(f, 999, "Staff"), false)
    local b = Feed.push(f, flag("l1", "speed"), 2)
    eq(b.id ~= a.id, true)
end)
