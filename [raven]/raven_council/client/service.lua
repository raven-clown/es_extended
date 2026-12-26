CouncilTask = {}

--@ Community service on the screen of whoever has it: the rubbish, the text, the key, and the controls that are off. It only shows and asks,
--@ and without a service nothing of it runs

local Task <const>, L <const> = CouncilTask, Config.Locale
local book <const> = CouncilBook.new(Config)
local features <const>, work <const> = book.features, book.settings.work
local show <const> = features.show or {}

local COMMAND <const> = "raven_council_work"
--@ Meters at which the rubbish is put there, and ms between two looks at everything that is not drawn
local NEAR <const>, LOOK <const> = 80.0, 250
local PRESS_MS <const> = 400

--@ { left, total, spot, ground, prop, blip }
local mine = nil
--@ { stopped } while the bar runs
local working = nil
local running, spawned, moving = false, false, false
local shown, pressed = nil, -PRESS_MS

local off <const> = {}
for name, on in pairs(features.peace or {}) do
    for _, control in ipairs(on and (Config.Controls or {})[name] or {}) do
        off[#off + 1] = control
    end
end
local calm <const> = features.peace and features.peace.fight

local function truthy(value)
    return value and value ~= 0
end

--@ What is written on the key the player really uses
local function key()
    local text = GetControlInstructionalButton(0, joaat(COMMAND) | 0x80000000, true)
    return type(text) == "string" and text:match("^t_(.+)$") or work.key
end

local function text(value)
    if value == shown then
        return
    end
    shown = value
    if value then
        RavenHooks.run("ShowText", value)
    else
        RavenHooks.run("HideText")
    end
end

local function clear()
    if mine.prop and truthy(DoesEntityExist(mine.prop)) then
        DeleteEntity(mine.prop)
    end
    if mine.blip and truthy(DoesBlipExist(mine.blip)) then
        RemoveBlip(mine.blip)
    end
    mine.prop, mine.blip, mine.ground, mine.loading = nil, nil, nil, nil
end

local function blip(spot)
    local look = work.blip
    local id = AddBlipForCoord(spot.x, spot.y, spot.z)
    SetBlipSprite(id, look.sprite or 1)
    SetBlipColour(id, look.color or 3)
    SetBlipScale(id, look.scale or 0.8)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentSubstringPlayerName(L.blip)
    EndTextCommandSetBlipName(id)
    return id
end

--@ Only on this client, so nobody else sees it and nothing is sent
local function prop(task, spot)
    if #work.props == 0 then
        return
    end
    task.loading = true
    CreateThread(function()
        local model = work.props[spot.index]
        model = type(model) == "number" and model or joaat(model)
        if not truthy(IsModelInCdimage(model)) then
            return
        end
        RequestModel(model)
        local limit = GetGameTimer() + 5000
        while not truthy(HasModelLoaded(model)) and GetGameTimer() < limit do
            Wait(50)
        end
        if mine == task and task.spot == spot and task.ground and truthy(HasModelLoaded(model)) then
            task.prop = CreateObject(model, spot.x, spot.y, task.ground, false, false, false)
            SetEntityCollision(task.prop, false, false)
            FreezeEntityPosition(task.prop, true)
        end
        SetModelAsNoLongerNeeded(model)
    end)
end

local function gap(spot)
    local at = GetEntityCoords(PlayerPedId())
    return math.sqrt((at.x - spot.x) ^ 2 + (at.y - spot.y) ^ 2), at
end

--@ Everything that does not have to happen in every frame
local function look(ped)
    local spot = mine.spot
    local far = gap(spot)
    if not mine.ground and far < NEAR then
        local found, z = GetGroundZFor_3dCoord(spot.x, spot.y, spot.z + 20.0, false)
        mine.ground = truthy(found) and z or nil
    end
    if mine.ground and show.prop and not mine.prop and not mine.loading then
        prop(mine, spot)
    end
    if calm and truthy(IsPedArmed(ped, 7)) then
        SetCurrentPedWeapon(ped, joaat("WEAPON_UNARMED"), true)
    end
    mine.far = far
    if show.text then
        local there = far <= work.reach
        text(not working and spawned and not moving and (there and L.text_there:format(key(), mine.left, mine.total) or L.text_go:format(mine.left, mine.total)) or nil)
    end
end

local function run()
    if running then
        return
    end
    running = true
    CreateThread(function()
        local marker, nextLook = show.marker and work.marker or nil, 0
        local color = marker and marker.color or {}
        while mine do
            local now, wait = GetGameTimer(), LOOK
            if now >= nextLook then
                nextLook = now + LOOK
                look(PlayerPedId())
            end
            for i = 1, #off do
                DisableControlAction(0, off[i], true)
                wait = 0
            end
            if calm then
                DisablePlayerFiring(PlayerId(), true)
                wait = 0
            end
            if marker and not working and mine.ground and mine.far <= (marker.distance or 60.0) then
                local size = marker.size or 0.3
                DrawMarker(marker.sprite or 2, mine.spot.x, mine.spot.y, mine.ground + (marker.height or 1.1), 0.0, 0.0, 0.0, 180.0, 0.0, 0.0, size, size, size,
                    color[1] or 10, color[2] or 175, color[3] or 251, color[4] or 190, true, true, 2, false, nil, nil, false)
                wait = 0
            end
            Wait(wait)
        end
        running = false
    end)
end

local function stopWork()
    if working then
        working.stopped, working = true, nil
        RavenHooks.run("StopProgress")
    end
end

local function over()
    if not mine then
        return
    end
    stopWork()
    clear()
    mine = nil
    text(nil)
    RavenHooks.run("OnServiceEnd")
end

--@ How much is left and where the next one is. The same place again keeps what is there
RegisterNetEvent("raven_council:service", function(left, total, x, y, z)
    local spot = mine and mine.spot
    mine = mine or {}
    mine.left, mine.total = left, total
    if not spot or spot.x ~= x or spot.y ~= y then
        clear()
        mine.spot = { x = x, y = y, z = z, index = math.random(math.max(1, #work.props)) }
        mine.far = math.huge
        if show.blip then
            mine.blip = blip(mine.spot)
        end
    end
    run()
    RavenHooks.run("OnService", left, total)
end)

RegisterNetEvent("raven_council:over", over)

--@ The server told the anti-cheat already
RegisterNetEvent("raven_council:bring", function(x, y, z, heading)
    --@ Without a body yet the server says it again
    if not spawned or moving then
        return
    end
    moving = true
    text(nil)
    stopWork()
    DoScreenFadeOut(250)
    Wait(300)
    --@ It was over meanwhile
    if not mine then
        moving = false
        DoScreenFadeIn(400)
        return
    end
    local ped = PlayerPedId()
    ClearPedTasksImmediately(ped)
    RequestCollisionAtCoord(x, y, z)
    SetEntityCoordsNoOffset(ped, x, y, z + 1.0, false, false, false)
    SetEntityHeading(ped, heading)
    FreezeEntityPosition(ped, true)
    local limit = GetGameTimer() + 4000
    while not truthy(HasCollisionLoadedAroundEntity(ped)) and GetGameTimer() < limit do
        RequestCollisionAtCoord(x, y, z)
        Wait(50)
    end
    local found, ground = GetGroundZFor_3dCoord(x, y, z + 20.0, false)
    if truthy(found) then
        SetEntityCoordsNoOffset(ped, x, y, ground + 1.0, false, false, false)
    end
    FreezeEntityPosition(ped, false)
    moving = false
    DoScreenFadeIn(400)
end)

--@ ms of one task, false when the server ended it early
RegisterNetEvent("raven_council:work", function(ms)
    if not ms then
        stopWork()
        return
    end
    local job = { stopped = false }
    working = job
    text(nil)
    local done = RavenHooks.ask("Progress", false, {
        label = L.working, duration = ms, anim = work.anim, stopped = function()
            return job.stopped
        end,
    })
    if working == job then
        working = nil
        if not done then
            TriggerServerEvent("raven_council:stop")
        end
    end
end)

--@ The key of the player. What it does is up to the server
function Task.press()
    local now = GetGameTimer()
    if not mine or working or moving or now - pressed < PRESS_MS or truthy(IsPauseMenuActive()) or gap(mine.spot) > work.reach then
        return
    end
    pressed = now
    TriggerServerEvent("raven_council:work")
end

RegisterCommand(COMMAND, Task.press, false)
RegisterKeyMapping(COMMAND, L.key_work, "keyboard", work.key)

--@ The player has a body
function Task.spawned()
    spawned = true
end

function Task.logout()
    spawned = false
    over()
end

---@return table|nil { left, total, coords }
function Task.get()
    return mine and { left = mine.left, total = mine.total, coords = vector3(mine.spot.x, mine.spot.y, mine.ground or mine.spot.z) } or nil
end

AddEventHandler("onResourceStop", function(name)
    if name ~= GetCurrentResourceName() then
        return
    end
    if moving then
        FreezeEntityPosition(PlayerPedId(), false)
        DoScreenFadeIn(0)
    end
    over()
end)

return Task
