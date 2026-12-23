Config = { Bans = { TokenMatch = 2, Ip = false, Permanent = "never", Message = "Banned #{id}" }, LogCategory = "admin", FrameworkLog = function() end }
local now = 1000
os.time = function() return now end
Wait = function() end
local thread
CreateThread = function(fn) thread = fn end
local handlers = {}
AddEventHandler = function(name, fn) handlers[name] = fn end
GetResourceState = function() return "missing" end
local dropped = {}
DropPlayer = function(src, why) dropped[#dropped + 1] = { src = src, why = why } end
GetPlayerName = function() return "x" end
local licenseOf = { [7] = "license:aa", [8] = "license:bb", [9] = "license:cc" }
GetPlayerIdentifierByType = function(src) return licenseOf[src] end

AdminIds, AdminSql = {}, {}
AdminStore = { ready = true }
local online = {}
AdminPlayers = { src = function(license) return online[license] end }
AdminStaff = {}

load_module("raven_admin/server/bans.lua")
local Bans = AdminBans

local results = {}
Bans.check = function(src)
    local r = results[src]
    if r == "error" then
        error("database down")
    end
    return r
end

test("players_let_in_without_a_ban_check_are_checked_later_and_dropped_if_banned", function()
    Bans.remember(7)
    Bans.remember(8)
    eq(type(thread), "function")
    online["license:aa"], online["license:bb"] = 107, 108
    results[107] = { id = 5, reason = "cheat" }
    results[108] = nil
    Bans.recheck()
    eq(#dropped, 1)
    eq(dropped[1].src, "107")
    eq(dropped[1].why, "Banned #5")
    eq(Bans.pending(), 0)
end)

test("a_check_that_fails_again_stays_on_the_list", function()
    dropped = {}
    Bans.remember(9)
    online["license:cc"] = 109
    results[109] = "error"
    Bans.recheck()
    eq(Bans.pending(), 1)
    results[109] = nil
    Bans.recheck()
    eq(Bans.pending(), 0)
    eq(#dropped, 0)
end)

test("nothing_is_checked_while_the_database_is_not_ready", function()
    Bans.remember(7)
    AdminStore.ready = false
    Bans.recheck()
    eq(Bans.pending(), 1)
    AdminStore.ready = true
end)

--@ What a player who joins is told, false when they come in
local function join(src)
    local told = "nothing"
    source = src
    handlers.playerConnecting("x", nil, {
        defer = function() end,
        update = function() end,
        done = function(text) told = text or false end,
    })
    return told
end

test("without_the_database_a_player_comes_in_or_is_turned_away_as_the_config_says", function()
    local before = Bans.pending()
    AdminStore.ready = false
    eq({ join(8), Bans.pending() }, { false, before + 1 })
    Config.Bans.LetIn, Config.Bans.Closed = false, "later"
    eq({ join(9), Bans.pending() }, { "later", before + 1 })
    AdminStore.ready = true
    results[9] = "error"
    eq(join(9), "later")
    results[9] = nil
    eq(join(9), false)
    Config.Bans.LetIn = true
    Bans.recheck()
end)

test("someone_who_never_joined_or_left_is_forgotten_after_five_minutes", function()
    Bans.remember(7)
    online["license:aa"] = nil
    Bans.recheck()
    eq(Bans.pending(), 1)
    now = now + 301
    Bans.recheck()
    eq(Bans.pending(), 0)
end)
