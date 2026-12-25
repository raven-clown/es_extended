local ran, told, stop, aces = {}, {}, nil, {}

local function boot(list, enabled)
    ran, told, stop = {}, {}, nil
    aces = { block_net_game_event = true, unblock_net_game_event = true }
    Config = { AntiCheat = { Enabled = enabled, Events = { EngineBlock = list } } }
    local function tell(kind)
        return function(_, text, ...) told[#told + 1] = { kind, text:format(...) } end
    end
    Console = { error = tell("error"), warning = tell("warning") }
    GetCurrentResourceName = function() return "raven_core" end
    IsPrincipalAceAllowed = function(who, what) return who == "resource.raven_core" and aces[what:match("^command%.(.+)$")] == true end
    ExecuteCommand = function(line) ran[#ran + 1] = line end
    AddEventHandler = function(name, fn) if name == "onResourceStop" then stop = fn end end
end

local function run()
    load_module("raven_core/server/modules/engineblock.lua")
end

test("an_empty_list_blocks_nothing", function()
    for _, list in ipairs({ {}, false, { KICK_VOTES_EVENT = false } }) do
        boot(list)
        run()
        eq({ #ran, #told, stop }, { 0, 0 })
    end
    boot({ KICK_VOTES_EVENT = true }, false)
    run()
    eq(#ran, 0)
end)

test("listed_events_are_blocked_and_given_back_on_stop", function()
    boot({ KICK_VOTES_EVENT = true, give_pickup_rewards_event = true })
    run()
    eq({ ran, #told }, { { "block_net_game_event GIVE_PICKUP_REWARDS_EVENT", "block_net_game_event KICK_VOTES_EVENT" }, 0 })
    stop("raven_lib")
    eq(#ran, 2)
    stop("raven_core")
    eq({ ran[3], ran[4] }, { "unblock_net_game_event GIVE_PICKUP_REWARDS_EVENT", "unblock_net_game_event KICK_VOTES_EVENT" })
    aces.unblock_net_game_event = nil
    stop("raven_core")
    eq(#ran, 4)
end)

test("wrong_names_and_names_the_game_needs_are_told", function()
    boot({ KICK_VOTE_EVENT = true })
    run()
    eq({ #ran, told[1][1] }, { 0, "error" })
    boot({ WEAPON_DAMAGE_EVENT = true })
    run()
    eq({ #ran, told[1][1] }, { 0, "error" })
    boot({ "KICK_VOTES_EVENT" })
    run()
    eq({ #ran, told }, { 0, { { "error", "Events.EngineBlock takes NAME = true, KICK_VOTES_EVENT is not blocked" } } })
    boot({ ["KICK_VOTES_EVENT; quit"] = true })
    run()
    eq({ #ran, told[1][1] }, { 0, "error" })
    boot({ EXPLOSION_EVENT = true })
    run()
    eq({ #ran, told[1][1] }, { 1, "warning" })
end)

test("without_the_right_the_console_says_which_line_is_missing", function()
    boot({ KICK_VOTES_EVENT = true })
    aces.block_net_game_event = nil
    run()
    eq({ #ran, stop == nil, told[1][2] }, { 0, true, "Events.EngineBlock needs this line in server.cfg: add_ace resource.raven_core command.block_net_game_event allow" })
end)
