ESX = exports["raven_core"]:getSharedObject()
ESX.currentResourceName = GetCurrentResourceName()

OnPlayerData = function(key, val, last) end

local function TrackPedCoordsOnce()
    if not ESX or not ESX.PlayerData then
        return
    end

    ESX.PlayerData.coords = nil

    setmetatable(ESX.PlayerData, {
        __index = function(self, key)
            if key ~= "coords" then
                return
            end

            local coords = GetEntityCoords(ESX.PlayerData.ped)

            return coords
        end
    })
end

if not IsDuplicityVersion() then -- Only register this event for the client
    local remoteIsLoaded, remoteGetPlayerData = ESX.IsPlayerLoaded, ESX.GetPlayerData

    function ESX.IsPlayerLoaded()
        return ESX.PlayerLoaded == true or remoteIsLoaded()
    end

    function ESX.GetPlayerData()
        if ESX.PlayerLoaded then
            return ESX.PlayerData
        end
        return remoteGetPlayerData()
    end

    AddEventHandler("esx:setPlayerData", function(key, val, last)
        if GetInvokingResource() == "raven_core" then
            ESX.PlayerData[key] = val
            if OnPlayerData then
                OnPlayerData(key, val, last)
            end
        end
    end)

    RegisterNetEvent("esx:playerLoaded", function(xPlayer)
        ESX.PlayerData = xPlayer
        while not ESX.PlayerData.ped or not DoesEntityExist(ESX.PlayerData.ped) do Wait(0) end
        ESX.PlayerLoaded = true

        TrackPedCoordsOnce()
    end)

    TrackPedCoordsOnce()

    ESX.SecureNetEvent("esx:onPlayerLogout", function()
        ESX.PlayerLoaded = false
        ESX.PlayerData = {}
    end)

    ESX.SecureNetEvent("esx:inventorySync", function(changes)
        local inventory = ESX.PlayerData.inventory
        if type(changes) ~= "table" or not inventory then
            return
        end

        local index = {}
        for i = 1, #inventory do
            index[inventory[i].name] = i
        end

        local removed = false

        for i = 2, #changes, 2 do
            local name, count = changes[i], changes[i + 1]
            local entry = index[name] and inventory[index[name]]

            if entry then
                entry.count = count
                removed = removed or count <= 0
            elseif count > 0 then
                local label, weight, limit, base = exports.raven_core:GetItemInfo(name)
                inventory[#inventory + 1] = { name = name, count = count, label = label or name, weight = weight or 0, limit = limit, base = base }
                index[name] = #inventory
            end
        end

        if removed then
            local kept = 0
            local total = #inventory

            for i = 1, total do
                local entry = inventory[i]

                if entry.count > 0 then
                    kept = kept + 1
                    inventory[kept] = entry
                end
            end

            for i = kept + 1, total do
                inventory[i] = nil
            end
        end
    end)

    ESX.SecureNetEvent("esx:addInventoryItem", function(item, count, showNotification, label, weight)
        local inventory = ESX.PlayerData.inventory
        if showNotification or not inventory then
            return
        end

        for i = 1, #inventory do
            if inventory[i].name == item then
                inventory[i].count = count
                return
            end
        end

        local infoLabel, infoWeight, limit, base = exports.raven_core:GetItemInfo(item)
        inventory[#inventory + 1] = { name = item, count = count, label = label or infoLabel or item, weight = weight or infoWeight or 0, limit = limit, base = base }
    end)

    ESX.SecureNetEvent("esx:inventoryFull", function(_, counts)
        if type(counts) ~= "table" or not ESX.PlayerData.inventory then
            return
        end

        local inventory = {}

        for name, count in pairs(counts) do
            if type(name) == "string" and type(count) == "number" and count > 0 then
                local label, weight, limit, base = exports.raven_core:GetItemInfo(name)
                inventory[#inventory + 1] = { name = name, count = count, label = label or name, weight = weight or 0, limit = limit, base = base }
            end
        end

        ESX.PlayerData.inventory = inventory
    end)

    ESX.SecureNetEvent("esx:removeInventoryItem", function(item, count, showNotification)
        local inventory = ESX.PlayerData.inventory
        if showNotification or not inventory then
            return
        end

        for i = 1, #inventory do
            if inventory[i].name == item then
                if count > 0 then
                    inventory[i].count = count
                else
                    table.remove(inventory, i)
                end
                return
            end
        end
    end)

    ESX.SecureNetEvent("esx:addLoadoutItem", function(weaponName, weaponLabel, ammo)
        table.insert(ESX.PlayerData.loadout, {
            name = weaponName,
            ammo = ammo,
            label = weaponLabel,
            components = {},
            tintIndex = 0,
        })
    end)

    ESX.SecureNetEvent("esx:weaponCosmetics", function(weaponName, state)
        local metadata = ESX.PlayerData.metadata
        if type(metadata) ~= "table" then
            return
        end

        if type(metadata.weaponSkins) ~= "table" then
            metadata.weaponSkins = {}
        end

        metadata.weaponSkins[weaponName] = state or nil
    end)

    ESX.SecureNetEvent("esx:removeLoadoutItem", function(weaponName, weaponLabel)
        for i = 1, #ESX.PlayerData.loadout do
            if ESX.PlayerData.loadout[i].name == weaponName then
                table.remove(ESX.PlayerData.loadout, i)
                break
            end
        end
    end)

    local external = { { "Class", "class.lua" }, { "Point", "point.lua" } }
    for i = 1, #external do
        local module = external[i]
        local path = string.format("client/imports/%s", module[2])

        local file = LoadResourceFile("raven_core", path)
        if file then
            local fn, err = load(file, ('@@raven_core/%s'):format(path))

            if not fn or err then
                ESX.Trace('error', ('Error importing module (%s): %s'):format(module[1], err), true)
                return
            end

            ESX[module[1]] = fn()
        else
            ESX.Trace('error', ('Error loading module (%s)'):format(external[i]), true)
        end
    end
else
    local current = { at = -1 }
    local register, addHandler, timer = RegisterNetEvent, AddEventHandler, GetGameTimer
    ESX.RawAddEventHandler = addHandler

    local function wrap(name, fn)
        return function(...)
            current.at, current.event, current.by = timer(), name, source
            return fn(...)
        end
    end

    RegisterNetEvent = function(name, fn, ...)
        if type(fn) == "function" then
            fn = wrap(name, fn)
        end
        return register(name, fn, ...)
    end

    AddEventHandler = function(name, fn, ...)
        if type(fn) == "function" then
            fn = wrap(name, fn)
        end
        return addHandler(name, fn, ...)
    end

    local getPlayer = ESX.GetPlayerFromId
    function ESX.GetPlayerFromId(id, filter)
        if current.at == timer() then
            return getPlayer(id, filter, current.event, current.by)
        end
        return getPlayer(id, filter)
    end

    ---@param src number
    ---@return StaticPlayer
    local function createStaticPlayer(src)
        return setmetatable({ src = src }, {
            __index = function(self, method)
                return function(...)
                    return exports.raven_core:RunStaticPlayerMethod(self.src, method, ...)
                end
            end
        })
    end

    ---@param src number|string
    ---@return StaticPlayer?
    function ESX.Player(src)
        if type(src) ~= "number" then
            src = ESX.GetPlayerIdFromIdentifier(src)
            if not src then return end
        elseif not ESX.IsPlayerLoaded(src) then
            return
        end

        return createStaticPlayer(src)
    end

    ---@param key? string
    ---@param val? string|string[]
    ---@return StaticPlayer[] | table<any, StaticPlayer[]>
    function ESX.ExtendedPlayers(key, val)
        local playerIds = ESX.GetExtendedPlayers(key, val, true)

        if key and type(val) == "table" then
            ---@cast playerIds table<any, number[]>
            local retVal = {}
            for group, ids in pairs(playerIds) do
                retVal[group] = {}
                for i = 1, #ids do
                    retVal[group][i] = createStaticPlayer(ids[i])
                end
            end
            return retVal
        else
            ---@cast playerIds number[]
            local retVal = {}
            for i = 1, #playerIds do
                retVal[i] = createStaticPlayer(playerIds[i])
            end
            return retVal
        end
    end
end

if GetResourceState("ox_lib") == "missing" then
    local LOADING = "__loading"
    local nativeRequire = require
    local modules = {}
    local hit = {}

    package = {
        path = "./?.lua;./?/init.lua",
        preload = {},
        loaded = setmetatable({}, {
            __index = modules,
            __newindex = function() end,
            __metatable = false,
        }),
    }

    ---@param level integer
    ---@return string
    local function callingResource(level)
        local frame = level + 1
        local info = debug.getinfo(frame, "S")

        while info and info.source do
            local source = info.source
            local owner = source:match("^@@([^/]+)/.+")

            if owner and not source:find("^@@raven_core/") then
                return owner
            end

            frame = frame + 1
            info = debug.getinfo(frame, "S")
        end

        return ESX.currentResourceName
    end

    ---@param target string
    ---@param level integer
    ---@return string resource
    ---@return string path
    local function splitTarget(target, level)
        local owner, rest = target:match("^@(.-)/(.+)$")

        if owner then
            return owner, rest
        end

        return callingResource(level + 1), target
    end

    ---@param name string
    ---@param path string
    ---@return string? fileName
    ---@return string? errmsg
    ---@diagnostic disable-next-line: duplicate-set-field
    function package.searchpath(name, path)
        local owner, modPath = splitTarget(name:gsub("%.", "/"), 3)
        local missed = {}

        for template in path:gmatch("[^;]+") do
            local fileName = template:gsub("^%./", ""):gsub("%?", modPath)
            local text = LoadResourceFile(owner, fileName)

            if text then
                hit.text, hit.owner = text, owner
                return fileName
            end

            missed[#missed + 1] = ("no file '@%s/%s'"):format(owner, fileName)
        end

        return nil, table.concat(missed, "\n\t")
    end

    ---@param name string
    ---@param env? table
    ---@return function? chunk
    ---@return string? errmsg
    local function compile(name, env)
        local fileName, err = package.searchpath(name, package.path)

        if not fileName then
            return nil, err or "unknown error"
        end

        local text, owner = hit.text, hit.owner
        hit.text, hit.owner = nil, nil

        return assert(load(text, ("@@%s/%s"):format(owner, fileName), "t", env or _ENV))
    end

    local function fromNative(name)
        local ok, value = pcall(nativeRequire, name)

        if ok then
            return value
        end

        return false, value
    end

    local function fromPreload(name)
        local entry = package.preload[name]

        if entry ~= nil then
            return entry
        end

        return nil, ("no field package.preload['%s']"):format(name)
    end

    local function fromFile(name)
        return compile(name)
    end

    package.searchers = { fromNative, fromPreload, fromFile }

    ---@param name string
    ---@return boolean found
    ---@return unknown resultOrMisses
    local function search(name)
        local misses = {}

        for i = 1, #package.searchers do
            local result, reason = package.searchers[i](name)

            if result then
                return true, result
            end

            misses[#misses + 1] = reason
        end

        return false, table.concat(misses, "\n\t")
    end

    ---@param filePath string
    ---@param env? table
    ---@return unknown
    function ESX.load(filePath, env)
        if type(filePath) ~= "string" then
            ESX.Trace("error", ("file path must be a string (received '%s')"):format(filePath), true)
        end

        local chunk, err = compile(filePath, env)

        if not chunk then
            ESX.Trace("error", ("file '%s' not found\n\t%s"):format(filePath, err), true)
            return
        end

        return chunk()
    end

    ---@param filePath string
    ---@return table
    function ESX.loadJson(filePath)
        if type(filePath) ~= "string" then
            ESX.Trace("error", ("file path must be a string (received '%s')"):format(filePath), true)
        end

        local owner, path = splitTarget(filePath:gsub("%.", "/"), 3)
        local text = LoadResourceFile(owner, ("%s.json"):format(path))

        if not text then
            ESX.Trace("error", ("json file '%s' not found\n\tno file '@%s/%s.json'"):format(filePath, owner, path), true)
            return
        end

        return json.decode(text)
    end

    ---@param modName string
    ---@return unknown
    function ESX.require(modName)
        if type(modName) ~= "string" then
            ESX.Trace("error", ("module name must be a string (received '%s')"):format(modName), true)
        end

        local cached = modules[modName]

        if cached == LOADING then
            ESX.Trace("error", ("^1circular-dependency occurred when loading module '%s'^0"):format(modName), true)
        end

        if cached ~= nil then
            return cached
        end

        modules[modName] = LOADING

        local found, result = search(modName)

        if not found then
            ESX.Trace("error", ("Failed to require module '%s':\n\t%s"):format(modName, result), true)
            return
        end

        if type(result) == "function" then
            result = result()
        end

        modules[modName] = result or result == nil

        return modules[modName]
    end

    require = ESX.require
end
