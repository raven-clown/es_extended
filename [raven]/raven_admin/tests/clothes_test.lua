local runs, opened, result, roles, here, errors, can

local ROLES <const> = {
    owner = { label = "Owner", rank = 100, all = true },
    admin = { label = "Admin", rank = 60, perms = { "panel", "clothes", "clothes.copy" } },
    mod = { label = "Moderator", rank = 40, perms = { "panel", "clothes" } },
    bare = { label = "Bare", rank = 30, perms = { "clothes" } },
}

local function boot()
    runs, opened, result, errors = true, {}, true, {}
    roles = { [1] = "owner", [2] = "admin", [3] = "mod", [4] = "bare", [6] = "admin" }
    here = { ["license:05"] = 5, ["license:01"] = 1 }
    exports = setmetatable({}, { __call = function(_, name, fn) if name == "can" then can = fn end end })
    Console = { error = function(...) errors[#errors + 1] = { ... } end }
    Config = { Clothes = {
        running = function() return runs end,
        open = function(playerId, target)
            opened[#opened + 1] = { playerId, target or false }
            if result == "error" then error("gone") end
            return result
        end,
    } }
    load_module("raven_admin/shared/perms.lua")
    local built = AdminPerms.build(ROLES)
    AdminActions = {}
    AdminStaff = {
        roleOf = function(id) return roles[id] end,
        can = function(role, perm) return AdminPerms.can(built, role, perm) end,
        outranks = function(actor, target) return AdminPerms.outranks(built, actor, target) end,
    }
    AdminCore = {
        fail = function(why) return { ok = false, error = why } end,
        reach = function(ctx, license, self)
            if license == ctx.license and not self then return nil, nil, "self" end
            if license == "license:01" then return nil, nil, "rank" end
            return license, here[license]
        end,
    }
    load_module("raven_admin/server/actions/clothes.lua")
end

local function press(role, license)
    return AdminActions.clothes.run({ src = 2, role = role, license = "license:02" }, { license = license })
end

test("the menu opens alone or on a player", function()
    boot()
    eq({ AdminActions.clothes.perm, press("mod").ok, press("admin", "license:05").ok }, { "clothes", true, true })
    eq(opened, { { 2, false }, { 2, 5 } })
end)

test("looking at a player needs the right, a lower rank and somebody who is here", function()
    boot()
    eq({ press("mod", "license:05").error, press("admin", "license:01").error, press("admin", "license:09").error }, { "denied", "rank", "offline" })
    eq(opened, {})
end)

test("a menu that does not run, refuses or breaks says so", function()
    boot()
    result = false
    eq(press("admin").error, "clothes")
    result = "error"
    eq({ press("admin").error, #errors }, { "clothes", 1 })
    runs = false
    eq({ press("admin").error, AdminCore.clothes(), #opened }, { "clothes_off", false, 2 })
    Config.Clothes = nil
    eq({ AdminCore.clothes(), press("admin").error }, { false, "clothes_off" })
end)

test("other scripts can ask for a right and for the rank of somebody", function()
    boot()
    eq({ can(1, "clothes.give"), can(2, "clothes.copy"), can(2, "clothes.give"), can(5, "clothes") }, { true, true, false, false })
    eq({ can(2, "clothes", 5), can(2, "clothes", 3), can(2, "clothes", 6), can(2, "clothes", 1), can(2, "clothes", 2) }, { true, true, false, false, true })
    eq(can(4, "clothes"), false, "no panel, no rights")
    eq({ can(0, "clothes"), can(nil, "clothes"), can(1), can(1, "clothes", "x"), can(1, "clothes", 0), can("1", "clothes") }, { false, false, false, false, false, true })
end)
