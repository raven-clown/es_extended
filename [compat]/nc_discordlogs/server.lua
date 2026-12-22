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
            Console.warning("players", "%s (id %s) sent a log named %s from their game, it was ignored. Add it to ClientLogs in compat.lua to accept it", GetPlayerName(src), src, name)
        end
    end
end)

AddEventHandler("playerDropped", function()
    LogForward.forget(source)
end)

SetTimeout(0, LogForward.ready)
