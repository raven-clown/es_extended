Config.Hooks = Config.Hooks or {}

--@ Can and Will hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua
--@ to say why: return false, "err_far". The hooks without Will run after it happened. The server has the same hooks in
--@ config.functions.server.lua, put rules that must hold there

--@ Every message raven_alljob shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
--@ (nil for a text of your own), so one message can be handled on its own: if code == "err_full" then ... end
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

--@ Run when the player walks into the area of a job they may work, and out of it again
---@param jobId string the id of the job
Config.Hooks.EnteredJob = function(jobId)
end

---@param jobId string the id of the job
Config.Hooks.ExitedJob = function(jobId)
end

--@ Runs when the player presses the gather key at a spot. spot is its number in the job
---@param jobId string the id of the job
---@param spot integer the number of the spot in the job
---@return boolean|nil false stops it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.WillGather = function(jobId, spot)
    return true
end

--@ Run when the animation starts and ends, for your own progress bar for example. done is false when it was cancelled
---@param jobId string the id of the job
---@param duration integer how long it takes, in milliseconds
Config.Hooks.GatherStarted = function(jobId, duration)
end

---@param jobId string the id of the job
---@param done boolean false when it was cancelled
Config.Hooks.GatherEnded = function(jobId, done)
end

--@ items = { { item, label, trunk = into the trunk, player = into the inventory, lost } }
---@param jobId string the id of the job
---@param items table[] { item, label, trunk, player, lost }
---@param xp number how much experience it gave
Config.Hooks.OnGather = function(jobId, items, xp)
end

--@ track is the job id when the job has no track
---@param track string the track, or the id of the job when it has none
---@param level integer the new level
Config.Hooks.OnLevel = function(track, level)
end

--@ Runs before the job board opens
---@return boolean|nil false refuses it
---@return string|nil why, a text or a key of config.locale.lua
Config.Hooks.CanOpenBoard = function()
    return true
end

Config.Hooks.BoardOpened = function()
end

Config.Hooks.BoardClosed = function()
end

--@ Runs after the prop of a spot is placed and before it is removed
---@param jobId string the id of the job
---@param entity integer the handle of the entity
---@param spot integer the number of the spot in the job
Config.Hooks.PropSpawned = function(jobId, entity, spot)
end

---@param jobId string the id of the job
---@param entity integer the handle of the entity
---@param spot integer the number of the spot in the job
Config.Hooks.PropRemoved = function(jobId, entity, spot)
end
