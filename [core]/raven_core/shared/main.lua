ESX = {}

local isServer <const> = IsDuplicityVersion()

local function getSharedObject()
    if not isServer or not GetInvokingResource() then
        return ESX
    end

    local object = {}
    for key, value in pairs(ESX) do
        if key ~= "Players" then
            object[key] = value
        end
    end

    return object
end

exports("getSharedObject", getSharedObject)

AddEventHandler("__cfx_export_es_extended_getSharedObject", function(setCB)
    setCB(getSharedObject)
end)

AddEventHandler("esx:getSharedObject", function(cb)
    if ESX.IsFunctionReference(cb) then
        cb(getSharedObject())
    end
end)
