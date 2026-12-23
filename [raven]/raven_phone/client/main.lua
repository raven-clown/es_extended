local Hand, ClientApps, Settings = PhoneHand, PhoneClientApps, PhoneSettings
local L = Config.Locale
local notice = RavenNotice.new(L)
local RESOURCE <const> = GetCurrentResourceName()
local ANSWER_MS <const> = 12000

--@ page: the web page is there. booted: it knows this character. asked: the server was asked to open and has not answered
local page, booted, shown, asked = false, false, false, false
local typing, light = false, false
local model = 1
local blocked = {}
local job = nil
--@ Requests of the page: { [id] = callback }
local pending, lastId = {}, 0
--@ Alarms in city time need the clock while the phone is put away
local clockWatch, clockRuns = false, false
local waitingPage = nil

local function send(action, data)
    data = data or {}
    data.action = action
    SendNUIMessage(data)
end

local function reason(why)
    if type(why) == "number" then
        return notice.key(why)
    end
    return why
end

local function say(why, kind, ...)
    local text = type(why) == "string" and type(L[why]) == "string" and L[why] or why
    if type(text) == "string" then
        Config.Hooks.Notify(select("#", ...) > 0 and text:format(...) or text, kind, L[why] and why or nil)
    end
end

RegisterNetEvent("raven_phone:notify", function(...)
    local text, kind, key = notice.read(...)
    Config.Hooks.Notify(text, kind, key)
end)

local function carries(index)
    if not Config.NeedItem then
        return true
    end
    if index then
        return Config.FrameworkCount(Config.Models[index].item) > 0
    end
    for i = 1, #Config.Models do
        if carries(i) then
            return true
        end
    end
    return false
end

local function address()
    return Config.Pictures.url or ("http://%s/%s"):format(GetCurrentServerEndpoint() or "127.0.0.1:30120", RESOURCE)
end

--@ The city: its clock, how long a minute is, the sky and whether the lights are out
local lastMinute, lastSky = -1, nil
local function city(force)
    local minute = GetClockHours() * 60 + GetClockMinutes()
    local name, dark = Config.Hooks.Weather()
    local sky = ("%s:%s"):format(name or "", dark)
    if force or minute ~= lastMinute or sky ~= lastSky then
        lastMinute, lastSky = minute, sky
        send("city", { minute = minute, length = Config.Hooks.MinuteLength(), weather = name, blackout = dark })
    end
end

local function runClock()
    if clockRuns then
        return
    end
    clockRuns = true
    CreateThread(function()
        while shown or clockWatch do
            city()
            Wait(shown and 500 or 1000)
        end
        clockRuns = false
    end)
end

local OFF <const> = { 14, 15, 16, 17, 24, 25, 37, 45, 68, 69, 70, 91, 92, 114, 140, 141, 142, 157, 158, 159, 160, 161, 162, 163, 164, 165, 199, 200, 245, 257, 263, 264, 331 }

local function holdControls()
    CreateThread(function()
        local me = PlayerId()
        while shown do
            for i = 1, #OFF do
                DisableControlAction(0, OFF[i], true)
            end
            if not (Config.LookWithMouse and IsDisabledControlPressed(0, 25)) then
                DisableControlAction(0, 1, true)
                DisableControlAction(0, 2, true)
            end
            DisablePlayerFiring(me, true)
            Wait(0)
        end
        --@ The key that closed the phone would open the pause menu
        local stop = GetGameTimer() + 350
        while GetGameTimer() < stop do
            DisableControlAction(0, 199, true)
            DisableControlAction(0, 200, true)
            Wait(0)
        end
    end)
end

--@ Falling, swimming or getting into a car takes the arm away. Looked at twice a second while the phone is open
local close
local function mind()
    CreateThread(function()
        while shown do
            local ped = PlayerPedId()
            if IsEntityDead(ped) and not Config.WhileDead or not Config.WhileSwimming and IsPedSwimming(ped) then
                return close()
            end
            Hand.raise()
            Wait(500)
        end
    end)
end

local function focus()
    SetNuiFocus(shown, shown)
    SetNuiFocusKeepInput(shown and Config.Walk and not typing)
end

local function show()
    if shown then
        return
    end
    shown, typing = true, false
    focus()
    send("open", { model = Config.Models[model].label, light = light })
    if waitingPage then
        send("goto", waitingPage)
        waitingPage = nil
    end
    city(true)
    runClock()
    holdControls()
    mind()
    RavenHooks.run("Opened")
end

--@ quiet: the server knows already
function close(quiet)
    asked = false
    if not shown then
        return
    end
    shown, typing = false, false
    focus()
    send("close")
    Hand.lower()
    if not quiet then
        TriggerServerEvent("raven_phone:open", false, model, light)
    end
    RavenHooks.run("Closed")
end

---@param index integer|nil The phone that was used from the bag
---@return boolean asked
local function open(index)
    if shown or asked or not page or not Config.FrameworkLoaded() or next(blocked) or IsPauseMenuActive() then
        return false
    end
    if not carries(index) then
        say("no_phone", "error")
        return false
    end
    local ped = PlayerPedId()
    if not Config.WhileDead and IsEntityDead(ped) or not Config.WhileSwimming and IsPedSwimming(ped) then
        say("cannot", "error")
        return false
    end
    if not Config.WhileDriving and GetPedInVehicleSeat(GetVehiclePedIsIn(ped, false), -1) == ped then
        say("driving", "error")
        return false
    end
    local allowed, why = RavenHooks.allow("CanOpen")
    if not allowed then
        say(why or "cannot", "error")
        return false
    end
    asked = true
    model = index or model
    TriggerServerEvent("raven_phone:open", true, model, light, not booted)
    --@ After the first time everything is here, so the phone does not wait for the answer
    if booted then
        show()
    else
        SetTimeout(ANSWER_MS, function()
            asked = false
        end)
    end
    return true
end

RegisterNetEvent("raven_phone:open", function(on, value, data)
    asked = false
    if not on then
        close(true)
        if value then
            say(reason(value), "error")
        end
        return
    end
    model = value or model
    if data then
        booted = true
        ClientApps.fromServer(data.apps)
        data.apps = nil
        send("boot", { data = data })
    end
    if next(blocked) then
        return TriggerServerEvent("raven_phone:open", false, model, light)
    end
    show()
end)

RegisterNetEvent("raven_phone:take", function(index)
    if shown then
        close()
    else
        open(index)
    end
end)

if Config.Open.command then
    RegisterCommand(Config.Open.command, function()
        if shown then
            close()
        else
            open()
        end
    end, false)
    RegisterKeyMapping(Config.Open.command, L.key_open, "keyboard", Config.Open.key)
end

local function finish(id, value, why)
    local cb = pending[id]
    if cb then
        pending[id] = nil
        cb({ value = value, why = reason(why) })
    end
end

RegisterNetEvent("raven_phone:answer", finish)

local EVENTS <const> = { self = true, picture = true, app = true }

--@ { event, what, args, count }. Empty places in args are false, a list with holes does not survive the way
RegisterNUICallback("ask", function(data, cb)
    if not EVENTS[data.event] or type(data.args) ~= "table" then
        return cb({ why = "failed" })
    end
    local args = data.args
    if data.event == "app" and ClientApps.isOwn(args[1]) then
        CreateThread(function()
            local value, why = ClientApps.run(args[1], data.what, args[2] or nil, args[3] ~= false and args[3] or nil, args[4] ~= false and args[4] or nil)
            cb({ value = value, why = why })
        end)
        return
    end
    lastId = lastId + 1
    local id = lastId
    pending[id] = cb
    for i = 1, tonumber(data.count) or 0 do
        if args[i] == false and data.event == "app" then
            args[i] = nil
        end
    end
    TriggerServerEvent("raven_phone:" .. data.event, id, data.what, table.unpack(args, 1, tonumber(data.count) or #args))
    SetTimeout(ANSWER_MS, function()
        finish(id, nil, "no_answer")
    end)
end)

RegisterNUICallback("close", function(_, cb)
    cb({})
    close()
end)

RegisterNUICallback("typing", function(data, cb)
    cb({})
    typing = data.on == true
    if shown then
        focus()
    end
end)

RegisterNUICallback("light", function(data, cb)
    cb({})
    light = data.on == true
    TriggerServerEvent("raven_phone:open", shown, model, light)
end)

--@ What stays on this computer: how the phone sits on the screen for everybody, alarms and timers for each character
RegisterNUICallback("keep", function(data, cb)
    cb({})
    if data.name == "device" and type(data.value) == "string" and #data.value < 2000 then
        SetResourceKvp("device", data.value)
    elseif data.name == "clock" and type(data.value) == "string" and #data.value < 8000 then
        SetResourceKvp("clock:" .. tostring(Config.FrameworkIdentifier()), data.value)
    end
end)

RegisterNUICallback("watch", function(data, cb)
    cb({})
    clockWatch = data.on == true
    if clockWatch then
        city(true)
        runClock()
    end
end)

--@ An alarm only rings with a phone in the bag
RegisterNUICallback("canRing", function(_, cb)
    cb({ yes = Config.FrameworkLoaded() == true and carries() })
end)

--@ The page of an app talks to its own resource, this only passes on what the phone itself knows
RegisterNUICallback("appEvent", function(data, cb)
    cb({})
    if type(data.id) == "string" and ClientApps.has(data.id) then
        TriggerEvent("raven_phone:app:" .. (data.on and "opened" or "closed"), data.id)
    end
end)

local function pageApps(gone)
    if page then
        send("apps", { apps = ClientApps.list(), gone = gone })
    end
end

ClientApps.changed = pageApps

local function character()
    if not page or not Config.FrameworkLoaded() then
        return
    end
    job = Config.FrameworkJob(job)
    send("character", { clock = GetResourceKvpString("clock:" .. tostring(Config.FrameworkIdentifier())), job = job and { name = job.name, grade = job.grade } })
end

RegisterNUICallback("ready", function(_, cb)
    page = true
    local P = Config.Pictures
    cb({
        locale = L,
        device = GetResourceKvpString("device"),
        config = {
            apps = Config.Apps, categories = Config.Categories, store = Config.Store.enable, defaults = Config.Defaults, wallpapers = Config.Wallpapers,
            finishes = Config.Finishes, tones = Config.Tones, weather = Config.Weather, limits = Config.Limits, notices = Config.Notices,
            number = Config.Number.pattern, nameHours = Config.ProfileNameHours, lockAfter = Config.LockAfter, model = Config.Models[1].label, key = Config.Open.key,
            pictures = {
                enable = P.enable, ways = P.ways, hosts = P.hosts, side = P.side, size = P.size, quality = P.quality, smallSide = P.smallSide, smallSize = P.smallSize,
                most = P.most, api = address(), files = P.public or address() .. "/p",
            },
        },
    })
    pageApps()
    character()
end)

RegisterNetEvent(Config.EventRoute.playerLoaded, function(data)
    booted = false
    job = Config.FrameworkJob(data and data.job)
    character()
end)

RegisterNetEvent(Config.EventRoute.setJob, function(value)
    job = value
    send("job", { job = { name = value.name, grade = value.grade } })
end)

AddEventHandler(Config.EventRoute.playerLogout, function()
    close()
    booted, clockWatch, light = false, false, false
    send("logout")
end)

AddEventHandler(Config.EventRoute.itemRemoved, function(_, count)
    if (count or 0) <= 0 and (shown or light) and not carries() then
        light = false
        close()
        TriggerServerEvent("raven_phone:open", false)
    end
end)

--@ A message for a phone that is put away shows its edge for a moment, or stays with the others for later
local function notify(value)
    if type(value) ~= "table" or not carries() then
        return false
    end
    send("notice", { notice = value })
    return true
end

RegisterNetEvent("raven_phone:push", function(what, a, b)
    if what == "notice" then
        notify(a)
    elseif what == "number" then
        send("number", { number = a })
    elseif what == "badge" then
        send("badge", { id = a, count = b })
    elseif what == "refresh" then
        send("refresh", { id = a, name = b })
    end
end)

RegisterNetEvent("raven_phone:apps", function(list, gone)
    ClientApps.fromServer(list, gone)
end)

--@ value = { app, title, text, sound = false, page, data }
exports("notify", function(value)
    if type(value) ~= "table" then
        return false
    end
    return notify({
        app = Settings.appId(value.app) and value.app or "settings", title = tostring(value.title or ""):sub(1, 200), text = tostring(value.text or ""):sub(1, 800),
        silent = value.sound == false or nil, page = type(value.page) == "string" and value.page or nil, data = value.data,
    })
end)

exports("open", function()
    return open()
end)

exports("close", function()
    local was = shown
    close()
    return was
end)

exports("isOpen", function()
    return shown
end)

--@ Opens an app, and a page of it. Takes the phone out when it is put away
exports("openApp", function(id, name, data)
    local go = { id = id, page = name, data = data }
    if shown then
        send("goto", go)
        return true
    end
    waitingPage = go
    if open() then
        return true
    end
    waitingPage = nil
    return false
end)

exports("setBadge", function(id, count)
    send("badge", { id = id, count = math.max(0, math.min(999, math.floor(tonumber(count) or 0))) })
end)

--@ Sends something to the web page of an app of the calling resource
exports("sendApp", function(id, data)
    if not ClientApps.has(id) then
        return false
    end
    send("toApp", { id = id, data = data })
    return true
end)

--@ Keeps the phone away, for a cutscene or a minigame. Every resource lifts only its own
exports("block", function(on)
    local by = GetInvokingResource() or RESOURCE
    blocked[by] = on ~= false or nil
    if blocked[by] then
        close()
    end
end)

AddEventHandler("onClientResourceStop", function(name)
    blocked[name] = nil
    if name == RESOURCE and shown then
        SetNuiFocus(false, false)
        Hand.lower()
    end
end)
