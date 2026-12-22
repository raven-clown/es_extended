Inv = {
    open = false,
    kind = "self",
    blocked = false,
    handsUp = false,
    robbing = false,
    container = nil,
    clientUse = {},
}

local GAME <const> = Config.Locale.GAME
local KINDS <const> = { items = true, accounts = true, weapon = true }
local FAV_PREFIX <const> = "raven_inventory:fav:"

local playerData = Config.FrameworkData

--@ A sound of Config.Sounds
function Inv.Sound(name)
    local sound = Config.Sounds and Config.Sounds.enabled and Config.Sounds[name]
    if sound then
        PlaySoundFrontend(-1, sound.name, sound.set, true)
    end
end

function Inv.Notify(text, kind, code)
    if kind == "error" then
        Inv.Sound("error")
    end
    Config.Hooks.Notify(text, kind, code)
end

--@ key is a key of config.locale.lua, or a text a hook answered with
function Inv.NotifyKey(key)
    Inv.Notify(GAME[key] or key, "error", GAME[key] and key or nil)
end

--@ Asks a Will or Can hook of config.functions.client.lua and shows why it said no
function Inv.Allowed(name, ...)
    local ok, why = RavenHooks.allow(name, ...)
    if not ok and why then
        Inv.NotifyKey(why)
    end
    return ok
end

local customItems = {}
for _, def in ipairs(Config.CustomItems or {}) do
    customItems[def.name] = def
end

local lastAction = {}

--@ True while the same action is still inside Config.ActionCooldown
local function cooling(action)
    local wait = (Config.ActionCooldown or {})[action] or 0
    local now = GetGameTimer()
    if wait > 0 and lastAction[action] and now - lastAction[action] < wait then
        return true
    end
    lastAction[action] = now
    return false
end

local notice = RavenNotice.new(GAME)

RegisterNetEvent("raven_inventory:notify", function(...)
    Inv.Notify(notice.read(...))
end)

--@ A reason the server sent with another event
function Inv.NotifyReason(reason, kind)
    if reason then
        Inv.Notify(notice.read(reason, kind))
    end
end

local dead = Config.FrameworkLoaded() and playerData().dead == true

Config.FrameworkOnDead(function(value)
    dead = value
end)

function Inv.IsDead()
    return dead
end

--@ Other players within range of this one, the closest first
---@return { player: integer, id: integer, dist: number }[]
function Inv.Near(range)
    local me, mine, out = PlayerId(), GetEntityCoords(PlayerPedId()), {}
    for _, player in ipairs(GetActivePlayers()) do
        local ped = player ~= me and GetPlayerPed(player) or 0
        if ped ~= 0 and DoesEntityExist(ped) then
            local dist = #(GetEntityCoords(ped) - mine)
            if dist <= range then
                out[#out + 1] = { player = player, id = GetPlayerServerId(player), dist = dist }
            end
        end
    end
    table.sort(out, function(a, b)
        return a.dist < b.dist
    end)
    return out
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
            list[n] = {
                name = v.name,
                label = v.label or v.name,
                count = v.count,
                weight = tonumber(v.weight),
                limit = tonumber(v.limit),
                type = "items",
                category = Config.ItemCategory[v.name] or "items",
            }
        end
    end

    for _, v in ipairs(source.loadout or {}) do
        n = n + 1
        list[n] = {
            name = v.name,
            label = v.label or Config.FrameworkWeaponLabel(v.name) or v.name,
            count = v.ammo or 0,
            slot = v.slot,
            type = "weapon",
            category = Config.WeaponCategory[v.name] or "combat",
        }
    end

    return list
end

function Inv.Mine()
    local list = Inv.BuildList(playerData())
    for _, def in ipairs(Config.CustomItems or {}) do
        local shown = true
        if def.visible then
            local ok, answer = pcall(def.visible)
            shown = ok and answer ~= false
        end
        if shown then
            list[#list + 1] = {
                name = def.name,
                label = def.label or def.name,
                count = 0,
                type = "custom",
                category = def.category or "items",
                description = def.description,
                image = def.image,
            }
        end
    end
    return list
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

local CUSTOM_ACTIONS <const> = {
    use = { type = "blacklist", list = {} },
    shortcut = { type = "whitelist", list = {} },
    drop = { type = "whitelist", list = {} },
    give = { type = "whitelist", list = {} },
}

local function uiConfig()
    return {
        filters = Config.Filters,
        resetFilter = Config.ResetFilterOnClose,
        order = Config.CategoryOrder,
        actions = { items = Config.ItemActions, accounts = Config.AccountActions, weapon = Config.WeaponActions, custom = CUSTOM_ACTIONS },
        noCount = Config.ItemsNoCount,
        noAmmo = Config.NoAmmoWeapons,
        dropCountdown = Config.DropCountdown,
        imagePath = Config.ImagePath,
        imageExt = Config.ImageExtension,
        slots = Config.Shortcuts.enabled and Config.Shortcuts.slots or 0,
        locale = Config.Locale.UI,
        doubleClick = Config.DoubleClick,
        search = Config.SearchBox ~= false,
        descriptions = Config.ItemDescription,
        rarity = Config.Rarity,
        look = Config.Look,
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

local catalog = nil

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
    catalog = Config.FrameworkItems()
    local src = StoreView.source(state, itemLabel, accountLabel)
    for _, v in ipairs(src.inventory) do
        local def = catalog and catalog[v.name]
        if def then
            v.weight = def[2]
        end
    end
    return Inv.BuildList(src)
end

--@ The server sends names and counts, the labels and weights are already here
local function searchList(snapshot)
    catalog = Config.FrameworkItems()
    snapshot = snapshot or {}
    for _, v in ipairs(snapshot.accounts or {}) do
        v.label = accountLabel(v.name)
    end
    for _, v in ipairs(snapshot.inventory or {}) do
        local def = catalog and catalog[v.name]
        if def then
            v.label, v.weight = def[1], def[2]
        end
    end
    return Inv.BuildList(snapshot)
end

local BIG_WEIGHT <const> = 2 ^ 31

local function whoAmI()
    local pd = playerData()
    local name = pd.firstName and pd.lastName and (pd.firstName .. " " .. pd.lastName) or pd.name
    local header = Config.Header or {}
    local max = header.weight ~= false and tonumber(pd.maxWeight) or nil
    if not max or max <= 0 or max >= BIG_WEIGHT then
        max = nil
    end
    return {
        id = header.id ~= false and GetPlayerServerId(PlayerId()) or nil,
        name = header.name ~= false and name or nil,
        max = max,
    }
end

local overweight = false

local function checkWeight()
    local data = playerData()
    local limit, carried = tonumber(data.maxWeight) or 0, 0
    for _, v in pairs(data.inventory or {}) do
        carried = carried + (v.count or 0) * (tonumber(v.weight) or 0)
    end
    local over = limit > 0 and carried > limit
    if over ~= overweight then
        overweight = over
        RavenHooks.run(over and "Overweight" or "WeightFree", carried, limit)
    end
end

function Inv.Refresh()
    if refreshQueued then
        return
    end

    refreshQueued = true

    SetTimeout(50, function()
        refreshQueued = false
        checkWeight()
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
    if not Config.FrameworkLoaded() or Inv.open or Inv.blocked or Inv.handsUp or (Inv.robbing and kind ~= "search") or (dead and not Config.UseWhileDead) then
        return false
    end

    return Inv.Allowed("CanOpen", kind)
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
    payload.me = whoAmI()
    SendNUIMessage(payload)
    SetNuiFocus(true, true)
    Inv.kind = kind
    Inv.open = true
    askKeys()
    Inv.Sound("open")
    RavenHooks.run("Opened", kind)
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
            return Inv.NotifyKey("no_player_id")
        end
    end
    TriggerServerEvent(Config.Keys.resource .. ":keyAction", action, plate, value)
end)

local function openSecondary(kind, items, block, title, label, icon, access)
    shownTitle = title and string.upper(title) or ""
    show(kind, {
        action = "secondary",
        sec = fullList("sec", items or {}),
        block = block or {},
        title = shownTitle,
        label = label,
        icon = icon,
        access = access,
    })
end

local SEARCH_LOOK <const> = {
    job = { label = "search_job", icon = "mdi:police-badge" },
    admin = { label = "search_admin", icon = "material-symbols:person-search" },
    rob = { label = "rob", icon = "mdi:skull-outline" },
}

Config.FrameworkKey(Config.Open.command, GAME.open_inventory, Config.Open.key, function()
    if canOpen("self") then
        show("self", { action = "open" })
    end
end)

local function bound()
    local rules = Config.FrameworkItemRules()
    local out = { items = {}, weapon = {} }
    for name, r in pairs(rules.item or {}) do
        if r.give == false or r.drop == false then
            out.items[name] = { give = r.give ~= false, drop = r.drop ~= false }
        end
    end
    for name, r in pairs(rules.weapon or {}) do
        if r.give == false or r.drop == false then
            out.weapon[name] = { give = r.give ~= false, drop = r.drop ~= false }
        end
    end
    return out
end

local function sendBound()
    SendNUIMessage({ action = "bound", data = bound() })
end

Config.FrameworkOnItemRules(sendBound)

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
    checkWeight()
    Inv.LoadShortcuts()
end

RegisterNetEvent(Config.EventRoute.playerLoaded, function(character)
    dead = type(character) == "table" and character.dead == true
    SetTimeout(1000, init)
end)

AddEventHandler("onClientResourceStart", function(name)
    if name == GetCurrentResourceName() and Config.FrameworkLoaded() then
        SetTimeout(1000, init)
    end
end)

AddEventHandler(Config.EventRoute.itemAdded, Inv.Refresh)
AddEventHandler(Config.EventRoute.itemRemoved, Inv.Refresh)
RegisterNetEvent(Config.EventRoute.accountChanged, Inv.Refresh)
RegisterNetEvent(Config.EventRoute.weaponAdded, Inv.Refresh)
RegisterNetEvent(Config.EventRoute.weaponRemoved, Inv.Refresh)

AddEventHandler(Config.EventRoute.playerDeath, function()
    if Inv.open and not Config.UseWhileDead then
        Inv.Close()
    end
end)

RegisterNetEvent(Config.EventRoute.setMaxWeight, function()
    SetTimeout(0, checkWeight)
    if Inv.open then
        SendNUIMessage({ action = "me", me = whoAmI() })
    end
end)

RegisterNUICallback("nearby", function(_, cb)
    local out = {}
    for i, near in ipairs(Inv.Near(Config.GiveDistance)) do
        out[i] = { id = near.id, dist = math.floor(near.dist * 10 + 0.5) / 10 }
    end
    cb(out)
end)

function targetInRange(targetId)
    for _, near in ipairs(Inv.Near(Config.GiveDistance)) do
        if near.id == targetId then
            return true
        end
    end
    return false
end

function Inv.UseEntry(item)
    if Inv.blocked or Inv.handsUp or type(item) ~= "table" or type(item.name) ~= "string" then
        return
    end

    if item.type == "weapon" then
        if not cooling("use") and Inv.Allowed("WillUse", "weapon", item.name) then
            Inv.Sound("use")
            Inv.UseWeapon(item.name)
            RavenHooks.run("OnUse", "weapon", item.name)
        end
        return
    end

    if item.type == "custom" then
        local def = customItems[item.name]
        if def and def.use and not cooling("use") and Inv.Allowed("WillUse", "custom", item.name) then
            Inv.Sound("use")
            local ok, err = pcall(def.use)
            if not ok then
                print(("^1[raven_inventory] Config.CustomItems %s: %s^7"):format(item.name, tostring(err)))
            end
            RavenHooks.run("OnUse", "custom", item.name)
        end
        return
    end

    if item.type == "key" then
        if GetResourceState("raven_keys") == "started" then
            exports.raven_keys:togglePlate(item.name)
        end
        return
    end

    if (item.type or "items") ~= "items" then
        return
    end

    local _, owned = Inv.Find(item.name, "items")
    if not owned or cooling("use") or not Inv.Allowed("WillUse", "items", item.name) then
        return
    end
    Inv.Sound("use")

    local handler = Inv.clientUse[item.name]
    if (handler and handler(item.name) == true) or RavenHooks.ask("ClientUse", false, item.name) == true then
        return RavenHooks.run("OnUse", "items", item.name)
    end

    Config.FrameworkUseItem(item.name)
    RavenHooks.run("OnUse", "items", item.name)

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

    local kind = item.type or "items"
    if not KINDS[kind] or type(item.name) ~= "string" then
        return
    end

    local amount = amountOf(item)

    if action == "drop" then
        if (kind == "weapon" or amount) and not cooling("drop") and Inv.Allowed("WillDrop", kind, item.name, amount or 0) then
            Config.FrameworkDropItem(kind, item.name, amount or 0)
            Inv.Sound("drop")
            Inv.Animate("drop")
            RavenHooks.run("OnDrop", kind, item.name, amount or 0)
        end
    elseif action == "give" then
        local target = tonumber(item.id)

        if not target or not targetInRange(target) then
            return Inv.NotifyKey("no_player_id")
        end

        if (kind == "weapon" or amount) and not cooling("give") and Inv.Allowed("WillGive", target, kind, item.name, amount or 0) then
            Config.FrameworkGiveItem(target, kind, item.name, amount or 0)
            Inv.Sound("give")
            Inv.Animate("give")
            RavenHooks.run("OnGive", target, kind, item.name, amount or 0)
        end
    elseif (action == "put" or action == "take") and amount then
        if not Inv.Allowed("WillMove", Inv.kind == "container" and Inv.container or "search", action, kind, item.name, amount) then
            return
        end
        Inv.Sound("move")
        if action == "take" and Inv.kind == "container" and item.type == "weapon" and tonumber(item.slot) then
            amount = { slot = math.floor(tonumber(item.slot)), ammo = tonumber(item.count) }
        end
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

    Inv.Sound("close")
    RavenHooks.run("Closed", kind)
end)

RegisterNetEvent("raven_inventory:searchOpen", function(snapshot, block, title, info)
    if not canOpen("search") then
        return TriggerServerEvent("raven_inventory:searchClose")
    end

    info = type(info) == "table" and info or {}
    local look = SEARCH_LOOK[info.mode] or SEARCH_LOOK.job
    openSecondary("search", searchList(snapshot), block, title, Config.Locale.UI[look.label] or Config.Locale.UI.player, look.icon, {
        mode = info.mode or "job",
        put = info.put ~= false,
        takeBound = info.takeBound == true,
        putBound = info.putBound == true,
        id = tonumber(info.id),
    })
end)

RegisterNetEvent("raven_inventory:searchUpdate", function(snapshot)
    if Inv.kind == "search" and Inv.open then
        patchList("sec", searchList(snapshot))
    end
end)

RegisterNetEvent("raven_inventory:searchClosed", function(reason, kind)
    if Inv.kind == "search" and Inv.open then
        Inv.Close()
    end

    Inv.NotifyReason(reason, kind)
end)

if Config.Search.enabled and Config.Search.command and Config.Search.command ~= "" then
    RegisterCommand(Config.Search.command, function()
        if not canOpen("search") then
            return
        end

        local near = Inv.Near(Config.Search.distance)[1]
        if not near then
            return Inv.NotifyKey("no_player_near")
        end

        TriggerServerEvent("raven_inventory:search", near.id)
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
