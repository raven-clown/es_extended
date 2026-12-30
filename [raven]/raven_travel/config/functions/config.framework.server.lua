--@ Where the server finds players, their money and their place, and how it moves them. Change this file to use another framework
local ESX = exports.raven_core:getSharedObject()

local MARK <const> = "raven_travel"
--@ How long the anti-cheat of the core lets somebody be moved
local EXEMPT_MS <const> = 10000

local function read(xPlayer)
    local self = { source = xPlayer.source, identifier = xPlayer.identifier }

    ---@return string
    function self.name()
        return xPlayer.getName()
    end

    ---@return string|nil job, integer grade, boolean duty
    function self.job()
        local job = xPlayer.getJob() or {}
        return job.name, tonumber(job.grade) or 0, job.onDuty ~= false
    end

    ---@param account string
    ---@return integer
    function self.money(account)
        local entry = xPlayer.getAccount(account)
        return entry and math.floor(tonumber(entry.money) or 0) or 0
    end

    ---@param name string
    ---@return integer
    function self.item(name)
        local held = xPlayer.getInventoryItem(name)
        return held and tonumber(held.count) or 0
    end

    --@ Takes an account or an item. False when it is still there afterwards
    ---@param kind string "account" or "item"
    ---@param name string
    ---@param count integer
    ---@param reason string what the log says
    ---@return boolean
    function self.take(kind, name, count, reason)
        local has = kind == "item" and self.item or self.money
        local before = has(name)
        if before < count then
            return false
        end
        if kind == "item" then
            xPlayer.removeInventoryItem(name, count, reason)
        else
            xPlayer.removeAccountMoney(name, count, reason)
        end
        return has(name) <= before - count
    end

    ---@param kind string "account" or "item"
    ---@param name string
    ---@param count integer
    ---@param reason string what the log says
    function self.give(kind, name, count, reason)
        if kind == "item" then
            xPlayer.addInventoryItem(name, count, reason)
        else
            xPlayer.addAccountMoney(name, count, reason)
        end
    end

    --@ What was paid for a journey that is not over. It is saved in the same row as the money, so it is still known after a crash
    ---@return table[]|nil { { kind, name, count }, ... }
    function self.marked()
        local paid = xPlayer.getMeta()[MARK]
        return type(paid) == "table" and #paid > 0 and paid or nil
    end

    ---@param paid table[]|nil nil takes it away
    function self.mark(paid)
        if paid and #paid > 0 then
            xPlayer.setMeta(MARK, paid)
        elseif xPlayer.getMeta()[MARK] ~= nil then
            xPlayer.clearMeta(MARK)
        end
    end

    return self
end

--@ The player as raven_travel reads them
---@param playerId integer the server id of the player
---@return table|nil the player, nil without a character and while they leave
function Config.FrameworkPlayer(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    return xPlayer and not xPlayer.dropping and read(xPlayer) or nil
end

--@ Where somebody is and how they are, as the server sees it
---@param playerId integer the server id of the player
---@return table|nil { x, y, z, health = health and armour together }, nil without a body
function Config.FrameworkPlace(playerId)
    local ped = GetPlayerPed(playerId)
    if ped == 0 then
        return nil
    end
    local at = GetEntityCoords(ped)
    return { x = at.x + 0.0, y = at.y + 0.0, z = at.z + 0.0, health = GetEntityHealth(ped) + GetPedArmour(ped) }
end

--@ The vehicle somebody sits in
---@param playerId integer the server id of the player
---@return table|nil { vehicle, driver = true at the wheel, riders = player ids of the others }, nil on foot
function Config.FrameworkSeat(playerId)
    local ped = GetPlayerPed(playerId)
    local vehicle = ped ~= 0 and GetVehiclePedIsIn(ped, false) or 0
    if vehicle == 0 then
        return nil
    end
    local seat = { vehicle = vehicle, driver = GetPedInVehicleSeat(vehicle, -1) == ped, riders = {} }
    for i = -1, 14 do
        local other = GetPedInVehicleSeat(vehicle, i)
        if other ~= 0 and other ~= ped and IsPedAPlayer(other) then
            seat.riders[#seat.riders + 1] = NetworkGetEntityOwner(other)
        end
    end
    return seat
end

--@ Moves somebody, with the vehicle and everybody in it when seat is given. The anti-cheat of the core is told first
---@param playerId integer the server id of the player
---@param to table { x, y, z, w }
---@param place table { dimension, room }
---@param seat table|nil of Config.FrameworkSeat
---@return boolean moved
---@return string|nil why a key of config.locale.lua
function Config.FrameworkMove(playerId, to, place, seat)
    local people = { playerId }
    for _, rider in ipairs(seat and seat.riders or {}) do
        people[#people + 1] = rider
    end
    if place.dimension ~= nil then
        --@ Whether everybody may go in was asked before, so the core only looks for room
        local ok, moved, why = pcall(function()
            return exports.raven_core:setDimension(playerId, place.dimension, { key = place.room, vehicles = seat and "follow" or "leave" })
        end)
        if not ok or not moved then
            return false, ({ full = "full", passenger = "passenger", vehicle = "not_driver" })[why] or "refused"
        end
    end
    for _, id in ipairs(people) do
        exports.raven_core:setAntiCheatExempt(id, EXEMPT_MS, "movement")
    end
    local entity = seat and seat.vehicle or GetPlayerPed(playerId)
    if entity == 0 or not DoesEntityExist(entity) then
        return false, "refused"
    end
    SetEntityCoords(entity, to.x, to.y, to.z, false, false, false, false)
    SetEntityHeading(entity, to.w)
    return true
end

--@ They did not arrive: a dimension they were put into is left, and the anti-cheat looks at them again
---@param playerId integer the server id of the player
---@param before integer the dimension they were in, of Config.FrameworkDimension
---@param seat table|nil of Config.FrameworkSeat, when a vehicle came along
function Config.FrameworkBack(playerId, before, seat)
    if Config.FrameworkDimension(playerId) ~= before then
        pcall(function()
            exports.raven_core:setDimension(playerId, before, { vehicles = seat and "follow" or "leave", force = true })
        end)
    end
    exports.raven_core:setAntiCheatExempt(playerId, 0, "movement")
    for _, rider in ipairs(seat and seat.riders or {}) do
        exports.raven_core:setAntiCheatExempt(rider, 0, "movement")
    end
end

---@param playerId integer the server id of the player
---@return any the number of the dimension they are in
function Config.FrameworkDimension(playerId)
    return GetPlayerRoutingBucket(playerId)
end

--@ Every hit between two players the server is told about
---@param run fun(attacker: integer, victim: integer)
function Config.FrameworkHits(run)
    AddEventHandler("weaponDamageEvent", function(sender, data)
        sender = tonumber(sender)
        if not sender or type(data) ~= "table" then
            return
        end
        local list = type(data.hitGlobalIds) == "table" and #data.hitGlobalIds > 0 and data.hitGlobalIds or { data.hitGlobalId }
        for _, netId in ipairs(list) do
            local ped = netId and netId ~= 0 and NetworkGetEntityFromNetworkId(netId) or 0
            local victim = ped ~= 0 and DoesEntityExist(ped) and IsPedAPlayer(ped) and NetworkGetEntityOwner(ped) or nil
            if victim and victim > 0 and victim ~= sender then
                run(sender, victim)
            end
        end
    end)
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

--@ Runs once the items and dimensions of the server are loaded
---@param run fun()
function Config.FrameworkOnReady(run)
    CreateThread(function()
        while not exports.raven_core:isReady() do
            Wait(500)
        end
        run()
    end)
end

--@ Which of these the server does not have
---@param things table[] { kind = "item", "account" or "dimension", name }
---@return table<table, boolean>
function Config.FrameworkUnknown(things)
    local items, accounts, dimensions, out = ESX.GetItems() or {}, {}, {}, {}
    for _, account in ipairs(ESX.GetConfig("Accounts") or {}) do
        accounts[account.name] = true
    end
    for _, dimension in ipairs(exports.raven_core:getDimensions() or {}) do
        dimensions[dimension.name] = true
    end
    local known = { item = items, account = accounts, dimension = dimensions }
    for _, thing in ipairs(things) do
        if type(thing.name) == "string" and not known[thing.kind][thing.name] then
            out[thing] = true
        end
    end
    return out
end

--@ An event of the client that is checked before run(playerId, ...) gets it: not too often, not too big, with a character
---@param name string the name of the event
---@param run fun(playerId: integer, ...: any) called when it passed the checks
function Config.FrameworkEvent(name, run)
    local ok, why = exports.raven_core:secureEvent(name, {
        rate = Config.RateLimit,
        payload = { args = 6, string = 16, depth = 1, entries = 1 },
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

--@ Something the window can never send. The anti-cheat of the core writes it down, and does more once Actions there names "travel"
---@param playerId integer the server id of the player
---@param detail string what happened, for the log
function Config.FrameworkFlag(playerId, detail)
    local ok = pcall(function()
        return exports.raven_core:report(playerId, "travel", detail)
    end)
    local now = GetGameTimer()
    if ok or printed[playerId] and now - printed[playerId] < 10000 then
        return
    end
    printed[playerId] = now
    Console.cheat("travel", "%s (id %s) %s", GetPlayerName(playerId), playerId, detail)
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

--@ Sends the number of a text, the client shows it with Config.Hooks.Notify in config.functions.client.lua
---@param playerId integer the server id of the player
---@param key string the name of a text in config.locale.lua
---@param kind string "success", "error" or "info"
---@param ... any the values for the %s of the text
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_travel:notify", playerId, notice.pack(key, kind, ...))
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
                event = "travel:" .. title:lower():gsub("%s+", "_"),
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
