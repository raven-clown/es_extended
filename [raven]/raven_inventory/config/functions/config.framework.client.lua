local ESX = exports.raven_core:getSharedObject()

---@return boolean true once the player has a character
function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded()
end

--@ The character: { accounts = { { name, label, money } }, inventory = { { name, label, count, weight, limit } },
--@ loadout = { { name, label, ammo } }, firstName, lastName, name, maxWeight, dead }
---@return table the character, empty while there is none
function Config.FrameworkData()
    return ESX.GetPlayerData() or {}
end

--@ Calls run(true or false) every time the player goes down or gets up
---@param run fun(dead: boolean) called every time it changes
function Config.FrameworkOnDead(run)
    AddEventHandler("esx:setPlayerData", function(key, value)
        if key == "dead" and GetInvokingResource() == "raven_core" then
            run(value == true)
        end
    end)
end

---@param name string the name of the weapon
---@return string|nil the label, nil when there is no such weapon
function Config.FrameworkWeaponLabel(name)
    return ESX.GetWeaponLabel(name)
end

local catalog, catalogVersion = nil, nil

--@ Every item as { [name] = { label, weight } }, or nil. Only fetched again after the items changed
---@return table|nil { [name] = anything }, nil while they are still loading
function Config.FrameworkItems()
    if catalogVersion ~= GlobalState["esx:items"] then
        local ok, fresh, version = pcall(exports.raven_core.GetItemCatalog, exports.raven_core, catalogVersion)
        if ok and fresh then
            catalog, catalogVersion = fresh, version
        end
    end
    return catalog
end

--@ Items and weapons that cannot be given or dropped: { item = { [name] = { give = false, drop = false } }, weapon = { ... } }
---@return table { item = { [name] = { give, drop } }, weapon = { [name] = { give, drop } } }, false forbids it
function Config.FrameworkItemRules()
    return GlobalState["esx:itemRules"] or {}
end

--@ Calls run() after those rules changed
---@param run fun() called after the rules changed
function Config.FrameworkOnItemRules(run)
    AddStateBagChangeHandler("esx:itemRules", "global", function()
        SetTimeout(0, run)
    end)
end

local TYPES <const> = { items = "item_standard", accounts = "item_account", weapon = "item_weapon" }

---@param name string the name of the item
function Config.FrameworkUseItem(name)
    TriggerServerEvent("esx:useItem", name)
end

--@ Items with a number of uses: every number left has a name of its own. Needs raven_core 3.22.0
---@param name string any name of an item
---@return table|nil { base = the main name, tier, left, max, alone, most }, nil for an ordinary item
function Config.FrameworkPiece(name)
    return RavenPieces and RavenPieces.of(name) or nil
end

--@ Calls run() after the server changed which items have uses, and once when they are there after joining
---@param run fun()
function Config.FrameworkOnPieces(run)
    AddEventHandler("esx:itemPieces", run)
end

--@ What the menu can do with such an item, an entry that is not there does not show
---@param name string the name of the piece
---@return table { refill, repair, upgrade }, each { price = { { kind = "item" or "account", name, count } }, left, max } with what is left after it
function Config.FrameworkItemWorks(name)
    return exports.raven_core:GetItemWorks(name) or {}
end

---@param name string the name of the piece
---@param how string "refill", "repair" or "upgrade"
function Config.FrameworkWorkItem(name, how)
    TriggerServerEvent("esx:itemWork", name, how)
end

--@ Calls run(how, ok, answer, piece) when the server did it or said no. answer is what is left, or the reason: a key of config.locale.lua without work_
---@param run fun(how: string, ok: boolean, answer: integer|string, piece: string|nil)
function Config.FrameworkOnItemWorked(run)
    RegisterNetEvent("esx:itemWorked", run)
end

--@ kind is "items", "accounts" or "weapon". The server side of your framework checks what the player really has
---@param kind string "items", "accounts" or "weapon"
---@param name string the name of what is dropped
---@param amount integer how much
function Config.FrameworkDropItem(kind, name, amount)
    TriggerServerEvent("esx:removeInventoryItem", TYPES[kind], name, amount)
end

---@param target integer the server id of the other player
---@param kind string "items", "accounts" or "weapon"
---@param name string the name of what is given
---@param amount integer how much
function Config.FrameworkGiveItem(target, kind, name, amount)
    TriggerServerEvent("esx:giveInventoryItem", target, TYPES[kind], name, amount)
end

--@ A key the player can rebind in the game settings
---@param command string the name of the command behind the key
---@param label string what the settings of the game call it
---@param key string the key it starts with, for example "F6"
---@param onPress fun() called when it is pressed
function Config.FrameworkKey(command, label, key, onPress)
    RegisterCommand(command, onPress, false)
    RegisterKeyMapping(command, label, "keyboard", key)
end
