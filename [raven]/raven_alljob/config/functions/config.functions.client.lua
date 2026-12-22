Config.Hooks = Config.Hooks or {}

--@ Can and Will hooks run before something happens. Return false to stop it, and a text or a key of config.locale.lua
--@ to say why: return false, "err_far". The hooks without Will run after it happened. The server has the same hooks in
--@ config.functions.server.lua, put rules that must hold there

--@ Every message raven_alljob shows. kind is "success", "error" or "info", code is the key of the text in config.locale.lua
--@ (nil for a text of your own), so one message can be handled on its own: if code == "err_full" then ... end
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

--@ Run when the player walks into the area of a job they may work, and out of it again
Config.Hooks.EnteredJob = function(jobId)
end

Config.Hooks.ExitedJob = function(jobId)
end

--@ Runs when the player presses the gather key at a spot. spot is its number in the job
Config.Hooks.WillGather = function(jobId, spot)
    return true
end

--@ Run when the animation starts and ends, for your own progress bar for example. done is false when it was cancelled
Config.Hooks.GatherStarted = function(jobId, duration)
end

Config.Hooks.GatherEnded = function(jobId, done)
end

--@ items = { { item, label, trunk = into the trunk, player = into the inventory, lost } }
Config.Hooks.OnGather = function(jobId, items, xp)
end

--@ track is the job id when the job has no track
Config.Hooks.OnLevel = function(track, level)
end

--@ Runs before the job board opens
Config.Hooks.CanOpenBoard = function()
    return true
end

Config.Hooks.BoardOpened = function()
end

Config.Hooks.BoardClosed = function()
end

--@ Runs after the prop of a spot is placed and before it is removed
Config.Hooks.PropSpawned = function(jobId, entity, spot)
end

Config.Hooks.PropRemoved = function(jobId, entity, spot)
end
