local notice = RavenNotice.new(Config.Locale)
local book, frequency = RadioPage.book, RadioPage.frequency
--@ With the window there are rooms, without it the radio is one field for the channel
local windowed = RadioPage.settings.features.window
local opened = false
--@ The channel this player is on, and the one before the voice resource stopped
local tuned, again = Config.VoiceChannel(), 0
--@ Counts the changes of the channel, and whether the item waits for the inventory to close
local changes, waiting = 0, false

local function say(text, kind, code)
    if opened and kind == "error" then
        RadioPage.send({ action = "error", text = text })
    else
        RavenHooks.run("Notify", text, kind, code)
    end
end

local function sayKey(key, kind, ...)
    say(notice.read(notice.pack(key, kind, ...)))
end

---@param channel integer 0 leaves the channel
local function join(channel)
    TriggerServerEvent("raven_radiolist:join", channel)
end

local function close()
    if not opened then
        return
    end
    opened = false
    SetNuiFocus(false, false)
    RadioPage.send({ action = "close" })
    RadioWindow.close()
    RadioList.setOpen(false)
end

---@return boolean may, any why
local function mayOpen()
    if Config.Item and not Config.FrameworkHasItem(Config.Item) then
        return false, "no_item"
    end
    return RavenHooks.allow("CanOpen")
end

local function open()
    local me = Config.FrameworkMe()
    local focused = IsNuiFocused()
    if opened or not RadioPage.isLoaded() or not me or focused and focused ~= 0 then
        return
    end
    local may, why = mayOpen()
    if not may then
        if why then
            sayKey(why, "error")
        end
        return
    end
    opened = true
    ExecuteCommand(Config.VoiceRoute.release)
    SetNuiFocus(true, true)
    local channel, last = Config.VoiceChannel(), RadioPage.recall("channel")
    if windowed then
        RadioWindow.open(me, channel)
    else
        RadioPage.send({
            action = "open",
            channel = channel,
            label = book.label(channel),
            value = channel > 0 and channel or last > 0 and last or book.min,
            buttons = book.buttons(me),
            clicks = GetResourceKvpInt("clicks") ~= 2,
        })
    end
    RadioList.setOpen(true)
    CreateThread(function()
        local job = me.job
        while opened do
            Wait(500)
            local now = opened and Config.FrameworkMe()
            if opened and not mayOpen() then
                close()
            elseif now and now.job ~= job then
                job = now.job
                RadioWindow.job(now)
            end
        end
    end)
end

AddStateBagChangeHandler(Config.VoiceRoute.state, ("player:%s"):format(GetPlayerServerId(PlayerId())), function(_, _, value)
    local channel, before = tonumber(value) or 0, tuned
    tuned = channel
    RadioPage.send({ action = "tuned", channel = channel, text = frequency.text(channel), room = frequency.isRoom(channel), label = book.label(channel) })
    if channel > 0 then
        if book.valid(channel) then
            RadioPage.remember("channel", channel)
        end
        if windowed and RadioPage.settings.rooms.closeOnJoin or not windowed and Config.CloseOnJoin then
            close()
        end
    end
    if channel == before then
        return
    end
    changes = changes + 1
    local mine = changes
    --@ The window says it by itself
    if windowed and opened then
        return
    end
    if channel == 0 then
        if not RadioList.shows(before) then
            sayKey("left", "info")
        end
        return
    end
    --@ The list says it as well, but not everyone gets one
    CreateThread(function()
        if RadioList.mode() ~= "hidden" then
            Wait(1500)
        end
        if changes == mine and not RadioList.shows(channel) then
            sayKey("joined", "info", frequency.text(channel))
        end
    end)
end)

RegisterNetEvent("raven_radiolist:notice", function(...)
    say(notice.read(...))
end)

--@ From the item. The inventory may need a moment to close
RegisterNetEvent("raven_radiolist:open", function()
    if waiting or opened then
        return
    end
    waiting = true
    CreateThread(function()
        for _ = 1, 20 do
            local focused = IsNuiFocused()
            if opened or not focused or focused == 0 then
                break
            end
            Wait(100)
        end
        waiting = false
        open()
    end)
end)

RegisterNetEvent("raven_radiolist:release", function()
    ExecuteCommand(Config.VoiceRoute.release)
end)

RegisterNUICallback("join", function(data, cb)
    cb(1)
    local channel = math.tointeger(tonumber(data.channel))
    if not channel or not book.valid(channel) then
        return sayKey("bad_channel", "error", book.min, book.max)
    end
    join(channel)
end)

RegisterNUICallback("leave", function(_, cb)
    cb(1)
    join(0)
end)

RegisterNUICallback("close", function(_, cb)
    cb(1)
    close()
end)

RegisterNUICallback("mode", function(data, cb)
    cb(1)
    RadioList.setMode(data.mode)
end)

RegisterNUICallback("clicks", function(data, cb)
    cb(1)
    SetResourceKvpInt("clicks", data.on and 1 or 2)
    pcall(Config.VoiceClicks, data.on == true)
end)

RadioPage.bind(Config.Keys and Config.Keys.open, Config.Locale.key_open, function(_, args)
    local wanted = args and args[1]
    if not wanted then
        return open()
    end
    if windowed and wanted ~= "0" then
        return RadioWindow.enter(wanted, args[2], function(why, code)
            if why then
                say(why, "error", code)
            end
        end)
    end
    local channel = math.tointeger(tonumber(wanted))
    if channel == 0 then
        return join(0)
    end
    if not channel or not book.valid(channel) then
        return sayKey("bad_channel", "error", book.min, book.max)
    end
    join(channel)
end)

RegisterNetEvent(Config.EventRoute.clientLogout, close)

--@ A restart of the voice resource takes everyone off, so everyone asks for their channel again
AddEventHandler("onClientResourceStop", function(resource)
    if resource == Config.VoiceRoute.resource then
        again = Config.VoiceChannel()
    end
end)

AddEventHandler("onClientResourceStart", function(resource)
    if resource == Config.VoiceRoute.resource and again > 0 then
        local channel = again
        again = 0
        --@ Not everyone at the same moment
        Wait(1500 + math.random(0, 3000))
        join(channel)
    end
end)

AddEventHandler("onResourceStop", function(resource)
    if resource == GetCurrentResourceName() then
        close()
    end
end)

exports("open", open)
exports("close", close)

exports("isOpen", function()
    return opened
end)

exports("getChannel", function()
    return Config.VoiceChannel()
end)

--@ How a channel is written: "67.67" for a room, "5" for channel 5
exports("frequencyOf", function(channel)
    channel = math.tointeger(tonumber(channel))
    return channel and frequency.text(channel) or nil
end)
