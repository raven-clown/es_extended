local handlers, sent, threads = {}, {}, {}

local function player(id)
    return {
        source = id, playerId = id, identifier = "char1:" .. id, name = "P" .. id, spawned = false, lastPosition = "{}",
        job = { name = "unemployed", grade = 0 }, group = "user", metadata = {},
        getAccounts = function() return { money = id } end,
        getInventory = function() return {} end,
        getLoadout = function() return {} end,
        getPlayTime = function() return 5 end,
    }
end

local function load()
    handlers, sent, threads = {}, {}, {}
    Config = { Database = { QuickSave = { Enabled = false } } }
    Core, ESX = {}, { Players = {} }
    Console = setmetatable({}, { __index = function() return function() end end })
    json = { encode = function(value) return type(value) == "table" and tostring(value.money or "") or tostring(value) end }
    promise = { new = function() return { resolve = function() end } end }
    GetConvarInt = function() return 1 end
    GetGameTimer = function() return 0 end
    GetPlayerPed = function() return 0 end
    GetCurrentResourceName = function() return "raven_core" end
    SetTimeout = function() end
    Wait = function() end
    CreateThread = function(fn) threads[#threads + 1] = fn end
    Citizen = { CreateThreadNow = function(fn) coroutine.wrap(fn)() end, Await = function() end }
    AddEventHandler = function(name, fn) handlers[name] = fn end
    exports = function() end
    TriggerEvent = function() end
    MySQL = { prepare = { await = function(_, parameters) sent[#sent + 1] = parameters[9] coroutine.yield() return 1 end } }
    load_module("raven_core/server/modules/save.lua")
end

test("everyone_is_saved_when_the_core_stops_not_only_the_first_batch", function()
    load()
    for id = 1, 60 do
        ESX.Players[id] = player(id)
    end
    handlers.onResourceStop("raven_logs")
    eq(#sent, 0)
    handlers.onResourceStop("raven_core")
    eq(#sent, 60)
end)

test("a_save_that_is_still_running_does_not_keep_the_last_one_back", function()
    load()
    for id = 1, 30 do
        ESX.Players[id] = player(id)
    end
    Core.SavePlayers(nil, true)
    eq(#sent, 0)
    handlers.onResourceStop("raven_core")
    eq(#sent, 30)
end)

--@ Quick saves on, every save goes through, time stands where the test puts it
local function quick()
    local now, waits = 0, {}
    handlers, sent, threads = {}, {}, {}
    load()
    Config = { Database = { QuickSave = { Enabled = true, Delay = 5 } } }
    GetGameTimer = function() return now end
    MySQL.prepare.await = function(_, parameters) sent[#sent + 1] = parameters[9] return 1 end
    CreateThread = function(fn) waits[#waits + 1] = fn end
    load_module("raven_core/server/modules/save.lua")
    local loop = coroutine.create(waits[1])
    CreateThread = function(fn) fn() end
    Wait = function() if coroutine.running() == loop then coroutine.yield() end end
    coroutine.resume(loop)
    return function(at)
        now = at
        assert(coroutine.resume(loop))
    end
end

test("two_players_who_moved_something_are_saved_at_the_same_time", function()
    local pass = quick()
    for id = 1, 3 do
        ESX.Players[id] = player(id)
    end
    Core.MarkPlayerDirty(1)
    pass(4000)
    Core.MarkPlayerDirty(2)
    Core.MarkPlayerDirty(3)
    Core.SaveTogether(1, 2)
    pass(5000)
    table.sort(sent)
    eq(table.concat(sent, " "), "char1:1 char1:2")
    pass(9000)
    eq(#sent, 3)
end)

test("a_forced_save_takes_the_other_one_along_and_only_once", function()
    quick()
    for id = 1, 3 do
        ESX.Players[id] = player(id)
        Core.MarkPlayerDirty(id)
    end
    Core.SaveTogether(1, 2)
    Core.SaveTogether(2, 3)
    Core.SavePlayer(ESX.Players[3], nil, true)
    table.sort(sent)
    eq(table.concat(sent, " "), "char1:1 char1:2 char1:3")
    Core.SavePlayer(ESX.Players[1], nil, true)
    eq(#sent, 4)
end)

test("somebody_who_left_or_was_saved_already_is_not_saved_again", function()
    quick()
    ESX.Players[1], ESX.Players[2] = player(1), player(2)
    Core.SaveTogether(1, 2)
    Core.SaveTogether(1, 1)
    Core.SaveTogether(1, 77)
    Core.SavePlayer(ESX.Players[1], nil, true)
    eq(#sent, 1)
    Core.MarkPlayerDirty(1)
    Core.MarkPlayerDirty(2)
    Core.SaveTogether(1, 2)
    ESX.Players[2] = nil
    Core.SavePlayer(ESX.Players[1], nil, true)
    eq(#sent, 2)
end)

test("a_long_chain_of_gives_is_not_one_big_write", function()
    local pass = quick()
    for id = 1, 1000 do
        ESX.Players[id] = player(id)
        Core.MarkPlayerDirty(id)
    end
    for id = 1, 999 do
        Core.SaveTogether(id, id + 1)
    end
    pass(5000)
    eq(#sent >= 100 and #sent < 120, true)
    for _ = 1, 10 do
        pass(5000)
    end
    eq(#sent, 1000)
end)

test("an_error_of_the_other_one_is_not_told_as_an_error_of_the_first", function()
    quick()
    local errors, answers = {}, {}
    Console = setmetatable({ each = function(_, _, _, identifier) errors[#errors + 1] = identifier end }, { __index = function() return function() end end })
    for id = 1, 3 do
        ESX.Players[id] = player(id)
        Core.MarkPlayerDirty(id)
    end
    ESX.Players[2].getInventory = function() error("odd", 0) end
    Core.SaveTogether(1, 2)
    Core.SavePlayer(ESX.Players[1], function(ok) answers[#answers + 1] = ok end, true)
    eq({ answers, errors, sent }, { { true }, { "char1:2" }, { "char1:1" } })
    Core.SaveTogether(1, 2)
    Core.SaveTogether(2, 3)
    local done = 0
    Core.SavePlayers(function() done = done + 1 end, true)
    eq({ done, #sent }, { 1, 3 })
end)

test("one_player_who_can_not_be_saved_does_not_stop_the_others", function()
    local pass = quick()
    for id = 1, 2 do
        ESX.Players[id] = player(id)
        Core.MarkPlayerDirty(id)
    end
    ESX.Players[1].getInventory = function() error("odd", 0) end
    pass(5000)
    eq(sent, { "char1:2" })
end)

test("when_everybody_is_saved_those_who_belong_together_go_in_the_same_batch", function()
    quick()
    for id = 1, 200 do
        ESX.Players[id] = player(id)
        Core.MarkPlayerDirty(id)
    end
    for id = 1, 100 do
        Core.SaveTogether(id, id + 100)
    end
    Core.SavePlayers(nil, true)
    eq(#sent, 25)
    local seen, apart = {}, 0
    for _, identifier in ipairs(sent) do
        seen[tonumber(identifier:match("%d+$"))] = true
    end
    for id = 1, 100 do
        apart = apart + ((seen[id] or false) ~= (seen[id + 100] or false) and 1 or 0)
    end
    eq(apart <= 1, true)
end)

--@ A player who stands under the map, and what is written down as their place
local function under()
    load()
    local now, p = 1000, player(1)
    local place
    p.spawned = true
    p.getCoords = function() return { x = 90.0, y = 90.0, z = 25.0, heading = 0.0 } end
    GetGameTimer = function() return now end
    GetPlayerPed = function() return 7 end
    DoesEntityExist = function() return true end
    GetEntityHealth, GetPedArmour = function() return 180 end, function() return 5 end
    json.encode = function(value)
        return type(value) == "table" and value.x and ("%.0f %.0f %.0f %.0f"):format(value.x, value.y, value.z, value.heading) or ""
    end
    MySQL.prepare.await = function(_, parameters) place = parameters[5] return 1 end
    CreateThread = function(fn) fn() end
    ESX.Players[1] = p
    return p, function(at)
        now = at or now
        place = nil
        Core.SavePlayer(p, nil, true)
        return place
    end
end

test("a_kept_position_is_saved_instead_of_where_the_player_is", function()
    local p, save = under()
    eq(save(), "90 90 25 0")
    eq(Core.KeepPosition(1, { x = 5.0, y = 6.0, z = 30.0, w = 180.0 }, 20000), true)
    eq(save(), "5 6 30 180")
    eq({ p.metadata.health, p.metadata.armor, p.lastPosition }, { 180, 5, "5 6 30 180" }, "only the place is kept")
    eq(Core.KeepPosition(1), true)
    eq(save(), "90 90 25 0")
    eq(Core.KeepPosition(1, { x = 5.0, y = 6.0, z = 30.0, heading = 90.0 }, 20000), true)
    eq(save(20999), "5 6 30 90")
    eq(save(21000), "90 90 25 0", "nobody renewed it")
end)

test("a_kept_position_stays_for_the_last_save_of_a_player_who_leaves", function()
    local p, save = under()
    Core.KeepPosition(1, { x = 5.0, y = 6.0, z = 30.0, heading = 90.0 }, 20000)
    p.dropping = true
    eq(Core.KeepPosition(1), false)
    eq(save(), "5 6 30 90")
    GetPlayerPed = function() return 0 end
    eq(save(), "5 6 30 90", "also without a ped")
    GetPlayerPed = function() return 7 end
    eq(save(90000), "5 6 30 90", "a save that is tried again")
end)

test("a_kept_position_that_ran_out_before_the_player_left_is_not_used", function()
    local p, save = under()
    Core.KeepPosition(1, { x = 5.0, y = 6.0, z = 30.0, heading = 90.0 }, 20000)
    p.dropping = true
    eq(save(21000), "90 90 25 0")
end)

test("a_kept_position_may_be_a_vector", function()
    local _, save = under()
    local plain = type
    local function vector(kind, fields)
        return setmetatable({}, { kind = kind, __index = function(_, key)
            return fields[key] or error("no field " .. key)
        end })
    end
    type = function(value)
        local meta = plain(value) == "table" and getmetatable(value)
        return meta and meta.kind or plain(value)
    end
    local ok, err = pcall(function()
        eq(Core.KeepPosition(1, vector("vector4", { x = 5.0, y = 6.0, z = 30.0, w = 180.0 }), 20000), true)
        eq(save(), "5 6 30 180")
        eq(Core.KeepPosition(1, vector("vector3", { x = 7.0, y = 8.0, z = 9.0 }), 20000), true)
        eq(save(), "7 8 9 0")
    end)
    type = plain
    eq({ ok, err }, { true })
end)

test("a_kept_position_has_to_be_a_place_and_a_time", function()
    local _, save = under()
    for _, bad in ipairs({ 5, "x", {}, { x = 1.0, y = 2.0 }, { x = 0 / 0, y = 1.0, z = 1.0 }, { x = 1.0, y = math.huge, z = 1.0 } }) do
        eq(Core.KeepPosition(1, bad, 20000), false)
    end
    for _, ms in ipairs({ -1, 0, 0 / 0, "x" }) do
        eq(Core.KeepPosition(1, { x = 1.0, y = 2.0, z = 3.0 }, ms), false)
    end
    eq({ Core.KeepPosition(9, { x = 1.0, y = 2.0, z = 3.0 }, 20000), Core.KeepPosition(nil) }, { false, false })
    eq(save(), "90 90 25 0")
end)

test("an_item_the_server_did_not_know_is_added_to_those_in_the_bag", function()
    load()
    local p, saved = player(1), nil
    p.getInventory = function() return { can__0_2 = 1, bread = 2 } end
    p.unknownItems = { can__0_2 = 3, ghost = 1 }
    json.encode = function(value)
        if type(value) == "table" and value.bread then saved = value end
        return ""
    end
    ESX.Players[1] = p
    handlers.onResourceStop("raven_core")
    eq(saved, { can__0_2 = 4, bread = 2, ghost = 1 })
end)
