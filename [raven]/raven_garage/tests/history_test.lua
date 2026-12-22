local invoking, timer, state = nil, 1, "started"
local updates, scalars, handed, failHand = {}, {}, {}, false
local exported = {}

Config = { History = {} }
function GetCurrentResourceName() return "raven_garage" end
function GetInvokingResource() return invoking end
function GetGameTimer() return timer end
function GetResourceState() return state end
function CreateThread() end
function AddEventHandler() end
for name, fn in pairs({
    SetVid = function(plate, vid) updates[#updates + 1] = { "setVid", { vid, plate } } return true, updates.changed end,
    Vid = function(plate) scalars[#scalars + 1] = { "vidOf", { plate } } return true, scalars.value end,
}) do
    Config["Database" .. name] = fn
end
exports = setmetatable({
    raven_logs = {
        vehicles = function(_, batch)
            if failHand then error("down") end
            handed[#handed + 1] = batch
        end,
    },
}, { __call = function(_, name, fn) exported[name] = fn end })

local History = load_module("raven_garage/server/history.lua")

local function reset()
    History.take()
    invoking, timer, state, failHand = nil, timer + 1, "started", false
    updates, scalars, handed = { changed = 1 }, {}, {}
end

local function car(extra)
    local r = { plate = "ABC 123", owner = "char1:a", props = { model = 100 }, name = "Blue" }
    for k, v in pairs(extra or {}) do r[k] = v end
    return r
end

test("vids_rise_above_the_seed", function()
    History.seed(5000 * 100000 + 7)
    local a = History.nextVid(5000)
    local b = History.nextVid(5000)
    eq(a, 5000 * 100000 + 8)
    eq(b, a + 1)
    eq(History.nextVid(6000), 6000 * 100000)
end)

test("context_from_a_shop_tags_the_created_car", function()
    reset()
    invoking = "gacha"
    exported.vehicleContext({ reason = "gold box", price = 50000, modelName = "Sultan" })
    History.add(car({ vid = 42 }), "created", {})
    local batch = History.take()
    eq(#batch, 1)
    eq(batch[1].vid, 42)
    eq(batch[1].resource, "gacha")
    eq(batch[1].reason, "gold box")
    eq(batch[1].price, 50000)
    eq(batch[1].modelName, "sultan")
    eq(batch[1].name, "Blue")
    eq(#updates, 0)
end)

test("context_expires_on_the_next_tick_and_other_resources_ignore_it", function()
    reset()
    invoking = "shop"
    exported.vehicleContext({ reason = "dealer" })
    invoking = "other"
    History.add(car({ vid = 1 }), "created", {})
    timer = timer + 1
    invoking = "shop"
    History.add(car({ vid = 2 }), "created", {})
    local batch = History.take()
    eq(batch[1].reason, nil)
    eq(batch[2].reason, nil)
end)

test("first_touch_of_an_old_car_records_where_it_stood", function()
    reset()
    local row = car()
    History.ensure(row)
    row.owner = "char1:b"
    History.add(row, "owner", { other = "char1:a", by = 4 })
    local batch = History.take()
    eq(#batch, 2)
    eq(batch[1].action, "found")
    eq(batch[1].owner, "char1:a")
    eq(batch[2].action, "owner")
    eq(batch[2].owner, "char1:b")
    eq(batch[2].other, "char1:a")
    eq(batch[1].vid, row.vid)
    eq(batch[2].resource, "raven_garage")
    eq(updates[1][2][2], "ABC 123")
end)

test("vid_set_elsewhere_is_read_back_without_a_found_event", function()
    reset()
    updates.changed = 0
    scalars.value = 77
    local row = car()
    History.add(row, "impound", {})
    local batch = History.take()
    eq(row.vid, 77)
    eq(#batch, 1)
    eq(batch[1].action, "impound")
end)

test("model_and_plate_changes_keep_the_old_value", function()
    reset()
    History.add(car({ vid = 3, props = { model = 200 } }), "model", { prev = 100 })
    History.add(car({ vid = 3, plate = "NEW 1" }), "plate", { prev = "ABC 123" })
    local batch = History.take()
    eq(batch[1].prev, "100")
    eq(batch[1].model, 200)
    eq(batch[2].prev, "ABC 123")
    eq(batch[2].plate, "NEW 1")
end)

test("once_is_true_only_the_first_time_for_a_key", function()
    eq(History.once("expired|A|5"), true)
    eq(History.once("expired|A|5"), false)
    eq(History.once("expired|A|6"), true)
end)

test("place_is_short_and_cannot_break_its_own_format", function()
    eq(History.place("main", { fuelLevel = 80.4, engineHealth = 951.0, bodyHealth = 989.6 }, { x = 215.4, y = -810.6, z = 30.7 }),
        "g=main;f=80;e=95;b=99;at=215,-811,31")
    eq(History.place("a;b=c", {}, nil), "g=a b c")
    eq(History.place(nil, { engineHealth = -4000 }, nil), "e=0")
    eq(#History.place(("x"):rep(300), { fuelLevel = 1, engineHealth = 1, bodyHealth = 1 }, { x = 1, y = 2, z = 3 }) <= 128, true)
end)

test("flush_hands_the_batch_and_keeps_it_when_raven_logs_fails", function()
    reset()
    History.add(car({ vid = 5 }), "rent", { other = "char1:c" })
    failHand = true
    History.flush()
    eq(History.size(), 1)
    failHand = false
    state = "stopped"
    History.flush()
    eq(History.size(), 1)
    state = "started"
    History.flush()
    eq(History.size(), 0)
    eq(#handed, 1)
    eq(handed[1][1].other, "char1:c")
end)
