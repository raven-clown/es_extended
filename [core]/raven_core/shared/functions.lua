local Charset = {}

for i = 48, 57 do
    table.insert(Charset, string.char(i))
end
for i = 65, 90 do
    table.insert(Charset, string.char(i))
end
for i = 97, 122 do
    table.insert(Charset, string.char(i))
end

local weaponsByName = {}
local weaponsByHash = {}

for index, weapon in pairs(Config.Weapons) do
    weaponsByName[weapon.name] = index
    weaponsByHash[joaat(weapon.name)] = weapon
end

---@param length number
---@return string
function ESX.GetRandomString(length)
    local chars = {}

    for i = 1, length do
        chars[i] = Charset[math.random(1, #Charset)]
    end

    return table.concat(chars)
end

---@param type string 'error' | 'info' | 'success' | 'warning'
---@param msg string
---@param namespace boolean
---@param part? string what it is about, for the switches in config/console.lua
function ESX.Trace(type, msg, namespace, part)
    if Console then
        local category = type == 'error' and 'error' or (type == 'warn' or type == 'warning') and 'warning' or 'info'
        return Console.write(category, part or "core", GetInvokingResource(), (tostring(msg):gsub("%^[01]", "^7"):gsub("%c+", " ")))
    end

    if type ~= 'error' and type ~= 'warn' and type ~= 'warning' and not Config.Debug then
        return
    end

    local color = "^3"
    local label = type or "log"

    if type == 'error' then
        color = "^1"
    elseif type == 'info' then
        color = "^4"
    elseif type == 'success' or type == 'susscess' then
        color = "^2"
        label = "success"
    end

    if namespace then
        label = GetInvokingResource() or label
    end

    print(("[%s%s^7] %s"):format(color, label, msg))
end

---@param key? string Key pair to get specific value of config
---@return unknown Returns the whole config if no key is passed, or a specific value
function ESX.GetConfig(key)
    if key then
        return Config[key]
    end

    return Config
end

local function unknownWeapon(weaponName)
    ESX.Trace('error', ("There is no weapon named ^5%s^7 in config/weapons.lua"):format(weaponName), true, "weapons")
end

---@param weaponName string
---@return number, table
function ESX.GetWeapon(weaponName)
    weaponName = string.upper(weaponName)

    if not weaponsByName[weaponName] then
        unknownWeapon(weaponName)
        return
    end

    local index = weaponsByName[weaponName]
    return index, Config.Weapons[index]
end

---@param weaponHash number
---@return table
function ESX.GetWeaponFromHash(weaponHash)
    weaponHash = type(weaponHash) == "string" and joaat(weaponHash) or weaponHash

    local weapon = weaponsByHash[weaponHash]

    if not weapon and type(weaponHash) == "number" then
        if weaponHash < 0 then
            weapon = weaponsByHash[weaponHash + 0x100000000]
        elseif weaponHash > 0x7FFFFFFF then
            weapon = weaponsByHash[weaponHash - 0x100000000]
        end
    end

    return weapon
end

---@param byHash boolean
---@return table
function ESX.GetWeaponList(byHash)
    return byHash and weaponsByHash or Config.Weapons
end

---@param weaponName string
---@return string
function ESX.GetWeaponLabel(weaponName)
    weaponName = string.upper(weaponName)

    if not weaponsByName[weaponName] then
        unknownWeapon(weaponName)
        return ""
    end

    local index = weaponsByName[weaponName]
    return Config.Weapons[index].label or ""
end

---@param weaponName string
---@param weaponComponent string
---@return ESXWeaponComponent?
function ESX.GetWeaponComponent(weaponName, weaponComponent)
    weaponName = string.upper(weaponName)

    if not weaponsByName[weaponName] then
        unknownWeapon(weaponName)
        return
    end
    
    local weapon = Config.Weapons[weaponsByName[weaponName]]

    for _, component in ipairs(weapon.components) do
        ---@cast component ESXWeaponComponent
        if component.name == weaponComponent then
            return component
        end
    end
end

---@param table table
---@param nb? number
---@return string
function ESX.DumpTable(table, nb)
    if nb == nil then
        nb = 0
    end

    if type(table) == "table" then
        local s = ""
        for _ = 1, nb + 1, 1 do
            s = s .. "    "
        end

        s = "{\n"
        for k, v in pairs(table) do
            if type(k) ~= "number" then
                k = '"' .. k .. '"'
            end
            for _ = 1, nb, 1 do
                s = s .. "    "
            end
            s = s .. "[" .. k .. "] = " .. ESX.DumpTable(v, nb + 1) .. ",\n"
        end

        for _ = 1, nb, 1 do
            s = s .. "    "
        end

        return s .. "}"
    else
        return tostring(table)
    end
end

---@param value any
---@param numDecimalPlaces? number
---@return number
function ESX.Round(value, numDecimalPlaces)
    return ESX.Math.Round(value, numDecimalPlaces)
end

---@param value string
---@param ... any
---@return boolean, string?
function ESX.ValidateType(value, ...)
    local types = { ... }
    if #types == 0 then return true end

    local mapType = {}
    for i = 1, #types, 1 do
        local validateType = types[i]
        if type(validateType) ~= "string" then
            ESX.Trace('error', "bad argument types, only expected string", true)
            return false
        end
        mapType[validateType] = true
    end

    local valueType = type(value)
    local matches = mapType[valueType] ~= nil

    if not matches then
        local requireTypes = table.concat(types, " or ")
        local errorMessage = ("bad value (%s expected, got %s)"):format(requireTypes, valueType)

        return false, errorMessage
    end

    return true
end

---@param ... any
---@return boolean
function ESX.AssertType(...)
    local matches, errorMessage = ESX.ValidateType(...)

    if not matches then
        ESX.Trace('error', errorMessage, true)
        return false
    end

    return matches
end

---@param val unknown
function ESX.IsFunctionReference(val)
    local typeVal = type(val)

    return typeVal == "function" or (typeVal == "table" and type(getmetatable(val)?.__call) == "function")
end

---@param conditionFunc function A function that is repeatedly called until it returns a truthy value or the timeout is exceeded.
---@param errorMessage? string Optional. If set, an error will be thrown with this message if the condition is not met within the timeout. If not set, no error will be thrown.
---@param timeoutMs? number Optional. The maximum time to wait (in milliseconds) for the condition to be met. Defaults to 1000ms.
---@return boolean, any: Returns success status and the returned value of the condition function.
function ESX.Await(conditionFunc, errorMessage, timeoutMs)
    timeoutMs = timeoutMs or 1000

    if timeoutMs < 0 then
        ESX.Trace('error', "Timeout should be a positive number.", true)
        return false
    end

    if not ESX.IsFunctionReference(conditionFunc) then
        ESX.Trace('error', "Condition Function should be a function reference.", true)
        return false
    end

    -- since errorMessage is optional, we only validate it if the user provided it.
    if errorMessage then
        ESX.AssertType(errorMessage, "string", "errorMessage should be a string.")
    end

    local invokingResource = GetInvokingResource()
    local startTimeMs = GetGameTimer()
    while GetGameTimer() - startTimeMs < timeoutMs do
        local result = conditionFunc()

        if result then
            return true, result
        end

        Wait(0)
    end

    if errorMessage then
        ESX.Trace('error', ("[%s] -> %s"):format(invokingResource, errorMessage), true)
    end

    return false
end
