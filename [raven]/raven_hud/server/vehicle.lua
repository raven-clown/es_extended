--@ Each press in the car panel, checked with what the server itself sees, and who wears a belt

local Setup = HudSetup
local features <const>, set <const> = Setup.features, Setup.set
local Rights <const>, Values <const>, ACTION <const> = HudRights, HudValues, HudRights.ACTION
local NAMES <const> = { "door", "window", "hood", "trunk", "seat", "engine", "hazard" }
local LAST_SEAT <const> = 15

--@ Longer than a player needs to arrive on the seat they got
local seats <const> = HudSeats.new(1500)
--@ What the server set on a vehicle, by the name of its state: { [bag] = { hudWindows, hudHazard } }
local truth = {}
--@ The vehicle somebody wears a belt in
local belted = {}

local function vehicleOf(playerId)
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and GetVehiclePedIsIn(ped, false) or 0
end

local function seatOf(ped, vehicle)
    for seat = -1, LAST_SEAT do
        if GetPedInVehicleSeat(vehicle, seat) == ped then
            return seat
        end
    end
end

local function refuse(playerId, why)
    --@ A press that came twice, they are where they wanted to be
    if why ~= "same" then
        Config.FrameworkNotify(playerId, why or "off", "error")
    end
end

local function bagOf(vehicle)
    return ("entity:%d"):format(NetworkGetNetworkIdFromEntity(vehicle))
end

local function apply(playerId, vehicle, action, index)
    if action == ACTION.window or action == ACTION.hazard then
        local state, bag = Entity(vehicle).state, bagOf(vehicle)
        local own = truth[bag]
        if not own then
            --@ From before a restart
            local mask = state.hudWindows
            own = { hudWindows = math.type(mask) == "integer" and mask & 15 or nil, hudHazard = state.hudHazard == true or nil }
            truth[bag] = own
        end
        local key = action == ACTION.window and "hudWindows" or "hudHazard"
        if action == ACTION.window then
            own.hudWindows = Values.flip(own.hudWindows or 0, index)
        else
            own.hudHazard = not own.hudHazard
        end
        return state:set(key, own[key], true)
    end
    local target = playerId
    if action ~= ACTION.seat and action ~= ACTION.engine then
        local owner = NetworkGetEntityOwner(vehicle)
        target = owner and owner > 0 and owner or playerId
    end
    TriggerClientEvent("raven_hud:do", target, NetworkGetNetworkIdFromEntity(vehicle), action, index)
end

--@ Nothing may change these states but this resource
local function guard(key)
    local waiting = {}
    AddStateBagChangeHandler(key, nil, function(bag, _, value)
        local own = truth[bag]
        if waiting[bag] or value == (own and own[key]) then
            return
        end
        waiting[bag] = true
        SetTimeout(0, function()
            waiting[bag] = nil
            local vehicle = GetEntityFromStateBagName(bag)
            if vehicle ~= 0 and DoesEntityExist(vehicle) then
                Entity(vehicle).state:set(key, truth[bag] and truth[bag][key], true)
            end
        end)
    end)
end

if features.panel then
    if features.panel.windows then
        guard("hudWindows")
    end
    if features.panel.hazard then
        guard("hudHazard")
    end
    AddEventHandler("entityRemoved", function(entity)
        if next(truth) and GetEntityType(entity) == 2 then
            truth[bagOf(entity)] = nil
        end
    end)

    Config.FrameworkEvent("raven_hud:use", false, function(playerId, action, index)
        if not Rights.known(action, index) then
            return Config.FrameworkFlag(playerId, ("asked for %s %s in the car panel"):format(tostring(action), tostring(index)))
        elseif not features.panel[Rights.FEATURE[action]] then
            return refuse(playerId, "off")
        end
        local ped, vehicle = GetPlayerPed(playerId), vehicleOf(playerId)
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
            return refuse(playerId, why)
        end
        apply(playerId, vehicle, action, index)
        RavenHooks.run("Used", playerId, vehicle, NAMES[action], index)
    end)
end

if features.belt then
    local function release(playerId)
        if playerId and belted[playerId] then
            belted[playerId] = nil
            RavenHooks.run("Belted", playerId, false)
        end
    end
    --@ Also from who is dead: they are pulled out of the vehicle, and the belt opens
    Config.FrameworkEvent("raven_hud:belt", true, function(playerId, on)
        if on ~= true then
            return release(playerId)
        end
        local vehicle = vehicleOf(playerId)
        if vehicle == 0 or belted[playerId] == vehicle or RavenHooks.blocks("IsDown", playerId) then
            return
        end
        release(playerId)
        belted[playerId] = vehicle
        RavenHooks.run("Belted", playerId, true)
    end)
    AddEventHandler(Config.EventRoute.playerLogout, function(playerId)
        release(tonumber(playerId))
    end)
    AddEventHandler("playerDropped", function()
        belted[tonumber(source)] = nil
    end)
end

--@ What the game of the player said, and that they still sit in the same vehicle. Good for a look, not for a rule that costs money
---@param playerId integer
---@return boolean
exports("isBelted", function(playerId)
    playerId = tonumber(playerId)
    return playerId ~= nil and belted[playerId] ~= nil and belted[playerId] == vehicleOf(playerId)
end)
