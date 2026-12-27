--@ What the client reads from the framework. All of it is only for showing, the server decides on its own
local ESX = exports.raven_core:getSharedObject()

---@return boolean true once the player has a character
function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded()
end

--@ What a player reads for a weapon. Config.Locale.weapons wins, the name without its first word is what is left
---@param name string WEAPON_BAT
---@return string
function Config.FrameworkWeaponLabel(name)
    local own = (Config.Locale.weapons or {})[name]
    if own then
        return own
    end
    local ok, weapon = pcall(ESX.GetWeaponFromHash, joaat(name))
    if ok and type(weapon) == "table" then
        if type(weapon.label) == "string" and weapon.label ~= "" then
            return weapon.label
        end
        local known, label = pcall(ESX.GetWeaponLabel, weapon.name or name)
        if known and type(label) == "string" and label ~= "" then
            return label
        end
    end
    local plain = name:gsub("^WEAPON_", ""):gsub("_LV(%d+)$", " %1"):gsub("_", " "):lower()
    return (plain:gsub("^%l", string.upper))
end

local function face(ped, skin)
    if skin.mom ~= nil or skin.dad ~= nil then
        local mom, dad = skin.mom or 21, skin.dad or 0
        SetPedHeadBlendData(ped, mom, dad, 0, mom, dad, 0, (skin.face_md_weight or 50) / 100 + 0.0, (skin.skin_md_weight or 50) / 100 + 0.0, 0.0, false)
    else
        local shape, tone = skin.face or 0, skin.skin or 0
        SetPedHeadBlendData(ped, shape, shape, shape, tone, tone, tone, 1.0, 1.0, 1.0, true)
    end
    for i, key in ipairs(ESX.Skin.FaceFeatures) do
        SetPedFaceFeature(ped, i - 1, (skin[key] or 0) / 10 + 0.0)
    end
    for _, layer in ipairs(ESX.Skin.Overlays) do
        local style = skin[layer.style] or 0
        SetPedHeadOverlay(ped, layer.index, style < 0 and 255 or style, (skin[layer.opacity] or 0) / 10 + 0.0)
        if layer.colorType then
            SetPedHeadOverlayColor(ped, layer.index, layer.colorType, skin[layer.color] or 0, layer.color2 and skin[layer.color2] or 0)
        end
    end
    SetPedEyeColor(ped, skin.eye_color or 0)
    SetPedHairColor(ped, skin.hair_color_1 or 0, skin.hair_color_2 or 0)
end

--@ Somebody who only this player sees, dressed as Config.FrameworkLook of the server said. Waits until the game has the model
---@param skin table|nil
---@param x number
---@param y number
---@param z number
---@param h number the direction they look, in degrees
---@return integer|nil ped
function Config.FrameworkCopy(skin, x, y, z, h)
    local known = type(skin) == "table" and ESX.Skin ~= nil
    local usual = joaat("mp_m_freemode_01")
    local model = known and joaat(ESX.Skin.GetModel(skin)) or usual
    if not IsModelInCdimage(model) then
        model, known = usual, false
    end
    RequestModel(model)
    local limit = GetGameTimer() + 5000
    while not HasModelLoaded(model) and GetGameTimer() < limit do
        Wait(20)
    end
    if not HasModelLoaded(model) then
        return nil
    end
    local ped = CreatePed(4, model, x, y, z, h, false, false)
    SetModelAsNoLongerNeeded(model)
    SetPedDefaultComponentVariation(ped)
    if known then
        if model == usual or model == joaat("mp_f_freemode_01") then
            face(ped, skin)
        end
        for _, slot in ipairs(ESX.Skin.Slots) do
            local drawable = skin[slot.drawable] or (slot.prop and -1 or 0)
            if not slot.prop then
                SetPedComponentVariation(ped, slot.id, drawable, skin[slot.texture] or 0, 2)
            elseif drawable < 0 then
                ClearPedProp(ped, slot.id)
            else
                SetPedPropIndex(ped, slot.id, drawable, skin[slot.texture] or 0, true)
            end
        end
    end
    return ped
end

--@ The framework learns that the player is alive again
function Config.FrameworkSpawned()
    TriggerEvent(Config.EventRoute.playerSpawned)
    TriggerServerEvent(Config.EventRoute.playerSpawned)
end
