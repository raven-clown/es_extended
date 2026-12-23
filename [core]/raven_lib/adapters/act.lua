RavenAct = {}

--@ What a player's ped does while something runs: an animation or scenario, a prop in the hand, standing still.
--@ Everything is given back with stop

local Act = RavenAct
local LOAD_MS <const> = 3000
local SHARE <const> = "raven_optimize"
local slots = 0

local function truthy(value)
    return value and value ~= 0
end

local function loadUp(request, loaded, name)
    request(name)
    local limit = GetGameTimer() + LOAD_MS
    while not truthy(loaded(name)) do
        if GetGameTimer() > limit then
            return false
        end
        Wait(10)
    end
    return true
end

--@ Old scripts write { type = "anim", dict, lib } or { type = "Scenario", Scenario }
local function animate(self, ped, options, duration)
    local anim = type(options.anim) == "table" and options.anim or type(options.animation) == "table" and options.animation or nil
    local scenario = options.scenario or anim and (anim.scenario or anim.Scenario)
    if type(scenario) == "string" then
        self.moved = true
        TaskStartScenarioInPlace(ped, scenario, 0, true)
    elseif anim and type(anim.dict) == "string" then
        CreateThread(function()
            if loadUp(RequestAnimDict, HasAnimDictLoaded, anim.dict) and self.on then
                self.moved = true
                TaskPlayAnim(ped, anim.dict, anim.clip or anim.lib or anim.name, 3.0, 3.0, duration, anim.flag or 1, 0.0, false, false, false)
                RemoveAnimDict(anim.dict)
            end
        end)
    end
end

--@ With raven_optimize every client shows the prop for itself. When it does not take it, it is created here as always
local function share(self, prop)
    if GetResourceState(SHARE) ~= "started" then
        return false
    end
    slots = slots + 1
    local slot = ("act%d"):format(slots)
    local ok, done = pcall(function()
        return exports[SHARE]:attach(slot, { model = prop.model, bone = prop.bone or 57005, pos = prop.pos, rot = prop.rot })
    end)
    self.slot = ok and done and slot or nil
    return self.slot ~= nil
end

local function carry(self, ped, prop)
    CreateThread(function()
        local model = type(prop.model) == "number" and prop.model or joaat(prop.model)
        if not truthy(IsModelInCdimage(model)) or not loadUp(RequestModel, HasModelLoaded, model) or not self.on then
            return
        end
        local at, turn = prop.pos or vector3(0.0, 0.0, 0.0), prop.rot or vector3(0.0, 0.0, 0.0)
        local where = GetEntityCoords(ped)
        self.prop = CreateObject(model, where.x, where.y, where.z, true, true, false)
        AttachEntityToEntity(self.prop, ped, GetPedBoneIndex(ped, prop.bone or 57005), at.x, at.y, at.z, turn.x, turn.y, turn.z,
            true, true, false, true, 1, true)
        SetModelAsNoLongerNeeded(model)
    end)
end

---@param options table { anim = { dict, clip, flag }, scenario, prop = { model, bone, pos, rot }, freeze }
---@param duration integer ms the animation runs, -1 until stop
---@return table act act.stop(clear) ends it. clear also ends what the ped did before
function Act.start(options, duration)
    local ped = PlayerPedId()
    local self = { on = true, moved = false }
    local freeze = truthy(options.freeze)

    function self.stop(clear)
        if not self.on then
            return
        end
        self.on = false
        ped = PlayerPedId()
        if self.moved or clear then
            ClearPedTasks(ped)
        end
        if freeze then
            FreezeEntityPosition(ped, false)
        end
        if self.slot and GetResourceState(SHARE) == "started" then
            pcall(function()
                exports[SHARE]:detach(self.slot)
            end)
        end
        if self.prop and truthy(DoesEntityExist(self.prop)) then
            DeleteEntity(self.prop)
        end
    end

    if freeze then
        FreezeEntityPosition(ped, true)
    end
    animate(self, ped, options, duration)
    if type(options.prop) == "table" and options.prop.model and not share(self, options.prop) then
        carry(self, ped, options.prop)
    end
    return self
end

return Act
