local Perms = load_module("[core]/raven_admin/server/lib/perms.lua")

local ROLES = Perms.build({
    owner = { rank = 100, all = true },
    head = { rank = 80, perms = { "panel", "ban", "ban.permanent", "unban", "staff.manage", "kick" } },
    admin = { rank = 60, perms = { "panel", "ban", "kick", "warn" } },
    helper = { rank = 20, perms = { "panel", "warn" } },
    broken = { perms = { "panel" } },
})

test("roles_grant_only_their_permissions", function()
    eq(Perms.can(ROLES, "owner", "anything"), true)
    eq(Perms.can(ROLES, "admin", "ban"), true)
    eq(Perms.can(ROLES, "admin", "ban.permanent"), false)
    eq(Perms.can(ROLES, "helper", "kick"), false)
    eq(Perms.can(ROLES, nil, "panel"), false)
    eq(Perms.can(ROLES, "ghost", "panel"), false)
end)

test("a_role_without_a_rank_counts_as_zero", function()
    eq(Perms.rank(ROLES, "broken"), 0)
    eq(Perms.rank(ROLES, nil), 0)
    eq(Perms.rank(ROLES, "head"), 80)
end)

test("staff_act_only_on_people_ranked_below_them", function()
    eq(Perms.outranks(ROLES, "admin", nil), true)
    eq(Perms.outranks(ROLES, "admin", "helper"), true)
    eq(Perms.outranks(ROLES, "admin", "admin"), false)
    eq(Perms.outranks(ROLES, "admin", "head"), false)
    eq(Perms.outranks(ROLES, "owner", "head"), true)
    eq(Perms.outranks(ROLES, "owner", "owner"), false)
end)

test("staff_give_only_roles_below_their_own", function()
    eq(Perms.canAssign(ROLES, "head", "admin"), true)
    eq(Perms.canAssign(ROLES, "head", "head"), false)
    eq(Perms.canAssign(ROLES, "head", "owner"), false)
    eq(Perms.canAssign(ROLES, "owner", "head"), true)
    eq(Perms.canAssign(ROLES, "owner", "owner"), false)
    eq(Perms.canAssign(ROLES, "head", "ghost"), false)
    eq(Perms.canAssign(ROLES, "head", nil), true)
end)

test("list_for_the_ui_is_sorted_by_rank", function()
    local list = Perms.list(ROLES)
    eq(list[1].name, "owner")
    eq(list[2].name, "head")
    eq(list[#list].name, "broken")
    eq(list[3].perms, { "ban", "kick", "panel", "warn" })
end)
