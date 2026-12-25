--@ features.rot: since when players are down, and which carriers an old body harms. The client of the carrier lowers the health, a server can not

HoldRot = {}

local Rot = HoldRot
local options <const> = HoldSetup.features.rot
local died = {}

function Rot.forget(playerId)
    died[playerId] = nil
end

--@ Tells the carrier when it begins and when it ends
function Rot.look(hold, now)
    if not options then
        return
    end
    local harms = false
    if hold.dead then
        --@ Nobody told when they died, so it counts from now
        died[hold.target] = died[hold.target] or now
        harms = now - died[hold.target] >= options.after * 1000 and not HoldPeople.official(Config.FrameworkPerson(hold.carrier))
    end
    if harms ~= (hold.rots == true) then
        hold.rots = harms
        TriggerClientEvent("raven_hold:rot", hold.carrier, harms)
    end
end

if not options then
    return
end

--@ How long the server may need to see that somebody who says so is really down
local BELIEVE <const> = 3000

RegisterNetEvent(Config.EventRoute.playerDeath, function()
    local playerId = tonumber(source)
    if not playerId or playerId <= 0 then
        return
    end
    local at = GetGameTimer()
    died[playerId] = at
    SetTimeout(BELIEVE, function()
        if died[playerId] == at and not RavenHooks.blocks("IsDead", playerId) then
            died[playerId] = nil
        end
    end)
end)

AddStateBagChangeHandler(Config.DeadState.name, nil, function(bagName, _, value)
    local playerId = GetPlayerFromStateBagName(bagName)
    if playerId and playerId ~= 0 and GetResourceState(Config.DeadState.resource) == "started" then
        died[playerId] = value == true and GetGameTimer() or nil
    end
end)
