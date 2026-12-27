--@ Records an admin change. src is 0 for the server console. Change it to use your own log resource
---@param src integer the server id of the staff member, 0 for the console
---@param event string what was changed: "weather", "time" and so on
---@param message string the change in words
function Config.Log(src, event, message)
    if src > 0 then
        Console.staff("weather", "%s (id %d) set %s", GetPlayerName(src), src, message)
    end
    if GetResourceState("raven_logs") ~= "started" then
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
