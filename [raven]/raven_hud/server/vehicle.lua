--@ Each press in the car panel, checked with what the server itself sees, and who wears a belt

local Setup = HudSetup
local features <const>, set <const> = Setup.features, Setup.set
local Rights <const>, Values <const>, ACTION <const> = HudRights, HudValues, HudRights.ACTION
local NAMES <const> = { "door", "window", "hood", "trunk", "seat", "engine", "hazard" }
local LAST_SEAT <const> = 15

--@ Longer than a player needs to arrive on the seat they got
local seats <const> = HudSeats.new(1500)
local belted = {}

local function seatOf(ped, vehicle)
    for seat = -1, LAST_SEAT do
        if GetPedInVehicleSeat(vehicle, seat) == ped then
            return seat
        end
    end
end

local function refuse(playerId, why)
    Config.FrameworkNotify(playerId, why or "off", "error")
end

local function apply(playerId, vehicle, action, index)
    local state = Entity(vehicle).state
    if action == ACTION.window then
        local mask = math.type(state.hudWindows) == "integer" and state.hudWindows & 15 or 0
        return state:set("hudWindows", Values.flip(mask, index), true)
    elseif action == ACTION.hazard then
        return state:set("hudHazard", state.hudHazard ~= true, true)
    end
    local target = playerId
    if action ~= ACTION.seat and action ~= ACTION.engine then
        local owner = NetworkGetEntityOwner(vehicle)
        target = owner and owner > 0 and owner or playerId
    end
    TriggerClientEvent("raven_hud:do", target, NetworkGetNetworkIdFromEntity(vehicle), action, index)
end

if features.panel then
    Config.FrameworkEvent("raven_hud:use", function(playerId, action, index)
        if not Rights.known(action, index) then
            return Config.FrameworkFlag(playerId, ("asked for %s %s in the car panel"):format(tostring(action), tostring(index)))
        elseif not features.panel[Rights.FEATURE[action]] then
            return refuse(playerId, "off")
        end
        local ped = GetPlayerPed(playerId)
        local vehicle = ped ~= 0 and GetVehiclePedIsIn(ped, false) or 0
        if vehicle == 0 then
            return refuse(playerId, "no_vehicle")
        end
        local ok, why = Rights.may(action, index, {
            seat = seatOf(ped, vehicle), speed = Values.speed(GetEntitySpeed(vehicle), set.units),
            down = RavenHooks.blocks("IsDown", playerId), cuffed = RavenHooks.blocks("IsCuffed", playerId),
            taken = action == ACTION.seat and GetPedInVehicleSeat(vehicle, index) ~= 0,
        }, set.panel)
        if ok then
            ok, why = RavenHooks.allow("WillUse", playerId, vehicle, NAMES[action], index)
        end
        if ok and action == ACTION.seat and not seats.take(vehicle, index, playerId, GetGameTimer()) then
            ok, why = false, "taken"
        end
        if not ok then
            return refuse(playerId, why == "outside" and "no_vehicle" or why)
        end
        apply(playerId, vehicle, action, index)
        RavenHooks.run("Used", playerId, vehicle, NAMES[action], index)
    end)
end

local function inVehicle(playerId)
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and GetVehiclePedIsIn(ped, false) ~= 0
end

if features.belt then
    Config.FrameworkEvent("raven_hud:belt", function(playerId, on)
        on = on == true
        if (belted[playerId] == true) == on or on and not inVehicle(playerId) then
            return
        end
        belted[playerId] = on or nil
        RavenHooks.run("Belted", playerId, on)
    end)
    AddEventHandler("playerDropped", function()
        belted[tonumber(source)] = nil
    end)
end

--@ What the game of the player said, and that they still sit in a vehicle. Good for a look, not for a rule that costs money
---@param playerId integer
---@return boolean
exports("isBelted", function(playerId)
    playerId = tonumber(playerId)
    return playerId ~= nil and belted[playerId] == true and inVehicle(playerId)
end)
