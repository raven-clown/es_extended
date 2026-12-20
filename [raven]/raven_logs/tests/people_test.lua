local inserts, queries = {}, {}
local xPlayer = { identifier = "char1:aaa", name = "Somchai Jaidee" }
local clock = 0
function GetGameTimer() return clock end

function GetResourceState() return "started" end
function GetPlayerName(src) return src == 7 and "somchai" or nil end
function GetPlayerIdentifierByType(_, kind) return kind == "license" and "license:abc" or nil end
function GetPlayerRoutingBucket() return 0 end
function GetPlayerPed() return 0 end
function GetPlayerEndpoint() return "1.2.3.4:30120" end
exports = { raven_core = { getSharedObject = function() return { GetPlayerFromId = function() return xPlayer end } end } }
Store = { ready = function() return true end }
Config = {}
MySQL = {
    insert = function(sql, params) inserts[#inserts + 1] = { sql = sql, params = params } end,
    query = {
        await = function(sql, params)
            queries[#queries + 1] = { sql = sql, params = params }
            if sql:find("raven_logs_chars", 1, true) and params[1] == "Old Name" then
                return { { identifier = "char1:aaa" } }
            end
            return {}
        end,
    },
}

function AddEventHandler() end
load_module("raven_logs/config/config.database.lua")
load_module("raven_logs/config/functions/config.framework.server.lua")
load_module("raven_logs/shared/domain/text.lua")
load_module("raven_logs/server/people.lua")

test("switching_character_drops_the_old_link", function()
    People.snapshot(7)
    eq(People.resolve("char1:aaa").src, 7)
    People.loaded(7, "char2:aaa", nil)
    local old = People.resolve("char1:aaa")
    eq(old.src, nil)
    eq(old.identifier, "char1:aaa")
    local now = People.resolve("char2:aaa")
    eq(now.src, 7)
    eq(now.char, nil)
    People.loaded(7, "char2:aaa", "Mali Rakdee")
    eq(People.resolve("char2:aaa").char, "Mali Rakdee")
end)

test("every_character_is_kept_under_its_license", function()
    inserts = {}
    People.loaded(7, "char2:aaa", "Mali Rakdee")
    local chars
    for _, i in ipairs(inserts) do
        if i.sql:find("raven_logs_chars", 1, true) then chars = i.params end
    end
    eq(chars[1], "char2:aaa")
    eq(chars[2], "license:abc")
    eq(chars[3], "Mali Rakdee")
end)

test("old_character_name_still_finds_its_identifier", function()
    local _, identifiers = People.find("Old Name")
    local found = false
    for _, id in ipairs(identifiers) do
        if id == "char1:aaa" then found = true end
    end
    eq(found, true)
end)

test("a_player_who_just_left_is_still_identified", function()
    People.snapshot(7)
    local online = GetPlayerName
    People.forget(7)
    GetPlayerName = function() return nil end
    local gone = People.resolve(7)
    eq(gone.license, "license:abc")
    eq(gone.name, "somchai")
    clock = clock + 120000
    eq(People.resolve(7), { src = 7 })
    GetPlayerName = online
end)

test("an_unknown_player_keeps_at_least_the_server_id", function()
    eq(People.resolve(99), { src = 99 })
    eq(People.resolve(0), nil)
end)

test("a_lookup_while_leaving_does_not_bring_the_player_back", function()
    People.snapshot(7)
    People.forget(7)
    eq(People.resolve(7).name, "somchai")
    clock = clock + 120000
    eq(People.resolve("license:abc"), { license = "license:abc" })
end)

test("a_table_from_the_caller_keeps_its_position_after_they_leave", function()
    local snap = People.snapshot(7)
    People.forget(7)
    local out = People.resolve({ src = 7, license = snap.license, coords = { x = 1, y = 2, z = 3 } })
    eq(out.coords.x, 1)
    eq(out.name, "somchai")
    local other = People.resolve({ src = 7, license = "license:other" })
    eq(other.name, nil)
    clock = clock + 120000
end)

test("source_alone_still_names_someone_who_just_left", function()
    People.snapshot(7)
    People.forget(7)
    local out = People.resolve({ source = 7 })
    eq(out.name, "somchai")
    eq(out.license, "license:abc")
    eq(out.src, 7)
    clock = clock + 120000
end)

test("where_they_left_is_kept", function()
    local ped, coords, heading = GetPlayerPed, GetEntityCoords, GetEntityHeading
    GetPlayerPed = function() return 1 end
    GetEntityCoords = function() return { x = 10.5, y = 2, z = 3 } end
    GetEntityHeading = function() return 90 end
    People.snapshot(7)
    People.forget(7)
    local out = People.resolve(7)
    eq(out.coords.x, 10.5)
    eq(out.bucket, 0)
    GetPlayerPed, GetEntityCoords, GetEntityHeading = ped, coords, heading
    clock = clock + 120000
end)
