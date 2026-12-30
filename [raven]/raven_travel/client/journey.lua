TravelJourney = {}

--@ What the player sees of a journey: the countdown, a dark screen while the server moves them, and the new place once it is loaded.
--@ The server counts and moves on its own, nothing here decides anything

local Journey, Window, Wire = TravelJourney, TravelWindow, TravelWire
local book <const> = Window.book
local L <const> = Config.Locale

local FADE_MS <const> = 250
--@ The server gives up a little earlier
local MOVE_MS <const> = 12000
local LOAD_MS <const> = 4000
local NEAR <const> = 25.0

local going, riding, moving, held = nil, false, false, nil

local function release()
    if held and DoesEntityExist(held) then
        FreezeEntityPosition(held, false)
    end
    held = nil
end

local function bright()
    release()
    moving = false
    DoScreenFadeIn(400)
end

---@return string|nil the name of the destination
function Journey.of()
    return going and going.name or nil
end

---@return boolean true while the player can still stop it
function Journey.counts()
    return going ~= nil and not moving and not riding
end

---@param index integer
---@param seconds integer
---@param rider boolean|nil They only sit in the vehicle and can not stop it, they have to get out
function Journey.start(index, seconds, rider)
    local place = book.list[index]
    if not place then
        return
    end
    going, riding = place, rider == true
    Window.close()
    if seconds > 0 then
        local key = not riding and type(Config.Stop) == "table" and Config.Stop.key or ""
        Window.send("trip", { locale = L.ui, look = Window.look(), label = place.label, seconds = seconds, key = key ~= "" and key or nil })
    end
    RavenHooks.run("Leaving", place.name, seconds)
end

--@ It is over before they left, or the server could not move them
function Journey.over()
    going = nil
    Window.send("trip_over")
    if moving then
        bright()
    end
end

---@param index integer
---@param spot integer which of the landing places
---@param role integer of TravelWire
function Journey.leave(index, spot, role)
    local place = book.list[index]
    local to = place and (role == Wire.FOOT and place.to or place.cars)[spot]
    if not to or moving then
        return
    end
    going, moving = place, true
    Window.send("trip_over")
    DoScreenFadeOut(FADE_MS)
    Wait(FADE_MS)
    if not moving then
        return DoScreenFadeIn(400)
    end
    local ped = PlayerPedId()
    if role == Wire.DRIVER then
        held = GetVehiclePedIsIn(ped, false)
    elseif role == Wire.FOOT then
        held = ped
    end
    if held then
        FreezeEntityPosition(held, true)
    end
    local target = vector3(to.x, to.y, to.z)
    local limit = GetGameTimer() + MOVE_MS
    while moving and #(GetEntityCoords(ped) - target) > NEAR and GetGameTimer() < limit do
        RequestCollisionAtCoord(to.x, to.y, to.z)
        Wait(50)
    end
    limit = GetGameTimer() + LOAD_MS
    while moving and not HasCollisionLoadedAroundEntity(ped) and GetGameTimer() < limit do
        RequestCollisionAtCoord(to.x, to.y, to.z)
        Wait(50)
    end
    if moving then
        SetGameplayCamRelativeHeading(0.0)
        bright()
    end
end

function Journey.there(index)
    local place = book.list[index]
    going = nil
    if place then
        Config.Hooks.Notify(L.arrived:format(place.label), "success", "arrived")
        RavenHooks.run("Arrived", place.name)
    end
end

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() and moving then
        release()
        DoScreenFadeIn(0)
    end
end)

return Journey
