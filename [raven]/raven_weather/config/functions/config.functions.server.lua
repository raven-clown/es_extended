--@ Records an admin change. src is 0 for the server console. Change it to use your own log resource
function Config.Log(src, event, message)
    if GetResourceState("raven_logs") ~= "started" then
        print(("[raven_weather] %s: %s"):format(src > 0 and GetPlayerName(src) or "console", message))
        return
    end
    pcall(function()
        exports.raven_logs:log({
            category = Config.LogCategory,
            event = "weather:" .. event,
            title = "World",
            message = message,
            actor = src > 0 and src or nil,
        })
    end)
end
