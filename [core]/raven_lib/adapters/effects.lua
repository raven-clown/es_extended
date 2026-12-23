RavenEffects = {}

--@ What config.effects.lua of a resource says about a moment: particles, sounds, light, what the prop and the ped of a place do,
--@ and a gesture of the player. Needs points.lua for the animation of a ped, and the hooks PlaySound and StopSound

local Effects = RavenEffects
local LOAD_MS <const> = 3000
local EVERY_LEAST <const> = 100
local BURST_MS <const> = 500
local GESTURE_MS <const> = 1500
local CAMERA <const> = "SMALL_EXPLOSION_SHAKE"

--@ Particles that go on, so none is left when the resource stops
local loops = {}
--@ Props that move: { [entity] = { x, y, z, heading, run } }, where they stood before
local moving = {}
--@ The newest animation of every prop and ped of a place: { [entity] = run }. An older one ends without a word
local acting = {}

local function truthy(value)
    return value and value ~= 0
end

local function exists(entity)
    return entity and truthy(DoesEntityExist(entity))
end

local function ready(request, loaded, name)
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

--@ Colors are { r, g, b } or { r = , g = , b = }, 0 to 255
local function rgb(color)
    return color.r or color[1] or 255, color.g or color[2] or 255, color.b or color[3] or 255
end

--@ at = "table" or "target" is the prop of the place, its ped, or the point itself. Everything else is the player
local PLACE <const> = { table = true, target = true }

local function anchor(spot, look)
    if not PLACE[look.at] or not spot.point then
        return spot.ped
    end
    local point = spot.point
    return exists(point.object_entity) and point.object_entity or exists(point.ped_entity) and point.ped_entity or nil
end

local function placeOf(spot, look)
    local at, entity = look.offset or {}, anchor(spot, look)
    local x, y, z = (at.x or 0.0) + 0.0, (at.y or 0.0) + 0.0, (at.z or 0.0) + 0.0
    if entity then
        return GetOffsetFromEntityInWorldCoords(entity, x, y, z)
    end
    local coords = spot.point.coords
    return vector3(coords.x + x, coords.y + y, coords.z + z)
end

--@ lasts is nil for a part that goes on until the moment is over
local function on(run, lasts, from)
    return run.on and (not lasts or GetGameTimer() - from < lasts)
end

local function particle(run, spot, look, hold)
    if type(look.dict) ~= "string" or type(look.name) ~= "string"
        or not ready(RequestNamedPtfxAsset, HasNamedPtfxAssetLoaded, look.dict) then
        return
    end
    if hold and not run.on or not exists(spot.ped) then
        return RemoveNamedPtfxAsset(look.dict)
    end
    local turn = look.rotation or vector3(0.0, 0.0, 0.0)
    local scale, r, g, b = (look.scale or 1.0) + 0.0, nil, nil, nil
    if look.color then
        r, g, b = rgb(look.color)
        r, g, b = r / 255, g / 255, b / 255
    end
    local own = not PLACE[look.at] or not spot.point
    local bone, at = own and GetPedBoneIndex(spot.ped, look.bone or 0), own and (look.offset or vector3(0.0, 0.0, 0.0)) or placeOf(spot, look)
    local goes = look.loop and hold
    UseParticleFxAssetNextCall(look.dict)
    if goes or look.duration then
        local handle
        if own then
            handle = StartParticleFxLoopedOnPedBone(look.name, spot.ped, at.x, at.y, at.z, turn.x, turn.y, turn.z, bone, scale, false, false, false)
        else
            handle = StartParticleFxLoopedAtCoord(look.name, at.x, at.y, at.z, turn.x, turn.y, turn.z, scale, false, false, false, false)
        end
        if r then
            SetParticleFxLoopedColour(handle, r, g, b, false)
        end
        loops[handle] = true
        local from = GetGameTimer()
        while on(run, not goes and look.duration or nil, from) do
            Wait(goes and 100 or math.min(100, look.duration))
        end
        loops[handle] = nil
        StopParticleFxLooped(handle, false)
    else
        if r then
            SetParticleFxNonLoopedColour(r, g, b)
        end
        if own then
            StartParticleFxNonLoopedOnPedBone(look.name, spot.ped, at.x, at.y, at.z, turn.x, turn.y, turn.z, bone, scale, false, false, false)
        else
            StartParticleFxNonLoopedAtCoord(look.name, at.x, at.y, at.z, turn.x, turn.y, turn.z, scale, false, false, false)
        end
    end
    RemoveNamedPtfxAsset(look.dict)
end

local function shine(run, spot, look, lasts)
    local r, g, b = rgb(look.color or {})
    local from, range, strength = GetGameTimer(), (look.range or 3.0) + 0.0, (look.strength or 4.0) + 0.0
    while on(run, lasts, from) and exists(spot.ped) do
        local at, now = placeOf(spot, look), GetGameTimer()
        local part = lasts and 1 - (now - from) / lasts or 1
        if look.flicker then
            part = part * (0.75 + 0.15 * math.sin(now / 47) + 0.1 * math.sin(now / 113))
        end
        DrawLightWithRange(at.x, at.y, at.z, math.floor(r), math.floor(g), math.floor(b), range, strength * part)
        Wait(0)
    end
end

--@ The moves of a prop that has no animation of its own: how far x, y, z and the heading are from where it stood.
--@ round goes from 0 to 1 again and again
local MOVES <const> = {
    shake = function(round, size)
        return size * math.sin(round * 2 * math.pi), size * 0.6 * math.sin(round * 6 * math.pi), 0.0, 0.0
    end,
    press = function(round, size)
        return 0.0, 0.0, -size * math.sin(round * math.pi) ^ 2, 0.0
    end,
    lift = function(round, size)
        return 0.0, 0.0, size * math.sin(round * math.pi) ^ 2, 0.0
    end,
    spin = function(round)
        return 0.0, 0.0, 0.0, round * 360.0
    end,
    sway = function(round, size)
        return 0.0, 0.0, 0.0, size * math.sin(round * 2 * math.pi)
    end,
}
local SIZE <const> = { shake = 0.01, press = 0.05, lift = 0.05, spin = 0.0, sway = 4.0 }
local SPEED <const> = { shake = 120, press = 900, lift = 900, spin = 2000, sway = 1200 }

local function putBack(entity, stood)
    moving[entity] = nil
    if exists(entity) then
        SetEntityCoordsNoOffset(entity, stood.x, stood.y, stood.z, false, false, false)
        SetEntityHeading(entity, stood.heading)
    end
end

--@ The newest move of a prop wins, it always ends where it stood before the first one
local function move(run, entity, look, lasts)
    local shape = MOVES[look.move]
    local size, speed = (look.size or SIZE[look.move]) + 0.0, math.max(50, look.speed or SPEED[look.move])
    local stood = moving[entity]
    if not stood then
        local at = GetEntityCoords(entity)
        stood = { x = at.x, y = at.y, z = at.z, heading = GetEntityHeading(entity) }
        moving[entity] = stood
    end
    local mine, from = {}, GetGameTimer()
    stood.run = mine
    while on(run, lasts, from) and stood.run == mine and exists(entity) do
        local x, y, z, heading = shape((GetGameTimer() - from) % speed / speed, size)
        SetEntityCoordsNoOffset(entity, stood.x + x, stood.y + y, stood.z + z, false, false, false)
        if heading ~= 0.0 then
            SetEntityHeading(entity, (stood.heading + heading) % 360.0)
        end
        Wait(0)
    end
    if stood.run == mine then
        putBack(entity, stood)
    end
end

--@ The prop plays an animation that was made for its model
local function animate(run, entity, look, lasts)
    if not ready(RequestAnimDict, HasAnimDictLoaded, look.dict) then
        return
    end
    if run.on and exists(entity) then
        local mine, from = {}, GetGameTimer()
        acting[entity] = mine
        PlayEntityAnim(entity, look.clip, look.dict, 8.0, look.loop ~= false and not lasts, look.stay == true, false, 0.0, 0)
        while on(run, lasts, from) and acting[entity] == mine and exists(entity) do
            Wait(50)
        end
        if acting[entity] == mine then
            acting[entity] = nil
            if exists(entity) and look.stay ~= true then
                StopEntityAnim(entity, look.clip, look.dict, 3)
            end
        end
    end
    RemoveAnimDict(look.dict)
end

--@ The ped of the place does something and goes back to what it did before
local function act(run, spot, look, lasts)
    local ped = spot.point.ped_entity
    local mine, from = {}, GetGameTimer()
    acting[ped] = mine
    RavenPoints.animate(ped, look)
    while on(run, lasts, from) and acting[ped] == mine and exists(ped) do
        Wait(50)
    end
    if acting[ped] ~= mine then
        return
    end
    acting[ped] = nil
    if exists(ped) then
        ClearPedTasks(ped)
        RavenPoints.animate(ped, spot.point.ped and spot.point.ped.animation)
    end
end

--@ Only the upper body and on top of everything else, so the player can walk on
local function gesture(ped, look)
    if ready(RequestAnimDict, HasAnimDictLoaded, look.dict) then
        TaskPlayAnim(ped, look.dict, look.clip, 4.0, -4.0, look.duration or GESTURE_MS, look.flag or 48, 0.0, false, false, false)
        RemoveAnimDict(look.dict)
    end
end

--@ A list of sounds plays one of them, so ten blows of a hammer do not sound the same
local function hear(effect, spot, loop)
    local sound = effect.sound
    if type(sound) == "table" and sound[1] ~= nil then
        sound = sound[math.random(#sound)]
    end
    local near = effect.nearby ~= false
    return RavenHooks.ask("PlaySound", nil, sound, effect.volume, near and GetEntityCoords(spot.ped) or nil, near and effect.distance or nil, loop or false)
end

local function thread(fn, ...)
    local args = table.pack(...)
    CreateThread(function()
        fn(table.unpack(args, 1, args.n))
    end)
end

--@ first is false when every repeats it: what goes on by itself is not started again
local function beat(run, effect, spot, hold, first)
    local function length(look, usual)
        if look.duration then
            return true, look.duration
        end
        return first, not hold and usual or nil
    end
    local list = effect.particles or {}
    for _, look in ipairs(list.dict and { list } or list) do
        if first or not look.loop then
            thread(particle, run, spot, look, hold)
        end
    end
    local light, object, ped, point = effect.light, effect.object, effect.ped, spot.point
    if light then
        local play, lasts = length(light, BURST_MS)
        if play then
            thread(shine, run, spot, light, lasts)
        end
    end
    if object and point and exists(point.object_entity) then
        local play, lasts = length(object, BURST_MS)
        if play and MOVES[object.move] then
            thread(move, run, point.object_entity, object, lasts)
        elseif play and object.dict then
            thread(animate, run, point.object_entity, object, lasts)
        end
    end
    if ped and point and exists(point.ped_entity) then
        local play, lasts = length(ped, GESTURE_MS)
        if play then
            thread(act, run, spot, ped, lasts)
        end
    end
    if spot.own and effect.anim then
        thread(gesture, spot.ped, effect.anim)
    end
    if spot.own and effect.camera then
        ShakeGameplayCam(CAMERA, effect.camera + 0.0)
    end
    if effect.sound and (first or not effect.loop) then
        local id = hear(effect, spot, hold and effect.loop)
        if hold and effect.loop then
            run.sounds[#run.sounds + 1] = id
            --@ It may be over already
            if not run.on then
                run.stop()
            end
        end
    end
end

local function play(run, effect, spot, hold)
    if effect.delay then
        Wait(effect.delay)
    end
    local first = true
    while (run.on or not hold) and exists(spot.ped) do
        beat(run, effect, spot, hold, first)
        if not hold or not effect.every then
            return
        end
        first = false
        Wait(math.max(EVERY_LEAST, effect.every))
    end
end

---@param effect table|false|nil An entry of config.effects.lua, or a list of them
---@param spot table { ped, point, own }. own = true is the player who does it, everybody else sees what is not nearby = false
---@param hold boolean|nil true goes on until run.stop()
---@return table run
function Effects.play(effect, spot, hold)
    local run = { on = true, sounds = {} }
    function run.stop()
        run.on = false
        for _, id in ipairs(run.sounds) do
            RavenHooks.run("StopSound", id)
        end
        run.sounds = {}
    end
    if not effect or not spot or not exists(spot.ped) then
        return run
    end
    for _, one in ipairs(effect[1] and effect or { effect }) do
        if spot.own or one.nearby ~= false then
            if one.delay or hold and one.every then
                thread(play, run, one, spot, hold)
            else
                play(run, one, spot, hold)
            end
        end
    end
    return run
end

--@ The resource stops
function Effects.clear()
    for handle in pairs(loops) do
        StopParticleFxLooped(handle, false)
    end
    for entity, stood in pairs(moving) do
        putBack(entity, stood)
    end
    loops = {}
end
