local disabledFunctions <const> = Config.Functions.Server or {}

Core.LoadFunctionFolder('server/functions', function(name, fn)
    if disabledFunctions[name] ~= false then
        ESX[name] = fn
    end
end)

ESX.RefreshAccounts()

local function StartDBSync()
    CreateThread(function()
        local interval <const> = (Config.SaveInterval or 10) * 60 * 1000
        while true do
            Wait(interval)
            Core.SavePlayers()
        end
    end)
end

MySQL.ready(function()
    Core.RunMigrations()

    ESX.RefreshItems()
    ESX.RefreshJobs()

    Core.DatabaseConnected = true
    TriggerEvent("esx:ready")

    ESX.Trace('info', ("^5es_extended %s^0 initialized!"):format(GetResourceMetadata(GetCurrentResourceName(), "version", 0)), true)
    StartDBSync()
end)

exports("isReady", function()
    return Core.DatabaseConnected == true
end)
