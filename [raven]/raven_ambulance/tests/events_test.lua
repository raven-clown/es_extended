load_module("raven_ambulance/tests/world.lua")

local PLUS = 100

local function battle(change)
    local mode = {
        name = "battle", label = "Harbour", style = "battle", lives = 2, ends = 600, team = { 1, 2, 3 }, killer = true, watch = true,
        actions = {
            { id = "back", kind = "respawn", wait = 5, at = vec4(50, 60, 70, 90), health = 80, armour = 25 },
            { id = "help", kind = "help" },
            { id = "vote", kind = "custom", count = { 1, 3 } },
            { id = "go", kind = "leave" },
        },
    }
    if change then
        change(mode)
    end
    return mode
end

local function start(change, hooks)
    W.fresh()
    W.hooks = hooks
    for _, name in ipairs({ "anna", "ben", "cleo" }) do
        W.character(name, { cash = 5000 })
    end
    W.character("doc", { job = "ambulance", items = { i_medkit = 3 } })
    W.boot(change or function() end)
    W.enter(1, "anna")
    W.enter(2, "ben", 40.0)
    W.enter(3, "cleo", 90.0)
    W.invoker = "raven_battleworld"
    W.state.raven_battleworld = "started"
end

local function stamp()
    return select(3, W.screen(1))
end

test("a mode is on the screen, and there is no time to wait for", function()
    start()
    eq({ W.out.setMode(1, battle()) }, { true })
    W.players[1].hitBy = 1002
    W.kill(1, { deathCause = 453432689 })
    local row, mode = W.screen(1)
    eq({ row.expires, row.giveup, row.killer, row.health, row.weapon }, { false, false, "ben", 100, 453432689 })
    eq({ mode.label, mode.style, mode.lives, #mode.actions, mode.ends }, { "Harbour", "battle", 2, 4, 600 })
    W.seconds(400)
    eq(W.isDead(1), true)
end)

test("respawning waits, uses a life and ends with none left", function()
    start()
    W.out.setMode(1, battle())
    W.kill(1)
    W.press(1, PLUS + 1, stamp())
    eq({ W.isDead(1), W.told(1) }, { true, "too_early" })
    W.seconds(5)
    W.press(1, PLUS + 1, stamp())
    eq({ W.isDead(1), W.players[1].health, W.players[1].coords.x, W.last("up", 1)[2], #W.exempt }, { false, 180, 50.0, 25, 1 })
    eq({ W.event("chose") }, { 1, "battle", "back", "respawn" })
    W.seconds(2)
    for round = 1, 2 do
        W.kill(1)
        W.seconds(6)
        W.press(1, PLUS + 1, stamp())
        eq(W.isDead(1), round == 2)
        W.seconds(2)
    end
    eq(W.told(1), "no_lives")
    eq(W.errors, {})
end)

test("pressing long before the time is reported", function()
    start()
    W.out.setMode(1, battle(function(mode)
        mode.actions[1].wait = 60
    end))
    W.kill(1)
    W.press(1, PLUS + 1, stamp())
    eq({ W.isDead(1), #W.flags }, { true, 1 })
end)

test("nobody respawns while they are up, or with a button of an old screen", function()
    start()
    W.out.setMode(1, battle())
    W.press(1, PLUS + 1, 1)
    eq({ W.count("up", 1), W.told(1) }, { 0, "not_now" })
    W.kill(1)
    local old = stamp()
    W.out.setMode(1, battle(function(mode)
        table.remove(mode.actions, 1)
    end))
    W.seconds(6)
    W.press(1, PLUS + 1, old)
    eq(W.isDead(1), true)
    W.press(1, PLUS + 9, stamp())
    W.press(1, PLUS + 1)
    eq(W.isDead(1), true)
end)

test("setting the mode again keeps the lives that were used and the time that ran", function()
    start()
    W.out.setMode(1, battle())
    W.kill(1)
    W.seconds(5)
    W.press(1, PLUS + 1, stamp())
    W.seconds(2)
    W.kill(1)
    W.seconds(5)
    W.out.setMode(1, battle(function(mode)
        mode.actions[3].count = { 2, 3 }
    end))
    local _, mode = W.screen(1)
    eq({ mode.lives, mode.actions[3].count[1] }, { 1, 2 })
    W.press(1, PLUS + 1, stamp())
    eq(W.isDead(1), false)
end)

test("a vote only tells the script", function()
    start()
    W.out.setMode(1, battle())
    W.kill(1)
    W.press(1, PLUS + 3, stamp())
    eq({ W.isDead(1), W.event("chose") }, { true, 1, "battle", "vote", "custom" })
end)

test("the team is asked, not everybody, and not again at once", function()
    start()
    W.enter(11, "doc")
    W.out.setMode(1, battle())
    W.kill(1)
    W.press(1, PLUS + 2, stamp())
    eq({ W.count("call", 2), W.count("call", 3), W.count("call", 11), W.count("call", 1) }, { 1, 1, 0, 0 })
    W.press(1, PLUS + 2, stamp())
    eq({ W.count("call", 2), W.told(1) }, { 1, "call_wait" })
end)

test("a press counts when only the numbers on the screen changed in the meantime", function()
    start()
    W.out.setMode(1, battle())
    W.kill(1)
    local seen = stamp()
    W.out.setMode(1, battle(function(mode)
        mode.actions[3].count = { 2, 3 }
    end))
    W.press(1, PLUS + 3, seen)
    eq({ W.event("chose") }, { 1, "battle", "vote", "custom" })
end)

test("a press does not count when another button is there now, or it costs something else", function()
    for i, change in ipairs({
        function(mode) mode.actions[3], mode.actions[4] = mode.actions[4], mode.actions[3] end,
        function(mode) mode.actions[3].id = "skip" end,
        function(mode) mode.actions[3].fee = 500 end,
        function(mode) mode.name = "final" end,
    }) do
        start()
        W.out.setMode(1, battle())
        W.kill(1)
        local seen = stamp()
        W.out.setMode(1, battle(change))
        W.press(1, PLUS + 3, seen)
        eq({ W.event("chose") }, {}, "number " .. i)
    end
end)

test("the pause of asking for help stays when the screen changes", function()
    start()
    W.out.setMode(1, battle())
    W.kill(1)
    W.press(1, PLUS + 2, stamp())
    W.out.setMode(1, battle(function(mode)
        mode.actions[3].count = { 2, 3 }
    end))
    W.press(1, PLUS + 2, stamp())
    eq({ W.count("call", 2), W.told(1) }, { 1, "call_wait" })
end)

test("help on the key of the respawn calls the team", function()
    start()
    eq(W.out.setMode(1, battle(function(mode)
        mode.actions = { { id = "sos", kind = "help", key = "respawn" }, { id = "go", kind = "leave" } }
    end)), true)
    W.kill(1)
    W.press(1, PLUS + 1, stamp())
    eq({ W.count("call", 2), W.count("call", 3), W.isDead(1) }, { 1, 1, true })
end)

test("leaving ends the mode and wakes them at a hospital", function()
    start()
    W.out.setMode(1, battle())
    W.kill(1)
    W.press(1, PLUS + 4, stamp())
    eq({ W.isDead(1), W.players[1].health, math.floor(W.players[1].coords.x) }, { false, 160, 298 })
    eq({ W.event("chose") }, { 1, "battle", "go", "leave" })
    W.seconds(1)
    eq({ W.case().how, W.case().mode }, { MedicWire.END.leave, "Harbour" })
    W.kill(1)
    eq({ (select(2, W.screen(1))) }, {})
end)

test("the usual buttons do nothing in an event", function()
    start()
    W.enter(11, "doc")
    W.out.setMode(1, battle())
    W.kill(1)
    W.seconds(300)
    W.press(1, "giveup")
    W.press(1, "call")
    W.press(1, "gang")
    eq({ W.isDead(1), W.count("call") }, { true, 0 })
end)

test("call = true lets medics come to an event, treat = false keeps them away", function()
    start()
    W.enter(11, "doc")
    W.out.setMode(1, battle(function(mode)
        mode.call = true
    end))
    W.kill(1)
    W.press(1, "call")
    eq(W.count("call", 11), 1)
    W.out.setMode(1, battle(function(mode)
        mode.treat = false
    end))
    W.treat(11, "revive", 1, 1)
    eq({ W.isDead(1), W.told(11) }, { true, "in_event" })
    W.treat(11, "group")
    eq(W.isDead(1), true)
    eq({ W.out.revive(1, { by = 11, how = "item" }) }, { false, "in_event" })
    eq(W.isDead(1), true)
    eq(W.out.revive(1, { how = "admin" }), true)
    eq(W.isDead(1), false)
end)

test("only the script that set a mode clears it, and it goes when that script stops", function()
    start()
    W.out.setMode(1, battle())
    W.invoker = "somebody_else"
    eq({ W.out.setMode(1, battle()) }, { false, "the player is in a mode of raven_battleworld" })
    eq(W.out.clearMode(1), false)
    W.kill(1)
    W.seconds(200)
    W.fire("onResourceStop", "raven_battleworld")
    eq((select(2, W.screen(1))), nil)
    W.seconds(3)
    eq(W.isDead(1), false)
end)

test("events = false refuses every mode", function()
    start(function(config)
        config.Features.events = false
    end)
    eq((W.out.setMode(1, battle())), false)
end)

test("save and record = false keep an event out of the tables", function()
    start()
    W.out.setMode(1, battle(function(mode)
        mode.save, mode.record = false, false
    end))
    W.kill(1)
    W.seconds(6)
    eq(W.size(W.downs), 0)
    W.press(1, PLUS + 1, stamp())
    W.seconds(1)
    eq({ W.isDead(1), W.size(W.cases) }, { false, 0 })
end)

test("the team sees who still stands", function()
    start()
    W.out.setMode(1, battle())
    W.kill(1)
    W.seconds(3)
    local team = W.last("team", 1)
    eq({ team[1], team[2], team[3], team[4], team[5] }, { 2, 3, 40, { 2, 3 }, { "ben", "cleo" } })
    W.kill(2)
    W.seconds(3)
    team = W.last("team", 1)
    eq({ team[1], team[5] }, { 1, { "cleo" } })
    local n = W.count("team", 1)
    W.seconds(10)
    eq(W.count("team", 1), n)
end)

test("a vote that arrives while a hook is thinking does not lose the press", function()
    start(nil, function(hooks)
        hooks.WillRevive = function()
            Wait(500)
            return true
        end
        hooks.WillCall = function()
            Wait(500)
            return true
        end
    end)
    W.out.setMode(1, battle())
    W.kill(1)
    W.seconds(6)
    W.press(1, PLUS + 2, stamp())
    W.press(1, PLUS + 2, stamp())
    W.press(1, PLUS + 1, stamp())
    W.out.setMode(1, battle(function(mode)
        mode.actions[3].count = { 2, 3 }
    end))
    W.seconds(3)
    eq({ W.isDead(1), W.count("call", 2) }, { false, 1 })
    W.kill(1)
    eq(select(2, W.screen(1)).lives, 1)
end)

test("a button that was turned off while a hook is thinking does nothing", function()
    start(nil, function(hooks)
        hooks.WillRevive = function()
            Wait(500)
            return true
        end
    end)
    W.out.setMode(1, battle())
    W.kill(1)
    W.seconds(6)
    W.press(1, PLUS + 1, stamp())
    W.out.setMode(1, battle(function(mode)
        mode.actions[1].on = false
    end))
    W.seconds(3)
    eq({ W.isDead(1), select(2, W.screen(1)).lives }, { true, 2 })
end)

test("a hook that says no keeps the life", function()
    local allow = false
    start(nil, function(hooks)
        hooks.WillRevive = function()
            return allow, "Wait for the next round"
        end
    end)
    W.out.setMode(1, battle())
    W.kill(1)
    W.seconds(6)
    W.press(1, PLUS + 1, stamp())
    eq({ W.isDead(1), W.told(1) }, { true, "Wait for the next round" })
    allow = true
    W.press(1, PLUS + 1, stamp())
    W.seconds(2)
    W.kill(1)
    eq(select(2, W.screen(1)).lives, 1)
end)
