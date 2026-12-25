--@ The client with the whole server behind it: what the menu sends goes through the real server files, and what they answer comes back.
--@ raven_police, raven_billing and the others are made up here

load_module("raven_council/tests/world.lua")

local client

--@ A frame takes its time
local wait = Wait
function Wait(ms)
    wait(ms == 0 and 16 or ms)
end

function vector3(x, y, z)
    return setmetatable({ x = x, y = y, z = z }, {
        __sub = function(a, b)
            return vector3(a.x - b.x, a.y - b.y, a.z - b.z)
        end,
        __len = function(v)
            return math.sqrt(v.x * v.x + v.y * v.y + v.z * v.z)
        end,
    })
end

promise = {}
function promise.new()
    local self = {}
    function self:resolve(value)
        if not self.done then
            self.done, self.value = true, value
        end
    end
    return self
end
function Citizen.Await(waiting)
    while not waiting.done do
        Wait(1)
    end
    return waiting.value
end

function joaat(name)
    return #name
end
function RegisterCommand(name, fn)
    client.commands[name] = fn
end
function RegisterKeyMapping(name, _, _, key)
    client.keys[name] = key
end
function GetControlInstructionalButton()
    return "t_E"
end
function IsPauseMenuActive()
    return client.paused
end
function PlayerPedId()
    return 1000 + client.id
end
function PlayerId()
    return client.id
end
function GetPlayerServerId(player)
    return player
end
function GetActivePlayers()
    local out = {}
    for id in pairs(W.players) do
        out[#out + 1] = id
    end
    return out
end
function IsEntityDead(ped)
    return W.players[ped - 1000].health <= 0
end
function IsPedArmed()
    return client.armed
end
function SetCurrentPedWeapon()
    client.armed = false
end
function DisableControlAction(_, control)
    client.off[control] = GetGameTimer()
end
function DisablePlayerFiring()
    client.frames = client.frames + 1
end
function DrawMarker(_, x, y)
    client.marker = { x, y, GetGameTimer() }
end
function GetGroundZFor_3dCoord()
    return true, 2.0
end
function CreateObject(_, x, y)
    client.props = client.props + 1
    client.prop = { x, y }
    return 77
end
function DeleteEntity()
    client.props, client.prop = client.props - 1, nil
end
function DoesEntityExist()
    return client.props > 0
end
function AddBlipForCoord()
    client.blips = client.blips + 1
    return 5
end
function RemoveBlip()
    client.blips = client.blips - 1
end
function DoesBlipExist()
    return client.blips > 0
end
function SetEntityCoordsNoOffset(ped, x, y, z)
    W.players[ped - 1000].coords = vector3(x, y, z)
    client.moved = client.moved + 1
end
function DoScreenFadeOut()
    client.dark = true
end
function DoScreenFadeIn()
    client.dark = false
end
function FreezeEntityPosition(entity, on)
    if entity ~= 77 then
        client.frozen = on
    end
end
for _, name in ipairs({ "IsModelInCdimage", "HasModelLoaded", "HasCollisionLoadedAroundEntity" }) do
    _G[name] = function()
        return true
    end
end
for _, name in ipairs({
    "RequestModel", "SetModelAsNoLongerNeeded", "SetEntityCollision", "SetBlipSprite", "SetBlipColour", "SetBlipScale", "BeginTextCommandSetBlipName",
    "AddTextComponentSubstringPlayerName", "EndTextCommandSetBlipName", "RequestCollisionAtCoord", "SetEntityHeading",
}) do
    _G[name] = function()
    end
end

--@ Draws nothing, keeps what is open. The newest is last
local function menus()
    function Config.FrameworkLoaded()
        return true
    end
    function Config.FrameworkJob(job)
        local live = W.players[client.id]
        return job or { name = live.job, grade = live.grade, onDuty = live.onDuty }
    end
    function Config.FrameworkMenu(kind, name, data, submit)
        if client.noMenu then
            return nil
        end
        for _, element in ipairs(data.elements or {}) do
            assert(type(element.label) == "string" and element.label ~= "", "a row without a text in " .. name)
        end
        local menu = { kind = kind, name = name, data = data }
        function menu.close()
            for i, one in ipairs(client.open) do
                if one == menu then
                    table.remove(client.open, i)
                end
            end
        end
        function menu.setElement(i, key, value)
            data.elements[i][key] = value
        end
        function menu.refresh()
        end
        function menu.choose(answer)
            submit(answer, menu)
        end
        client.open[#client.open + 1] = menu
        return menu
    end
    function Config.FrameworkMenuOpen(kind, name)
        for _, menu in ipairs(client.open) do
            if menu.kind == kind and menu.name == name then
                return true
            end
        end
        return false
    end
    function Config.FrameworkMenuClose(kind, name)
        for _, menu in ipairs(W.copy(client.open)) do
            if menu.kind == kind and menu.name == name then
                for i, one in ipairs(client.open) do
                    if one.name == name then
                        table.remove(client.open, i)
                        break
                    end
                end
            end
        end
    end
end

local net

--@ The client of this player starts, next to the server in world.lua
local function start(id, change, job)
    W.fresh()
    W.character("mayor", { job = job or "council", grade = 4, name = "Mira Stone" })
    W.character("thief", { name = "Theo Vance" })
    W.boot(change)
    net = {}
    client = { id = id, commands = {}, keys = {}, off = {}, frames = 0, props = 0, blips = 0, moved = 0, open = {}, texts = {}, notes = {}, did = {}, actions = {} }
    local serverEvents, serverOut = W.events, W.out
    W.out = {}
    client.out, client.server = W.out, serverOut
    function RegisterNetEvent(name, fn)
        net[name] = fn
    end
    function TriggerServerEvent(name, ...)
        serverEvents[name](client.id, ...)
    end
    function TriggerClientEvent(name, to, ...)
        W.sent[#W.sent + 1] = { name = name, to = to, args = table.pack(...) }
        if to == client.id and net[name] then
            local args = table.pack(...)
            CreateThread(function()
                net[name](table.unpack(args, 1, args.n))
            end)
        end
    end
    local notify = Config.FrameworkNotify
    function Config.FrameworkNotify(to, key, kind, ...)
        notify(to, key, kind, ...)
        TriggerClientEvent("raven_council:notify", to, RavenNotice.new(Config.Locale).pack(key, kind, ...))
    end
    local Police, Billing, Gangs, Agency = {}, {}, {}, {}
    function Police:getActions()
        return client.actions
    end
    function Police:act(what)
        client.did[#client.did + 1] = what
    end
    function Billing:open(page)
        client.did[#client.did + 1] = "bill " .. page
    end
    function Gangs:open(page)
        client.did[#client.did + 1] = "gangs " .. page
    end
    function Agency:open()
        client.did[#client.did + 1] = "agency"
    end
    exports.raven_police, exports.raven_billing, exports.raven_gangsystem, exports.raven_agency = Police, Billing, Gangs, Agency
    W.state.raven_billing, W.state.raven_gangsystem, W.state.raven_agency = "started", "started", "started"
    Config.Others = nil
    load_module("raven_council/config/functions/config.others.client.lua")
    load_module("raven_council/config/functions/config.functions.client.lua")
    menus()
    Config.Hooks.Notify = function(text, kind, code)
        client.notes[#client.notes + 1] = { text, kind, code }
    end
    Config.Hooks.ShowText = function(text)
        client.text = text
    end
    Config.Hooks.HideText = function()
        client.text = nil
    end
    Config.Hooks.Progress = function(options)
        client.bar = options
        local ends = GetGameTimer() + options.duration
        while GetGameTimer() < ends do
            if options.stopped() or client.cancel then
                client.bar, client.cancel = nil, nil
                return false
            end
            Wait(50)
        end
        client.bar = nil
        return true
    end
    Config.Hooks.StopProgress = function()
    end
    for _, file in ipairs({ "service", "ask", "orders", "menu", "main" }) do
        load_module(("raven_council/client/%s.lua"):format(file))
    end
    W.enter(1, "mayor", 0, 0)
    W.enter(4, "thief", 2, 2)
    net["esx:playerLoaded"]({ job = Config.FrameworkJob() })
    W.fire("esx:onPlayerSpawn")
    W.run(50)
end

local function top()
    return client.open[#client.open]
end

local function labels(menu)
    local out = {}
    for i, element in ipairs((menu or top()).data.elements) do
        out[i] = element.label
    end
    return out
end

--@ Chooses a row of the menu in front by its text
local function choose(label, value)
    local menu = top()
    for _, element in ipairs(menu.data.elements) do
        if element.label == label then
            element.value = value or element.value
            menu.choose({ current = element, elements = menu.data.elements })
            W.run(300)
            return
        end
    end
    error("there is no row " .. label, 2)
end

local function write(value)
    top().choose({ value = value })
    W.run(300)
end

local function open()
    client.commands.council()
    W.run(300)
end

local LENT <const> = { { id = "card", label = "Show card" }, { id = "cuff", label = "Cuffs" }, { id = "search", label = "Search" }, { id = "escort", label = "Escort" }, { id = "curfew", label = "Curfew" } }

test("the menu, in the order of the config, with what raven_police lends", function()
    start(1)
    client.actions = LENT
    open()
    eq(labels(), { "Show card", "Search", "Escort", "Community service", "Curfew", "Cuffs", "Write a bill", "Gangs", "Agency" })
    eq(client.keys.council, "F6")
    choose("Search")
    eq({ client.did, #client.open }, { { "search" }, 0 })
    open()
    choose("Curfew")
    open()
    choose("Write a bill")
    open()
    choose("Gangs")
    open()
    choose("Agency")
    eq(client.did, { "search", "curfew", "bill pad", "gangs council", "agency" })
end)

test("nothing of it breaks without the other resources, or with broken ones", function()
    start(1)
    W.state = {}
    open()
    eq(labels(), { "Community service" })
    client.commands.council()
    eq(#client.open, 0, "the key closes it")
    W.state.raven_police = "started"
    exports.raven_police.getActions = function()
        error("no such export")
    end
    open()
    eq(labels(), { "Community service" })
    client.commands.council()
    exports.raven_police.getActions = function()
        return { "rubbish", { id = "card" }, { id = "search", label = "Search" }, { id = "search", label = "Twice" } }
    end
    open()
    eq(labels(), { "Search", "Community service" })
end)

test("each line has its switch", function()
    start(1, function(config)
        config.Features.actions, config.Features.bill, config.Features.gangs, config.Features.agency = false, false, false, false
    end)
    client.actions = LENT
    open()
    eq(labels(), { "Community service" })
    start(1, function(config)
        config.Features.menu = false
    end)
    eq(client.commands.council, nil)
    eq(client.out.openMenu(), false)
end)

test("nobody else opens it: another job, off duty, dead, or a hook that says no", function()
    start(4)
    eq(client.out.openMenu(), false)
    eq(client.out.openService(), false)
    eq(client.out.mayGive(), false)
    start(1)
    eq(client.out.mayGive(), true)
    W.players[1].health = 0
    eq(client.out.openMenu(), false)
    W.players[1].health = 200
    Config.Hooks.CanOpenMenu = function()
        return false, "not_now"
    end
    eq(client.out.openMenu(), false)
    eq(client.notes[#client.notes][3], "not_now")
    Config.Hooks.CanOpenMenu = nil
    open()
    eq(#client.open, 1)
    net["esx:setJob"]({ name = "council", grade = 4, onDuty = false })
    eq(#client.open, 0, "off duty closes it")
    eq(client.out.openMenu(), false)
    eq(#W.flags, 0)
end)

test("the police get only community service, with the switch", function()
    start(1, function(config)
        config.Features.police = true
    end, "police")
    eq(client.out.openMenu(), false)
    eq(client.out.mayGive(), true)
    eq(client.out.openService(), true)
    W.run(300)
    eq(labels(), { "Somebody close by", "Server id", "History" })
end)

test("giving it to somebody close by, from the first row to the end", function()
    start(1)
    open()
    choose("Community service")
    eq(top().data.elements[1].right, "1 here")
    choose("Somebody close by")
    eq({ labels(), top().data.elements[1].right }, { { "Theo Vance" }, "ID 4" })
    choose("Theo Vance")
    eq(labels(), { "Tasks", "Place", "Reason", "Give it" })
    eq(top().data.elements[2].options, { "Any", "Del Perro Beach", "Vespucci Beach" })
    choose("Give it")
    eq(top().kind, "dialog", "it asks for the reason first")
    write("a")
    eq(client.notes[#client.notes][3], "no_reason")
    choose("Reason")
    write("  Rubbish in   the park ")
    eq(top().data.elements[3].right, "Rubbish in the park")
    top().data.elements[1].value, top().data.elements[2].value = 35, 2
    choose("Give it")
    eq({ top().name, #client.open }, { "council_service", 2 })
    eq(labels(), { "Somebody close by", "Server id", "History", "Theo Vance" })
    eq(top().data.elements[4].right, "35 left")
    eq(top().data.elements[1].right, "0 here", "only those who could still get it")
    local service = client.server.getService(4)
    eq({ service.total, service.reason, service.place }, { 35, "Rubbish in the park", "vespucci" })
    client.commands.council()
    open()
    eq(client.open[1].data.elements[1].right, "1 working")
end)

test("by server id, and an id nobody has", function()
    start(1)
    client.out.openService()
    W.run(300)
    choose("Server id")
    write(77)
    eq({ client.notes[#client.notes][3], top().name }, { "no_player", "council_service" })
    choose("Server id")
    write("four")
    eq(client.notes[#client.notes][3], "no_player")
    choose("Server id")
    write(4)
    eq(top().data.title, "Service for Theo Vance")
end)

test("a person: adding, taking off, ending with a question", function()
    start(1)
    W.call(client.server.giveService, 4, 40, "Because", { place = "delperro" })
    client.out.openService()
    W.run(300)
    choose("Theo Vance")
    eq(labels(), { "Left", "Reason", "Ordered by", "Place", "Add tasks", "Take tasks off", "End it now" })
    eq({ top().data.elements[1].right, top().data.elements[3].right, top().data.elements[5].max, top().data.elements[6].max }, { "40 of 40", "Script", 60, 39 })
    choose("Left")
    choose("Add tasks", 10)
    eq(top().data.elements[4].right, "50 left")
    choose("Theo Vance")
    choose("Take tasks off", 45)
    eq(top().data.elements[4].right, "5 left")
    choose("Theo Vance")
    choose("End it now")
    choose("Go back")
    eq(top().name, "council_person")
    choose("End it now")
    choose("End it")
    eq({ top().name, #top().data.elements, client.server.getService(4) }, { "council_service", 3 })
end)

test("the history, and older ones below", function()
    start(1, function(config)
        config.History.page = 10
    end)
    W.call(client.server.giveService, 4, 40, "Because {{Free|yes}}")
    for _ = 1, 11 do
        W.call(client.server.changeService, 4, 1)
    end
    W.run(100)
    client.out.openService()
    W.run(300)
    choose("History")
    local rows = top().data.rows
    eq({ #rows, rows[11].cols[1], top().data.buttons }, { 11, "{{Older ones|more}}", { 1 } })
    eq({ rows[1].cols[2], rows[1].cols[3], rows[1].cols[4] }, { "Theo Vance", "Added: 1", "Script" })
    eq(rows[1].cols[1]:match("^%d%d%.%d%d%. %d%d:%d%d$") ~= nil, true)
    write("more")
    eq(#top().data.rows, 12)
    eq(top().data.rows[12].cols[3], "Given: 40")
end)

test("pressing twice asks once", function()
    start(1)
    client.out.openService()
    W.run(300)
    local row = top().data.elements[1]
    top().choose({ current = row, elements = {} })
    top().choose({ current = row, elements = {} })
    W.run(300)
    eq(#client.open, 2)
end)

test("without a menu resource it says so", function()
    start(1)
    client.noMenu = true
    eq(client.out.openMenu(), false)
    eq(client.notes[#client.notes][3], "no_menu")
end)

local function served(change)
    start(4, change)
    client.armed = true
    W.call(client.server.giveService, 4, 3, "Because", { place = "vespucci" })
    W.seconds(13)
end

local function go()
    local spot = client.out.getService().coords
    --@ Long enough for the two spots that are the farthest apart
    W.run(60000)
    W.players[4].coords = vector3(spot.x, spot.y, 2.0)
    W.run(500)
end

test("service on the screen: brought there, the text, the rubbish, no weapon, and the count", function()
    served()
    eq({ client.moved > 0, client.dark, client.frozen, client.armed }, { true, false, false, false })
    eq(client.text, "Go to the rubbish on your map, <b>3</b> of 3 left")
    eq(client.blips, 1)
    assert(GetGameTimer() - client.off[24] < 100)
    go()
    eq(client.props, 1)
    eq(client.text, "[E] Pick up the rubbish, <b>3</b> of 3 left")
    client.commands.raven_council_work()
    W.run(300)
    eq({ client.bar.duration, client.text }, { 5000 })
    W.run(5500)
    eq(client.text, "Go to the rubbish on your map, <b>2</b> of 3 left")
    for _ = 1, 2 do
        go()
        W.run(500)
        eq({ client.props, client.blips }, { 1, 1 })
        client.commands.raven_council_work()
        W.run(5800)
    end
    eq({ client.out.getService(), client.text, client.props, client.blips }, { nil, nil, 0, 0 })
    eq(client.notes[#client.notes][3], "you_done")
    local frames = client.frames
    W.seconds(5)
    eq(client.frames, frames, "nothing runs any more")
    eq(W.busy(60000), 0)
end)

test("stopping the bar tells the server, and the next press starts again", function()
    served()
    go()
    client.commands.raven_council_work()
    W.run(1000)
    client.cancel = true
    W.run(300)
    eq(CouncilServices.of("thief").done, 0)
    client.commands.raven_council_work()
    W.run(5500)
    eq(CouncilServices.of("thief").done, 1)
end)

test("the key away from the rubbish sends nothing", function()
    served()
    client.commands.raven_council_work()
    W.run(200)
    eq({ client.bar, #W.flags }, { nil, 0 })
end)

test("everything on the screen has its switch, and without them no frame is used", function()
    served(function(config)
        config.Features.show, config.Features.peace = false, false
    end)
    eq({ client.text, client.props, client.blips, client.frames, client.marker, next(client.off) }, { nil, 0, 0, 0 })
    go()
    client.commands.raven_council_work()
    W.run(5800)
    eq(CouncilServices.of("thief").done, 1)
end)

test("leaving the character clears the screen, and without a body nobody is moved", function()
    served()
    net["esx:onPlayerLogout"]()
    W.run(300)
    eq({ client.text, client.props, client.blips, client.out.getService() }, { nil, 0, 0 })
    local moved = client.moved
    net["raven_council:bring"](1.0, 2.0, 3.0, 0.0)
    eq(client.moved, moved)
end)

test("the resource stops: the text goes, and the hook hears of it", function()
    served()
    local ended = 0
    Config.Hooks.OnServiceEnd = function()
        ended = ended + 1
    end
    W.fire("onResourceStop", "raven_council")
    eq({ ended, client.text, client.blips }, { 1, nil, 0 })
end)

test("over while the screen goes dark: nobody is moved", function()
    start(4)
    W.call(client.server.giveService, 4, 3, "Because", { place = "vespucci" })
    for _ = 1, 400 do
        W.run(10)
        if client.dark then
            break
        end
    end
    eq(client.dark, true)
    W.call(client.server.endService, 4)
    W.run(1000)
    eq({ client.moved, client.dark }, { 0, false })
end)

test("an answer that comes after the job or the menu is gone opens nothing", function()
    start(1)
    open()
    top().choose({ current = { name = "service" }, elements = {} })
    net["esx:setJob"]({ name = "unemployed", grade = 0, onDuty = true })
    W.run(300)
    eq(#client.open, 0)

    start(1)
    client.out.openService()
    W.run(300)
    W.slow = 8000
    choose("History")
    client.out.openService()
    eq(#client.open, 0)
    W.run(20000)
    eq(#client.open, 0)
    W.slow = nil
    client.out.openService()
    W.run(300)
    eq(#client.open, 1)
end)

test("a grade with only the history finds it", function()
    start(1, function(config)
        config.Council.council = { [0] = { "menu", "log" } }
    end)
    open()
    choose("Community service")
    eq(labels(), { "History" })
end)

test("nothing went wrong on the way", function()
    eq(W.errors, {})
end)
