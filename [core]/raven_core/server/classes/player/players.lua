local PlayerMethods = {}
local disabledMethods <const> = Config.Functions.Player or {}

---@param name string
---@param fn fun(self: table, ...): any
function Core.RegisterPlayerMethod(name, fn)
    if disabledMethods[name] ~= false then
        PlayerMethods[name] = fn
    end
end

---@param name string
---@return function? fn nil for one that is switched off
function Core.GetPlayerMethod(name)
    return PlayerMethods[name]
end

Core.LoadFunctionFolder('server/classes/player/functions', Core.RegisterPlayerMethod)

---@param counts table<string, number> saved inventory, item name to count
---@return table<string, table> inventory only owned items, keyed by name
---@return number weight
function Core.BuildInventory(counts)
    local inventory = {}
    local weight = 0

    if type(counts) ~= "table" then
        return inventory, weight
    end

    for name, count in pairs(counts) do
        local item = ESX.Items[name]

        if item and type(count) == "number" and count > 0 then
            inventory[name] = {
                name = name,
                count = count,
                label = item.label,
                weight = item.weight,
                limit = item.limit,
            }
            weight = weight + item.weight * count
        end
    end

    return inventory, weight
end

---@param data { playerId: number, identifier: string, license: string, discord: string?, group: string, name: string, job: table, accounts: table, inventory: table, loadout: table, weight: number, metadata: table }
function CreateExtendedPlayer(data)
    local self = {}

    self.identifier = data.identifier
    self.license = data.license
    self.discord = data.discord
    self.source = data.playerId
    self.playerId = data.playerId
    self.group = data.group
    self.name = data.name
    self.job = data.job
    self.accounts = data.accounts
    self.inventory = data.inventory
    self.loadout = data.loadout
    self.metadata = data.metadata
    self.paycheck = true
    self.spawned = false
    self.variables = {}
    self.lastPlaytime = self.metadata.lastPlaytime or 0
    self.maxWeight = Config.MaxWeight == -1 and math.maxinteger or Config.MaxWeight
    self.weight = data.weight or 0

    local stateBag = Player(self.source).state
    stateBag:set("identifier", self.identifier, false)
    stateBag:set("job", { name = self.job.name, grade = self.job.grade }, true)
    stateBag:set("group", self.group, true)
    stateBag:set("name", self.name, true)

    ExecuteCommand(("add_principal identifier.%s group.%s"):format(self.license, self.group))

    function self.triggerEvent(eventName, ...)
        Core.FlushInventory(self)
        TriggerClientEvent(eventName, self.source, ...)
    end

    function self.set(k, v)
        self.variables[k] = v
        self.triggerEvent('esx:updatePlayerDataField', 'variables', k, v)
    end

    function self.get(k)
        return self.variables[k]
    end

    function self.getMeta(index, subIndex)
        if not index then
            return self.metadata
        end

        if type(index) ~= "string" then
            ESX.Trace('error', 'xPlayer.getMeta ^5index^1 should be ^5string^1!', true)
            return
        end

        local metaData = self.metadata[index]
        if metaData == nil then
            ESX.Trace('error', ("xPlayer.getMeta ^5%s^1 not exist!"):format(index), true)
            return
        end

        if subIndex and type(metaData) == "table" then
            local _type = type(subIndex)

            if _type == "string" then
                local value = metaData[subIndex]
                return value
            end

            if _type == "table" then
                local returnValues = {}

                for i = 1, #subIndex do
                    local key = subIndex[i]
                    if type(key) == "string" then
                        returnValues[key] = self.getMeta(index, key)
                    else
                        ESX.Trace('error', ("xPlayer.getMeta subIndex should be ^5string^1 or ^5table^1! that contains ^5string^1, received ^5%s^1!, skipping..."):format(type(key)), true)
                    end
                end

                return returnValues
            end

            ESX.Trace('error', ("xPlayer.getMeta subIndex should be ^5string^1 or ^5table^1!, received ^5%s^1!"):format(_type), true)
            return
        end

        return metaData
    end

    function self.setMeta(index, value, subValue)
        if not index then
            ESX.Trace('error', "xPlayer.setMeta ^5index^1 is Missing!", true)
            return
        end

        if type(index) ~= "string" then
            ESX.Trace('error', "xPlayer.setMeta ^5index^1 should be ^5string^1!", true)
            return
        end

        if value == nil then
            ESX.Trace('error', "xPlayer.setMeta value is missing!", true)
            return
        end

        local _type = type(value)

        if not subValue then
            if _type ~= "number" and _type ~= "string" and _type ~= "table" then
                ESX.Trace('error', ("xPlayer.setMeta ^5%s^1 should be ^5number^1 or ^5string^1 or ^5table^1!"):format(value), true)
                return
            end

            self.metadata[index] = value
        else
            if _type ~= "string" then
                ESX.Trace('error', ("xPlayer.setMeta ^5value^1 should be ^5string^1 as a subIndex!"):format(value), true)
                return
            end

            if not self.metadata[index] or type(self.metadata[index]) ~= "table" then
                self.metadata[index] = {}
            end

            self.metadata[index][value] = subValue
        end
        self.triggerEvent('esx:updatePlayerDataField', 'metadata', index, self.metadata[index])
    end

    function self.clearMeta(index, subValues)
        if not index then
            ESX.Trace('error', "xPlayer.clearMeta ^5index^1 is Missing!", true)
            return
        end

        if type(index) ~= "string" then
            ESX.Trace('error', "xPlayer.clearMeta ^5index^1 should be ^5string^1!", true)
            return
        end

        local metaData = self.metadata[index]
        if metaData == nil then
            ESX.Trace('error', ("xPlayer.clearMeta ^5%s^1 does not exist!"):format(index), true)
            return
        end

        if not subValues then
            self.metadata[index] = nil
        elseif type(subValues) == "string" then
            if type(metaData) == "table" then
                metaData[subValues] = nil
            else
                ESX.Trace('error', ("xPlayer.clearMeta ^5%s^1 is not a table! Cannot clear subValue ^5%s^1."):format(index, subValues), true)
                return
            end
        elseif type(subValues) == "table" then
            for i = 1, #subValues do
                local subValue = subValues[i]
                if type(subValue) == "string" then
                    if type(metaData) == "table" then
                        metaData[subValue] = nil
                    else
                        ESX.Trace('error', ("xPlayer.clearMeta ^5%s^1 is not a table! Cannot clear subValue ^5%s^1."):format(index, subValue), true)
                    end
                else
                    ESX.Trace('error', ("xPlayer.clearMeta subValues should contain ^5string^1, received ^5%s^1, skipping..."):format(type(subValue)), true)
                end
            end
        else
            ESX.Trace('error', ("xPlayer.clearMeta ^5subValues^1 should be ^5string^1 or ^5table^1, received ^5%s^1!"):format(type(subValues)), true)
            return
        end
        self.triggerEvent('esx:updatePlayerDataField', 'metadata', index, self.metadata[index])
    end

    for name, method in pairs(PlayerMethods) do
        self[name] = function(...)
            return method(self, ...)
        end
    end

    local selected = Core.PlayerFunctionOverride

    for index, funcs in pairs(Core.PlayerFunctionOverrides) do
        if not selected or selected == index then
            for fnName, fn in pairs(funcs) do
                self[fnName] = fn(self)
            end
        end
    end

    return self
end

local function runStaticPlayerMethod(src, method, ...)
    local xPlayer = ESX.Players[src]
    if not xPlayer then
        return
    end

    if not ESX.IsFunctionReference(xPlayer[method]) then
        error(("Attempted to call invalid method on playerId %s: %s"):format(src, method))
    end

    return xPlayer[method](...)
end
exports("RunStaticPlayerMethod", runStaticPlayerMethod)
