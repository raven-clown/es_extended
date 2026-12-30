--@ Where the server finds players and their bag. Change this file to use another framework.
--@ One rule has to hold: take, give and mark change the player in memory, and FrameworkSave writes bag and marks of the player together
--@ in one command. That is how a seed or a harvest survives a crash
local ESX = exports.raven_core:getSharedObject()

local MARKS <const> = "raven_garden"
local SAVE_MOST <const> = 15000

local function read(xPlayer)
    local self = { source = xPlayer.source, identifier = xPlayer.identifier, name = xPlayer.getName() }

    --@ How many of an item the player has
    ---@param item string the name of the item
    ---@return integer
    function self.count(item)
        local held = xPlayer.getInventoryItem(item)
        return held and tonumber(held.count) or 0
    end

    --@ Whether all of them fit together: weight, and the limit of each item
    ---@param things table[] { { item, count }, ... }
    ---@return boolean
    function self.fits(things)
        local weight, most = xPlayer.getWeight(), xPlayer.getMaxWeight()
        for _, thing in ipairs(things) do
            local item = xPlayer.getInventoryItem(thing.item)
            if not item then
                return false
            end
            local limit = tonumber(item.limit) or -1
            weight = weight + (tonumber(item.weight) or 0) * thing.count
            if weight > most or limit >= 0 and (tonumber(item.count) or 0) + thing.count > limit then
                return false
            end
        end
        return true
    end

    ---@param item string the name of the item
    ---@param count integer how many
    ---@param reason string what the log says
    function self.take(item, count, reason)
        xPlayer.removeInventoryItem(item, count, reason)
    end

    ---@param item string the name of the item
    ---@param count integer how many
    ---@param reason string what the log says
    ---@param force boolean|nil also over the weight, for something that goes back
    function self.give(item, count, reason, force)
        xPlayer.addInventoryItem(item, count, reason, force)
    end

    --@ The pieces of an item whose uses the core counts, an empty list without any and for a core that does not count
    ---@param item string the main name of the item
    ---@return table[] pieces { { name, left, max, count }, ... }
    function self.pieces(item)
        local ok, pieces = pcall(function()
            return exports.raven_core:getItemPieces(self.source, item)
        end)
        return ok and pieces or {}
    end

    --@ Another number of uses in one of them, in one step
    ---@param piece string its name from the list above
    ---@param left integer how many are left from now on
    ---@param reason string what the log says
    ---@return boolean changed
    function self.level(piece, left, reason)
        local ok, changed = pcall(function()
            return exports.raven_core:setItemLeft(self.source, piece, left, { reason = reason })
        end)
        return ok and changed == true
    end

    --@ Numbers that are saved in the same row as the bag, see shared/domain/marks.lua of raven_lib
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

    return self
end

local LEAVING <const> = { "dropping" }

--@ The player as raven_garden reads them, nil without a character and while they leave
---@param playerId integer the server id of the player
---@return table|nil the player, nil without a character
function Config.FrameworkPlayer(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    return xPlayer and not xPlayer.dropping and read(xPlayer) or nil
end

--@ The same by the identifier, nil when they are not here
---@param identifier string the identifier of the character
---@return table|nil the player, nil when they are not in the city
function Config.FrameworkPlayerOf(identifier)
    local playerId = ESX.GetPlayerIdFromIdentifier(identifier)
    return playerId and Config.FrameworkPlayer(playerId) or nil
end

--@ True while a player who left is still being saved: they are not here any more, and what their row says is not the last word yet
---@param identifier string the identifier of the character
---@return boolean true while their row is still being saved
function Config.FrameworkLeaving(identifier)
    local playerId = ESX.GetPlayerIdFromIdentifier(identifier)
    if not playerId then
        return false
    end
    local xPlayer = ESX.GetPlayerFromId(playerId, LEAVING)
    return xPlayer ~= nil and xPlayer.dropping == true
end

--@ Saves the player now and waits for it. What it answers is no proof: raven_garden reads the marks from the database afterwards
---@param playerId integer the server id of the player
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

--@ Calls run(playerId) when the player uses the item in their bag
---@param item string the name of the item
---@param run fun(playerId: integer, piece: string|nil) called when a player uses it, piece is which one when the core counts its uses
function Config.FrameworkUsable(item, run)
    ESX.RegisterUsableItem(item, function(playerId, _, piece)
        run(playerId, piece)
    end)
end

--@ How often a piece can still be used
---@param item string the name of a piece, or the main name for a new one
---@return integer|nil uses nil for an item without uses and for a core that does not count them
function Config.FrameworkUses(item)
    local ok, piece = pcall(function()
        return exports.raven_core:describeItem(item)
    end)
    return ok and piece and piece.left or nil
end

--@ Which items of the config the server does not have, once they are loaded
---@param names string[] the names of the items
---@param run fun(missing: string[]) called once
function Config.FrameworkMissing(names, run)
    CreateThread(function()
        while not exports.raven_core:isReady() do
            Wait(500)
        end
        local items, missing = ESX.GetItems() or {}, {}
        for _, name in ipairs(names) do
            if not items[name] then
                missing[#missing + 1] = name
            end
        end
        run(missing)
    end)
end

--@ An event of the client that is checked before run(playerId, ...) gets it: not too often, not too big, with a character, alive
---@param name string the name of the event
---@param run fun(playerId: integer, ...: any) called when it passed the checks
---@param down boolean|nil true: also from players who are down
function Config.FrameworkEvent(name, run, down)
    local ok, why = exports.raven_core:secureEvent(name, {
        rate = Config.RateLimit,
        payload = { args = 6, string = 16, depth = 1, entries = 1 },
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

--@ The time of the work and the way to the place are watched by the core, with its own checks of the anti-cheat
---@param playerId integer the server id of the player
---@param action string "plant", "water", "feed", "harvest" or "refill"
---@param duration integer in milliseconds
---@param coords vector3 the place in the world
---@param radius number how far from it they may be, in metres
---@return boolean started
function Config.FrameworkWorkStart(playerId, action, duration, coords, radius)
    return (exports.raven_core:startFarm(playerId, "raven_garden:" .. action, { duration = duration, coords = coords, radius = radius }))
end

---@param playerId integer the server id of the player
---@param action string the name it was started with
---@return boolean done
---@return string|nil why "early", "far", "expired", "none", "offline" or "bucket"
function Config.FrameworkWorkDone(playerId, action)
    return exports.raven_core:claimFarm(playerId, "raven_garden:" .. action)
end

---@param playerId integer the server id of the player
---@param action string the name it was started with
function Config.FrameworkWorkStop(playerId, action)
    exports.raven_core:cancelFarm(playerId, "raven_garden:" .. action)
end

local printed = {}

--@ Something the game never asks for by itself. The anti-cheat of the core writes it down, and does more once Actions there names "garden"
---@param playerId integer the server id of the player
---@param detail string what happened, for the log
function Config.FrameworkFlag(playerId, detail)
    local ok, taken = pcall(function()
        return exports.raven_core:report(playerId, "garden", detail)
    end)
    local now = GetGameTimer()
    if ok and taken or printed[playerId] and now - printed[playerId] < 10000 then
        return
    end
    printed[playerId] = now
    Console.cheat("garden", "%s (id %s) %s", GetPlayerName(playerId), playerId, detail)
end

--@ Whether somebody may use a part of the staff command
---@param playerId integer the server id of the player
---@param right string "look", "remove" or "restore"
---@return boolean
function Config.FrameworkCan(playerId, right)
    local rule = (Config.Staff.rights or {})[right]
    if type(rule) ~= "table" then
        return false
    end
    if type(rule.permission) == "string" and GetResourceState("raven_admin") == "started" then
        local ok, answer = pcall(function()
            return exports.raven_admin:can(playerId, rule.permission)
        end)
        if ok then
            return answer == true
        end
    end
    local xPlayer = ESX.GetPlayerFromId(playerId)
    local group = xPlayer and xPlayer.getGroup()
    for _, name in ipairs(type(rule.groups) == "table" and rule.groups or {}) do
        if group ~= nil and name == group then
            return true
        end
    end
    return false
end

local notice = RavenNotice.new(Config.Locale)

--@ Sends the number of a text, the client shows it with Config.Hooks.Notify in config.functions.client.lua.
--@ kind is "success", "error" or "info". The rest fills the %s of the text
---@param playerId integer the server id of the player
---@param key string the name of a text in config.locale.lua
---@param kind string "success", "error" or "info"
---@param ... any the values for the %s of the text
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_garden:notify", playerId, notice.pack(key, kind, ...))
end

--@ raven_logs when it runs, the Discord logs of the core otherwise
---@param title string the heading, also the key in Config.Logs
---@param message string what happened
---@param actor integer|string|nil who did it: a server id, an identifier or nil for a script
---@param target integer|string|nil whose plant it was
---@param data table|nil the same for searching in raven_logs
function Config.FrameworkLog(title, message, actor, target, data)
    local category = Config.LogCategory
    local how = Config.Logs and Config.Logs[title]
    if how == false or type(category) ~= "string" or category == "" then
        return
    end
    if GetResourceState("raven_logs") == "started" then
        local ok = pcall(function()
            exports.raven_logs:log({
                category = category,
                event = "garden:" .. title:lower():gsub("%s+", "_"),
                title = title,
                message = message,
                actor = actor,
                target = target,
                data = data,
            })
        end)
        if ok then
            return
        end
    end
    pcall(ESX.DiscordLog, category, title, type(how) == "string" and how or "default", message, actor, { target = target })
end
