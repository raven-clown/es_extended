Config.Hooks = Config.Hooks or {}

--@ Will and Can hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua to say why:
--@ return false, "no_phone". The other hooks run after it happened

--@ Before the phone opens
Config.Hooks.CanOpen = function(playerId)
    return true
end

Config.Hooks.Opened = function(playerId)
end

Config.Hooks.Closed = function(playerId)
end

--@ Before a picture is kept. picture = { bytes, width, height }
Config.Hooks.WillAddPicture = function(playerId, picture)
    return true
end

--@ name is what the picture is called from now on, exports.raven_phone:removePicture takes it away again
Config.Hooks.PictureAdded = function(playerId, name)
end

--@ Before a name or a text others see changes. The place for a list of words nobody may use
Config.Hooks.WillChangeProfile = function(playerId, name, about)
    return true
end

--@ Before a notification of a script goes out. notice = { app, title, text }
Config.Hooks.WillNotify = function(playerId, notice)
    return true
end

--@ True when the player is dead
Config.Hooks.IsDead = function(playerId)
    if Player(playerId).state.isDead == true then
        return true
    end
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and GetEntityHealth(ped) <= 0
end

--@ True while the player may not touch their things, for example handcuffed or being robbed. The default asks raven_core's item guards
Config.Hooks.ItemGuarded = function(playerId)
    local ok, guarded = pcall(function()
        return exports.raven_core:isItemGuarded(playerId)
    end)
    return ok and guarded == true
end
