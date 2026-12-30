Inv = {
    open = false,
    kind = "self",
    blocked = false,
    handsUp = false,
    robbing = false,
    clientUse = {},
}

local GAME <const> = Config.Locale.GAME
local KINDS <const> = { items = true, accounts = true, weapon = true }
local FAV_PREFIX <const> = "raven_inventory:fav:"
--@ Of one kind of piece that does not stack, the last place holds the rest
local MOST_PLACES <const> = 20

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

--@ An item with a number of uses has a name for every number left. nil for an ordinary item
local function pieceOf(name)
    return Config.FrameworkPiece and Config.FrameworkPiece(name) or nil
end

--@ The name an item has in the configs, whatever is left in this one
function Inv.BaseOf(name)
    local piece = pieceOf(name)
    return piece and piece.base or name
end

--@ What the hooks hear: the main name, and the piece when it is one
local function forHooks(kind, name)
    local base = kind == "items" and Inv.BaseOf(name) or name
    return base, base ~= name and name or nil
end

Inv.ForHooks = forHooks

function Inv.CategoryOf(name)
    name = Inv.BaseOf(name)
    return Config.ItemCategory[name] or Config.PrefixCategory and Config.PrefixCategory[name:match("^(%w+)_")] or "items"
end

--@ The same order as nextPiece in web/src/lib/items.js
local function comesFirst(a, b)
    if (a.left > 0) ~= (b.left > 0) then
        return a.left > 0
    elseif a.tier ~= b.tier then
        return (a.tier > b.tier) == (a.most == true)
    end
    return (a.left > b.left) == (a.most == true)
end

--@ The piece that is used and shown for the main name: one that is not empty, then the one the config wants first
---@param base string
---@return string name the main name itself without any piece
function Inv.PieceFor(base, data)
    local best, found = nil, base
    for _, v in pairs((data or playerData()).inventory or {}) do
        if (v.count or 0) > 0 then
            local piece = v.name ~= base and pieceOf(v.name)
            if v.name == base then
                return base
            elseif piece and piece.base == base and (not best or comesFirst(piece, best)) then
                best, found = piece, v.name
            end
        end
    end
    return found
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
            local piece = pieceOf(v.name)
            local places = piece and piece.alone and math.min(v.count, MOST_PLACES) or 1
            for slot = 1, places do
                n = n + 1
                list[n] = {
                    name = v.name,
                    base = piece and piece.base or nil,
                    label = v.label or v.name,
                    --@ Pieces that do not stack are shown one by one
                    count = places == 1 and v.count or slot < places and 1 or v.count - places + 1,
                    slot = slot > 1 and slot or nil,
                    weight = tonumber(v.weight),
                    limit = not piece and tonumber(v.limit) or nil,
                    type = "items",
                    category = Inv.CategoryOf(v.name),
                }
            end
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

--@ How many the player has of an item, with every piece of it, or how much money
---@param name string
---@param kind "items"|"accounts"|"weapon"
---@return integer
function Inv.Held(name, kind)
    if kind ~= "items" then
        return (Inv.Find(name, kind))
    end
    local base, total = Inv.BaseOf(name), 0
    for _, v in pairs(playerData().inventory or {}) do
        if v.name == name or Inv.BaseOf(v.name) == base then
            total = total + (v.count or 0)
        end
    end
    return total
end

--@ Which switches of Config.ItemUses are on. A config from before they were there has them all
local function usesOn(what)
    local uses = Config.ItemUses
    return uses == nil or uses ~= false and uses[what] ~= false
end

local WORKS <const> = { "refill", "repair", "upgrade" }
local isWork = { refill = true, repair = true, upgrade = true }

--@ What can be done with one piece right now, as the menu shows it
---@param name string
---@return { how: string, price: table[], left: integer, max: integer, ok: boolean }[]
function Inv.WorksOf(name)
    local works = Config.FrameworkItemWorks and Config.FrameworkItemWorks(name) or {}
    local out = {}
    for _, how in ipairs(WORKS) do
        local work = usesOn(how) and works[how]
        if work then
            local entry = { how = how, price = {}, left = work.left, max = work.max, ok = true }
            for i, part in ipairs(work.price or {}) do
                local kind = part.kind == "account" and "accounts" or "items"
                local have = Inv.Held(part.name, kind)
                entry.price[i] = { kind = kind, name = part.name, label = Inv.LabelOf(kind, part.name), count = part.count, have = have }
                entry.ok = entry.ok and have >= part.count
            end
            out[#out + 1] = entry
        end
    end
    return out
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
        uses = { bar = usesOn("bar"), number = usesOn("number") },
        --@ The page has its own for a config.general.lua from before they were there
        clicks = Config.MoveClicks,
        moveKeys = Config.MoveKeys,
        storeAll = Config.StoreAll,
    }
end

local refreshQueued, stale, hotbarUntil = false, false, 0
--@ What the page has in the bag and on the two places next to it
local sent = { items = {}, sec = {}, sec2 = {} }

local function fullList(target, list)
    sent[target] = StoreView.index(list)
    return list
end

Inv.FullList = fullList

--@ The list of one place is shown at another one now
function Inv.MoveList(from, to)
    sent[to], sent[from] = sent[from], {}
end

local function patchList(target, list)
    local now, set, del = StoreView.diff(sent[target], list)
    sent[target] = now
    if #set > 0 or #del > 0 then
        SendNUIMessage({ action = "patch", list = target, set = set, del = del })
    end
end

Inv.PatchList = patchList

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

--@ The label of an item, an account or a weapon, or its name
function Inv.LabelOf(kind, name)
    if kind == "weapon" then
        return Config.FrameworkWeaponLabel(name) or name
    elseif kind == "accounts" then
        return accountLabel(name) or name
    end
    catalog = Config.FrameworkItems()
    return itemLabel(name) or name
end

function Inv.StoreList(state)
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

Inv.CanOpen = canOpen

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

Inv.Show = show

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

if Config.FrameworkOnPieces then
    Config.FrameworkOnPieces(function()
        if not Config.FrameworkLoaded() then
            return
        end
        --@ Names and counts can be what they were while the rest of an entry is new
        local list = Inv.Mine()
        local _, _, gone = StoreView.diff(sent.items, list)
        stale = false
        SendNUIMessage({ action = "patch", list = "items", set = fullList("items", list), del = gone })
        Inv.LoadShortcuts()
    end)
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

RegisterNetEvent(Config.EventRoute.itemAdded, Inv.Refresh)
RegisterNetEvent(Config.EventRoute.itemRemoved, Inv.Refresh)
RegisterNetEvent(Config.EventRoute.accountChanged, Inv.Refresh)
RegisterNetEvent(Config.EventRoute.weaponAdded, Inv.Refresh)
RegisterNetEvent(Config.EventRoute.weaponRemoved, Inv.Refresh)

AddEventHandler(Config.EventRoute.playerDeath, function()
    if Inv.open and not Config.UseWhileDead then
        Inv.Close()
    end
end)

RegisterNetEvent(Config.EventRoute.playerLogout or "esx:onPlayerLogout", function()
    if Inv.open then
        Inv.Close()
    end
end)

RegisterNetEvent(Config.EventRoute.setMaxWeight, function()
    SetTimeout(0, checkWeight)
    if Inv.open then
        SendNUIMessage({ action = "me", me = whoAmI() })
    end
end)

--@ range is for the people page of a container, its resource checks the distance again
RegisterNUICallback("nearby", function(data, cb)
    local out = {}
    local range = type(data) == "table" and tonumber(data.range) or Config.GiveDistance
    for i, near in ipairs(Inv.Near(math.min(range, 50.0))) do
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

    --@ A shortcut says the main name of an item with a number of uses. Scripts always get the main name, and the piece after it
    local base = Inv.BaseOf(item.name)
    local name = item.name == base and Inv.PieceFor(base) or item.name
    local piece = pieceOf(name) and name or nil
    local _, owned = Inv.Find(name, "items")
    if not owned or cooling("use") or not Inv.Allowed("WillUse", "items", base, piece) then
        return
    end
    Inv.Sound("use")

    local handler = Inv.clientUse[name] or Inv.clientUse[base]
    if (handler and handler(base, piece) == true) or RavenHooks.ask("ClientUse", false, base, piece) == true then
        return RavenHooks.run("OnUse", "items", base, piece)
    end

    Config.FrameworkUseItem(name)
    RavenHooks.run("OnUse", "items", base, piece)

    if Config.CloseOnUse[base] and Inv.open then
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
    local base, piece = forHooks(kind, item.name)

    if isWork[action] then
        local _, owned = Inv.Find(item.name, "items")
        if piece and owned and usesOn(action) and not cooling(action) and Inv.Allowed("WillWork", base, action, piece) then
            Config.FrameworkWorkItem(piece, action)
        end
    elseif action == "drop" then
        if (kind == "weapon" or amount) and not cooling("drop") and Inv.Allowed("WillDrop", kind, base, amount or 0, piece) then
            Config.FrameworkDropItem(kind, item.name, amount or 0)
            Inv.Sound("drop")
            Inv.Animate("drop")
            RavenHooks.run("OnDrop", kind, base, amount or 0, piece)
        end
    elseif action == "give" then
        local target = tonumber(item.id)

        if not target or not targetInRange(target) then
            return Inv.NotifyKey("no_player_id")
        end

        if (kind == "weapon" or amount) and not cooling("give") and Inv.Allowed("WillGive", target, kind, base, amount or 0, piece) then
            Config.FrameworkGiveItem(target, kind, item.name, amount or 0)
            Inv.Sound("give")
            Inv.Animate("give")
            RavenHooks.run("OnGive", target, kind, base, amount or 0, piece)
        end
    elseif (action == "put" or action == "take" or action == "pass") and amount then
        if Inv.kind == "container" then
            Inv.MoveContainer(action, kind, item, amount)
        elseif Inv.kind == "search" and action ~= "pass" and Inv.Allowed("WillMove", "search", action, kind, base, amount, piece) then
            Inv.Sound("move")
            TriggerServerEvent("raven_inventory:searchAction", action, kind, item.name, amount)
        end
    end
end)

RegisterNUICallback("itemWorks", function(data, cb)
    cb(type(data.name) == "string" and pieceOf(data.name) and Inv.WorksOf(data.name) or {})
end)

if Config.FrameworkOnItemWorked then
    Config.FrameworkOnItemWorked(function(how, ok, answer, piece)
        if ok then
            Inv.Sound("work")
            local info, text = pieceOf(piece), GAME["work_" .. how]
            if text then
                Inv.Notify(text:format(Inv.LabelOf("items", piece), answer, info and info.max or answer), "success", "work_" .. how)
            end
            RavenHooks.run("OnWork", Inv.BaseOf(piece), how, answer, piece)
        else
            local key = "work_" .. tostring(answer)
            --@ A script that refused may have given a text of its own
            Inv.NotifyKey(GAME[key] and key or type(answer) == "string" and answer:find(" ") and answer or "work_refused")
        end
    end)
end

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
        Inv.ContainersClosed()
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
    show("search", {
        action = "secondary",
        boxes = {
            {
                id = "search",
                items = fullList("sec", searchList(snapshot)),
                block = block or {},
                title = title and string.upper(title) or "",
                label = Config.Locale.UI[look.label] or Config.Locale.UI.player,
                icon = look.icon,
                access = {
                    mode = info.mode or "job",
                    put = info.put ~= false,
                    takeBound = info.takeBound == true,
                    putBound = info.putBound == true,
                    id = tonumber(info.id),
                },
            },
        },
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

--@ Each resource takes back only its own
local blockedBy = {}

exports("block", function(state)
    blockedBy[GetInvokingResource() or GetCurrentResourceName()] = state == true or nil
    Inv.blocked = next(blockedBy) ~= nil
    if Inv.blocked and Inv.open then
        Inv.Close()
    end
end)

AddEventHandler("onClientResourceStop", function(name)
    blockedBy[name] = nil
    Inv.blocked = next(blockedBy) ~= nil
end)

exports("setImage", function(itemName, src)
    if type(itemName) == "string" then
        SendNUIMessage({ action = "image", name = itemName, src = src })
    end
end)
