BattleZone = {}

--@ The arena around the player: its wall, the own base with the locker, and the way back for somebody who left it

local Zone, Here, Screen, Keys, Window, Arena = BattleZone, BattleHere, BattleScreen, BattleKeys, BattleWindow, BattleArena

local features <const>, settings <const> = Screen.features, Screen.settings
local PHASE <const> = Here.PHASE
--@ ms between two looks at the way back
local LOOK <const> = 120
local locker, near = nil, false
local outside, drawing = false, false
local prompts = nil

local function color(side)
    local match = Here.match()
    local text = (side == 1 and match.a or match.b).color or (Config.Colors or {})[side] or "#0aaffb"
    local r, g, b = text:match("^#?(%x%x)(%x%x)(%x%x)$")
    return tonumber(r or "0a", 16), tonumber(g or "af", 16), tonumber(b or "fb", 16)
end

--@ One loop for both rings, only while one of them is to be seen
local function draw()
    if drawing then
        return
    end
    drawing = true
    CreateThread(function()
        local wall <const> = type((Config.Ring or {}).wall) == "table" and Config.Ring.wall or nil
        local match = Here.match()
        local r, g, b = color(match.side)
        while Here.match() == match do
            local arena, phase = Here.arena(), match.phase
            if phase == PHASE.base then
                local base = arena.bases[match.side]
                DrawMarker(1, base.x, base.y, base.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, arena.base * 2, arena.base * 2, 0.7, r, g, b, 90, false, false, 2, false, nil, nil, false)
            elseif wall and features.ring and (phase == PHASE.intro or phase == PHASE.fight) then
                local size = Arena.radius(arena, phase == PHASE.fight and Here.left() or match.time, settings.ring.shrink) * 2
                DrawMarker(1, arena.x, arena.y, arena.z - 6.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, size, size, 26.0, wall[1], wall[2], wall[3], wall[4], false, false, 2, false, nil, nil, false)
            elseif phase ~= PHASE.intro and phase ~= PHASE.fight then
                Wait(250)
            end
            Wait(0)
        end
        drawing = false
        if Here.match() then
            draw()
        end
    end)
end

--@ What the keys would do right now, for the page
local function offers()
    local match, out = Here.match(), {}
    if not match or match.paused then
        return out
    end
    if near and features.locker and (match.phase == PHASE.base or match.phase == PHASE.field and match.based) then
        local gang = (match.side == 1 and match.a or match.b)
        if match.locker == 2 or match.locker == 4 then
            out[#out + 1] = { key = "use", what = "own" }
        end
        if match.locker >= 3 and gang.id ~= 0 then
            out[#out + 1] = { key = "gang", what = "gang", name = gang.name }
        end
    end
    if match.phase == PHASE.field and not match.based then
        out[#out + 1] = { key = "base", what = "base" }
    end
    return out
end

local function refresh()
    local list = offers()
    prompts = list
    for _, prompt in ipairs(list) do
        prompt.label = Keys.label(prompt.key)
    end
    Screen.send("prompts", list)
end

local function offered(what)
    for _, prompt in ipairs(prompts or {}) do
        if prompt.what == what then
            return true
        end
    end
    return false
end

if features.locker then
    Keys.on("use", function(down)
        if down and offered("own") then
            Window.ask("locker", 1)
        end
    end)
    Keys.on("gang", function(down)
        if down and offered("gang") then
            Window.ask("locker", 2)
        end
    end)
end

Keys.on("base", function(down)
    local match = Here.match()
    if down and offered("base") and not match.based then
        match.based = true
        Window.ask("base")
        --@ The same press can be the key of the gang locker
        SetTimeout(600, refresh)
    end
end)

if features.ready then
    Keys.on("ready", function(down)
        local match = Here.match()
        if down and match and (match.phase == PHASE.base or match.phase == PHASE.field or match.phase == PHASE.final) then
            Window.ask("ready")
        end
    end)
end

local function build(match)
    if not features.locker or match.locker == 1 then
        return
    end
    local base = Here.arena().bases[match.side]
    local prop = type((Config.Locker or {}).object) == "table" and Config.Locker.object or nil
    locker = RavenPoints.add({
        key = "locker", index = 0, coords = vector3(base.x, base.y, base.z), radius = settings.locker.distance,
        object = prop and { model = prop.model, heading = (prop.heading or 0.0) + base.h, ground = prop.ground ~= false, collision = prop.collision ~= false } or nil,
        onEnter = function()
            near = true
            refresh()
        end,
        onExit = function()
            near = false
            refresh()
        end,
    })
end

--@ How far it is back, and which way from where the player looks
---@return integer meters, integer degrees clockwise from the top of the screen
function Zone.back(at, camera)
    local arena = Here.arena()
    local radius = Arena.radius(arena, Here.left(), settings.ring.shrink)
    local _, far = Arena.inside(arena, at, radius)
    local turn = math.deg(math.atan(arena.x - at.x, arena.y - at.y)) + camera
    return math.ceil(far), math.floor(turn % 360 + 0.5)
end

RegisterNetEvent("raven_battleworld:ring", function(on, wait)
    if not Here.match() then
        return
    end
    outside = on
    if not on then
        Screen.send("ring", false)
        return
    end
    Screen.send("ring", { wait = wait })
    BattleScene.sound("ring")
    CreateThread(function()
        local far, turn = nil, nil
        while outside and Here.fighting() and Here.standing() do
            local a, b = Zone.back(GetEntityCoords(PlayerPedId()), GetGameplayCamRot(2).z)
            if a ~= far or b ~= turn then
                far, turn = a, b
                Screen.send("back", { far = a, turn = b })
            end
            Wait(LOOK)
        end
        if outside then
            outside = false
            Screen.send("ring", false)
        end
    end)
end)

Here.listen(function(what, match)
    if what == "enter" then
        build(match)
        draw()
    elseif what == "phase" then
        refresh()
    elseif what == "leave" then
        outside, near, prompts = false, false, nil
        if locker then
            RavenPoints.remove(locker)
            locker = nil
        end
    end
end)

return Zone
