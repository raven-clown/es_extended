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
    local updates = Core.RunMigrations()

    if updates > 0 then
        Console.loaded(updates, "database updates")
    end

    Console.loaded(ESX.RefreshItems(), "items")
    ESX.RefreshJobs()
    Console.loaded(ESX.Table.SizeOf(ESX.Jobs), "jobs")
    Console.loaded(#Config.Weapons, "weapons")

    Core.DatabaseConnected = true
    TriggerEvent("esx:ready")

    StartDBSync()
end)

exports("isReady", function()
    return Core.DatabaseConnected == true
end)
