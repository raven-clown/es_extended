local L = Config.Labels

local function text(v)
    if v == nil then
        return nil
    end
    return tostring(v):sub(1, 1000)
end

local function target(data)
    local id = tonumber(data.targetNetId or data.target)
    if id and GetPlayerName(id) then
        return id
    end
    local ids = data.targetIds or data.playerIds
    if type(ids) == "table" then
        for i = 1, #ids do
            if type(ids[i]) == "string" and ids[i]:find("^license:") then
                return { license = ids[i], name = text(data.targetName or data.playerName) }
            end
        end
    end
    return nil
end

local function write(event, title, data, message)
    Logs.write({
        category = "useractions",
        event = "txadmin_" .. event,
        title = title,
        message = message,
        target = target(data),
        fields = {
            { name = "Admin", value = text(data.author or data.revokedBy) or "-", inline = true },
            { name = "Action", value = text(data.actionId) or "-", inline = true },
            { name = "Expires", value = text(data.durationTranslated or data.expiration) or "-", inline = true },
        },
        data = data,
    })
end

local handlers = {
    playerWarned = function(d)
        write("warn", L.txWarn, d, text(d.reason))
    end,
    playerBanned = function(d)
        write("ban", L.txBan, d, text(d.reason))
    end,
    playerKicked = function(d)
        write("kick", L.txKick, d, text(d.reason or d.dropMessage))
    end,
    actionRevoked = function(d)
        write("revoke", L.txRevoke, d, ("%s %s: %s"):format(text(d.actionType) or "-", text(d.actionId) or "-", text(d.actionReason) or "-"))
    end,
    announcement = function(d)
        write("announce", L.txAnnounce, d, text(d.message))
    end,
    playerHealed = function(d)
        write("heal", L.txHeal, d, nil)
    end,
}

for name, fn in pairs(handlers) do
    AddEventHandler("txAdmin:events:" .. name, function(data)
        if type(source) == "number" and source > 0 then
            return
        end
        if type(data) == "table" then
            fn(data)
        end
    end)
end

local function drain()
    CreateThread(function()
        Store.drain()
    end)
end

AddEventHandler("txAdmin:events:serverShuttingDown", function()
    if type(source) == "number" and source > 0 then
        return
    end
    drain()
end)

AddEventHandler("txAdmin:events:scheduledRestart", function(data)
    if type(source) == "number" and source > 0 then
        return
    end
    if type(data) == "table" and tonumber(data.secondsRemaining) and tonumber(data.secondsRemaining) <= 60 then
        drain()
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() then
        Store.lastWrite()
        Items.lastWrite()
        Cars.lastWrite()
        Journal.close()
    end
end)
