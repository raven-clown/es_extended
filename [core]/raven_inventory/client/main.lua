local ESX = exports.es_extended:getSharedObject()

Inv = {
    open = false,
    kind = "self",
    blocked = false,
    container = nil,
    clientUse = {},
}

local GAME <const> = Config.Locale.GAME
local CORE_TYPE <const> = { items = "item_standard", accounts = "item_account", weapon = "item_weapon" }
local FAV_PREFIX <const> = "raven_inventory:fav:"

local function playerData()
    return ESX.GetPlayerData() or {}
end

local dead = ESX.IsPlayerLoaded() and playerData().dead == true

AddEventHandler("esx:setPlayerData", function(key, val)
    if key == "dead" and GetInvokingResource() == "es_extended" then
        dead = val == true
    end
end)

function Inv.IsDead()
    return dead
end

function Inv.BuildList(source)
    local list, n = {}, 0

    for _, v in ipairs(source.accounts or {}) do
        if not Config.HiddenAccounts[v.name] and (v.money or 0) > 0 then
            n = n + 1
            list[n] = { name = v.name, label = v.label or v.name, count = v.money, type = "accounts", category = Config.AccountCategory[v.name] or "accounts" }
        end
    end

    for _, v in pairs(source.inventory or {}) do
        if (v.count or 0) > 0 then
            n = n + 1
            list[n] = { name = v.name, label = v.label or v.name, count = v.count, type = "items", category = Config.ItemCategory[v.name] or "items" }
        end
    end

    for _, v in ipairs(source.loadout or {}) do
        n = n + 1
        list[n] = {
            name = v.name,
            label = v.label or ESX.GetWeaponLabel(v.name) or v.name,
            count = v.ammo or 0,
            type = "weapon",
            category = Config.WeaponCategory[v.name] or "combat",
        }
    end

    return list
end

function Inv.Mine()
    return Inv.BuildList(playerData())
end

function Inv.Find(name, kind, data)
    data = data or playerData()

    if kind == "accounts" then
        for _, v in ipairs(data.accounts or {}) do
            if v.name == name then
                return v.money or 0, true
            end
        end
    elseif kind == "weapon" then
        for _, v in ipairs(data.loadout or {}) do
            if v.name == name then
                return v.ammo or 0, true
            end
        end
    else
        for _, v in pairs(data.inventory or {}) do
            if v.name == name then
                return v.count or 0, (v.count or 0) > 0
            end
        end
    end

    return 0, false
end

local function favorites()
    local out, handle = {}, StartFindKvp(FAV_PREFIX)

    if handle and handle ~= -1 then
        while true do
            local key = FindKvp(handle)
            if not key then
                break
            end
            out[#out + 1] = key:sub(#FAV_PREFIX + 1)
        end
        EndFindKvp(handle)
    end

    return out
end

local function uiConfig()
    return {
        filters = Config.Filters,
        resetFilter = Config.ResetFilterOnClose,
        order = Config.CategoryOrder,
        actions = { items = Config.ItemActions, accounts = Config.AccountActions, weapon = Config.WeaponActions },
        noCount = Config.ItemsNoCount,
        noAmmo = Config.NoAmmoWeapons,
        dropCountdown = Config.DropCountdown,
        imagePath = Config.ImagePath,
        imageExt = Config.ImageExtension,
        slots = Config.Shortcuts.enabled and Config.Shortcuts.slots or 0,
        locale = Config.Locale.UI,
    }
end

local refreshQueued, stale, hotbarUntil = false, false, 0
local sent = { items = {}, sec = {} }
local shownTitle = nil

local function fullList(target, list)
    sent[target] = StoreView.index(list)
    return list
end

local function patchList(target, list)
    local now, set, del = StoreView.diff(sent[target], list)
    sent[target] = now
    if #set > 0 or #del > 0 then
        SendNUIMessage({ action = "patch", list = target, set = set, del = del })
    end
end

local function pushItems()
    stale = false
    patchList("items", Inv.Mine())
end

local catalog, catalogVersion = nil, nil

local function refreshCatalog()
    if catalogVersion ~= GlobalState["esx:items"] then
        local ok, fresh, version = pcall(exports.es_extended.GetItemCatalog, exports.es_extended, catalogVersion)
        if ok and fresh then
            catalog, catalogVersion = fresh, version
        end
    end
end

local function itemLabel(name)
    local def = catalog and catalog[name]
    return def and def[1]
end

local function accountLabel(name)
    for _, v in ipairs(playerData().accounts or {}) do
        if v.name == name then
            return v.label
        end
    end
end

local function storeList(state)
    refreshCatalog()
    return Inv.BuildList(StoreView.source(state, itemLabel, accountLabel))
end

function Inv.Refresh()
    if refreshQueued then
        return
    end

    refreshQueued = true

    SetTimeout(50, function()
        refreshQueued = false
        if Inv.open or GetGameTimer() < hotbarUntil then
            pushItems()
        else
            stale = true
        end
    end)
end

function Inv.HotbarShown(ms)
    hotbarUntil = math.max(hotbarUntil, GetGameTimer() + ms + 600)
    if stale then
        pushItems()
    end
end

function Inv.Close()
    SendNUIMessage({ action = "close" })
end

local function canOpen(kind)
    if not ESX.IsPlayerLoaded() or Inv.open or Inv.blocked or dead then
        return false
    end

    return Config.Hooks.CanOpen(kind) ~= false
end

local function garageUp()
    return Config.Keys.enabled and GetResourceState(Config.Keys.resource) == "started"
end

local function askKeys()
    if garageUp() then
        TriggerServerEvent(Config.Keys.resource .. ":keys")
    end
end

local function show(kind, payload)
    payload.items = fullList("items", Inv.Mine())
    stale = false
    payload.favorites = favorites()
    SendNUIMessage(payload)
    SetNuiFocus(true, true)
    Inv.kind = kind
    Inv.open = true
    askKeys()
    Config.Hooks.Opened(kind)
end

RegisterNetEvent("raven_inventory:keys", function(data)
    if type(data) ~= "table" or type(data.keys) ~= "table" then
        return
    end
    for _, k in ipairs(data.keys) do
        local model = tonumber(k.model)
        if model then
            k.display = GetDisplayNameFromVehicleModel(model)
            local label = k.display and GetLabelText(k.display)
            k.label = (label and label ~= "NULL") and label or k.display
        end
    end
    SendNUIMessage({ action = "keys", data = data })
end)

RegisterNetEvent("raven_inventory:keyInfo", function(data)
    if type(data) == "table" and Inv.open then
        SendNUIMessage({ action = "keyInfo", data = data })
    end
end)

RegisterNetEvent("raven_garage:changed", function()
    if Inv.open then
        askKeys()
    end
end)

local targetInRange

RegisterNUICallback("keyAction", function(data, cb)
    cb({ ok = true })
    local action, plate = tostring(data.action or ""), data.plate
    if Inv.blocked or not garageUp() or type(plate) ~= "string" then
        return
    end
    if action ~= "give" and action ~= "rent" and action ~= "info" then
        return
    end
    local value = nil
    if type(data.value) == "table" then
        value = {
            target = tonumber(data.value.target),
            hours = tonumber(data.value.hours),
            price = tonumber(data.value.price),
        }
        if value.target and GetPlayerFromServerId(value.target) == -1 then
            return ESX.ShowNotification(GAME.no_player_id, "error")
        end
    end
    TriggerServerEvent(Config.Keys.resource .. ":keyAction", action, plate, value)
end)

local function openSecondary(kind, items, block, title, label, icon)
    shownTitle = title and string.upper(title) or ""
    show(kind, {
        action = "secondary",
        sec = fullList("sec", items or {}),
        block = block or {},
        title = shownTitle,
        label = label,
        icon = icon,
    })
end

ESX.RegisterInput(Config.Open.command, GAME.open_inventory, "keyboard", Config.Open.key, function()
    if canOpen("self") then
        show("self", { action = "open" })
    end
end)

local function bound()
    local rules = GlobalState["esx:itemRules"] or {}
    local out = { items = {}, weapon = {} }
    for name, r in pairs(rules.item or {}) do
        if r.give ~= "any" or r.drop ~= "any" then
            out.items[name] = { give = r.give == "any", drop = r.drop == "any" }
        end
    end
    for name, r in pairs(rules.weapon or {}) do
        if r.give ~= "any" or r.drop ~= "any" then
            out.weapon[name] = { give = r.give == "any", drop = r.drop == "any" }
        end
    end
    return out
end

local function sendBound()
    SendNUIMessage({ action = "bound", data = bound() })
end

AddStateBagChangeHandler("esx:itemRules", "global", function()
    SetTimeout(0, sendBound)
end)

RegisterNetEvent("raven_inventory:expiry", function(data)
    if type(data) ~= "table" or not data.now then
        return
    end
    SendNUIMessage({
        action = "expiry",
        now = data.now,
        warn = data.warn,
        items = data.item or {},
        weapon = data.weapon or {},
    })
end)

local function init()
    stale = false
    SendNUIMessage({ action = "init", config = uiConfig(), favorites = favorites(), items = fullList("items", Inv.Mine()) })
    sendBound()
    TriggerServerEvent("raven_expire:request")
    Inv.LoadShortcuts()
end

RegisterNetEvent("esx:playerLoaded", function(xPlayer)
    dead = type(xPlayer) == "table" and xPlayer.dead == true
    SetTimeout(1000, init)
end)

AddEventHandler("onClientResourceStart", function(name)
    if name == GetCurrentResourceName() and ESX.IsPlayerLoaded() then
        SetTimeout(1000, init)
    end
end)

AddEventHandler("esx:addInventoryItem", Inv.Refresh)
AddEventHandler("esx:removeInventoryItem", Inv.Refresh)
RegisterNetEvent("esx:setAccountMoney", Inv.Refresh)
RegisterNetEvent("esx:addLoadoutItem", Inv.Refresh)
RegisterNetEvent("esx:removeLoadoutItem", Inv.Refresh)

AddEventHandler("esx:onPlayerDeath", function()
    if Inv.open then
        Inv.Close()
    end
end)

function targetInRange(targetId)
    local players = ESX.Game.GetPlayersInArea(GetEntityCoords(PlayerPedId()), Config.GiveDistance)
    local me = PlayerId()

    for i = 1, #players do
        if players[i] ~= me and GetPlayerServerId(players[i]) == targetId then
            return true
        end
    end

    return false
end

function Inv.UseEntry(item)
    if Inv.blocked or type(item) ~= "table" or type(item.name) ~= "string" then
        return
    end

    if item.type == "weapon" then
        return Inv.UseWeapon(item.name)
    end

    if (item.type or "items") ~= "items" then
        return
    end

    local _, owned = Inv.Find(item.name, "items")
    if not owned then
        return
    end

    local handler = Inv.clientUse[item.name]
    if (handler and handler(item.name) == true) or Config.Hooks.ClientUse(item.name) == true then
        return
    end

    TriggerServerEvent("esx:useItem", item.name)

    if Config.CloseOnUse[item.name] and Inv.open then
        Inv.Close()
    end
end

local function amountOf(item)
    local amount = tonumber(item.amount)
    if not amount or amount ~= amount or amount < 1 then
        return nil
    end
    return math.floor(amount)
end

RegisterNUICallback("action", function(data, cb)
    cb({ ok = true })

    local action = tostring(data.action or "")
    local item = type(data.item) == "table" and data.item or {}

    if Inv.blocked then
        return
    end

    if action == "shortcut" or action == "shortcut_move" or action == "shortcut_remove" then
        return Inv.ShortcutAction(action, item)
    end

    if action == "use" then
        return Inv.UseEntry(item)
    end

    local coreType = CORE_TYPE[item.type or "items"]
    if not coreType or type(item.name) ~= "string" then
        return
    end

    local amount = amountOf(item)

    if action == "drop" then
        if coreType == "item_weapon" or amount then
            TriggerServerEvent("esx:removeInventoryItem", coreType, item.name, amount or 0)
        end
    elseif action == "give" then
        local target = tonumber(item.id)

        if not target or not targetInRange(target) then
            return ESX.ShowNotification(GAME.no_player_id, "error")
        end

        if coreType == "item_weapon" or amount then
            TriggerServerEvent("esx:giveInventoryItem", target, coreType, item.name, amount or 0)
        end
    elseif (action == "put" or action == "take") and amount then
        if Inv.kind == "search" then
            TriggerServerEvent("raven_inventory:searchAction", action, item.type, item.name, amount)
        elseif Inv.kind == "container" and Inv.container ~= nil then
            TriggerEvent("raven_inventory:containerAction", Inv.container, action, item.type, item.name, amount)
        end
    end
end)

RegisterNUICallback("favorite", function(data, cb)
    local key = string.lower(tostring(data.key or ""))

    if key ~= "" and #key <= 96 then
        local full = FAV_PREFIX .. key
        if GetResourceKvpString(full) then
            DeleteResourceKvp(full)
        else
            SetResourceKvp(full, "1")
        end
    end

    cb({ ok = true, favorites = favorites() })
end)

RegisterNUICallback("close", function(_, cb)
    cb({ ok = true })
    SetNuiFocus(false, false)

    local kind = Inv.kind
    Inv.open = false
    Inv.kind = "self"

    if kind == "search" then
        TriggerServerEvent("raven_inventory:searchClose")
    elseif kind == "container" then
        local id = Inv.container
        Inv.container = nil
        Inv.store = nil
        TriggerEvent("raven_inventory:containerClosed", id)
    end

    Config.Hooks.Closed(kind)
end)

RegisterNetEvent("raven_inventory:searchOpen", function(snapshot, block, title)
    if not canOpen("search") then
        return TriggerServerEvent("raven_inventory:searchClose")
    end

    openSecondary("search", Inv.BuildList(snapshot or {}), block, title, Config.Locale.UI.player, "material-symbols:person-search")
end)

RegisterNetEvent("raven_inventory:searchUpdate", function(snapshot)
    if Inv.kind == "search" and Inv.open then
        patchList("sec", Inv.BuildList(snapshot or {}))
    end
end)

RegisterNetEvent("raven_inventory:searchClosed", function(reason)
    if Inv.kind == "search" and Inv.open then
        Inv.Close()
    end

    if reason and GAME[reason] then
        ESX.ShowNotification(GAME[reason], "error")
    end
end)

if Config.Search.enabled and Config.Search.command and Config.Search.command ~= "" then
    RegisterCommand(Config.Search.command, function()
        if not canOpen("search") then
            return
        end

        local player, distance = ESX.Game.GetClosestPlayer()
        if player == -1 or distance > Config.Search.distance then
            return ESX.ShowNotification(GAME.no_player_near, "error")
        end

        TriggerServerEvent("raven_inventory:search", GetPlayerServerId(player))
    end, false)
end

exports("searchPlayer", function(serverId)
    serverId = tonumber(serverId)
    if serverId and canOpen("search") then
        TriggerServerEvent("raven_inventory:search", serverId)
    end
end)

exports("openContainer", function(data)
    if type(data) ~= "table" or data.id == nil or not canOpen("container") then
        return false
    end

    Inv.container = data.id
    Inv.store = data.store and StoreView.apply(nil, data.store) or nil
    local items = Inv.store and storeList(Inv.store) or data.items
    openSecondary("container", items, data.block, data.title, data.label or Config.Locale.UI.storage, data.icon or "lucide:vault")

    return true
end)

local function containerShown(id)
    return Inv.kind == "container" and Inv.container == id and Inv.open
end

local function setTitle(title)
    title = title and string.upper(title)
    if title and title ~= shownTitle then
        shownTitle = title
        SendNUIMessage({ action = "title", title = title })
    end
end

exports("refreshContainer", function(id, items, title)
    if containerShown(id) then
        patchList("sec", items or {})
        setTitle(title)
    end
end)

exports("patchContainer", function(id, payload, title)
    if containerShown(id) and type(payload) == "table" and (Inv.store or not payload.d) then
        Inv.store = StoreView.apply(Inv.store, payload)
        patchList("sec", storeList(Inv.store))
        setTitle(title)
    end
end)

exports("buildList", function(source)
    return Inv.BuildList(source or {})
end)

exports("registerClientUse", function(name, handler)
    if type(name) == "string" then
        Inv.clientUse[name] = handler
    end
end)

exports("close", function()
    if Inv.open then
        Inv.Close()
    end
end)

exports("isOpen", function()
    return Inv.open
end)

exports("block", function(state)
    Inv.blocked = state == true
    if Inv.blocked and Inv.open then
        Inv.Close()
    end
end)

exports("setImage", function(itemName, src)
    if type(itemName) == "string" then
        SendNUIMessage({ action = "image", name = itemName, src = src })
    end
end)
