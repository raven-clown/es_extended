--@ The arm that holds the phone in the game of one player

local world

function vector3(x, y, z) return { x = x, y = y, z = z } end
function GetGameTimer() return world.time end
function PlayerPedId() return 1 end
function IsPedInAnyVehicle() return world.car == true end
function IsEntityDead() return false end
function IsEntityPlayingAnim(_, dict, name) return world.arm == dict .. " " .. name end
function RequestAnimDict(dict) world.wants[dict] = true end
function RemoveAnimDict() end
function HasAnimDictLoaded(dict) return world.slow ~= dict end
function TaskPlayAnim(_, dict, name) world.arm = dict .. " " .. name end
function StopAnimTask(_, dict, name) if world.arm == dict .. " " .. name then world.arm = nil end end
function AddStateBagChangeHandler() end
function AddEventHandler() end
function CreateThread(fn) world.threads[#world.threads + 1] = coroutine.create(fn) end
function Wait() coroutine.yield() end

local function frames(count)
    for _ = 1, count do
        world.time = world.time + 16
        local now = world.threads
        world.threads = {}
        for _, thread in ipairs(now) do
            assert(coroutine.resume(thread))
            if coroutine.status(thread) ~= "dead" then
                world.threads[#world.threads + 1] = thread
            end
        end
    end
end

local Hand, Hold

local function start(car)
    world = { time = 1000, threads = {}, wants = {}, car = car }
    Config = {}
    load_module("raven_phone/config/config.models.lua")
    Hold = Config.Hold
    Hold.enable = true
    Hand = load_module("raven_phone/client/hand.lua")
end

test("the_arm_comes_down_from_what_it_does_and_not_from_what_still_loads", function()
    for i = 1, 6 do
        local car, wait = i % 2 == 0, (i - 1) // 2
        start(car)
        local set = car and Hold.car or Hold.foot
        Hand.raise()
        frames(2)
        eq(world.arm, set.dict .. " " .. set.idle)
        Hand.other({ dict = "selfie", name = "pose" })
        frames(2)
        eq(world.arm, "selfie pose")
        --@ The camera goes and the phone with it, before the arm is back in its place
        world.slow = wait > 0 and set.dict
        Hand.other()
        frames(wait)
        Hand.lower()
        world.slow = wait == 1 and set.dict
        frames(1)
        eq({ i, world.arm ~= "selfie pose", world.arm ~= set.dict .. " " .. set.idle }, { i, true, true })
        world.slow = nil
        frames(5)
        eq({ i, world.arm }, { i, not car and set.dict .. " " .. set.leave or nil })
    end
end)

test("the_arm_goes_from_the_camera_back_to_the_phone", function()
    start(false)
    Hand.raise()
    frames(2)
    Hand.other({ dict = "selfie", name = "pose" })
    frames(2)
    Hand.other()
    frames(2)
    eq(world.arm, Hold.foot.dict .. " " .. Hold.foot.idle)
end)
