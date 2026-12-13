RegisterNetEvent("raven_logs:ping", function(nonce, provider)
    TriggerServerEvent("raven_logs:pong", nonce, provider and GetResourceState(provider) or nil)
end)
