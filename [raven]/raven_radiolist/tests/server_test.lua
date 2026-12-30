local kit = load_module("raven_radiolist/tests/kit.lua")
local fire, tick, join, ask, sneak, told, ready = kit.fire, kit.tick, kit.join, kit.ask, kit.sneak, kit.told, kit.ready
local world

local function boot(change, ...)
    world = kit.boot(function(config)
        world = kit.world
        if change then change(config) end
    end, ...)
end

test("radiolist server: players on one channel get each other's names and tags", function()
    boot()
    eq(world.key, "radioChannel")
    eq(world.loaded[1], 6)
    ready(1, 2)
    join(1, 7)
    join(2, 7)
    world.asked = 0
    local sent = tick()
    eq(#sent, 2)
    eq(sent[1][1], "raven_radiolist:list")
    eq(sent[1][3], 7)
    eq(table.concat(sent[1][4], ","), "1,3,Ann,2,0,Bob")
    eq(world.asked, 1)
    eq(#tick(), 0)
    eq(#world.logs, 2)
    eq(world.logs[1].category, "radio")
    eq(world.exported.getChannel(1), 7)
    eq(#world.exported.getMembers(7), 2)
end)

test("radiolist server: a channel only in the state gets no list", function()
    boot()
    ready(1, 2)
    join(1, 7)
    tick()
    world.state[2] = 7
    world.changed("player:2")
    eq(#tick(), 0)
    eq(#world.said, 1)
    eq(world.exported.getChannel(2), 0)
    world.changed("player:2")
    tick()
    eq(#world.said, 1)
end)

test("radiolist server: a wrong state does not take a player out of the channel they are on", function()
    boot()
    ready(1, 2)
    join(1, 7)
    join(2, 7)
    tick()
    world.state[2] = 0
    world.changed("player:2")
    eq(#tick(), 0)
    eq(world.exported.getChannel(2), 7)
end)

test("radiolist server: nothing goes to a client that did not ask", function()
    boot()
    join(1, 7)
    eq(#tick(), 0)
    ready(1)
    eq(tick()[1][1], "raven_radiolist:list")
    ready(1)
    eq(#tick(), 0)
end)

test("radiolist server: leaving, dropping and the hook", function()
    boot()
    ready(1, 2, 3)
    for id = 1, 3 do join(id, 7) end
    tick()
    join(1, 0)
    world.voice[2] = nil
    fire("playerDropped", 2)
    world.players[2] = nil
    local sent = tick()
    eq(#sent, 2)
    eq(sent[1][1], "raven_radiolist:change")
    eq(sent[1][2], 3)
    eq(table.concat(sent[1][4], ","), "1,2")
    eq(sent[2][1], "raven_radiolist:off")
    eq(sent[2][2], 1)
    eq(#world.moves, 5)
    eq(world.moves[4][1], 2)
    eq(world.moves[4][3], 7)
end)

test("radiolist server: a new job or duty changes the tag for everyone", function()
    boot()
    ready(1, 2)
    join(1, 7)
    join(2, 7)
    tick()
    world.players[1].onDuty = false
    fire("esx:setDuty", nil, 1)
    local sent = tick()
    eq(#sent, 2)
    eq(table.concat(sent[1][3], ","), "1,0,Ann")
end)

test("radiolist server: hidden players, players without a list and secret channels", function()
    boot(function(config)
        config.Hidden = { jobs = { "police" } }
        config.NoList = { jobs = { "baker" } }
        config.Channels.list = { { 90, to = 99, names = false } }
    end)
    ready(1, 2, 3)
    for id = 1, 3 do join(id, 7) end
    local sent = tick()
    eq(#sent, 2)
    eq(table.concat({ sent[1][2], sent[2][2] }, ","), "1,3")
    eq(table.concat(sent[1][4], ","), "2,0,Bob,3,1,Cid")
    join(3, 95)
    sent = tick()
    eq(sent[1][1], "raven_radiolist:change")
    eq(sent[2][1], "raven_radiolist:off")
    eq(#sent, 2)
end)

test("radiolist server: the lists go away when the voice resource stops", function()
    boot()
    ready(1)
    join(1, 7)
    tick()
    world.runs = false
    fire("onResourceStop", nil, "pma-voice")
    eq(tick()[1][1], "raven_radiolist:off")
    eq(world.exported.getChannel(1), 0)
end)

test("radiolist server: a voice resource that does not run is not asked for its channels", function()
    boot()
    world.runs, world.asked = false, 0
    for i = 2, #world.threads do
        for _ = 1, 4 do
            if coroutine.status(world.threads[i]) == "suspended" then
                assert(coroutine.resume(world.threads[i]))
            end
        end
    end
    eq(world.asked, 0)
end)

test("radiolist server: a hook that waits does not bring back an old channel", function()
    boot()
    ready(1)
    Config.Hooks.Name = function() if world.slow then coroutine.yield() end return "Ann" end
    world.slow = true
    join(1, 7)
    tick()
    local waiting = world.threads[#world.threads]
    world.slow = false
    join(1, 6)
    eq(tick()[1][3], 6)
    assert(coroutine.resume(waiting))
    eq(#tick(), 0)
    eq(world.exported.getChannel(1), 6)
end)

test("radiolist server: players who are here at a restart, and refresh", function()
    boot(nil, { "1" })
    world.voice[1], world.state[1] = 7, 7
    tick()
    ready(1)
    eq(table.concat(tick()[1][4], ","), "1,3,Ann")
    world.players[1].alias = "Boss"
    eq(world.exported.refresh(1), true)
    eq(world.exported.refresh(9), false)
    eq(table.concat(tick()[1][3], ","), "1,3,Boss")
end)

test("radiolist server: joining from the radio", function()
    boot()
    ready(1, 2)
    ask(2, 7)
    eq(world.joins[1][2], 7)
    eq(world.exported.getChannel(2), 0)
    tick()
    eq(world.exported.getChannel(2), 7)
    eq(told(), "")
    ask(2, 0)
    tick()
    eq(world.exported.getChannel(2), 0)
end)

test("radiolist server: channels that do not exist, and what is no channel", function()
    boot()
    ask(2, 1000)
    eq(told(), "bad_channel")
    ask(2, -1)
    eq(told(), "bad_channel")
    for _, bad in ipairs({ "7", 1.5, {}, true }) do ask(2, bad) end
    eq(#world.joins, 0)
    fire("raven_radiolist:join", 2, 7)
    fire("raven_radiolist:join", 2, 8)
    eq(#world.joins, 1)
end)

test("radiolist server: a restricted channel is closed on both ways", function()
    boot()
    ask(2, 1)
    eq(told(), "restricted")
    eq(#world.joins, 0)
    eq(world.guards[1](2), false)
    eq(world.guards[1](1), true)
    eq(world.guards[7], nil)
    ask(1, 1)
    eq(told(), "")
    eq(world.voice[1], 1)
end)

test("radiolist server: another job takes a player off the channel once", function()
    boot()
    ready(1)
    ask(1, 1)
    tick()
    world.players[1].job = "baker"
    fire("esx:setJob", nil, 1)
    eq(tick()[1][1], "raven_radiolist:off")
    eq(told(), "lost_channel")
    eq(world.voice[1], nil)
    tick()
    eq(told(), "")
    eq(#world.moves, 2)
end)

test("radiolist server: the item", function()
    boot(function(config) config.Item = "radio" end)
    ready(2)
    world.usable.radio(2)
    eq(world.opens[1][1], 2)
    ask(2, 7)
    eq(told(), "no_item")
    world.items[2] = 1
    ask(2, 7)
    tick()
    eq(world.voice[2], 7)
    world.items[2] = 0
    fire("esx:onRemoveInventoryItem", nil, 2, "bread", 0)
    tick()
    eq(world.voice[2], 7)
    fire("esx:onRemoveInventoryItem", nil, 2, "radio", 0)
    tick()
    eq(world.voice[2], nil)
    eq(told(), "lost_item")
end)

test("radiolist server: a script lets a player in, and it ends with the script", function()
    boot()
    ready(2)
    world.invoking = "gang"
    eq(world.exported.allowChannel(2, 1), true)
    eq(world.exported.allowChannel(9, 1), false)
    ask(2, 1)
    tick()
    eq(world.voice[2], 1)
    fire("onResourceStop", nil, "other")
    tick()
    eq(world.voice[2], 1)
    fire("onResourceStop", nil, "gang")
    tick()
    eq(world.voice[2], nil)
    eq(told(), "lost_channel")
    eq(world.exported.setChannel(2, 1), true)
    tick()
    eq(world.exported.getChannel(2), 1)
    eq(world.exported.setChannel(2, 0), true)
    eq(world.voice[2], nil)
    eq(world.exported.setChannel(2, "x"), false)
end)

test("radiolist server: the hook, and a voice resource that does not take the channel", function()
    boot(function(config) config.Hooks.CanJoin = function(_, channel) return channel ~= 7, "Not today" end end)
    ask(2, 7)
    eq(told(), "Not today")
    world.deaf = true
    ask(2, 8)
    eq(told(), "refused")
    world.runs = false
    ask(2, 8)
    eq(told(), "refused")
end)

test("radiolist server: the next character starts without a channel", function()
    boot()
    ready(1)
    ask(1, 1)
    tick()
    fire("esx:playerLogout", nil, 1)
    eq(world.voice[1], nil)
    tick()
    eq(told(), "")
end)

test("radiolist server: the rules are given to the voice resource again after its restart, and taken back", function()
    boot()
    world.guards = {}
    fire("onServerResourceStart", nil, "pma-voice")
    eq(type(world.guards[5]), "function")
    fire("onResourceStop", nil, "raven_radiolist")
    eq(next(world.guards), nil)
end)

test("radiolist server: a player who takes the channel out of their state is still in the list", function()
    boot()
    ready(1, 2)
    ask(2, 7)
    sneak(1, 7, true)
    eq(#tick(), 2)
    eq(world.exported.getChannel(1), 7)
    eq(#world.said, 1)
    sneak(1, 1, true)
    tick()
    eq(world.exported.getChannel(1), 1)
    world.players[1].job = "baker"
    fire("esx:setJob", nil, 1)
    tick()
    eq(world.voice[1], nil)
    eq(told(), "lost_channel")
end)

test("radiolist server: also when a script put them on it", function()
    boot()
    ready(1)
    world.put(1, 1)
    world.state[1] = 0
    world.changed("player:1")
    tick()
    eq(world.exported.getChannel(1), 1)
end)

test("radiolist server: a player on a restricted channel nobody knows of is found", function()
    boot()
    world.voice[1] = 1
    tick()
    eq(world.exported.getChannel(1), 0)
    assert(coroutine.resume(world.threads[3]))
    tick()
    eq(world.exported.getChannel(1), 1)
end)

test("radiolist server: nonsense in the state changes nothing", function()
    boot()
    ready(1)
    ask(1, 1)
    tick()
    world.players[1].job = "baker"
    for _, bad in ipairs({ 0 / 0, math.huge, -1, "x", {}, false, 1.5 }) do
        world.state[1] = bad
        world.changed("player:1")
    end
    tick()
    eq(world.voice[1], nil)
    eq(told(), "lost_channel")
end)

test("radiolist server: the range and the hook count past the radio too", function()
    boot(function(config) config.Hooks.CanJoin = function(_, channel) return channel ~= 7 end end)
    ready(2)
    sneak(2, 123456)
    tick()
    eq(told(), "bad_channel")
    sneak(2, 7)
    tick()
    eq(told(), "restricted")
    eq(world.voice[2], nil)
    sneak(2, 8)
    tick()
    eq({ world.voice[2], told() }, { 8, "" })
    world.put(2, 5000)
    tick()
    eq(world.exported.getChannel(2), 5000)
end)

test("radiolist server: asking for more channels hides none of them", function()
    boot(function(config) config.Hooks.CanJoin = function(_, channel) return channel ~= 7 end end)
    sneak(2, 7)
    fire("pma-voice:setPlayerRadio", 2, 8)
    fire("pma-voice:setPlayerRadio", 2, 0 / 0)
    fire("pma-voice:setPlayerRadio", 2, {})
    tick()
    eq({ world.voice[2], told() }, { nil, "restricted" })
end)

test("radiolist server: a hook that waits still says no when the player asks again and again", function()
    local waiting = {}
    boot(function(config) config.Hooks.CanJoin = function()
        waiting[#waiting + 1] = coroutine.running()
        coroutine.yield()
        return false
    end end)
    sneak(2, 7)
    tick()
    sneak(2, 7)
    tick()
    eq(#waiting, 2)
    assert(coroutine.resume(waiting[1]))
    eq({ world.voice[2], told() }, { nil, "restricted" })
    assert(coroutine.resume(waiting[2]))
    eq(told(), "")
end)

test("radiolist server: the talk key is let go before a player is taken off", function()
    boot()
    ask(1, 1)
    tick()
    eq(#world.released, 0)
    world.players[1].job = "baker"
    fire("esx:setJob", nil, 1)
    tick()
    local last = world.joins[#world.joins]
    eq({ last[2], last[3], world.released[1][1] }, { 0, 1, 1 })
end)

test("radiolist server: what setChannel lets in ends with the channel", function()
    boot()
    eq(world.exported.setChannel(2, 1), true)
    tick()
    eq(world.exported.getChannel(2), 1)
    ask(2, 0)
    ask(2, 1)
    eq(told(), "restricted")
    world.exported.setChannel(2, 1)
    tick()
    sneak(2, 7)
    sneak(2, 1)
    eq(world.voice[2], nil)
    world.invoking = "event"
    world.exported.setChannel(2, 1)
    tick()
    fire("onResourceStop", nil, "event")
    tick()
    eq(world.voice[2], nil)
end)

test("radiolist server: a hook that waits over a logout joins nobody", function()
    boot(function(config) config.Hooks.CanJoin = function() coroutine.yield() return true end end)
    world.now, source = world.now + 1000, 1
    local waiting = coroutine.create(function() fire("raven_radiolist:join", 1, 7) end)
    assert(coroutine.resume(waiting))
    fire("esx:playerLogout", nil, 1)
    assert(coroutine.resume(waiting))
    eq(world.voice[1], nil)
end)

test("radiolist server: without a character nobody stays on a channel", function()
    boot()
    world.players[2].job = nil
    sneak(2, 7)
    tick()
    eq(world.voice[2], nil)
end)

test("radiolist server: after a restart scripts have time to let their players in", function()
    boot(function() world.early = true end)
    world.players[3].job = nil
    world.voice[3], world.state[3] = 7, 7
    world.changed("player:3")
    world.voice[2], world.state[2] = 1, 1
    world.changed("player:2")
    tick()
    eq(world.voice[2], 1)
    world.exported.allowChannel(2, 1)
    world.now = world.now + 3000
    fire("esx:setJob", nil, 2)
    tick()
    eq({ world.voice[2], world.voice[3], told() }, { 1, 7, "" })
    world.now = world.now + 60000
    fire("esx:setJob", nil, 3)
    tick()
    eq(world.voice[3], nil)
    boot(function() world.early = true end, { "2" })
    world.voice[2], world.state[2] = 1, 1
    tick()
    world.now = world.now + 3000
    assert(coroutine.resume(world.threads[3]))
    tick()
    eq(world.voice[2], nil)
end)

test("radiolist server: a restart of the voice resource is no cheat and keeps who was put on a channel", function()
    boot()
    world.exported.setChannel(2, 1)
    tick()
    world.voice = {}
    fire("onResourceStop", nil, "pma-voice")
    fire("onServerResourceStart", nil, "pma-voice")
    tick()
    eq({ #world.said, world.exported.getChannel(2) }, { 0, 0 })
    ask(2, 1)
    eq(told(), "")
    eq(world.voice[2], 1)
end)

test("radiolist server: a refused channel does not cost the one a script put the player on", function()
    boot()
    world.exported.setChannel(2, 1)
    tick()
    ask(2, 3)
    eq(told(), "restricted")
    fire("esx:setJob", nil, 2)
    tick()
    eq({ world.voice[2], told() }, { 1, "" })
end)

test("radiolist server: a hook that brings others along", function()
    boot(function(config) config.Hooks.OnChannel = function(playerId, channel)
        if playerId == 1 and channel then world.exported.setChannel(2, channel) end
    end end)
    ask(1, 1)
    world.voice[3], world.state[3] = 7, 7
    world.changed("player:3")
    for _ = 1, 3 do
        fire("esx:setJob", nil, 2)
        tick()
    end
    eq({ world.exported.getChannel(2), told(), #world.said }, { 1, "", 0 })
end)

test("radiolist server: a script that takes a channel back also ends that it put the player there", function()
    boot()
    ready(2)
    world.invoking = "gang"
    world.exported.allowChannel(2, 1)
    eq(world.exported.setChannel(2, 1), true)
    world.exported.allowChannel(2, 1, false)
    tick()
    eq({ world.voice[2], told() }, { nil, "lost_channel" })
    eq(world.exported.setChannel(2, 1), true)
    world.invoking = "event"
    world.exported.allowChannel(2, 1, false)
    tick()
    eq(world.voice[2], 1)
end)

test("radiolist server: a script that lets a player in counts more than a hook that still waits", function()
    for _, export in ipairs({ "allowChannel", "setChannel" }) do
        local waiting
        boot(function(config) config.Hooks.CanJoin = function()
            waiting = coroutine.running()
            coroutine.yield()
            return false
        end end)
        sneak(2, 7)
        tick()
        world.exported[export](2, 7)
        assert(coroutine.resume(waiting))
        tick()
        eq({ world.voice[2], told() }, { 7, "" })
    end
    local waiting
    boot(function(config) config.Hooks.CanJoin = function() coroutine.yield() return true end end)
    world.now, source = world.now + 1000, 2
    waiting = coroutine.create(function() fire("raven_radiolist:join", 2, 7) end)
    assert(coroutine.resume(waiting))
    world.exported.setChannel(2, 1)
    assert(coroutine.resume(waiting))
    eq(world.voice[2], 1)
end)

test("radiolist server: a logout while the hook waits leaves no trace in the list", function()
    local waiting
    boot(function(config) config.Hooks.CanJoin = function()
        waiting = coroutine.running()
        coroutine.yield()
        return true
    end end)
    sneak(2, 7)
    tick()
    fire("esx:playerLogout", nil, 2)
    assert(coroutine.resume(waiting))
    eq({ world.exported.getChannel(2), #world.logs }, { 0, 0 })
end)

test("radiolist server: numbers below the range are no way out", function()
    boot()
    for _, channel in ipairs({ -5, 1.5, 1e300, -math.huge, math.huge }) do
        sneak(2, channel, true)
        tick()
        eq({ world.voice[2], told() }, { nil, "bad_channel" })
    end
end)

test("radiolist server: a channel nobody is on does not replace the real one", function()
    boot()
    world.put(2, 7)
    world.state[2] = 8
    world.changed("player:2")
    tick()
    eq(world.exported.getChannel(2), 7)
end)

test("radiolist server: a player on an open channel is found after a restart", function()
    boot()
    world.voice[2] = 15
    for _ = 1, 3 do
        assert(coroutine.resume(world.threads[3]))
    end
    tick()
    eq(world.exported.getChannel(2), 15)
end)
