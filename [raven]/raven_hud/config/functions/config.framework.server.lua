--@ Where the server finds players and tells the anti-cheat of the core. Change this file to use another framework

--@ An event of the client that is checked before run(playerId, ...) gets it: not too often, not too big, with a character, alive
---@param name string the name of the event
---@param always boolean true for something a player who is dead, frozen or without a character sends as well
---@param run fun(playerId: integer, ...: any) called when it passed the checks
function Config.FrameworkEvent(name, always, run)
    local ok, why = exports.raven_core:secureEvent(name, {
        rate = Config.RateLimit,
        payload = { args = 2, string = 8, depth = 1, entries = 1 },
        loaded = not always,
        alive = not always,
        notFrozen = not always,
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

--@ Something the car panel never sends. The anti-cheat of the core writes it down, and does more once Actions there names "hud"
---@param playerId integer the server id of the player
---@param detail string what happened, for the log
function Config.FrameworkFlag(playerId, detail)
    local ok, taken = pcall(function()
        return exports.raven_core:report(playerId, "hud", detail)
    end)
    if not ok or not taken then
        Console.cheat("vehicle", "%s (id %s) %s", GetPlayerName(playerId), playerId, detail)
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
    TriggerClientEvent("raven_hud:notify", playerId, notice.pack(key, kind, ...))
end

--@ Tells which job everybody has and whether they are on duty: once for all who are here, then with every change
---@param set fun(playerId: integer, job: string|nil, onDuty: boolean)
---@param drop fun(playerId: integer)
function Config.FrameworkDuty(set, drop)
    local route = Config.EventRoute
    local function tell(playerId, job)
        playerId = tonumber(playerId)
        if playerId and type(job) == "table" then
            set(playerId, job.name, job.onDuty ~= false)
        end
    end
    AddEventHandler(route.playerLoaded, function(playerId, player)
        tell(playerId, type(player) == "table" and player.job)
    end)
    AddEventHandler(route.setJob, function(playerId, job)
        tell(playerId, job)
    end)
    AddEventHandler(route.setDuty, function(playerId, onDuty, job)
        playerId = tonumber(playerId)
        if playerId and type(job) == "table" then
            set(playerId, job.name, onDuty ~= false)
        end
    end)
    AddEventHandler(route.playerLogout, function(playerId)
        drop(tonumber(playerId))
    end)
    AddEventHandler("playerDropped", function()
        drop(tonumber(source))
    end)
    for i, playerId in ipairs(GetPlayers()) do
        local fields = exports.raven_core:getFields(tonumber(playerId), { "job", "dropping" })
        if fields and not fields.dropping then
            tell(playerId, fields.job)
        end
        if i % 100 == 0 then
            Wait(0)
        end
    end
end
