ESX = ESX or {}

ESX.Players = {}
ESX.Jobs = {}
ESX.Items = {}
ESX.AccountsIndex = {}

Core = {}
Core.playersByIdentifier = {}
Core.playersByDiscord = {}
Core.playersByJob = {}
Core.loadingPlayers = {}
Core.RegisteredCommands = {}
Core.CommandSuggestions = {}
Core.PlayerFunctionOverrides = {}
Core.UsableItemsCallbacks = {}
Core.ClientCallbacks = {}
Core.JobsPlayerCount = {}
Core.JobsLoaded = false
Core.DatabaseConnected = false

---@type table<string, CVehicleData>
Core.vehicles = {}
Core.vehicleTypesByModel = {}

GlobalState.playerCount = 0

---@param folder string path relative to the resource root
---@param onLoad fun(name: string, value: any)
function Core.LoadFunctionFolder(folder, onLoad)
    local resourceName <const> = GetCurrentResourceName()
    local directory = io.readdir(("%s/%s"):format(GetResourcePath(resourceName), folder))

    if not directory then
        return ESX.Trace('error', ('Could not read folder "^5%s^7"'):format(folder), true)
    end

    local names = {}
    for fileName in directory:lines() do
        local name = fileName:match("^([^%.]+)%.lua$")
        if name then
            names[#names + 1] = name
        end
    end
    directory:close()
    table.sort(names)

    for i = 1, #names do
        local name = names[i]
        local path = ("%s/%s.lua"):format(folder, name)
        local chunk, err = load(LoadResourceFile(resourceName, path), ("@@%s/%s"):format(resourceName, path))

        if chunk then
            onLoad(name, chunk())
        else
            ESX.Trace('error', ('Failed to load "^5%s^7": %s'):format(path, err), true)
        end
    end
end

---@param jobName string
---@param xPlayer table
function Core.AddPlayerToJob(jobName, xPlayer)
    local players = Core.playersByJob[jobName]
    if not players then
        players = {}
        Core.playersByJob[jobName] = players
    end

    if not players[xPlayer.source] then
        players[xPlayer.source] = xPlayer
        Core.JobsPlayerCount[jobName] = (Core.JobsPlayerCount[jobName] or 0) + 1
        GlobalState[("%s:count"):format(jobName)] = Core.JobsPlayerCount[jobName]
    end
end

---@param jobName string
---@param xPlayer table
function Core.RemovePlayerFromJob(jobName, xPlayer)
    local players = Core.playersByJob[jobName]
    if not players or players[xPlayer.source] ~= xPlayer then
        return
    end

    players[xPlayer.source] = nil
    Core.JobsPlayerCount[jobName] = math.max((Core.JobsPlayerCount[jobName] or 1) - 1, 0)
    GlobalState[("%s:count"):format(jobName)] = Core.JobsPlayerCount[jobName]
end

---@param xPlayer table?
---@param filter? string|string[] only these fields are returned, which keeps cross-resource calls small
---@return table?
function Core.FilterPlayer(xPlayer, filter)
    if not xPlayer or not filter then
        return xPlayer
    end

    if type(filter) ~= "table" then
        return { [filter] = xPlayer[filter] }
    end

    local filtered = {}
    for i = 1, #filter do
        local key = filter[i]
        filtered[key] = xPlayer[key]
    end

    return filtered
end

---@param playerId number
---@return boolean
function Core.IsPlayerAdmin(playerId)
    if playerId == 0 then
        return true
    end

    local xPlayer = ESX.Players[playerId]
    if xPlayer and (Config.AdminGroups or { admin = true })[xPlayer.group] then
        return true
    end

    return IsPlayerAceAllowed(tostring(playerId), "command")
end

---@param jobName string
---@return boolean hasDuty true when the job uses the on/off duty system
function Core.HasDuty(jobName)
    local duty = Config.Duty

    return duty ~= nil and duty.Enabled ~= false and duty.Jobs ~= nil and duty.Jobs[jobName] ~= nil and duty.Jobs[jobName] ~= false
end

RegisterNetEvent("esx:onPlayerSpawn", function()
    local xPlayer = ESX.Players[source]

    if xPlayer then
        xPlayer.spawned = true
    end
end)

RegisterNetEvent("esx:ReturnVehicleType", function(Type, Request)
    if Core.ClientCallbacks[Request] then
        Core.ClientCallbacks[Request](Type)
        Core.ClientCallbacks[Request] = nil
    end
end)

ESX.GetPlayers = GetPlayers

local function matches(xPlayer, key, value)
    return xPlayer[key] == value
end

---@param key? string
---@param val? string|table
---@param minimal? boolean
---@return xPlayer[]|number[]|table<any, xPlayer[]>|table<any, number[]>
function ESX.GetExtendedPlayers(key, val, minimal)
    local xPlayers = {}

    if not key then
        local index = 0
        for src, xPlayer in pairs(ESX.Players) do
            index += 1
            xPlayers[index] = minimal and src or xPlayer
        end

        return xPlayers
    end

    if type(val) == "table" then
        for i = 1, #val do
            xPlayers[val[i]] = ESX.GetExtendedPlayers(key, val[i], minimal)
        end

        return xPlayers
    end

    local index = 0

    if key == "job" then
        local players = Core.playersByJob[val]
        if players then
            for src, xPlayer in pairs(players) do
                index += 1
                xPlayers[index] = minimal and src or xPlayer
            end
        end

        return xPlayers
    end

    for src, xPlayer in pairs(ESX.Players) do
        if matches(xPlayer, key, val) then
            index += 1
            xPlayers[index] = minimal and src or xPlayer
        end
    end

    return xPlayers
end

---@param key? string
---@param val? string|table
---@return number | table
function ESX.GetNumPlayers(key, val)
    if not key then
        return GetNumPlayerIndices()
    end

    if type(val) == "table" then
        local numPlayers = {}
        for i = 1, #val do
            numPlayers[val[i]] = ESX.GetNumPlayers(key, val[i])
        end

        return numPlayers
    end

    if key == "job" then
        return Core.JobsPlayerCount[val] or 0
    end

    return #ESX.GetExtendedPlayers(key, val, true)
end

---@param identifier string
---@return number?
function ESX.GetPlayerIdFromIdentifier(identifier)
    return Core.playersByIdentifier[identifier]?.source
end

---@param playerId number
---@return boolean
function ESX.IsPlayerLoaded(playerId)
    return ESX.Players[tonumber(playerId)] ~= nil
end
