return function()
    while not Core.JobsLoaded do
        Citizen.Wait(200)
    end

    return ESX.Jobs
end