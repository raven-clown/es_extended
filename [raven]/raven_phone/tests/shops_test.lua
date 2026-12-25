--@ The game of one player: dots of shops while somebody scans, and choosing the place of a new one

local world

function GetGameTimer() return world.time end
function GetFrameTime() return 0.05 end
function PlayerId() return 0 end
function PlayerPedId() return 0 end
function IsEntityDead() return world.dead == true end
function GetEntityCoords() return { x = 0.0, y = 0.0, z = 0.0 } end
function GetGameplayCamCoord() return { x = 0.0, y = -2.0, z = 0.0 } end
function GetGameplayCamRot() return { x = 0.0, y = 0.0, z = world.turn or 0.0 } end
function DisableControlAction() end
function DisablePlayerFiring() end
function IsDisabledControlJustPressed(_, control) return world.press == control end
function IsControlJustPressed() return false end
function DrawMarker(_, x, y) world.drawn[#world.drawn + 1] = { x, y } end
function StartExpensiveSynchronousShapeTestLosProbe(x, y, z, x2, y2, z2)
    world.ray = { x = x2 - x, y = y2 - y }
    return 1
end
function GetShapeTestResult()
    return 2, world.wall and 1 or 0, { x = 0.0, y = world.wall or 0.0, z = 0.0 }
end

local function go(thread)
    local ok, wait = coroutine.resume(thread)
    if not ok then
        error(wait, 0)
    end
    if coroutine.status(thread) ~= "dead" then
        world.threads[#world.threads + 1] = thread
    end
end
function CreateThread(fn) go(coroutine.create(fn)) end
function Wait(ms) coroutine.yield(ms) end

--@ One frame is 50 ms
local function frames(count)
    for _ = 1, count do
        world.time = world.time + 50
        world.drawn = {}
        local threads = world.threads
        world.threads = {}
        for _, thread in ipairs(threads) do
            go(thread)
        end
    end
end

local Dots
local function start()
    world = { time = 1000, threads = {}, drawn = {}, told = {} }
    Config = {}
    PhoneAround = { send = function(_, data) world.told[#world.told + 1] = { data.on, data.ok } end }
    load_module("raven_phone/config/config.shops.lua")
    load_module("raven_phone/shared/domain/shop.lua")
    Dots = load_module("raven_phone/client/shops.lua") or PhoneDots
end

test("dots_come_and_go_with_the_page_for_scanning", function()
    start()
    eq(Dots.show({ { 1, 1.0, 0.0, 0.0, false, "Fruit", 40 } }), {})
    eq(#world.threads, 0)
    Dots.want()
    eq(Dots.show({ { 1, 1.0, 0.0, 0.0, false, "Fruit", 40 }, { 2, 9.0, 0.0, 0.0, false, false, false }, { 3, 2.0, 0.0, 0.0, true, "Mine", 5 } }), { { 1, "Fruit", 40 } })
    frames(6)
    eq(#world.drawn, 6)
    Dots.show({ { 2, 9.0, 0.0, 0.0, false, false, false } })
    frames(8)
    eq({ #world.drawn, world.drawn[1][1] }, { 2, 9.0 })
    Dots.hide()
    frames(8)
    eq({ #world.drawn, #world.threads }, { 0, 0 })
    eq(Dots.show({ { 2, 9.0, 0.0, 0.0, false, false, false } }), {})
end)

test("dots_nobody_asks_for_any_more_go_by_themselves", function()
    start()
    Dots.want()
    Dots.show({ { 1, 1.0, 0.0, 0.0, false, "Fruit", 40 } })
    frames(20)
    eq(#world.drawn, 2)
    frames(70)
    eq({ #world.drawn, #world.threads }, { 0, 0 })
end)

local function choose(stopped)
    local got = {}
    CreateThread(function()
        got.spot = Dots.place(stopped or function() return false end) or "none"
    end)
    return got
end

test("a_place_is_chosen_with_a_press_when_it_is_close_enough", function()
    start()
    world.wall = 5.0
    local got = choose()
    world.press = Config.Shops.keys.pin
    frames(10)
    eq(got.spot, nil)
    world.press, world.wall = nil, 2.5
    frames(2)
    eq({ world.told[#world.told], #world.drawn }, { { true, true }, 2 })
    world.press = Config.Shops.keys.pin
    frames(1)
    eq({ got.spot, world.told[#world.told], #world.threads }, { { x = 0.0, y = 2.5, z = 0.0 }, { false, false }, 0 })
    eq(world.ray.y > 0 and math.abs(world.ray.x) < 0.001, true)
end)

test("the_click_that_opened_it_pins_nothing_and_everything_ends_it", function()
    start()
    world.wall, world.press = 1.0, Config.Shops.keys.pin
    local got = choose()
    frames(3)
    eq(got.spot, nil)
    world.press = Config.Shops.keys.cancel
    frames(4)
    eq(got.spot, "none")
    world.press = nil
    local out = false
    got = choose(function() return out end)
    frames(3)
    out = true
    frames(1)
    eq(got.spot, "none")
    got = choose()
    world.dead = true
    frames(1)
    eq(got.spot, "none")
    world.dead = nil
    got = choose()
    frames(Config.Shops.seconds * 20 + 1)
    eq({ got.spot, #world.threads }, { "none", 0 })
end)
