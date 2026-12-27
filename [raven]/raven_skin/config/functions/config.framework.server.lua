--@ Where the server finds players, their money and their character. Change this file to use another framework.
--@ One rule has to hold: take, give and setNote change the player in memory, and FrameworkSave writes money and note of the player
--@ together in one command. That is how paid clothes survive a crash
local ESX = exports.raven_core:getSharedObject()

local NOTE <const> = "raven_skin"
local SAVE_MOST <const> = 15000
local RANK_SHOWN <const> = 100

local function copy(value)
    if type(value) ~= "table" then
        return value
    end
    local out = {}
    for key, entry in pairs(value) do
        out[key] = copy(entry)
    end
    return out
end

local function read(xPlayer)
    local self = { source = xPlayer.source, identifier = xPlayer.identifier, job = xPlayer.job and xPlayer.job.name, grade = xPlayer.job and xPlayer.job.grade or 0 }
    --@ Jobs without duty are always on duty
    self.duty = xPlayer.job ~= nil and xPlayer.job.onDuty ~= false

    ---@return string
    function self.name()
        return xPlayer.getName()
    end

    ---@return string the group of the player, for example "admin"
    function self.group()
        return xPlayer.getGroup()
    end

    ---@param account string An account of the framework
    ---@return integer|nil money nil when there is no such account
    function self.money(account)
        local entry = xPlayer.getAccount(account)
        return entry and math.floor(tonumber(entry.money) or 0) or nil
    end

    ---@param account string the account: "money", "bank" or "black_money"
    ---@param amount integer how much
    ---@param reason string what the log says
    function self.take(account, amount, reason)
        xPlayer.removeAccountMoney(account, amount, reason)
    end

    ---@param account string the account: "money", "bank" or "black_money"
    ---@param amount integer how much
    ---@param reason string what the log says
    function self.give(account, amount, reason)
        xPlayer.addAccountMoney(account, amount, reason)
    end

    local gangs = nil

    ---@return table[] gangs { { id, tag }, ... }, empty without raven_gangsystem
    function self.gangs()
        if not gangs then
            gangs = {}
            if GetResourceState("raven_gangsystem") == "started" then
                local ok, list = pcall(function()
                    return exports.raven_gangsystem:marketGangs(xPlayer.source)
                end)
                gangs = ok and type(list) == "table" and list or gangs
            end
        end
        return gangs
    end

    ---@param name string the name of the rank
    ---@return integer level 0 without the rank
    function self.rank(name)
        return tonumber((exports.raven_core:getRank(xPlayer.source, name))) or 0
    end

    ---@param name string the name of the item
    ---@return integer
    function self.item(name)
        local held = xPlayer.getInventoryItem(name)
        return held and tonumber(held.count) or 0
    end

    --@ What raven_skin remembers about the player, saved in the same row as the money: { slots, wait = { id, skin } }
    ---@return table { slots, wait = { id, skin } }, empty for a new character
    function self.note()
        local note = xPlayer.getMeta()[NOTE]
        return type(note) == "table" and copy(note) or {}
    end

    ---@param note table empty takes it away
    function self.setNote(note)
        if next(note) then
            xPlayer.setMeta(NOTE, copy(note))
        elseif xPlayer.getMeta()[NOTE] ~= nil then
            xPlayer.clearMeta(NOTE)
        end
    end

    return self
end

--@ The player as raven_skin reads them, nil without a character and while they leave
---@param playerId integer the server id of the player
---@return table|nil the player, nil without a character
function Config.FrameworkPlayer(playerId)
    local xPlayer = playerId and ESX.GetPlayerFromId(playerId)
    return xPlayer and not xPlayer.dropping and read(xPlayer) or nil
end

--@ The same by the identifier, nil when they are not here
---@param identifier string the identifier of the character
---@return table|nil the player, nil when they are not in the city
function Config.FrameworkPlayerOf(identifier)
    local playerId = ESX.GetPlayerIdFromIdentifier(identifier)
    return playerId and Config.FrameworkPlayer(playerId) or nil
end

---@param playerId integer the server id of the player
---@return string|nil identifier Also of somebody who leaves this moment
function Config.FrameworkIdentifier(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    return xPlayer and xPlayer.identifier or nil
end

---@param start fun(finish: fun(value: any))
local function await(start)
    local done, over = promise.new(), false
    local function finish(value)
        if not over then
            over = true
            done:resolve(value == true)
        end
    end
    start(finish)
    SetTimeout(SAVE_MOST, finish)
    return Citizen.Await(done)
end

--@ Saves the player now and waits for it. What it answers is no proof: raven_skin reads the note from the database afterwards
---@param playerId integer the server id of the player
function Config.FrameworkSave(playerId)
    await(function(finish)
        exports.raven_core:SavePlayer(playerId, finish)
    end)
end

--@ The character itself. raven_core owns it, puts it on and stores it

--@ What the player owns, without uniforms and other outfits that are put on top for a while
---@param playerId integer the server id of the player
---@return table<string, integer>|nil
function Config.FrameworkSkin(playerId)
    return exports.raven_core:getPlayerSkin(playerId)
end

--@ What everybody sees now, with uniforms and other outfits on top
---@param playerId integer the server id of the player
---@return table<string, integer>|nil
function Config.FrameworkAppearance(playerId)
    return exports.raven_core:getPlayerAppearance(playerId)
end

--@ Puts something on for good, still without writing it to the database
---@param playerId integer the server id of the player
---@param changes table<string, integer>
---@return boolean
function Config.FrameworkWear(playerId, changes)
    exports.raven_core:removePlayerOutfit(playerId, "client")
    return exports.raven_core:updatePlayerSkin(playerId, changes, false) == true
end

--@ Writes the character to the database and waits for it
---@param playerId integer the server id of the player
---@return boolean written
function Config.FrameworkSaveSkin(playerId)
    return await(function(finish)
        exports.raven_core:savePlayerSkin(playerId, finish)
    end)
end

--@ Lets the client try things on. Nothing it sends is kept, only raven_skin saves
---@param playerId integer the server id of the player
---@param seconds integer the time in seconds
---@return boolean
function Config.FrameworkOpenSkin(playerId, seconds)
    return exports.raven_core:openSkinSession(playerId, { keys = "all", time = seconds, submit = false }) == true
end

---@param playerId integer the server id of the player
function Config.FrameworkCloseSkin(playerId)
    exports.raven_core:closeSkinSession(playerId)
end

--@ The slider menu of raven_core, for somebody who was still making a character when raven_skin stopped
---@param playerId integer the server id of the player
function Config.FrameworkEditor(playerId)
    exports.raven_core:openSkinSession(playerId, { keys = "all", menu = true })
end

--@ Takes off what an old script or the client put on for a while
---@param playerId integer the server id of the player
function Config.FrameworkTakeOff(playerId)
    exports.raven_core:removePlayerOutfit(playerId, "client")
end

--@ True while raven_inventory holds the player: hands up, searched or robbed. Stopped or failing never blocks
---@param playerId integer the server id of the player
---@return boolean true while the player can not move items
function Config.FrameworkLocked(playerId)
    if GetResourceState("raven_inventory") ~= "started" then
        return false
    end
    local ok, locked = pcall(function()
        return exports.raven_inventory:isLocked(playerId)
    end)
    return ok and locked == true
end

--@ Whether somebody may use a button of the staff menu
---@param playerId integer the server id of the player
---@param right string "open", "lock", "unlock", "copy", "put", "give", "store" or "text"
---@param target integer|nil The player it is done to
---@return boolean
function Config.FrameworkCan(playerId, right, target)
    local rule = (Config.Staff.rights or {})[right]
    if type(rule) ~= "table" then
        return false
    end
    if type(rule.permission) == "string" and GetResourceState("raven_admin") == "started" then
        local ok, answer = pcall(function()
            return exports.raven_admin:can(playerId, rule.permission, target)
        end)
        if ok then
            return answer == true
        end
    end
    local player = Config.FrameworkPlayer(playerId)
    local group = player and player.group()
    for _, name in ipairs(type(rule.groups) == "table" and rule.groups or {}) do
        if group ~= nil and name == group then
            return true
        end
    end
    return false
end

--@ What staff can pick for a lock
---@return table jobs { { name, label, { { grade, label }, ... } }, ... }, table gangs { { id, label }, ... }, table ranks { { name, label, most }, ... }
function Config.FrameworkLists()
    local jobs, gangs, ranks = {}, {}, {}
    for name, job in pairs(ESX.GetJobs() or {}) do
        local grades = {}
        for grade, entry in pairs(job.grades or {}) do
            grades[#grades + 1] = { math.tointeger(tonumber(grade)) or 0, entry.label or tostring(grade) }
        end
        table.sort(grades, function(a, b)
            return a[1] < b[1]
        end)
        jobs[#jobs + 1] = { name, job.label or name, grades }
    end
    table.sort(jobs, function(a, b)
        return a[2] < b[2]
    end)
    if GetResourceState("raven_gangsystem") == "started" then
        local ok, list = pcall(function()
            return exports.raven_gangsystem:getGangs()
        end)
        for _, gang in ipairs(ok and type(list) == "table" and list or {}) do
            gangs[#gangs + 1] = { gang.id, ("%s (%s)"):format(gang.name or gang.tag, gang.tag or gang.id) }
        end
    end
    local known = ESX.GetConfig("Ranks")
    for name, rank in pairs(type(known) == "table" and type(known.List) == "table" and known.List or {}) do
        ranks[#ranks + 1] = { name, rank.label or name, math.tointeger(tonumber(rank.max)) or RANK_SHOWN }
    end
    table.sort(ranks, function(a, b)
        return a[2] < b[2]
    end)
    return jobs, gangs, ranks
end

--@ An event of the client that is checked before run(playerId, ...) gets it: not too often, not too big, with a character, alive
---@param name string the name of the event
---@param run fun(playerId: integer, ...: any) called when it passed the checks
---@param down boolean|nil true: also from players who are down
function Config.FrameworkEvent(name, run, down)
    local ok, why = exports.raven_core:secureEvent(name, {
        rate = Config.RateLimit,
        --@ A whole character is a list of two numbers for each of its keys
        payload = { args = 8, string = 120, depth = 3, entries = #SkinParts.keys * 2 },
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

local printed = {}

--@ Something the panel can never send. The anti-cheat of the core writes it down, and does more once Actions there names "clothes"
---@param playerId integer the server id of the player
---@param detail string what happened, for the log
function Config.FrameworkFlag(playerId, detail)
    local ok = pcall(function()
        return exports.raven_core:report(playerId, "clothes", detail)
    end)
    local now = GetGameTimer()
    if ok or printed[playerId] and now - printed[playerId] < 10000 then
        return
    end
    printed[playerId] = now
    Console.cheat("clothes", "%s (id %s) %s", GetPlayerName(playerId), playerId, detail)
end

local notice = RavenNotice.new(Config.Locale)

--@ A text of config.locale.lua as the number that is sent instead of it
---@param key string the name of a text in config.locale.lua
---@param kind string "success", "error" or "info"
---@param ... any the values for the %s of the text
---@return any the number of the text with its values, for the client
function Config.FrameworkMessage(key, kind, ...)
    return notice.pack(key, kind, ...)
end

--@ Sends the number of a text, the client shows it with Config.Hooks.Notify in config.functions.client.lua.
--@ kind is "success", "error" or "info". The rest fills the %s of the text
---@param playerId integer the server id of the player
---@param key string the name of a text in config.locale.lua
---@param kind string "success", "error" or "info"
---@param ... any the values for the %s of the text
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_skin:notify", playerId, notice.pack(key, kind, ...))
end

--@ raven_logs when it runs, the Discord logs of the core otherwise
---@param title string the heading, also the key in Config.Logs
---@param message string what happened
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
                event = "clothes:" .. title:lower():gsub("%s+", "_"),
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
