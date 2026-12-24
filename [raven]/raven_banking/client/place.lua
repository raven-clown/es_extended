BankPlace = {}

--@ /bankplace: a see-through ATM where staff look, turned and moved with the keys of Config.Placing

local Place = BankPlace
local L <const> = Config.Locale
local SETTINGS <const> = Config.Placing or {}
local KEYS <const> = { place = 38, cancel = 177, left = 174, right = 175, up = 172, down = 173, model = 47 }
local GHOST <const> = 160
--@ World, vehicles and objects
local SOLID <const> = 1 | 2 | 16
local LOAD_MS <const> = 5000

for name, key in pairs(type(SETTINGS.keys) == "table" and SETTINGS.keys or {}) do
    KEYS[name] = tonumber(key) or KEYS[name]
end

--@ { place, model = which of its models, entity, turn, lift, over }
local now = nil

local function tell(key, kind)
    Config.Hooks.Notify(L[key], kind, key)
end

local function load(model)
    local hash = type(model) == "number" and model or GetHashKey(model)
    if not IsModelInCdimage(hash) then
        return nil
    end
    RequestModel(hash)
    local till = GetGameTimer() + LOAD_MS
    while not HasModelLoaded(hash) do
        if GetGameTimer() > till then
            return nil
        end
        Wait(20)
    end
    return hash
end

local function drop(one)
    if one.entity and DoesEntityExist(one.entity) then
        DeleteEntity(one.entity)
    end
    one.entity = nil
end

--@ Puts the ghost of the model that was picked into the world
local function show(one)
    drop(one)
    local hash = load(one.place.models[one.model])
    if not hash or one ~= now then
        return false
    end
    local c = GetEntityCoords(PlayerPedId())
    one.entity = CreateObjectNoOffset(hash, c.x, c.y, c.z, false, false, false)
    SetEntityAlpha(one.entity, GHOST, false)
    SetEntityCollision(one.entity, false, false)
    FreezeEntityPosition(one.entity, true)
    SetModelAsNoLongerNeeded(hash)
    return true
end

--@ Where the player looks, not further than reach
---@return vector3 coords, number heading
local function aim(one)
    local from, turn = GetGameplayCamCoord(), GetGameplayCamRot(2)
    local pitch, yaw = math.rad(turn.x), math.rad(turn.z)
    local here = GetEntityCoords(PlayerPedId())
    --@ The camera is behind the player
    local reach = (tonumber(SETTINGS.reach) or 8.0) + #(from - here)
    local flat = math.abs(math.cos(pitch))
    local to = vector3(from.x - math.sin(yaw) * flat * reach, from.y + math.cos(yaw) * flat * reach, from.z + math.sin(pitch) * reach)
    local ray = StartExpensiveSynchronousShapeTestLosProbe(from.x, from.y, from.z, to.x, to.y, to.z, SOLID, PlayerPedId(), 7)
    local _, hit, coords = GetShapeTestResult(ray)
    if hit == 1 or hit == true then
        to = coords
    end
    local z = to.z
    if SETTINGS.snap ~= false then
        local ok, ground = GetGroundZFor_3dCoord(to.x, to.y, to.z + 0.5, false)
        z = ok and ground or z
    end
    return vector3(to.x, to.y, z + one.lift), (turn.z + one.turn) % 360.0
end

--@ What counts while the key is held, and what counts once
local function held(name)
    return IsDisabledControlPressed(0, KEYS[name])
end

local function pressed(name)
    return IsDisabledControlJustPressed(0, KEYS[name])
end

local function finish(one, ...)
    drop(one)
    if one == now then
        now = nil
        Config.Hooks.HideText({ key = one.place.name, index = 0 })
        TriggerServerEvent("raven_banking:placed", ...)
    end
end

--@ One frame
---@return boolean goOn
local function step(one)
    for _, key in pairs(KEYS) do
        DisableControlAction(0, key, true)
    end
    local coords, heading = aim(one)
    SetEntityCoordsNoOffset(one.entity, coords.x, coords.y, coords.z, false, false, false)
    SetEntityHeading(one.entity, heading)
    local turn, lift = tonumber(SETTINGS.turn) or 2.0, tonumber(SETTINGS.lift) or 0.01
    if held("left") then
        one.turn = one.turn + turn
    elseif held("right") then
        one.turn = one.turn - turn
    end
    if held("up") then
        one.lift = math.min(2.0, one.lift + lift)
    elseif held("down") then
        one.lift = math.max(-2.0, one.lift - lift)
    end
    if pressed("cancel") or IsEntityDead(PlayerPedId()) then
        finish(one)
        return false
    end
    if pressed("place") then
        finish(one, coords.x, coords.y, coords.z, heading, one.model)
        return false
    end
    if pressed("model") and #one.place.models > 1 then
        one.model = one.model % #one.place.models + 1
        if not show(one) then
            tell("place_model", "error")
            finish(one)
            return false
        end
    end
    return true
end

function Place.busy()
    return now ~= nil
end

function Place.stop()
    if now then
        finish(now)
    end
end

function Place.start(place)
    Place.stop()
    local one = { place = place, model = 1, turn = 0.0, lift = 0.0 }
    now = one
    CreateThread(function()
        if not show(one) then
            if one == now then
                tell("place_model", "error")
                finish(one)
            end
            return
        end
        while one == now and step(one) do
            --@ The text of the ATM they stood at goes first
            if not one.told and not RavenPoints.active() then
                one.told = true
                Config.Hooks.ShowText(L.place_help, { key = place.name, index = 0 })
            end
            Wait(0)
        end
    end)
end

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() and now then
        drop(now)
        Config.Hooks.HideText({ key = now.place.name, index = 0 })
    end
end)

return Place
