local now, netHandlers, handlers, removed, exported, flags, bagHandlers
local realPrint = print
local invoking, health, peds, entities

local function vec(x, y, z)
    return { x = x, y = y or 0.0, z = z or 0.0 }
end

local function boot(secure, extra)
    now, netHandlers, handlers, removed, exported, flags, bagHandlers = 1000, {}, {}, {}, {}, {}, {}
    invoking, health, peds, entities = nil, {}, {}, {}
    Config = {
        Accounts = {},
        RateLimits = {},
        Functions = { Server = {} },
        AntiCheat = { SecureEvents = secure, Movement = { DeadHealth = 0 } },
    }
    for k, v in pairs(extra or {}) do
        Config[k] = v
    end
    Core = {}
    ESX = { Players = {} }
    GetGameTimer = function() return now end
    SetTimeout = function() end
    AddEventHandler = function(name, fn)
        handlers[name] = handlers[name] or {}
        handlers[name][#handlers[name] + 1] = fn
    end
    RegisterNetEvent = function(name, fn)
        local handle = { name = name, fn = fn }
        netHandlers[name] = handle
        return handle
    end
    RemoveEventHandler = function(handle)
        removed[#removed + 1] = handle
        if netHandlers[handle.name] == handle then
            netHandlers[handle.name] = nil
        end
    end
    AddStateBagChangeHandler = function(key, _, fn)
        bagHandlers[key] = fn
    end
    GetPlayerFromStateBagName = function(bag)
        return tonumber(bag:match("^player:(%d+)$")) or 0
    end
    GetInvokingResource = function() return invoking end
    GetCurrentResourceName = function() return "raven_core" end
    GetPlayerName = function(id) return "p" .. id end
    GetPlayerPed = function(id) return peds[id] or 0 end
    GetEntityHealth = function(ped) return health[ped] or 200 end
    GetEntityCoords = function(entity) return entities[entity] end
    DoesEntityExist = function(entity) return entities[entity] ~= nil end
    NetworkGetEntityFromNetworkId = function(netId) return netId + 5000 end
    TriggerClientEvent = function() end
    TriggerEvent = function() end
    exports = setmetatable({}, { __call = function(_, name, fn) exported[name] = fn end })
    load_module("raven_core/server/modules/guard.lua")
    Core.Flag = function(playerId, reason, detail, action)
        flags[#flags + 1] = { id = playerId, reason = reason, detail = detail, action = action }
    end
    load_module("raven_core/server/modules/secure.lua")
end

local function join(id, job, group)
    ESX.Players[id] = { source = id, job = job or { name = "unemployed", grade = 0 }, group = group or "user", inventory = {}, metadata = {} }
    peds[id] = id * 10
    entities[id * 10] = vec(0.0)
end

local function send(name, playerId, ...)
    source = playerId
    local handle = netHandlers[name]
    return handle and handle.fn(...)
end

local function stop(resource)
    for _, fn in ipairs(handlers.onResourceStop or {}) do
        fn(resource)
    end
end

local function recorder()
    local calls = {}
    return calls, function(...)
        calls[#calls + 1] = { ... }
    end
end

test("a_secured_event_runs_the_handler_with_the_player_id_first", function()
    boot()
    join(7)
    local calls, fn = recorder()
    invoking = "myshop"
    eq(exported.secureEvent("myshop:buy", {}, fn), true)
    send("myshop:buy", 7, "bread", 2)
    eq(calls, { { 7, "bread", 2 } })
    eq(#flags, 0)
end)

test("the_handler_may_also_sit_in_the_options", function()
    boot()
    join(7)
    local calls, fn = recorder()
    eq(exported.secureEvent("myshop:buy", { handler = fn }), true)
    send("myshop:buy", 7)
    eq(#calls, 1)
end)

test("bad_names_and_handlers_are_refused", function()
    boot()
    local _, fn = recorder()
    eq({ exported.secureEvent("", {}, fn) }, { false, "name" })
    eq({ exported.secureEvent(42, {}, fn) }, { false, "name" })
    eq({ exported.secureEvent(string.rep("a", 200), {}, fn) }, { false, "name" })
    eq({ exported.secureEvent("myshop:buy", {}, nil) }, { false, "handler" })
    eq({ exported.secureEvent("myshop:buy", { action = "explode" }, fn) }, { false, "action" })
    eq({ exported.secureEvent("myshop:buy", { action = { rate = "explode" } }, fn) }, { false, "action" })
    eq({ exported.secureEvent("myshop:buy", "nope", fn) }, { false, "options" })
end)

test("core_event_names_are_refused", function()
    boot()
    local _, fn = recorder()
    eq({ exported.secureEvent("esx:giveInventoryItem", {}, fn) }, { false, "reserved" })
    eq({ exported.secureEvent("raven_core:anything", {}, fn) }, { false, "reserved" })
    eq({ exported.secureEvent("es_extended:anything", {}, fn) }, { false, "reserved" })
    eq({ exported.secureEvent("__cfx_internal:x", {}, fn) }, { false, "reserved" })
    eq({ exported.secureEvent("txAdmin:events:serverShuttingDown", {}, fn) }, { false, "reserved" })
    eq(netHandlers["txAdmin:events:serverShuttingDown"], nil)
    eq(netHandlers["esx:giveInventoryItem"], nil)
end)

test("another_resource_cannot_take_a_name_but_the_owner_can_replace_it", function()
    boot()
    join(7)
    local first, fnA = recorder()
    local second, fnB = recorder()
    invoking = "resA"
    eq(exported.secureEvent("shared:event", {}, fnA), true)
    invoking = "resB"
    eq({ exported.secureEvent("shared:event", {}, fnB) }, { false, "taken" })
    invoking = "resA"
    eq(exported.secureEvent("shared:event", {}, fnB), true)
    eq(#removed, 1, "the old handler is removed")
    send("shared:event", 7)
    eq({ #first, #second }, { 0, 1 })
end)

test("stopping_the_owner_removes_its_events_and_nothing_else", function()
    boot()
    join(7)
    local calls, fn = recorder()
    invoking = "resA"
    exported.secureEvent("resA:one", {}, fn)
    exported.secureEvent("resA:two", {}, fn)
    invoking = "resB"
    exported.secureEvent("resB:one", {}, fn)
    stop("resC")
    eq(#removed, 0)
    stop("resA")
    eq(#removed, 2)
    eq(netHandlers["resA:one"], nil)
    eq(netHandlers["resA:two"], nil)
    send("resB:one", 7)
    eq(#calls, 1)
    invoking = "resB"
    eq(exported.secureEvent("resA:one", {}, fn), true, "the name is free again")
end)

test("rate_state_is_fresh_after_the_owner_stops", function()
    boot()
    join(7)
    local calls, fn = recorder()
    invoking = "resA"
    exported.secureEvent("x:go", { rate = { burst = 1, refill = 60000 } }, fn)
    send("x:go", 7)
    send("x:go", 7)
    eq(#calls, 1)
    stop("resA")
    invoking = "resB"
    exported.secureEvent("x:go", { rate = { burst = 1, refill = 60000 } }, fn)
    send("x:go", 7)
    eq(#calls, 2)
end)

test("only_the_owner_removes_an_event", function()
    boot()
    local _, fn = recorder()
    invoking = "resA"
    exported.secureEvent("resA:one", {}, fn)
    invoking = "resB"
    eq(exported.removeSecureEvent("resA:one"), false)
    invoking = "resA"
    eq(exported.removeSecureEvent("resA:one"), true)
    eq(netHandlers["resA:one"], nil)
    eq(exported.removeSecureEvent("resA:one"), false)
end)

test("esx_secure_event_labels_the_calling_resource", function()
    boot()
    local _, fn = recorder()
    invoking = "resA"
    eq(ESX.SecureEvent("resA:esx", {}, fn), true)
    stop("resA")
    eq(netHandlers["resA:esx"], nil)
end)

test("esx_secure_event_can_be_switched_off", function()
    boot(nil, { Functions = { Server = { SecureEvent = false } } })
    eq(ESX.SecureEvent, nil)
    eq(type(exported.secureEvent), "function")
end)

test("server_side_triggers_and_bad_sources_are_ignored", function()
    boot()
    local calls, fn = recorder()
    exported.secureEvent("x:go", { loaded = false }, fn)
    send("x:go", "")
    send("x:go", 0)
    send("x:go", nil)
    eq(#calls, 0)
    eq(#flags, 0)
end)

test("rate_limit_uses_burst_and_refill", function()
    boot()
    join(7)
    local calls, fn = recorder()
    exported.secureEvent("x:go", { rate = { burst = 2, refill = 1000 } }, fn)
    send("x:go", 7)
    send("x:go", 7)
    send("x:go", 7)
    eq(#calls, 2)
    eq(flags[1].reason, "secureEvent")
    eq(flags[1].detail, "x:go rate")
    eq(flags[1].action, "log")
    now = now + 1000
    send("x:go", 7)
    eq(#calls, 3)
    join(8)
    send("x:go", 8)
    eq(#calls, 4, "each player has an own bucket")
end)

test("rate_limit_falls_back_to_the_config_and_can_be_turned_off", function()
    boot({ Rate = { Burst = 1, Refill = 5000 } })
    join(7)
    local calls, fn = recorder()
    exported.secureEvent("x:go", {}, fn)
    exported.secureEvent("x:free", { rate = false }, fn)
    send("x:go", 7)
    send("x:go", 7)
    eq(#calls, 1)
    for _ = 1, 50 do
        send("x:free", 7)
    end
    eq(#calls, 51)
end)

test("payload_argument_count_is_limited", function()
    boot()
    join(7)
    local calls, fn = recorder()
    exported.secureEvent("x:go", { payload = { args = 2 } }, fn)
    send("x:go", 7, 1, 2)
    send("x:go", 7, 1, 2, 3)
    eq(#calls, 1)
    eq(flags[1].detail, "x:go payload arguments")
end)

test("payload_strings_are_limited_in_arguments_values_and_keys", function()
    boot()
    join(7)
    local calls, fn = recorder()
    exported.secureEvent("x:go", { rate = false, payload = { string = 8 } }, fn)
    send("x:go", 7, "12345678")
    send("x:go", 7, "123456789")
    send("x:go", 7, { "123456789" })
    send("x:go", 7, { ["123456789"] = 1 })
    eq(#calls, 1)
    eq(#flags, 3)
    eq(flags[1].detail, "x:go payload size")
end)

test("payload_table_depth_and_entries_are_limited", function()
    boot()
    join(7)
    local calls, fn = recorder()
    exported.secureEvent("x:go", { rate = false, payload = { depth = 2, entries = 5 } }, fn)
    send("x:go", 7, { a = { 1, 2 } })
    send("x:go", 7, { a = { b = { 1 } } })
    send("x:go", 7, { 1, 2, 3, 4, 5, 6 })
    send("x:go", 7, { 1, 2, 3 }, { 4, 5, 6 })
    eq(#calls, 1)
end)

test("payload_defaults_come_from_the_config_and_can_be_turned_off", function()
    boot({ Payload = { Args = 1, String = 4, Depth = 1, Entries = 2 } })
    join(7)
    local calls, fn = recorder()
    exported.secureEvent("x:go", { rate = false }, fn)
    exported.secureEvent("x:free", { rate = false, payload = false }, fn)
    send("x:go", 7, "abcd")
    send("x:go", 7, "abcde")
    send("x:go", 7, 1, 2)
    send("x:go", 7, { { 1 } })
    eq(#calls, 1)
    send("x:free", 7, string.rep("a", 5000), { { { { 1 } } } }, 3, 4, 5, 6, 7, 8, 9, 10)
    eq(#calls, 2)
end)

test("plain_values_pass_the_default_payload_check", function()
    boot()
    join(7)
    local calls, fn = recorder()
    exported.secureEvent("x:go", {}, fn)
    send("x:go", 7, 1, 2.5, true, nil, "name", { x = 1.0, y = 2.0, z = 3.0 })
    eq(#calls, 1)
    eq(select("#", table.unpack(calls[1], 1, 7)), 7)
end)

test("the_player_must_be_loaded_unless_turned_off", function()
    boot()
    local calls, fn = recorder()
    exported.secureEvent("x:go", {}, fn)
    exported.secureEvent("x:any", { loaded = false }, fn)
    send("x:go", 7)
    eq(#calls, 0)
    eq(#flags, 0, "not loaded is ignored by default")
    send("x:any", 7)
    eq(#calls, 1)
end)

test("the_player_must_be_alive_unless_turned_off", function()
    boot()
    join(7)
    local calls, fn = recorder()
    exported.secureEvent("x:go", {}, fn)
    exported.secureEvent("x:dead", { alive = false }, fn)
    health[70] = 0
    send("x:go", 7)
    eq(#calls, 0)
    send("x:dead", 7)
    eq(#calls, 1)
    health[70] = 150
    send("x:go", 7)
    eq(#calls, 2)
end)

test("a_player_frozen_by_staff_is_refused", function()
    boot()
    join(7)
    local calls, fn = recorder()
    exported.secureEvent("x:go", {}, fn)
    exported.secureEvent("x:cold", { notFrozen = false }, fn)
    Core.SetFrozen(7, true)
    send("x:go", 7)
    eq(#calls, 0)
    send("x:cold", 7)
    eq(#calls, 1)
    Core.SetFrozen(7, false)
    send("x:go", 7)
    eq(#calls, 2)
end)

test("player_state_bags_never_change_a_freeze", function()
    boot()
    join(7)
    local calls, fn = recorder()
    exported.secureEvent("x:go", {}, fn)
    eq(next(bagHandlers), nil, "no state bag handler is registered")
    invoking = "raven_admin"
    exported.setFrozen(7, true)
    send("x:go", 7)
    eq(#calls, 0)
end)

test("each_resource_lifts_only_its_own_freeze", function()
    boot()
    join(7)
    local calls, fn = recorder()
    exported.secureEvent("x:go", {}, fn)
    invoking = "raven_admin"
    exported.setFrozen(7, true)
    Core.SetFrozen(7, true)
    Core.SetFrozen(7, false)
    send("x:go", 7)
    eq(#calls, 0, "the panel freeze still holds")
    invoking = "otherResource"
    exported.setFrozen(7, false)
    send("x:go", 7)
    eq(#calls, 0, "another resource can not lift it")
    stop("raven_admin")
    send("x:go", 7)
    eq(#calls, 0, "a restart of the freezing resource opens no window")
    invoking = "raven_admin"
    exported.setFrozen(7, false)
    send("x:go", 7)
    eq(#calls, 1)
end)

test("a_freeze_ends_when_the_player_leaves", function()
    boot()
    join(7)
    local calls, fn = recorder()
    exported.secureEvent("x:go", {}, fn)
    exported.setFrozen(7, true)
    for _, handler in ipairs(handlers.playerDropped or {}) do
        source = 7
        handler()
    end
    send("x:go", 7)
    eq(#calls, 1, "a new player on the same id is not frozen")
end)

test("distance_to_fixed_coords_is_checked_on_the_server", function()
    boot()
    join(7)
    local calls, fn = recorder()
    exported.secureEvent("x:go", { distance = { coords = vec(10.0), max = 5.0 } }, fn)
    exported.secureEvent("x:many", { distance = { coords = { vec(100.0), vec(3.0) }, max = 5.0 } }, fn)
    send("x:go", 7)
    eq(#calls, 0)
    eq(flags[1].detail, "x:go distance")
    entities[70] = vec(8.0)
    send("x:go", 7)
    eq(#calls, 1)
    entities[70] = vec(0.0)
    send("x:many", 7)
    eq(#calls, 2)
end)

test("distance_to_an_entity_named_by_an_argument", function()
    boot()
    join(7)
    local calls, fn = recorder()
    exported.secureEvent("x:go", { distance = { netId = 2, max = 3.0 } }, fn)
    entities[5001] = vec(2.0)
    entities[5002] = vec(20.0)
    send("x:go", 7, "a", 1)
    send("x:go", 7, "a", 2)
    send("x:go", 7, "a", 3)
    send("x:go", 7, "a", "x")
    eq(#calls, 1)
    eq(calls[1], { 7, "a", 1 })
end)

test("a_player_without_a_ped_fails_the_distance_check", function()
    boot()
    join(7)
    peds[7] = nil
    local calls, fn = recorder()
    exported.secureEvent("x:go", { distance = { coords = vec(0.0), max = 5.0 } }, fn)
    send("x:go", 7)
    eq(#calls, 0)
end)

test("bad_distance_options_are_refused", function()
    boot()
    local _, fn = recorder()
    eq({ exported.secureEvent("x:go", { distance = { max = 5.0 } }, fn) }, { false, "distance" })
    eq({ exported.secureEvent("x:go", { distance = { coords = vec(0.0) } }, fn) }, { false, "distance" })
    eq({ exported.secureEvent("x:go", { distance = { netId = 0, max = 2 } }, fn) }, { false, "distance" })
end)

test("job_grade_and_group_use_the_core_requirement_format", function()
    boot()
    join(1, { name = "police", grade = 3 })
    join(2, { name = "police", grade = 1 })
    join(3, { name = "ambulance", grade = 4 })
    join(4, nil, "admin")
    local calls, fn = recorder()
    exported.secureEvent("x:cop", { rate = false, require = { jobs = { police = 2 } } }, fn)
    exported.secureEvent("x:staff", { rate = false, require = { groups = { admin = true } } }, fn)
    send("x:cop", 1)
    send("x:cop", 2)
    send("x:cop", 3)
    eq(#calls, 1)
    eq(calls[1][1], 1)
    send("x:staff", 4)
    send("x:staff", 1)
    eq(#calls, 2)
    eq(flags[1].detail, "x:cop require grade")
end)

test("one_action_for_every_check_or_one_per_check", function()
    boot()
    join(7)
    local _, fn = recorder()
    exported.secureEvent("x:kick", { action = "kick", rate = { burst = 1, refill = 60000 } }, fn)
    exported.secureEvent("x:mixed", { action = { payload = "ban" }, rate = { burst = 1, refill = 60000 }, payload = { args = 1 } }, fn)
    send("x:kick", 7)
    send("x:kick", 7)
    eq(flags[1].action, "kick")
    send("x:mixed", 7, 1, 2)
    eq(flags[2].action, "ban")
    send("x:mixed", 7)
    send("x:mixed", 7)
    eq(flags[3].action, "log", "rate keeps its default")
end)

test("ignore_raises_no_flag_and_config_actions_are_the_defaults", function()
    boot({ Actions = { rate = "ignore", loaded = "kick" } })
    local calls, fn = recorder()
    exported.secureEvent("x:go", { rate = { burst = 1, refill = 60000 } }, fn)
    send("x:go", 7)
    eq(flags[1].action, "kick")
    join(7)
    send("x:go", 7)
    send("x:go", 7)
    eq(#flags, 1)
    eq(#calls, 0, "the first call spent the token before the loaded check")
end)

test("a_failed_check_never_runs_the_handler", function()
    boot()
    join(7)
    local calls, fn = recorder()
    exported.secureEvent("x:go", { require = { jobs = { police = 0 } }, distance = { coords = vec(0.0), max = 1.0 } }, fn)
    send("x:go", 7)
    eq(#calls, 0)
end)

test("event_names_need_a_resource_and_an_action", function()
    boot()
    local _, fn = recorder()
    for _, name in ipairs({ "onResourceStop", "playerDropped", "buy", "a:", ":b" }) do
        eq({ exported.secureEvent(name, {}, fn) }, { false, "name" }, name)
        eq(netHandlers[name], nil, name)
    end
end)

test("a_handler_must_be_callable", function()
    boot()
    join(7)
    eq({ exported.secureEvent("x:go", {}, {}) }, { false, "handler" })
    eq({ exported.secureEvent("x:go", {}, setmetatable({}, {})) }, { false, "handler" })
    eq({ exported.secureEvent("x:go", { handler = 5 }) }, { false, "handler" })
    local calls = 0
    local reference = setmetatable({ __cfx_functionReference = "ref" }, { __call = function() calls = calls + 1 end })
    eq(exported.secureEvent("x:go", {}, reference), true)
    send("x:go", 7)
    eq(calls, 1, "a function reference from another resource is accepted")
end)

test("a_network_id_that_is_not_a_whole_number_fails_the_distance_check", function()
    boot()
    join(7)
    local calls, fn = recorder()
    NetworkGetEntityFromNetworkId = function(netId)
        if math.type(netId) ~= "integer" then
            error("number has no integer representation")
        end
        return netId + 5000
    end
    exported.secureEvent("x:go", { rate = false, distance = { netId = 1, max = 3.0 }, action = { distance = "kick" } }, fn)
    entities[5001] = vec(1.0)
    for _, bad in ipairs({ 1.5, 0 / 0, 1 / 0, -1 / 0, -1, 0, 1 << 40, 2.0 ^ 70 }) do
        send("x:go", 7, bad)
    end
    eq(#calls, 0)
    eq(flags[1].detail, "x:go distance")
    eq(flags[1].action, "kick", "the action still runs")
    send("x:go", 7, 1.0)
    send("x:go", 7, 1)
    eq(#calls, 2, "a whole number sent as a float is fine")
end)

test("each_event_and_check_has_its_own_log_cooldown", function()
    local realFlag
    boot()
    load_module("raven_core/server/modules/guard.lua")
    load_module("raven_core/server/modules/secure.lua")
    realFlag = Core.Flag
    local logged = {}
    TriggerEvent = function(name, playerId, reason, detail)
        if name == "esx:playerFlagged" then
            logged[#logged + 1] = detail
        end
    end
    print = function() end
    join(7)
    local _, fn = recorder()
    exported.secureEvent("x:a", { rate = false, payload = { args = 0 }, distance = { coords = vec(100.0), max = 1.0 } }, fn)
    exported.secureEvent("x:b", { rate = false, distance = { coords = vec(100.0), max = 1.0 } }, fn)
    send("x:a", 7)
    send("x:b", 7)
    send("x:a", 7)
    send("x:a", 7, 1)
    print = realPrint
    eq(logged, { "x:a distance", "x:b distance", "x:a payload arguments" })
    eq(type(realFlag), "function")
end)

test("kick_and_ban_act_once_per_player_and_event_until_they_leave", function()
    boot()
    join(7)
    join(8)
    local _, fn = recorder()
    exported.secureEvent("x:kick", { rate = { burst = 1, refill = 600000 }, payload = { args = 0 }, action = { rate = "kick", payload = "ban" } }, fn)
    exported.secureEvent("x:other", { rate = { burst = 1, refill = 600000 }, action = "ban" }, fn)
    for _ = 1, 5 do
        send("x:kick", 7)
    end
    eq(#flags, 1)
    eq(flags[1].action, "kick")
    send("x:other", 7)
    send("x:other", 7)
    send("x:other", 7)
    eq(#flags, 2, "another event acts on its own")
    send("x:kick", 8)
    send("x:kick", 8)
    eq(#flags, 3, "another player acts on its own")
    send("x:kick", 7, 1)
    eq(#flags, 3, "a second check of the same event does not act again")
    for _, handler in ipairs(handlers.playerDropped or {}) do
        source = 7
        handler()
    end
    send("x:kick", 7)
    send("x:kick", 7)
    eq(#flags, 4, "acts again for a new session")
end)

test("log_and_ignore_actions_are_not_limited_to_once", function()
    boot()
    join(7)
    local _, fn = recorder()
    exported.secureEvent("x:go", { rate = { burst = 1, refill = 600000 } }, fn)
    send("x:go", 7)
    send("x:go", 7)
    send("x:go", 7)
    eq(#flags, 2, "Core.Flag holds the log cooldown itself")
end)
