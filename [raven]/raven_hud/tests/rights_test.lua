load_module("raven_hud/shared/domain/rights.lua")

local ACTION <const> = HudRights.ACTION
local rules <const> = { reach = "side", seatSpeed = 30, standing = 3 }

local function who(seat, more)
    local one = { seat = seat, speed = 0 }
    for key, value in pairs(more or {}) do
        one[key] = value
    end
    return one
end

local function may(action, index, person, own)
    local ok, why = HudRights.may(action, index, person, own or rules)
    return { ok, why }
end

test("the driver works everything", function()
    for _, action in ipairs({ ACTION.hood, ACTION.trunk, ACTION.engine, ACTION.hazard }) do
        eq(may(action, 0, who(-1)), { true })
    end
    for index = 0, 3 do
        eq(may(ACTION.door, index, who(-1)), { true })
        eq(may(ACTION.window, index, who(-1)), { true })
    end
end)

test("a passenger works the doors and windows of their own side only", function()
    eq(may(ACTION.door, 1, who(0)), { true })
    eq(may(ACTION.door, 3, who(0)), { true })
    eq(may(ACTION.door, 0, who(0)), { false, "side" })
    eq(may(ACTION.window, 2, who(1)), { true })
    eq(may(ACTION.window, 3, who(1)), { false, "side" })
    for _, action in ipairs({ ACTION.hood, ACTION.trunk, ACTION.engine, ACTION.hazard }) do
        eq(may(action, 0, who(0)), { false, "driver" })
    end
end)

test("with reach door a passenger works only the own door", function()
    local own = { reach = "door", seatSpeed = 30, standing = 3 }
    eq(may(ACTION.door, 1, who(0), own), { true })
    eq(may(ACTION.door, 3, who(0), own), { false, "side" })
    eq(may(ACTION.window, 2, who(1), own), { true })
    eq(may(ACTION.window, 0, who(1), own), { false, "side" })
end)

test("seats change below the set speed, the one of the driver only while standing", function()
    eq(may(ACTION.seat, 1, who(0, { speed = 29 })), { true })
    eq(may(ACTION.seat, 1, who(0, { speed = 31 })), { false, "speed" })
    eq(may(ACTION.seat, -1, who(0, { speed = 2 })), { true })
    eq(may(ACTION.seat, -1, who(0, { speed = 10 })), { false, "moving" })
    eq(may(ACTION.seat, 0, who(-1, { speed = 10 })), { false, "moving" })
    eq(may(ACTION.seat, 0, who(0)), { false, "same" })
    eq(may(ACTION.seat, 1, who(0, { taken = true })), { false, "taken" })
end)

test("nobody outside, cuffed or down works anything", function()
    eq(may(ACTION.door, 0, who(nil)), { false, "no_vehicle" })
    eq(may(ACTION.door, 0, who(-1, { cuffed = true })), { false, "cuffed" })
    eq(may(ACTION.seat, 0, who(-1, { down = true })), { false, "down" })
end)

test("what no panel can send is refused as wrong", function()
    eq(may(99, 0, who(-1)), { false, "wrong" })
    eq(may(ACTION.door, 4, who(-1)), { false, "wrong" })
    eq(may(ACTION.door, -1, who(-1)), { false, "wrong" })
    eq(may(ACTION.window, 1.5, who(-1)), { false, "wrong" })
    eq(may(ACTION.seat, "0", who(-1)), { false, "wrong" })
    eq(may(ACTION.seat, 40, who(-1)), { false, "wrong" })
    eq(may(nil, nil, who(-1)), { false, "wrong" })
end)
