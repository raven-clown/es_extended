local Hand, ClientApps, Settings, Around, Dots, Camera, Mine, Work = PhoneHand, PhoneClientApps, PhoneSettings, PhoneAround, PhoneDots, PhoneCamera, PhoneWorkClient, PhoneWork
local L = Config.Locale
local notice = RavenNotice.new(L)
local RESOURCE <const> = GetCurrentResourceName()
local ANSWER_MS <const> = 12000

--@ page: the web page is there. booted: it knows this character. asked: the server was asked to open and has not answered
local page, booted, shown, asked = false, false, false, false
local typing, light = false, false
--@ The page plays music, also while the phone is put away
local playing = false
local model = 1
local blocked = {}
local job = nil
--@ Requests of the page: { [id] = callback }
local pending, lastId = {}, 0
--@ Alarms in city time need the clock while the phone is put away
local clockWatch, clockRuns = false, false
local waitingPage = nil
--@ What waits on the icons, the calls of this player, and who in them turned the microphone off
local badges, calls = {}, {}
local talking, quieted = false, {}
--@ Without what is wrong in the config, so a place in it is the same one the server means
local services <const> = PhoneRequest.services(Config.Services)

local function send(action, data)
    data = data or {}
    data.action = action
    SendNUIMessage(data)
end

Around.send, Camera.send = send, send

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
    local name, dark, degrees = Config.Hooks.Weather()
    local sky = ("%s:%s:%s"):format(name or "", dark, degrees)
    if force or minute ~= lastMinute or sky ~= lastSky then
        lastMinute, lastSky = minute, sky
        send("city", { minute = minute, length = Config.Hooks.MinuteLength(), weather = name, blackout = dark, degrees = degrees })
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

--@ Falling, swimming or getting into a car takes the arm away. Looked at twice a second while the phone is open or at the ear
local close
local minds = false
local function mind()
    if minds then
        return
    end
    minds = true
    CreateThread(function()
        while shown or talking do
            local ped = PlayerPedId()
            if shown and (IsEntityDead(ped) and not Config.WhileDead or not Config.WhileSwimming and IsPedSwimming(ped)) then
                close()
            elseif not IsEntityDead(ped) then
                Hand.raise(not shown)
            end
            Wait(500)
        end
        minds = false
        Hand.lower()
    end)
end

local function focus()
    --@ The camera is aimed with the mouse, so there is no cursor and the game hears it
    local camera = Camera.isOn()
    SetNuiFocus(shown, shown and not camera)
    SetNuiFocusKeepInput(shown and (camera or Config.Walk and not typing))
end
Camera.focus = focus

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
    Hand.raise()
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
    Dots.hide()
    Camera.stop()
    focus()
    send("close")
    if talking then
        Hand.raise(true)
    else
        Hand.lower()
    end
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
        waitingPage = nil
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
        if data.work then
            Mine.set(data.work[1], data.work[2], data.work[3])
        end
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

local function finish(id, value, why, extra)
    local cb = pending[id]
    if cb then
        pending[id] = nil
        cb({ value = value, why = reason(why), extra = extra })
    end
end

RegisterNetEvent("raven_phone:answer", finish)

--@ Both are new: a config from before does not have them, and then they are off
local ASKS <const>, NOTES <const> = Config.Features.requests == true, Config.Features.workNotices == true
local EVENTS <const> = { self = true, plan = true, bank = true, share = true, shop = Config.Features.shops, bill = true, envelope = Config.Features.envelopes, billing = Config.Features.billing, feed = true, story = Config.Features.stories, desk = ASKS or NOTES, music = true, picture = true, app = true, chat = true, call = Config.Calls.enable }

--@ cb gets { value, why, extra }
local function askServer(name, what, args, count, cb)
    lastId = lastId + 1
    local id = lastId
    pending[id] = cb
    TriggerServerEvent("raven_phone:" .. name, id, what, table.unpack(args, 1, count))
    SetTimeout(ANSWER_MS, function()
        finish(id, nil, "no_answer")
    end)
end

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
    --@ Who is next to the player is something the page can not know
    if data.event == "share" and (data.what == "near" or data.what == "scan") then
        local S = Config.Share
        args, data.count = { Around.near(data.what == "near" and S.range or S.scan, S.most) }, 1
    end
    --@ Where they are is for the dots, the page only gets those the player can pay at
    if data.event == "shop" and data.what == "scan" then
        local answer = cb
        Dots.want()
        cb = function(got)
            if got.value then
                got.value = Dots.show(got.value)
            end
            answer(got)
        end
    end
    for i = 1, tonumber(data.count) or 0 do
        if args[i] == false and data.event == "app" then
            args[i] = nil
        elseif type(args[i]) == "number" then
            args[i] = math.tointeger(args[i]) or args[i]
        end
    end
    askServer(data.event, data.what, args, tonumber(data.count) or #args, cb)
end)

--@ The services the player has a job for, on duty or not
---@return table[]
local function myServices()
    local out = {}
    for _, service in ipairs(services) do
        local grade = job and service.jobs[job.name]
        if grade and (tonumber(job.grade) or 0) >= grade then
            out[#out + 1] = service
        end
    end
    return out
end

local function callsBack()
    return ASKS and Config.Calls.enable == true and Config.Requests.back.enable == true
end

--@ The server tells whoever goes on duty. After a new start of this script, or of the page, somebody has to ask
local function refreshDesk()
    if #myServices() == 0 then
        return
    end
    if ASKS then
        askServer("desk", "list", {}, 0, function(got)
            if got.value then
                send("desks", { places = got.value[1], rows = got.value[2], done = got.value[3] })
            end
        end)
    end
    if not Mine.known() then
        askServer("desk", "work", {}, 0, function(got)
            if got.value then
                Mine.set(got.value[1], got.value[2], got.value[3])
                send("work", Mine.page())
            end
        end)
    end
end

--@ What job scripts have for the page of work notifications: { { service, rows }, ... }
RegisterNUICallback("workRows", function(_, cb)
    CreateThread(function()
        local out = {}
        for _, service in ipairs(NOTES and myServices() or {}) do
            local make = (Config.WorkRows or {})[service.name]
            local ok, rows = pcall(make or function() end)
            local list = {}
            for _, row in ipairs(ok and type(rows) == "table" and rows or {}) do
                if type(row) == "table" and Work.isKey(row.key) then
                    list[#list + 1] = { key = row.key, label = tostring(row.label or row.key), text = row.text, parts = row.parts }
                end
            end
            if #list > 0 then
                out[#out + 1] = { service = service.name, rows = list }
            end
        end
        cb({ groups = out })
    end)
end)

RegisterNUICallback("close", function(_, cb)
    cb({})
    close()
end)

RegisterNUICallback("scanned", function(_, cb)
    cb({})
    Dots.hide()
end)

RegisterNUICallback("camera", function(data, cb)
    if data.on == true and shown and Config.Features.camera then
        return CreateThread(function()
            cb({ on = Camera.start(data.front == true) })
        end)
    end
    Camera.stop()
    cb({ on = false })
end)

--@ The phone goes away while the player chooses the place of a shop and comes back with it
RegisterNUICallback("aim", function(_, cb)
    if not Config.Features.shops or not shown then
        return cb({})
    end
    CreateThread(function()
        close()
        local spot = Dots.place(function()
            return shown or next(blocked) ~= nil or not Config.FrameworkLoaded()
        end)
        open()
        cb(spot or {})
    end)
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
    light = data.on == true and Config.Features.light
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

--@ Where the player is, for a message
RegisterNUICallback("spot", function(_, cb)
    local at = GetEntityCoords(PlayerPedId())
    cb({ x = at.x, y = at.y })
end)

RegisterNUICallback("placeName", function(data, cb)
    local x, y = tonumber(data.x), tonumber(data.y)
    cb({ name = x and y and Config.Hooks.PlaceName(x + 0.0, y + 0.0) or "" })
end)

RegisterNUICallback("waypoint", function(data, cb)
    cb({})
    local x, y = tonumber(data.x), tonumber(data.y)
    if x and y then
        SetNewWaypoint(x + 0.0, y + 0.0)
    end
end)

--@ The page read something, so the icons are right after a new start of it too
RegisterNUICallback("badge", function(data, cb)
    cb({})
    if type(data.id) == "string" then
        badges[data.id] = tonumber(data.count) or 0
    end
end)

--@ The phone rings or is quiet again. People nearby hear that
RegisterNUICallback("loud", function(data, cb)
    cb({})
    if data.kind == "playing" then
        playing = data.off ~= true
        return
    end
    local A = Config.Around
    if data.off then
        Around.stop(data.kind)
    elseif data.kind == "music" then
        local S = Config.Music.speaker
        if Config.Features.musicSpeaker then
            Around.start("music", S.range, S.most, data.song, data.volume, tonumber(data.at) or 0)
        end
    elseif not A.enable then
        return
    elseif data.kind == "ping" and A.notices then
        Around.once(A.range, A.most, data.tone, data.volume)
    elseif data.kind == "call" and A.calls or data.kind == "alarm" and A.alarms then
        Around.start(data.kind, A.range, A.most, data.tone, data.volume)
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
    send("character", { clock = GetResourceKvpString("clock:" .. tostring(Config.FrameworkIdentifier())), job = job and { name = job.name, grade = job.grade }, badges = badges })
    send("calls", { calls = calls, has = carries() })
    if Mine.known() then
        send("work", Mine.page())
    end
    refreshDesk()
end

--@ The key the player has for the phone now. Config.Open.key is only the first one
local function key()
    local name = Config.Open.command and GetControlInstructionalButton(0, joaat(Config.Open.command) | 0x80000000, true)
    return type(name) == "string" and name:match("^t_(.+)$") or Config.Open.key
end

RegisterNUICallback("ready", function(_, cb)
    page = true
    local features = {}
    for name, value in pairs(Config.Features) do
        features[name] = value
    end
    features.requests, features.workNotices = ASKS, NOTES
    local P, M, S, T, C = Config.Pictures, Config.Messages, Config.Stories, Config.Music, Config.Camera
    local shown_, poses = {}, {}
    for i, pose in ipairs(C.poses) do
        poses[i] = pose.name
    end
    for i, service in ipairs(services) do
        shown_[i] = { name = service.name, number = service.number, jobs = service.jobs, call = service.call and Config.Calls.enable, write = service.write and ASKS }
    end
    cb({
        locale = L,
        device = GetResourceKvpString("device"),
        config = {
            apps = Config.Apps, categories = Config.Categories, store = Config.Store.enable, defaults = Config.Defaults, wallpapers = Config.Wallpapers,
            finishes = Config.Finishes, tones = Config.Tones, weather = Config.Weather, limits = Config.Limits, notices = Config.Notices,
            number = Config.Number.pattern, nameHours = Config.ProfileNameHours, lockAfter = Config.LockAfter, model = Config.Models[1].label, key = key(),
            messages = { length = M.length, page = M.page, unsend = M.unsend, people = M.people, groupName = M.groupName, nick = M.nick, themes = M.themes, pins = M.pins, mute = M.mute },
            features = features, plans = Config.Plans, vibrate = Config.Vibrate, around = Config.Around, quiet = Config.Quiet, alarm = Config.Alarm, motion = Config.Motion,
            calls = { enable = Config.Calls.enable, people = Config.Calls.people, hide = Config.Calls.hide, speaker = Config.Calls.speaker.enable }, services = shown_,
            requests = { locate = Config.Requests.locate == true, back = callsBack(), hidden = Config.Requests.back.hidden == true }, status = Config.ServiceStatus ~= false, work = { off = Config.Work.off, locked = Config.Work.locked, quiet = Config.Work.quiet },
            share = { wait = Config.Share.wait, minutes = Config.Share.minutes }, bills = { note = Config.Bills.note }, shops = { name = Config.Shops.name }, envelopes = Config.Envelopes, feed = { length = Config.Feed.length, pictures = Config.Feed.pictures },
            stories = { length = S.length, seconds = S.seconds, papers = S.papers, hours = S.hours }, music = { clips = T.clips, player = T.player, cover = T.cover, large = T.large, name = T.name, volume = T.speaker.volume },
            camera = {
                keys = PhoneView.keys(C.keys), fps = C.fps, front = C.front, timers = C.timers, shapes = C.shapes, shape = C.shape, grid = C.grid, blur = C.blur.enable, flash = C.flash.enable, looks = C.looks, poses = poses,
            },
            pictures = {
                albumName = P.albumName, albums = P.albums, days = P.trashDays, enable = P.enable, ways = P.ways, hosts = P.hosts, side = P.side, size = P.size, linkSize = P.linkSize, quality = P.quality, smallSide = P.smallSide, smallSize = P.smallSize,
                most = P.most, api = address(), files = P.public or address() .. "/p",
            },
        },
    })
    pageApps()
    character()
end)

--@ One loop as long as somebody is quiet: the voice resource sets the volume again when people come and go
local function hearCalls(quiet)
    local now = {}
    for _, id in ipairs(quiet or {}) do
        now[id] = true
    end
    for id in pairs(quieted) do
        if not now[id] then
            Config.VoiceQuiet(id, false, talking)
        end
    end
    local runs = next(quieted) ~= nil
    quieted = now
    if next(now) and not runs then
        CreateThread(function()
            while next(quieted) do
                for id in pairs(quieted) do
                    Config.VoiceQuiet(id, true, true)
                end
                Wait(1000)
            end
        end)
    end
end

--@ Every call of the player whenever something about one changed: { id, state, ms, people, muted, service, speaker }. 3 is talking
local muted
--@ deaf: who must not get the own voice, while the microphone is off in the call the player talks in
local function hush(list, deaf)
    local id, off
    for _, call in ipairs(list) do
        if call[2] == 3 then
            id, off = call[1], call[5]
        end
    end
    local before = muted
    if not (off and deaf) then
        muted = nil
        --@ In another call, or in none, the voice resource has new targets already
        if before and before.id == id then
            Config.VoiceUnmute(before.ids)
        end
        return
    end
    muted = { id = id, ids = deaf }
    Config.VoiceMute(deaf)
    if not before then
        CreateThread(function()
            while muted do
                Wait(200)
                if muted then
                    Config.VoiceMute(muted.ids)
                end
            end
        end)
    end
end

local function onCalls(list, why, quiet, deaf)
    calls = list or {}
    local was = talking
    local speaker = false
    talking = false
    for _, call in ipairs(calls) do
        talking = talking or call[2] == 3
        speaker = speaker or call[2] == 3 and call[7] == true
    end
    if speaker and not Around.has("speaker") then
        Around.start("speaker", Config.Calls.speaker.range, Config.Calls.speaker.most)
    elseif not speaker then
        Around.stop("speaker")
    end
    hearCalls(quiet)
    hush(calls, deaf)
    if talking and not was then
        mind()
    elseif was and not talking and not shown then
        Hand.lower()
    end
    send("calls", { calls = calls, why = why and reason(why) or nil, has = carries() })
end

RegisterNetEvent("raven_phone:calls", onCalls)

RegisterNetEvent(Config.EventRoute.playerLoaded, function(data)
    booted, badges = false, {}
    Mine.forget()
    job = Config.FrameworkJob(data and data.job)
    character()
end)

RegisterNetEvent(Config.EventRoute.setJob, function(value)
    job = value
    send("job", { job = { name = value.name, grade = value.grade } })
end)

RegisterNetEvent(Config.EventRoute.playerLogout, function()
    close()
    booted, clockWatch, light, badges = false, false, false, {}
    Mine.forget()
    onCalls({})
    send("logout")
end)

RegisterNetEvent(Config.EventRoute.itemRemoved, function(_, count)
    if (count or 0) > 0 then
        return
    end
    --@ The core can hear the same event after this resource, and only then the bag is right
    SetTimeout(0, function()
        if (shown or light or Around.has("music") or playing) and not carries() then
            light, playing = false, false
            send("gone")
            close()
            TriggerServerEvent("raven_phone:open", false)
        end
    end)
end)

--@ A message for a phone that is put away shows its edge for a moment, or stays with the others for later
local function notify(value)
    if type(value) ~= "table" or not carries() then
        return false
    end
    send("notice", { notice = value })
    return true
end

--@ Of messages, for a page that shows them right away
local LIVE <const> = { message = true, read = true, typing = true, react = true, unsent = true, room = true, gone = true, plan = true, bank = true, bill = true, envelope = true, due = true, duecard = true, share = true, feed = true }

RegisterNetEvent("raven_phone:push", function(what, a, b, ...)
    if what == "notice" then
        notify(a)
    elseif what == "banks" then
        send("banks", { on = a })
    elseif what == "dues" then
        send("dues", { on = a })
    elseif what == "number" then
        send("number", { number = a })
    elseif LIVE[what] then
        local rest = { ... }
        if what == "message" then
            badges.messages = rest[2]
        elseif what == "gone" then
            badges.messages = b
        end
        send("live", { what = what, args = { a, b, ... }, has = what ~= "message" and what ~= "plan" and what ~= "bank" and what ~= "due" and what ~= "share" and what ~= "feed" or carries() })
    elseif what == "waiting" then
        badges.messages, badges.calls = a, b
        send("badge", { id = "messages", count = a })
        send("badge", { id = "calls", count = b })
    elseif what == "badge" then
        badges[a] = b
        send("badge", { id = a, count = b })
    elseif what == "refresh" then
        send("refresh", { id = a, name = b })
    elseif what == "desk" then
        send("desk", { code = a, args = { b, ... } })
    elseif what == "desks" then
        send("desks", { places = a, rows = b, done = (...) })
    elseif what == "work" then
        Mine.set(a, b, (...))
        send("work", Mine.page())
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

exports("isCameraOpen", function()
    return Camera.isOn()
end)

--@ Opens an app, and a page of it. Takes the phone out when it is put away
local function openApp(id, name, data)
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
end

exports("openApp", openApp)

--@ Whether a job script can offer to call back who a case came from
---@return boolean
exports("canCallBack", function()
    return callsBack() and carries()
end)

--@ Takes the phone out and calls back who asked a service for help. The server only does it for somebody who goes to the case
---@param service string name in Config.Services
---@param case integer the number of the case in the job script
---@return boolean opened
exports("callBack", function(service, case)
    return callsBack() and openApp("calls", "back", { service = tostring(service), case = case })
end)

exports("setBadge", function(id, count)
    count = math.max(0, math.min(999, math.floor(tonumber(count) or 0)))
    badges[id] = count
    send("badge", { id = id, count = count })
end)

--@ What the player turned off for a row of the work notifications: 1 all of it, 2 the sound, 4 the vibration, 8 the banner
---@param key string "down", "queue" or "case:rob"
---@return integer|nil now, integer|nil chosen without the break. nil as long as it is not known
exports("getWork", function(key)
    return Mine.bits(key)
end)

--@ Sets the same for one or more rows
---@param keys string[]
---@param bits integer
---@return boolean kept false when the server keeps one of them on
exports("setWork", function(keys, bits)
    if not Mine.change(keys, bits) then
        return false
    end
    send("work", Mine.page())
    askServer("desk", "set", { table.concat(keys, " "), bits }, 2, function(got)
        if got.value then
            return
        end
        --@ It was not saved, so what the server has is what counts
        askServer("desk", "work", {}, 0, function(real)
            if real.value then
                Mine.set(real.value[1], real.value[2], real.value[3])
                send("work", Mine.page())
            end
        end)
    end)
    return true
end)

--@ Whether the player ever set a row that starts like this, such as "case:"
---@param prefix string
---@return boolean
exports("choseWork", function(prefix)
    return Mine.chose(tostring(prefix or ""))
end)

--@ The phone in the bag vibrates for something a job script shows by itself, when its owner wants that for this row
---@param key string
exports("buzzWork", function(key)
    local now = Mine.bits(key)
    if now and now & (Work.OFF | Work.STILL) == 0 and carries() then
        send("buzz")
    end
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
    if name == RESOURCE then
        if shown then
            SetNuiFocus(false, false)
        end
        shown, talking = false, false
        Dots.stop()
        Camera.stop()
        hearCalls()
        Around.reset()
        Hand.lower()
    end
end)
