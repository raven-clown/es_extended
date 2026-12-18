ESX.Skin = {}

local settings = Config.Skin or {}

ESX.Skin.Enabled = settings.Enabled == true

---@class ESXSkinSlot
---@field prop boolean
---@field id number
---@field drawable string
---@field texture string

---@type ESXSkinSlot[]
local slots = {
    { prop = false, id = 1, drawable = "mask_1", texture = "mask_2" },
    { prop = false, id = 2, drawable = "hair_1", texture = "hair_2" },
    { prop = false, id = 3, drawable = "arms", texture = "arms_2" },
    { prop = false, id = 4, drawable = "pants_1", texture = "pants_2" },
    { prop = false, id = 5, drawable = "bags_1", texture = "bags_2" },
    { prop = false, id = 6, drawable = "shoes_1", texture = "shoes_2" },
    { prop = false, id = 7, drawable = "chain_1", texture = "chain_2" },
    { prop = false, id = 8, drawable = "tshirt_1", texture = "tshirt_2" },
    { prop = false, id = 9, drawable = "bproof_1", texture = "bproof_2" },
    { prop = false, id = 10, drawable = "decals_1", texture = "decals_2" },
    { prop = false, id = 11, drawable = "torso_1", texture = "torso_2" },
    { prop = true, id = 0, drawable = "helmet_1", texture = "helmet_2" },
    { prop = true, id = 1, drawable = "glasses_1", texture = "glasses_2" },
    { prop = true, id = 2, drawable = "ears_1", texture = "ears_2" },
    { prop = true, id = 6, drawable = "watches_1", texture = "watches_2" },
    { prop = true, id = 7, drawable = "bracelets_1", texture = "bracelets_2" },
}

ESX.Skin.Slots = slots

local faceFeatures <const> = {
    "nose_1", "nose_2", "nose_3", "nose_4", "nose_5", "nose_6", "eyebrows_5", "eyebrows_6", "cheeks_1", "cheeks_2",
    "cheeks_3", "eye_squint", "lip_thickness", "jaw_1", "jaw_2", "chin_1", "chin_2", "chin_3", "chin_4", "neck_thickness",
}

ESX.Skin.FaceFeatures = faceFeatures

---@type { index: number, style: string, opacity: string, colorType?: number, color?: string, color2?: string }[]
local overlays <const> = {
    { index = 0, style = "blemishes_1", opacity = "blemishes_2" },
    { index = 1, style = "beard_1", opacity = "beard_2", colorType = 1, color = "beard_3", color2 = "beard_4" },
    { index = 2, style = "eyebrows_1", opacity = "eyebrows_2", colorType = 1, color = "eyebrows_3", color2 = "eyebrows_4" },
    { index = 3, style = "age_1", opacity = "age_2" },
    { index = 4, style = "makeup_1", opacity = "makeup_2", colorType = 2, color = "makeup_3", color2 = "makeup_4" },
    { index = 5, style = "blush_1", opacity = "blush_2", colorType = 2, color = "blush_3" },
    { index = 6, style = "complexion_1", opacity = "complexion_2" },
    { index = 7, style = "sun_1", opacity = "sun_2" },
    { index = 8, style = "lipstick_1", opacity = "lipstick_2", colorType = 1, color = "lipstick_3", color2 = "lipstick_4" },
    { index = 9, style = "moles_1", opacity = "moles_2" },
    { index = 10, style = "chest_1", opacity = "chest_2", colorType = 1, color = "chest_3" },
    { index = 11, style = "bodyb_1", opacity = "bodyb_2" },
    { index = 12, style = "bodyb_3", opacity = "bodyb_4" },
}

ESX.Skin.Overlays = overlays

local keys = {}
local clothesKeys = {}
local faceKeys = {}

local function define(name, min, max, group)
    keys[name] = { min = min, max = max }
    group[name] = true
end

for i = 1, #slots do
    local slot = slots[i]
    local group = slot.id == 2 and not slot.prop and faceKeys or clothesKeys

    define(slot.drawable, -1, 65535, group)
    define(slot.texture, 0, 255, group)
end

for i = 1, #faceFeatures do
    define(faceFeatures[i], -10, 10, faceKeys)
end

for i = 1, #overlays do
    local overlay = overlays[i]

    define(overlay.style, -1, 255, faceKeys)
    define(overlay.opacity, 0, 10, faceKeys)

    if overlay.color then
        define(overlay.color, 0, 255, faceKeys)
    end

    if overlay.color2 then
        define(overlay.color2, 0, 255, faceKeys)
    end
end

for _, name in ipairs({ "sex", "face", "skin", "mom", "dad", "eye_color", "hair_color_1", "hair_color_2" }) do
    define(name, 0, 255, faceKeys)
end

define("face_md_weight", 0, 100, faceKeys)
define("skin_md_weight", 0, 100, faceKeys)

ESX.Skin.Keys = keys

local propDrawables = {}

for i = 1, #slots do
    if slots[i].prop then
        propDrawables[slots[i].drawable] = true
    end
end

---@param key string
---@return number value used when a skin does not carry the key
function ESX.Skin.DefaultValue(key)
    return propDrawables[key] and -1 or 0
end

---@param key string
---@return boolean
function ESX.Skin.IsClothesKey(key)
    return clothesKeys[key] == true
end

---@param key string
---@return boolean
function ESX.Skin.IsFaceKey(key)
    return faceKeys[key] == true
end

---@param filter 'all'|'clothes'|'face'|string[]|nil
---@return table<string, boolean>? allowed nil means every key
function ESX.Skin.ResolveKeys(filter)
    if filter == nil or filter == "all" then
        return nil
    end

    if filter == "clothes" then
        return clothesKeys
    end

    if filter == "face" then
        return faceKeys
    end

    local allowed = {}

    if type(filter) == "table" then
        for i = 1, #filter do
            allowed[filter[i]] = true
        end
    end

    return allowed
end

local models = {}

for sex, model in pairs(settings.Models or {}) do
    models[sex] = model
end

if not models[0] then
    models[0] = "mp_m_freemode_01"
end

if not models[1] then
    models[1] = "mp_f_freemode_01"
end

---@param skin table?
---@return string model
function ESX.Skin.GetModel(skin)
    if type(skin) == "table" then
        if type(skin.model) == "string" and settings.ExtraModels and settings.ExtraModels[skin.model] then
            return skin.model
        end

        return models[skin.sex == 1 and 1 or 0]
    end

    return models[0]
end

---@param skin any
---@param allowed? table<string, boolean> keys that may be present, nil accepts every known key
---@return table clean only known keys with whole numbers inside their range
function ESX.Skin.Sanitize(skin, allowed)
    local clean = {}

    if type(skin) ~= "table" then
        return clean
    end

    for key, value in pairs(skin) do
        local limits = type(key) == "string" and keys[key]

        if limits and (not allowed or allowed[key]) then
            value = tonumber(value)

            if value and value == value then
                value = math.floor(value + 0.5)

                if value < limits.min then
                    value = limits.min
                elseif value > limits.max then
                    value = limits.max
                end

                clean[key] = value
            end
        end
    end

    if not allowed and type(skin.model) == "string" and settings.ExtraModels and settings.ExtraModels[skin.model] then
        clean.model = skin.model
    end

    return clean
end

---@param skin table
---@return number[] signature model hash followed by drawable and texture of every slot, in slot order
function ESX.Skin.Signature(skin)
    local signature = { joaat(ESX.Skin.GetModel(skin)) & 0xFFFFFFFF }

    for i = 1, #slots do
        local slot = slots[i]

        signature[i * 2] = skin[slot.drawable] or (slot.prop and -1 or 0)
        signature[i * 2 + 1] = skin[slot.texture] or 0
    end

    return signature
end
