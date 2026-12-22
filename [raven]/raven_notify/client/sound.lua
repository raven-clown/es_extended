local sounds = RavenSound.new(Config)
local page = NotifyPage

local playing = {}
local serial = 0
local watching = false

local function heard(one)
    if not one.coords then
        return one.volume
    end
    local at = GetEntityCoords(PlayerPedId())
    return sounds.heard(one, at.x, at.y, at.z)
end

--@ Runs only while a file plays at a place in the world
local function watch()
    if watching then
        return
    end
    watching = true
    CreateThread(function()
        while true do
            Wait(200)
            local changed, any = {}, false
            for id, entry in pairs(playing) do
                if entry.one.coords and entry.one.file then
                    any = true
                    local volume = heard(entry.one)
                    if volume ~= entry.volume then
                        entry.volume = volume
                        changed[#changed + 1] = { id, volume }
                    end
                end
            end
            if not any then
                break
            end
            if changed[1] then
                page.send({ action = "soundVolume", list = changed })
            end
        end
        watching = false
    end)
end

local function stop(id)
    local entry = playing[id]
    if not entry then
        return false
    end
    playing[id] = nil
    if entry.game then
        StopSound(entry.game)
        ReleaseSoundId(entry.game)
    else
        page.send({ action = "soundStop", id = id })
    end
    return true
end

local function playGame(one)
    --@ Only one that goes on needs a number to stop it with
    local game = one.loop and GetSoundId() or -1
    if one.coords then
        PlaySoundFromCoord(game, one.name, one.coords.x, one.coords.y, one.coords.z, one.set, false, math.floor(one.distance), false)
    else
        PlaySoundFrontend(game, one.name, one.set, true)
    end
    return game ~= -1 and game or nil
end

---@param sound any what RavenSound reads
---@param options? table
---@param owner? string
---@param note? table The message, announcement, countdown, prompt or bar this belongs to
---@return string? id
local function play(sound, options, owner, note)
    local one = Config.Sounds and sound and sounds.read(sound, options)
    if not one then
        return nil
    end
    serial = serial + 1
    --@ The same file again starts over, so many messages at once do not pile up. One that goes on is left alone
    local id = one.id or not one.coords and not one.loop and one.file or ("s%d"):format(serial)
    one.id = id
    if RavenHooks.ask("PlaySound", false, one, note) == true then
        return id
    end
    if one.file then
        if playing[id] and playing[id].game then
            stop(id)
        end
        local volume = heard(one)
        if not page.send({ action = "sound", id = id, file = one.file, volume = volume, loop = one.loop }) then
            return nil
        end
        playing[id] = { one = one, owner = owner, volume = volume }
        if one.coords then
            watch()
        end
    else
        stop(id)
        local game = playGame(one)
        playing[id] = game and { one = one, owner = owner, game = game } or nil
    end
    return id
end

--@ Without an id everything this resource plays stops
local function stopSound(owner, id)
    if id ~= nil then
        return stop(tostring(id))
    end
    local mine = {}
    for key, entry in pairs(playing) do
        if entry.owner == owner then
            mine[#mine + 1] = key
        end
    end
    for i = 1, #mine do
        stop(mine[i])
    end
    return mine[1] ~= nil
end

page.play = function(sound, note)
    return play(sound, nil, nil, note)
end
page.calls.playSound = function(owner, sound, options)
    return play(sound, options, owner)
end
page.calls.stopSound = stopSound
page.cleaners[#page.cleaners + 1] = function(resource)
    stopSound(resource)
end

--@ options = { volume, loop, id, coords, distance }. Returns the id for stopSound, nil when nothing plays
exports("playSound", function(sound, options)
    return play(sound, options, GetInvokingResource())
end)

exports("stopSound", function(id)
    return stopSound(GetInvokingResource(), id)
end)

RegisterNUICallback("soundGone", function(id, cb)
    cb(1)
    if type(id) == "string" then
        playing[id] = nil
    end
end)

--@ The files end with the page, a game sound would go on
AddEventHandler("onResourceStop", function(resource)
    if resource == GetCurrentResourceName() then
        for _, entry in pairs(playing) do
            if entry.game then
                StopSound(entry.game)
                ReleaseSoundId(entry.game)
            end
        end
    end
end)
