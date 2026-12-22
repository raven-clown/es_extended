local notes = RavenNote.new(Config)
local panels = RavenPanels.new(Config, notes)
local page = NotifyPage
local OWN <const> = GetCurrentResourceName()

local serial = 0
local counting = {}
local prompts, order = {}, {}
local onPage = nil
local composing = false

page.setup.announce = { max = Config.Announce.max, maxLetters = Config.Announce.maxLetters, choices = Config.Announce.choices,
    seconds = Config.Announce.seconds, maxTimes = Config.Announce.maxTimes, style = Config.Announce.style, senders = {} }
page.setup.countdown = { max = Config.Countdown.max, lastKind = Config.Countdown.lastKind, lastSeconds = Config.Countdown.lastSeconds }
page.setup.texts = Config.Texts
for i = 1, #Config.Announce.senders do
    local shown = panels.announce("x", i)
    page.setup.announce.senders[i] = { label = shown.title, kind = shown.kind, icon = shown.icon, style = shown.style }
end

local function announce(...)
    local note = panels.announce(...)
    if not note or not RavenHooks.allow("WillShowAnnounce", note) then
        return false
    end
    serial = serial + 1
    note.serial = serial
    if not page.send({ action = "announce", note = note }) then
        return false
    end
    page.hold("a" .. serial, true)
    page.play(note.sound, note)
    return true
end

exports("announce", function(options)
    return announce(panels.packAnnounce(options))
end)

RegisterNetEvent("raven_notify:announce", announce)

RegisterNUICallback("announceGone", function(list, cb)
    cb(1)
    for i = 1, #(type(list) == "table" and list or {}) do
        page.hold("a" .. tostring(list[i]), false)
    end
end)

local function stopCountdown(id)
    id = tostring(id)
    if not counting[id] then
        return false
    end
    counting[id] = nil
    page.hold("c" .. id, false)
    page.send({ action = "countdownStop", id = id })
    return true
end

local function countdown(options, owner)
    local note = panels.countdown(options)
    if not note then
        return nil
    end
    serial = serial + 1
    note.id = note.id or ("c%d"):format(serial)
    local mine = { owner = owner }
    counting[note.id] = mine
    page.send({ action = "countdown", note = note })
    page.hold("c" .. note.id, true)
    page.play(note.sound, note)
    local function at(left, run)
        SetTimeout(math.floor((note.seconds - left) * 1000), function()
            if counting[note.id] == mine then
                run()
            end
        end)
    end
    local marks, tick, last = panels.marks(note.id, note.seconds)
    for i = 1, #marks do
        at(marks[i].at, function()
            page.play(marks[i].sound, note)
            RavenHooks.run("OnCountdownMark", note.id, marks[i].at, note)
        end)
    end
    for left = 1, tick and Config.Sounds and last or 0 do
        at(left, function()
            page.play(tick, note)
        end)
    end
    SetTimeout(math.floor(note.seconds * 1000), function()
        if counting[note.id] == mine then
            counting[note.id] = nil
            page.hold("c" .. note.id, false)
            RavenHooks.run("OnCountdownEnd", note.id)
            TriggerEvent("raven_notify:countdownEnded", note.id)
        end
    end)
    return note.id
end

exports("countdown", function(options)
    return countdown(options, GetInvokingResource())
end)
exports("stopCountdown", stopCountdown)

RegisterNetEvent("raven_notify:countdown", function(packed)
    if type(packed) == "table" then
        countdown(panels.countdownRow.unpack(packed))
    end
end)
RegisterNetEvent("raven_notify:countdownStop", stopCountdown)

--@ The page has room for one prompt, the one that was shown last
local function refresh()
    local top = prompts[order[#order]]
    if top == onPage then
        return
    end
    onPage = top
    page.send({ action = "prompt", note = top and top.note or nil })
    page.hold("prompt", top ~= nil)
    if top then
        page.play(top.note.sound, top.note)
    end
end

local function forgetPrompt(key)
    if not prompts[key] then
        return false
    end
    prompts[key] = nil
    for i = #order, 1, -1 do
        if order[i] == key then
            table.remove(order, i)
        end
    end
    return true
end

local function same(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then
        return a == b
    end
    for key, value in pairs(a) do
        if not same(value, b[key]) then
            return false
        end
    end
    for key in pairs(b) do
        if a[key] == nil then
            return false
        end
    end
    return true
end

local function showPrompt(options, owner)
    local id = type(options) == "table" and options.id
    local key = id and tostring(id) or owner or OWN
    local text, kind = options, nil
    if type(options) == "table" then
        text, kind = options.text, options.kind
    end
    --@ Many scripts call this every frame. One that did not change keeps its place, or two of them would take turns
    local before = prompts[key]
    local plain = type(options) ~= "table" or not (options.keys or options.icon or options.position)
    if before and plain and before.plain and before.text == text and before.kind == kind then
        return true
    end
    local note = panels.prompt(options)
    if not note then
        return false
    end
    if before and same(before.note, note) then
        return true
    end
    forgetPrompt(key)
    prompts[key] = { note = note, owner = owner, text = text, kind = kind, plain = plain }
    order[#order + 1] = key
    refresh()
    return true
end

local function hidePrompt(id, owner)
    local done = forgetPrompt(id and tostring(id) or owner or OWN)
    refresh()
    return done
end

exports("prompt", function(options)
    return showPrompt(options, GetInvokingResource())
end)
exports("hidePrompt", function(id)
    return hidePrompt(id, GetInvokingResource())
end)
page.calls.prompt = function(owner, options)
    showPrompt(options, owner)
end
page.calls.hidePrompt = function(owner, id)
    hidePrompt(id, owner)
end

--@ The arguments esx_textui uses. owner comes from raven_core, for the script that called ESX.TextUI
exports("TextUI", function(message, kind, owner)
    return showPrompt({ text = message, kind = kind }, page.caller(owner))
end)
exports("HideUI", function(owner)
    return hidePrompt(nil, page.caller(owner))
end)

--@ The form. The server opens it with the numbers of the senders this player may use
RegisterNetEvent("raven_notify:compose", function(allowed, text)
    if type(allowed) ~= "table" or not allowed[1] or composing then
        return
    end
    --@ Without the page nothing could give the mouse back
    if page.send({ action = "compose", allowed = allowed, text = text }) then
        composing = true
        SetNuiFocus(true, true)
    end
end)

RegisterNUICallback("compose", function(data, cb)
    cb(1)
    if composing and type(data) == "table" then
        TriggerServerEvent("raven_notify:sendAnnounce", data.sender, data.text, data.seconds, data.times)
    end
end)

RegisterNUICallback("composeClose", function(_, cb)
    cb(1)
    if composing then
        composing = false
        SetNuiFocus(false, false)
    end
end)

RegisterNetEvent("raven_notify:answer", function(code)
    local key = panels.answer(code)
    if not key then
        return
    end
    if composing then
        page.send({ action = "composeAnswer", key = key })
    else
        exports[OWN]:push({ text = Config.Texts[key], kind = key == "sent" and "success" or "error" })
    end
end)

page.cleaners[#page.cleaners + 1] = function(resource)
    for id, entry in pairs(counting) do
        if entry.owner == resource then
            stopCountdown(id)
        end
    end
    local gone = {}
    for key, entry in pairs(prompts) do
        if entry.owner == resource then
            gone[#gone + 1] = key
        end
    end
    for i = 1, #gone do
        forgetPrompt(gone[i])
    end
    refresh()
end

AddEventHandler("onResourceStop", function(resource)
    if resource == OWN and composing then
        SetNuiFocus(false, false)
    end
end)

--@ Countdowns that started before this player joined
CreateThread(function()
    while not NetworkIsSessionStarted() do
        Wait(500)
    end
    TriggerServerEvent("raven_notify:late")
end)
