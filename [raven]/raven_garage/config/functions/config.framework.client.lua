local ESX = exports.raven_core:getSharedObject()

function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded()
end

--@ { name, grade } of the character. job is what an event sent, when there is one
function Config.FrameworkJob(job)
    return job or ESX.GetPlayerData().job
end

--@ The nearest vehicle to coords and how far it is, or nil
function Config.FrameworkClosestVehicle(coords)
    local vehicle, distance = ESX.Game.GetClosestVehicle(coords)
    if not vehicle or vehicle == -1 then
        return nil
    end
    return vehicle, distance
end
