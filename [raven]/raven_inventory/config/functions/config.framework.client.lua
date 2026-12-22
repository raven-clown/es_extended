local ESX = exports.raven_core:getSharedObject()

function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded()
end

--@ The character: { accounts = { { name, label, money } }, inventory = { { name, label, count, weight, limit } },
--@ loadout = { { name, label, ammo } }, firstName, lastName, name, maxWeight, dead }
function Config.FrameworkData()
    return ESX.GetPlayerData() or {}
end

--@ Calls run(true or false) every time the player goes down or gets up
function Config.FrameworkOnDead(run)
    AddEventHandler("esx:setPlayerData", function(key, value)
        if key == "dead" and GetInvokingResource() == "raven_core" then
            run(value == true)
        end
    end)
end

function Config.FrameworkWeaponLabel(name)
    return ESX.GetWeaponLabel(name)
end

local catalog, catalogVersion = nil, nil

--@ Every item as { [name] = { label, weight } }, or nil. Only fetched again after the items changed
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
function Config.FrameworkItemRules()
    return GlobalState["esx:itemRules"] or {}
end

--@ Calls run() after those rules changed
function Config.FrameworkOnItemRules(run)
    AddStateBagChangeHandler("esx:itemRules", "global", function()
        SetTimeout(0, run)
    end)
end

local TYPES <const> = { items = "item_standard", accounts = "item_account", weapon = "item_weapon" }

function Config.FrameworkUseItem(name)
    TriggerServerEvent("esx:useItem", name)
end

--@ kind is "items", "accounts" or "weapon". The server side of your framework checks what the player really has
function Config.FrameworkDropItem(kind, name, amount)
    TriggerServerEvent("esx:removeInventoryItem", TYPES[kind], name, amount)
end

function Config.FrameworkGiveItem(target, kind, name, amount)
    TriggerServerEvent("esx:giveInventoryItem", target, TYPES[kind], name, amount)
end

--@ A key the player can rebind in the game settings
function Config.FrameworkKey(command, label, key, onPress)
    RegisterCommand(command, onPress, false)
    RegisterKeyMapping(command, label, "keyboard", key)
end
