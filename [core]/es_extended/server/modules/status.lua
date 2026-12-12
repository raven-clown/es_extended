local settings = Config.Status or {}
local commands = settings.Commands or {}

---@param playerId number
---@return { playtime: number, session: number, lastLogin: number, previousLogin?: number, firstLogin: number, logins: number }?
function Core.GetPlayerStats(playerId)
    local xPlayer = ESX.Players[playerId]

    if not xPlayer then
        return nil
    end

    local metadata = xPlayer.metadata

    return {
        playtime = xPlayer.getPlayTime(),
        session = GetPlayerTimeOnline(playerId),
        lastLogin = metadata.lastLogin,
        previousLogin = metadata.previousLogin,
        firstLogin = metadata.firstLogin,
        logins = metadata.logins or 1,
    }
end

Core.RegisterPlayerMethod("getStats", function(self)
    return Core.GetPlayerStats(self.source)
end)

Core.RegisterPlayerMethod("getLastLogin", function(self)
    return self.metadata.previousLogin
end)

exports("getPlayerStats", Core.GetPlayerStats)

exports("getOfflinePlayerStats", function(identifier, cb)
    MySQL.scalar("SELECT metadata FROM users WHERE identifier = ?", { identifier }, function(raw)
        local ok, metadata = pcall(json.decode, raw or "")

        if not ok or type(metadata) ~= "table" then
            return cb(nil)
        end

        cb({
            playtime = metadata.lastPlaytime or 0,
            lastLogin = metadata.lastLogin,
            lastSeen = metadata.lastSeen,
            firstLogin = metadata.firstLogin,
            logins = metadata.logins or 0,
        })
    end)
end)

if commands.playtime then
    ESX.RegisterCommand(commands.playtime, "user", function(xPlayer)
        if not xPlayer or not Core.Limit(xPlayer.source, "playtime", 1, 3000) then
            return
        end

        local stats = Core.GetPlayerStats(xPlayer.source)
        local minutes = math.floor(stats.playtime / 60)

        xPlayer.showNotification(TranslateCap("playtime_info", math.floor(minutes / 60), minutes % 60,
            stats.previousLogin and os.date("%Y-%m-%d %H:%M", stats.previousLogin) or "-", stats.logins))
    end, false, { help = TranslateCap("command_playtime") })
end

if not ESX.Status.Enabled then
    return
end

local list <const> = settings.List
local names <const> = ESX.Status.Names
local interval <const> = ESX.Status.Interval
local values = {}
local dead = {}

---@param xPlayer table
function Core.InitPlayerStatus(xPlayer)
    local current = ESX.Status.Defaults(xPlayer.metadata.status)

    values[xPlayer.source] = current
    dead[xPlayer.source] = nil
    xPlayer.metadata.status = current
end

local function push(playerId, name)
    local current = values[playerId]

    TriggerClientEvent("esx:status:set", playerId, name and { [name] = current[name] } or current)
    TriggerEvent("esx:statusChanged", playerId, name, name and current[name] or nil)
end

---@param playerId number
---@param name string
---@return number? value
---@return number? percent
function Core.GetStatus(playerId, name)
    local current = values[playerId]

    if not current or not current[name] then
        return nil
    end

    return current[name], ESX.Status.Percent(name, current[name])
end

---@param playerId number
---@return table<string, number>?
function Core.GetStatuses(playerId)
    local current = values[playerId]

    if not current then
        return nil
    end

    local copy = {}

    for i = 1, #names do
        copy[names[i]] = current[names[i]]
    end

    return copy
end

---@param playerId number
---@param name string
---@param value number
---@return boolean
function Core.SetStatus(playerId, name, value)
    local current = values[playerId]

    value = tonumber(value)

    if not current or not list[name] or not value or value ~= value then
        return false
    end

    current[name] = math.max(0, math.min(list[name].max, value))
    push(playerId, name)

    return true
end

---@param playerId number
---@param name string
---@param amount number negative values lower the status
---@return boolean
function Core.AddStatus(playerId, name, amount)
    local current = values[playerId]

    amount = tonumber(amount)

    if not current or not current[name] or not amount then
        return false
    end

    return Core.SetStatus(playerId, name, current[name] + amount)
end

---@param playerId number
---@param name? string|string[] one status, a list, or nil / 'all' for every status
---@return boolean
function Core.ClearStatus(playerId, name)
    local current = values[playerId]

    if not current then
        return false
    end

    local targets = (name == nil or name == "all") and names or (type(name) == "table" and name or { name })

    for i = 1, #targets do
        if list[targets[i]] then
            current[targets[i]] = list[targets[i]].default
        end
    end

    push(playerId)

    return true
end

Core.RegisterPlayerMethod("getStatus", function(self, name)
    return Core.GetStatus(self.source, name)
end)

Core.RegisterPlayerMethod("getStatuses", function(self)
    return Core.GetStatuses(self.source)
end)

Core.RegisterPlayerMethod("setStatus", function(self, name, value)
    return Core.SetStatus(self.source, name, value)
end)

Core.RegisterPlayerMethod("addStatus", function(self, name, amount)
    return Core.AddStatus(self.source, name, amount)
end)

Core.RegisterPlayerMethod("removeStatus", function(self, name, amount)
    return Core.AddStatus(self.source, name, -(tonumber(amount) or 0))
end)

Core.RegisterPlayerMethod("clearStatus", function(self, name)
    return Core.ClearStatus(self.source, name)
end)

exports("getStatus", Core.GetStatus)
exports("getStatuses", Core.GetStatuses)
exports("setStatus", Core.SetStatus)
exports("addStatus", Core.AddStatus)
exports("removeStatus", function(playerId, name, amount)
    return Core.AddStatus(playerId, name, -(tonumber(amount) or 0))
end)
exports("clearStatus", Core.ClearStatus)

local function legacyEntry(playerId, name)
    local value, percent = Core.GetStatus(playerId, name)

    if not value then
        return nil
    end

    return { name = name, val = math.floor(percent * 10000), percent = percent }
end

AddEventHandler("esx_status:getStatus", function(playerId, name, cb)
    if type(source) ~= "number" and cb then
        cb(legacyEntry(playerId, name))
    end
end)

if settings.LegacyClientEvents then
    RegisterNetEvent("esx:status:legacy", function(operation, name, amount)
        local playerId = source

        amount = tonumber(amount)

        if not values[playerId] or not list[name] or not amount or not Core.Limit(playerId, "statusLegacy", 6, 1000) then
            return
        end

        amount = amount / 1000000 * list[name].max

        if operation == "set" then
            Core.SetStatus(playerId, name, amount)
        elseif operation == "add" then
            Core.AddStatus(playerId, name, amount)
        elseif operation == "remove" then
            Core.AddStatus(playerId, name, -amount)
        end
    end)
end

for itemName, item in pairs(settings.Items or {}) do
    ESX.RegisterUsableItem(itemName, function(playerId)
        local xPlayer = ESX.Players[playerId]
        local current = values[playerId]

        if not xPlayer or not current or not Core.Limit(playerId, "statusItem", 2, 1500) then
            return
        end

        if item.require and not Core.MeetsRequirement(xPlayer, item.require) then
            return xPlayer.showNotification(TranslateCap("status_item_denied"))
        end

        if item.needs and not (current[item.needs.status] and ESX.Status.Matches(item.needs, current[item.needs.status])) then
            return xPlayer.showNotification(TranslateCap("status_item_unneeded"))
        end

        if item.consume ~= false and not xPlayer.removeInventoryItem(itemName, 1) then
            return
        end

        for name, amount in pairs(item.add or {}) do
            if list[name] then
                current[name] = math.max(0, math.min(list[name].max, current[name] + amount))
            end
        end

        for name, value in pairs(item.set or {}) do
            if list[name] then
                current[name] = math.max(0, math.min(list[name].max, value))
            end
        end

        if item.clear then
            local targets = item.clear == "all" and names or (type(item.clear) == "table" and item.clear or { item.clear })

            for i = 1, #targets do
                if list[targets[i]] then
                    current[targets[i]] = list[targets[i]].default
                end
            end
        end

        push(playerId)
        TriggerClientEvent("esx:status:used", playerId, itemName)
    end)
end

local deadHealth <const> = (Config.AntiCheat and Config.AntiCheat.Movement and Config.AntiCheat.Movement.DeadHealth) or 0

local function isDead(playerId)
    local ped = GetPlayerPed(playerId)

    if ped == 0 then
        return dead[playerId] == true
    end

    if GetEntityHealth(ped) <= deadHealth then
        dead[playerId] = true
        return true
    end

    if dead[playerId] then
        dead[playerId] = nil

        if settings.ResetOnDeath ~= false then
            Core.ClearStatus(playerId)
        end
    end

    return false
end

if settings.ResetOnDeath ~= false then
    CreateThread(function()
        local ids = {}

        while true do
            Wait((settings.DeathCheckInterval or 5) * 1000)

            local count = 0

            for playerId in pairs(values) do
                count = count + 1
                ids[count] = playerId
            end

            for i = count + 1, #ids do
                ids[i] = nil
            end

            for i = 1, count do
                if values[ids[i]] and ESX.Players[ids[i]] then
                    isDead(ids[i])
                end

                if i % 200 == 0 then
                    Wait(0)
                end
            end
        end
    end)
end

CreateThread(function()
    local ids = {}
    local resyncEvery <const> = math.max(1, math.floor((settings.ResyncMinutes or 5) * 60 / interval))
    local round = 0

    while true do
        Wait(interval * 1000)

        round = round + 1

        local count = 0

        for playerId in pairs(values) do
            count = count + 1
            ids[count] = playerId
        end

        for i = count + 1, #ids do
            ids[i] = nil
        end

        for i = 1, count do
            local playerId = ids[i]
            local current = values[playerId]

            if current and ESX.Players[playerId] and not isDead(playerId) then
                ESX.Status.Step(current, interval)

                if (round + playerId) % resyncEvery == 0 then
                    TriggerClientEvent("esx:status:set", playerId, current)
                end
            end

            if i % 200 == 0 then
                Wait(0)
            end
        end
    end
end)

AddEventHandler("playerDropped", function()
    values[source] = nil
    dead[source] = nil
end)

if commands.set then
    ESX.RegisterCommand(commands.set, "admin", function(_, args, showError)
        if not Core.SetStatus(args.playerId.source, args.status, args.value) then
            showError(TranslateCap("status_command_failed"))
        end
    end, true, {
        help = TranslateCap("command_setstatus"),
        validate = true,
        arguments = {
            { name = "playerId", help = TranslateCap("commandgeneric_playerid"), type = "player" },
            { name = "status", help = TranslateCap("command_setstatus_name"), type = "string" },
            { name = "value", help = TranslateCap("command_setstatus_value"), type = "number" },
        },
    })
end

if commands.heal then
    ESX.RegisterCommand(commands.heal, "admin", function(xPlayer, args)
        local target = args.playerId and ESX.Players[tonumber(args.playerId)] or xPlayer

        if target then
            Core.ClearStatus(target.source)
        end
    end, true, {
        help = TranslateCap("command_healstatus"),
        arguments = {
            { name = "playerId", help = TranslateCap("commandgeneric_playerid"), type = "any" },
        },
    })
end
