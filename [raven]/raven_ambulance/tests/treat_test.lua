load_module("raven_ambulance/tests/world.lua")

local function start(change, hooks)
    W.fresh()
    W.hooks = hooks
    for _, name in ipairs({ "anna", "ben", "cleo" }) do
        W.character(name, { cash = 5000 })
    end
    W.character("doc", { job = "ambulance", items = { i_medkit = 3, i_saline = 1 } })
    W.character("dora", { job = "ambulance", items = { i_medkit = 3 } })
    W.boot(change or function() end)
    W.enter(1, "anna")
    W.enter(11, "doc", 1.0)
end

local function kits(id)
    return W.players[id or 11].items.i_medkit
end

local function fine()
    eq({ W.errors, W.flags }, { {}, {} })
end

test("a medic brings somebody back: item, bill, case", function()
    start()
    W.kill(1)
    W.treat(11, "revive", 1, 3)
    eq({ W.isDead(1), W.players[1].health, kits() }, { false, 120, 2 })
    local case = W.case()
    eq({ case.how, case.medic, case.place, case.fee, case.step, case.counts }, { MedicWire.END.medic, "doc", "Up north", 2500, 0, true })
    eq({ #W.bills, W.bills[1].to, W.bills[1].amount, W.bills[1].reason, case.bill }, { 1, "anna", 2500, "Up north", 1 })
    eq({ W.told(1), W.told(11) }, { "helped", "done_revive" })
    eq({ select(2, W.event("revived")) }, { "medic", 11, select(4, W.event("revived")) })
    fine()
end)

test("it takes its time, and nothing is used before that", function()
    start()
    W.kill(1)
    W.treat(11, "revive", 1, 1, 4)
    eq({ W.isDead(1), kits(), W.last("work", 11)[2] }, { true, 3, 5000 })
    W.seconds(2)
    eq({ W.isDead(1), kits() }, { false, 2 })
end)

test("a cheater without the job can do nothing, and is reported", function()
    start()
    W.enter(2, "ben", 1.0)
    W.players[2].items.i_medkit = 5
    W.kill(1)
    for name in pairs(MedicWire.DOES) do
        W.treat(2, name, 1, 1)
    end
    eq({ W.isDead(1), kits(2), #W.flags > 0, W.flags[1].id }, { true, 5, true, 2 })
    W.kill(2)
    W.treat(2, "revive", 2, 1)
    eq(W.isDead(2), true)
end)

test("a medic off duty can do nothing", function()
    start()
    W.kill(1)
    W.duty(11, false)
    W.treat(11, "revive", 1, 1)
    eq({ W.isDead(1), kits(), W.told(11), #W.flags }, { true, 3, "not_medic", 0 })
end)

test("nobody is brought back from far away, and never oneself", function()
    start()
    W.kill(1)
    W.players[11].coords = vector3(10.0, 0.0, 0.0)
    W.treat(11, "revive", 1, 1)
    eq({ W.isDead(1), W.told(11), #W.flags }, { true, "too_far", 0 })
    W.players[11].coords = vector3(400.0, 0.0, 0.0)
    W.treat(11, "revive", 1, 1)
    eq({ W.isDead(1), #W.flags }, { true, 1 })
    W.kill(11)
    W.treat(11, "revive", 11, 1)
    eq(W.isDead(11), true)
end)

test("walking away, dying or stopping ends it, and the item stays", function()
    start()
    W.kill(1)
    W.treat(11, "revive", 1, 1, 3)
    W.players[11].coords = vector3(30.0, 0.0, 0.0)
    W.seconds(4)
    eq({ W.isDead(1), kits(), W.told(11) }, { true, 3, "too_far" })
    W.players[11].coords = vector3(1.0, 0.0, 0.0)
    W.treat(11, "revive", 1, 1, 3)
    W.events["raven_ambulance:stop"](11)
    W.seconds(4)
    eq({ W.isDead(1), kits() }, { true, 3 })
    W.treat(11, "revive", 1, 1, 3)
    W.kill(11)
    W.seconds(4)
    eq({ W.isDead(1), kits() }, { true, 3 })
end)

test("without the item nothing starts, and when it goes away meanwhile nothing happens", function()
    start()
    W.kill(1)
    W.treat(11, "revive", 1, 1, 3)
    W.players[11].items.i_medkit = 0
    W.seconds(4)
    eq({ W.isDead(1), W.told(11) }, { true, "no_item" })
    W.treat(11, "revive", 1, 1)
    eq({ W.isDead(1), W.value(11) }, { true, "i_medkit" })
end)

test("a price that does not exist is refused and reported", function()
    start()
    W.kill(1)
    W.treat(11, "revive", 1, 99)
    W.treat(11, "revive", 1, "0 or 1")
    eq({ W.isDead(1), #W.flags }, { true, 2 })
end)

test("two medics never treat the same patient", function()
    start()
    W.enter(12, "dora", 1.0)
    W.kill(1)
    W.treat(11, "revive", 1, 1, 1)
    W.treat(12, "revive", 1, 1, 1)
    eq(W.told(12), "busy")
    W.seconds(6)
    eq({ W.isDead(1), kits(11), kits(12), W.size(W.cases) }, { false, 2, 3, 1 })
end)

test("a patient who gets up another way costs the medic nothing", function()
    start()
    W.kill(1)
    W.treat(11, "revive", 1, 1, 2)
    W.call(W.out.revive, 1)
    W.seconds(6)
    eq({ kits(), W.told(11), W.size(W.cases), #W.bills }, { 3, "not_down", 1, 0 })
end)

test("a group revive takes one item for each, the nearest first", function()
    start()
    W.enter(2, "ben", 3.0)
    W.enter(3, "cleo", 5.0)
    W.players[11].items.i_medkit = 2
    for id = 1, 3 do
        W.kill(id)
    end
    W.treat(11, "group")
    eq({ W.isDead(1), W.isDead(2), W.isDead(3), kits(), #W.bills }, { false, false, true, 0, 2 })
    eq({ W.told(11), W.value(11) }, { "done_group", 2 })
    W.treat(11, "group")
    eq(W.told(11), "no_item")
    fine()
end)

test("wounds are treated once somebody is hurt", function()
    start()
    W.treat(11, "heal", 1)
    eq({ kits(), W.told(11) }, { 3, "not_hurt" })
    W.players[1].health = 130
    W.treat(11, "heal", 1)
    eq({ W.players[1].health, kits(), W.case().how, W.bills[1].amount }, { 200, 2, MedicWire.END.heal, 1000 })
    W.kill(1)
    W.treat(11, "heal", 1)
    eq({ W.isDead(1), W.told(11) }, { true, "is_down" })
    fine()
end)

test("a drip only for who needs it, also while they are down", function()
    start()
    W.treat(11, "saline", 1)
    eq({ W.told(11), W.players[11].items.i_saline }, { "not_needed", 1 })
    W.kill(1)
    W.players[1].status.hunger = 5
    W.treat(11, "saline", 1)
    eq({ W.players[1].status.hunger, W.isDead(1), W.players[11].items.i_saline }, { 30, true, 0 })
    fine()
end)

test("the card, and only from close", function()
    start()
    W.treat(11, "card", 1)
    eq(MedicWire.card.unpack(W.last("card", 11)[1]).name, "anna")
    W.players[11].coords = vector3(50.0, 0.0, 0.0)
    W.treat(11, "card", 1)
    eq({ W.count("card", 11), W.told(11) }, { 1, "too_far" })
end)

test("bodies are laid in front of the medic, not people in an event, and not again at once", function()
    start()
    W.enter(2, "ben", 4.0)
    W.enter(3, "cleo", 4.0)
    for id = 1, 3 do
        W.kill(id)
    end
    W.out.setMode(3, { name = "battle" })
    W.treat(11, "gather", nil, 1)
    eq({ W.count("lay", 1), W.count("lay", 2), W.count("lay", 3), #W.exempt }, { 1, 1, 0, 2 })
    eq({ W.told(11), W.value(11) }, { "done_gather", 2 })
    W.treat(11, "gather", nil, 1)
    eq({ W.count("lay"), W.told(11) }, { 2, "gather_wait" })
    W.treat(11, "gather", nil, 7)
    eq(#W.flags, 1)
end)

test("carrying needs raven_hold, a body and to be close", function()
    start()
    W.kill(1)
    W.treat(11, "carry", 1)
    eq({ W.held[1], W.told(11) }, { nil, "not_now" })
    W.state.raven_hold = "started"
    W.treat(11, "carry", 1)
    eq(W.held[1], 11)
    W.treat(11, "gather", nil, 1)
    eq(W.count("lay"), 0)
    W.treat(11, "drop")
    eq(W.held[1], nil)
    W.enter(2, "ben", 1.0)
    W.treat(11, "carry", 2)
    eq({ W.held[2], W.told(11) }, { nil, "not_down" })
    W.treat(11, "carry", 1)
    W.call(W.out.revive, 1, { at = vec4(9, 9, 9, 0) })
    eq({ W.held[1], W.isDead(1) }, { nil, false })
end)

test("a feature that is off is refused by the server", function()
    start(function(config)
        for _, name in ipairs({ "revive", "group", "heal", "card", "gather" }) do
            config.Features[name] = false
        end
    end)
    W.kill(1)
    W.treat(11, "revive", 1, 1)
    W.treat(11, "group")
    W.treat(11, "card", 1)
    W.treat(11, "gather", nil, 1)
    eq({ W.isDead(1), W.count("card"), W.count("lay"), W.told(11) }, { true, 0, 0, "not_now" })
end)

test("the same patient again shortly after is a case that does not count for the medic", function()
    start()
    W.kill(1)
    W.treat(11, "revive", 1, 1)
    eq(W.case().counts, true)
    W.kill(1)
    W.treat(11, "revive", 1, 1)
    eq(W.case().counts, false)
    W.seconds(700)
    W.kill(1)
    W.treat(11, "revive", 1, 1)
    eq(W.case().counts, true)
end)

test("a call reaches the medics on duty and ends when the player is up", function()
    start()
    W.kill(1)
    W.press(1, "call")
    eq({ W.count("call", 11), W.told(1), W.downs.anna.called > 0 }, { 1, "called_medic", true })
    W.press(1, "call")
    eq({ W.count("call", 11), W.told(1) }, { 1, "call_wait" })
    W.enter(12, "dora", 20.0)
    eq(W.count("call", 12), 1)
    W.seconds(3)
    eq(W.last("near", 1)[1], 1)
    W.call(W.out.revive, 1)
    eq({ W.count("callEnd", 11), W.count("callEnd", 12) }, { 1, 1 })
    fine()
end)

test("nobody calls who is up, and nobody without a medic", function()
    start()
    W.press(1, "call")
    eq({ W.count("call"), W.told(1) }, { 0, "not_down" })
    W.duty(11, false)
    W.kill(1)
    W.press(1, "call")
    eq({ W.count("call"), W.told(1) }, { 0, "no_medic" })
end)

test("the gang is called, and the button knows how many are there", function()
    start()
    W.gangs.gang = { anna = true, ben = true }
    W.enter(2, "ben", 900.0)
    W.kill(1)
    eq(W.screen(1).members, 1)
    W.press(1, "gang")
    eq({ W.count("call", 2), W.count("call", 11), W.count("call", 1) }, { 1, 0, 0 })
    W.press(1, "gang")
    eq(W.told(1), "call_wait")
end)

test("a button or a treatment that does not exist is reported", function()
    start()
    W.kill(1)
    W.press(1, 50)
    W.press(1, "abc")
    W.treat(11, 77)
    eq({ #W.flags, W.isDead(1) }, { 3, true })
end)

test("a stuck body moves now and then", function()
    start()
    W.events["raven_ambulance:move"](1)
    W.kill(1)
    W.events["raven_ambulance:move"](1)
    W.events["raven_ambulance:move"](1)
    eq({ W.count("moved", 1), #W.exempt }, { 1, 1 })
end)

test("the desk helps while no medic is there, for cash", function()
    start(function(config)
        config.Features.desk = true
        config.Desk.points = { { coords = vec3(0, 0, 0) } }
    end)
    W.players[1].health = 120
    W.events["raven_ambulance:desk"](1)
    W.seconds(6)
    eq({ W.players[1].health, W.told(1) }, { 120, "medic_here" })
    W.duty(11, false)
    W.events["raven_ambulance:desk"](1)
    W.seconds(8)
    eq({ W.players[1].health, W.players[1].money.money, W.bank["job:ambulance"], #W.bills }, { 200, 4300, 700, 0 })
    W.players[1].health, W.players[1].money.money = 120, 100
    W.events["raven_ambulance:desk"](1)
    W.seconds(6)
    eq({ W.players[1].health, W.told(1) }, { 120, "no_money" })
    W.players[1].coords = vector3(90.0, 0.0, 0.0)
    W.events["raven_ambulance:desk"](1)
    eq(W.told(1), "too_far")
end)

test("the desk helps nobody who can not pay any more, and everybody who paid", function()
    start(function(config)
        config.Features.desk = true
        config.Desk.points = { { coords = vec3(0, 0, 0) } }
    end)
    W.duty(11, false)
    local live = W.players[1]
    live.health = 120
    W.events["raven_ambulance:desk"](1)
    W.dead = true
    W.seconds(7)
    eq({ live.health, live.money.money }, { 120, 5000 })
    live.money.money, W.dead = 100, nil
    W.seconds(6)
    eq({ live.health, live.money.money, W.told(1), W.case().paid }, { 120, 100, "no_money", 0 })
    live.money.money = 5000
    W.events["raven_ambulance:desk"](1)
    W.seconds(8)
    eq({ live.health, live.money.money, W.told(1) }, { 200, 4300, "done_desk" })
end)

local function desk()
    start(function(config)
        config.Features.desk = true
        config.Desk.points = { { coords = vec3(0, 0, 0) } }
    end)
    W.duty(11, false)
    W.players[1].health = 120
    return W.players[1]
end

test("the desk is free again after a visit that came to nothing", function()
    for _, how in ipairs({ "no cash", "too long" }) do
        local live = desk()
        W.events["raven_ambulance:desk"](1)
        W.dead = true
        W.seconds(how == "too long" and 8 * 86400 or 7)
        live.money.money, W.dead = 0, nil
        W.seconds(70)
        eq({ live.health, W.case().step, W.case().paid }, { 120, 0, 0 }, how)
        live.money.money = 5000
        W.events["raven_ambulance:desk"](1)
        W.seconds(8)
        eq({ live.health, live.money.money, W.told(1) }, { 200, 4300, "done_desk" }, how)
    end
end)

test("the desk takes nothing from somebody it can not help any more", function()
    for what, change in pairs({
        not_now = function()
            W.kill(1)
        end,
        not_hurt = function(live)
            live.health = 200
        end,
        too_far = function(live)
            live.coords = vector3(90.0, 0.0, 0.0)
        end,
    }) do
        local live, real = desk(), Config.DatabaseFee
        Config.DatabaseFee = function(id, from, to, ...)
            if to == 3 then
                Wait(2000)
            end
            return real(id, from, to, ...)
        end
        W.events["raven_ambulance:desk"](1)
        W.seconds(6)
        change(live)
        W.seconds(5)
        eq({ live.money.money, W.told(1), W.case().step, W.case().paid }, { 5000, what, 0, 0 }, what)
    end
end)

test("nobody is reached in another world of the server", function()
    start()
    W.enter(2, "ben", 2.0)
    W.players[1].bucket = 7
    W.kill(1)
    W.kill(2)
    W.treat(11, "revive", 1, 1)
    eq({ W.isDead(1), W.told(11), #W.flags }, { true, "too_far", 0 })
    W.treat(11, "gather", nil, 1)
    eq({ W.count("lay", 1), W.count("lay", 2) }, { 0, 1 })
    W.treat(11, "group")
    eq({ W.isDead(1), W.isDead(2) }, { true, false })
    eq(W.last("near", 1), nil)
end)

test("the exports heal and count", function()
    start()
    W.players[1].health = 120
    eq({ W.out.heal(1, { health = 30 }), W.players[1].health, W.out.countMedics(), W.out.isMedic(11) }, { true, 150, 1, true })
    W.kill(1)
    eq({ W.out.heal(1) }, { false, "is_down" })
    eq({ W.out.isDown(2), W.out.getDown(99), W.call(W.out.revive, 99) }, { false, nil, false, "not_down" })
end)
