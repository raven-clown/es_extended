BattleWatch = {}

--@ Council mode on the own screen: flying through the match without a body, following somebody, and where every name is on the screen.
--@ The server decides who gets here, and what may be put right

local Watch, Here, Screen, Window, Wire = BattleWatch, BattleHere, BattleScreen, BattleWindow, BattleWire

local features <const>, settings <const> = Screen.features, Screen.settings.watch
--@ ms between two looks at the names
local LOOK <const> = 33
--@ Controls of the game: look left and right, look up and down, push to talk
local KEPT <const>, TURN <const> = { 249 }, { 1, 2 }
local FORWARD <const>, BACK <const>, LEFT <const>, RIGHT <const>, UP <const>, DOWN <const>, FAST <const>, AIM <const> = 32, 33, 34, 35, 22, 36, 21, 25

--@ { at = where the own body is, follow = place of a person, names = boolean }, nil outside of council mode
local fly = nil
local typing = false

---@return boolean
function Watch.on()
    return fly ~= nil
end

local function ghost(on)
    local ped = PlayerPedId()
    SetEntityVisible(ped, not on, false)
    NetworkSetEntityInvisibleToNetwork(ped, on)
    SetEntityCollision(ped, not on, not on)
    SetEntityInvincible(ped, on)
    FreezeEntityPosition(ped, on)
    SetPedCanBeTargetted(ped, not on)
end

local function focus()
    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(not typing)
end

local function pedOf(person)
    local player = person and not person.gone and person.id and GetPlayerFromServerId(person.id) or -1
    local ped = player ~= -1 and GetPlayerPed(player) or 0
    return ped ~= 0 and ped or nil
end

local function pressed(control)
    return IsDisabledControlPressed(0, control)
end

--@ One step of the way, in the direction the player looks
---@param seconds number since the last one
local function step(seconds)
    local turn = GetGameplayCamRot(2)
    local yaw, pitch = math.rad(turn.z), math.rad(turn.x)
    local ahead = (pressed(FORWARD) and 1 or 0) - (pressed(BACK) and 1 or 0)
    local aside = (pressed(RIGHT) and 1 or 0) - (pressed(LEFT) and 1 or 0)
    local above = (pressed(UP) and 1 or 0) - (pressed(DOWN) and 1 or 0)
    if ahead == 0 and aside == 0 and above == 0 then
        return false
    end
    local far = (pressed(FAST) and settings.fast or settings.speed) * seconds
    local x = -math.sin(yaw) * math.cos(pitch) * ahead + math.cos(yaw) * aside
    local y = math.cos(yaw) * math.cos(pitch) * ahead + math.sin(yaw) * aside
    local z = math.sin(pitch) * ahead + above
    local long = math.sqrt(x * x + y * y + z * z)
    fly.at = vector3(fly.at.x + x / long * far, fly.at.y + y / long * far, fly.at.z + z / long * far)
    return true
end

local function follow(place)
    if fly and fly.follow ~= place then
        fly.follow = place
        Screen.send("follow", place or 0)
    end
end

local function move()
    CreateThread(function()
        local mine, last = fly, GetGameTimer()
        while fly == mine do
            local now = GetGameTimer()
            local seconds = math.min(0.1, (now - last) / 1000)
            last = now
            DisableAllControlActions(0)
            for _, control in ipairs(KEPT) do
                EnableControlAction(0, control, true)
            end
            if pressed(AIM) and not typing then
                for _, control in ipairs(TURN) do
                    EnableControlAction(0, control, true)
                end
            end
            if not typing and step(seconds) then
                follow(nil)
            end
            local ped = PlayerPedId()
            local target = fly.follow and pedOf(Here.seen().people[fly.follow])
            if target then
                fly.at = GetEntityCoords(target)
            end
            SetEntityCoordsNoOffset(ped, fly.at.x, fly.at.y, fly.at.z, false, false, false)
            Wait(0)
        end
    end)
end

--@ Small numbers for the page: place, then the point on the screen and the size in parts of a thousand
local function names()
    CreateThread(function()
        local mine, sent = fly, false
        while fly == mine do
            local out = {}
            if fly.names then
                local eye = GetGameplayCamCoord()
                for place, person in pairs(Here.seen().people) do
                    local ped = pedOf(person)
                    local at = ped and GetEntityCoords(ped)
                    local far = at and #(at - eye)
                    if far and far <= settings.names then
                        local seen, x, y = GetScreenCoordFromWorldCoord(at.x, at.y, at.z + 1.15)
                        if seen then
                            local n = #out
                            out[n + 1], out[n + 2], out[n + 3] = place, math.floor(x * 1000 + 0.5), math.floor(y * 1000 + 0.5)
                            out[n + 4] = math.floor(math.max(0.82, math.min(1.0, 1.05 - far / settings.names * 0.3)) * 1000)
                        end
                    end
                end
            end
            if #out > 0 or sent then
                sent = #out > 0
                Screen.send("names", out)
            end
            Wait(LOOK)
        end
    end)
end

Here.look(function(what)
    if what == "enter" then
        --@ Closing it later would take the mouse away again
        Window.close()
        local arena = Here.arena()
        typing = false
        fly = { at = vector3(arena.x, arena.y, arena.z + settings.height), names = true }
        ghost(true)
        focus()
        move()
        names()
    elseif what == "leave" and fly then
        fly = nil
        SetNuiFocusKeepInput(false)
        SetNuiFocus(false, false)
        ghost(false)
    end
end)

if features.watch then
    --@ A report was taken, its owner is the one to look at
    RegisterNetEvent("raven_battleworld:follow", function(place)
        if fly then
            follow(place)
        end
    end)

    RegisterNUICallback("follow", function(data, done)
        done({ ok = true })
        local match = Here.seen()
        if fly and match then
            follow(match.people[data.place] and data.place or nil)
        end
    end)

    RegisterNUICallback("names", function(data, done)
        done({ ok = true })
        if fly then
            fly.names = data.on == true
        end
    end)

    --@ While somebody writes, the keys belong to the page
    RegisterNUICallback("typing", function(data, done)
        done({ ok = true })
        typing = data.on == true
        if fly then
            focus()
        end
    end)

    RegisterNUICallback("unwatch", function(_, done)
        done({ ok = true })
        if fly then
            Window.ask("unwatch")
        end
    end)
end

if features.correct then
    --@ { kind of Wire.LOG, place, value, reason }
    RegisterNUICallback("fix", function(data, done)
        done({ ok = true })
        if type(data) == "table" and Wire.LOGS[data.kind] and type(data.code) == "string" then
            TriggerServerEvent("raven_battleworld:fix", data.code, data.kind, data.place, data.value, data.reason)
        end
    end)
end

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() and fly then
        fly = nil
        SetNuiFocusKeepInput(false)
        SetNuiFocus(false, false)
        ghost(false)
    end
end)

return Watch
