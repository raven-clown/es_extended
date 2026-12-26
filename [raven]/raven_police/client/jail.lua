PoliceJailClient = {}

--@ The own time in jail on the screen. The server counts it and moves the player, this only shows it

local Jail, Me, Screen, Wire = PoliceJailClient, PoliceMe, PoliceScreen, PoliceWire

local features <const>, places <const> = Me.book.features, Me.book.settings.places
--@ ms the ground is waited for, and how long the picture takes to go and to come back
local GROUND_MS <const>, OUT_MS <const>, IN_MS <const> = 6000, 150, 500
local PAUSE_MS <const> = 500

--@ GetGameTimer when the time is over, nil for who is free
local ends = nil
local landing = 0

---@return boolean
function Jail.is()
    return ends ~= nil
end

---@return integer seconds, 0 for who is free
function Jail.left()
    return ends and math.max(0, math.ceil((ends - GetGameTimer()) / 1000)) or 0
end

--@ The card goes away behind the map and the settings of the game. Only runs in jail
local function hide()
    CreateThread(function()
        local paused = false
        while ends do
            local pause = IsPauseMenuActive() and true or false
            if pause ~= paused then
                paused = pause
                Screen.send("jailHidden", paused)
            end
            Wait(PAUSE_MS)
        end
        if paused then
            Screen.send("jailHidden", false)
        end
    end)
end

---@param now table|nil { place, left, total, charges }
function Jail.set(now)
    local before = ends ~= nil
    if not now and not before then
        return
    end
    ends = now and GetGameTimer() + now.left * 1000 or nil
    if features.jail and features.jail.card then
        Screen.send("jail", now and { place = places[now.place] and places[now.place].label or tostring(now.place), left = now.left, total = now.total, charges = now.charges } or false)
    end
    if ends and not before and features.jail and features.jail.card then
        hide()
    end
    if before ~= (ends ~= nil) then
        TriggerEvent("raven_police:prisoner", ends ~= nil)
        RavenHooks.run("OnJailed", ends ~= nil)
    end
end

RegisterNetEvent("raven_police:jail", function(row)
    Jail.set(row and Wire.jail.unpack(row) or nil)
end)

--@ The server put the player somewhere else. They stand still until the ground is there
RegisterNetEvent("raven_police:moved", function(x, y, z, w)
    landing = landing + 1
    local mine, ped = landing, PlayerPedId()
    DoScreenFadeOut(OUT_MS)
    Wait(OUT_MS)
    if IsPedInAnyVehicle(ped, false) then
        ClearPedTasksImmediately(ped)
    end
    FreezeEntityPosition(ped, true)
    SetEntityCoordsNoOffset(ped, x, y, z + 0.5, false, false, false)
    SetEntityHeading(ped, w)
    local limit = GetGameTimer() + GROUND_MS
    while mine == landing and not HasCollisionLoadedAroundEntity(ped) and GetGameTimer() < limit do
        RequestCollisionAtCoord(x, y, z)
        Wait(50)
    end
    if mine == landing then
        FreezeEntityPosition(PlayerPedId(), false)
        DoScreenFadeIn(IN_MS)
        landing = 0
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() and landing > 0 then
        FreezeEntityPosition(PlayerPedId(), false)
        DoScreenFadeIn(0)
    end
end)

return Jail
