if not ESX.Skin.Enabled then
    return
end

local settings = Config.Skin
local edit = settings.Edit or {}
local verify = settings.Verify or {}

local base = {}
local outfits = {}
local shown = {}
local sessions = {}
local signatures = {}
local wornItems = {}
local reports = {}
local signatureLists = {}
local closedAt = {}
local reportHistory = {}

local function copy(source)
    local result = {}

    for key, value in pairs(source) do
        result[key] = value
    end

    return result
end

---@param playerId number
---@param skipClient? boolean leave out the layer the client set on its own
local function effective(playerId, skipClient)
    local skin = copy(base[playerId] or {})
    local layers = outfits[playerId]

    if layers then
        for i = 1, #layers do
            if not skipClient or layers[i].name ~= "client" then
                for key, value in pairs(layers[i].data) do
                    skin[key] = value
                end
            end
        end
    end

    return skin
end

local function encodeSignature(value)
    if value == false then
        return "session"
    end

    if type(value) ~= "table" then
        return nil
    end

    local parts = {}

    for i = 1, #value do
        local number = math.tointeger(value[i])

        if not number then
            return nil
        end

        parts[i] = number
    end

    return table.concat(parts, ",")
end

local function publish(playerId, skin)
    local value, signature = false, "session"

    if not sessions[playerId] then
        value = ESX.Skin.Signature(skin or effective(playerId))

        for i = 1, #value do
            value[i] = math.tointeger(value[i]) or math.floor(tonumber(value[i]) or 0)
        end

        signature = encodeSignature(value)
    end

    if signatures[playerId] ~= signature then
        signatures[playerId] = signature
        signatureLists[playerId] = value
        Player(playerId).state:set("skn", value, true)
    end
end

AddStateBagChangeHandler("skn", nil, function(bagName, _, value)
    local playerId = GetPlayerFromStateBagName(bagName)
    local expected = playerId ~= 0 and signatures[playerId]

    if not expected or encodeSignature(value) == expected then
        return
    end

    SetTimeout(0, function()
        if signatures[playerId] == expected and Core.Limit(playerId, "skinBag", 5, 10000) then
            Player(playerId).state:set("skn", signatureLists[playerId], true)
            Core.Flag(playerId, "statebag", "skn")
        end
    end)
end)

---@param playerId number
---@param full? boolean send the whole appearance instead of the changed keys
local function push(playerId, full)
    local skin = effective(playerId)
    local previous = shown[playerId]

    shown[playerId] = skin
    publish(playerId, skin)

    if full or not previous then
        return TriggerClientEvent("esx:skin:set", playerId, skin, true)
    end

    local delta, changed = {}, false

    for key, value in pairs(skin) do
        if previous[key] ~= value then
            delta[key] = value
            changed = true
        end
    end

    for key in pairs(previous) do
        if skin[key] == nil then
            delta[key] = ESX.Skin.DefaultValue(key)
            changed = true
        end
    end

    if changed then
        TriggerClientEvent("esx:skin:set", playerId, delta, false)
    end
end

local function persist(xPlayer)
    MySQL.update("UPDATE users SET skin = ? WHERE identifier = ?", { json.encode(base[xPlayer.source]), xPlayer.identifier })
end

local function findLayer(playerId, name)
    local layers = outfits[playerId]

    if layers then
        for i = 1, #layers do
            if layers[i].name == name then
                return i, layers
            end
        end
    end
end

---@param playerId number
---@return table? skin saved skin without temporary outfits
function Core.GetPlayerSkin(playerId)
    return base[playerId] and copy(base[playerId]) or nil
end

---@param playerId number
---@return table? appearance saved skin with every temporary outfit applied
function Core.GetPlayerAppearance(playerId)
    return base[playerId] and effective(playerId) or nil
end

---@param playerId number
---@param skin table replaces the saved skin, or is merged into it when merge is true
---@param save? boolean default true
---@param merge? boolean
---@return boolean
function Core.SetPlayerSkin(playerId, skin, save, merge)
    local xPlayer = ESX.Players[playerId]

    if not xPlayer or not base[playerId] or type(skin) ~= "table" then
        return false
    end

    local clean = ESX.Skin.Sanitize(skin)

    if merge then
        for key, value in pairs(clean) do
            base[playerId][key] = value
        end
    else
        if clean.sex == nil then
            clean.sex = base[playerId].sex or 0
        end

        base[playerId] = clean
    end

    if save ~= false then
        persist(xPlayer)
    end

    push(playerId)
    TriggerEvent("esx:skin:changed", playerId, "skin")

    return true
end

--@ Writes the saved skin of a player now, for scripts that changed it with save = false and have to know that it is written
---@param playerId number
---@param cb fun(saved: boolean)
function Core.SavePlayerSkin(playerId, cb)
    local xPlayer = ESX.Players[playerId]

    if not xPlayer or not base[playerId] then
        return cb(false)
    end

    local values <const> = { json.encode(base[playerId]), xPlayer.identifier }

    CreateThread(function()
        local ok, rows = pcall(MySQL.update.await, "UPDATE users SET skin = ? WHERE identifier = ?", values)

        cb(ok and rows ~= nil)
    end)
end

---@param playerId number
---@param name string layer name, a layer set again replaces itself and moves on top
---@param data table? skin keys to override, nil removes the layer
---@return boolean
function Core.SetPlayerOutfit(playerId, name, data)
    if not base[playerId] or type(name) ~= "string" then
        return false
    end

    local index, layers = findLayer(playerId, name)

    if index then
        table.remove(layers, index)
    end

    if type(data) == "table" then
        local clean = ESX.Skin.Sanitize(data)

        clean.model = nil

        if next(clean) then
            layers = layers or {}
            outfits[playerId] = layers
            layers[#layers + 1] = { name = name, data = clean }
        end
    elseif not index then
        return false
    end

    push(playerId)
    TriggerEvent("esx:skin:changed", playerId, "outfit", name)

    return true
end

---@param playerId number
---@param name string
---@return boolean
function Core.HasPlayerOutfit(playerId, name)
    return findLayer(playerId, name) ~= nil
end

---@param playerId number
function Core.ClearPlayerOutfits(playerId)
    if outfits[playerId] then
        outfits[playerId] = nil
        wornItems[playerId] = nil
        push(playerId)
        TriggerEvent("esx:skin:changed", playerId, "outfit")
    end
end

---@param playerId number
---@param options? { keys?: 'all'|'clothes'|'face'|string[], time?: number, menu?: boolean, save?: boolean, submit?: boolean } submit = false only lets the client look, the resource that opened it saves
---@return boolean
function Core.OpenSkinSession(playerId, options)
    if not base[playerId] then
        return false
    end

    options = options or {}

    local submits <const> = options.submit ~= false

    sessions[playerId] = {
        expires = os.time() + (options.time or edit.Time or 600),
        allowed = ESX.Skin.ResolveKeys(options.keys),
        keys = options.keys,
        save = options.save ~= false,
        submits = submits,
        baseline = effective(playerId),
    }

    publish(playerId)
    TriggerClientEvent("esx:skin:session", playerId, true, options.keys or "all", options.menu == true and submits)

    return true
end

---@param playerId number
function Core.CloseSkinSession(playerId)
    if sessions[playerId] then
        sessions[playerId] = nil
        closedAt[playerId] = GetGameTimer()
        TriggerClientEvent("esx:skin:session", playerId, false)
        push(playerId, true)
    end
end

---@param playerId number
---@return boolean
function Core.IsSkinSessionOpen(playerId)
    local session = sessions[playerId]

    return session ~= nil and session.expires > os.time()
end

---@param playerId number
---@return number? model unsigned hash of the ped model the player must have, nil while it cannot be judged
function Core.GetExpectedPedModel(playerId)
    if not shown[playerId] or sessions[playerId] then
        return nil
    end

    return joaat(ESX.Skin.GetModel(shown[playerId])) & 0xFFFFFFFF
end

---@param xPlayer table
---@param saved table? skin column of the character
---@return table appearance sent to the client with esx:playerLoaded
function Core.InitPlayerSkin(xPlayer, saved)
    local playerId = xPlayer.source
    local isNew = type(saved) ~= "table" or (saved.tshirt_1 == nil and saved.torso_1 == nil and saved.face == nil and saved.mom == nil)
    local skin = ESX.Skin.Sanitize(type(saved) == "table" and saved or {})

    if isNew then
        local sex = skin.sex == 1 and 1 or 0

        skin = ESX.Skin.Sanitize(settings.Default or {})
        skin.sex = sex
    end

    if sessions[playerId] then
        TriggerClientEvent("esx:skin:session", playerId, false)
    end

    base[playerId] = skin
    outfits[playerId] = nil
    wornItems[playerId] = nil
    sessions[playerId] = nil
    closedAt[playerId] = nil
    reports[playerId] = nil
    shown[playerId] = effective(playerId)
    signatures[playerId] = nil
    publish(playerId, shown[playerId])

    if isNew and edit.NewCharacter ~= false then
        SetTimeout(3000, function()
            if ESX.Players[playerId] ~= xPlayer then
                return
            end

            --@ A resource with a character creator of its own cancels this event and opens the session itself
            TriggerEvent("esx:skin:newCharacter", playerId)

            if not WasEventCanceled() then
                Core.OpenSkinSession(playerId, { keys = "all", menu = edit.NewCharacterMenu ~= false })
            end
        end)
    end

    return shown[playerId]
end

Core.RegisterPlayerMethod("getSkin", function(self)
    return Core.GetPlayerSkin(self.source)
end)

Core.RegisterPlayerMethod("getAppearance", function(self)
    return Core.GetPlayerAppearance(self.source)
end)

Core.RegisterPlayerMethod("setSkin", function(self, skin, save)
    return Core.SetPlayerSkin(self.source, skin, save, false)
end)

Core.RegisterPlayerMethod("updateSkin", function(self, skin, save)
    return Core.SetPlayerSkin(self.source, skin, save, true)
end)

Core.RegisterPlayerMethod("setOutfit", function(self, name, data)
    return Core.SetPlayerOutfit(self.source, name, data)
end)

Core.RegisterPlayerMethod("removeOutfit", function(self, name)
    return Core.SetPlayerOutfit(self.source, name, nil)
end)

Core.RegisterPlayerMethod("hasOutfit", function(self, name)
    return Core.HasPlayerOutfit(self.source, name)
end)

Core.RegisterPlayerMethod("clearOutfits", function(self)
    Core.ClearPlayerOutfits(self.source)
end)

Core.RegisterPlayerMethod("openSkinEditor", function(self, options)
    options = options or {}

    if options.menu == nil then
        options.menu = true
    end

    return Core.OpenSkinSession(self.source, options)
end)

Core.RegisterPlayerMethod("closeSkinEditor", function(self)
    Core.CloseSkinSession(self.source)
end)

exports("getPlayerSkin", Core.GetPlayerSkin)
exports("getPlayerAppearance", Core.GetPlayerAppearance)
exports("setPlayerSkin", function(playerId, skin, save)
    return Core.SetPlayerSkin(playerId, skin, save, false)
end)
exports("updatePlayerSkin", function(playerId, skin, save)
    return Core.SetPlayerSkin(playerId, skin, save, true)
end)
exports("savePlayerSkin", Core.SavePlayerSkin)
exports("setPlayerOutfit", Core.SetPlayerOutfit)
exports("removePlayerOutfit", function(playerId, name)
    return Core.SetPlayerOutfit(playerId, name, nil)
end)
exports("hasPlayerOutfit", Core.HasPlayerOutfit)
exports("clearPlayerOutfits", Core.ClearPlayerOutfits)
exports("openSkinSession", Core.OpenSkinSession)
exports("closeSkinSession", Core.CloseSkinSession)
exports("isSkinSessionOpen", Core.IsSkinSessionOpen)

local function inEditZone(playerId)
    local ped = GetPlayerPed(playerId)

    if ped == 0 then
        return nil
    end

    local coords = GetEntityCoords(ped)

    for i = 1, #(edit.Zones or {}) do
        local zone = edit.Zones[i]

        if #(coords - zone.coords) <= (zone.radius or 10.0) then
            return zone
        end
    end

    if edit.Anywhere then
        return { keys = "all" }
    end

    return nil
end

RegisterNetEvent("esx:skin:request", function(menu)
    local playerId = source

    if not base[playerId] or not Core.Limit(playerId, "skin", 3, 2000) then
        return
    end

    if Core.IsSkinSessionOpen(playerId) then
        local session = sessions[playerId]

        return TriggerClientEvent("esx:skin:session", playerId, true, session.keys or "all", menu == true and session.submits)
    end

    local zone = inEditZone(playerId)

    if not zone then
        return TriggerClientEvent("esx:skin:session", playerId, false)
    end

    Core.OpenSkinSession(playerId, { keys = zone.keys, menu = menu == true })
end)

local legacySkinSave <const> = Config.Compat and Config.Compat.LegacySkinSave == true
local clothesKeys <const> = ESX.Skin.ResolveKeys("clothes")

---@param playerId number
---@param skin table
---@param legacy boolean sent by a resource written for esx_skin
local function submit(playerId, skin, legacy)
    local xPlayer = ESX.Players[playerId]

    if not xPlayer or not base[playerId] or type(skin) ~= "table" or not Core.Limit(playerId, "skinSubmit", 3, 2000) then
        return
    end

    local session = sessions[playerId]
    local single = false

    if not session then
        local zone = legacy and inEditZone(playerId)
        local allowed

        if zone then
            allowed = ESX.Skin.ResolveKeys(zone.keys)
        elseif legacy and legacySkinSave then
            allowed = clothesKeys
        else
            if GetGameTimer() - (closedAt[playerId] or -100000) > 60000 then
                Core.Flag(playerId, "skinSubmit", "skin sent without an open edit session")
            end

            TriggerClientEvent("esx:skin:session", playerId, false)

            return push(playerId, true)
        end

        session = { allowed = allowed, baseline = effective(playerId, true), save = true }
        single = true
    elseif not session.submits then
        return
    end

    local clean = ESX.Skin.Sanitize(skin, session.allowed)
    local index, layers = findLayer(playerId, "client")
    local clientLayer = index and layers[index].data
    local changed = false

    clean.model = nil

    for key, value in pairs(clean) do
        local before = session.baseline[key]

        if before == nil then
            before = ESX.Skin.DefaultValue(key)
        end

        if value ~= before then
            base[playerId][key] = value
            session.baseline[key] = value
            changed = true

            if clientLayer then
                clientLayer[key] = nil
            end
        end
    end

    if clientLayer and next(clientLayer) == nil then
        table.remove(layers, index)
    end

    if changed and session.save then
        persist(xPlayer)
    end

    if single then
        push(playerId)
    elseif legacy then
        Core.CloseSkinSession(playerId)
    else
        shown[playerId] = effective(playerId)
    end

    TriggerEvent("esx:skin:changed", playerId, "skin")
end

RegisterNetEvent("esx:skin:submit", function(skin)
    submit(source, skin, false)
end)

RegisterNetEvent("esx_skin:save", function(skin)
    submit(source, skin, true)
end)

RegisterNetEvent("esx:skin:close", function()
    Core.CloseSkinSession(source)
end)

local clientOutfits <const> = settings.ClientOutfits == "clothes"

RegisterNetEvent("esx:skin:outfit", function(data)
    local playerId = source

    if not base[playerId] or sessions[playerId] then
        return
    end

    if not Core.Limit(playerId, "skinOutfit", 4, 700) then
        if Core.Limit(playerId, "skinResync", 1, 5000) then
            push(playerId, true)
        end

        return
    end

    if not clientOutfits or type(data) ~= "table" then
        return push(playerId, true)
    end

    local clean = ESX.Skin.Sanitize(data, ESX.Skin.ResolveKeys("clothes"))
    local index, layers = findLayer(playerId, "client")

    if index then
        table.remove(layers, index)
    end

    local under = effective(playerId)

    for key, value in pairs(clean) do
        if under[key] == value or (under[key] == nil and value == 0) then
            clean[key] = nil
        end
    end

    if next(clean) then
        layers = layers or {}
        outfits[playerId] = layers
        layers[#layers + 1] = { name = "client", data = clean }
    end

    push(playerId)
    TriggerEvent("esx:skin:changed", playerId, "clientOutfit", nil, clean)
end)

RegisterNetEvent("esx:skin:report", function(target)
    local reporter = source

    if verify.Enabled == false or type(target) ~= "number" or target == reporter or not Core.Limit(reporter, "skinReport", 3, 3000) then
        return
    end

    if not ESX.Players[reporter] or not shown[target] or sessions[target] then
        return
    end

    local reporterPed, targetPed = GetPlayerPed(reporter), GetPlayerPed(target)

    if reporterPed == 0 or targetPed == 0 or GetPlayerRoutingBucket(reporter) ~= GetPlayerRoutingBucket(target)
        or #(GetEntityCoords(reporterPed) - GetEntityCoords(targetPed)) > (verify.Distance or 40.0) * 2 then
        return
    end

    local now = os.time()
    local witness = ESX.Players[reporter].identifier
    local history = reportHistory[witness]

    if not history or now - history.at > 600 then
        history = { at = now, count = 0, targets = {} }
        reportHistory[witness] = history
    end

    if not history.targets[target] then
        history.targets[target] = true
        history.count = history.count + 1

        if history.count == (verify.MaxTargets or 5) + 1 then
            Core.Flag(reporter, "skinReport", "reported the appearance of too many players")
        end
    end

    if history.count > (verify.MaxTargets or 5) then
        return
    end

    local entry = reports[target]

    if not entry or now - entry.at > (verify.Window or 120) then
        entry = { at = now, witnesses = {}, count = 0 }
        reports[target] = entry
    end

    if entry.witnesses[witness] or (entry.notBefore and now < entry.notBefore) then
        return
    end

    entry.witnesses[witness] = true
    entry.count = entry.count + 1

    if entry.count < (verify.Witnesses or 2) then
        return
    end

    if not entry.resynced then
        entry.resynced = true
        entry.witnesses = {}
        entry.count = 0
        entry.at = now
        entry.notBefore = now + math.ceil((verify.Interval or 4000) * (verify.Strikes or 3) / 1000) - 2

        return push(target, true)
    end

    reports[target] = nil
    Core.Flag(target, "skin", ("appearance differs from the server, %d witnesses"):format(entry.count))
    push(target, true)
end)

ESX.RegisterServerCallback("esx_skin:getPlayerSkin", function(playerId, cb)
    local xPlayer = ESX.Players[playerId]

    if not xPlayer or not base[playerId] then
        return cb(nil, nil)
    end

    local job = ESX.Jobs[xPlayer.job.name]
    local grade = job and job.grades[tostring(xPlayer.job.grade)]
    local jobSkin = { skin_male = {}, skin_female = {} }

    if grade then
        jobSkin.skin_male = type(grade.skin_male) == "string" and json.decode(grade.skin_male) or grade.skin_male or {}
        jobSkin.skin_female = type(grade.skin_female) == "string" and json.decode(grade.skin_female) or grade.skin_female or {}
    end

    cb(copy(base[playerId]), jobSkin)
end)

ESX.RegisterServerCallback("esx:skin:get", function(playerId, cb)
    cb(Core.GetPlayerAppearance(playerId))
end)

local presets = settings.Outfits or {}

local function itemCount(xPlayer, itemName)
    local item = xPlayer.inventory[itemName]

    return item and item.count or 0
end

local meets <const> = Core.MeetsRequirement

---@param playerId number
---@param name string key in Config.Skin.Outfits
---@return boolean allowed
---@return string? reason 'unknown' | 'job' | 'grade' | 'duty' | 'group' | 'rank' | 'item' | 'meta' | 'any'
function Core.CanWearOutfit(playerId, name)
    local xPlayer = ESX.Players[playerId]
    local preset = presets[name]

    if not xPlayer or not preset or not base[playerId] then
        return false, "unknown"
    end

    return meets(xPlayer, preset.require)
end

---@param playerId number
---@param name string
---@return boolean worn
---@return string? reason
function Core.WearOutfit(playerId, name)
    local allowed, reason = Core.CanWearOutfit(playerId, name)

    if not allowed then
        return false, reason
    end

    local preset = presets[name]
    local data = preset.data or (base[playerId].sex == 1 and preset.female or preset.male)

    if type(data) ~= "table" then
        return false, "unknown"
    end

    local layer = preset.layer or name
    local worn = wornItems[playerId] or {}

    wornItems[playerId] = worn
    worn[layer] = name

    return Core.SetPlayerOutfit(playerId, layer, data)
end

---@param playerId number
---@param name string
---@return boolean removed
function Core.TakeOffOutfit(playerId, name)
    local preset = presets[name]
    local worn = wornItems[playerId]
    local layer = preset and (preset.layer or name)

    if not worn or not layer or worn[layer] ~= name then
        return false
    end

    worn[layer] = nil

    return Core.SetPlayerOutfit(playerId, layer, nil)
end

---@param playerId number
---@return table<string, string> worn layer name to outfit name
function Core.GetWornOutfits(playerId)
    return copy(wornItems[playerId] or {})
end

---@param playerId number
---@return string[] names every configured outfit the player may wear right now
function Core.GetWearableOutfits(playerId)
    local names = {}

    for name in pairs(presets) do
        if Core.CanWearOutfit(playerId, name) then
            names[#names + 1] = name
        end
    end

    table.sort(names)

    return names
end

local function recheck(playerId)
    local xPlayer = ESX.Players[playerId]
    local worn = wornItems[playerId]

    if not xPlayer or not worn then
        return
    end

    local lost = {}

    for _, name in pairs(worn) do
        local preset = presets[name]

        if preset and preset.strict ~= false
            and (not meets(xPlayer, preset.require) or (preset.item and not preset.consume and itemCount(xPlayer, preset.item) < 1)) then
            lost[#lost + 1] = name
        end
    end

    for i = 1, #lost do
        Core.TakeOffOutfit(playerId, lost[i])
    end
end

for name, preset in pairs(presets) do
    if preset.item then
        ESX.RegisterUsableItem(preset.item, function(playerId)
            local xPlayer = ESX.Players[playerId]

            if not xPlayer or not base[playerId] or sessions[playerId] or not Core.Limit(playerId, "skinItem", 2, 1000) then
                return
            end

            if Core.TakeOffOutfit(playerId, name) then
                return
            end

            local allowed = Core.CanWearOutfit(playerId, name)

            if not allowed then
                return xPlayer.showNotification(TranslateCap("skin_outfit_denied"))
            end

            if preset.consume and not xPlayer.removeInventoryItem(preset.item, 1) then
                return
            end

            Core.WearOutfit(playerId, name)
        end)
    end
end

AddEventHandler("esx:onRemoveInventoryItem", function(playerId)
    if wornItems[playerId] then
        recheck(playerId)
    end
end)

for _, eventName in ipairs({ "esx:setJob", "esx:setDuty", "esx:rankChanged", "esx:setGroup" }) do
    AddEventHandler(eventName, function(playerId)
        if type(source) ~= "number" and type(playerId) == "number" and wornItems[playerId] then
            recheck(playerId)
        end
    end)
end

Core.RegisterPlayerMethod("canWearOutfit", function(self, name)
    return Core.CanWearOutfit(self.source, name)
end)

Core.RegisterPlayerMethod("wearOutfit", function(self, name)
    return Core.WearOutfit(self.source, name)
end)

Core.RegisterPlayerMethod("takeOffOutfit", function(self, name)
    return Core.TakeOffOutfit(self.source, name)
end)

Core.RegisterPlayerMethod("getWornOutfits", function(self)
    return Core.GetWornOutfits(self.source)
end)

exports("canWearOutfit", Core.CanWearOutfit)
exports("wearOutfit", Core.WearOutfit)
exports("takeOffOutfit", Core.TakeOffOutfit)
exports("getWornOutfits", Core.GetWornOutfits)
exports("getWearableOutfits", Core.GetWearableOutfits)

CreateThread(function()
    while true do
        Wait(30000)

        local now = os.time()
        local expired = {}

        for playerId, session in pairs(sessions) do
            if session.expires <= now then
                expired[#expired + 1] = playerId
            end
        end

        for i = 1, #expired do
            Core.CloseSkinSession(expired[i])
        end

        for witness, history in pairs(reportHistory) do
            if now - history.at > 600 then
                reportHistory[witness] = nil
            end
        end
    end
end)

local function forget(playerId)
    base[playerId] = nil
    outfits[playerId] = nil
    shown[playerId] = nil
    sessions[playerId] = nil
    signatures[playerId] = nil
    signatureLists[playerId] = nil
    wornItems[playerId] = nil
    reports[playerId] = nil
    closedAt[playerId] = nil
end

AddEventHandler("playerDropped", function()
    forget(source)
end)

AddEventHandler("esx:playerDropped", function(playerId)
    if type(source) ~= "number" and type(playerId) == "number" then
        forget(playerId)
    end
end)

local commands = settings.Commands or {}

if commands.skin then
    ESX.RegisterCommand(commands.skin, "admin", function(xPlayer, args)
        local target = args.playerId and ESX.Players[tonumber(args.playerId)] or xPlayer

        if target then
            Core.OpenSkinSession(target.source, { keys = "all", menu = true })
        end
    end, false, {
        help = TranslateCap("command_skin"),
        arguments = {
            { name = "playerId", help = TranslateCap("commandgeneric_playerid"), type = "any" },
        },
    })
end

if commands.reload then
    ESX.RegisterCommand(commands.reload, "user", function(xPlayer)
        if xPlayer and Core.Limit(xPlayer.source, "skinReload", 1, 10000) then
            push(xPlayer.source, true)
        end
    end, false, { help = TranslateCap("command_reloadskin") })
end
