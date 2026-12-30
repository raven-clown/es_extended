--@ The client in memory: a clock, players around the own one, what the page and the server get

local C
local threads, now = {}, 0

local V = {}
V.__index = V
V.__sub = function(a, b)
    return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = 0.0 }, V)
end
V.__len = function(v)
    return math.sqrt(v.x * v.x + v.y * v.y)
end
local function at(x, y)
    return setmetatable({ x = x + 0.0, y = (y or 0) + 0.0, z = 0.0 }, V)
end

local function resume(co)
    local ok, wake = coroutine.resume(co)
    if not ok then
        error(wake, 0)
    end
    if coroutine.status(co) ~= "dead" then
        threads[#threads + 1] = { co = co, wake = wake }
    end
end

local function run(ms)
    local stop = now + ms
    while true do
        local nextAt
        for _, thread in ipairs(threads) do
            nextAt = nextAt and math.min(nextAt, thread.wake) or thread.wake
        end
        if not nextAt or nextAt > stop then
            now = stop
            return
        end
        now = math.max(now, nextAt)
        local due, rest = {}, {}
        for _, thread in ipairs(threads) do
            table.insert(thread.wake <= now and due or rest, thread)
        end
        threads = rest
        for _, thread in ipairs(due) do
            resume(thread.co)
        end
    end
end

local function nothing() end

local exported = {}

--@ keep = { kvp, work = what the phone knows, locked }. Without work the phone knows nothing
local function boot(change, keep)
    threads, now, exported = {}, 100000, {}
    C = {
        events = {}, nui = {}, commands = {}, keys = {}, sent = {}, page = {}, told = {}, blocked = {}, bars = {}, played = 0, disabled = 0,
        started = { raven_inventory = true, raven_phone = true, raven_hold = true }, players = {}, vehicles = {}, kvp = {}, pressed = {},
        x = 0, blips = {}, drawn = 0, counting = {}, work = keep and keep.work, locked = keep and keep.locked,
    }
    if keep then
        C.kvp = keep.kvp or C.kvp
    end
    AddBlipForRadius = function(x, _, _, radius)
        C.blips[#C.blips + 1] = { x = x, radius = radius }
        return #C.blips
    end
    AddBlipForCoord = function(x)
        C.blips[#C.blips + 1] = { x = x }
        return #C.blips
    end
    RemoveBlip = function(blip) C.blips[blip].gone = true end
    SetBlipColour, SetBlipAlpha, SetBlipSprite, SetBlipScale, SetBlipAsShortRange = nothing, nothing, nothing, nothing, nothing
    BeginTextCommandSetBlipName, AddTextComponentSubstringPlayerName, EndTextCommandSetBlipName = nothing, nothing, nothing
    DrawMarker = function() C.drawn = C.drawn + 1 end
    GetCurrentResourceName = function() return "raven_police" end
    GetGameTimer = function() return now end
    CreateThread = function(fn) resume(coroutine.create(fn)) end
    Wait = function(ms) coroutine.yield(now + math.max(ms, 1)) end
    SetTimeout = function(ms, fn)
        threads[#threads + 1] = { co = coroutine.create(fn), wake = now + ms }
    end
    AddEventHandler = function(name, fn)
        C.events[name] = C.events[name] or {}
        table.insert(C.events[name], fn)
    end
    RegisterNetEvent = function(name, fn)
        if fn then
            AddEventHandler(name, fn)
        end
    end
    TriggerEvent = function(name, ...)
        for _, fn in ipairs(C.events[name] or {}) do
            local args = table.pack(...)
            CreateThread(function() fn(table.unpack(args, 1, args.n)) end)
        end
    end
    TriggerServerEvent = function(name, ...)
        C.sent[#C.sent + 1] = { name:gsub("raven_police:", ""), ... }
    end
    RegisterNUICallback = function(name, fn) C.nui[name] = fn end
    SendNUIMessage = function(message) C.page[#C.page + 1] = message end
    SetNuiFocus = function(on) C.focus = on end
    RegisterCommand = function(name, fn) C.commands[name] = fn end
    RegisterKeyMapping = function(name, _, _, key) C.keys[name] = key end
    GetControlInstructionalButton = function() return "t_" end
    joaat = function() return 7 end
    vector3 = at
    vector4 = function(x, y, z, w) return { x = x, y = y, z = z, w = w } end
    DoScreenFadeOut = function() C.dark = true end
    DoScreenFadeIn = function() C.dark = false end
    FreezeEntityPosition = function(_, on) C.frozen = on end
    SetEntityCoordsNoOffset = function(_, x, y) C.stood = { x, y } end
    HasCollisionLoadedAroundEntity = function() return C.ground end
    RequestCollisionAtCoord, ClearPedTasksImmediately = nothing, nothing
    IsPauseMenuActive = function() return C.paused end
    PlayerId = function() return 0 end
    PlayerPedId = function() return 1000 end
    GetActivePlayers = function()
        local out = { 0 }
        for index in pairs(C.players) do
            out[#out + 1] = index
        end
        return out
    end
    GetPlayerPed = function(player) return 1000 + player end
    GetPlayerServerId = function(player) return player + 10 end
    GetPlayerFromServerId = function(id) return C.players[id - 10] and id - 10 or -1 end
    GetEntityCoords = function(entity)
        local one = C.players[entity - 1000] or C.vehicles[entity]
        return one and at(one.x) or at(C.x)
    end
    IsPedInAnyVehicle = function(ped)
        if ped == 1000 then
            return C.driving == true
        end
        return (C.players[ped - 1000] or {}).car ~= nil
    end
    GetVehiclePedIsIn = function(ped) return (C.players[ped - 1000] or {}).car or 0 end
    Player = function(id) return { state = { cuffed = (C.players[id - 10] or {}).cuffed } } end
    GetGamePool = function()
        local out = {}
        for entity in pairs(C.vehicles) do
            out[#out + 1] = entity
        end
        return out
    end
    NetworkGetEntityIsNetworked = function() return true end
    NetworkGetNetworkIdFromEntity = function(entity) return entity * 10 end
    GetStreetNameAtCoord = function() return 5 end
    GetStreetNameFromHashKey = function() return "Alta Street" end
    GetResourceKvpString = function(name) return C.kvp[name] end
    SetResourceKvp = function(name, value) C.kvp[name] = value end
    SetNewWaypoint = function(x, y) C.waypoint = { x, y } end
    PlaySoundFrontend = nothing
    DisableControlAction = function() C.disabled = C.disabled + 1 end
    IsDisabledControlJustPressed = function(_, control)
        local hit = C.pressed[control]
        C.pressed[control] = nil
        return hit
    end
    DisablePlayerFiring, SetEnableHandcuffs, SetCurrentPedWeapon, RequestAnimDict, RemoveAnimDict = nothing, nothing, nothing, nothing, nothing
    TaskTurnPedToFaceEntity, SetEntityHeading, GetEntityHeading, StopAnimTask = nothing, nothing, nothing, nothing
    GetSelectedPedWeapon = function() return 7 end
    IsEntityDead, IsPedRagdoll, IsEntityPlayingAnim = nothing, nothing, function() return C.played > 0 end
    HasAnimDictLoaded = function() return true end
    TaskPlayAnim = function() C.played = C.played + 1 end
    GetResourceState = function(name) return C.started[name] and "started" or "missing" end
    exports = setmetatable({}, {
        __call = function(_, name, fn) exported[name] = fn end,
        __index = function(_, resource)
            return {
                block = function(_, on) C.blocked[resource] = on end,
                isCarrying = function() return C.carrying == true end,
                isCarried = function() return false end,
                progress = function(_, options)
                    C.bars[#C.bars + 1] = options
                    local ends = now + options.duration
                    while now < ends and not C.cancelled do
                        Wait(50)
                    end
                    return not C.cancelled
                end,
                cancelProgress = function() C.cancelled = true end,
                countdown = function(_, options)
                    C.counting[#C.counting + 1] = options
                    return options.id
                end,
                stopCountdown = function(_, id) C.stopped = id end,
                getWork = function(_, key)
                    if C.work then
                        return C.pause and 15 or C.work[key] or 0, C.work[key] or 0
                    end
                end,
                setWork = function(_, list, bits)
                    if C.locked then
                        return false
                    end
                    for _, key in ipairs(list) do
                        C.work[key] = bits
                    end
                    TriggerEvent("raven_phone:work")
                    return true
                end,
                choseWork = function() return next(C.work) ~= nil end,
                canCallBack = function() return C.phone == true end,
                callBack = function(_, service, case)
                    C.called = { service, case }
                    return true
                end,
            }
        end,
    })
    RavenAct = { start = function() return { stop = nothing } end }
    Config = nil
    for _, path in ipairs({
        "raven_lib/shared/domain/notice.lua", "raven_lib/shared/domain/row.lua", "raven_lib/adapters/hooks.lua", "raven_police/config/config.general.lua",
        "raven_police/config/config.locale.lua", "raven_police/config/config.events.lua", "raven_police/config/config.features.lua", "raven_police/config/config.jobs.lua",
        "raven_police/config/config.cuffs.lua", "raven_police/config/config.actions.lua", "raven_police/config/config.board.lua",
        "raven_police/config/config.charges.lua", "raven_police/config/config.jail.lua", "raven_police/config/config.records.lua",
        "raven_police/config/config.curfew.lua",
    }) do
        load_module(path)
    end
    if change then
        change()
    end
    for _, path in ipairs({ "features", "rights", "wire", "settings", "book", "ring" }) do
        load_module(("raven_police/shared/domain/%s.lua"):format(path))
    end
    Config.FrameworkLoaded = function() return true end
    Config.FrameworkJob = function(job) return job or { name = "police", grade = 2, onDuty = true } end
    Config.FrameworkWeaponLabel = function(hash) return "weapon " .. hash end
    Config.FrameworkMenu = function(_, data, submit)
        C.menu, C.submit = data, submit
        return true
    end
    Config.FrameworkMenuOpen = function() return C.menu ~= nil end
    Config.FrameworkMenuClose = function() C.menu = nil end
    Config.FrameworkInput = function(_, _, submit)
        C.typed = submit
        return C.dialog ~= false
    end
    Config.FrameworkInputClose = function() C.typed = nil end
    load_module("raven_police/config/functions/config.functions.client.lua")
    load_module("raven_police/config/functions/config.phone.client.lua")
    Config.Hooks.Notify = function(_, _, code) C.told[#C.told + 1] = code end
    C.started.raven_notify = true
    for _, path in ipairs({ "me", "keys", "screen", "people", "cuffs", "alerts", "window", "card", "jail", "count", "curfew", "actions", "menu", "main" }) do
        load_module(("raven_police/client/%s.lua"):format(path))
    end
    TriggerEvent("onClientResourceStart", "raven_police")
    C.nui.ready({}, function(config) C.config = config end)
    C.sent = {}
end

local function fire(name, ...)
    TriggerEvent("raven_police:" .. name, ...)
end

local function job(name, grade, onDuty)
    TriggerEvent(Config.EventRoute.setJob, { name = name, grade = grade, onDuty = onDuty })
end

--@ How often the server was told, and the last one
local function sent(name)
    local count, last = 0, nil
    for _, message in ipairs(C.sent) do
        if message[1] == name then
            count, last = count + 1, message
        end
    end
    return count, last
end

local function ops()
    local out = {}
    for _, message in ipairs(C.sent) do
        if message[1] == "op" then
            out[#out + 1] = PoliceWire.OPS[message[2]]
        end
    end
    return table.concat(out, " ")
end

local function shown(action)
    local count, last = 0, nil
    for _, message in ipairs(C.page) do
        if message.action == action then
            count, last = count + 1, message.value
        end
    end
    return last, count
end

local function ids(list)
    local out = {}
    for i, action in ipairs(list) do
        out[i] = action.id
    end
    return table.concat(out, " ")
end

local function alert(id, n, more)
    local case = { id = id, n = n, kind = 2, x = 300, y = 0, z = 0 }
    for key, value in pairs(more or {}) do
        case[key] = value
    end
    return PoliceWire.alert.pack(case)
end

local function full()
    return { full = true, now = 1, me = { 10, true, true, true, true, false, true, true, true, false, true, false }, moves = {}, officers = {}, latest = {}, cases = { PoliceWire.case.pack({ id = 1, n = 1, kind = 2, x = 1, y = 2, at = 1, till = 9, count = 1, weapon = 55, crew = {} }) } }
end

test("getActions has what the job may do, in the order of the menu, and nothing off duty", function()
    boot()
    eq(ids(exported.getActions()), "card cuff escort vehicle search owner impound curfew board")
    job("council", 0, true)
    eq(ids(exported.getActions()), "card escort search")
    job("police", 2, false)
    eq({ #exported.getActions(), exported.act("card") }, { 0, false })
    job("taxi", 9, true)
    eq({ #exported.getActions(), exported.act("card"), exported.act("nothing") }, { 0, false, false })
end)

test("what is off or needs a resource that is not running is not in the list", function()
    boot(function()
        for _, name in ipairs({ "owner", "board", "charge", "jail", "records" }) do
            Config.Features[name] = false
        end
    end)
    C.started.raven_hold, C.started.raven_inventory = nil, nil
    eq(ids(exported.getActions()), "card cuff vehicle impound curfew")
    eq({ exported.act("owner"), exported.openBoard(), C.commands.cases == nil }, { false, false, true })
end)

test("the closest one is meant, and nobody when they are too far", function()
    boot()
    C.players = { [1] = { x = 1.4 }, [2] = { x = 1.0 }, [3] = { x = 40.0 } }
    eq(exported.act("cuff"), true)
    eq({ sent("do") }, { 1, { "do", PoliceWire.DOES.cuff, 12 } })
    C.players[2].cuffed = true
    exported.act("cuff")
    eq({ select(2, sent("do"))[2], select(2, sent("do"))[3] }, { PoliceWire.DOES.uncuff, 12 })
    C.players = { [3] = { x = 40.0 } }
    exported.act("cuff")
    eq({ (sent("do")), C.told }, { 2, { "nobody" } })
end)

test("the vehicle entry puts in who walks in handcuffs, and takes out who sits in it", function()
    boot()
    C.vehicles = { [500] = { x = 2.0 } }
    C.players = { [1] = { x = 1.0, cuffed = true } }
    exported.act("vehicle")
    eq({ sent("do") }, { 1, { "do", PoliceWire.DOES.enter, 11, 5000 } })
    C.players[1].car = 500
    exported.act("vehicle")
    eq({ select(2, sent("do"))[2], select(2, sent("do"))[3] }, { PoliceWire.DOES.exit, 11 })
    C.players = { [1] = { x = 1.0 } }
    exported.act("vehicle")
    C.vehicles = {}
    exported.act("vehicle")
    eq({ (sent("do")), C.told }, { 2, { "nobody_cuffed", "no_vehicle" } })
end)

test("the menu shows the key, how many cases wait, and closes with the same key", function()
    boot()
    eq({ C.keys.police, C.keys.cuff, C.keys.cases }, { C.keys.police, "J", "F5" })
    fire("open", { alert(1, 1), alert(2, 2, { taken = "Kim" }) })
    eq(exported.openMenu(), true)
    local right = {}
    for _, row in ipairs(C.menu.elements) do
        right[row.value] = row.right
    end
    eq({ right.cuff, right.board, right.card }, { "J", Config.Locale.menu_waiting:format(1), nil })
    eq({ exported.openMenu(), C.menu == nil }, { false, true })
    exported.openMenu()
    C.submit("board")
    eq({ ops(), C.menu == nil }, { "open", true })
end)

test("the council has a menu of its own, ours stays closed", function()
    boot()
    job("council", 3, true)
    eq({ exported.openMenu(), C.menu == nil }, { false, true })
end)

test("the window opens with the answer of the server and closes on both sides", function()
    boot()
    exported.openBoard()
    eq(C.focus, nil)
    fire("board", full())
    local board = shown("board")
    eq({ C.focus, board.cases[1].street, board.cases[1].weapon }, { true, "Alta Street", "weapon 55" })
    exported.openBoard()
    eq({ C.focus, shown("board"), ops() }, { false, false, "open close" })
end)

test("whoever asked for help on the phone is called back from the case, the window makes room for the phone", function()
    local function look(phone)
        boot()
        C.phone = phone
        exported.openBoard()
        local service
        for i, kind in ipairs(PoliceMe.book.settings.kinds) do
            service = kind.service and i or service
        end
        local board = full()
        board.cases = PoliceWire.case.packAll({
            { id = 7, n = 1, kind = service, x = 1.0, y = 0.0, at = 1, till = 900, count = 1, call = true }, { id = 8, n = 2, kind = service, x = 1.0, y = 0.0, at = 1, till = 900, count = 1 },
        })
        fire("board", board)
        return shown("board").cases
    end
    eq({ look(false)[1].call }, {})
    local cases = look(true)
    eq({ cases[1].call, cases[2].call }, { "police", nil })
    C.nui.callBack({ service = "police", id = 7 }, nothing)
    eq({ C.called, C.focus, (shown("board")) }, { { "police", 7 }, false, false })
    C.called = nil
    C.nui.callBack({ service = "police", id = 7 }, nothing)
    eq(C.called, nil)
end)

test("closed before the answer came: nothing opens and the server knows", function()
    boot()
    exported.openBoard()
    exported.openBoard()
    fire("board", full())
    eq({ C.focus, shown("board"), ops() }, { nil, nil, "open close close" })
end)

test("without an answer the key works again after a moment", function()
    boot()
    exported.openBoard()
    run(3500)
    eq(exported.openBoard(), true)
    fire("board", full())
    eq({ C.focus, ops() }, { true, "open open" })
end)

test("handcuffs, a fall and another job close the window", function()
    for _, how in ipairs({ function() fire("cuffs", true) end, function() TriggerEvent("raven_ambulance:state", true) end, function() job("taxi", 0, true) end }) do
        boot()
        exported.openBoard()
        fire("board", full())
        how()
        eq({ C.focus, ops() }, { false, "open close" })
    end
end)

test("a page that never comes is an error after a while, and a late one is ignored", function()
    boot()
    exported.openBoard()
    fire("board", full())
    local answers = {}
    local function done(answer) answers[#answers + 1] = answer end
    C.nui.page({ name = "history", options = { span = 1 } }, done)
    eq({ sent("page") }, { 1, { "page", 1, 1, { span = 1 } } })
    run(13000)
    fire("paged", 1, { rows = {}, more = false })
    eq(answers, { { failed = true } })
    C.nui.page({ name = "history" }, done)
    fire("paged", 2, { rows = { PoliceWire.old.pack({ id = 4, at = 1, kind = 1, x = 0, y = 0, result = 1 }) }, more = true })
    eq({ answers[2].rows[1].street, answers[2].more }, { "Alta Street", true })
    C.nui.page({ name = "secrets" }, done)
    eq({ answers[3], (sent("page")) }, { { failed = true }, 2 })
end)

test("a new case shows a card with the distance, and the loop ends with the last card", function()
    boot()
    fire("alert", alert(5, 1))
    local card = shown("alert")
    eq({ card.meters, card.street, card.ms }, { 300, "Alta Street", 20000 })
    run(3000)
    eq(select(2, shown("alertFar")) > 1, true)
    run(20000)
    eq({ shown("alertOver"), #threads }, { 5, 0 })
end)

test("a kind that is turned off shows no card, but still counts as waiting", function()
    boot()
    C.nui.mute({ kind = 2, on = true }, nothing)
    fire("alert", alert(5, 1))
    eq({ select(2, shown("alert")), PoliceAlerts.waiting(), PoliceAlerts.muted(), C.kvp.raven_police_muted }, { 0, 1, { 2 }, "rob" })
    C.nui.mute({ kind = 2, on = false }, nothing)
    C.nui.mute({ kind = "x", on = true }, nothing)
    fire("alert", alert(6, 2))
    eq({ select(2, shown("alert")), #PoliceAlerts.muted() }, { 1, 0 })
end)

test("a kind is muted in the window and on the phone at once, and the choice from before is kept", function()
    boot(nil, { kvp = { raven_police_muted = "rob" }, work = {} })
    run(10)
    eq({ C.work, PoliceAlerts.muted() }, { { ["case:rob"] = 1 }, { 2 } })
    C.nui.mute({ kind = 2, on = false }, nothing)
    run(10)
    eq({ C.work["case:rob"], PoliceAlerts.muted(), (shown("muted")) }, { 0, {}, {} })
    --@ On the phone
    C.work["case:rob"] = 1
    fire("alert", alert(5, 1))
    TriggerEvent("raven_phone:work")
    run(10)
    eq({ select(2, shown("alert")), (shown("muted")) }, { 0, { 2 } })
    boot(nil, { kvp = { raven_police_muted = "rob" }, work = { ["case:rob"] = 0 } })
    run(10)
    eq(PoliceAlerts.muted(), {})
end)

test("the sound and the card of a new case are off one by one, and a kind the server keeps on stays on", function()
    boot(nil, { work = { ["case:rob"] = 2 } })
    local heard = 0
    Config.Hooks.NewCase = function() heard = heard + 1 end
    fire("alert", alert(5, 1))
    eq({ select(2, shown("alert")), heard }, { 1, 0 })
    C.work["case:rob"] = 8
    fire("alert", alert(6, 2))
    eq({ select(2, shown("alert")), heard }, { 1, 1 })
    C.pause = true
    fire("alert", alert(7, 3))
    eq({ select(2, shown("alert")), heard, PoliceAlerts.muted() }, { 1, 1, {} })
    C.locked = true
    local answer
    C.nui.mute({ kind = 2, on = true }, function(got) answer = got end)
    eq({ answer, PoliceAlerts.muted() }, { { kept = false }, {} })
end)

test("the kinds for the page of a phone are the ones an officer gets cards for", function()
    boot()
    eq({ exported.getKinds()[2].id, #exported.getKinds() == #PoliceMe.book.settings.kinds }, { "rob", true })
    job("taxi", 1, true)
    eq(exported.getKinds(), {})
end)

test("whoever does not go to cases gets no cards", function()
    boot(function()
        Config.Jobs.police[0] = { "board" }
    end)
    job("police", 0, true)
    fire("alert", alert(5, 1))
    eq(select(2, shown("alert")), 0)
end)

test("the held key and a number take a case, and the bag stays closed until it is let go", function()
    boot()
    local key = C.commands["+raven_police_hold"]
    key()
    eq({ shown("holding"), C.blocked.raven_inventory }, { nil, nil })
    fire("alert", alert(5, 1))
    fire("alert", alert(6, 2))
    key()
    eq({ shown("holding"), C.blocked.raven_inventory }, { true, true })
    C.pressed[158] = true
    run(20)
    eq({ ops(), select(2, sent("op"))[3] }, { "take", 6 })
    C.commands["-raven_police_hold"]()
    run(20)
    eq({ shown("holding"), C.blocked.raven_inventory }, { false, false })
end)

test("somebody else took it: the card says who and goes, and comes back when they leave", function()
    boot()
    fire("alert", alert(5, 1))
    fire("taken", 5, "Kim")
    eq({ shown("alertTaken"), PoliceAlerts.waiting() }, { { id = 5, name = "Kim" }, 0 })
    run(6000)
    eq(shown("alertOver"), 5)
    fire("taken", 5, false)
    eq({ select(2, shown("alert")), PoliceAlerts.waiting() }, { 2, 1 })
end)

test("the own case sets the way there and takes its card away", function()
    boot()
    fire("alert", alert(5, 1))
    fire("mine", alert(5, 1))
    eq({ C.waypoint, shown("alertOver"), C.told }, { { 300.0, 0.0 }, 5, { "case_yours" } })
end)

test("off duty all cards go", function()
    boot()
    fire("alert", alert(5, 1))
    job("police", 2, false)
    eq({ shown("alertOver"), PoliceAlerts.waiting() }, { 5, 0 })
    run(2000)
    eq(#threads, 0)
end)

test("handcuffs close the other resources, stop the controls, and open again only what was closed", function()
    boot()
    fire("cuffs", true)
    run(100)
    eq({ exported.isCuffed(), C.blocked.raven_inventory, C.blocked.raven_phone, C.blocked.raven_keys, C.disabled > 0, C.played }, { true, true, true, nil, true, 1 })
    eq({ exported.act("card"), exported.openMenu(), exported.openBoard() }, { false, false, false })
    C.started.raven_keys = true
    TriggerEvent("onClientResourceStart", "raven_keys")
    eq(C.blocked.raven_keys, true)
    fire("cuffs", false)
    run(1000)
    eq({ exported.isCuffed(), C.blocked.raven_inventory, C.blocked.raven_keys, C.blocked.raven_banking, #threads }, { false, false, false, nil, 0 })
end)

test("choosing another character takes the handcuffs off the screen", function()
    boot()
    fire("cuffs", true)
    run(600)
    TriggerEvent(Config.EventRoute.playerLogout)
    run(1000)
    eq({ exported.isCuffed(), C.blocked.raven_inventory, #threads }, { false, false, 0 })
    fire("cuffs", true)
    run(100)
    eq({ exported.isCuffed(), C.blocked.raven_inventory }, { true, true })
end)

test("the bag opens again after the held key when handcuffs do not close it", function()
    boot(function()
        Config.Cuffs.block = { "raven_phone" }
    end)
    fire("alert", alert(5, 1))
    fire("cuffs", true)
    C.commands["+raven_police_hold"]()
    run(100)
    C.commands["-raven_police_hold"]()
    run(100)
    eq({ C.blocked.raven_inventory, C.blocked.raven_phone }, { false, true })
end)

test("whoever leaves a case does not get its card again", function()
    boot()
    fire("alert", alert(5, 1))
    fire("mine", alert(5, 1))
    fire("taken", 5, "me")
    fire("taken", 5, false)
    fire("mine", false)
    eq({ select(2, shown("alert")), PoliceAlerts.waiting() }, { 1, 1 })
end)

test("a hook for the bar that fails ends it, and the menu works again", function()
    boot()
    C.players = { [1] = { x = 1.0 } }
    Config.Hooks.Progress = function()
        error("there is no such export")
    end
    fire("work", PoliceWire.DOES.cuff, 3000, 11)
    run(1000)
    eq({ (sent("stop")), exported.act("card") }, { 1, true })
end)

test("the bar of an officer: stopped by them tells the server, ended by the server does not", function()
    boot()
    C.players = { [1] = { x = 1.0 } }
    fire("work", PoliceWire.DOES.cuff, 3000, 11)
    run(1000)
    eq({ C.bars[1].label, C.bars[1].duration, exported.act("card") }, { Config.Locale.work_cuff, 2600, false })
    C.cancelled = true
    run(100)
    eq({ (sent("stop")), C.told }, { 1, { "cancelled" } })
    C.cancelled = nil
    fire("work", PoliceWire.DOES.impound, 10000)
    run(1000)
    fire("work", false)
    run(200)
    eq({ (sent("stop")), #C.told, exported.act("card") }, { 1, 1, true })
end)

test("the card of somebody goes when they walk away, after its time, and with the menu key", function()
    boot()
    C.players = { [1] = { x = 1.0 } }
    local row = PoliceWire.card.pack({ who = 11, name = "Ivy Marsh", groups = { "HBR", "Harbour", "#2f6fd0" } })
    fire("card", row)
    eq({ shown("card").name, shown("card").groups, shown("card").who }, { "Ivy Marsh", { { tag = "HBR", name = "Harbour", color = "#2f6fd0" } }, nil })
    C.players[1].x = 60.0
    run(500)
    eq(shown("card"), false)
    C.players[1].x = 1.0
    fire("card", row)
    eq({ exported.openMenu(), C.menu == nil, (shown("card")) }, { false, true, false })
    fire("card", row)
    run(60000)
    eq({ shown("card"), #threads }, { false, 0 })
end)

test("the window without the board: the same entry has another name, and opens for charges alone", function()
    boot(function()
        Config.Features.board = false
        Config.Jobs.police[0] = { "records" }
    end)
    job("police", 0, true)
    eq(exported.getActions(), { { id = "board", label = Config.Locale.menu_records } })
    eq(exported.openBoard(), true)
    fire("board", full())
    local me = shown("board").me
    eq({ me.id, me.board, me.change, me.records, me.wanted, C.focus }, { 10, true, false, true, false, true })
end)

test("who stands close is only looked for on its page, and only told when it changed", function()
    boot()
    exported.openBoard()
    fire("board", full())
    run(5000)
    eq(select(2, shown("near")), 0)
    C.players = { [1] = { x = 1.0 }, [2] = { x = 3.0 }, [3] = { x = 30.0 } }
    C.nui.near({ on = true }, nothing)
    eq(shown("near"), "11,12")
    run(5000)
    eq(select(2, shown("near")), 1)
    C.players[2].cuffed = true
    run(1500)
    eq(select(2, shown("near")), 2)
    C.players[1].x = 20.0
    run(1500)
    eq(shown("near"), "12")
    C.nui.near({ on = false }, nothing)
    run(2000)
    eq(#threads, 0)
    C.nui.near({ on = true }, nothing)
    eq(select(2, shown("near")), 4)
    exported.openBoard()
    run(2000)
    eq(#threads, 0)
    C.nui.near({ on = true }, nothing)
    eq(#threads, 0)
end)

test("stars are kept by the code of the charge", function()
    boot()
    C.nui.star({ charge = 4, on = true }, nothing)
    C.nui.star({ charge = 999, on = true }, nothing)
    eq({ C.kvp.raven_police_stars, PoliceWindow.stars() }, { "theft", { 4 } })
    C.nui.star({ charge = 4, on = false }, nothing)
    eq(PoliceWindow.stars(), {})
end)

test("the page knows what a charge costs, where to send them, and nothing of the coordinates", function()
    boot()
    eq({ C.config.charges[4].fine, C.config.groups[1], C.config.prisons[2].most, C.config.prisons[1].inside, C.config.wanted.watch }, { 10000, "Property", 20, nil, true })
    boot(function()
        Config.Features.wanted = false
    end)
    eq(C.config.wanted, false)
end)

test("in jail: a card that counts, everything of the job is closed, and it all ends with the time", function()
    boot()
    local told = {}
    AddEventHandler("raven_police:prisoner", function(on) told[#told + 1] = on end)
    exported.openBoard()
    fire("board", full())
    fire("jail", PoliceWire.jail.pack({ place = 1, left = 600, total = 900, charges = { 4 } }))
    eq({ shown("jail"), C.focus, exported.isJailed(), exported.getJailTime() }, { { place = "Prison", left = 600, total = 900, charges = { 4 } }, false, true, 600 })
    eq({ exported.act("card"), exported.openMenu(), exported.openBoard() }, { false, false, false })
    C.paused = true
    run(60000)
    eq({ exported.getJailTime(), shown("behind"), (select(2, shown("behind"))) }, { 540, true, 1 })
    fire("jail", PoliceWire.jail.pack({ place = 1, left = 300, total = 900, charges = { 4 } }))
    eq({ exported.getJailTime(), told }, { 300, { true } })
    fire("jail", false)
    run(1000)
    eq({ shown("jail"), shown("behind"), exported.isJailed(), told, #threads }, { false, false, false, { true, false }, 0 })
end)

test("the server moved the player: dark and still until the ground is there, and never stuck", function()
    boot()
    fire("moved", 1690.0, 2565.0, 45.0, 180.0)
    run(1000)
    eq({ C.stood, C.dark, C.frozen }, { { 1690.0, 2565.0 }, true, true })
    C.ground = true
    run(100)
    eq({ C.dark, C.frozen, #threads }, { false, false, 0 })
    C.ground = false
    fire("moved", 1690.0, 2565.0, 45.0, 180.0)
    run(1000)
    fire("moved", 400.0, 0.0, 45.0, 180.0)
    run(10000)
    eq({ C.stood, C.dark, C.frozen, #threads }, { { 400.0, 0.0 }, false, false, 0 })
end)

local function ring(id, x, more)
    local row = { id = id, x = x, y = 0, z = 0, radius = 50, left = 1800 }
    for key, value in pairs(more or {}) do
        row[key] = value
    end
    return PoliceWire.curfew.pack(row)
end

local function gone()
    local count = 0
    for _, blip in ipairs(C.blips) do
        count = count + (blip.gone and 1 or 0)
    end
    return count
end

test("a curfew: a circle on the map, the edge only from close by, and 15 seconds to leave", function()
    boot()
    job("miner", 0)
    C.x = 3000
    fire("curfew", ring(1, 0, { name = "Harbour" }))
    run(30000)
    eq({ #C.blips, C.drawn, (sent("ring")), exported.inCurfew() }, { 2, 0, 0, false })
    C.x = 80
    run(6000)
    eq({ C.drawn > 0, (sent("ring")) }, { true, 0 })
    C.x = 45
    run(600)
    eq({ select(2, sent("ring")), exported.inCurfew() }, { { "ring", PoliceWire.CURFEWS.inside, 1 }, "Harbour" })
    fire("leave", 1)
    eq({ (shown("count")), #C.counting }, { { what = "curfew", seconds = 15 }, 0 })
    run(14000)
    eq({ (select(2, shown("countOver"))), #C.told }, { 0, 0 })
    run(1500)
    eq({ (shown("countOver")), C.told }, { "curfew", { "curfew_inside" } })
    fire("curfewOver", 1)
    run(6000)
    eq({ C.told, exported.inCurfew(), gone(), #threads }, { { "curfew_inside", "curfew_over" }, false, 2, 0 })
end)

test("the edge goes away with the distance, and everything at once when the resource stops", function()
    boot()
    fire("curfew", ring(1, 0))
    C.x = 60
    run(1000)
    local before = C.drawn
    C.x = 400
    run(6000)
    local after = C.drawn
    run(3000)
    eq({ before > 0, C.drawn - after }, { true, 0 })
    TriggerEvent("onResourceStop", "raven_police")
    eq(gone(), 2)
end)

test("two curfews over each other: leaving one is not enough, and the time does not start again", function()
    boot()
    job("miner", 0)
    fire("curfews", { ring(1, 0), ring(2, 60) })
    C.x = 30
    run(600)
    fire("leave", 1)
    run(5000)
    fire("leave", 2)
    eq((select(2, shown("count"))), 1)
    C.x = -5
    run(1000)
    eq((select(2, shown("countOver"))), 0)
    run(10000)
    eq(C.told, { "curfew_inside" })

    boot()
    job("miner", 0)
    fire("curfews", { ring(1, 0), ring(2, 60) })
    C.x = 30
    run(600)
    fire("leave", 1)
    fire("leave", 2)
    fire("curfewOver", 2)
    run(16000)
    eq(C.told, { "curfew_over", "curfew_inside" })
end)

test("without an answer it is asked again, slowly, and who does not have to leave never asks", function()
    boot()
    job("miner", 0)
    fire("curfew", ring(1, 0))
    run(100)
    eq((sent("ring")), 1)
    run(9000)
    eq((sent("ring")), 1)
    run(2000)
    eq((sent("ring")), 2)
    fire("leave", 1)
    run(3000)
    job("police", 0)
    eq((shown("countOver")), "curfew")
    run(30000)
    eq({ (sent("ring")), C.told }, { 2, {} })
    fire("curfewOver", 1)
    eq(C.told, {})
    fire("curfew", ring(2, 0))
    run(1000)
    eq((sent("ring")), 2)
    job("miner", 0)
    run(1000)
    eq((sent("ring")), 3)
end)

test("a new one right here is seen at once, no matter how far away the others are", function()
    boot()
    job("miner", 0)
    fire("curfew", ring(1, 9000))
    run(1000)
    fire("curfew", ring(2, 0))
    run(50)
    eq({ (sent("ring")), exported.inCurfew() }, { 1, "Alta Street" })
    fire("curfewOver", 1)
    fire("curfewOver", 2)
    run(6000)
    eq(#threads, 0)
end)

test("a character that leaves takes both countdowns along", function()
    boot()
    job("miner", 0)
    fire("curfew", ring(1, 0))
    run(100)
    fire("leave", 1)
    fire("chase")
    TriggerEvent(Config.EventRoute.playerLogout)
    eq(C.stopped, "police_chase")
    run(30000)
    eq({ C.told, (sent("ring")) }, { {}, 1 })
end)

test("handcuffs and jail close the menu of the curfews", function()
    for _, event in ipairs({ "state", "prisoner" }) do
        boot()
        exported.act("curfew")
        fire(event, true)
        eq(C.menu, nil)
        exported.act("curfew")
        if C.menu then
            C.submit(0, nil, C.menu.elements[1])
            fire(event, true)
            eq(C.typed, nil)
        end
    end
end)

test("without the features their events are not there", function()
    boot(function()
        Config.Features.curfew, Config.Features.chase = false, false
    end)
    for _, name in ipairs({ "curfew", "curfews", "curfewOver", "leave", "chase" }) do
        eq({ name, C.events["raven_police:" .. name] }, { name })
    end
    eq({ exported.inCurfew(), exported.act("curfew") }, { false, false })
end)

test("a long name keeps its letters", function()
    boot()
    exported.act("curfew")
    C.submit(0, nil, C.menu.elements[1])
    C.typed(("ก"):rep(60))
    eq(select(2, sent("ring"))[4], ("ก"):rep(40))
end)

test("whoever leaves in time reads nothing, and walking in again starts over", function()
    boot()
    job("miner", 0)
    fire("curfews", { ring(1, 0), ring(2, 500) })
    run(100)
    fire("leave", 1)
    run(5000)
    C.x = 200
    run(5000)
    eq({ (shown("countOver")), C.told, exported.inCurfew() }, { "curfew", {}, false })
    run(20000)
    eq(C.told, {})
    C.x = 500
    run(5000)
    eq({ sent("ring"), exported.inCurfew() }, { 2, "Alta Street" })
    fire("leave", 1)
    eq((select(2, shown("count"))), 1)
    fire("curfewOver", 1)
    fire("curfewOver", 2)
    fire("curfewOver", 2)
    run(6000)
    eq(#threads, 0)
end)

test("without the map, the edge and the warning none of it is there", function()
    boot(function()
        Config.Features.curfew = { map = false, edge = false, warn = false }
    end)
    job("miner", 0)
    fire("curfew", ring(1, 0))
    run(3000)
    eq({ #C.blips, C.drawn, (sent("ring")), exported.inCurfew() }, { 0, 0, 0, "Alta Street" })
    fire("curfewOver", 1)
    run(6000)
    eq({ #C.told, #threads }, { 0, 0 })
end)

test("the menu of the curfews: a size, a name, and ending one", function()
    boot()
    eq(exported.act("curfew"), true)
    eq({ C.menu.elements[1].value, C.menu.elements[1].options[1], #C.menu.elements }, { 2, "20 m", 1 })
    C.submit(4, nil, C.menu.elements[1])
    C.typed("Pier")
    eq(select(2, sent("ring")), { "ring", PoliceWire.CURFEWS.start, 5, "Pier" })
    C.dialog = false
    exported.act("curfew")
    C.submit(0, nil, C.menu.elements[1])
    eq(select(2, sent("ring")), { "ring", PoliceWire.CURFEWS.start, 1 })
    fire("curfew", ring(7, 3000, { name = "Pier" }))
    exported.act("curfew")
    eq({ C.menu.elements[2].label, C.menu.elements[2].right }, { "Pier", "30 min" })
    C.submit(7, nil, C.menu.elements[2])
    C.submit("end")
    eq(select(2, sent("ring")), { "ring", PoliceWire.CURFEWS.stop, 7 })
    exported.act("curfew")
    job("police", 0, true)
    eq({ C.menu, exported.act("curfew") }, { nil, false })
    exported.openMenu()
    fire("curfewOver", 7)
    run(6000)
    eq(#threads, 0)
end)

test("the key of the handcuffs in a vehicle starts the countdown, on foot it stays the key of the handcuffs", function()
    boot()
    C.players[1] = { x = 1 }
    C.commands.cuff()
    eq((select(2, sent("do")))[2], PoliceWire.DOES.cuff)
    run(5000)
    C.driving = true
    C.commands.cuff()
    eq((select(2, sent("do")))[2], PoliceWire.DOES.chase)
    fire("chase")
    --@ The page only leaves room for it, and raven_notify ends it by itself
    eq({ #C.counting, C.counting[1].seconds, (shown("count")) }, { 1, 10, { what = "chase", seconds = 10, away = true } })
    run(11000)
    eq({ C.stopped, (shown("countOver")), #threads }, { nil, "chase", 0 })
    C.started.raven_notify = nil
    fire("chase")
    eq((shown("count")), { what = "chase", seconds = 10 })
    run(11000)
    eq({ (shown("countOver")), #threads }, { "chase", 0 })
end)

test("nothing runs for somebody who only walks around", function()
    boot()
    run(5000)
    eq(#threads, 0)
end)
