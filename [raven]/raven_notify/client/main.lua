local notes = RavenNote.new(Config)
local texts = RavenNotice.new(RavenNote.texts(Config.Templates))
local OWN <const> = GetCurrentResourceName()
local EARLY_MAX <const> = 50

local ready = false
local early = {}
local showing, idOf = {}, {}
local serial = 0
local hidden, asked, watching = false, false, false
local hider = nil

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
    value = asked or (value and value ~= 0) or false
    if value ~= hidden then
        hidden = value
        if ready then
            send({ action = "hidden", value = value })
        end
    end
end

--@ Runs only while something is showing
local function watch()
    if watching then
        return
    end
    watching = true
    CreateThread(function()
        while next(showing) do
            applyHidden(RavenHooks.ask("Hidden", false))
            Wait(250)
        end
        watching = false
        applyHidden(false)
    end)
end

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

local function show(note, owner)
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
    local sound = Config.Sounds and not note.item and (Config.Kinds[note.kind] or {}).sound
    if sound then
        RavenHooks.run("PlaySound", sound, note)
    end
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
    return show(notes.merge(entry.note, options), entry.owner) ~= nil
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

--@ For cutscenes and full screen menus. The time stands still while the messages are hidden
exports("hide", function(value)
    asked = value == true
    hider = asked and GetInvokingResource() or nil
    applyHidden(RavenHooks.ask("Hidden", false))
end)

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

RegisterNetEvent("raven_notify:stopped", function(resource)
    if type(resource) == "string" then
        removeAll(resource)
    end
end)

RegisterNetEvent("raven_notify:update", function(id, packed)
    if type(packed) == "table" then
        update(id, notes.row.unpack(packed))
    end
end)

RegisterNetEvent("raven_notify:item", function(name, label, count)
    item(name, label, count)
end)

RegisterNetEvent("raven_notify:remove", remove)

RegisterNetEvent("raven_notify:template", function(id, ...)
    local name = texts.key(id)
    if name then
        template(nil, name, ...)
    end
end)

AddEventHandler("onClientResourceStop", function(resource)
    if resource == OWN then
        return
    end
    if hider == resource then
        asked, hider = false, nil
        applyHidden(RavenHooks.ask("Hidden", false))
    end
    removeAll(resource)
end)

RegisterNUICallback("ready", function(_, cb)
    cb({
        kinds = Config.Kinds,
        margin = Config.Margin,
        newestAtEdge = Config.NewestAtEdge,
        max = Config.Max,
        whenFull = Config.WhenFull,
        maxWaiting = Config.MaxWaiting,
        group = Config.Group,
        timeLine = Config.TimeLine,
        items = { max = Config.Items.max, merge = Config.Items.merge, images = Config.Items.images, ext = Config.Items.ext },
        look = Config.Look,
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
