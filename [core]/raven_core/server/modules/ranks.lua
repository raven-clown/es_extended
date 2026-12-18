local settings = Config.Ranks or {}

if settings.Enabled == false then
    return
end

local list = settings.List or {}

local function entryOf(xPlayer, name)
    local ranks = xPlayer.metadata.ranks
    local entry = ranks and ranks[name]

    if not entry then
        return nil
    end

    if entry.expires and entry.expires <= os.time() then
        return nil, true
    end

    return entry
end

---@param xPlayer table
---@param name string
---@return number level 0 when the player does not hold the rank or it expired
---@return number? expires unix time, nil when permanent
function Core.GetRankLevel(xPlayer, name)
    local entry = entryOf(xPlayer, name)

    if not entry then
        return 0
    end

    return entry.level or 1, entry.expires
end

local function commit(xPlayer, name, level)
    xPlayer.setMeta("ranks", xPlayer.metadata.ranks)
    TriggerEvent("esx:rankChanged", xPlayer.source, name, level)
end

---@param playerId number
---@param name string
---@param level? number default 1, 0 removes the rank
---@param seconds? number lifetime, nil is permanent
---@param extend? boolean add the lifetime on top of the time left instead of replacing it
---@return boolean
function Core.SetRank(playerId, name, level, seconds, extend)
    local xPlayer = ESX.Players[playerId]

    level = math.floor(tonumber(level) or 1)

    if not xPlayer or type(name) ~= "string" or name == "" or (settings.Strict and not list[name]) then
        return false
    end

    local ranks = xPlayer.metadata.ranks or {}

    xPlayer.metadata.ranks = ranks

    if level <= 0 then
        if not ranks[name] then
            return false
        end

        ranks[name] = nil
        commit(xPlayer, name, 0)

        return true
    end

    if list[name] and list[name].max and level > list[name].max then
        level = list[name].max
    end

    local expires
    seconds = tonumber(seconds)

    if seconds and seconds > 0 then
        local current = extend and entryOf(xPlayer, name) or nil

        if not current or current.expires then
            expires = math.floor(((current and current.expires) or os.time()) + seconds)
        end
    end

    ranks[name] = { level = level, expires = expires }
    commit(xPlayer, name, level)

    return true
end

---@param playerId number
---@return table<string, { level: number, expires?: number }>
function Core.GetRanks(playerId)
    local xPlayer = ESX.Players[playerId]
    local result = {}

    for name in pairs(xPlayer and xPlayer.metadata.ranks or {}) do
        local level, expires = Core.GetRankLevel(xPlayer, name)

        if level > 0 then
            result[name] = { level = level, expires = expires }
        end
    end

    return result
end

Core.RegisterPlayerMethod("getRank", function(self, name)
    return Core.GetRankLevel(self, name)
end)

Core.RegisterPlayerMethod("hasRank", function(self, name, level)
    return Core.GetRankLevel(self, name) >= (level or 1)
end)

Core.RegisterPlayerMethod("getRanks", function(self)
    return Core.GetRanks(self.source)
end)

Core.RegisterPlayerMethod("setRank", function(self, name, level, seconds, extend)
    return Core.SetRank(self.source, name, level, seconds, extend)
end)

Core.RegisterPlayerMethod("removeRank", function(self, name)
    return Core.SetRank(self.source, name, 0)
end)

exports("getRank", function(playerId, name)
    local xPlayer = ESX.Players[playerId]

    if not xPlayer then
        return 0
    end

    return Core.GetRankLevel(xPlayer, name)
end)

exports("hasRank", function(playerId, name, level)
    local xPlayer = ESX.Players[playerId]

    return xPlayer ~= nil and Core.GetRankLevel(xPlayer, name) >= (level or 1)
end)

exports("getRanks", Core.GetRanks)
exports("setRank", Core.SetRank)
exports("removeRank", function(playerId, name)
    return Core.SetRank(playerId, name, 0)
end)
exports("meetsRequirement", function(playerId, require)
    local xPlayer = ESX.Players[playerId]

    if not xPlayer then
        return false, "unknown"
    end

    return Core.MeetsRequirement(xPlayer, require)
end)

for itemName, definition in pairs(settings.Items or {}) do
    ESX.RegisterUsableItem(itemName, function(playerId)
        local xPlayer = ESX.Players[playerId]

        if not xPlayer or not Core.Limit(playerId, "rankItem", 2, 1500) then
            return
        end

        if type(definition.rank) ~= "string" or (settings.Strict and not list[definition.rank]) then
            return ESX.Trace('error', ("Rank item ^5%s^1 points at an unknown rank"):format(itemName), true)
        end

        local level = definition.level or 1
        local current, expires = Core.GetRankLevel(xPlayer, definition.rank)

        if current > level and not definition.upgrade then
            return xPlayer.showNotification(TranslateCap("rank_item_lower"))
        end

        if current >= level and not expires then
            return xPlayer.showNotification(TranslateCap("rank_item_owned"))
        end

        if not xPlayer.removeInventoryItem(itemName, 1) then
            return
        end

        if not Core.SetRank(playerId, definition.rank, math.max(level, current), definition.days and definition.days * 86400 or nil, current >= level) then
            xPlayer.addInventoryItem(itemName, 1, "Refund of a failed rank item", true)

            return xPlayer.showNotification(TranslateCap("rank_command_failed"))
        end

        xPlayer.showNotification(TranslateCap("rank_item_used", (list[definition.rank] and list[definition.rank].label) or definition.rank))
    end)
end

CreateThread(function()
    local ids = {}

    while true do
        Wait(60000)

        local count = 0
        local now = os.time()

        for playerId in pairs(ESX.Players) do
            count = count + 1
            ids[count] = playerId
        end

        for i = count + 1, #ids do
            ids[i] = nil
        end

        for i = 1, count do
            local xPlayer = ESX.Players[ids[i]]
            local ranks = xPlayer and xPlayer.metadata.ranks

            if ranks then
                local expired

                for name, entry in pairs(ranks) do
                    if entry.expires and entry.expires <= now then
                        expired = expired or {}
                        expired[#expired + 1] = name
                    end
                end

                for j = 1, #(expired or {}) do
                    ranks[expired[j]] = nil
                    commit(xPlayer, expired[j], 0)
                end
            end

            if i % 200 == 0 then
                Wait(0)
            end
        end
    end
end)

if settings.Command then
    ESX.RegisterCommand(settings.Command, "admin", function(_, args, showError)
        local days = tonumber(args.days)

        if not Core.SetRank(args.playerId.source, args.rank, args.level, days and days * 86400 or nil) then
            showError(TranslateCap("rank_command_failed"))
        end
    end, true, {
        help = TranslateCap("command_setrank"),
        validate = false,
        arguments = {
            { name = "playerId", help = TranslateCap("commandgeneric_playerid"), type = "player" },
            { name = "rank", help = TranslateCap("command_setrank_rank"), type = "string" },
            { name = "level", help = TranslateCap("command_setrank_level"), type = "number" },
            { name = "days", help = TranslateCap("command_setrank_days"), type = "any" },
        },
    })
end
