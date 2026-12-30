load_module("raven_hud/shared/domain/values.lua")

local V <const> = HudValues

test("health counts from 100, where a player dies", function()
    eq({ V.health(200, 200), V.health(150, 200), V.health(100, 200), V.health(0, 200) }, { 100, 50, 0, 0 })
    eq(V.health(175, 175), 100)
    eq({ V.health(300, 200), V.health(150, 100) }, { 100, 50 })
end)

test("somebody alive never reads 0", function()
    eq(V.health(101, 1000), 1)
end)

test("a share stays between 0 and 100", function()
    eq({ V.share(5, 10), V.share(-3, 10), V.share(20, 10), V.share(1, 0) }, { 50, 0, 100, 0 })
    eq(V.share(0 / 0, 10), 0)
end)

test("fuel follows the tank of the vehicle or a scale of 100", function()
    eq(V.fuel(32.5, 65.0, "tank"), 50)
    eq(V.fuel(32.5, 65.0, "percent"), 33)
    eq(V.fuel(64.9, 0.0, "tank"), 65)
end)

test("a tyre counts down to 1, and to 0 only when it is burst", function()
    eq({ V.tyre(1000.0, false), V.tyre(450.0, false), V.tyre(-20.0, false), V.tyre(1000.0, true) }, { 100, 45, 1, 0 })
end)

test("the engine reads 0 to 100, also while it burns", function()
    eq({ V.engine(1000.0, 0), V.engine(240.0, 0), V.engine(-4000.0, 0) }, { 100, 24, 0 })
end)

test("where a damage script stops the engine early the bar is empty there", function()
    eq({ V.engine(1000.0, 100), V.engine(550.0, 100), V.engine(100.0, 100), V.engine(50.0, 100) }, { 100, 50, 0, 0 })
end)

test("the gear is N while standing or off, and R only while going backwards", function()
    eq(V.gear({ engine = true, forward = 0.1, gear = 1 }), 0)
    eq(V.gear({ engine = false, forward = 12.0, gear = 3 }), 0)
    eq(V.gear({ engine = true, forward = -3.0, gear = 0 }), -1)
    eq(V.gear({ engine = true, forward = 20.0, gear = 4 }), 4)
    eq(V.gear({ engine = true, forward = 2.0, gear = 0 }), 1)
end)

test("the revs go to 8 and are 0 with the engine off", function()
    eq({ V.revs(0.66, true), V.revs(1.0, true), V.revs(1.4, true), V.revs(0.5, false) }, { 5.3, 8.0, 8.0, 0.0 })
end)

test("speed and height in both units", function()
    eq({ V.speed(10.0, "kmh"), V.speed(10.0, "mph"), V.speed(-0.2, "kmh") }, { 36, 22, 1 })
    eq({ V.height(100.4, "kmh"), V.height(100.0, "mph") }, { 100, 328 })
end)

test("a faster vehicle gets a longer dial in whole steps", function()
    eq(V.top(280, 60.0, "kmh"), 280)
    eq(V.top(280, 90.0, "kmh"), 360)
    eq(V.top(280, nil, "kmh"), 280)
end)

test("date and time as the config writes them", function()
    eq(V.date("dd/mm/yyyy", 2026, 3, 9), "09/03/2026")
    eq(V.date("yyyy-mm-dd", 2026, 12, 29), "2026-12-29")
    eq(V.date("d.m.yy", 2026, 3, 9), "9.3.26")
    eq({ V.clock(21, 4), V.clock(0, 0), V.clock(21, 4, true), V.clock(0, 5, true) }, { "21:04", "00:00", "9:04 PM", "12:05 AM" })
end)

test("doors and seats as one number", function()
    eq(V.mask({ true, false, true, false }), 5)
    eq({ V.has(5, 0), V.has(5, 1), V.has(5, 2) }, { true, false, true })
    eq({ V.flip(5, 1), V.flip(5, 0) }, { 7, 4 })
end)

test("the turn signals as the page wants them", function()
    eq({ V.turn(0), V.turn(1), V.turn(2), V.turn(3), V.turn(nil) }, { 0, 1, 2, 3, 0 })
end)
