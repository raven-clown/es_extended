local panels = RavenPanels.new(Config, RavenNote.new(Config))
local page = NotifyPage
local OWN <const> = GetCurrentResourceName()
local set <const> = Config.Progress

local current = nil
local serial = 0

local function truthy(value)
    return value and value ~= 0
end

local function loadUp(request, loaded, name)
    request(name)
    local limit = GetGameTimer() + 3000
    while not truthy(loaded(name)) do
        if GetGameTimer() > limit then
            return false
        end
        Wait(10)
    end
    return true
end

--@ Old scripts write { type = "anim", dict, lib } or { type = "Scenario", Scenario }
local function animate(mine, options)
    local anim = type(options.anim) == "table" and options.anim or type(options.animation) == "table" and options.animation or nil
    local ped = PlayerPedId()
    local scenario = options.scenario or anim and (anim.scenario or anim.Scenario)
    if scenario then
        mine.moved = true
        TaskStartScenarioInPlace(ped, scenario, 0, true)
    elseif anim and anim.dict then
        CreateThread(function()
            if loadUp(RequestAnimDict, HasAnimDictLoaded, anim.dict) and current == mine then
                mine.moved = true
                TaskPlayAnim(ped, anim.dict, anim.clip or anim.lib or anim.name, 3.0, 3.0, mine.duration, anim.flag or 1, 0.0, false, false, false)
                RemoveAnimDict(anim.dict)
            end
        end)
    end
    local prop = type(options.prop) == "table" and options.prop or nil
    if prop and prop.model then
        CreateThread(function()
            local model = type(prop.model) == "number" and prop.model or joaat(prop.model)
            if not truthy(IsModelInCdimage(model)) or not loadUp(RequestModel, HasModelLoaded, model) or current ~= mine then
                return
            end
            local at, turn = prop.pos or vector3(0.0, 0.0, 0.0), prop.rot or vector3(0.0, 0.0, 0.0)
            local where = GetEntityCoords(ped)
            mine.prop = CreateObject(model, where.x, where.y, where.z, true, true, false)
            AttachEntityToEntity(mine.prop, ped, GetPedBoneIndex(ped, prop.bone or 57005), at.x, at.y, at.z, turn.x, turn.y, turn.z,
                true, true, false, true, 1, true)
            SetModelAsNoLongerNeeded(model)
        end)
    end
end

local function finish(done)
    local mine = current
    if not mine then
        return false
    end
    current = nil
    local ped = PlayerPedId()
    if mine.moved or mine.clear then
        ClearPedTasks(ped)
    end
    if mine.freeze then
        FreezeEntityPosition(ped, false)
    end
    if mine.prop and truthy(DoesEntityExist(mine.prop)) then
        DeleteEntity(mine.prop)
    end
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
        freeze = truthy(options.freeze), clear = clear, onFinish = options.onFinish, onCancel = options.onCancel, result = promise.new(),
    }
    current = mine
    if mine.freeze then
        FreezeEntityPosition(PlayerPedId(), true)
    end
    animate(mine, options)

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

--@ This event still comes for the resource itself, the one for clients comes too late to give the player back
AddEventHandler("onResourceStop", function(resource)
    if resource == OWN then
        finish(false)
    end
end)
