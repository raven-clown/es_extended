local notes = RavenNote.new(Config)
local texts = RavenNotice.new(RavenNote.texts(Config.Templates))
local OWN <const> = GetCurrentResourceName()
local EARLY_MAX <const> = 50

local ready = false
local early = {}
local showing, idOf = {}, {}
local held, moved = {}, {}
local driving = false
local serial = 0
local hidden, watching = false, false
--@ The resources that want everything hidden
local hiders = {}

--@ Takes a message back that the page has not seen yet
local function takeBack(number)
    for i = 1, #early do
        if early[i].serial == number then
            table.remove(early, i)
            return true
        end
    end
    return false
end

--@ The page may still be loading when the first messages come in. False when there are too many to keep
local function send(message)
    if ready then
        SendNUIMessage(message)
    elseif #early < EARLY_MAX then
        early[#early + 1] = message
    else
        return false
    end
    return true
end

local function applyHidden(value)
    --@ Natives answer 1, not true
    value = next(hiders) ~= nil or (value and value ~= 0) or false
    if value ~= hidden then
        hidden = value
        if ready then
            send({ action = "hidden", value = value })
        end
    end
end

local function applyDriving()
    local value = RavenHooks.ask("InVehicle", false)
    value = value and value ~= 0 or false
    if value ~= driving then
        driving = value
        send({ action = "driving", value = value })
    end
end

--@ Runs only while something is showing
local function watch()
    if watching then
        return
    end
    watching = true
    CreateThread(function()
        while next(showing) or next(held) do
            applyHidden(RavenHooks.ask("Hidden", false))
            if next(Config.MarginInVehicle or {}) then
                applyDriving()
            end
            Wait(250)
        end
        watching = false
        applyHidden(false)
    end)
end

--@ For the other files of the client. setup is what the page gets with its first answer,
--@ hold keeps the watch above awake for something that is not a message. calls are what the server can ask for,
--@ cleaners run with the name of every resource that stops
local page = {
    send = send,
    ready = function()
        return ready
    end,
    setup = {},
    calls = {},
    cleaners = {},
    hold = function(name, on)
        held[name] = on and true or nil
        if on then
            watch()
        end
    end,
    --@ Who called an export. raven_core calls for other scripts and says for which one
    caller = function(owner)
        local from = GetInvokingResource()
        return from == "raven_core" and type(owner) == "string" and owner or from
    end,
}
NotifyPage = page

local function forget(number)
    local id = idOf[number]
    local entry = id and showing[id]
    idOf[number] = nil
    if entry and entry.serial == number then
        showing[id] = nil
        RavenHooks.run("OnRemoved", entry.note)
    end
end

local function image(item)
    if not item.name then
        return nil
    end
    return RavenHooks.ask("ItemImage", nil, item.name)
end

--@ sound nil plays the one of the message or its kind, false none
local function show(note, owner, sound)
    if not note then
        return nil
    end
    local kind, icon = note.kind, note.icon
    if not RavenHooks.allow("WillShow", note) then
        return nil
    end
    if note.kind ~= kind and note.icon == icon then
        note.icon = nil
    end
    --@ Read again, the hook may have changed it
    note = notes.read(note)
    if not note then
        return nil
    end

    serial = serial + 1
    local own = note.id ~= nil
    note.id = note.id or ("n%d"):format(serial)
    local before = showing[note.id]
    if before then
        idOf[before.serial] = nil
        takeBack(before.serial)
    end
    showing[note.id] = { note = note, serial = serial, owner = owner or before and before.owner }
    idOf[serial] = note.id

    if note.item then
        note.item.image = image(note.item)
    end
    for i = 1, #(note.items or {}) do
        note.items[i].image = image(note.items[i])
    end

    if not send({ action = "show", note = note, serial = serial, own = own }) then
        showing[note.id], idOf[serial] = nil, nil
        return nil
    end
    if sound == nil then
        sound = note.sound
    end
    if sound == nil then
        sound = (note.item and Config.Items or Config.Kinds[note.kind] or {}).sound
    end
    page.play(sound, note)
    RavenHooks.run("OnShown", note)
    watch()
    return note.id
end

local function push(options, owner)
    return show(notes.read(options), owner)
end

local function update(id, options)
    local entry = showing[tostring(id)]
    if not entry then
        return false
    end
    --@ A counter that changes all the time makes a sound only when it asks for one
    local sound = type(options) == "table" and options.sound or false
    return show(notes.merge(entry.note, options), entry.owner, sound) ~= nil
end

local function remove(id)
    local entry = showing[tostring(id)]
    if not entry then
        return false
    end
    if takeBack(entry.serial) then
        forget(entry.serial)
    else
        send({ action = "remove", serial = entry.serial })
    end
    return true
end

local function removeAll(owner)
    local ids = {}
    for id, entry in pairs(showing) do
        if not owner or entry.owner == owner then
            ids[#ids + 1] = id
        end
    end
    for i = 1, #ids do
        remove(ids[i])
    end
end

--@ False only when items are off, so raven_core writes them itself. nil when a hook left this one out
local function item(name, label, count, options, owner)
    if not Config.Items.enable then
        return false
    end
    return show(notes.itemNote(name, label, count, type(options) == "table" and options or nil), owner)
end

local function template(owner, name, ...)
    local base = Config.Templates[name]
    local id = base and texts.id(name)
    if not id then
        print(("^3[raven_notify] there is no template named %s in config.templates.lua^7"):format(tostring(name)))
        return nil
    end
    local options = {}
    for key, value in pairs(base) do
        options[key] = value
    end
    options.text = texts.read(id * 4, ...)
    return push(options, owner)
end

exports("push", function(options)
    return push(options, GetInvokingResource())
end)

--@ A list of what push takes. Returns the ids, false in the place of one that did not show
local function pushMany(list, owner)
    local ids = {}
    for i = 1, #(type(list) == "table" and list or {}) do
        ids[i] = push(list[i], owner) or false
    end
    return ids
end

exports("pushMany", function(list)
    return pushMany(list, GetInvokingResource())
end)

exports("update", update)
exports("remove", remove)

exports("template", function(name, ...)
    return template(GetInvokingResource(), name, ...)
end)

exports("item", function(name, label, count, options)
    return item(name, label, count, options, GetInvokingResource())
end)

--@ Closes everything, or only what one resource showed
exports("clear", function(resource)
    removeAll(resource)
end)

page.calls.clear = function(_, resource)
    removeAll(resource)
end

--@ For cutscenes and full screen menus. The time stands still while the messages are hidden.
--@ They come back when nobody hides them any more
page.calls.hide = function(owner, value)
    hiders[owner or OWN] = value == true or nil
    applyHidden(RavenHooks.ask("Hidden", false))
end
exports("hide", function(value)
    page.calls.hide(GetInvokingResource(), value)
end)

local function move(position, x, y, owner)
    position = notes.position(position)
    x, y = RavenNote.number(x), RavenNote.number(y)
    moved[position] = (x or y) and { x = x, y = y, owner = owner } or nil
    send({ action = "move", position = position, x = x, y = y })
end

--@ Moves one position while something of yours is in its way. x and y are the room to the edge like in Config.Margin,
--@ without them it goes back
exports("move", function(position, x, y)
    move(position, x, y, GetInvokingResource())
end)
page.calls.move = function(owner, position, x, y)
    move(position, x, y, owner)
end

--@ The arguments raven_core and exports.esx_notify:Notify use
exports("Notify", function(kind, duration, text, title, position)
    return push({ kind = kind, duration = duration, text = text, title = title, position = position }, GetInvokingResource())
end)

--@ owner comes only with messages that stay, the server says when that resource stops
RegisterNetEvent("raven_notify:show", function(packed, owner)
    if type(packed) == "table" then
        push(notes.row.unpack(packed), owner)
    else
        push(packed)
    end
end)

RegisterNetEvent("raven_notify:many", function(list)
    if type(list) == "table" then
        pushMany(notes.row.unpackAll(list))
    end
end)

--@ code is the place in shared/domain/calls.lua, owner the resource on the server or false
RegisterNetEvent("raven_notify:call", function(code, owner, ...)
    local call = page.calls[RavenNotifyCalls[code]]
    if call then
        call(owner or nil, ...)
    end
end)

RegisterNetEvent("raven_notify:update", function(id, packed)
    if type(packed) == "table" then
        update(id, notes.row.unpack(packed))
    end
end)

RegisterNetEvent("raven_notify:item", function(name, label, count, options)
    item(name, label, count, options)
end)

RegisterNetEvent("raven_notify:remove", remove)

RegisterNetEvent("raven_notify:template", function(id, ...)
    local name = texts.key(id)
    if name then
        template(nil, name, ...)
    end
end)

page.cleaners[1] = function(resource)
    if hiders[resource] then
        hiders[resource] = nil
        applyHidden(RavenHooks.ask("Hidden", false))
    end
    for position, entry in pairs(moved) do
        if entry.owner == resource then
            move(position)
        end
    end
    removeAll(resource)
end

local function clean(resource)
    if type(resource) == "string" and resource ~= OWN then
        for i = 1, #page.cleaners do
            page.cleaners[i](resource)
        end
    end
end

AddEventHandler("onClientResourceStop", clean)
--@ The same for a resource that has only a server side
RegisterNetEvent("raven_notify:stopped", clean)

RegisterNUICallback("ready", function(_, cb)
    cb({
        kinds = Config.Kinds,
        margin = Config.Margin,
        marginInVehicle = Config.MarginInVehicle,
        newestAtEdge = Config.NewestAtEdge,
        max = Config.Max,
        whenFull = Config.WhenFull,
        maxWaiting = Config.MaxWaiting,
        group = Config.Group,
        timeLine = Config.TimeLine,
        items = { max = Config.Items.max, merge = Config.Items.merge, images = Config.Items.images, ext = Config.Items.ext },
        look = Config.Look,
        designs = (RavenLook.designs(Config.Look)),
        panels = page.setup,
    })
    ready = true
    for i = 1, #early do
        SendNUIMessage(early[i])
    end
    early = {}
    if hidden then
        SendNUIMessage({ action = "hidden", value = true })
    end
end)

RegisterNUICallback("gone", function(list, cb)
    cb(1)
    for i = 1, #(type(list) == "table" and list or {}) do
        forget(list[i])
    end
end)

if Config.TestCommand then
    RegisterCommand(Config.TestCommand, function()
        for name in pairs(Config.Kinds) do
            push({ kind = name, title = name, text = "The quick brown fox, ภาษาไทย ~y~colour~s~ and <b>bold</b>" })
        end
        item("bread", "Bread", 3)
        item("water", "Water", -1)
    end, false)
end
