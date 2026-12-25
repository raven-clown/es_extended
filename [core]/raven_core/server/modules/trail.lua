local settings <const> = Config.AntiCheat or {}
local trail = settings.Trail

if trail == true then
    trail = { Enabled = true }
end

if settings.Enabled == false or type(trail) ~= "table" or trail.Enabled ~= true then
    return
end

local ROUNDS <const> = math.min(30, math.max(1, math.floor(tonumber(trail.Rounds) or 10)))
local LINES <const> = 5

--@ [playerId] = { next, count, rows }. The rows are used again and again, so a round leaves no garbage
local players = {}

Core.Trail = {}

local function read(row, playerId, ped, now)
    local coords <const> = GetEntityCoords(ped)

    row.at, row.x, row.y, row.z = now, coords.x, coords.y, coords.z
    row.health, row.armour = GetEntityHealth(ped), GetPedArmour(ped)
    row.weapon, row.vehicle = GetSelectedPedWeapon(ped), GetVehiclePedIsIn(ped, false)
    row.vehicle = row.vehicle ~= 0 and GetEntityModel(row.vehicle) or 0
    row.bucket = GetPlayerRoutingBucket(playerId)

    return row
end

---Called by the scan for every player it looks at
function Core.Trail.note(playerId, ped, now)
    local player = players[playerId]

    if not player then
        player = { next = 1, count = 0, rows = {} }
        players[playerId] = player
    end

    local at <const> = player.next

    player.rows[at] = read(player.rows[at] or {}, playerId, ped, now)
    player.next = at % ROUNDS + 1
    player.count = math.min(player.count + 1, ROUNDS)
end

local function weaponName(hash)
    local weapon <const> = ESX.GetWeaponFromHash(hash)

    return weapon and weapon.name or hash
end

local function round(value)
    return math.floor(value * 10 + 0.5) / 10
end

local function present(row, now)
    return {
        ago = round((now - row.at) / 1000),
        x = round(row.x),
        y = round(row.y),
        z = round(row.z),
        health = row.health,
        armour = row.armour,
        weapon = weaponName(row.weapon),
        vehicle = row.vehicle ~= 0 and row.vehicle or nil,
        bucket = row.bucket ~= 0 and row.bucket or nil,
    }
end

---What the server saw of the player in the last rounds, oldest first, the last row is now
---@param playerId number
---@return table[]
function Core.Trail.get(playerId)
    playerId = tonumber(playerId)

    local out = {}
    local now <const> = GetGameTimer()
    local player <const> = playerId and players[playerId]

    if player then
        for i = player.count, 1, -1 do
            out[#out + 1] = present(player.rows[(player.next - 1 - i) % ROUNDS + 1], now)
        end
    end

    local ped <const> = playerId and GetPlayerPed(playerId) or 0

    if ped ~= 0 then
        out[#out + 1] = present(read({}, playerId, ped, now), now)
    end

    return out
end

---The newest rows as text, for a log that takes no data
---@param rows table[]
---@return string
function Core.Trail.text(rows)
    local lines = {}

    for i = math.max(1, #rows - LINES + 1), #rows do
        local row <const> = rows[i]

        lines[#lines + 1] = ("%.1f s ago: %.1f %.1f %.1f, health %s, armour %s, %s%s"):format(row.ago, row.x, row.y, row.z, row.health,
            row.armour, row.weapon, row.vehicle and (", vehicle %s"):format(row.vehicle) or "")
    end

    return table.concat(lines, "\n")
end

AddEventHandler("playerDropped", function()
    players[source] = nil
end)

exports("getAntiCheatTrail", Core.Trail.get)
