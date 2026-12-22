LogForward.wants(ServerLogsConvert.setup(CONFIG))

local mode = ServerLogsConvert.unsupported(CONFIG)
if mode then
    Console.warning("config", "the mode %s is not supported, logs go to raven_logs", mode)
end

local function send(data)
    return LogForward.send(ServerLogsConvert.input(data, CONFIG, GetInvokingResource()), Compat.Hold)
end

exports("insertData", send)

for _, event in ipairs(ServerLogsConvert.events(CONFIG)) do
    AddEventHandler(event, function(first, ...)
        local from = source
        if type(from) == "number" and from > 0 then
            return
        end
        send(type(first) == "table" and first or ServerLogsConvert.legacy(first, ...))
    end)
end

RegisterNetEvent("azael_dc-serverlogs:client", function(data)
    local src = source
    if type(src) ~= "number" or src <= 0 then
        return
    end
    if not LogForward.allow(src, Compat.ClientPerMinute or 20, os.time()) then
        return
    end
    local log, blocked = ServerLogsConvert.client(data, CONFIG, Compat, src)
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
