local EVENTS <const> = { "azael_discordlogs:sendToDiscord", "azael_dc-serverlogs:sendToDiscord", "azael_dc-serverlogs:insertData" }
local general = CONFIG.General or {}
local warned, warnings = {}, 0

LogForward.wants(ServerLogsConvert.setup(CONFIG))

if general.Option and general.Option.Type == "CUS" then
    print("^3[azael_dc-serverlogs] the custom API mode is not supported, logs go to raven_logs^7")
end

local function send(data)
    return LogForward.send(ServerLogsConvert.input(data, CONFIG, GetInvokingResource()), Compat.Hold)
end

exports("insertData", send)

if not general.EventHandler or general.EventHandler.Enable ~= false then
    for i = 1, #EVENTS do
        AddEventHandler(EVENTS[i], function(first, ...)
            local from = source
            if type(from) == "number" and from > 0 then
                return
            end
            send(type(first) == "table" and first or ServerLogsConvert.legacy(first, ...))
        end)
    end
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
    elseif blocked and not warned[blocked] and warnings < 20 then
        warned[blocked] = true
        warnings = warnings + 1
        print(("^3[azael_dc-serverlogs] ignored a log from a player's game for '%s'. Add it to ClientLogs in compat.lua to accept it^7"):format((blocked:gsub("%^%d", ""):sub(1, 64))))
    end
end)

AddEventHandler("playerDropped", function()
    LogForward.forget(source)
end)

SetTimeout(0, LogForward.ready)
