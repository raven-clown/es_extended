ESX = exports["es_extended"]:getSharedObject()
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
        if GetInvokingResource() == "es_extended" then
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

        for i = 1, #changes, 2 do
            local name, count = changes[i], changes[i + 1]
            local entry = index[name] and inventory[index[name]]

            if entry then
                entry.count = count
                removed = removed or count <= 0
            elseif count > 0 then
                local label, weight = exports.es_extended:GetItemInfo(name)
                inventory[#inventory + 1] = { name = name, count = count, label = label or name, weight = weight or 0 }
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

        inventory[#inventory + 1] = { name = item, count = count, label = label or item, weight = weight or 0 }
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

        local file = LoadResourceFile("es_extended", path)
        if file then
            local fn, err = load(file, ('@@es_extended/%s'):format(path))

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
                    return exports.es_extended:RunStaticPlayerMethod(self.src, method, ...)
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
    ---@Credits: https://github.com/overextended/ox_lib/blob/master/imports/require/shared.lua - Licensed under the GNU Lesser General Public License v3.0
    local loaded = {}
    local _require = require

    package = {
        path = './?.lua;./?/init.lua',
        preload = {},
        loaded = setmetatable({}, {
            __index = loaded,
            __newindex = function() end,
            __metatable = false,
        })
    }

    ---@param modName string
    ---@return string
    ---@return string
    local function getModuleInfo(modName)
        local resource = modName:match('^@(.-)/.+') --[[@as string?]]

        if resource then
            return resource, modName:sub(#resource + 3)
        end

        local idx = 4 -- call stack depth (kept slightly lower than expected depth "just in case")

        while true do
            local dbgInfo = debug.getinfo(idx, 'S')
            local src = dbgInfo and dbgInfo.source

            if not src then
                return ESX.currentResourceName, modName
            end

            resource = src:match('^@@([^/]+)/.+')

            if resource and not src:find('^@@es_extended/imports') then
                return resource, modName
            end

            idx = idx + 1
        end
    end

    local tempData = {}

    ---@param name string
    ---@param path string
    ---@return string? filename
    ---@return string? errmsg
    ---@diagnostic disable-next-line: duplicate-set-field
    function package.searchpath(name, path)
        local resource, modName = getModuleInfo(name:gsub('%.', '/'))
        local tried = {}

        for template in path:gmatch('[^;]+') do
            local fileName = template:gsub('^%./', ''):gsub('?', modName:gsub('%.', '/') or modName)
            local file = LoadResourceFile(resource, fileName)

            if file then
                tempData[1] = file
                tempData[2] = resource
                return fileName
            end

            tried[#tried + 1] = ("no file '@%s/%s'"):format(resource, fileName)
        end

        return nil, table.concat(tried, "\n\t")
    end

    ---Attempts to load a module at the given path relative to the resource root directory.\
    ---Returns a function to load the module chunk, or a string containing all tested paths.
    ---@param modName string
    ---@param env? table
    local function loadModule(modName, env)
        local fileName, err = package.searchpath(modName, package.path)

        if fileName then
            local file = tempData[1]
            local resource = tempData[2]

            ESX.Table.Wipe(tempData)
            return assert(load(file, ('@@%s/%s'):format(resource, fileName), 't', env or _ENV))
        end

        return nil, err or 'unknown error'
    end

    ---@diagnostic disable-next-line: duplicate-doc-alias
    ---@alias PackageSearcher
    ---| fun(modName: string): function loader
    ---| fun(modName: string): nil|false, string errmsg

    ---@type PackageSearcher[]
    package.searchers = {
        function(modName)
            local ok, result = pcall(_require, modName)

            if ok then return result end

            return ok, result
        end,
        function(modName)
            if package.preload[modName] ~= nil then
                return package.preload[modName]
            end

            return nil, ("no field package.preload['%s']"):format(modName)
        end,
        function(modName) return loadModule(modName) end,
    }

    ---@param filePath string
    ---@param env? table
    ---@return unknown
    ---Loads and runs a Lua file at the given path. Unlike require, the chunk is not cached for future use.
    function ESX.load(filePath, env)
        if type(filePath) ~= 'string' then
            ESX.Trace('error', ("file path must be a string (received '%s')"):format(filePath), true)
        end

        local result, err = loadModule(filePath, env)

        if result then return result() end

        ESX.Trace('error', ("file '%s' not found\n\t%s"):format(filePath, err), true)
    end

    ---@param filePath string
    ---@return table
    ---Loads and decodes a json file at the given path.
    function ESX.loadJson(filePath)
        if type(filePath) ~= 'string' then
            ESX.Trace('error', ("file path must be a string (received '%s')"):format(filePath), true)
        end

        local resourceSrc, modPath = getModuleInfo(filePath:gsub('%.', '/'))
        local resourceFile = LoadResourceFile(resourceSrc, ('%s.json'):format(modPath))

        if resourceFile then
            return json.decode(resourceFile)
        end

        ESX.Trace('error', ("json file '%s' not found\n\tno file '@%s/%s.json'"):format(filePath, resourceSrc, modPath), true)
    end

    ---Loads the given module, returns any value returned by the seacher (`true` when `nil`).\
    ---Passing `@resourceName.modName` loads a module from a remote resource.
    ---@param modName string
    ---@return unknown
    function ESX.require(modName)
        if type(modName) ~= 'string' then
            ESX.Trace('error', ("module name must be a string (received '%s')"):format(modName), true)
        end

        local module = loaded[modName]

        if module == '__loading' then
            ESX.Trace('error', ("^1circular-dependency occurred when loading module '%s'^0"):format(modName), true)
        end

        if module ~= nil then return module end

        loaded[modName] = '__loading'

        local err = {}

        for i = 1, #package.searchers do
            local result, errMsg = package.searchers[i](modName)
            if result then
                if type(result) == 'function' then result = result() end
                loaded[modName] = result or result == nil

                return loaded[modName]
            end

            err[#err + 1] = errMsg
        end

        ESX.Trace('error', ("Failed to require module '%s':\n\t%s"):format(modName, table.concat(err, "\n\t")), true)
    end

    require = ESX.require
end
