local settings <const> = Config.AntiCheat or {}
local score = settings.Score

if score == true then
    score = { Enabled = true }
end

if settings.Enabled == false or type(score) ~= "table" or score.Enabled ~= true then
    return
end

local REASON <const> = "score"
local LIMIT <const> = math.max(1, tonumber(score.Limit) or 100)
local REASONS <const> = math.max(2, tonumber(score.Reasons) or 3)
local REPEAT <const> = math.max(1, tonumber(score.Repeat) or 2)
local CLIENT_MAX <const> = math.min(LIMIT - 1, tonumber(score.ClientMax) or 40)
local WINDOW <const> = math.max(1, tonumber(score.Minutes) or 30) * 60000
local DEFAULT <const> = tonumber(score.Default) or 20
local SWEEP <const> = 600000

local action = score.Action or "log"

if action ~= "log" and action ~= "kick" then
    Console.warning("anticheat", "Score.Action is 'log' or 'kick', %s is not possible and stays 'log'", tostring(action))
    action = "log"
end

local points <const> = {}

for reason, value in pairs(score.Points or {}) do
    if tonumber(value) then
        points[reason] = math.max(0, tonumber(value))
    else
        Console.warning("anticheat", "Score.Points.%s has to be a number", tostring(reason))
    end
end

local fromClient <const> = {}

for reason, value in pairs(score.Client or {}) do
    fromClient[reason] = value == true or nil
end

--@ [license] = { [reason] = { value, at } }. By license, so leaving and coming back does not empty it
local people = {}
local sweptAt = 0

local function keyOf(playerId)
    return GetPlayerIdentifierByType(tostring(playerId), "license") or ("id:%s"):format(playerId)
end

local function valueOf(entry, now)
    return entry.value * math.max(0.0, 1.0 - (now - entry.at) / WINDOW)
end

local function total(person, now)
    local server, client, reasons = 0.0, 0.0, 0

    for reason, entry in pairs(person) do
        local value <const> = valueOf(entry, now)

        if value <= 0.0 then
            person[reason] = nil
        else
            reasons = reasons + 1

            if fromClient[reason] then
                client = client + value
            else
                server = server + value
            end
        end
    end

    return server + math.min(client, CLIENT_MAX), reasons
end

local function sweep(now)
    if now - sweptAt < SWEEP then
        return
    end

    sweptAt = now

    for key, person in pairs(people) do
        total(person, now)

        if not next(person) then
            people[key] = nil
        end
    end
end

local function describe(person, sum, now)
    local parts = {}

    for reason, entry in pairs(person) do
        parts[#parts + 1] = { reason, valueOf(entry, now) }
    end

    table.sort(parts, function(a, b)
        return a[2] > b[2] or a[2] == b[2] and a[1] < b[1]
    end)

    for i = 1, #parts do
        parts[i] = ("%s %.0f"):format(parts[i][1], parts[i][2])
    end

    return ("%.0f points: %s"):format(sum, table.concat(parts, ", ")):sub(1, 500)
end

AddEventHandler("esx:playerFlagged", function(playerId, reason)
    playerId = tonumber(playerId)

    if not playerId or reason == REASON or type(reason) ~= "string" or (Core.GuessReasons and Core.GuessReasons[reason])
        or not GetPlayerName(playerId) then
        return
    end

    local worth <const> = points[reason] or DEFAULT

    if worth <= 0 or (settings.ExemptAdmins ~= false and Core.IsPlayerAdmin(playerId)) then
        return
    end

    local now <const> = GetGameTimer()

    sweep(now)

    local key <const> = keyOf(playerId)
    local person = people[key]

    if not person then
        person = {}
        people[key] = person
    end

    local entry = person[reason]

    if entry then
        entry.value, entry.at = math.min(valueOf(entry, now) + worth, worth * REPEAT), now
    else
        person[reason] = { value = worth, at = now }
    end

    local sum <const>, reasons <const> = total(person, now)

    if sum < LIMIT or reasons < REASONS then
        return
    end

    people[key] = nil
    Core.Flag(playerId, REASON, describe(person, sum, now), action)
end)

---@param playerId number
---@return number points
---@return table<string, number> reasons [reason] = points of it
exports("getAntiCheatScore", function(playerId)
    playerId = tonumber(playerId)

    local person <const> = playerId and people[keyOf(playerId)]
    local out = {}

    if not person then
        return 0, out
    end

    local now <const> = GetGameTimer()
    local sum <const> = total(person, now)

    for reason, entry in pairs(person) do
        out[reason] = math.floor(valueOf(entry, now) + 0.5)
    end

    return math.floor(sum + 0.5), out
end)
