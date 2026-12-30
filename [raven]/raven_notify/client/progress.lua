local panels = RavenPanels.new(Config, RavenNote.new(Config))
local page = NotifyPage
local OWN <const> = GetCurrentResourceName()
local set <const> = Config.Progress

local current = nil
local serial = 0

local function truthy(value)
    return value and value ~= 0
end

local function finish(done)
    local mine = current
    if not mine then
        return false
    end
    current = nil
    mine.act.stop(mine.clear)
    page.hold("progress", false)
    page.send({ action = "progressEnd", serial = mine.serial, done = done })
    RavenHooks.run("OnProgressEnd", mine.note, done)
    local after = done and mine.onFinish or not done and mine.onCancel
    if after then
        CreateThread(function()
            after()
        end)
    end
    mine.result:resolve(done)
    return true
end

local function watch(mine, off)
    CreateThread(function()
        while current == mine do
            local ped = PlayerPedId()
            if GetGameTimer() >= mine.ends then
                finish(true)
            elseif set.stopWhenDead and truthy(IsEntityDead(ped)) or set.stopWhenRagdoll and truthy(IsPedRagdoll(ped)) then
                finish(false)
            elseif off then
                for i = 1, #off do
                    DisableControlAction(0, off[i], true)
                end
                Wait(0)
            else
                Wait(math.min(50, math.max(0, mine.ends - GetGameTimer())))
            end
        end
    end)
end

local function start(options, owner, clear)
    local note = panels.progress(options)
    --@ Asked twice, another bar may start while the hook waits for something
    if current or not note or not RavenHooks.allow("CanStartProgress", note) or current then
        return nil
    end
    serial = serial + 1
    note.serial = serial
    local mine = {
        note = note, serial = serial, owner = owner, duration = note.duration, ends = GetGameTimer() + note.duration,
        clear = clear, onFinish = options.onFinish, onCancel = options.onCancel, result = promise.new(),
    }
    current = mine
    mine.act = RavenAct.start(options, mine.duration)

    local off
    for name, on in pairs(type(options.disable) == "table" and options.disable or {}) do
        for _, control in ipairs(on and set.controls[name] or {}) do
            off = off or {}
            off[#off + 1] = control
        end
    end
    page.send({ action = "progress", note = note })
    page.hold("progress", true)
    page.play(note.sound, note)
    watch(mine, off)
    return mine
end

--@ Waits until the bar is over. true when it ran to the end, false when it was stopped, nil when it could not start
exports("progress", function(options)
    local mine = start(options, GetInvokingResource())
    if not mine then
        return nil
    end
    return Citizen.Await(mine.result)
end)

--@ A script on the server started it and waits for the answer
RegisterNetEvent("raven_notify:progress", function(id, owner, options)
    local mine = start(options, owner)
    TriggerServerEvent("raven_notify:progressEnd", id, mine and Citizen.Await(mine.result))
end)

local function cancel()
    return finish(false)
end
exports("cancelProgress", cancel)
page.calls.cancelProgress = cancel

exports("isProgressActive", function()
    return current ~= nil
end)

--@ The arguments esx_progressbar uses. Returns at once, onFinish and onCancel say how it ended.
--@ owner comes from raven_core, for the script that called ESX.Progressbar
exports("Progressbar", function(message, length, options, owner)
    local own = {}
    for key, value in pairs(type(options) == "table" and options or {}) do
        own[key] = value
    end
    --@ A length of 0 still has to come to its onFinish
    own.label, own.duration = message, math.max(1, RavenNote.number(length) or 3000)
    own.freeze = own.freeze or own.FreezePlayer
    return start(own, page.caller(owner), true) ~= nil
end)

exports("CancelProgressbar", cancel)

if set.cancel ~= false then
    RegisterCommand("raven_notify_cancel", function()
        if current and current.note.cancel then
            finish(false)
        end
    end, false)
    RegisterKeyMapping("raven_notify_cancel", Config.Texts.cancel, "keyboard", set.cancelKey or "BACK")
    page.setup.cancelKey = set.cancelKey or "BACK"
end

page.cleaners[#page.cleaners + 1] = function(resource)
    if current and resource == current.owner then
        --@ Nobody is there any more to call back
        current.onCancel = nil
        finish(false)
    end
end

RegisterNetEvent(Config.EventRoute and Config.EventRoute.playerLogout or "esx:onPlayerLogout", function()
    finish(false)
end)

--@ This event still comes for the resource itself, the one for clients comes too late to give the player back
AddEventHandler("onResourceStop", function(resource)
    if resource == OWN then
        finish(false)
    end
end)
