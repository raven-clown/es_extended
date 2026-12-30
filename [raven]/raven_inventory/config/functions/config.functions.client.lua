Config.Hooks = Config.Hooks or {}

--@ Every message raven_inventory shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
--@ (nil for a text of your own), so one message can be handled on its own: if code == "no_money" then ... end
--@ Example with another notification script: exports.my_notify:Show(text, kind)
---@param text string what it says
---@param kind string "success", "error" or "info"
---@param code string|nil the key in config.locale.lua, nil for a text of your own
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
---@param label string the text of the bar
---@param duration integer how long it runs, in milliseconds
---@param cancel fun() call it when the player stops the bar
---@return boolean|nil true when it shows, false when it could not start, nil to rob without a bar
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
---@param kind string "self", "search" or "container"
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanOpen = function(kind)
    return true
end

--@ Runs after the inventory opened
---@param kind string "self", "search" or "container"
Config.Hooks.Opened = function(kind)
end

--@ Runs after the inventory closed
---@param kind string "self", "search" or "container"
Config.Hooks.Closed = function(kind)
end

--@ Runs before an item is used from the inventory or hotbar, return true when you handled it yourself
--@ and the core should not be asked to use it. Other resources can do the same per item with
--@ exports.raven_inventory:registerClientUse(name, function(name, piece) ... end)
--@ An item with a number of uses comes with its main name, and with the name of the one piece after it
---@param itemName string the name of the item
---@param piece string|nil the piece, nil for an item without uses
---@return boolean|nil true when you handled it yourself
Config.Hooks.ClientUse = function(itemName, piece)
    return false
end

--@ Will hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "locked". The hooks without Will run after the player asked for it, the server can still refuse.
--@ kind is "items", "accounts", "weapon" or "custom"
---@param kind string "items", "accounts", "weapon" or "custom"
---@param name string the name of what is used
---@param piece string|nil the piece of an item with a number of uses
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillUse = function(kind, name, piece)
    return true
end

---@param kind string "items", "accounts", "weapon" or "custom"
---@param name string the name of what is used
---@param piece string|nil the piece of an item with a number of uses
Config.Hooks.OnUse = function(kind, name, piece)
end

--@ Refill, repair or upgrade from the menu of an item with a number of uses
---@param name string the main name of the item
---@param how string "refill", "repair" or "upgrade"
---@param piece string the piece it is done with
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillWork = function(name, how, piece)
    return true
end

--@ Runs after the server did it
---@param name string the main name of the item
---@param how string "refill", "repair" or "upgrade"
---@param left integer the uses it has now
---@param piece string the piece it became
Config.Hooks.OnWork = function(name, how, left, piece)
end

---@param kind string "items", "accounts" or "weapon"
---@param name string the name of what is dropped
---@param amount integer how much
---@param piece string|nil the piece of an item with a number of uses
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillDrop = function(kind, name, amount, piece)
    return true
end

---@param kind string "items", "accounts" or "weapon"
---@param name string the name of what is dropped
---@param amount integer how much
---@param piece string|nil the piece of an item with a number of uses
Config.Hooks.OnDrop = function(kind, name, amount, piece)
end

--@ target is the server id of the other player
---@param target integer the server id of the other player
---@param kind string "items", "accounts" or "weapon"
---@param name string the name of what is given
---@param amount integer how much
---@param piece string|nil the piece of an item with a number of uses
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillGive = function(target, kind, name, amount, piece)
    return true
end

---@param target integer the server id of the other player
---@param kind string "items", "accounts" or "weapon"
---@param name string the name of what is given
---@param amount integer how much
---@param piece string|nil the piece of an item with a number of uses
Config.Hooks.OnGive = function(target, kind, name, amount, piece)
end

--@ Moving between the inventory and a search or container. act is "put" or "take", where is "search" or the id of the container
---@param where string "search" or the id of the container
---@param act string "put" or "take"
---@param kind string "items", "accounts" or "weapon"
---@param name string the name of what is moved
---@param amount integer how much
---@param piece string|nil the piece of an item with a number of uses
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillMove = function(where, act, kind, name, amount, piece)
    return true
end

--@ Runs when the player starts to carry more than their limit, and when they no longer do
---@param carried number the weight they carry
---@param limit number the weight they may carry
Config.Hooks.Overweight = function(carried, limit)
end

---@param carried number the weight they carry
---@param limit number the weight they may carry
Config.Hooks.WeightFree = function(carried, limit)
end
