Config.Hooks = Config.Hooks or {}

--@ Runs before the server sends a message. target is a player id, a list of ids or -1 for everyone.
--@ options is what the script passed, change its fields to change the message. Return false to leave it out.
--@ A template comes as { template = "name", values = { ... } }, its fields can not be changed here
Config.Hooks.WillSend = function(target, options)
    return true
end

Config.Hooks.OnSent = function(target, options)
end
