if not ESX.Skin.Enabled then
    return
end

local settings = Config.Skin
local verify = settings.Verify or {}
local slots <const> = ESX.Skin.Slots
local faceFeatures <const> = ESX.Skin.FaceFeatures
local overlays <const> = ESX.Skin.Overlays
local clientOutfits <const> = settings.ClientOutfits == "clothes"

local server = {}
local shown = {}
local lastSkin = {}
local session
local sessionWaiters = {}
local outfitTimer = false
local editorOpen = false
local reopening = false
local graceToken = 0
local requestToken = 0

local function copy(source)
    local result = {}

    for key, value in pairs(source) do
        result[key] = value
    end

    return result
end

local function sameModel(a, b)
    return (a & 0xFFFFFFFF) == (b & 0xFFFFFFFF)
end

local function ensureModel(skin)
    local model <const> = joaat(ESX.Skin.GetModel(skin))
    local ped = PlayerPedId()

    if sameModel(GetEntityModel(ped), model) or not IsModelInCdimage(model) then
        return ped, false
    end

    local timeout = GetGameTimer() + 10000

    RequestModel(model)

    while not HasModelLoaded(model) and GetGameTimer() < timeout do
        Wait(0)
    end

    if not HasModelLoaded(model) then
        return ped, false
    end

    local health, armour = GetEntityHealth(ped), GetPedArmour(ped)

    SetPlayerModel(PlayerId(), model)
    SetModelAsNoLongerNeeded(model)

    ped = PlayerPedId()
    SetPedDefaultComponentVariation(ped)

    if Config.MaxHealth then
        SetEntityMaxHealth(ped, Config.MaxHealth)
        SetPedMaxHealth(ped, Config.MaxHealth)
    end

    if health > 0 then
        SetEntityHealth(ped, math.min(health, GetEntityMaxHealth(ped)))
        SetPedArmour(ped, armour)
    end

    return ped, true
end

local function isFreemode(ped)
    local model = GetEntityModel(ped)

    return sameModel(model, `mp_m_freemode_01`) or sameModel(model, `mp_f_freemode_01`)
end

local function applyFace(ped, skin)
    if skin.mom ~= nil or skin.dad ~= nil then
        local mom, dad = skin.mom or 21, skin.dad or 0

        SetPedHeadBlendData(ped, mom, dad, 0, mom, dad, 0, (skin.face_md_weight or 50) / 100 + 0.0, (skin.skin_md_weight or 50) / 100 + 0.0, 0.0, false)
    else
        local face, tone = skin.face or 0, skin.skin or 0

        SetPedHeadBlendData(ped, face, face, face, tone, tone, tone, 1.0, 1.0, 1.0, true)
    end

    for i = 1, #faceFeatures do
        SetPedFaceFeature(ped, i - 1, (skin[faceFeatures[i]] or 0) / 10 + 0.0)
    end

    for i = 1, #overlays do
        local overlay = overlays[i]
        local style = skin[overlay.style] or 0

        SetPedHeadOverlay(ped, overlay.index, style < 0 and 255 or style, (skin[overlay.opacity] or 0) / 10 + 0.0)

        if overlay.colorType then
            SetPedHeadOverlayColor(ped, overlay.index, overlay.colorType, skin[overlay.color] or 0, overlay.color2 and skin[overlay.color2] or 0)
        end
    end

    SetPedEyeColor(ped, skin.eye_color or 0)
    SetPedHairColor(ped, skin.hair_color_1 or 0, skin.hair_color_2 or 0)
end

local function applySlots(ped, skin)
    for i = 1, #slots do
        local slot = slots[i]

        if slot.prop then
            local drawable = skin[slot.drawable] or -1

            if drawable < 0 then
                ClearPedProp(ped, slot.id)
            else
                SetPedPropIndex(ped, slot.id, drawable, skin[slot.texture] or 0, true)
            end
        else
            SetPedComponentVariation(ped, slot.id, skin[slot.drawable] or 0, skin[slot.texture] or 0, 2)
        end
    end
end

---@param skin table
---@return boolean modelChanged
local function apply(skin)
    local ped, modelChanged = ensureModel(skin)

    if isFreemode(ped) then
        applyFace(ped, skin)
    end

    applySlots(ped, skin)

    if modelChanged then
        TriggerEvent("skinchanger:modelLoaded")
    end

    return modelChanged
end

local function canPreview(key)
    if not ESX.Skin.Keys[key] then
        return false
    end

    if session then
        return not session.allowed or session.allowed[key] == true
    end

    return clientOutfits and ESX.Skin.IsClothesKey(key)
end

local function syncOutfit()
    outfitTimer = false

    if session then
        return
    end

    local outfit = {}

    for i = 1, #slots do
        local slot = slots[i]

        for _, key in ipairs({ slot.drawable, slot.texture }) do
            if ESX.Skin.IsClothesKey(key) then
                outfit[key] = shown[key] or ESX.Skin.DefaultValue(key)
            end
        end
    end

    TriggerServerEvent("esx:skin:outfit", outfit)
end

---@param partial table skin keys to show on the local ped
---@return boolean changed
local function preview(partial)
    local changed = false

    if type(partial) ~= "table" then
        return false
    end

    for key, value in pairs(partial) do
        value = tonumber(value)

        if value and canPreview(key) then
            value = math.floor(value + 0.5)

            if shown[key] ~= value then
                shown[key] = value
                changed = true
            end
        end
    end

    if changed then
        apply(shown)

        if not session and not outfitTimer then
            outfitTimer = true
            SetTimeout(750, syncOutfit)
        end
    end

    return changed
end

local function reset()
    shown = copy(server)
    apply(shown)
end

AddEventHandler("esx:playerLoaded", function(_, _, skin)
    server = type(skin) == "table" and skin or {}
    shown = copy(server)
    lastSkin = copy(server)
    session = nil
    sessionWaiters = {}
end)

ESX.SecureNetEvent("esx:skin:set", function(skin, full)
    if type(skin) ~= "table" then
        return
    end

    if full then
        server = skin
    else
        for key, value in pairs(skin) do
            server[key] = value
        end
    end

    if not session then
        shown = copy(server)
        apply(shown)
        TriggerEvent("esx:skin:applied", shown)
    end
end)

local openEditor

local function flushWaiters(open)
    local waiters = sessionWaiters
    local wantsMenu = false

    sessionWaiters = {}

    for i = 1, #waiters do
        wantsMenu = wantsMenu or waiters[i].menu
        waiters[i].cb(open)
    end

    return wantsMenu
end

local function requestSession(menu, cb)
    if session then
        cb(true)

        if menu and not editorOpen then
            openEditor(true)
        end

        return
    end

    sessionWaiters[#sessionWaiters + 1] = { cb = cb, menu = menu == true }

    if #sessionWaiters > 1 then
        return
    end

    requestToken = requestToken + 1

    local token <const> = requestToken

    TriggerServerEvent("esx:skin:request", menu == true)

    SetTimeout(5000, function()
        if token == requestToken and #sessionWaiters > 0 then
            flushWaiters(false)
        end
    end)
end

ESX.SecureNetEvent("esx:skin:session", function(open, keys, menu)
    if open then
        session = { allowed = ESX.Skin.ResolveKeys(keys) }
        lastSkin = copy(shown)
    else
        session = nil
    end

    local wantsMenu = flushWaiters(open == true)

    TriggerEvent("esx:skin:sessionChanged", open == true)

    if open then
        if (menu or wantsMenu) and not editorOpen then
            openEditor(true)
        end
    elseif editorOpen then
        ESX.UI.Menu.Close("default", GetCurrentResourceName(), "skin")
        ESX.ShowNotification(TranslateCap("skin_session_closed"))
    end
end)

AddEventHandler("esx:onPlayerLogout", function()
    session = nil
    sessionWaiters = {}

    if editorOpen then
        ESX.UI.Menu.Close("default", GetCurrentResourceName(), "skin")
    end
end)

local function submit()
    if session then
        TriggerServerEvent("esx:skin:submit", shown)
        lastSkin = copy(shown)
    end
end

local function closeSession()
    if session then
        TriggerServerEvent("esx:skin:close")
    end
end

local camera

local function setCamera(mode)
    if camera then
        RenderScriptCams(false, true, 300, true, false)
        DestroyCam(camera, false)
        camera = nil
    end

    if not mode then
        return
    end

    local ped = PlayerPedId()
    local height <const> = mode == 0 and 0.65 or mode == 1 and 0.2 or -0.5
    local distance <const> = mode == 0 and 0.7 or mode == 1 and 1.9 or 1.3
    local position = GetOffsetFromEntityInWorldCoords(ped, 0.0, distance, height)
    local target = GetOffsetFromEntityInWorldCoords(ped, 0.0, 0.0, height)

    camera = CreateCamWithParams("DEFAULT_SCRIPTED_CAMERA", position.x, position.y, position.z, 0.0, 0.0, 0.0, 45.0, false, 0)
    PointCamAtCoord(camera, target.x, target.y, target.z)
    SetCamActive(camera, true)
    RenderScriptCams(true, true, 300, true, false)
end

local function maxValue(ped, key)
    for i = 1, #slots do
        local slot = slots[i]

        if slot.drawable == key then
            if slot.prop then
                return GetNumberOfPedPropDrawableVariations(ped, slot.id) - 1
            end

            return GetNumberOfPedDrawableVariations(ped, slot.id) - 1
        elseif slot.texture == key then
            local drawable = shown[slot.drawable] or 0

            if slot.prop then
                return math.max(0, GetNumberOfPedPropTextureVariations(ped, slot.id, drawable) - 1)
            end

            return math.max(0, GetNumberOfPedTextureVariations(ped, slot.id, drawable) - 1)
        end
    end

    for i = 1, #overlays do
        local overlay = overlays[i]

        if overlay.style == key then
            return GetPedHeadOverlayNum(overlay.index) - 1
        elseif overlay.color == key or overlay.color2 == key then
            return (overlay.colorType == 2 and GetNumMakeupColors() or GetNumHairColors()) - 1
        end
    end

    if key == "hair_color_1" or key == "hair_color_2" then
        return GetNumHairColors() - 1
    elseif key == "sex" then
        return 1
    elseif key == "mom" or key == "dad" or key == "face" or key == "skin" then
        return 45
    elseif key == "eye_color" then
        return 31
    end

    return ESX.Skin.Keys[key].max
end

local editorOrder

local function buildOrder()
    local order = { "sex", "mom", "dad", "face_md_weight", "skin_md_weight", "face", "skin" }

    for i = 1, #faceFeatures do
        order[#order + 1] = faceFeatures[i]
    end

    for _, key in ipairs({ "eye_color", "hair_1", "hair_2", "hair_color_1", "hair_color_2" }) do
        order[#order + 1] = key
    end

    for i = 1, #overlays do
        local overlay = overlays[i]

        order[#order + 1] = overlay.style
        order[#order + 1] = overlay.opacity

        if overlay.color then
            order[#order + 1] = overlay.color
        end

        if overlay.color2 then
            order[#order + 1] = overlay.color2
        end
    end

    for i = 1, #slots do
        if slots[i].drawable ~= "hair_1" then
            order[#order + 1] = slots[i].drawable
            order[#order + 1] = slots[i].texture
        end
    end

    return order
end

---@param saveable boolean
---@param submitCb? fun(data: table, menu: table)
---@param cancelCb? fun(data: table, menu: table)
---@param restrict? string[] only these keys are listed
openEditor = function(saveable, submitCb, cancelCb, restrict)
    if not session or not ESX.UI or not ESX.UI.Menu then
        return
    end

    editorOrder = editorOrder or buildOrder()

    local ped = PlayerPedId()
    local listed = restrict and ESX.Skin.ResolveKeys(restrict)
    local labels = settings.Labels or {}
    local elements = {
        { label = TranslateCap("skin_camera"), name = "__camera", value = 1, min = 0, max = 2, type = "slider" },
    }

    for i = 1, #editorOrder do
        local key = editorOrder[i]
        local legacyFace = key == "face" or key == "skin"

        if canPreview(key) and (not listed or listed[key]) and (not legacyFace or shown.mom == nil) then
            elements[#elements + 1] = {
                label = labels[key] or key,
                name = key,
                value = shown[key] or ESX.Skin.DefaultValue(key),
                min = ESX.Skin.Keys[key].min,
                max = maxValue(ped, key),
                type = "slider",
            }
        end
    end

    local legacy <const> = submitCb ~= nil or cancelCb ~= nil

    graceToken = graceToken + 1
    reopening = true
    ESX.UI.Menu.CloseAll()
    reopening = false
    editorOpen = true
    setCamera(1)

    ESX.UI.Menu.Open("default", GetCurrentResourceName(), "skin", {
        title = TranslateCap("skin_menu"),
        align = "top-left",
        elements = elements,
    }, function(data, menu)
        setCamera(nil)

        if saveable then
            submit()
        end

        if submitCb then
            submitCb(data, menu)
        else
            menu.close()
        end
    end, function(data, menu)
        setCamera(nil)
        reset()

        if cancelCb then
            cancelCb(data, menu)
        else
            menu.close()
        end
    end, function(data, menu)
        local key, value = data.current.name, data.current.value

        if key == "__camera" then
            return setCamera(value)
        end

        if not preview({ [key] = value }) then
            return
        end

        local resets = {}

        for i = 1, #slots do
            local slot = slots[i]

            if (slot.drawable == key or key == "sex") and canPreview(slot.texture) then
                resets[slot.texture] = 0
            end
        end

        if next(resets) then
            preview(resets)

            if menu.update then
                local ped = PlayerPedId()

                for textureKey in pairs(resets) do
                    menu.update({ name = textureKey }, { value = 0, max = maxValue(ped, textureKey) })
                end
            end
        end

        if menu.refresh then
            menu.refresh()
        end
    end, function()
        setCamera(nil)

        if reopening then
            return
        end

        editorOpen = false

        if not session then
            return
        end

        if not legacy then
            return closeSession()
        end

        graceToken = graceToken + 1

        local token <const> = graceToken

        SetTimeout(30000, function()
            if token == graceToken and session and not editorOpen then
                closeSession()
            end
        end)
    end)
end

local function openLegacyMenu(saveable, submitCb, cancelCb, restrict)
    requestSession(false, function(opened)
        if opened then
            openEditor(saveable, submitCb, cancelCb, restrict)
        else
            ESX.ShowNotification(TranslateCap("skin_no_session"))
        end
    end)
end

AddEventHandler("esx_skin:openMenu", function(submitCb, cancelCb)
    openLegacyMenu(false, submitCb, cancelCb)
end)

AddEventHandler("esx_skin:openRestrictedMenu", function(submitCb, cancelCb, restrict)
    openLegacyMenu(false, submitCb, cancelCb, restrict)
end)

AddEventHandler("esx_skin:openSaveableMenu", function(submitCb, cancelCb)
    openLegacyMenu(true, submitCb, cancelCb)
end)

AddEventHandler("esx_skin:openSaveableRestrictedMenu", function(submitCb, cancelCb, restrict)
    openLegacyMenu(true, submitCb, cancelCb, restrict)
end)

AddEventHandler("esx_skin:getLastSkin", function(cb)
    cb(copy(lastSkin))
end)

AddEventHandler("esx_skin:setLastSkin", function(skin)
    if type(skin) == "table" then
        lastSkin = copy(skin)
    end
end)

AddEventHandler("skinchanger:getSkin", function(cb)
    cb(copy(shown))
end)

AddEventHandler("skinchanger:loadSkin", function(skin, cb)
    if type(skin) == "table" then
        if next(server) == nil then
            server = copy(skin)
            shown = copy(skin)
        end

        if not preview(skin) then
            apply(shown)
        end
    end

    if cb then
        cb()
    end
end)

AddEventHandler("skinchanger:loadClothes", function(playerSkin, clothesSkin)
    local merged = type(playerSkin) == "table" and copy(playerSkin) or {}

    for key, value in pairs(type(clothesSkin) == "table" and clothesSkin or {}) do
        if ESX.Skin.IsClothesKey(key) then
            merged[key] = value
        end
    end

    preview(merged)
end)

AddEventHandler("skinchanger:change", function(key, value)
    preview({ [key] = value })
end)

AddEventHandler("skinchanger:loadDefaultModel", function(isMale, cb)
    preview({ sex = isMale and 0 or 1 })

    if cb then
        cb()
    end
end)

AddEventHandler("skinchanger:getData", function(cb)
    editorOrder = editorOrder or buildOrder()

    local ped = PlayerPedId()
    local components, maxValues = {}, {}

    for i = 1, #editorOrder do
        local key = editorOrder[i]

        components[i] = { name = key, label = key, value = shown[key] or ESX.Skin.DefaultValue(key), min = ESX.Skin.Keys[key].min }
        maxValues[key] = maxValue(ped, key)
    end

    cb(components, maxValues)
end)

AddEventHandler("playerSpawned", function()
    if ESX.PlayerLoaded and next(shown) then
        apply(shown)
    end
end)

exports("getSkin", function()
    return copy(shown)
end)

exports("getSavedSkin", function()
    return copy(server)
end)

exports("previewSkin", preview)
exports("resetSkin", reset)
exports("submitSkin", submit)
exports("closeSkinSession", closeSession)

exports("isSkinSessionOpen", function()
    return session ~= nil
end)

exports("requestSkinSession", function(cb, menu)
    requestSession(menu, cb or function() end)
end)

exports("openSkinEditor", function(saveable, submitCb, cancelCb, restrict)
    openLegacyMenu(saveable ~= false, submitCb, cancelCb, restrict)
end)

if verify.Enabled == false then
    return
end

local componentSlots, propSlots = {}, {}

for i = 1, #slots do
    local slot = slots[i]

    for _, id in ipairs(slot.prop and (verify.Props or {}) or (verify.Components or {})) do
        if id == slot.id then
            local list = slot.prop and propSlots or componentSlots

            list[#list + 1] = { id = slot.id, index = i }
        end
    end
end

---@param ped number
---@param signature number[]
---@return boolean matches
local function matches(ped, signature)
    local model = math.tointeger(signature[1])

    if not model or not sameModel(GetEntityModel(ped), model) then
        return true
    end

    for i = 1, #slots do
        if type(signature[i * 2]) ~= "number" or type(signature[i * 2 + 1]) ~= "number" then
            return true
        end
    end

    for i = 1, #componentSlots do
        local slot = componentSlots[i]
        local drawable, texture = signature[slot.index * 2], signature[slot.index * 2 + 1]

        if drawable >= 0 and drawable < GetNumberOfPedDrawableVariations(ped, slot.id)
            and texture < GetNumberOfPedTextureVariations(ped, slot.id, drawable)
            and (GetPedDrawableVariation(ped, slot.id) ~= drawable or GetPedTextureVariation(ped, slot.id) ~= texture) then
            return false
        end
    end

    for i = 1, #propSlots do
        local slot = propSlots[i]
        local drawable, texture = signature[slot.index * 2], signature[slot.index * 2 + 1]
        local actual = GetPedPropIndex(ped, slot.id)

        if actual ~= -1 then
            if drawable < 0 then
                return false
            end

            if drawable < GetNumberOfPedPropDrawableVariations(ped, slot.id)
                and (actual ~= drawable or (texture < GetNumberOfPedPropTextureVariations(ped, slot.id, drawable) and GetPedPropTextureIndex(ped, slot.id) ~= texture)) then
                return false
            end
        end
    end

    return true
end

CreateThread(function()
    local interval <const> = verify.Interval or 4000
    local maxDistance <const> = verify.Distance or 40.0
    local maxPlayers <const> = verify.MaxPlayers or 16
    local needed <const> = verify.Strikes or 3
    local strikes = {}
    local cursor = 0

    while true do
        Wait(interval)

        local myPed = PlayerPedId()
        local myCoords = GetEntityCoords(myPed)
        local players = GetActivePlayers()
        local checked = 0

        for step = 1, #players do
            local player = players[(cursor + step - 1) % #players + 1]
            local ped = GetPlayerPed(player)

            if ped ~= 0 and ped ~= myPed and #(GetEntityCoords(ped) - myCoords) <= maxDistance then
                local serverId = GetPlayerServerId(player)
                local signature = Player(serverId).state.skn

                checked = checked + 1

                if type(signature) == "table" and not matches(ped, signature) then
                    strikes[serverId] = (strikes[serverId] or 0) + 1

                    if strikes[serverId] >= needed then
                        strikes[serverId] = 0
                        TriggerServerEvent("esx:skin:report", serverId)
                    end
                else
                    strikes[serverId] = nil
                end

                if checked >= maxPlayers then
                    cursor = (cursor + step) % #players
                    break
                end
            end
        end

        if verify.SelfHeal and not session and ESX.PlayerLoaded and next(shown) and not matches(myPed, ESX.Skin.Signature(shown)) then
            apply(shown)
        end
    end
end)
