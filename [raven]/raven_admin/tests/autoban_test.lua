local invoking, created, dropped, logged, roles, online, threads, leave

local function boot(autoBan)
    invoking, created, dropped, logged, roles, threads = "raven_core", {}, {}, {}, {}, {}
    online = { [7] = { "license:aa", "discord:1" }, [8] = { "license:bb" }, [9] = { "license:cc" } }
    Config = { AutoBan = autoBan, LogCategory = "admin" }
    GetInvokingResource = function() return invoking end
    GetPlayerName = function(id) return online[id] and ("p" .. id) or nil end
    GetPlayerIdentifierByType = function(id, kind)
        for _, ident in ipairs(online[id] or {}) do
            if ident:sub(1, #kind + 1) == kind .. ":" then
                return ident
            end
        end
    end
    GetPlayerIdentifiers = function(id) return online[id] or {} end
    CreateThread = function(fn) threads[#threads + 1] = fn end
    DropPlayer = function(id, message) dropped[#dropped + 1] = { id = id, message = message } end
    AdminStore = { ready = true }
    AdminStaff = { roleOfIds = function(list) return roles[list[1]] end }
    AdminBans = {
        create = function(license, reason, seconds, by)
            created[#created + 1] = { license = license, reason = reason, seconds = seconds, by = by }
            return #created, 3, 1
        end,
    }
    AdminCore = {
        log = function(ctx, event, title, message, target)
            logged[#logged + 1] = { by = ctx.name, event = event, title = title, message = message, target = target }
        end,
    }
    leave = {}
    AddEventHandler = function(name, fn)
        if name == "playerDropped" then
            leave[#leave + 1] = fn
        end
    end
    exports = setmetatable({}, { __call = function() end })
    load_module("raven_admin/server/autoban.lua")
end

local function run()
    local list = threads
    threads = {}
    for _, fn in ipairs(list) do
        fn()
    end
end

test("the_core_bans_a_player_for_a_flag", function()
    boot({ Hours = 0, By = "Anticheat" })
    eq(AdminAutoBan.request(7, "explosion", "type 4 spam"), true)
    run()
    eq(#created, 1)
    eq(created[1].license, "license:aa")
    eq(created[1].reason, "Anticheat: explosion (type 4 spam)")
    eq(created[1].seconds, nil, "0 hours is permanent")
    eq(created[1].by.name, "Anticheat")
    eq(created[1].by.license, nil)
    eq(logged[1].event, "autoban")
    eq(#dropped, 0, "the ban itself drops the player")
end)

test("hours_set_the_length", function()
    boot({ Hours = 24 })
    AdminAutoBan.request(7, "explosion")
    run()
    eq(created[1].seconds, 86400)
    eq(created[1].reason, "Anticheat: explosion")
end)

test("only_listed_resources_may_ban", function()
    boot({})
    invoking = "someresource"
    eq({ AdminAutoBan.request(7, "explosion") }, { false, "denied" })
    run()
    eq(#created, 0)
end)

test("switched_off_refuses_so_the_core_kicks", function()
    boot({ Enabled = false })
    eq({ AdminAutoBan.request(7, "explosion") }, { false, "off" })
end)

test("offline_or_bad_players_are_refused", function()
    boot({})
    eq({ AdminAutoBan.request(99, "explosion") }, { false, "offline" })
    eq({ AdminAutoBan.request("x", "explosion") }, { false, "offline" })
    online[10] = { "discord:2" }
    eq({ AdminAutoBan.request(10, "explosion") }, { false, "license" })
end)

test("staff_are_never_banned_by_the_system", function()
    boot({})
    roles["license:aa"] = "moderator"
    eq(AdminAutoBan.request(7, "explosion"), true)
    run()
    eq(#created, 0)
    eq(#dropped, 0)
    eq(logged[1].event, "autoban_skipped")
end)

test("the_console_says_what_became_of_the_ban", function()
    local function told(change)
        boot({ Hours = 24 })
        change()
        local lines, before = {}, Console.cheat
        Console.cheat = function(part, text, ...) lines[#lines + 1] = part .. ": " .. text:format(...) end
        AdminAutoBan.request(7, "explosion")
        run()
        Console.cheat = before
        return lines
    end

    eq(told(function() end), { "bans: p7 (id 7) was banned, 24 hours, ban #1, Anticheat: explosion" })
    eq(told(function() roles["license:aa"] = "moderator" end), { "bans: p7 (id 7) is staff and was not banned, Anticheat: explosion" })
    eq(told(function() AdminStore.ready = false end), { "bans: p7 (id 7) was only kicked, the database is not ready, Anticheat: explosion" })
    eq(told(function() AdminBans.create = function() error("down", 0) end end), { "bans: p7 (id 7) was only kicked, the ban could not be written, Anticheat: explosion: down" })
end)

test("one_ban_per_player_while_it_is_being_written", function()
    boot({})
    AdminAutoBan.request(7, "explosion")
    AdminAutoBan.request(7, "particle")
    run()
    eq(#created, 1)
    AdminAutoBan.request(8, "explosion")
    run()
    eq(#created, 2)
end)

test("a_database_that_is_not_ready_drops_the_player_instead", function()
    boot({ KickMessage = "bye" })
    AdminStore.ready = false
    AdminAutoBan.request(7, "explosion")
    run()
    eq(#created, 0)
    eq(dropped, { { id = "7", message = "bye" } })
end)

test("a_failed_insert_drops_the_player_instead", function()
    boot({ KickMessage = "bye" })
    AdminBans.create = function() return nil end
    AdminAutoBan.request(7, "explosion")
    run()
    eq(dropped, { { id = "7", message = "bye" } })
    eq(logged[1].event, "autoban_failed")
end)

test("long_reasons_are_cut_to_fit_the_column", function()
    boot({})
    AdminAutoBan.request(7, "explosion", string.rep("x", 400))
    run()
    eq(#created[1].reason, 250)
end)

local function drop(src)
    source = src
    for _, fn in ipairs(leave) do
        fn("left")
    end
end

test("staff_are_skipped_once_until_they_leave", function()
    boot({})
    roles["license:aa"] = "moderator"
    AdminAutoBan.request(7, "explosion")
    run()
    eq(AdminAutoBan.request(7, "particle"), true)
    run()
    eq(#logged, 1)
    drop(7)
    AdminAutoBan.request(7, "explosion")
    run()
    eq(#logged, 2)
end)

test("a_ban_is_written_once_until_the_player_leaves", function()
    boot({})
    AdminAutoBan.request(7, "explosion")
    run()
    AdminAutoBan.request(7, "explosion")
    run()
    eq(#created, 1)
    drop(7)
    AdminAutoBan.request(7, "explosion")
    run()
    eq(#created, 2)
end)
