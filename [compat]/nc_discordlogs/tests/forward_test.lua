local state, sent, routes, builtins, handlers, timers, broken

local function setup()
    state, sent, routes, builtins, handlers, timers, broken = "started", {}, {}, {}, {}, {}, false
    GetResourceState = function() return state end
    GetCurrentResourceName = function() return "nc_discordlogs" end
    GetPlayerName = function(src) return src == 3 and "Somchai" or nil end
    GetPlayerIdentifierByType = function() return "license:abc" end
    AddEventHandler = function(name, fn) handlers[name] = fn end
    SetTimeout = function(_, fn) timers[#timers + 1] = fn end
    exports = {
        raven_logs = {
            log = function(_, input)
                if broken then
                    error(type(broken) == "string" and broken or "bad input")
                end
                sent[#sent + 1] = input
                return #sent
            end,
            route = function(_, name, def)
                routes[#routes + 1] = { name, def.url, #sent }
            end,
            builtin = function(_, event, def)
                builtins[event] = def.category
            end,
        },
    }
    return load_module("nc_discordlogs/forward.lua")
end

local function started()
    state = "started"
    handlers.onResourceStart("raven_logs")
    local due = timers
    timers = {}
    for i = 1, #due do
        due[i]()
    end
end

local WANTED = { routes = { { name = "nc_bank", def = { url = "https://d/1" } } }, builtins = { { event = "join", def = { category = "nc_login" } } } }

test("channels_are_registered_before_the_first_log", function()
    local Forward = setup()
    Forward.wants(WANTED)
    eq(Forward.send({ title = "a", actor = 3 }, 10), 1)
    eq(routes, { { "nc_bank", "https://d/1", 0 } })
    eq(builtins.join, "nc_login")
    eq(sent[1].actor, 3)
    Forward.send({ title = "b" }, 10)
    eq(#routes, 1)
end)

test("logs_wait_while_raven_logs_is_stopped_and_keep_the_player", function()
    local Forward = setup()
    Forward.wants(WANTED)
    state = "stopped"
    eq(Forward.send({ title = "a", actor = 3, target = 9 }, 10), nil)
    eq(#sent, 0)
    started()
    eq(#sent, 1)
    eq(sent[1].actor, { name = "Somchai", license = "license:abc" })
    eq(sent[1].target, nil)
    eq(#routes, 1)
end)

test("channels_are_registered_again_after_raven_logs_restarts", function()
    local Forward = setup()
    Forward.wants(WANTED)
    Forward.send({ title = "a" }, 10)
    handlers.onResourceStop("raven_logs")
    started()
    eq(#routes, 2)
end)

test("waiting_logs_go_first", function()
    local Forward = setup()
    state = "stopped"
    Forward.send({ title = "a" }, 10)
    state = "started"
    Forward.send({ title = "b" }, 10)
    eq({ sent[1].title, sent[2].title }, { "a", "b" })
end)

test("the_oldest_are_dropped_past_the_limit", function()
    local Forward = setup()
    state = "stopped"
    for i = 1, 5 do
        Forward.send({ title = i }, 3)
    end
    started()
    eq(#sent, 3)
    eq(sent[1].title, 3)
end)

test("a_log_raven_logs_cannot_take_does_not_hold_the_rest", function()
    local Forward = setup()
    broken = true
    Forward.send({ title = "bad" }, 10)
    broken = false
    Forward.send({ title = "good" }, 10)
    eq(#sent, 1)
    eq(sent[1].title, "good")
end)

test("a_missing_input_is_ignored", function()
    local Forward = setup()
    eq(Forward.send(nil, 10), nil)
    eq(#sent, 0)
end)

test("a_player_is_limited_per_minute", function()
    local Forward = setup()
    eq(Forward.allow(3, 2, 100), true)
    eq(Forward.allow(3, 2, 101), true)
    eq(Forward.allow(3, 2, 102), false)
    eq(Forward.allow(4, 2, 102), true)
    eq(Forward.allow(3, 2, 161), true)
end)

test("old_names_become_safe_category_names", function()
    local Forward = setup()
    eq(Forward.category("nc_", "bankDeposit"), "nc_bankdeposit")
    eq(Forward.category("nc_", "r5x_economy:pt00"), "nc_r5x_economy_pt00")
    local thai = Forward.category("nc_", "ฝากเงิน")
    eq(thai:match("^nc_%x%x%x%x%x%x%x%x$") ~= nil, true)
    eq(thai ~= Forward.category("nc_", "ถอนเงิน"), true)
    local a = Forward.category("nc_", "undg_itemexpired:changeowner_first")
    local b = Forward.category("nc_", "undg_itemexpired:changeowner_second")
    eq(#a <= 32 and #b <= 32 and a ~= b, true)
end)

test("both_compat_resources_carry_the_same_forwarder", function()
    eq(__read("azael_dc-serverlogs/forward.lua"), __read("nc_discordlogs/forward.lua"))
end)

test("logs_are_kept_when_raven_logs_has_no_export", function()
    local Forward = setup()
    broken = "No such export log in resource raven_logs"
    for i = 1, 5 do
        eq(Forward.send({ title = i }, 10), nil)
    end
    broken = false
    started()
    eq(#sent, 5)
end)

test("a_log_that_waited_says_when_it_happened", function()
    local Forward = setup()
    state = "stopped"
    local fields = { { name = "Item", value = "bread" } }
    Forward.send({ title = "a", fields = fields }, 10)
    started()
    eq(sent[1].fields[1].name, "Item")
    eq(sent[1].fields[2].name, "Happened")
    eq(sent[1].fields[2].value:match("^%d+%-%d+%-%d+ %d+:%d+:%d+ UTC$") ~= nil, true)
    eq(#fields, 1)
end)

test("a_name_from_a_players_game_is_printed_clean_and_only_a_few_times", function()
    local Forward = setup()
    eq(Forward.unlisted(3, "x\n^^11fake"), "x 11fake")
    eq(Forward.unlisted(3, "x\n^^11fake"), nil)
    eq(Forward.unlisted(3, "b"), "b")
    eq(Forward.unlisted(3, "c"), "c")
    eq(Forward.unlisted(3, "d"), nil)
    eq(Forward.unlisted(4, "d"), "d")
end)

test("a_held_log_keeps_fields_given_by_name_or_with_gaps", function()
    local Forward = setup()
    state = "stopped"
    Forward.send({ title = "a", fields = { Item = "bread", Count = 2 } }, 10)
    Forward.send({ title = "b", fields = { nil, { name = "Item", value = "x" } } }, 10)
    started()
    eq({ sent[1].fields[1].name, sent[1].fields[2].name, sent[1].fields[3].name }, { "Count", "Item", "Happened" })
    eq(sent[1].fields[2].value, "bread")
    eq({ sent[2].fields[1].name, sent[2].fields[2].name }, { "Item", "Happened" })
end)

test("a_held_log_with_many_fields_still_says_when", function()
    local Forward = setup()
    state = "stopped"
    local many = {}
    for i = 1, 30 do
        many[i] = { name = "f" .. i, value = i }
    end
    Forward.send({ title = "a", fields = many }, 10)
    started()
    eq(#sent[1].fields, 25)
    eq(sent[1].fields[25].name, "Happened")
end)
