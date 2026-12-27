load_module("raven_police/tests/world.lua")
local W = _G.W

local function scene(change)
    W.fresh()
    W.boot(change)
    W.officer(1, "cop", { name = "Kit Arden" })
    W.join(2, "thief", { at = 1.0, name = "Nora Vance", card = { birth = "01/02/1990", sex = "f", height = 170 } })
end

local function clean()
    eq(W.errors, {})
end

local function card()
    local args = W.last("card", 1)
    return args and PoliceWire.card.unpack(args[1])
end

test("the card says who somebody is, without a line for having no job", function()
    scene()
    W.act(1, "card", 2)
    eq(card(), { who = 2, name = "Nora Vance", birth = "01/02/1990", sex = "f", height = 170 })
    W.setJob(2, "taxi")
    W.act(1, "card", 2)
    eq(card().job, "Taxi")
    clean()
end)

test("the card has gang and family in the order of the config, with the logo of the first", function()
    scene()
    W.gangs = {
        { type = "family", tag = "VAN", name = "Vance", color = "#aabbcc", logo = "https://x/family.png", members = { [2] = true } },
        { type = "gang", tag = "NLS", name = "Neon Lotus", color = "#ff00aa", logo = "https://x/gang.png", members = { [2] = true } },
    }
    W.act(1, "card", 2)
    eq(card().groups, { "NLS", "Neon Lotus", "#ff00aa", "VAN", "Vance", "#aabbcc" })
    eq(card().logo, "https://x/gang.png")
    clean()
end)

test("each part of the card can be turned off, and without raven_gangsystem there is none", function()
    scene(function(config)
        config.Features.card = { job = false, logo = false }
    end)
    W.gangs = { { type = "gang", tag = "NLS", name = "Neon Lotus", logo = "https://x/gang.png", members = { [2] = true } } }
    W.setJob(2, "taxi")
    W.act(1, "card", 2)
    eq({ card().job, card().logo, card().groups[1] }, { nil, nil, "NLS" })
    W.state.raven_gangsystem = nil
    W.act(1, "card", 2)
    eq(card().groups, nil)
    clean()
end)

test("a picture has to be an address", function()
    scene()
    W.hooks = function(hooks)
        hooks.Photo = function(player)
            return player.source == 2 and W.photo
        end
    end
    W.boot()
    W.photo = "https://x/me.png"
    W.act(1, "card", 2)
    eq(card().photo, "https://x/me.png")
    W.photo = "javascript:alert(1)"
    W.act(1, "card", 2)
    eq(card().photo, nil)
    clean()
end)

test("the council looks at cards, but does not impound", function()
    scene()
    W.join(3, "mayor", { job = "council", at = 1.0 })
    W.car(5000)
    W.act(3, "card", 2)
    eq(W.count("card", 3), 1)
    W.act(3, "impound", nil, 5000)
    eq({ W.told(3), W.cars[5000] ~= nil }, { "no_right", true })
    clean()
end)

test("escorting is only for somebody in handcuffs, pressing again lets go", function()
    scene()
    W.act(1, "escort", 2)
    eq({ W.told(1), W.carried[1] }, { "no_cuffs" })
    W.cuff(2)
    W.act(1, "escort", 2)
    eq({ W.carried[1], W.pose }, { 2, "escort" })
    W.act(1, "escort", 0)
    eq(W.carried[1], nil)
    clean()
end)

test("what raven_hold says reaches the officer, a reason without a text does not", function()
    scene()
    W.cuff(2)
    W.refuse = "zone"
    W.act(1, "escort", 2)
    eq(W.told(1), "zone")
    W.refuse = "something new"
    W.act(1, "escort", 2)
    eq(W.told(1), "not_now")
    W.state.raven_hold = nil
    W.act(1, "escort", 2)
    eq(W.told(1), "not_now")
    clean()
end)

test("into the vehicle: the officer lets go and the anti-cheat knows it before", function()
    scene()
    W.car(5000, { at = 2.0 })
    W.cuff(2)
    W.act(1, "escort", 2)
    W.act(1, "enter", 2, 5000)
    eq({ W.cars[5000].seats[1], W.carried[1], W.exempt }, { 2, nil, 2 })
    W.act(1, "exit", 2)
    eq(GetVehiclePedIsIn(1002), 0)
    clean()
end)

test("into the vehicle: not without handcuffs, not when it is locked, drives, is far away or full", function()
    scene()
    local car = W.car(5000, { at = 2.0 })
    W.act(1, "enter", 2, 5000)
    eq(W.told(1), "no_cuffs")
    W.cuff(2)
    car.locked = true
    W.act(1, "enter", 2, 5000)
    eq(W.told(1), "car_locked")
    car.locked, car.speed = false, 9.0
    W.act(1, "enter", 2, 5000)
    eq(W.told(1), "car_moves")
    car.speed, car.coords = 0.0, vector3(30.0, 0.0, 0.0)
    W.act(1, "enter", 2, 5000)
    eq(W.told(1), "car_far")
    W.act(1, "enter", 2, 77)
    eq(W.told(1), "no_vehicle")
    W.act(1, "enter", 2, 1002)
    eq(W.told(1), "no_vehicle")
    car.coords, W.players[2].deaf = vector3(2.0, 0.0, 0.0), true
    W.act(1, "enter", 2, 5000)
    eq(W.told(1), "car_full")
    clean()
end)

test("out of the vehicle: nobody is pulled out without handcuffs", function()
    scene()
    W.car(5000, { at = 2.0 })
    W.sit(2, 5000, 1)
    W.act(1, "exit", 2)
    eq({ W.told(1), GetVehiclePedIsIn(1002) }, { "no_cuffs", 5000 })
    clean()
end)

test("searching opens the page of the inventory, from close enough", function()
    scene()
    W.act(1, "search", 2)
    eq(W.searched, { 1, 2 })
    W.searched = nil
    W.go(2, 9)
    W.act(1, "search", 2)
    eq({ W.told(1), W.searched }, { "too_far" })
    clean()
end)

test("the logs say whom it happened to, and which vehicle it was", function()
    scene()
    W.car(5000, { at = 2.0, plate = "ABC 123" })
    W.garage["ABC 123"] = { owner = "thief", issued = 5000 }
    W.act(1, "card", 2)
    W.act(1, "search", 2)
    W.cuff(2)
    W.about = {}
    W.act(1, "escort", 2)
    W.act(1, "enter", 2, 5000)
    W.act(1, "exit", 2)
    local seen = {}
    for i, log in ipairs(W.about) do
        seen[i] = { log.title, log.actor, log.data }
    end
    eq(seen, { { "Escort", 1, { target = "thief" } }, { "Vehicle", 1, { target = "thief", plate = "ABC 123" } }, { "Vehicle", 1, { target = "thief", plate = "ABC 123" } } })
    W.about = {}
    W.act(1, "card", 2)
    W.act(1, "search", 2)
    W.act(1, "owner", nil, 5000)
    W.act(1, "impound", nil, 5000)
    seen = {}
    for i, log in ipairs(W.about) do
        seen[i] = { log.title, log.data }
    end
    eq(seen, { { "Identity card", { target = "thief" } }, { "Search", { target = "thief" } }, { "Vehicle owner", { plate = "ABC 123" } }, { "Impound", { plate = "ABC 123" } } })
    clean()
end)

test("whose vehicle: somebody here, somebody who is away, a gang, nobody", function()
    scene()
    W.car(5000, { at = 2.0, plate = "ABC 123" })
    W.garage["ABC 123"], W.names = { owner = "thief" }, { ghost = "Pat Moon" }
    W.act(1, "owner", nil, 5000)
    eq({ W.told(1) }, { "owner", { "ABC 123", "Nora Vance" } })
    W.garage["ABC 123"] = { owner = "ghost", group = "gang:12" }
    W.gangs[12] = { name = "Neon Lotus", tag = "NLS", members = {} }
    W.act(1, "owner", nil, 5000)
    eq({ W.told(1) }, { "owner_group", { "ABC 123", "Pat Moon", "Neon Lotus" } })
    W.garage["ABC 123"] = nil
    W.act(1, "owner", nil, 5000)
    eq(W.told(1), "owner_nobody")
    W.garage["ABC 123"], W.dead = { owner = "ghost" }, true
    W.act(1, "owner", nil, 5000)
    eq(W.told(1), "no_data")
    clean()
end)

test("impounding takes its time and goes to the pound", function()
    scene()
    W.car(5000, { at = 2.0, plate = "ABC 123" })
    W.garage["ABC 123"] = { owner = "thief", issued = 5000 }
    W.act(1, "impound", nil, 5000, 9000)
    eq({ W.cars[5000] ~= nil, W.impounded }, { true })
    W.run(1500)
    eq({ W.cars[5000], W.impounded }, { nil, { "ABC 123", "police" } })
    eq(W.told(1), "impounded")
    clean()
end)

test("a copy of a plate is taken away, the real vehicle of that owner stays where it is", function()
    scene()
    W.car(5000, { at = 2.0, plate = "ABC 123" })
    W.garage["ABC 123"] = { owner = "thief", issued = 5001 }
    W.act(1, "impound", nil, 5000)
    eq({ W.cars[5000], W.impounded }, {})
    clean()
end)

test("the vehicle stays when the garage could not write it down", function()
    scene()
    W.garageFails = true
    W.car(5000, { at = 2.0, plate = "ABC 123" })
    W.garage["ABC 123"] = { owner = "thief", issued = 5000 }
    W.act(1, "impound", nil, 5000)
    W.garageFails = nil
    eq({ W.told(1), W.cars[5000] ~= nil }, { "not_now", true })
    clean()
end)

test("nobody impounds a vehicle somebody sits in or gets into", function()
    scene()
    W.car(5000, { at = 2.0 })
    W.sit(2, 5000, 1)
    W.act(1, "impound", nil, 5000)
    eq(W.told(1), "car_taken")
    W.sit(2, nil)
    W.act(1, "impound", nil, 5000, 3000)
    W.sit(2, 5000, -1)
    W.run(9000)
    eq({ W.told(1), W.cars[5000] ~= nil }, { "car_driver", true })
    clean()
end)

test("two officers do not impound the same vehicle", function()
    scene()
    W.officer(3, "partner")
    W.car(5000, { at = 2.0 })
    W.act(1, "impound", nil, 5000, 100)
    W.act(3, "impound", nil, 5000)
    eq(W.told(3), "busy")
    clean()
end)

test("whatever a client sends, nothing breaks and what the menu can not send is reported", function()
    scene()
    local strange = { 0, -1, 99, "cuff", {}, 1.5, 0 / 0, 1 << 62, true }
    for _, code in ipairs(strange) do
        W.events["raven_police:do"](1, code, 2, 5000)
    end
    W.run(100)
    eq(#W.flags, #strange)
    for code = 1, #PoliceWire.DO do
        for _, value in ipairs(strange) do
            W.events["raven_police:do"](1, code, value, value)
        end
        W.events["raven_police:do"](1, code)
        W.events["raven_police:do"](1, code, 1, 1001)
    end
    W.run(20000)
    eq({ W.out.isCuffed(1), W.out.isCuffed(2) }, { false, false })
    clean()
end)

test("a hook stops everything in the menu", function()
    scene()
    W.hooks = function(hooks)
        hooks.WillAct = function(_, what)
            return what == "owner", "no_right"
        end
    end
    W.boot()
    W.car(5000, { at = 2.0 })
    W.cuff(2)
    for _, what in ipairs({ "card", "escort", "enter", "search", "impound" }) do
        W.said = {}
        W.act(1, what, 2, 5000)
        eq(W.told(1), "no_right", what)
    end
    W.act(1, "owner", nil, 5000)
    eq(W.told(1), "owner_nobody")
    clean()
end)

test("a hook that waits: who walked away in between is out of reach", function()
    for what, done in pairs({ card = function() return card() end, escort = function() return W.carried[1] end, search = function() return W.searched end, owner = function() return W.told(1) ~= "car_far" or nil end }) do
        scene()
        W.car(5000, { at = 2.0 })
        W.cuff(2)
        Config.Hooks.WillAct = function()
            Wait(3000)
            return true
        end
        W.act(1, what, 2, 5000, 500)
        W.go(1, 900)
        W.run(5000)
        eq({ done(), W.told(1) }, { nil, what == "owner" and "car_far" or "too_far" }, what)
        clean()
    end
end)

test("every action that is off is refused", function()
    scene(function(config)
        for _, name in ipairs({ "card", "cuff", "escort", "vehicle", "search", "owner", "impound", "board", "charge", "jail", "records", "curfew", "chase" }) do
            config.Features[name] = false
        end
    end)
    W.car(5000, { at = 2.0 })
    for code = 1, #PoliceWire.DO do
        W.said = {}
        W.act(1, code, 2, 5000)
        eq(W.told(1), "not_now")
    end
    eq({ W.events["raven_police:ring"], W.out.inCurfew(vector3(0.0, 0.0, 0.0)) }, { nil, false })
    eq({ W.events["raven_police:op"], W.out.addCase("call", vector3(0.0, 0.0, 0.0)) }, { nil, false, "the feature board is off" })
    clean()
end)
