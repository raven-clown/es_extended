--@ Where the server finds players, their money and their place, and how it moves them. Change this file to use another framework
local ESX = exports.raven_core:getSharedObject()

local MARK <const> = "raven_travel"
--@ How long the anti-cheat of the core lets somebody be moved
local EXEMPT_MS <const> = 10000
local BACK_MS <const> = 3000
--@ How many people one shot can hit, and from how far away
local HITS <const>, HIT_METERS <const> = 8, 500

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
    ---@return boolean false when it could not be given. The limit of an item does not count, it was theirs before
    function self.give(kind, name, count, reason)
        if kind == "item" then
            return xPlayer.addInventoryItem(name, count, reason, true) ~= false
        end
        xPlayer.addAccountMoney(name, count, reason)
        return true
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

local function enter(playerId, dimension, options)
    return pcall(function()
        return exports.raven_core:setDimension(playerId, dimension, options)
    end)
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
        local ok, moved, why = enter(playerId, place.dimension, { key = place.room, vehicles = seat and "follow" or "leave" })
        --@ The core only takes the first seats of a vehicle along
        local bucket = GetPlayerRoutingBucket(playerId)
        for _, rider in ipairs(ok and moved and seat and seat.riders or {}) do
            if moved and GetPlayerRoutingBucket(rider) ~= bucket then
                ok, moved, why = enter(rider, bucket, { vehicles = "leave" })
            end
        end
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

--@ They did not arrive: everybody goes back to the dimension they were in, and with at also to the place
---@param people integer[] server ids of the players
---@param before table the dimension, of Config.FrameworkDimension
---@param at table|nil { x, y, z }, nil when nobody was moved yet
---@param seat table|nil of Config.FrameworkSeat, when a vehicle came along
function Config.FrameworkBack(people, before, at, seat)
    local vehicle, inside = seat and DoesEntityExist(seat.vehicle) and seat.vehicle or 0, false
    for _, id in ipairs(people) do
        local ped = GetPlayerPed(id)
        if ped ~= 0 then
            if GetPlayerRoutingBucket(id) ~= before.bucket then
                enter(id, before.name, { key = before.key, vehicles = "leave", force = true })
            end
            exports.raven_core:setAntiCheatExempt(id, 0, "movement")
            if at then
                exports.raven_core:setAntiCheatExempt(id, BACK_MS, "movement")
            end
            if vehicle ~= 0 and GetVehiclePedIsIn(ped, false) == vehicle then
                inside = true
            elseif at then
                SetEntityCoords(ped, at.x, at.y, at.z, false, false, false, false)
            end
        end
    end
    if vehicle == 0 then
        return
    end
    local bucket = GetPlayerRoutingBucket(people[1])
    if GetEntityRoutingBucket(vehicle) ~= bucket then
        SetEntityRoutingBucket(vehicle, bucket)
    end
    if at and inside then
        SetEntityCoords(vehicle, at.x, at.y, at.z, false, false, false, false)
    end
end

--@ Somebody has landed, so the anti-cheat does not have to look away any longer
---@param playerId integer the server id of the player
function Config.FrameworkArrived(playerId)
    exports.raven_core:setAntiCheatExempt(playerId, 0, "movement")
end

---@param playerId integer the server id of the player
---@return table the dimension they are in: { bucket, name = its name when it has rooms and its number otherwise, key = the room }
function Config.FrameworkDimension(playerId)
    local ok, _, name, key = pcall(function()
        return exports.raven_core:getDimension(playerId)
    end)
    local bucket = GetPlayerRoutingBucket(playerId)
    --@ The number of a room is given to somebody else once it is empty
    return { bucket = bucket, name = ok and key ~= nil and name or bucket, key = ok and key or nil }
end

--@ Every hit between two players the server is told about
---@param run fun(attacker: integer, victim: integer)
function Config.FrameworkHits(run)
    AddEventHandler("weaponDamageEvent", function(sender, data)
        sender = tonumber(sender)
        local own = sender and GetPlayerPed(sender) or 0
        if own == 0 or type(data) ~= "table" or WasEventCanceled() then
            return
        end
        local list = type(data.hitGlobalIds) == "table" and #data.hitGlobalIds > 0 and data.hitGlobalIds or { data.hitGlobalId }
        local at, bucket = GetEntityCoords(own), GetPlayerRoutingBucket(sender)
        for i = 1, math.min(#list, HITS) do
            local netId = list[i]
            local ped = netId and netId ~= 0 and NetworkGetEntityFromNetworkId(netId) or 0
            local victim = ped ~= 0 and DoesEntityExist(ped) and IsPedAPlayer(ped) and NetworkGetEntityOwner(ped) or nil
            if victim and victim > 0 and victim ~= sender and GetPlayerRoutingBucket(victim) == bucket then
                local there = GetEntityCoords(ped)
                if (at.x - there.x) ^ 2 + (at.y - there.y) ^ 2 + (at.z - there.z) ^ 2 <= HIT_METERS ^ 2 then
                    run(sender, victim)
                end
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
---@param things table[] { kind = "item", "account" or "dimension", name, room = true when a dimension is entered with a room }
---@return table<table, boolean|string> true, or "room" for a dimension that needs one
function Config.FrameworkUnknown(things)
    local items, accounts, dimensions, out = ESX.GetItems() or {}, {}, {}, {}
    for _, account in ipairs(ESX.GetConfig("Accounts") or {}) do
        accounts[account.name] = true
    end
    --@ Dimensions can be turned off in the core
    local ok, list = pcall(function()
        return exports.raven_core:getDimensions()
    end)
    for _, dimension in ipairs(ok and list or {}) do
        dimensions[dimension.name] = dimension
    end
    local known = { item = items, account = accounts, dimension = dimensions }
    for _, thing in ipairs(things) do
        local found = type(thing.name) ~= "string" or known[thing.kind][thing.name]
        if not found then
            out[thing] = true
        elseif thing.kind == "dimension" and type(found) == "table" and found.instanced and not thing.room then
            out[thing] = "room"
        end
    end
    return out
end

--@ An event of the client that is checked before run(playerId, ...) gets it: not too often, not too big, with a character.
--@ Whoever is down or held still is let through, Config.State answers them with the reason
---@param name string the name of the event
---@param run fun(playerId: integer, ...: any) called when it passed the checks
function Config.FrameworkEvent(name, run)
    local ok, why = exports.raven_core:secureEvent(name, {
        rate = Config.RateLimit,
        payload = { args = 6, string = 16, depth = 1, entries = 1 },
        alive = false,
        notFrozen = false,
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
