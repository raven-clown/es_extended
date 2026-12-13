local Group = load_module("[core]/raven_admin/server/lib/group.lua")

test("each_group_action_needs_its_own_permission", function()
    eq(Group.perm("bring"), "teleport")
    eq(Group.perm("back"), "teleport")
    eq(Group.perm("heal"), "heal")
    eq(Group.perm("revive"), "heal")
    eq(Group.perm("freeze"), "freeze")
    eq(Group.perm("unfreeze"), "freeze")
    eq(Group.perm("bucket"), "bucket")
    eq(Group.perm("kill"), nil)
    eq(Group.perm(nil), nil)
end)

test("only_help_actions_reach_the_staff_member_and_higher_ranks", function()
    eq(Group.helps("heal"), true)
    eq(Group.helps("revive"), true)
    eq(Group.helps("bring"), false)
    eq(Group.helps("freeze"), false)
    eq(Group.helps("bucket"), false)
end)

test("a_dimension_is_a_whole_number_in_range", function()
    eq(Group.bucket(0), 0)
    eq(Group.bucket(12), 12)
    eq(Group.bucket("7"), 7)
    eq(Group.bucket(-1), nil)
    eq(Group.bucket(1.5), nil)
    eq(Group.bucket(Group.MAX_BUCKET + 1), nil)
    eq(Group.bucket("x"), nil)
end)

test("brought_players_stand_in_a_ring_around_the_staff_member", function()
    local a = Group.ring(1, 1)
    eq(math.floor(a.x * 100 + 0.5), 150)
    eq(math.floor(a.y * 100 + 0.5), 0)
    local seen = {}
    for i = 1, 12 do
        local p = Group.ring(i, 12)
        local d = math.sqrt(p.x * p.x + p.y * p.y)
        eq(d >= 1.4, true, "not on top of the staff member")
        local key = math.floor(p.x * 10) .. ":" .. math.floor(p.y * 10)
        eq(seen[key], nil, "two players on one spot")
        seen[key] = true
    end
    local far = Group.ring(40, 40)
    eq(math.sqrt(far.x * far.x + far.y * far.y) > 1.5, true)
end)

test("nearby_keeps_players_inside_the_radius_nearest_first", function()
    local rows = Group.near({
        { id = 1, x = 0, y = 0, z = 0 },
        { id = 2, x = 30, y = 0, z = 0 },
        { id = 3, x = 3, y = 4, z = 0 },
        { id = 4, x = 0, y = 0, z = 25 },
    }, { x = 0, y = 0, z = 0 }, 25, 1)
    eq(#rows, 2)
    eq(rows[1].id, 3)
    eq(rows[1].dist, 5)
    eq(rows[2].id, 4)
end)
