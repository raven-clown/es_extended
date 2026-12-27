load_module("raven_ambulance/tests/world.lua")

local function start(change, hooks)
    W.fresh()
    W.hooks = hooks
    W.character("anna", { cash = 5000 })
    W.character("ben", { cash = 5000 })
    W.character("doc", { job = "ambulance", items = { med_kit = 3, med_saline = 2 } })
    W.character("dora", { job = "ambulance" })
    W.character("dan", { job = "ambulance" })
    W.boot(change or function() end)
    W.enter(1, "anna")
end

local function medics()
    W.enter(11, "doc", 500.0)
    W.enter(12, "dora", 600.0)
    W.enter(13, "dan", 700.0)
end

local function fine()
    eq(W.errors, {})
end

test("a death the server can see makes somebody down", function()
    start()
    W.kill(1)
    eq({ W.isDead(1), W.out.isDown(1), W.size(W.downs) }, { true, true, 1 })
    local down = W.out.getDown(1)
    eq({ down.identifier, down.left, down.kind }, { "anna", 180, MedicWait.FEW })
    eq({ (W.event("downed")) }, { 1 })
    eq(W.screen(1).left, 180)
    fine()
end)

test("a game that only says it died changes nothing", function()
    start()
    W.client(1, "esx:onPlayerDeath", {})
    W.seconds(5)
    eq({ W.isDead(1), W.size(W.downs) }, { false, 0 })
end)

test("many reports of one player are looked at once, and the last one still counts", function()
    start(function(config)
        config.Death.scan = 60
    end)
    W.run(500)
    local looks, real = 0, GetEntityHealth
    GetEntityHealth = function(ped)
        looks = looks + 1
        return real(ped)
    end
    for _ = 1, 200 do
        W.client(1, "esx:onPlayerDeath", {})
    end
    W.seconds(8)
    GetEntityHealth = real
    eq({ looks < 40, W.isDead(1) }, { true, false }, "looks " .. looks)
    W.client(1, "esx:onPlayerDeath", {})
    W.run(2800)
    W.kill(1)
    W.seconds(2)
    eq(W.isDead(1), true)
end)

test("a death no game reported is found", function()
    start()
    W.seconds(6)
    W.players[1].health = 0
    W.seconds(8)
    eq(W.isDead(1), true)
    fine()
end)

test("somebody who just joined and has no health yet is not down", function()
    start()
    W.character("late")
    local live = W.enter(2, "late")
    live.health = 0
    W.seconds(20)
    eq(W.isDead(2), false)
end)

test("the time is over and they get up where they are", function()
    start()
    W.kill(1)
    W.players[1].status.hunger = 0
    W.seconds(179)
    eq(W.isDead(1), true)
    W.seconds(10)
    eq({ W.isDead(1), W.players[1].health, W.players[1].status.hunger, W.players[1].coords.x }, { false, 120, 10, 0.0 })
    eq({ W.size(W.downs), W.case().how, W.case().fee, W.case().step }, { 0, MedicWire.END.expired, 0, 0 })
    local id, how = W.event("revived")
    eq({ id, how, (W.event("expired")) }, { 1, "expired", 1 })
    fine()
end)

test("with three medics the time is long, and short again when one leaves", function()
    start()
    medics()
    W.kill(1)
    eq({ W.screen(1).left, W.screen(1).medics }, { 2700, 3 })
    W.seconds(100)
    W.duty(13, false)
    eq({ W.screen(1).left, W.out.getDown(1).kind, W.downs.anna.kind }, { 180, MedicWait.FEW, MedicWait.FEW })
    W.duty(13, true)
    eq(W.out.getDown(1).left, 180)
    fine()
end)

test("the last medic takes the button away and the first one brings it", function()
    start()
    W.kill(1)
    eq(W.screen(1).medics, false)
    W.enter(11, "doc")
    eq(W.screen(1).medics, 1)
    W.enter(12, "dora")
    eq(W.screen(1).medics, 2)
    W.duty(12, false)
    eq(W.screen(1).medics, 1)
    W.duty(11, false)
    eq(W.screen(1).medics, false)
end)

test("leaving and coming back keeps what was left", function()
    start()
    W.kill(1)
    W.seconds(60)
    W.quit(1)
    eq({ W.downs.anna.here, W.size(W.cases) }, { false, 0 })
    W.seconds(5000)
    local live = W.enter(1, "anna")
    live.fresh = true
    W.events["raven_ambulance:hello"](1)
    W.run(2000)
    eq({ W.isDead(1), W.players[1].health }, { true, 0 })
    local left = W.out.getDown(1).left
    eq(left >= 116 and left <= 120, true, "left " .. left)
    fine()
end)

test("away = true lets the time go on", function()
    start(function(config)
        config.Wait.away = true
    end)
    W.kill(1)
    W.seconds(60)
    W.quit(1)
    W.seconds(5000)
    W.enter(1, "anna")
    W.seconds(3)
    eq(W.isDead(1), false)
end)

test("a crash of the whole server keeps the state and most of the time", function()
    start()
    W.kill(1)
    W.seconds(100)
    W.crash()
    W.seconds(600)
    W.enter(1, "anna").fresh = true
    W.run(500)
    local left = W.out.getDown(1).left
    eq({ W.isDead(1), left >= 78 and left <= 112 }, { true, true }, "left " .. left)
    fine()
end)

test("a restart of the resource puts everybody back who still lies there", function()
    start()
    W.kill(1)
    W.seconds(10)
    W.restart(5)
    eq({ W.isDead(1), W.out.isDown(1), (W.event("ready")) }, { true, true, nil })
    fine()
end)

test("a stop of the resource frees the state", function()
    start()
    W.kill(1)
    W.fire("onResourceStop", "raven_ambulance")
    eq(W.isDead(1), false)
end)

test("somebody who was helped while the resource was away stays up", function()
    start()
    W.kill(1)
    W.fire("onResourceStop", "raven_ambulance")
    W.players[1].health = 150
    W.boot()
    eq({ W.isDead(1), W.size(W.downs), W.case().how, W.players[1].health }, { false, 0, MedicWire.END.accepted, 150 })
end)

test("nobody gets up twice, and a case is written once", function()
    start()
    W.kill(1)
    eq({ W.call(W.out.revive, 1) }, { true })
    eq({ W.call(W.out.revive, 1) }, { false, "not_down" })
    W.run(500)
    eq(W.size(W.cases), 1)
end)

test("a hook that takes its time does not let two helpers through", function()
    start(nil, function(hooks)
        hooks.WillRevive = function()
            Wait(300)
            return true
        end
    end)
    W.kill(1)
    local first, second
    CreateThread(function()
        first = { W.out.revive(1) }
    end)
    CreateThread(function()
        second = { W.out.revive(1) }
    end)
    W.run(1000)
    eq({ first, second }, { { true }, { false, "busy" } })
end)

test("a hook can say no, also when the time is over", function()
    start(nil, function(hooks)
        hooks.WillRevive = function(_, how)
            return how == "admin", "Not here"
        end
    end)
    W.kill(1)
    eq({ W.call(W.out.revive, 1) }, { false, "Not here" })
    W.seconds(200)
    eq(W.isDead(1), true)
    eq({ W.call(W.out.revive, 1, { how = "admin" }) }, { true })
end)

test("somebody who gets up without help is laid down again and reported", function()
    start()
    W.kill(1)
    W.players[1].health = 200
    W.seconds(2)
    eq({ W.isDead(1), W.players[1].health, #W.flags }, { true, 0, 0 })
    W.players[1].stubborn, W.players[1].health = true, 200
    W.seconds(10)
    eq({ W.isDead(1), #W.flags, W.flags[1].id }, { true, 1, 1 })
end)

test("others = accept takes the revive of another script", function()
    start(function(config)
        config.Death.others = "accept"
    end)
    W.kill(1)
    W.players[1].health = 200
    W.seconds(2)
    eq({ W.isDead(1), W.players[1].health, W.count("up", 1), W.count("accepted", 1) }, { false, 200, 0, 1 })
end)

test("the death a game reports counts without the scan", function()
    start(function(config)
        config.Death.scan = 0
    end)
    W.kill(1)
    eq(W.isDead(1), true)
end)

test("the killer is who the server sees, not who the game names", function()
    start()
    W.enter(2, "ben")
    W.kill(1, { killedByPlayer = true, killerServerId = 2, deathCause = 5 })
    eq({ W.out.getDown(1).killer, W.out.getDown(1).cause }, { nil, 5 })
    --@ On foot, and by the car they drove
    for _, entity in ipairs({ 1002, 5002 }) do
        W.call(W.out.revive, 1)
        W.events["raven_ambulance:risen"](1)
        W.players[1].hitBy = entity
        W.kill(1)
        eq(W.out.getDown(1).killer, 2)
    end
end)

test("somebody who joins while the tables are not ready is down all the same", function()
    start()
    W.kill(1)
    W.quit(1)
    W.crash()
    W.dead = true
    W.boot()
    W.seconds(2)
    W.enter(1, "anna").fresh = true
    W.dead = nil
    W.seconds(8)
    eq({ W.isDead(1), W.size(W.cases) }, { true, 0 })
end)

test("somebody who died while the resource was away is down after the start", function()
    start()
    W.players[1].health = 0
    W.restart(5)
    W.seconds(1)
    eq({ W.isDead(1), W.size(W.downs) }, { true, 1 })
end)

test("the long time gets shorter for who comes back to a server without medics", function()
    start()
    medics()
    W.kill(1)
    W.quit(1)
    for id = 11, 13 do
        W.duty(id, false)
    end
    W.enter(1, "anna").fresh = true
    W.seconds(1)
    eq({ W.out.getDown(1).left <= 180, W.downs.anna.kind }, { true, MedicWait.FEW })
    fine()
end)

test("a mode that starts while a hook is asked stops giving up and the end of the time", function()
    for _, pressed in ipairs({ true, false }) do
        start(function(config)
            config.GiveUp.after = 0
        end, function(hooks)
            hooks.WillRevive = function()
                Wait(3000)
                return true
            end
        end)
        W.kill(1)
        if pressed then
            CreateThread(function()
                W.events["raven_ambulance:ask"](1, MedicWire.ASK.giveup)
            end)
            W.seconds(1)
        else
            W.seconds(182)
        end
        eq((W.out.setMode(1, { name = "battle" })), true)
        W.seconds(4)
        eq({ W.isDead(1), W.size(W.cases) }, { true, 0 })
    end
end)

test("nobody but the server changes isDead", function()
    start()
    W.kill(1)
    Player(1).state:set("isDead", false, true)
    W.run(50)
    eq(W.isDead(1), true)
    W.enter(2, "ben")
    Player(2).state:set("isDead", true, true)
    W.run(50)
    eq(W.isDead(2), false)
end)

test("a client that gets up late is told again and not taken for dead", function()
    start()
    W.kill(1)
    W.players[1].stubborn = true
    W.call(W.out.revive, 1)
    W.client(1, "esx:onPlayerDeath", {})
    W.seconds(6)
    eq({ W.isDead(1), W.count("up", 1) >= 2 }, { false, true })
    W.players[1].stubborn = nil
    W.seconds(6)
    eq({ W.isDead(1), W.players[1].health }, { false, 200 })
end)

test("a second death right after a revive counts", function()
    start()
    W.kill(1)
    W.call(W.out.revive, 1)
    W.events["raven_ambulance:risen"](1)
    W.kill(1)
    eq(W.isDead(1), true)
    W.run(500)
    eq({ W.size(W.downs), W.size(W.cases) }, { 1, 1 })
    fine()
end)

test("giving up works after its time, costs and wakes them at the nearest hospital", function()
    start()
    medics()
    W.kill(1)
    W.press(1, "giveup")
    eq({ W.isDead(1), W.told(1), #W.flags }, { true, "too_early", 1 })
    W.seconds(180)
    W.press(1, "giveup")
    eq({ W.isDead(1), W.players[1].health, math.floor(W.players[1].coords.x) }, { false, 160, 298 })
    W.run(1000)
    eq({ W.case().how, W.case().fee, #W.bills, W.bills[1].amount, W.bills[1].agency }, { MedicWire.END.giveup, 3000, 1, 3000, "ambulance" })
    fine()
end)

test("the anti-cheat hears of a move before the client does", function()
    start()
    W.kill(1)
    W.call(W.out.revive, 1, { at = vec4(10, 20, 30, 0) })
    local up
    for i, message in ipairs(W.sent) do
        up = message.name == "raven_ambulance:up" and i or up
    end
    eq({ #W.exempt, W.exempt[1].id, W.exempt[1].sent < up, W.players[1].coords.x }, { 1, 1, true, 10.0 })
end)

test("time that somebody was away does not count for giving up", function()
    start()
    medics()
    W.kill(1)
    W.seconds(30)
    W.quit(1)
    W.seconds(1000)
    W.enter(1, "anna").fresh = true
    W.events["raven_ambulance:hello"](1)
    W.run(500)
    W.press(1, "giveup")
    eq({ W.isDead(1), W.told(1) }, { true, "too_early" })
end)

test("without expire somebody has to help", function()
    start(function(config)
        config.Features.expire = false
    end)
    W.kill(1)
    W.seconds(400)
    eq({ W.isDead(1), W.screen(1).expires }, { true, false })
end)

test("without a database people still go down and get up, and the case is written later", function()
    start()
    W.dead = true
    W.kill(1)
    eq(W.isDead(1), true)
    W.call(W.out.revive, 1)
    eq({ W.isDead(1), W.size(W.cases) }, { false, 0 })
    W.dead = nil
    W.seconds(12)
    eq({ W.size(W.downs), W.size(W.cases) }, { 0, 1 })
    fine()
end)

test("a crash at any step of dying and getting up leaves one truth", function()
    start()
    local from = W.steps
    W.kill(1)
    W.run(500)
    W.call(W.out.revive, 1)
    W.run(500)
    local steps = W.steps - from
    for at = 1, steps do
        start()
        W.crashAt = W.steps + at
        W.kill(1)
        W.run(500)
        if not W.down then
            W.call(W.out.revive, 1)
            W.run(500)
        end
        W.crash()
        local live = W.enter(1, "anna")
        live.fresh = true
        W.run(1000)
        eq(W.size(W.downs) + W.size(W.cases) <= 1, true, "step " .. at)
        eq(W.isDead(1), W.size(W.downs) == 1, "step " .. at)
        fine()
    end
end)
