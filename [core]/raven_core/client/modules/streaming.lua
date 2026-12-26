ESX.Streaming = {}

local MOST_MS <const> = 60000

--@ A name that does not exist never loads
local function loads(loaded, name)
    local till = GetGameTimer() + MOST_MS
    while not loaded(name) do
        if GetGameTimer() > till then
            ESX.Trace("warning", ("%s did not load within %s seconds"):format(name, MOST_MS // 1000), true)
            return false
        end
        Wait(0)
    end
    return true
end

---@param modelHash number | string
---@param cb? function
---@return number | nil
function ESX.Streaming.RequestModel(modelHash, cb)
    modelHash = type(modelHash) == "number" and modelHash or joaat(modelHash)

    if not IsModelInCdimage(modelHash) then
        return
    end

    RequestModel(modelHash)
    if not loads(HasModelLoaded, modelHash) then
        return
    end

    return cb and cb(modelHash) or modelHash
end

---@param textureDict string
---@param cb? function
---@return string | nil
function ESX.Streaming.RequestStreamedTextureDict(textureDict, cb)
    RequestStreamedTextureDict(textureDict, false)
    if not loads(HasStreamedTextureDictLoaded, textureDict) then
        return
    end

    return cb and cb(textureDict) or textureDict
end

---@param assetName string
---@param cb? function
---@return string | nil
function ESX.Streaming.RequestNamedPtfxAsset(assetName, cb)
    RequestNamedPtfxAsset(assetName)
    if not loads(HasNamedPtfxAssetLoaded, assetName) then
        return
    end

    return cb and cb(assetName) or assetName
end

---@param animSet string
---@param cb? function
---@return string | nil
function ESX.Streaming.RequestAnimSet(animSet, cb)
    RequestAnimSet(animSet)
    if not loads(HasAnimSetLoaded, animSet) then
        return
    end

    return cb and cb(animSet) or animSet
end

---@param animDict string
---@param cb? function
---@return string | nil
function ESX.Streaming.RequestAnimDict(animDict, cb)
    if not DoesAnimDictExist(animDict) then
        return
    end

    RequestAnimDict(animDict)
    if not loads(HasAnimDictLoaded, animDict) then
        return
    end

    return cb and cb(animDict) or animDict
end

---@param weaponHash number | string
---@param cb? function
---@return string | number | nil
function ESX.Streaming.RequestWeaponAsset(weaponHash, cb)
    RequestWeaponAsset(weaponHash, 31, 0)
    if not loads(HasWeaponAssetLoaded, weaponHash) then
        return
    end

    return cb and cb(weaponHash) or weaponHash
end
