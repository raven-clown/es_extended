local games = RavenGames.new(Config)
local OWN <const> = GetCurrentResourceName()
local WATCH_MS <const> = 100
--@ The page answers by itself when the time is over. This only helps when it can not
local GRACE_MS <const> = 5000

local current = nil
local serial = 0
--@ What the server asked for and still waits for
local asked = {}
local ready = false

local function truthy(value)
    return value and value ~= 0
end

local function play(name, note)
    if not note.sound or RavenHooks.blocks("PlaySound", name, note) then
        return
    end
    local sound = Config.Sounds[name]
    if type(sound) == "string" then
        if GetResourceState("raven_notify") == "started" then
            exports.raven_notify:playSound(sound)
        end
    elseif type(sound) == "table" then
        PlaySoundFrontend(-1, sound.name, sound.set, true)
    end
end

--@ The key that closed the game would open the pause menu
local function holdPause()
    CreateThread(function()
        local stop = GetGameTimer() + 350
        while GetGameTimer() < stop do
            DisableControlAction(0, 199, true)
            DisableControlAction(0, 200, true)
            Wait(0)
        end
    end)
end

---@param stats table { reason, perfect, misses }
---@param shown? boolean The page knows it already
local function finish(stats, shown)
    local mine = current
    if not mine then
        return false
    end
    current = nil
    SetNuiFocus(false, false)
    if mine.note.move then
        SetNuiFocusKeepInput(false)
    end
    mine.act.stop()
    if stats.reason == "cancel" then
        holdPause()
    end
    if not shown then
        SendNUIMessage({ action = "stop", serial = mine.serial })
    end
    stats.time = math.max(0, GetGameTimer() - mine.began)
    local won = stats.reason == "won"
    RavenHooks.run("OnOver", mine.note, won, stats)
    mine.result:resolve({ won, stats })
    return true
end

local function stop()
    return finish({ reason = "stopped", perfect = 0, misses = 0 })
end

local function watch(mine)
    local when, off = Config.StopWhen or {}, mine.note.move and (Config.MoveOff or {}) or nil
    local health = GetEntityHealth(PlayerPedId()) + GetPedArmour(PlayerPedId())
    CreateThread(function()
        while current == mine do
            local ped = PlayerPedId()
            local now = GetEntityHealth(ped) + GetPedArmour(ped)
            if when.dead and truthy(IsEntityDead(ped)) or when.ragdoll and truthy(IsPedRagdoll(ped)) or when.damage and now < health
                or GetGameTimer() > mine.ends then
                stop()
            elseif off then
                for i = 1, #off do
                    DisableControlAction(0, off[i], true)
                end
                --@ The key that gives up would open the pause menu as well
                DisableControlAction(0, 199, true)
                DisableControlAction(0, 200, true)
                if mine.note.mouse then
                    --@ The mouse aims at the game, not the camera
                    DisableControlAction(0, 1, true)
                    DisableControlAction(0, 2, true)
                end
                Wait(0)
            else
                Wait(WATCH_MS)
            end
            health = now
        end
    end)
end

local function start(name, options, owner, id)
    local note, act = games.read(name, options)
    --@ Asked twice, another game may start while the hook waits for something
    if current or not ready or not note or not RavenHooks.allow("WillStart", note) or current then
        return nil
    end
    --@ The server gave up while the hook waited
    if id and not asked[id] then
        return nil
    end
    if (Config.StopWhen or {}).dead and truthy(IsEntityDead(PlayerPedId())) then
        return nil
    end
    serial = serial + 1
    local now = GetGameTimer()
    local mine = {
        id = id, note = note, serial = serial, owner = owner, began = now, ends = now + games.longest(note) + GRACE_MS,
        act = RavenAct.start(act, -1), result = promise.new(),
    }
    current = mine
    SendNUIMessage({ action = "start", serial = serial, note = note })
    SetNuiFocus(true, note.mouse == true)
    if note.move then
        SetNuiFocusKeepInput(true)
    end
    play("start", note)
    watch(mine)
    return mine
end

local function wait(mine)
    if not mine then
        return nil
    end
    local answer = Citizen.Await(mine.result)
    return answer[1], answer[2]
end

RegisterNUICallback("ready", function(_, cb)
    ready = true
    cb({ look = Config.Look, margin = Config.Margin, texts = Config.Texts, cancelKey = (games.cancelKey()), resultTime = Config.ResultTime })
end)

RegisterNUICallback("sound", function(data, cb)
    cb({ ok = true })
    if current and data.serial == current.serial then
        play(data.name, current.note)
    end
end)

RegisterNUICallback("over", function(data, cb)
    cb({ ok = true })
    if current and data.serial == current.serial then
        local note = current.note
        finish({ reason = data.reason, perfect = tonumber(data.perfect) or 0, misses = tonumber(data.misses) or 0 }, true)
        play(data.reason == "won" and "won" or "lost", note)
    end
end)

--@ Waits until the game is over. true when it was won, false when it was lost, nil when it could not start.
--@ The second value is { reason, perfect, misses, time }
exports("start", function(name, options)
    return wait(start(name, options, GetInvokingResource()))
end)

--@ The arguments older scripts use
exports("Minigame", function(name, options)
    return (wait(start(name, games.old(options), GetInvokingResource()))) or false
end)

exports("stop", stop)

exports("isPlaying", function()
    return current ~= nil
end)

local places = {}
for i = 1, #games.reasons do
    places[games.reasons[i]] = i
end

--@ A script on the server started it and waits for the answer
RegisterNetEvent("raven_minigames:start", function(id, place, packed)
    local name, options = games.unpack(place, packed)
    asked[id] = true
    local mine = start(name, options, nil, id)
    asked[id] = nil
    local _, stats = wait(mine)
    if stats then
        TriggerServerEvent("raven_minigames:over", id, places[stats.reason], stats.perfect, stats.misses)
    else
        TriggerServerEvent("raven_minigames:over", id)
    end
end)

RegisterNetEvent("raven_minigames:stop", function(id)
    asked[id] = nil
    if current and current.id == id then
        stop()
    end
end)

if Config.TestCommand then
    RegisterCommand(Config.TestCommand, function(_, args)
        CreateThread(function()
            local won, stats = wait(start(args[1] or "bar", { difficulty = args[2] }))
            print(won == nil and "did not start" or ("%s, perfect %d, mistakes %d, %d ms"):format(stats.reason, stats.perfect, stats.misses, stats.time))
        end)
    end, false)
end

RegisterNetEvent(Config.EventRoute and Config.EventRoute.playerLogout or "esx:onPlayerLogout", function()
    stop()
end)

AddEventHandler("onClientResourceStop", function(resource)
    if current and resource == current.owner then
        stop()
    end
end)

--@ This event still comes for the resource itself, the one for clients comes too late to give the player back
AddEventHandler("onResourceStop", function(resource)
    if resource == OWN then
        stop()
    end
end)
