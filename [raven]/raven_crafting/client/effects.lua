CraftEffects = {}

--@ The particles and sounds of config.effects.lua on a ped

local Effects = CraftEffects
local LOAD_MS <const> = 3000

local function truthy(value)
    return value and value ~= 0
end

local function particle(ped, look)
    if type(look.dict) ~= "string" or type(look.name) ~= "string" then
        return
    end
    RequestNamedPtfxAsset(look.dict)
    local limit = GetGameTimer() + LOAD_MS
    while not truthy(HasNamedPtfxAssetLoaded(look.dict)) do
        if GetGameTimer() > limit then
            return
        end
        Wait(10)
    end
    if not truthy(DoesEntityExist(ped)) then
        return RemoveNamedPtfxAsset(look.dict)
    end
    local at, turn = look.offset or vector3(0.0, 0.0, 0.0), look.rotation or vector3(0.0, 0.0, 0.0)
    local scale, color = (look.scale or 1.0) + 0.0, look.color
    local r, g, b
    if color then
        r, g, b = (color.r or color[1] or 255) / 255, (color.g or color[2] or 255) / 255, (color.b or color[3] or 255) / 255
    end
    UseParticleFxAssetNextCall(look.dict)
    if look.duration then
        local handle = StartParticleFxLoopedOnPedBone(look.name, ped, at.x, at.y, at.z, turn.x, turn.y, turn.z,
            GetPedBoneIndex(ped, look.bone or 0), scale, false, false, false)
        if r then
            SetParticleFxLoopedColour(handle, r, g, b, false)
        end
        Wait(look.duration)
        StopParticleFxLooped(handle, false)
    else
        if r then
            SetParticleFxNonLoopedColour(r, g, b)
        end
        StartParticleFxNonLoopedOnPedBone(look.name, ped, at.x, at.y, at.z, turn.x, turn.y, turn.z,
            GetPedBoneIndex(ped, look.bone or 0), scale, false, false, false)
    end
    RemoveNamedPtfxAsset(look.dict)
end

---@param effect table|false|nil An entry of config.effects.lua
function Effects.play(effect, ped)
    if not effect or not truthy(DoesEntityExist(ped)) then
        return
    end
    local list = effect.particles or {}
    if list.dict then
        list = { list }
    end
    for i = 1, #list do
        CreateThread(function()
            particle(ped, list[i])
        end)
    end
    if effect.sound then
        local near = effect.nearby ~= false
        RavenHooks.run("PlaySound", effect.sound, effect.volume, near and GetEntityCoords(ped) or nil, near and effect.distance or nil)
    end
end
