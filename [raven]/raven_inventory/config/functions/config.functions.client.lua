Config.Hooks = Config.Hooks or {}

--@ Every message raven_inventory shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
--@ (nil for a text of your own), so one message can be handled on its own: if code == "no_money" then ... end
--@ Example with another notification script: exports.my_notify:Show(text, kind)
Config.Hooks.Notify = function(text, kind, code)
    local list = Config.Notify or {}
    local look = code and list[code]
    if look == nil then
        look = list.default or {}
    end
    if look == false then
        return
    end
    TriggerEvent(Config.EventRoute.notify, text, kind, look.duration, look.title)
end

--@ The progress bar of a robbery. Call cancel() when the player stops it
--@ Return true when it is showing, false when it could not start (the robbery stops), nil to rob without a bar
Config.Hooks.Progress = function(label, duration, cancel)
    local options = {
        FreezePlayer = true,
        animation = { type = "Scenario", Scenario = "PROP_HUMAN_BUM_BIN" },
        onCancel = cancel,
    }
    if GetResourceState("raven_notify") == "started" then
        return exports.raven_notify:Progressbar(label, duration, options)
    end
    if GetResourceState("esx_progressbar") ~= "started" then
        return nil
    end
    return exports.esx_progressbar:Progressbar(label, duration, options) and true or false
end

Config.Hooks.ProgressStop = function()
    if GetResourceState("raven_notify") == "started" then
        exports.raven_notify:CancelProgressbar()
    elseif GetResourceState("esx_progressbar") == "started" then
        exports.esx_progressbar:CancelProgressbar()
    end
end

--@ Runs before the inventory opens, kind is "self", "search" or "container". Return false to refuse
--@ (handcuffed, in a minigame, in a menu of your own), and a text or a key of config.locale.lua to say why
Config.Hooks.CanOpen = function(kind)
    return true
end

--@ Runs after the inventory opened
Config.Hooks.Opened = function(kind)
end

--@ Runs after the inventory closed
Config.Hooks.Closed = function(kind)
end

--@ Runs before an item is used from the inventory or hotbar, return true when you handled it yourself
--@ and the core should not be asked to use it. Other resources can do the same per item with
--@ exports.raven_inventory:registerClientUse(name, function(name) ... end)
Config.Hooks.ClientUse = function(itemName)
    return false
end

--@ Will hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "locked". The hooks without Will run after the player asked for it, the server can still refuse.
--@ kind is "items", "accounts", "weapon" or "custom"
Config.Hooks.WillUse = function(kind, name)
    return true
end

Config.Hooks.OnUse = function(kind, name)
end

Config.Hooks.WillDrop = function(kind, name, amount)
    return true
end

Config.Hooks.OnDrop = function(kind, name, amount)
end

--@ target is the server id of the other player
Config.Hooks.WillGive = function(target, kind, name, amount)
    return true
end

Config.Hooks.OnGive = function(target, kind, name, amount)
end

--@ Moving between the inventory and a search or container. act is "put" or "take", where is "search" or the id of the container
Config.Hooks.WillMove = function(where, act, kind, name, amount)
    return true
end

--@ Runs when the player starts to carry more than their limit, and when they no longer do
Config.Hooks.Overweight = function(carried, limit)
end

Config.Hooks.WeightFree = function(carried, limit)
end
