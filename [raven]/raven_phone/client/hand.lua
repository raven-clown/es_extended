PhoneHand = {}

--@ The phone in the hand. The server says who holds one with a number on the player, every game makes the prop for itself

local Hand = PhoneHand
local Hold <const> = Config.Hold
--@ What the arm does instead while the camera is open: { dict, name }
local other = nil

--@ { [server id] = number }, and what is drawn here: { [server id] = { object, ped, value } }
local holders, shown = {}, {}
local lit = {}
local watching, lighting = false, false

local function remove(id)
    local entry = shown[id]
    if entry then
        shown[id] = nil
        if DoesEntityExist(entry.object) then
            DeleteEntity(entry.object)
        end
    end
end

local function loaded(model)
    local hash = joaat(model)
    if not IsModelInCdimage(hash) then
        return nil
    end
    RequestModel(hash)
    local stop = GetGameTimer() + 3000
    while not HasModelLoaded(hash) do
        if GetGameTimer() > stop then
            return nil
        end
        Wait(20)
    end
    return hash
end

local function add(id, ped, value)
    local model = Config.Models[value % 16]
    local hash = model and loaded(model.prop)
    if not hash or holders[id] ~= value or not DoesEntityExist(ped) then
        return
    end
    remove(id)
    local at = GetEntityCoords(ped)
    local object = CreateObject(hash, at.x, at.y, at.z, false, false, false)
    SetModelAsNoLongerNeeded(hash)
    SetEntityCollision(object, false, false)
    local o, r = model.offset, model.rotation
    AttachEntityToEntity(object, ped, GetPedBoneIndex(ped, model.bone), o.x, o.y, o.z, r.x, r.y, r.z, true, true, false, true, 1, true)
    shown[id] = { object = object, ped = ped, value = value }
end

local function shine()
    if lighting then
        return
    end
    lighting = true
    CreateThread(function()
        local light = Hold.light
        local color = light.color
        while #lit > 0 do
            for i = 1, #lit do
                local ped = lit[i]
                if DoesEntityExist(ped) then
                    local at = GetPedBoneCoords(ped, 28422, 0.0, 0.0, 0.0)
                    local way = GetEntityForwardVector(ped)
                    DrawSpotLight(at.x, at.y, at.z, way.x, way.y, way.z - 0.12, color[1], color[2], color[3], light.distance, light.brightness, 0.0, light.radius, 1.0)
                end
            end
            Wait(0)
        end
        lighting = false
    end)
end

--@ Once a second and only while somebody holds a phone
local function look()
    local me = GetEntityCoords(PlayerPedId())
    local lights = {}
    --@ A prop may have to load first, and others come and go meanwhile
    local now = {}
    for id, value in pairs(holders) do
        now[id] = value
    end
    for id, value in pairs(now) do
        local player = GetPlayerFromServerId(id)
        local ped = player ~= -1 and GetPlayerPed(player) or 0
        --@ The camera hides the own body, that is no reason to put the phone away
        local near = ped ~= 0 and #(GetEntityCoords(ped) - me) <= Hold.distance and (ped == PlayerPedId() or IsEntityVisible(ped))
        local entry = shown[id]
        if not near then
            remove(id)
        else
            if not entry or entry.ped ~= ped or entry.value % 16 ~= value % 16 or not DoesEntityExist(entry.object) then
                add(id, ped, value)
            end
            if value >= 16 then
                lights[#lights + 1] = ped
            end
        end
    end
    for id in pairs(shown) do
        if not holders[id] then
            remove(id)
        end
    end
    lit = lights
    if #lit > 0 then
        shine()
    end
end

local function watch()
    if watching then
        return
    end
    watching = true
    CreateThread(function()
        while next(holders) do
            look()
            Wait(1000)
        end
        look()
        watching = false
    end)
end

if Hold.enable then
    AddStateBagChangeHandler("raven_phone", "", function(bag, _, value)
        local id = tonumber(bag:match("^player:(%d+)$"))
        if not id then
            return
        end
        holders[id] = math.type(value) == "integer" and value or nil
        if watching then
            CreateThread(look)
        elseif holders[id] then
            watch()
        end
    end)

    AddEventHandler("onResourceStop", function(name)
        if name == GetCurrentResourceName() then
            for id in pairs(shown) do
                remove(id)
            end
        end
    end)
end

local playing = nil
--@ What the arm really does: { dict, name }. The next one may still be loading
local moving = nil

---@param wanted fun(): boolean Asked again once the animation is there, the phone may be away by then
local function play(wanted, dict, name, flag, time)
    RequestAnimDict(dict)
    local stop = GetGameTimer() + 2000
    while not HasAnimDictLoaded(dict) do
        if GetGameTimer() > stop then
            return false
        end
        Wait(10)
    end
    if not wanted() then
        RemoveAnimDict(dict)
        return false
    end
    TaskPlayAnim(PlayerPedId(), dict, name, 4.0, 4.0, time or -1, flag, 0.0, false, false, false)
    RemoveAnimDict(dict)
    return true
end

--@ The arm comes up. Again while the phone is in use when something else took the arm away
---@param ear boolean|nil At the ear and not in front of the eyes
function Hand.raise(ear)
    if not Hold.enable then
        return
    end
    local ped = PlayerPedId()
    local set = other or IsPedInAnyVehicle(ped, false) and Hold.car or Hold.foot
    local name = other and other.name or ear and Hold.call or set.idle
    if playing and playing.set == set and playing.name == name and IsEntityPlayingAnim(ped, set.dict, name, 3) then
        return
    end
    --@ Known at once, or a phone that is put away in the same moment would come up again
    local mine = { set = set, name = name }
    playing = mine
    CreateThread(function()
        if play(function()
            return playing == mine
        end, set.dict, name, 49) then
            moving = { dict = set.dict, name = name }
        end
    end)
end

--@ The own phone is not seen for one frame, others still see it
function Hand.hide()
    local mine = shown[GetPlayerServerId(PlayerId())]
    if mine and DoesEntityExist(mine.object) then
        SetEntityLocallyInvisible(mine.object)
    end
end

--@ Holds the phone in another way until it is called with nothing
---@param arm table|nil { dict, name }
function Hand.other(arm)
    other = arm
    if playing then
        Hand.raise()
    end
end

function Hand.lower()
    local was, last = playing, moving
    playing, other, moving = nil, nil, nil
    if not was then
        return
    end
    local set = was.set
    CreateThread(function()
        local ped = PlayerPedId()
        if last then
            StopAnimTask(ped, last.dict, last.name, 3.0)
        end
        if set == Hold.foot and not IsPedInAnyVehicle(ped, false) and not IsEntityDead(ped) then
            play(function()
                return playing == nil
            end, set.dict, set.leave, 48, 700)
        end
    end)
end

return Hand
