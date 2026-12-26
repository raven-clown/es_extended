--@ Where the server finds players, their jobs and their cash, and how it talks to them. Change this file to use another framework.
--@ For cash one rule has to hold: take, give and mark change the player in memory, and FrameworkSave writes money and marks of the player
--@ together in one command. That is how a fine survives a crash
local ESX = exports.raven_core:getSharedObject()

local MARKS <const> = "raven_police"
local SAVE_MOST <const> = 15000

local function read(xPlayer)
    local job = xPlayer.job or {}
    --@ Jobs without duty are always on duty
    local self = { source = xPlayer.source, identifier = xPlayer.identifier, job = { name = job.name, grade = tonumber(job.grade) or 0, onDuty = job.onDuty ~= false } }

    function self.name()
        return xPlayer.getName()
    end

    --@ What the identity card shows
    ---@return table { name, job, jobLabel, birth, sex, height }
    function self.card()
        local about = xPlayer.variables or {}
        return { name = xPlayer.getName(), job = job.name, jobLabel = job.label or job.name, birth = about.dateofbirth, sex = about.sex, height = tonumber(about.height) }
    end

    ---@param account string An account of the framework
    ---@return integer
    function self.money(account)
        local entry = xPlayer.getAccount(account)
        return entry and math.floor(tonumber(entry.money) or 0) or 0
    end

    function self.take(account, amount, reason)
        xPlayer.removeAccountMoney(account, amount, reason)
    end

    function self.give(account, amount, reason)
        xPlayer.addAccountMoney(account, amount, reason)
    end

    --@ Numbers that are saved in the same row as the money, see shared/domain/marks.lua of raven_lib
    ---@return integer[]
    function self.marks()
        return RavenMarks.read(xPlayer.getMeta()[MARKS])
    end

    ---@param marks integer[] empty takes them away
    function self.mark(marks)
        if #marks > 0 then
            xPlayer.setMeta(MARKS, marks)
        elseif xPlayer.getMeta()[MARKS] ~= nil then
            xPlayer.clearMeta(MARKS)
        end
    end

    --@ Clothes on top of their own ones, which are not changed. nil takes them off
    ---@param clothes table|nil keys of the skin
    ---@return boolean done false while their skin is not there yet
    function self.dress(clothes)
        if clothes then
            return xPlayer.setOutfit("raven_police:jail", clothes) == true
        end
        xPlayer.removeOutfit("raven_police:jail")
        return true
    end

    return self
end

local LEAVING <const> = { "dropping" }

--@ The player as raven_police reads them, nil without a character and while they leave
function Config.FrameworkPlayer(playerId)
    local xPlayer = playerId and ESX.GetPlayerFromId(playerId)
    return xPlayer and not xPlayer.dropping and read(xPlayer) or nil
end

--@ The same by the identifier, nil when they are not here
function Config.FrameworkPlayerOf(identifier)
    local playerId = ESX.GetPlayerIdFromIdentifier(identifier)
    return playerId and Config.FrameworkPlayer(playerId) or nil
end

--@ True while a player who left is still being saved: they are not here any more, and what their row says is not the last word yet
function Config.FrameworkLeaving(identifier)
    local playerId = ESX.GetPlayerIdFromIdentifier(identifier)
    local xPlayer = playerId and ESX.GetPlayerFromId(playerId, LEAVING)
    return xPlayer ~= nil and xPlayer ~= false and xPlayer.dropping == true
end

--@ Saves the player now and waits for it. What it answers is no proof: raven_police reads the marks from the database afterwards
function Config.FrameworkSave(playerId)
    local done, over = promise.new(), false
    local function finish()
        if not over then
            over = true
            done:resolve(true)
        end
    end
    exports.raven_core:SavePlayer(playerId, finish)
    SetTimeout(SAVE_MOST, finish)
    Citizen.Await(done)
end

--@ The anti-cheat leaves the player alone for a moment, before they are moved
function Config.FrameworkExempt(playerId, ms)
    pcall(function()
        exports.raven_core:setAntiCheatExempt(playerId, ms, "movement")
    end)
end

--@ Moves a player, into jail and out of it. Their game gets raven_police:moved right after it and waits for the ground
---@param place table { x, y, z, w }
function Config.FrameworkMove(playerId, place)
    Config.FrameworkExempt(playerId, 10000)
    local ped = GetPlayerPed(playerId)
    if ped ~= 0 then
        SetEntityCoords(ped, place.x, place.y, place.z, false, false, false, false)
        SetEntityHeading(ped, place.w)
    end
end

--@ An event of the client that is checked before run(playerId, ...) gets it: not too often, not too big, with a character
---@param options table|nil { down = true also from players who are down, bytes = the longest text }
function Config.FrameworkEvent(name, run, options)
    options = options or {}
    local ok, why = exports.raven_core:secureEvent(name, {
        rate = Config.RateLimit,
        payload = { args = 4, string = options.bytes or 64, depth = 1, entries = 8 },
        alive = not options.down,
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

local printed = {}

--@ Something the menu and the window can never send. The anti-cheat of the core writes it down, and does more once Actions there names
--@ "police"
function Config.FrameworkFlag(playerId, detail)
    local ok = pcall(function()
        return exports.raven_core:report(playerId, "police", detail)
    end)
    local now = GetGameTimer()
    if ok or printed[playerId] and now - printed[playerId] < 10000 then
        return
    end
    printed[playerId] = now
    Console.cheat("police", "%s (id %s) %s", GetPlayerName(playerId), playerId, detail)
end

local notice = RavenNotice.new(Config.Locale)

--@ Sends the number of a text, the client shows it with Config.Hooks.Notify in config.functions.client.lua.
--@ kind is "success", "error" or "info". The rest fills the %s of the text. playerId -1 is everybody
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_police:notify", playerId, notice.pack(key, kind, ...))
end

--@ raven_logs when it runs, the Discord logs of the core otherwise
---@param actor number|string|nil A player id or an identifier
---@param fields table|nil { { name, value }, ... }
---@param data table|nil The same for searching in raven_logs
function Config.FrameworkLog(title, message, actor, fields, data)
    local category = Config.LogCategory
    local how = Config.Logs and Config.Logs[title]
    if how == false or type(category) ~= "string" or category == "" then
        return
    end
    if GetResourceState("raven_logs") == "started" then
        local ok = pcall(function()
            exports.raven_logs:log({
                category = category,
                event = "police:" .. title:lower():gsub("%s+", "_"),
                title = title,
                message = message,
                actor = actor,
                fields = fields,
                data = data,
            })
        end)
        if ok then
            return
        end
    end
    for _, field in ipairs(fields or {}) do
        message = ("%s\n%s: %s"):format(message, field.name, field.value)
    end
    pcall(ESX.DiscordLog, category, title, type(how) == "string" and how or "default", message, actor)
end
