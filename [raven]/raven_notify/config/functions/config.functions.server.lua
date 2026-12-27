Config.Hooks = Config.Hooks or {}

--@ Writes an announcement down, source is 0 for the console. Change it to use your own log resource
---@param source integer the server id of who announced it, 0 for the console
---@param message string the sender and the text
function Config.Log(source, message)
    local category = Config.LogCategory
    if type(category) ~= "string" or category == "" or GetResourceState("raven_logs") ~= "started" then
        return
    end
    pcall(function()
        exports.raven_logs:log({
            category = category,
            event = "notify:announced",
            title = "Announced",
            message = message,
            actor = source > 0 and source or nil,
        })
    end)
end

--@ Runs before the server sends a message. target is a player id, a list of ids or -1 for everyone.
--@ options is what the script passed, change its fields to change the message. Return false to leave it out.
--@ A template comes as { template = "name", values = { ... } }, its fields can not be changed here
---@param target integer|integer[] a server id, a list of them or -1 for everyone
---@param options table what the script passed
---@return boolean|nil false leaves it out
Config.Hooks.WillSend = function(target, options)
    return true
end

---@param target integer|integer[] a server id, a list of them or -1 for everyone
---@param options table what was sent
Config.Hooks.OnSent = function(target, options)
end

--@ The ids of everyone in a job from a grade up, for messages to { job = "police", grade = 2 }
local core
AddEventHandler("onResourceStart", function(name)
    if name == "raven_core" then
        core = nil
    end
end)

---@param job string the name of the job
---@param grade integer the lowest grade that counts
---@return integer[] the server ids
Config.Hooks.JobPlayers = function(job, grade)
    if GetResourceState("raven_core") ~= "started" then
        return {}
    end
    core = core or exports.raven_core:getSharedObject()
    local ids = core.GetExtendedPlayers("job", job, true)
    if grade <= 0 then
        return ids
    end
    local high = {}
    for i = 1, #ids do
        local has = exports.raven_core:getJob(ids[i])
        if has and has.grade >= grade then
            high[#high + 1] = ids[i]
        end
    end
    return high
end

--@ May this player announce as this sender. sender is a name in Config.Announce.senders, require is what its entry says
---@param source integer the server id, 0 for the console
---@param sender string the name in Config.Announce.senders
---@param require table|nil the rule of its entry
---@return boolean true lets them announce
Config.Hooks.CanAnnounce = function(source, sender, require)
    local ace = IsPlayerAceAllowed(source, ("raven_notify.announce.%s"):format(sender))
    if ace and ace ~= 0 then
        return true
    end
    if type(require) ~= "table" or GetResourceState("raven_core") ~= "started" then
        return false
    end
    return exports.raven_core:meetsRequirement(source, require) == true
end

--@ Runs before an announcement of a player, the console or the list Config.Announce.auto (source 0) goes out.
--@ entry = { text, sender = its number, seconds, times }. Change the fields to change it, return false to stop it
---@param source integer the server id, 0 for the console
---@param entry table { text, sender = its number, seconds, times }
---@return boolean|nil false stops it
Config.Hooks.WillAnnounce = function(source, entry)
    return true
end

--@ It went out, the place to log it
---@param source integer the server id, 0 for the console
---@param entry table { text, sender = its number, seconds, times }
Config.Hooks.OnAnnounced = function(source, entry)
end
