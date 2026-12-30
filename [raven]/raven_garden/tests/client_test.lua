local G

function vector3(x, y, z) return { x = x, y = y, z = z } end
function joaat(text)
    local hash = 0
    for i = 1, #text do
        hash = (hash * 31 + text:byte(i)) & 0xFFFFFFFF
    end
    return hash
end
function GetGameTimer() return G.time end
function GetCurrentResourceName() return "raven_garden" end
function GetResourceState(name) return G.running[name] and "started" or "missing" end
function CreateThread(fn) G.threads[#G.threads + 1] = { co = coroutine.create(fn), wake = G.time } end
function Wait(ms) coroutine.yield(ms) end
function AddEventHandler(name, fn) G.handlers[name] = fn end
function RegisterNetEvent(name, fn) G.net[name], G.handlers[name] = true, fn end
function TriggerServerEvent(name, ...) G.sent[#G.sent + 1] = table.pack(name:match("^raven_garden:(.+)$"), ...) end
function TriggerEvent(_, text, kind) G.notes[#G.notes + 1] = { text, kind } end
function RegisterCommand(name, fn) G.commands[name] = fn end
function RegisterKeyMapping(name, _, _, key) G.keys[name] = key end
function RegisterNUICallback(name, fn) G.page[name] = fn end
function SendNUIMessage(message) G.messages[#G.messages + 1] = message end
function GetControlInstructionalButton() return "t_K" end
function IsPauseMenuActive() return G.paused or false end
function PlayerPedId() return 1 end
function GetEntityCoords() return G.at end
function GetEntityForwardVector() return vector3(1.0, 0.0, 0.0) end
function GetEntitySpeed() return G.speed or 0.0 end
function GetVehiclePedIsIn() return G.vehicle or 0 end
function IsEntityDead() return G.dead and 1 or false end
function GetScreenCoordFromWorldCoord(x) return G.behind and 0 or 1, 0.5 + x / 1000, 0.5 end
function StartExpensiveSynchronousShapeTestLosProbe(x, y) return { x = x, y = y } end
function GetShapeTestResultIncludingMaterial(ray)
    return 2, G.hole and 0 or 1, vector3(ray.x, ray.y, 0.0), vector3(0.0, 0.0, G.normal or 1.0), G.material or 1333033863, 0
end
function GetWaterHeight() return G.water and 1 or false, G.water or 0.0 end
function IsModelInCdimage(model) return not G.missing[model] and 1 or false end
function RequestModel(model) G.models[model] = true end
function HasModelLoaded(model) return G.models[model] and 1 or false end
function SetModelAsNoLongerNeeded() end
function GetModelDimensions() return vector3(-0.5, -0.5, -0.2), vector3(0.5, 0.5, 0.8) end
function CreateObjectNoOffset(model, x, y, z, network)
    G.made = G.made + 1
    G.objects[G.made] = { model = model, x = x, y = y, z = z, network = network }
    return G.made
end
function DoesEntityExist(object) return G.objects[object] and 1 or false end
function DeleteEntity(object) G.objects[object] = nil end
function SetEntityCollision() end
function FreezeEntityPosition() end
function SetEntityRotation(object, lean) G.objects[object].lean = lean end
function DrawMarker() G.dots = G.dots + 1 end
function TaskStartScenarioInPlace(_, name) G.scenario = name end
function ClearPedTasks() G.scenario = nil end
function RequestAnimDict() end
function HasAnimDictLoaded() return true end
function TaskPlayAnim() end
function RemoveAnimDict() end
function GetPedBoneIndex(_, bone) return bone end
function CreateObject() G.made = G.made + 1 G.objects[G.made] = {} return G.made end
function AttachEntityToEntity() end

exports = setmetatable({
    raven_core = { getSharedObject = function()
        return { IsPlayerLoaded = function() return true end, GetPlayerData = function()
            G.asked = G.asked + 1
            local list = {}
            for name, count in pairs(G.bag) do
                list[#list + 1] = { name = name, count = count }
            end
            return { inventory = list }
        end }
    end, GetItemPieces = function(_, known)
        assert(G.pieces, "No such export in resource raven_core")
        if known == "v1" then return nil, "v1" end
        return G.pieces, "v1"
    end },
    raven_notify = {
        progress = function(_, options)
            G.progress = options
            local ends = G.time + options.duration
            while G.progress and G.time < ends do
                Wait(50)
            end
            local done = G.progress ~= nil
            G.progress = nil
            return done
        end,
        cancelProgress = function() G.cancelled = (G.cancelled or 0) + 1 G.progress = nil end,
    },
}, { __call = function(_, name, fn) G.api[name] = fn end })

local function boot(change)
    G = {
        time = 100000, threads = {}, running = { raven_notify = true }, handlers = {}, net = {}, sent = {}, notes = {}, commands = {}, keys = {}, page = {}, messages = {}, api = {},
        missing = {}, models = {}, objects = {}, made = 0, dots = 0, asked = 0, at = vector3(0.0, 0.0, 1.0), bag = { farm_seed_cabbage = 2, tool_wateringcan_3 = 1, farm_fert = 1 },
    }
    local manifest = __read("raven_garden/fxmanifest.lua")
    for _, block in ipairs({ "shared_scripts", "client_scripts" }) do
        for path in manifest:match(block .. "%s*(%b{})"):gmatch('"([^"]+)"') do
            if path == "shared/domain/check.lua" and change then
                change(Config)
            end
            load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_garden/" .. path)
        end
    end
    G.page.ready({}, function(setup) G.setup = setup end)
end

--@ Runs in steps of 50 ms. A frame loop comes once in each of them
local function run(ms)
    local stop = G.time + ms
    while G.time < stop do
        for _, thread in ipairs(G.threads) do
            if coroutine.status(thread.co) ~= "dead" and thread.wake <= G.time then
                local ok, wait = coroutine.resume(thread.co)
                assert(ok, wait)
                thread.wake = G.time + (wait or 0)
            end
        end
        G.time = G.time + 50
    end
end

--@ An event from the server. The game only hands it to a resource that said it takes it from there
local function net(name, ...)
    assert(G.net[name], name .. " is not a net event")
    local args = table.pack(...)
    CreateThread(function()
        G.handlers[name](table.unpack(args, 1, args.n))
    end)
    run(50)
end

local function event(name, ...)
    net("raven_garden:" .. name, ...)
end

local NOW <const> = 1798000000

local function wire(plant)
    return GardenWire.pack({
        id = plant.id, kind = plant.kind or 1, food = plant.food or 0, x = plant.x or 1.0, y = plant.y or 0.0, z = 0.0, heading = 64, number = plant.number or 7,
    }, plant.grown or 0, plant.at or NOW, plant.water or 0)
end

--@ The answer to the first question, with these plants
local function area(...)
    local parts = {}
    for i, plant in ipairs({ ... }) do
        parts[i] = wire(plant)
    end
    event("area", 0, 0, NOW, 0, 7, table.concat(parts))
    run(1000)
end

local function last(action)
    for i = #G.messages, 1, -1 do
        if G.messages[i].action == action then
            return G.messages[i]
        end
    end
end

local function sent(name)
    for i = #G.sent, 1, -1 do
        if G.sent[i][1] == name then
            return G.sent[i]
        end
    end
end

local function press(name)
    G.commands["+garden" .. name]()
    run(50)
end

local function count(list)
    local n = 0
    for _ in pairs(list) do n = n + 1 end
    return n
end

test("asks_only_when_the_square_changes", function()
    boot()
    run(1000)
    eq({ #G.sent, G.sent[1] }, { 1, table.pack("look", 0, 0) })
    area()
    run(5000)
    G.at = vector3(-7.0, 0.0, 1.0)
    run(2000)
    eq(#G.sent, 1, "a step over the edge is not worth it")
    G.at = vector3(-9.0, 0.0, 1.0)
    run(1000)
    eq(G.sent[2], table.pack("look", -1, 0))
    G.at, G.speed = vector3(5000.0, 0.0, 1.0), 60.0
    run(10000)
    eq(#G.sent, 2, "nobody looks at plants from a jet")
    G.speed = 0.0
    run(5000)
    eq(#G.sent, 4, "without an answer it asks again after a while")
end)

test("draws_the_closest_and_takes_them_away", function()
    boot(function(c) c.Draw.most, c.Draw.each = 3, 2 end)
    run(500)
    local plants = {}
    for i = 1, 5 do
        plants[i] = { id = i, x = i * 5.0, water = 900 }
    end
    event("area", 0, 0, NOW, 0, 7, wire(plants[1]) .. wire(plants[2]) .. wire(plants[3]) .. wire(plants[4]) .. wire(plants[5]))
    run(500)
    eq(count(G.objects), 2, "a few at a time")
    run(2000)
    eq({ count(G.objects), G.objects[1].x, G.objects[1].network }, { 3, 5.0, false })
    G.at = vector3(30.0, 0.0, 1.0)
    run(3000)
    local far = 0
    for _, object in pairs(G.objects) do far = far + (object.x < 15 and 1 or 0) end
    eq({ count(G.objects), far }, { 3, 0 })
    event("gone", 5)
    run(1000)
    eq({ count(G.objects), #G.api.getNear(100) }, { 3, 4 })
    event("area", 10, 10, NOW, 0, 7, "")
    run(1000)
    eq({ count(G.objects), #G.api.getNear(100) }, { 0, 0 }, "left behind")
end)

test("a_plant_grows_out_of_the_ground", function()
    boot()
    run(500)
    area({ id = 1, water = 900 })
    eq({ G.objects[1].z, G.objects[1].lean }, { 0.0 + 0.2 - 0.75, 0.0 }, "a quarter of it stands out")
    G.time = G.time + 1260000
    run(1000)
    eq({ count(G.objects), G.objects[2].lean }, { 1, 16.0 }, "dry, and it leans")
    event("plant", NOW + 1262, 0, wire({ id = 1, grown = 3600000, at = NOW + 1262 }))
    run(1000)
    eq({ count(G.objects), G.objects[3].z, G.objects[3].lean }, { 1, 0.2, 0.0 }, "grown, all of it, and never dry")
end)

test("a_model_that_is_missing_holds_nothing_up", function()
    boot()
    G.missing[joaat("prop_veg_crop_03_cab")] = true
    run(500)
    local said, real = 0, print
    print = function() said = said + 1 end
    area({ id = 1 }, { id = 2, kind = 2, x = 2.0 })
    run(5000)
    print = real
    eq({ count(G.objects), said }, { 1, 1 })
end)

test("dots_over_what_is_ready_or_dry", function()
    boot()
    run(500)
    area({ id = 1, water = 900 })
    eq(G.dots, 0)
    event("plant", NOW + 1, 0, wire({ id = 1, water = 0 }))
    run(1000)
    eq(G.dots > 0, true)
    G.at = vector3(20.0, 0.0, 1.0)
    run(1000)
    local before = G.dots
    run(1000)
    eq(G.dots, before, "the loop ends")
    G.at = vector3(0.0, 0.0, 1.0)
    run(1000)
    eq(G.dots > before, true)
    event("gone", 1)
    before = G.dots
    run(1000)
    eq(G.dots <= before + 1, true, "nothing hangs over the empty ground")
    boot(function(c) c.Features.effects = false end)
    run(500)
    area({ id = 1, water = 0 })
    eq({ G.dots, G.objects[1].lean }, { 0, 0.0 })
end)

test("the_plate_says_what_there_is_to_do", function()
    boot()
    eq({ G.setup.kinds, G.setup.keys.use, G.setup.fertiliser }, { { "Cabbage", "Corn", "Pumpkin" }, "K", true })
    run(500)
    area({ id = 1, water = 300, grown = 1800000 })
    local plate = last("plate").plate
    eq(plate, { id = 1, percent = 50, ready = false, dry = false, water = 34, left = 29, kind = 1, food = 0, other = false, use = true, text = "do_water", feed = true })
    eq({ last("plate").x, last("plate").y, last("at") }, { 0.501, 0.5 }, "it brings its place along")
    local many = #G.messages
    run(1000)
    eq(#G.messages - many <= 1, true, "nothing new, nothing sent")
    event("plant", NOW + 2, 0, wire({ id = 1, grown = 3600000 }))
    run(500)
    eq({ last("plate").plate.text, last("plate").plate.left, last("plate").plate.feed }, { "do_harvest", 0, false })
    G.at = vector3(5.0, 0.0, 1.0)
    run(500)
    eq(last("plate").plate, nil)
    G.at = vector3(0.0, 0.0, 1.0)
    run(500)
    eq(last("plate").plate ~= nil, true)
    G.vehicle = 5
    run(500)
    eq(last("plate").plate, nil, "not in a car")
    G.vehicle, G.paused = nil, true
    run(500)
    eq(last("plate").plate, nil, "not over the menu of the game")
end)

test("what_the_plate_offers", function()
    local settings
    local function offer(look, has, change)
        boot(change)
        settings = GardenField.settings
        look.kind = settings.kinds[1]
        look.food = look.food or 0
        return { GardenTarget.offer(settings, look, has) }
    end
    local full <const>, need <const> = 900, 3600000
    local all = { water = true, can = true, food = true }
    eq(offer({ mine = true, grown = need, water = 0 }, all), { 4, "do_harvest", false })
    eq(offer({ grown = need, water = 0 }, all), { nil, nil, false })
    eq(offer({ grown = need, water = 0 }, all, function(c) c.Features.theft = true end), { 4, "do_steal", false })
    eq(offer({ grown = 0, water = 0 }, all, function(c) c.Features.help = false end), { nil, nil, false })
    eq(offer({ grown = 0, water = full }, all), { nil, nil, true })
    eq(offer({ grown = 0, water = 0, food = 1 }, all), { 2, "do_water", false })
    eq(offer({ grown = 0, water = 0 }, { can = true }), { nil, "can_empty", false })
    eq(offer({ grown = 0, water = 0 }, {}), { nil, "can_none", false })
end)

test("the_key_does_the_next_thing", function()
    boot()
    run(500)
    area({ id = 5, water = 0 })
    press("use")
    eq(sent("begin"), table.pack("begin", 2, 5, nil))
    press("use")
    eq(#G.sent, 2, "it is asked already")
    event("work", 11, 2, 3500)
    run(500)
    eq({ G.progress.label, G.progress.duration, last("plate").plate, G.api.getWork() }, { "Watering", 3500, nil, "water" })
    run(3500)
    eq({ sent("done"), G.progress }, { table.pack("done", 11) })
    event("over", 11)
    run(500)
    eq({ G.api.getWork(), G.cancelled, last("plate").plate ~= nil }, { nil, nil, true })
    press("feed")
    eq(sent("begin"), table.pack("begin", 3, 5, GardenField.settings.foodOf.farm_fert))
    event("work", 0)
    eq(G.api.getWork(), nil, "the server said no")
end)

test("stopping", function()
    boot()
    run(500)
    area({ id = 5, water = 0 })
    press("use")
    event("work", 11, 2, 3500)
    run(500)
    press("stop")
    eq({ sent("stop") ~= nil, G.cancelled, G.api.getWork(), G.notes[1][1] }, { true, 1, nil, "You stopped" })
    press("use")
    event("over", 11)
    eq(G.api.getWork(), "water", "the end of the old one does not end the new one")
    event("work", 12, 2, 3500)
    G.dead = true
    run(500)
    eq({ G.api.getWork(), sent("done") }, {})
    G.dead, G.sent = nil, {}
    event("work", 13, 2, 3500)
    eq({ G.sent[1], #G.sent }, { table.pack("stop"), 1 }, "nobody asked for this one")
end)

test("without_raven_notify_the_plate_shows_the_work", function()
    boot()
    G.running = {}
    run(500)
    area({ id = 5, water = 0 })
    press("use")
    event("work", 11, 2, 3500)
    run(100)
    eq(last("plate").plate, { id = 5, work = "Watering", duration = 3500 })
    run(3500)
    eq(sent("done"), table.pack("done", 11))
end)

test("seeds_from_the_bag", function()
    boot()
    run(500)
    area()
    event("use", 1, 1)
    eq(sent("begin"), table.pack("begin", 1, 1, 100, 0, 0, 1333033863))
    event("work", 0)
    G.material = 5
    event("use", 1, 1)
    G.material, G.normal = nil, 0.5
    event("use", 1, 1)
    G.normal, G.hole = nil, true
    event("use", 1, 1)
    eq({ #G.sent, G.notes[1][1], G.notes[2][1], G.notes[3][1] }, { 2, "Nothing grows on this ground", "There is no room in front of you", "There is no room in front of you" })
    event("use", 2, 3)
    eq(G.notes[4][1], "There is no plant close enough")
end)

test("a_can_that_is_not_empty_is_filled_away_from_plants", function()
    boot()
    run(500)
    area()
    G.water = -0.4
    event("use", 2, 3)
    eq(sent("begin"), table.pack("begin", 5, 0, 3))
    event("work", 0)
    area({ id = 5, water = 0 })
    event("use", 2, 3)
    eq(sent("begin"), table.pack("begin", 2, 5, 3), "at a plant it waters")
end)

test("no_answer_at_the_end_lets_go", function()
    boot()
    run(500)
    area({ id = 5, water = 0 })
    press("use")
    event("work", 11, 2, 3500)
    run(4000)
    eq({ sent("done"), G.api.getWork() }, { table.pack("done", 11), "water" })
    run(10500)
    eq({ sent("stop") ~= nil, G.api.getWork(), G.notes[#G.notes][1] }, { true, nil, Config.Locale.failed })
end)

test("a_can_the_core_counts_is_a_can", function()
    boot()
    local all = GardenField.settings.features
    G.pieces = { tool_can__0_2 = { base = "tool_can", left = 2, max = 5 }, other__0_1 = { base = "other", left = 1, max = 1 } }
    G.bag = { tool_can__0_2 = 1, other__0_1 = 1 }
    GardenPlate.bag(true)
    local counts, list = Config.FrameworkBag("tool_can")
    eq({ counts.tool_can__0_2, #list, list[1].left, list[1].max, list[1].count, all ~= nil }, { 1, 1, 2, 5, 1, true })
    counts, list = Config.FrameworkBag("tool_can")
    eq(#list, 1, "also when nothing new is sent")
    eq(#select(2, Config.FrameworkBag()), 0)
end)

test("filling_the_can", function()
    boot(function(c) c.WaterPlaces = { { coords = vector3(20.0, 0.0, 1.0), radius = 2.0, label = "Well" } } end)
    run(500)
    area()
    eq({ G.api.refill(), G.notes[1][1] }, { false, "There is no water here" })
    G.water = -0.4
    event("use", 5, 0)
    eq(sent("begin"), table.pack("begin", 5, 0, 0))
    event("work", 0)
    G.water = -9.0
    eq(G.api.refill(), false, "far below")
    G.at = vector3(20.0, 0.0, 1.0)
    run(1000)
    eq(last("plate").plate, { id = -1, place = 1, use = true, text = "do_refill" })
    press("use")
    eq(sent("begin"), table.pack("begin", 5, 1, nil))
end)

test("rain_is_the_same_as_on_the_server", function()
    boot()
    run(500)
    area({ id = 1 })
    event("rain", NOW + 2, 0)
    G.time = G.time + 600000
    run(500)
    local percent = G.api.getTarget().percent
    eq({ percent >= 16 and percent <= 17, G.api.getTarget().water }, { true, 900 })
    event("rain", NOW + 2, NOW + 602)
    G.time = G.time + 3600000
    run(500)
    eq({ G.api.getTarget().percent, G.api.getTarget().water }, { 41, 0 })
end)

test("another_dimension_logout_and_a_restart_of_the_server", function()
    boot()
    run(500)
    area({ id = 1, water = 10 })
    event("area", 0, 0, NOW, 0, 0, "")
    run(1000)
    eq({ count(G.objects), #G.sent }, { 0, 1 })
    area({ id = 1, water = 10 })
    eq(count(G.objects), 1)
    event("ready")
    run(1000)
    eq({ count(G.objects), sent("look"), #G.sent }, { 0, table.pack("look", 0, 0), 2 })
    area({ id = 1, water = 10 })
    net("esx:onPlayerLogout")
    run(5000)
    eq({ count(G.objects), #G.sent, last("plate").plate }, { 0, 2 })
    net("esx:playerLoaded")
    run(500)
    eq(#G.sent, 3)
    area({ id = 1, water = 10 })
    net("esx:playerLoaded")
    eq({ #G.api.getNear(50), count(G.objects) }, { 0, 0 }, "another character without a logout in between")
    run(500)
    eq(#G.sent, 4, "asks again in the same square")
    area({ id = 1, water = 10 })
    G.handlers.onResourceStop("raven_garden")
    eq(count(G.objects), 0)
end)

test("in_another_dimension_it_asks_now_and_then", function()
    boot()
    run(500)
    event("area", 0, 0, NOW, 0, 0, "")
    run(14000)
    eq(#G.sent, 1)
    run(2000)
    eq(#G.sent, 2, "nobody tells when a script brings the player back")
    area({ id = 1 })
    run(40000)
    eq(#G.sent, 2, "back again it asks no more")
end)

test("what_is_off_has_no_key_and_no_plate", function()
    boot(function(c)
        for name in pairs(c.Features) do
            c.Features[name] = false
        end
    end)
    run(500)
    area({ id = 1, water = 0 })
    eq({ G.commands["+gardenfeed"], G.commands.gardenground, last("plate"), G.setup.fertiliser }, { nil, nil, nil, false })
    press("use")
    eq(sent("begin"), table.pack("begin", 2, 1, nil), "the key still works without the plate")
end)
