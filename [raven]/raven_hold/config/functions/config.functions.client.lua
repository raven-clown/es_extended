Config.Hooks = Config.Hooks or {}

--@ Every message raven_hold shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
--@ (nil for a text of your own), so one message can be handled on its own: if code == "refused" then ... end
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

--@ Somebody wants to carry this player. question = { name, pose, seconds, accept = the key, refuse = the key }
---@param question table { name, pose, seconds, accept = the key, refuse = the key }
Config.Hooks.ShowQuestion = function(question)
    local texts = Config.Locale
    if GetResourceState("raven_notify") == "started" then
        exports.raven_notify:prompt({
            id = "raven_hold:question",
            text = texts.question:format(question.name),
            keys = { { key = question.accept, text = texts.accept }, { key = question.refuse, text = texts.refuse } },
            fill = question.seconds * 1000,
        })
    else
        Config.Hooks.Notify(texts.question_plain:format(question.name, question.accept, question.refuse), "info", "question")
    end
end

Config.Hooks.HideQuestion = function()
    if GetResourceState("raven_notify") == "started" then
        exports.raven_notify:hidePrompt("raven_hold:question")
    end
end

--@ True when a player is down, only to find the right one near you. The server looks at it by itself
---@param serverId integer the server id of the player
---@param ped integer the handle of the ped
---@return boolean true when the player is down
Config.Hooks.IsDead = function(serverId, ped)
    local down = IsPedDeadOrDying(ped, true)
    return Player(serverId).state[Config.DeadState.name] == true or down == true or down == 1
end

--@ Before the server is asked. Return false to stop it, and a text or a key of config.locale.lua to say why. Put rules that must
--@ hold in config.functions.server.lua, a player can change this file. pose is its key
---@param targetId integer the server id of the other player
---@param pose string the key of the pose
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillCarry = function(targetId, pose)
    return true
end

--@ role is "carrier" or "carried", otherId the server id of the other player
---@param role string "carrier" or "carried"
---@param otherId integer the server id of the other player
---@param pose string the key of the pose
Config.Hooks.Carried = function(role, otherId, pose)
end

---@param role string "carrier" or "carried"
---@param otherId integer the server id of the other player
---@param pose string the key of the pose
Config.Hooks.Released = function(role, otherId, pose)
end
