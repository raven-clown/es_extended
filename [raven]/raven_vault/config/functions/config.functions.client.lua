Config.Hooks = Config.Hooks or {}

--@ Every message raven_vault shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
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

--@ Somebody wants to let the player into a vault. seconds is how long they can say yes. The key and the command of Config.Invite
--@ work by themselves, a window of your own calls accept(): if exports.my_dialog:Ask(text) then accept() end
---@param text string the question
---@param seconds integer the time in seconds
---@param accept fun() call it when the player says yes
Config.Hooks.Invited = function(text, seconds, accept)
    TriggerEvent(Config.EventRoute.notify, text, "info", seconds * 1000)
end

--@ The text shown while the player stands at a point, and taking it away again
--@ point = { key = the name in Config.Vaults, index = its place in locations, coords = vector3 }. The key of a place in
--@ Config.Points is "point_1" and so on
---@param text string what the player reads
---@param point table { key, index, coords }
Config.Hooks.ShowText = function(text, point)
    if GetResourceState("raven_notify") == "started" then
        exports.raven_notify:prompt({ text = text, coords = point.coords })
    elseif GetResourceState("esx_textui") == "started" then
        exports.esx_textui:TextUI(text)
    end
end

---@param point table { key, index, coords }
Config.Hooks.HideText = function(point)
    if GetResourceState("raven_notify") == "started" then
        exports.raven_notify:hidePrompt()
    elseif GetResourceState("esx_textui") == "started" then
        exports.esx_textui:HideUI()
    end
end

--@ Run when the player steps into and out of a point. ExitedPoint runs after the text is hidden, so it can show another one
---@param point table { key, index, coords }
Config.Hooks.EnteredPoint = function(point)
end

---@param point table { key, index, coords }
Config.Hooks.ExitedPoint = function(point)
end

--@ Will and Can hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua
--@ to say why: return false, "no_access". The hooks without Will run after it happened. The server has the same hooks in
--@ config.functions.server.lua, put rules that must hold there

--@ vaultKey is the name in Config.Vaults, storageId the id of what is stored. Runs for every vault picked from a list too
---@param vaultKey string the name in Config.Vaults
---@return boolean|nil false refuses it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanOpen = function(vaultKey)
    return true
end

---@param storageId string the id of what is stored
---@param vaultKey string the name in Config.Vaults
Config.Hooks.Opened = function(storageId, vaultKey)
end

---@param storageId string the id of what is stored
---@param vaultKey string the name in Config.Vaults
Config.Hooks.Closed = function(storageId, vaultKey)
end

--@ act is "put" or "take", kind is "items", "accounts" or "weapon". A move from one vault into another asks twice, take and put
---@param act string "put" or "take"
---@param kind string "items", "accounts" or "weapon"
---@param name string the name of what is moved
---@param amount integer how much
---@param vaultKey string the name in Config.Vaults
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillMove = function(act, kind, name, amount, vaultKey)
    return true
end

--@ The progress bar of a vault with openTime. Return true when it ran to the end, false when the player stopped it
---@param label string the text of the bar
---@param duration integer how long it runs, in milliseconds
---@return boolean true when it ran to the end, false when the player stopped it
Config.Hooks.Progress = function(label, duration)
    if GetResourceState("raven_notify") == "started" then
        return exports.raven_notify:progress({ label = label, duration = duration, freeze = true }) == true
    end
    if GetResourceState("esx_progressbar") ~= "started" then
        Wait(duration)
        return true
    end
    local done = promise.new()
    local shown = exports.esx_progressbar:Progressbar(label, duration, {
        FreezePlayer = true,
        onFinish = function()
            done:resolve(true)
        end,
        onCancel = function()
            done:resolve(false)
        end,
    })
    return shown ~= false and Citizen.Await(done)
end

--@ Runs after a prop or ped of a point is placed and before it is removed. kind is "object" or "ped"
---@param kind string "object" or "ped"
---@param entity integer the handle of the entity
---@param point table { key, index, coords }
Config.Hooks.PropSpawned = function(kind, entity, point)
end

---@param kind string "object" or "ped"
---@param entity integer the handle of the entity
---@param point table { key, index, coords }
Config.Hooks.PropRemoved = function(kind, entity, point)
end
