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
local WINDOW <const> = math.max(1, tonumber(score.Minutes) or 30) * 60000
local DEFAULT <const> = tonumber(score.Default) or 20
local GROUP_MAX <const> = 40
local SWEEP <const> = 600000

local actions <const> = settings.Actions or {}
local action = score.Action or "log"

if action ~= "log" and action ~= "kick" then
    Console.warning("anticheat", "Score.Action is 'log' or 'kick', %s is not possible and stays 'log'", tostring(action))
    action = "log"
end

local points <const> = {
    teleport = 10, speed = 10, fly = 10, fastMelee = 10, meleeReach = 10, farmEarly = 10, farmFar = 10, entityAmbient = 10,
    skin = 10, skinReport = 10, weaponskin = 10, weaponskinReport = 10, captureBlocked = 10,
    honeypot = 50, weaponEvent = 40, weaponHit = 30, entityModel = 30,
}

for reason, value in pairs(score.Points or {}) do
    if tonumber(value) then
        points[reason] = math.max(0, tonumber(value))
    else
        Console.warning("anticheat", "Score.Points.%s has to be a number", tostring(reason))
    end
end

--@ [reason] = name of its group. A group is one reason and has a limit of its own
local groupOf <const> = {}
local groupMax <const> = {}

local function group(name, max, reasons)
    groupMax[name] = math.min(LIMIT - 1, math.max(0, tonumber(max) or groupMax[name] or GROUP_MAX))

    for i = 1, #reasons do
        groupOf[reasons[i]] = name
    end
end

--@ Also there when the config does not have them, an own list only adds to it
group("client", nil, {
    "guardDecoy", "guardModifier", "guardAnim", "guardWeapon", "guardBones", "guardResource", "guardSilent", "guardMissing", "guardDevtools",
    "logsStopped", "captureStopped", "captureBlocked", "skin", "skinReport", "weaponskin", "weaponskin_self", "weaponskinReport", "ammo",
})
group("connection", nil, { "speed", "fly", "fastMelee", "meleeReach", "farmEarly", "farmFar" })
group("hidden", nil, { "noclip", "godmode", "invisible" })

do
    --@ The built in ones first, so an own group can take a reason out of them
    local names <const>, builtIn <const>, takenBy <const> = {}, { client = true, connection = true, hidden = true }, {}

    for name in pairs(score.Groups or {}) do
        names[#names + 1] = name
    end

    table.sort(names, function(a, b)
        if builtIn[a] ~= builtIn[b] then
            return builtIn[a] == true
        end

        return tostring(a) < tostring(b)
    end)

    for i = 1, #names do
        local name <const> = names[i]
        local own <const> = score.Groups[name]

        if type(own) == "table" and (own.Reasons == nil or type(own.Reasons) == "table") then
            group(name, own.Max, own.Reasons or {})

            for _, reason in ipairs(not builtIn[name] and own.Reasons or {}) do
                if takenBy[reason] then
                    Console.warning("anticheat", "Score.Groups has %s in %s and in %s, the last one counts", tostring(reason), takenBy[reason], tostring(name))
                end

                takenBy[reason] = tostring(name)
            end
        else
            Console.warning("anticheat", "Score.Groups.%s has to be a table with Max and Reasons", tostring(name))
        end
    end
end

--@ [license] = { [reason] = { value, at } }. By license, so leaving and coming back does not empty it
local people = {}

local function keyOf(playerId)
    return GetPlayerIdentifierByType(tostring(playerId), "license") or ("id:%s"):format(playerId)
end

local function valueOf(entry, now)
    return entry.value * math.max(0.0, 1.0 - (now - entry.at) / WINDOW)
end

local function total(person, now)
    local sum, reasons, groups = 0.0, 0, {}

    for reason, entry in pairs(person) do
        local value <const>, name <const> = valueOf(entry, now), groupOf[reason]

        if value <= 0.0 then
            person[reason] = nil
        elseif name then
            groups[name] = (groups[name] or 0.0) + value
        else
            sum, reasons = sum + value, reasons + 1
        end
    end

    for name, value in pairs(groups) do
        if groupMax[name] > 0 then
            sum, reasons = sum + math.min(value, groupMax[name]), reasons + 1
        end
    end

    return sum, reasons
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

AddEventHandler("esx:playerFlagged", function(playerId, reason, _, override)
    playerId = tonumber(playerId)

    if not playerId or reason == REASON or type(reason) ~= "string" or (Core.GuessReasons and Core.GuessReasons[reason])
        or not GetPlayerName(playerId) then
        return
    end

    local done <const> = override or actions[reason] or settings.Action

    --@ Already on the way out, a kick now would cut a ban short
    if done == "kick" or done == "ban" or (Core.IsBeingBanned and Core.IsBeingBanned(playerId)) then
        return
    end

    local worth <const> = points[reason] or DEFAULT

    if worth <= 0 or (settings.ExemptAdmins ~= false and Core.IsPlayerAdmin(playerId)) then
        return
    end

    local now <const> = GetGameTimer()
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

    if sum < LIMIT or reasons < REASONS or actions[REASON] == false then
        return
    end

    if Core.Flag(playerId, REASON, describe(person, sum, now), action) then
        people[key] = nil
    end
end)

CreateThread(function()
    while true do
        Wait(SWEEP)

        local now <const> = GetGameTimer()

        for key, person in pairs(people) do
            total(person, now)

            if not next(person) then
                people[key] = nil
            end
        end
    end
end)

---@param playerId number
---@return number points
---@return table<string, number> reasons [reason] = points of it, before the limit of its group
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
