MedicDownClient = {}

--@ The own player while they are down: what the server says, the keys, the view, and getting up again

local Down, Mode, Wire, Screen, Keys, Camera = MedicDownClient, MedicMode, MedicWire, MedicScreen, MedicKeys, MedicCamera

local book <const> = MedicBook.new(Config)
local features <const>, settings <const> = book.features, book.settings
local screen <const> = type(Config.Screen) == "table" and Config.Screen or {}
local allowed <const> = type(screen.controls) == "table" and screen.controls or {}
local moveAgain <const> = math.max(1, tonumber((Config.Move or {}).cooldown) or 15) * 1000
--@ ms between two presses of the same button
local CALM <const> = 600

--@ What the server said last: { row, mode, stamp, at = GetGameTimer }. nil while the player is up
local state = nil
local spawned = false
--@ { [name of a key] = GetGameTimer } when it was used, and the one that is held
local used, held = {}, nil
local moveReady = 0
--@ The picture is dark while they are taken somewhere else
local moving = false
--@ Teammates who can be watched: { ids, names }, and the place of the one on the screen, 0 for the own body
local team, watching = { ids = {}, names = {} }, 0

function Down.is()
    return state ~= nil
end

local function since()
    return state and (GetGameTimer() - state.at) / 1000 or 0
end

--@ { name of a key = { hold, wait = seconds that are missing, code } } of everything that can be pressed
local function button(name)
    if not state then
        return nil
    end
    local row, mode, gone = state.row, state.mode, since()
    if mode then
        for i, action in ipairs(mode.actions) do
            if action.key == name then
                local wait = action.wait - (row.since + gone)
                if not action.on or action.kind == "respawn" and mode.lives == 0 then
                    return nil
                end
                return { hold = action.hold, wait = wait, code = Wire.PLUS + i, id = ("%s %s %s"):format(action.kind, action.fee, action.label) }
            end
        end
    end
    if name == "call" and row.medics then
        return { hold = 0, wait = row.call - gone, code = Wire.ASK.call }
    elseif mode then
        return nil
    elseif name == "gang" and row.members and row.members > 0 then
        return { hold = 0, wait = row.ring - gone, code = Wire.ASK.gang }
    elseif name == "leave" and row.giveup then
        return { hold = settings.giveup.hold, wait = row.giveup - gone, code = Wire.ASK.giveup }
    elseif name == "move" and features.move then
        return { hold = 0, wait = (moveReady - GetGameTimer()) / 1000, code = "move" }
    end
end

local function use(name, code)
    used[name] = GetGameTimer()
    if code == "move" then
        moveReady = GetGameTimer() + moveAgain
        Screen.tell("moved", moveAgain / 1000)
        TriggerServerEvent("raven_ambulance:move")
        return
    end
    TriggerServerEvent("raven_ambulance:ask", code, state.stamp)
end

local function letGo()
    if held then
        Screen.tell("hold", { key = held.name, ms = 0 })
        held = nil
    end
end

local function body()
    return watching > 0 and GetPlayerPed(GetPlayerFromServerId(team.ids[watching] or -1)) or PlayerPedId()
end

--@ The next teammate this game knows. Somebody too far away has no body here
local function watch(step)
    local count = #team.ids
    for i = 1, count + 1 do
        local place = (watching + step * i) % (count + 1)
        local player = place > 0 and GetPlayerFromServerId(team.ids[place]) or nil
        if place == 0 or player and player ~= -1 and DoesEntityExist(GetPlayerPed(player)) then
            watching = place
            break
        end
    end
    Screen.tell("watch", watching > 0 and team.names[watching] or false)
end

Keys.listen(function(name, down)
    if not state or IsPauseMenuActive() then
        letGo()
        return
    end
    if name == "back" or name == "next" then
        if down and state.mode and state.mode.watch and Screen.on() and features.screen.camera then
            watch(name == "next" and 1 or -1)
        end
        return
    end
    if not down then
        if held and held.name == name then
            letGo()
        end
        return
    end
    local found = button(name)
    if not found or found.wait > 0 or held or GetGameTimer() - (used[name] or -CALM) < CALM then
        return
    end
    if found.hold <= 0 then
        use(name, found.code)
        return
    end
    local mine, ms = { name = name, id = found.id }, math.floor(found.hold * 1000)
    held = mine
    Screen.tell("hold", { key = name, ms = ms })
    SetTimeout(ms, function()
        if held == mine and state then
            letGo()
            --@ Its place in the list can be another one by now
            local still = button(name)
            if still and still.id == mine.id and still.wait <= 0 then
                use(name, still.code)
            end
        end
    end)
end)

--@ What the page needs. Texts of a mode come from its script, all others are in the page
local function view()
    local row, mode = state.row, state.mode
    local labels = {}
    for _, name in ipairs({ "call", "gang", "move", "leave", "respawn", "vote", "back", "next" }) do
        labels[name] = Keys.label(name)
    end
    return {
        style = mode and mode.style or "line", keys = labels, left = row.expires and row.left or false, since = row.since, called = row.called, medics = row.medics or false,
        members = row.members or 0, call = row.call, ring = row.ring, giveup = row.giveup or false, move = features.move ~= false and not mode, canCall = features.call ~= false,
        moveIn = math.max(0, (moveReady - GetGameTimer()) / 1000), mode = mode, watch = mode ~= nil and mode.watch and features.screen and features.screen.camera and true or false,
        killer = row.killer or nil, health = row.health or nil, weapon = row.weapon and Config.FrameworkWeaponLabel(row.weapon) or nil,
    }
end

local function grade(on)
    local look = type(screen.grade) == "table" and screen.grade or {}
    if not Screen.on() or not features.screen.grade or not look.name then
        return
    end
    if on then
        PushTimecycleModifier()
        SetTimecycleModifier(look.name)
        SetTimecycleModifierStrength((tonumber(look.strength) or 0.5) + 0.0)
    else
        PopTimecycleModifier()
    end
end

--@ Everything that runs every frame, only while the player is down
local function run()
    local mine, paused, message = state.run, false, 0
    local turns = Screen.on() and features.screen.camera
    if turns then
        Camera.start(PlayerPedId())
    end
    grade(true)
    while state and state.run == mine do
        DisableAllControlActions(0)
        for _, control in ipairs(allowed) do
            EnableControlAction(0, control, true)
        end
        if Screen.on() then
            HideHudAndRadarThisFrame()
        end
        local ped = body()
        if watching > 0 and (ped == 0 or IsEntityDead(ped)) then
            watch(1)
            ped = body()
        end
        if turns then
            Camera.frame(ped, true)
        end
        local now = IsPauseMenuActive() and true or false
        if now ~= paused then
            paused = now
            Screen.tell("hidden", paused)
        end
        --@ Without the screen only a message tells the time
        if not Screen.on() and GetGameTimer() >= message and state.row.expires then
            message = GetGameTimer() + 30000
            local left = math.max(0, math.ceil(state.row.left - since()))
            Config.Hooks.Notify(Config.Locale.time_left:format(("%d:%02d"):format(left // 60, left % 60)), "info", "time_left")
        end
        Wait(0)
    end
    grade(false)
    Camera.stop(true)
end

local function lieDown()
    local ped = PlayerPedId()
    if not IsEntityDead(ped) then
        SetEntityHealth(ped, 0)
    end
end

RegisterNetEvent("raven_ambulance:down", function(row, mode, stamp)
    --@ Before the first spawn there is no body, the client asks again then
    if not spawned then
        return
    end
    local before = state
    state = { row = Wire.down.unpack(row), mode = mode and Mode.unpack(mode) or nil, stamp = stamp, at = GetGameTimer(), run = before and before.run or {} }
    local still = held and button(held.name)
    if held and not (still and still.id == held.id) then
        letGo()
    end
    lieDown()
    if not before then
        used, held, team, watching, moveReady = {}, nil, { ids = {}, names = {} }, 0, 0
        CreateThread(run)
        TriggerEvent("raven_ambulance:state", true)
        RavenHooks.run("OnDown")
    end
    Screen.show(view())
end)

RegisterNetEvent("raven_ambulance:lie", function()
    if spawned then
        lieDown()
    end
end)

RegisterNetEvent("raven_ambulance:near", function(meters)
    Screen.tell("near", meters)
end)

RegisterNetEvent("raven_ambulance:team", function(alive, all, name, meters, ids, names)
    local id = team.ids[watching]
    team, watching = { ids = ids or {}, names = names or {} }, 0
    for i, other in ipairs(team.ids) do
        watching = other == id and i or watching
    end
    if id and watching == 0 then
        Screen.tell("watch", false)
    end
    Screen.tell("team", { alive = alive, all = all, name = name, meters = meters })
end)

local function healthOf(ped, percent)
    return math.floor(100 + (GetEntityMaxHealth(ped) - 100) * math.max(1, percent) / 100 + 0.5)
end

local function finish()
    if not state then
        return
    end
    state, held = nil, nil
    Screen.hide()
    TriggerEvent("raven_ambulance:state", false)
    RavenHooks.run("OnUp")
end

--@ Another script got them up and Config.Death.others allows it
RegisterNetEvent("raven_ambulance:accepted", finish)

--@ Stands up here or somewhere else. The server told the anti-cheat already
RegisterNetEvent("raven_ambulance:up", function(health, armour, place)
    local ped = PlayerPedId()
    if place then
        moving = true
        DoScreenFadeOut(250)
        Wait(300)
    end
    finish()
    ped = PlayerPedId()
    local at = GetEntityCoords(ped)
    local x, y, z, heading = at.x, at.y, at.z, GetEntityHeading(ped)
    if place then
        x, y, z, heading = place[1], place[2], place[3], place[4]
        RequestCollisionAtCoord(x, y, z)
    end
    if IsEntityDead(ped) or IsPedFatallyInjured(ped) or place then
        NetworkResurrectLocalPlayer(x, y, z, heading, 0, false)
        ped = PlayerPedId()
        ClearPedTasksImmediately(ped)
        Config.FrameworkSpawned()
    end
    if place then
        FreezeEntityPosition(ped, true)
        local limit = GetGameTimer() + 4000
        while not HasCollisionLoadedAroundEntity(ped) and GetGameTimer() < limit do
            Wait(50)
        end
        FreezeEntityPosition(ped, false)
    end
    SetEntityHealth(ped, healthOf(ped, health))
    if armour then
        SetPedArmour(ped, math.floor(armour))
    end
    ClearPedBloodDamage(ped)
    ResetPedVisibleDamage(ped)
    TriggerServerEvent("raven_ambulance:risen")
    if place then
        moving = false
        DoScreenFadeIn(400)
    end
end)

RegisterNetEvent("raven_ambulance:heal", function(percent, armour)
    local ped = PlayerPedId()
    if IsEntityDead(ped) then
        return
    end
    local most = GetEntityMaxHealth(ped)
    SetEntityHealth(ped, math.min(most, math.floor(GetEntityHealth(ped) + (most - 100) * percent / 100 + 0.5)))
    if armour then
        SetPedArmour(ped, math.floor(armour))
    end
    if percent >= 100 then
        ClearPedBloodDamage(ped)
    end
end)

--@ A body that is stuck comes up a bit, or back on the ground when it fell through it
RegisterNetEvent("raven_ambulance:moved", function()
    if not state then
        return
    end
    local ped = PlayerPedId()
    local at = GetEntityCoords(ped)
    local up = tonumber((Config.Move or {}).up) or 0.5
    local found, ground = GetGroundZFor_3dCoord(at.x, at.y, at.z + 50.0, false)
    local z = found and at.z < ground - 2.0 and at.z < -5.0 and ground + up or at.z + up
    SetEntityCoordsNoOffset(ped, at.x, at.y, z, false, false, false)
end)

--@ A medic lays the bodies together
RegisterNetEvent("raven_ambulance:lay", function(x, y, z)
    if state then
        SetEntityCoordsNoOffset(PlayerPedId(), x, y, z + 0.1, false, false, false)
    end
end)

--@ The player has a body now. The server sends the screen when they are down
function Down.spawned()
    spawned = true
    TriggerServerEvent("raven_ambulance:hello")
end

function Down.logout()
    spawned = false
    finish()
end

AddEventHandler("onResourceStop", function(name)
    if name ~= GetCurrentResourceName() then
        return
    end
    if moving then
        FreezeEntityPosition(PlayerPedId(), false)
        DoScreenFadeIn(0)
    end
    if state then
        state = nil
        grade(false)
        Camera.stop(false)
    end
end)

return Down
