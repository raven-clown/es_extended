LogForward.wants(NcConvert.setup(Config))

exports("Discord", function(options)
    return LogForward.send(NcConvert.input(options, Config, GetInvokingResource()), Compat.Hold)
end)

RegisterNetEvent("nc_discordlogs:log", function(options)
    local src = source
    if type(src) ~= "number" or src <= 0 then
        return
    end
    if not LogForward.allow(src, Compat.ClientPerMinute or 20, os.time()) then
        return
    end
    local log, blocked = NcConvert.client(options, Config, Compat, src)
    if log then
        LogForward.send(log, Compat.Hold)
    elseif blocked then
        local name = LogForward.unlisted(src, blocked)
        if name then
            print(("^3[nc_discordlogs] ignored a log from a player's game named '%s'. Add it to ClientLogs in compat.lua to accept it^7"):format(name))
        end
    end
end)

AddEventHandler("playerDropped", function()
    LogForward.forget(source)
end)

SetTimeout(0, LogForward.ready)
