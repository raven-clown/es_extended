local notes = RavenNote.new(Config)
local panels = RavenPanels.new(Config, notes)
local set <const> = Config.Announce
local each <const> = NotifySend

local lastSent, repeats, asked = {}, {}, {}
--@ By id, then by target: many players can have a countdown with the same id
local running = {}
local serial = 0

local function allowed(source, index)
    local sender = set.senders[index]
    local answer = sender and RavenHooks.ask("CanAnnounce", false, source, sender.name, sender.require)
    return answer and answer ~= 0 or false
end

--@ The numbers of the senders a player may use
local function sendersOf(source)
    local list = {}
    for i = 1, #set.senders do
        if allowed(source, i) then
            list[#list + 1] = i
        end
    end
    return list
end

exports("announce", function(target, options)
    local text, sender, seconds, by, extra = panels.packAnnounce(options)
    if not text then
        return false
    end
    each(target, "raven_notify:announce", text, sender, seconds, by, extra)
    return true
end)

--@ A sender can have an audience of its own
local function broadcast(entry, by)
    each((set.senders[entry.sender] or {}).to or -1, "raven_notify:announce", entry.text, entry.sender, entry.seconds, by)
end

--@ Sends it now and again after every pause, until a new one from the same player takes its place
local function send(source, entry)
    local by = set.showName and source > 0 and GetPlayerName(source) or nil
    local mine = {}
    repeats[source] = mine
    local function once(left)
        if repeats[source] ~= mine then
            return
        end
        broadcast(entry, by)
        if left > 1 then
            SetTimeout(math.max(entry.seconds, set.repeatEvery or 60) * 1000, function()
                once(left - 1)
            end)
        else
            repeats[source] = nil
        end
    end
    once(entry.times)
    local sender = set.senders[entry.sender]
    if Config.Log then
        Config.Log(source, ("%s: %s%s"):format(sender and (sender.label or sender.name) or "?", entry.text, entry.times > 1 and (" (%d times)"):format(entry.times) or ""))
    end
    RavenHooks.run("OnAnnounced", source, entry)
end

--@ Every rule holds here, whatever the client sent
local function try(source, sender, text, seconds, times)
    local entry = panels.form(sender, text, seconds, times)
    if not entry then
        return "empty"
    end
    if source > 0 then
        if not allowed(source, entry.sender) then
            return "denied"
        end
        local now = GetGameTimer()
        if lastSent[source] and now - lastSent[source] < (set.cooldown or 0) * 1000 then
            return "slow"
        end
        lastSent[source] = now
    end
    if not RavenHooks.allow("WillAnnounce", source, entry) then
        return "denied"
    end
    send(source, entry)
    return "sent"
end

RegisterNetEvent("raven_notify:sendAnnounce", function(sender, text, seconds, times)
    local source = source
    TriggerClientEvent("raven_notify:answer", source, panels.answer(try(source, sender, text, seconds, times)))
end)

--@ Opens the form for one player with the senders they may use, text is what it starts with. False when there are none
exports("compose", function(playerId, text)
    local list = sendersOf(playerId)
    if list[1] then
        TriggerClientEvent("raven_notify:compose", playerId, list, type(text) == "string" and text or nil)
    end
    return list[1] ~= nil
end)

if set.command then
    RegisterCommand(set.command, function(source, args)
        local text = table.concat(args, " ")
        if source == 0 then
            Console.reply(Config.Texts[try(0, 1, text)])
            return
        end
        local list = sendersOf(source)
        if not list[1] then
            TriggerClientEvent("raven_notify:answer", source, panels.answer("denied"))
        elseif text ~= "" then
            TriggerClientEvent("raven_notify:answer", source, panels.answer(try(source, list[1], text)))
        else
            TriggerClientEvent("raven_notify:compose", source, list)
        end
    end, false)
end

local auto = panels.auto()
if auto[1] then
    CreateThread(function()
        local shown = os.date("%H:%M")
        for i = 1, #auto do
            auto[i].next = auto[i].every and os.time() + auto[i].every
        end
        while true do
            Wait(1000)
            local now, minute = os.time(), os.date("%H:%M")
            for i = 1, #auto do
                local one = auto[i]
                local due = one.at and minute ~= shown and one.at[minute]
                if one.next and now >= one.next then
                    one.next, due = now + one.every, true
                end
                --@ A copy, a hook may write in it
                local entry = { text = one.entry.text, sender = one.entry.sender, seconds = one.entry.seconds, times = 1 }
                if due and GetNumPlayerIndices() > 0 and RavenHooks.allow("WillAnnounce", 0, entry) then
                    broadcast(entry)
                end
            end
            shown = minute
        end
    end)
end

--@ Without mine whatever runs there. One for everyone takes the place of all others with its id
local function forget(id, target, mine)
    local same = running[id]
    if not same or mine and same[target] ~= mine then
        return
    end
    same[target] = nil
    if target == -1 and not mine or not next(same) then
        running[id] = nil
    end
end

--@ options = { id, title, text, seconds, kind, icon, style, position, sound }. Returns the id
exports("countdown", function(target, options)
    local note = panels.countdown(options)
    if not note then
        return nil
    end
    options = type(options) == "table" and options or { seconds = options }
    serial = serial + 1
    local id = note.id or ("s%d"):format(serial)
    local row = {
        --@ What config.panels.lua says about this id stays on the client
        id = id, seconds = note.seconds, title = options.title and note.title, text = options.text and note.text,
        kind = options.kind, icon = options.icon, position = options.position, style = options.style,
        sound = options.sound,
    }
    each(target, "raven_notify:countdown", panels.countdownRow.pack(row))
    target = tonumber(target) or target
    local mine = { row = row, owner = GetInvokingResource(), ends = GetGameTimer() + note.seconds * 1000 }
    forget(id, target)
    running[id] = running[id] or {}
    running[id][target] = mine
    SetTimeout(math.floor(note.seconds * 1000), function()
        forget(id, target, mine)
    end)
    return id
end)

local function stopCountdown(target, id)
    id = tostring(id)
    if target ~= nil then
        forget(id, tonumber(target) or target)
    end
    each(target, "raven_notify:countdownStop", id)
    return true
end

exports("stopCountdown", stopCountdown)

RegisterNetEvent("raven_notify:late", function()
    local source = source
    if asked[source] then
        return
    end
    asked[source] = true
    local now = GetGameTimer()
    for _, same in pairs(running) do
        local entry = same[-1]
        local left = entry and (entry.ends - now) / 1000 or 0
        if left >= 1 then
            local row = {}
            for key, value in pairs(entry.row) do
                row[key] = value
            end
            row.of, row.seconds = row.seconds, math.floor(left * 10) / 10
            --@ The start is long over
            row.sound = false
            TriggerClientEvent("raven_notify:countdown", source, panels.countdownRow.pack(row))
        end
    end
end)

AddEventHandler("playerDropped", function()
    local source = source
    asked[source], lastSent[source], repeats[source] = nil, nil, nil
end)

AddEventHandler("onResourceStop", function(resource)
    for id, same in pairs(running) do
        for target, entry in pairs(same) do
            if entry.owner == resource then
                same[target] = nil
                each(target, "raven_notify:countdownStop", id)
            end
        end
        if not next(same) then
            running[id] = nil
        end
    end
end)
