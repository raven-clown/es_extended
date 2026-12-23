Config.Hooks = Config.Hooks or {}

--@ Writes down what staff changed with a command, playerId is 0 for the console. Change it to use your own log resource
function Config.Log(playerId, event, title, message, target)
    local category = Config.LogCategory
    if type(category) ~= "string" or category == "" or GetResourceState("raven_logs") ~= "started" then
        return
    end
    pcall(function()
        exports.raven_logs:log({
            category = category,
            event = "names:" .. event,
            title = title,
            message = message,
            actor = playerId > 0 and playerId or nil,
            target = target,
        })
    end)
end

--@ May this player use a command of Config.Commands. name is "server" or "hide", allowed is what its rule says.
--@ Example that asks for a permission of the server instead: return IsPlayerAceAllowed(playerId, "raven_playersname." .. name)
Config.Hooks.CanUse = function(playerId, name, allowed)
    return allowed
end

--@ Staff changed what the whole server sees. playerId is 0 for the console, mode is "everyone", "staff" or "off",
--@ part and on are set when only one part changed. The place to log it
Config.Hooks.OnMode = function(playerId, mode, part, on)
end

--@ A name was hidden or shown with the command. The place to log it
Config.Hooks.OnHide = function(playerId, target, hidden)
end
