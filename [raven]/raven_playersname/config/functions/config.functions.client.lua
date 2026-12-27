Config.Hooks = Config.Hooks or {}

--@ Every message of raven_playersname. kind is "success", "error" or "info", key is the name of the text in config.locale.lua
---@param text string what it says
---@param kind string "success", "error" or "info"
---@param key string|nil the key in config.locale.lua, nil for a text of your own
Config.Hooks.Notify = function(text, kind, key)
    if GetResourceState("raven_notify") == "started" then
        exports.raven_notify:push({ text = text, kind = kind })
        return
    end
    TriggerEvent("esx:showNotification", text, kind)
end

--@ True while no name should show, asked every Config.Refresh ms. For a cutscene or a menu that covers the screen
--@ a script can also use exports.raven_playersname:hide(true)
---@return boolean true while no name should show
Config.Hooks.Hidden = function()
    return Config.HideInPause and IsPauseMenuActive()
end

--@ Runs before a label is put together. label = { id, name, account, job, grade, group, ping, health, armor, talking, tag, color }.
--@ Change the fields to change what shows, set one to nil to leave it out, return false for no label at all.
--@ It runs for every name on screen each Config.Refresh ms, so keep it short
--@ Config.Hooks.WillShowName = function(serverId, ped, label)
--@     if exports.my_disguise:isDisguised(serverId) then label.name = "Unknown" end
--@ end

--@ Health and armor in percent, for a medical script with values of its own
---@param serverId integer the server id of the player
---@param ped integer the handle of the ped
---@return number 0 to 100
Config.Hooks.Health = function(serverId, ped)
    local most = GetEntityMaxHealth(ped)
    --@ A player is dead at 100
    return (GetEntityHealth(ped) - 100) * 100 / math.max(1, most - 100)
end

---@param serverId integer the server id of the player
---@param ped integer the handle of the ped
---@return number 0 to 100
Config.Hooks.Armor = function(serverId, ped)
    return GetPedArmour(ped)
end

--@ For a voice script that tells the game nothing about who talks. player is the number on this client
---@param serverId integer the server id of the player
---@param player integer the number of the player on this client
---@return boolean true while they talk
Config.Hooks.Talking = function(serverId, player)
    return MumbleIsPlayerTalking(player) or NetworkIsPlayerTalking(player)
end

---@param serverId integer the server id of the player
---@param ped integer the handle of the ped
---@return boolean true when the player is down
Config.Hooks.Dead = function(serverId, ped)
    return Player(serverId).state.isDead or IsPedDeadOrDying(ped, true)
end

--@ Names went on or off for this player, by the key, the server or a rule
---@param on boolean true when names are shown now
Config.Hooks.OnToggled = function(on)
end
