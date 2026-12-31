local settings = Config.Dimensions or {}
local spawn = Config.Spawn or {}

if settings.Enabled == false then
    return
end

local list = settings.List or {}
local byBucket = {}
local members = {}
local counts = {}
local current = {}
local instances = {}
local instanceOf = {}

for name, dimension in pairs(list) do
    dimension.name = name

    if dimension.instanced then
        instances[name] = { keys = {}, free = {}, next = dimension.range and dimension.range[1] or 10000 }
    else
        dimension.bucket = dimension.bucket or 0
        byBucket[dimension.bucket] = dimension
    end
end

if not byBucket[0] then
    list.main = list.main or { name = "main", bucket = 0, label = "Main" }
    byBucket[0] = list.main
end

--@ [bucket] = true where the config asks for random peds and traffic
Core.PopulatedBuckets = {}

local function configure(bucket, dimension)
    if dimension.population ~= nil then
        SetRoutingBucketPopulationEnabled(bucket, dimension.population == true)
        Core.PopulatedBuckets[bucket] = dimension.population == true or nil
    end

    if dimension.lockdown then
        SetRoutingBucketEntityLockdownMode(bucket, dimension.lockdown)
    end
end

for bucket, dimension in pairs(byBucket) do
    configure(bucket, dimension)
end

local overflow = spawn.Overflow or {}
local overflowRange <const> = overflow.Range or { 20000, 20099 }

local function isOverflow(bucket)
    return overflow.Enabled ~= false and bucket >= overflowRange[1] and bucket <= overflowRange[2]
end

local function releaseIfEmpty(bucket)
    local owner = instanceOf[bucket]

    if owner and (counts[bucket] or 0) == 0 then
        local pool = instances[owner.name]

        pool.keys[owner.key] = nil
        pool.free[#pool.free + 1] = bucket
        instanceOf[bucket] = nil
    end
end

local function track(playerId, bucket)
    local previous = current[playerId]

    if previous == bucket then
        return
    end

    if previous and members[previous] and members[previous][playerId] then
        members[previous][playerId] = nil
        counts[previous] = math.max((counts[previous] or 1) - 1, 0)
        releaseIfEmpty(previous)
    end

    current[playerId] = bucket

    if bucket then
        members[bucket] = members[bucket] or {}
        members[bucket][playerId] = true
        counts[bucket] = (counts[bucket] or 0) + 1
    end
end

---@param name string instanced dimension name
---@param key string|number room key, players given the same key share a bucket
---@return number? bucket
local function instanceBucket(name, key)
    local pool = instances[name]
    local dimension = list[name]

    if not pool or key == nil then
        return nil
    end

    if pool.keys[key] then
        return pool.keys[key]
    end

    local bucket = table.remove(pool.free)

    if not bucket then
        bucket = pool.next

        if dimension.range and bucket > dimension.range[2] then
            return nil
        end

        pool.next = bucket + 1
    end

    pool.keys[key] = bucket
    instanceOf[bucket] = { name = name, key = key }
    configure(bucket, dimension)

    return bucket
end

---@param target string|number dimension name or bucket number
---@param key? string|number room key for an instanced dimension
---@return number? bucket
---@return table? dimension
local function resolve(target, key)
    if type(target) == "number" then
        local owner = instanceOf[target]

        return target, owner and list[owner.name] or byBucket[target]
    end

    local dimension = list[target]

    if not dimension then
        return nil
    end

    if dimension.instanced then
        return instanceBucket(target, key), dimension
    end

    return dimension.bucket, dimension
end

---@param playerId number
---@return number bucket
---@return string? name
---@return string|number|nil key
function Core.GetDimension(playerId)
    local bucket = GetPlayerRoutingBucket(playerId)
    local owner = instanceOf[bucket]

    if owner then
        return bucket, owner.name, owner.key
    end

    if isOverflow(bucket) then
        return bucket, byBucket[0].name
    end

    return bucket, byBucket[bucket] and byBucket[bucket].name or nil
end

---@param target string|number
---@param key? string|number
---@return number
function Core.GetDimensionCount(target, key)
    if type(target) == "string" and list[target] and list[target].instanced and key == nil then
        local total = 0

        for _, bucket in pairs(instances[target].keys) do
            total = total + (counts[bucket] or 0)
        end

        return total
    end

    local bucket = type(target) == "number" and target or (list[target] and (list[target].instanced and instances[target].keys[key] or list[target].bucket))

    return bucket and counts[bucket] or 0
end

---@param target string|number
---@param key? string|number
---@return number[] playerIds
function Core.GetDimensionPlayers(target, key)
    local players = {}
    local bucket = type(target) == "number" and target or (list[target] and (list[target].instanced and instances[target].keys[key] or list[target].bucket))

    for playerId in pairs(bucket and members[bucket] or {}) do
        players[#players + 1] = playerId
    end

    return players
end

---@param playerId number
---@param target string|number
---@param key? string|number
---@return boolean allowed
---@return string? reason 'unknown' | 'full' | requirement reason
function Core.CanEnterDimension(playerId, target, key)
    local xPlayer = ESX.Players[playerId]
    local dimension = type(target) == "string" and list[target] or (type(target) == "number" and (byBucket[target] or (instanceOf[target] and list[instanceOf[target].name])))

    if not xPlayer or (type(target) == "string" and not dimension) then
        return false, "unknown"
    end

    if not dimension then
        return true
    end

    local allowed, reason = Core.MeetsRequirement(xPlayer, dimension.access)

    if not allowed then
        return false, reason
    end

    if dimension.max then
        local bucket = type(target) == "number" and target or (dimension.instanced and instances[dimension.name].keys[key] or dimension.bucket)

        if bucket and current[playerId] ~= bucket and (counts[bucket] or 0) >= dimension.max then
            return false, "full"
        end
    end

    return true
end

---@return { name: string, label: string, bucket?: number, instanced: boolean, count: number, max?: number, rooms?: number }[]
function Core.GetDimensions()
    local result = {}

    for name, dimension in pairs(list) do
        local rooms

        if dimension.instanced then
            rooms = 0

            for _ in pairs(instances[name].keys) do
                rooms = rooms + 1
            end
        end

        result[#result + 1] = {
            name = name,
            label = dimension.label or name,
            bucket = dimension.bucket,
            instanced = dimension.instanced == true,
            count = Core.GetDimensionCount(name),
            max = dimension.max,
            rooms = rooms,
        }
    end

    table.sort(result, function(a, b)
        return a.name < b.name
    end)

    return result
end

---@param playerId number
---@return table[] dimensions the player may enter right now, without hidden ones
function Core.GetAvailableDimensions(playerId)
    local result = {}
    local all = Core.GetDimensions()

    for i = 1, #all do
        local entry = all[i]

        if not list[entry.name].hidden and not entry.instanced and Core.CanEnterDimension(playerId, entry.name) then
            result[#result + 1] = entry
        end
    end

    return result
end

local function apply(playerId, bucket, name)
    local previous = GetPlayerRoutingBucket(playerId)

    SetPlayerRoutingBucket(playerId, bucket)
    track(playerId, bucket)
    Player(playerId).state:set("dim", bucket, true)

    if Core.SetAntiCheatExempt then
        Core.SetAntiCheatExempt(playerId, 5000, "movement")
    end

    TriggerEvent("esx:dimensionChanged", playerId, bucket, previous, name)
    TriggerClientEvent("esx:dimensionChanged", playerId, bucket, name)
end

---@param playerId number
---@param target string|number dimension name or bucket number
---@param options? { key?: string|number, vehicles?: 'follow'|'block'|'leave', force?: boolean, coords?: vector3|vector4 }
---@return boolean moved
---@return string? reason 'unknown' | 'full' | 'vehicle' | 'passenger' | requirement reason
function Core.SetDimension(playerId, target, options)
    options = options or {}

    local xPlayer = ESX.Players[playerId]
    local ped = GetPlayerPed(playerId)

    if not xPlayer or ped == 0 then
        return false, "unknown"
    end

    local key = options.key == "player" and xPlayer.identifier or options.key

    if not options.force then
        local allowed, reason = Core.CanEnterDimension(playerId, target, key)

        if not allowed then
            return false, reason
        end
    end

    local bucket, dimension = resolve(target, key)

    if not bucket then
        return false, type(target) == "string" and list[target] and "full" or "unknown"
    end

    local name = dimension and dimension.name
    local vehicle = GetVehiclePedIsIn(ped, false)
    local mode = options.vehicles or settings.Vehicles or "follow"
    local moved = { playerId }

    if vehicle ~= 0 then
        if mode == "block" or (mode == "follow" and GetPedInVehicleSeat(vehicle, -1) ~= ped) then
            releaseIfEmpty(bucket)

            return false, "vehicle"
        end

        if mode == "follow" then
            local entering = current[playerId] ~= bucket and 1 or 0

            for seat = 0, 6 do
                local passenger = GetPedInVehicleSeat(vehicle, seat)

                if passenger ~= 0 and IsPedAPlayer(passenger) then
                    local passengerId = NetworkGetEntityOwner(passenger)

                    if not options.force and not Core.CanEnterDimension(passengerId, bucket) then
                        releaseIfEmpty(bucket)

                        return false, "passenger"
                    end

                    moved[#moved + 1] = passengerId
                    entering = entering + (current[passengerId] ~= bucket and 1 or 0)
                end
            end

            if not options.force and dimension and dimension.max and (counts[bucket] or 0) + entering > dimension.max then
                releaseIfEmpty(bucket)

                return false, "full"
            end

            SetEntityRoutingBucket(vehicle, bucket)
        end
    end

    for i = 1, #moved do
        apply(moved[i], bucket, name)
    end

    if options.coords then
        local entity = (vehicle ~= 0 and mode == "follow") and vehicle or ped

        SetEntityCoords(entity, options.coords.x, options.coords.y, options.coords.z, false, false, false, false)

        if options.coords.w then
            SetEntityHeading(entity, options.coords.w)
        end

        TriggerEvent("esx:playerMoved", playerId, {
            x = options.coords.x, y = options.coords.y, z = options.coords.z,
            heading = options.coords.w or GetEntityHeading(entity),
        }, bucket)
    end

    return true
end

if Config.Functions.Server.GetDimension ~= false then
    ESX.GetDimension = Core.GetDimension
    ESX.SetDimension = Core.SetDimension
    ESX.CanEnterDimension = Core.CanEnterDimension
    ESX.GetDimensions = Core.GetDimensions
    ESX.GetAvailableDimensions = Core.GetAvailableDimensions
    ESX.GetDimensionCount = Core.GetDimensionCount
    ESX.GetDimensionPlayers = Core.GetDimensionPlayers
end

exports("getDimension", Core.GetDimension)
exports("setDimension", Core.SetDimension)
exports("canEnterDimension", Core.CanEnterDimension)
exports("getDimensions", Core.GetDimensions)
exports("getAvailableDimensions", Core.GetAvailableDimensions)
exports("getDimensionCount", Core.GetDimensionCount)
exports("getDimensionPlayers", Core.GetDimensionPlayers)

Core.RegisterPlayerMethod("getDimension", function(self)
    return Core.GetDimension(self.source)
end)

Core.RegisterPlayerMethod("setDimension", function(self, target, options)
    return Core.SetDimension(self.source, target, options)
end)

Core.RegisterPlayerMethod("canEnterDimension", function(self, target, key)
    return Core.CanEnterDimension(self.source, target, key)
end)

local portals = {}

for i = 1, #(settings.Portals or {}) do
    portals[settings.Portals[i].id] = settings.Portals[i]
end

RegisterNetEvent("esx:dimension:portal", function(portalId)
    local playerId = source
    local portal = type(portalId) == "string" and portals[portalId]
    local ped = GetPlayerPed(playerId)

    if not portal or ped == 0 or not Core.Limit(playerId, "portal", 2, 1500) then
        return
    end

    local _, name = Core.GetDimension(playerId)

    if portal.from and portal.from ~= name then
        return
    end

    if #(GetEntityCoords(ped) - portal.coords) > (portal.radius or 2.0) + 6.0 then
        return Core.Flag(playerId, "portal", portal.id)
    end

    local moved, reason = Core.SetDimension(playerId, portal.to, { key = portal.instance, vehicles = portal.vehicles, coords = portal.target })

    if not moved then
        TriggerClientEvent("esx:showNotification", playerId, TranslateCap("dimension_denied_" .. (reason == "full" and "full" or (reason == "vehicle" or reason == "passenger") and "vehicle" or "access")))
    end
end)

local staged = {}
local CELL <const> = 64.0
local snapshotAt = -100000
local cells, cellSizes = {}, {}
local arriving, arrivingCells = {}, {}

local function cellKey(x, y)
    return (math.floor(x / CELL) + 32768) * 65536 + math.floor(y / CELL) + 32768
end

local function addArriving(entry)
    local key = cellKey(entry.coords.x, entry.coords.y)
    local list = arrivingCells[key]

    if not list then
        list = {}
        arrivingCells[key] = list
    end

    list[#list + 1] = entry
end

local function refreshSnapshot(now)
    snapshotAt = now

    for key in pairs(cellSizes) do
        cellSizes[key] = 0
    end

    for playerId in pairs(members[0] or {}) do
        local ped = GetPlayerPed(playerId)

        if ped ~= 0 then
            local coords = GetEntityCoords(ped)
            local key = cellKey(coords.x, coords.y)
            local cell = cells[key]

            if not cell then
                cell = {}
                cells[key] = cell
            end

            local size = cellSizes[key] or 0

            cell[size + 1], cell[size + 2], cell[size + 3] = coords.x, coords.y, coords.z
            cellSizes[key] = size + 3
        end
    end

    local kept = 0

    arrivingCells = {}

    for i = 1, #arriving do
        local entry = arriving[i]
        local ped = entry.expires > now and members[0] and members[0][entry.playerId] and GetPlayerPed(entry.playerId) or 0

        if entry.expires > now and (ped == 0 or #(GetEntityCoords(ped) - entry.coords) > entry.radius) then
            kept = kept + 1
            arriving[kept] = entry
            addArriving(entry)
        end
    end

    for i = kept + 1, #arriving do
        arriving[i] = nil
    end
end

local function crowdAt(x, y, z, radius)
    local now = GetGameTimer()

    if now - snapshotAt > 3000 then
        refreshSnapshot(now)
    end

    local count = 0
    local limit <const> = radius * radius

    for cx = math.floor((x - radius) / CELL), math.floor((x + radius) / CELL) do
        for cy = math.floor((y - radius) / CELL), math.floor((y + radius) / CELL) do
            local key = (cx + 32768) * 65536 + cy + 32768
            local cell = cells[key]

            if cell then
                for i = 1, cellSizes[key] or 0, 3 do
                    local dx, dy, dz = cell[i] - x, cell[i + 1] - y, cell[i + 2] - z

                    if dx * dx + dy * dy + dz * dz <= limit then
                        count = count + 1
                    end
                end
            end

            local list = arrivingCells[key]

            if list then
                for i = 1, #list do
                    local entry = list[i]

                    if entry.expires > now then
                        local dx, dy, dz = entry.coords.x - x, entry.coords.y - y, entry.coords.z - z

                        if dx * dx + dy * dy + dz * dz <= limit then
                            count = count + 1
                        end
                    end
                end
            end
        end
    end

    return count
end

local function overflowBucket()
    local perInstance <const> = overflow.PerInstance or 40

    for bucket = overflowRange[1], overflowRange[2] do
        if (counts[bucket] or 0) < perInstance then
            return bucket
        end
    end

    return overflowRange[2]
end

---@param playerId number
---@param coords table saved position or nil-like default chosen by the caller
---@param useSpawnPoint boolean true for a new character or a missing saved position
---@return table coords
---@return number bucket
function Core.ResolveSpawn(playerId, coords, useSpawnPoint)
    local points = spawn.Points or {}
    local bucket = 0
    local anchor, radius

    if useSpawnPoint and #points > 0 then
        local best, bestLoad
        local loads, open = {}, {}

        for i = 1, #points do
            local point = points[i]
            local load = crowdAt(point.coords.x, point.coords.y, point.coords.z, point.radius or 30.0)

            loads[i] = load

            if not point.max or load < point.max then
                open[#open + 1] = i
            end

            if not bestLoad or load / (point.max or 1000) < bestLoad then
                best, bestLoad = i, load / (point.max or 1000)
            end
        end

        if spawn.Mode == "random" and #open > 0 then
            best = open[math.random(1, #open)]
        end

        local point = points[best]

        coords = { x = point.coords.x, y = point.coords.y, z = point.coords.z, heading = point.coords.w or 0.0 }
        anchor, radius = vector3(coords.x, coords.y, coords.z), point.radius or 30.0

        if point.max and loads[best] >= point.max and overflow.Enabled ~= false then
            bucket = overflowBucket()
        elseif (point.scatter or 0) > 0 then
            local angle, distance = math.random() * 2 * math.pi, math.sqrt(math.random()) * point.scatter

            coords.x = coords.x + math.cos(angle) * distance
            coords.y = coords.y + math.sin(angle) * distance
        end
    elseif coords and spawn.LastPosition and overflow.Enabled ~= false then
        anchor, radius = vector3(coords.x, coords.y, coords.z), spawn.LastPosition.Radius or 40.0

        if crowdAt(coords.x, coords.y, coords.z, radius) >= (spawn.LastPosition.Max or 60) then
            bucket = overflowBucket()
        end
    end

    if bucket ~= 0 then
        staged[playerId] = { anchor = anchor, at = GetGameTimer(), armed = false }
    elseif anchor then
        local entry = { playerId = playerId, coords = anchor, radius = radius, expires = GetGameTimer() + 20000 }

        arriving[#arriving + 1] = entry
        addArriving(entry)
    end

    return coords, bucket
end

---@param playerId number
---@param bucket number
function Core.PlacePlayerInDimension(playerId, bucket)
    SetPlayerRoutingBucket(playerId, bucket)
    track(playerId, bucket)
    Player(playerId).state:set("dim", bucket, true)
end

CreateThread(function()
    local leaveDistance <const> = overflow.LeaveDistance or 60.0

    while true do
        Wait(5000)

        local returning = {}

        local now = GetGameTimer()
        local gone = {}

        for playerId, entry in pairs(staged) do
            local xPlayer = ESX.Players[playerId]
            local ped = GetPlayerPed(playerId)

            if not xPlayer or not isOverflow(GetPlayerRoutingBucket(playerId)) then
                gone[#gone + 1] = playerId
            elseif ped ~= 0 and xPlayer.spawned then
                local away = #(GetEntityCoords(ped) - entry.anchor) > leaveDistance

                if not away then
                    entry.armed = true
                elseif entry.armed or now - entry.at > 120000 then
                    returning[#returning + 1] = playerId
                end
            end
        end

        for i = 1, #gone do
            staged[gone[i]] = nil
        end

        for i = 1, #returning do
            if Core.SetDimension(returning[i], 0, { force = true, vehicles = "leave" }) then
                staged[returning[i]] = nil
            end
        end
    end
end)

CreateThread(function()
    local ids = {}

    while true do
        Wait(10000)

        local count = 0

        for playerId in pairs(ESX.Players) do
            count = count + 1
            ids[count] = playerId
        end

        for i = count + 1, #ids do
            ids[i] = nil
        end

        for i = 1, count do
            if ESX.Players[ids[i]] and GetPlayerName(ids[i]) then
                local bucket = GetPlayerRoutingBucket(ids[i])

                if current[ids[i]] ~= bucket then
                    track(ids[i], bucket)
                    Player(ids[i]).state:set("dim", bucket, true)
                end
            end

            if i % 100 == 0 then
                Wait(0)
            end
        end
    end
end)

AddEventHandler("esx:playerLoaded", function(playerId)
    if type(source) ~= "number" and ESX.Players[playerId] and not current[playerId] then
        track(playerId, GetPlayerRoutingBucket(playerId))
    end
end)

AddEventHandler("playerDropped", function()
    track(source, nil)
    staged[source] = nil
end)

local commands = settings.Commands or {}

if commands.list then
    ESX.RegisterCommand(commands.list, "admin", function(xPlayer, _, showError)
        local all = Core.GetDimensions()
        local lines = {}

        for i = 1, #all do
            lines[i] = ("%s: %d%s"):format(all[i].name, all[i].count, all[i].max and ("/" .. all[i].max) or "")
        end

        local text = table.concat(lines, " | ")

        if xPlayer then
            xPlayer.showNotification(text)
        else
            Console.reply(text)
        end
    end, true, { help = TranslateCap("command_dimensions") })
end

if commands.set then
    ESX.RegisterCommand(commands.set, "admin", function(xPlayer, args, showError)
        local target = tonumber(args.dimension) or args.dimension
        local place, _, away = Core.PlaceOf(args.playerId)
        local moved, reason = Core.SetDimension(args.playerId.source, target, { force = true, coords = away and place or nil })

        if not moved then
            showError(TranslateCap("dimension_failed", tostring(reason)))
        end
    end, true, {
        help = TranslateCap("command_dimension"),
        validate = true,
        arguments = {
            { name = "playerId", help = TranslateCap("commandgeneric_playerid"), type = "player" },
            { name = "dimension", help = TranslateCap("commandgeneric_dimension"), type = "any" },
        },
    })
end
