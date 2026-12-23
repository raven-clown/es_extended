local timer = 1000
local world, peds, rows, owners, issuedSet = {}, {}, {}, {}, {}
local added, logged, fired, lookups, finds = {}, {}, {}, 0, 0
local shell = {}

Config = { Watch = { Enabled = true, Interval = 10000, Batch = 2, MaxLookups = 2, Recheck = 300, Cooldown = 600 }, LogName = "Garage" }
function GetGameTimer() return timer end
function CreateThread() end
function AddEventHandler() end
function Wait() end
function GetPlayers()
    local out = {}
    for src in pairs(peds) do out[#out + 1] = tostring(src) end
    table.sort(out)
    return out
end
function GetPlayerPed(src) return peds[src] and peds[src].ped or 0 end
function GetVehiclePedIsIn(ped)
    for _, p in pairs(peds) do
        if p.ped == ped then return p.veh or 0 end
    end
    return 0
end
function GetPedInVehicleSeat(veh, seat)
    for _, p in pairs(peds) do
        if p.veh == veh and p.seat == seat then return p.ped end
    end
    return 0
end
function DoesEntityExist(e) return world[e] ~= nil end
function GetVehicleNumberPlateText(e) return world[e] and world[e].plate end
function GetEntityModel(e) return world[e] and world[e].model or 0 end
function GetEntityCoords(e) return { x = 1.2, y = 2.6, z = 3.0 } end
function GetAllVehicles()
    local out = {}
    for e in pairs(world) do out[#out + 1] = e end
    return out
end
Config.FrameworkPlayer = function(src) return { source = src, identifier = "char1:p" .. src, name = function() return "P" .. src end } end
Config.FrameworkLog = function(...) logged[#logged + 1] = { ... } end
function TriggerEvent(name, ...) fired[#fired + 1] = { name, ... } end

Vehicles = {
    plate = function(p) return type(p) == "string" and p:upper():match("^%s*(.-)%s*$") or nil end,
    sameModel = function(a, b) return (a & 0xFFFFFFFF) == (b & 0xFFFFFFFF) end,
    isIssued = function(e, plate) return issuedSet[e] == plate end,
    cached = function(plate) return rows[plate] end,
    ownerOf = function(plate) lookups = lookups + 1 return owners[plate] end,
    find = function(plate) finds = finds + 1 return owners[plate] and rows["offline:" .. plate] or nil end,
}
Expiry = { isShell = function(row) return shell[row.plate] == true end }
History = {
    add = function(row, action, extra) added[#added + 1] = { plate = row.plate, action = action, extra = extra } end,
    place = function(g, p, c) return ("at=%d,%d,%d"):format(math.floor(c.x + 0.5), math.floor(c.y + 0.5), math.floor(c.z + 0.5)) end,
}

local Watch = load_module("raven_garage/server/watch.lua")

local function reset()
    timer = timer + 10000000
    world, peds, rows, owners, issuedSet = {}, {}, {}, {}, {}
    added, logged, fired, lookups, finds, shell = {}, {}, {}, 0, 0, {}
    Watch.reset()
end

local function car(plate, extra)
    local r = { plate = plate, owner = "char1:o", props = { model = 100, issued = true } }
    for k, v in pairs(extra or {}) do r[k] = v end
    return r
end

local function drive(src, veh, plate, model, seat)
    world[veh] = { plate = plate, model = model }
    peds[src] = { ped = src * 10, veh = veh, seat = seat or -1 }
end

test("verdict_names_what_is_wrong_with_a_driven_car", function()
    eq(Watch.verdict(nil, 100), nil)
    eq(Watch.verdict(car("A"), 100), "copy")
    eq(Watch.verdict(car("A", { props = { model = 100 } }), 100), nil)
    eq(Watch.verdict(car("A", { props = { model = 100 } }), 200), "model")
    eq(Watch.verdict(car("A", { stored = true }), 100), "parked")
    eq(Watch.verdict(car("A", { pound = "police" }), 100), "pound")
    shell.A = true
    eq(Watch.verdict(car("A", { props = { model = 100 } }), 100), "shell")
    eq(Watch.verdict(car("A", { stored = true }), 200), "shell")
end)

test("cars_on_the_road_before_the_garage_started_are_known", function()
    reset()
    world[777] = { plate = "OLD", model = 100 }
    Watch.reset()
    eq(Watch.preexisting(777), true)
    eq(Watch.preexisting(778), false)
    Watch.forget(777)
    eq(Watch.preexisting(777), false)
end)

test("a_copy_is_reported_once_with_the_driver", function()
    reset()
    rows.AAA = car("AAA")
    drive(1, 501, "AAA", 100)
    Watch.sweep()
    Watch.sweep()
    eq(#added, 1)
    eq(added[1].action, "suspect")
    eq(added[1].extra.reason, "copy")
    eq(added[1].extra.by, 1)
    eq(added[1].extra.other, "char1:p1")
    eq(added[1].extra.prev, "100")
    eq(added[1].extra.detail, "at=1,3,3")
    eq(#logged, 1)
    eq(logged[1][3], 1)
    eq(fired[1][1], "raven_garage:suspect")
    eq(fired[1][2], 1)
    eq(fired[1][3], "AAA")
    eq(fired[1][4], "copy")
end)

test("garage_cars_passengers_and_cars_from_before_a_restart_are_left_alone", function()
    reset()
    rows.OLD = car("OLD")
    world[700] = { plate = "OLD", model = 100 }
    Watch.reset()
    peds[3] = { ped = 30, veh = 700, seat = -1 }
    rows.GAR = car("GAR")
    drive(1, 501, "GAR", 100)
    issuedSet[501] = "GAR"
    rows.PAS = car("PAS")
    drive(2, 502, "PAS", 100, 0)
    Watch.sweep()
    eq(#added, 0)
end)

test("offline_owners_are_read_within_the_cap_and_the_next_sweep_starts_where_it_ran_out", function()
    reset()
    for i = 1, 4 do
        local plate = "OFF" .. i
        owners[plate] = "char1:x"
        rows["offline:" .. plate] = car(plate, { props = { model = 100 } })
        drive(i, 600 + i, plate, 999)
    end
    drive(9, 609, "NPC", 5)
    Watch.sweep()
    eq(finds, 2)
    eq(#added, 2)
    Watch.sweep()
    eq(finds, 4)
    eq(#added, 4)
    eq(added[1].extra.reason, "model")
    eq(lookups, 0)
    Watch.sweep()
    eq(finds, 5)
    Watch.sweep()
    eq(finds, 5)
end)

test("a_car_with_no_owner_is_read_again_only_when_its_plate_changes", function()
    reset()
    drive(1, 610, "NPC", 5)
    Watch.sweep()
    eq(finds, 1)
    timer = timer + 3600000
    Watch.sweep()
    eq(finds, 1)
    world[610].plate = "SWAP"
    owners.SWAP = "char1:x"
    rows["offline:SWAP"] = car("SWAP")
    Watch.sweep()
    eq(finds, 2)
    eq(#added, 1)
    eq(added[1].extra.reason, "model")
end)

test("a_garage_car_is_checked_again_once_it_carries_another_plate", function()
    reset()
    drive(1, 620, "MINE", 100)
    issuedSet[620] = "MINE"
    Watch.sweep()
    eq(#added, 0)
    world[620].plate = "OTHER"
    rows.OTHER = car("OTHER", { stored = true })
    Watch.sweep()
    eq(added[1].extra.reason, "parked")
end)

test("late_joiners_are_not_starved_by_the_cap", function()
    reset()
    Config.Watch.MaxLookups, Config.Watch.Recheck = 1, 0
    owners.CLEAN = "char1:x"
    rows["offline:CLEAN"] = car("CLEAN", { props = { model = 100 } })
    drive(1, 621, "CLEAN", 100)
    for i = 2, 5 do
        drive(i, 620 + i, "N" .. i, 5)
    end
    for _ = 1, 5 do
        Watch.sweep()
    end
    Config.Watch.MaxLookups, Config.Watch.Recheck = 2, 300
    eq(finds, 5)
    eq(Watch.size(), 5)
end)

test("a_clean_car_is_checked_again_later_and_flagged_when_it_turns_bad", function()
    reset()
    rows.LATE = car("LATE", { props = { model = 100 } })
    drive(1, 801, "LATE", 100)
    Watch.sweep()
    eq(#added, 0)
    rows.LATE.stored = true
    Watch.sweep()
    eq(#added, 0)
    timer = timer + 301000
    Watch.sweep()
    eq(#added, 1)
    eq(added[1].extra.reason, "parked")
end)

test("the_same_driver_plate_and_reason_wait_out_the_cooldown_but_a_second_driver_is_written", function()
    reset()
    rows.DUP = car("DUP")
    drive(1, 901, "DUP", 100)
    drive(2, 902, "DUP", 100)
    Watch.sweep()
    eq(#added, 2)
    eq(#logged, 2)
    drive(1, 904, "DUP", 100)
    Watch.sweep()
    eq(#added, 2)
    eq(#fired, 3)
    timer = timer + 601000
    drive(1, 905, "DUP", 100)
    Watch.sweep()
    eq(#added, 3)
end)

test("a_batch_below_one_still_sweeps", function()
    reset()
    Config.Watch.Batch = 0
    rows.AAA = car("AAA")
    drive(1, 501, "AAA", 100)
    local ok = pcall(Watch.sweep)
    Config.Watch.Batch = 2
    eq(ok, true)
    eq(#added, 1)
end)

test("removed_cars_are_forgotten", function()
    reset()
    rows.GONE = car("GONE", { props = { model = 100 } })
    drive(1, 950, "GONE", 100)
    Watch.sweep()
    eq(Watch.size(), 1)
    Watch.forget(950)
    eq(Watch.size(), 0)
end)

test("off_does_nothing", function()
    reset()
    Config.Watch.Enabled = false
    rows.AAA = car("AAA")
    drive(1, 501, "AAA", 100)
    Watch.sweep()
    Config.Watch.Enabled = true
    eq(#added, 0)
end)
