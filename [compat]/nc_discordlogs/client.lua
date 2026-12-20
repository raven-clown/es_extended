local KEEP <const> = { "webhook", "title", "message", "description", "color", "screenshot", "fields" }

exports("Discord", function(options)
    if type(options) ~= "table" then
        return
    end
    local out = {}
    for i = 1, #KEEP do
        out[KEEP[i]] = options[KEEP[i]]
    end
    TriggerServerEvent("nc_discordlogs:log", out)
end)
