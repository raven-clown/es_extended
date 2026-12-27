--@ Where the server finds players and tells the anti-cheat of the core. Change this file to use another framework
local ESX = exports.raven_core:getSharedObject()

--@ { name, job, grade, onDuty }, nil while the player has no character
---@param playerId integer the server id of the player
---@return table|nil { name, job, grade, onDuty }, nil without a character
function Config.FrameworkPerson(playerId)
    if GetResourceState("raven_core") ~= "started" then
        return nil
    end
    local fields = exports.raven_core:getFields(playerId, { "name", "job", "dropping" })
    if not fields or fields.dropping then
        return nil
    end
    local job = fields.job
    return {
        name = fields.name,
        job = job and job.name,
        grade = job and tonumber(job.grade) or 0,
        onDuty = not job or job.onDuty ~= false,
    }
end

--@ An event of the client that is checked before run(playerId, ...) gets it: not too often, not too big, with a character, alive
---@param name string the name of the event
---@param run fun(playerId: integer, ...: any) called when it passed the checks
---@param down boolean|nil true: also from players who are down
function Config.FrameworkEvent(name, run, down)
    local ok, why = exports.raven_core:secureEvent(name, {
        rate = Config.RateLimit,
        payload = { args = 2, string = 16, depth = 1, entries = 1 },
        alive = not down,
        notFrozen = not down,
    }, function(playerId, ...)
        local args = table.pack(...)
        CreateThread(function()
            run(playerId, table.unpack(args, 1, args.n))
        end)
    end)
    if not ok then
        Console.error("events", "the event %s could not be registered: %s", name, tostring(why))
    end
end

--@ Who is carried moves without walking. The anti-cheat leaves the movement of this player alone for ms, and never for longer: it is
--@ said again as long as they are carried
---@param playerId integer the server id of the player
---@param ms integer how long, in milliseconds
function Config.FrameworkExempt(playerId, ms)
    pcall(function()
        exports.raven_core:setAntiCheatExempt(playerId, ms, "movement")
    end)
end

--@ Moves a player into the dimension of who carries them. The core refuses where they may not go by themself or where it is full
---@param playerId integer the server id of the player
---@param bucket integer the number of the dimension
---@param force boolean|nil Back to where they were, nothing refuses that
---@return boolean moved
function Config.FrameworkDimension(playerId, bucket, force)
    local ok, moved = pcall(function()
        return exports.raven_core:setDimension(playerId, bucket, { vehicles = "leave", force = force == true })
    end)
    --@ The dimensions of the core are turned off
    if not ok and tostring(moved):find("No such export", 1, true) then
        SetPlayerRoutingBucket(playerId, bucket)
        return true
    end
    return ok and moved == true
end

--@ Something the game never asks for by itself. The anti-cheat of the core writes it down, and does more once Actions there names "hold"
---@param playerId integer the server id of the player
---@param detail string what happened, for the log
function Config.FrameworkFlag(playerId, detail)
    local ok, taken = pcall(function()
        return exports.raven_core:report(playerId, "hold", detail)
    end)
    if not ok or not taken then
        Console.cheat("carrying", "%s (id %s) %s", GetPlayerName(playerId), playerId, detail)
    end
end

local notice = RavenNotice.new(Config.Locale)

--@ Sends the number of a text, the client shows it with Config.Hooks.Notify in config.functions.client.lua.
--@ kind is "success", "error" or "info". The rest fills the %s of the text
---@param playerId integer the server id of the player
---@param key string the name of a text in config.locale.lua
---@param kind string "success", "error" or "info"
---@param ... any the values for the %s of the text
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_hold:notify", playerId, notice.pack(key, kind, ...))
end

--@ raven_logs when it runs, the Discord logs of the core otherwise. target is the player it was done to
---@param title string the heading, also the key in Config.Logs
---@param message string what happened
---@param actor integer|string|nil who did it: a server id, an identifier or nil for a script
---@param target integer|string|nil who it was done to
function Config.FrameworkLog(title, message, actor, target)
    local category = Config.LogCategory
    local how = Config.Logs and Config.Logs[title]
    if how == false or type(category) ~= "string" or category == "" then
        return
    end
    if GetResourceState("raven_logs") == "started" then
        local ok = pcall(function()
            exports.raven_logs:log({
                category = category,
                event = "hold:" .. title:lower():gsub("%s+", "_"),
                title = title,
                message = message,
                actor = actor,
                target = target,
            })
        end)
        if ok then
            return
        end
    end
    pcall(ESX.DiscordLog, category, title, type(how) == "string" and how or "default", message, actor, { target = target })
end
