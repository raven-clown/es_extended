--@ The exports of the client once more, with the target in front

local panels = RavenPanels.new(Config, RavenNote.new(Config))
local sounds = RavenSound.new(Config)
local each <const> = NotifySend

local codes = {}
for i = 1, #RavenNotifyCalls do
    codes[RavenNotifyCalls[i]] = i
end

local serial = 0
local bars = {}

local function call(target, name, owner, ...)
    each(target, "raven_notify:call", codes[name], owner, ...)
    return true
end

--@ options = { volume, loop, id, coords, distance }. Returns the id for stopSound, false when there is no such sound
exports("playSound", function(target, sound, options)
    local one = sounds.read(sound, options)
    if not one then
        return false
    end
    options = type(options) == "table" and options or nil
    if one.coords and not one.loop and target == -1 then
        target = { near = one.coords, distance = one.distance }
    end
    local id = one.id
    if one.loop and not id then
        serial = serial + 1
        id = ("server%d"):format(serial)
        local own = { id = id }
        for key, value in pairs(options or {}) do
            own[key] = value
        end
        options = own
    end
    local owner = GetInvokingResource()
    if one.loop then
        NotifyStays(owner)
    end
    call(target, "playSound", owner or false, sounds.pack(sound), options)
    return id or true
end)

--@ Without an id everything the calling resource plays on that screen stops
exports("stopSound", function(target, id)
    return call(target, "stopSound", GetInvokingResource(), id)
end)

local function prompt(target, options)
    if not panels.prompt(options) then
        return false
    end
    return call(target, "prompt", NotifyStays(GetInvokingResource()), options)
end

local function hidePrompt(target, id)
    return call(target, "hidePrompt", GetInvokingResource(), id)
end

exports("prompt", prompt)
exports("hidePrompt", hidePrompt)
exports("TextUI", function(target, message, kind)
    return prompt(target, kind and { text = message, kind = kind } or message)
end)
exports("HideUI", function(target)
    return hidePrompt(target)
end)

--@ Closes everything, or only what one resource showed
exports("clear", function(target, resource)
    return call(target, "clear", false, resource)
end)

exports("hide", function(target, value)
    return call(target, "hide", NotifyStays(GetInvokingResource()), value == true)
end)

exports("move", function(target, position, x, y)
    return call(target, "move", NotifyStays(GetInvokingResource()), position, x, y)
end)

exports("cancelProgress", function(target)
    return call(target, "cancelProgress", false)
end)

local function answer(id, value)
    local bar = bars[id]
    if bar then
        bars[id] = nil
        bar.result:resolve({ value })
    end
end

--@ One player. Waits until the bar is over: true when it ran to the end, false when it was stopped, nil when it could not
--@ start. The player's game answers, but never true before the time is really over
exports("progress", function(target, options)
    target = math.tointeger(tonumber(target))
    local note = panels.progress(options)
    if not note or not target or target < 1 or not GetPlayerName(target) then
        return nil
    end
    local own = {}
    for key, value in pairs(options) do
        if key ~= "onFinish" and key ~= "onCancel" then
            own[key] = value
        end
    end
    serial = serial + 1
    local id = serial
    bars[id] = { source = target, ends = GetGameTimer() + note.duration, result = promise.new() }
    local result = bars[id].result
    TriggerClientEvent("raven_notify:progress", target, id, NotifyStays(GetInvokingResource()), own)
    SetTimeout(note.duration + 10000, function()
        answer(id, false)
    end)
    return Citizen.Await(result)[1]
end)

RegisterNetEvent("raven_notify:progressEnd", function(id, done)
    local bar = bars[id]
    if not bar or bar.source ~= source then
        return
    end
    if done == true and GetGameTimer() < bar.ends - 100 then
        done = false
    end
    if done ~= true and done ~= false then
        done = nil
    end
    answer(id, done)
end)

--@ Without a player every bar
local function answerAll(player)
    local left = {}
    for id, bar in pairs(bars) do
        if not player or bar.source == player then
            left[#left + 1] = id
        end
    end
    for i = 1, #left do
        answer(left[i], false)
    end
end

AddEventHandler("playerDropped", function()
    answerAll(source)
end)

--@ Whoever waits for a bar would wait forever
AddEventHandler("onResourceStop", function(resource)
    if resource == GetCurrentResourceName() then
        answerAll()
    end
end)
