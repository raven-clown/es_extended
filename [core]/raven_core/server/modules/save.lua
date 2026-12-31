local SAVE_QUERY <const> = "UPDATE `users` SET `accounts` = ?, `job` = ?, `job_grade` = ?, `group` = ?, `position` = ?, `inventory` = ?, `loadout` = ?, `metadata` = ? WHERE `identifier` = ?"
local BATCH_SIZE <const> = 25
local BATCH_INTERVAL <const> = 50
--@ So many players are saved together at most. The rest of a long chain is saved in its own time
local TOGETHER <const> = 16

local lastSaved = setmetatable({}, { __mode = "k" })
local saving = setmetatable({}, { __mode = "k" })
local linked = setmetatable({}, { __mode = "k" })
local kept = setmetatable({}, { __mode = "k" })
local savingAll = false

local quick <const> = (Config.Database or {}).QuickSave or {}
local quickEnabled <const> = quick.Enabled ~= false
local quickDelay <const> = math.max(0, tonumber(quick.Delay) or 5) * 1000
local quickRate <const> = math.max(1, math.floor(tonumber(quick.MaxPerSecond) or 400))
local firePlayerSaved <const> = GetConvarInt("esx_playerSavedEvent", 1) == 1
local dirty = {}
local queue, times, head, tail = {}, {}, 1, 0

---@param playerId number
function Core.MarkPlayerDirty(playerId)
    if dirty[playerId] then
        return
    end

    local now = GetGameTimer()

    dirty[playerId] = now

    if quickEnabled then
        tail = tail + 1
        queue[tail], times[tail] = playerId, now
    end
end

---@param playerId number
---@return number? since game timer of the oldest change not written to the database yet
function Core.GetUnsavedSince(playerId)
    return dirty[playerId]
end

---@return number pending players waiting in the quick save queue
function Core.GetPendingSaves()
    local count = 0

    for i = head, tail do
        if dirty[queue[i]] == times[i] then
            count = count + 1
        end
    end

    return count
end

local function isCurrent(xPlayer)
    return ESX.Players[xPlayer.source] == xPlayer
end

local function isNumber(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end

--@ Commands only believe a place that was told this recently, so nobody is stuck with an old one
local STANDS_MS <const> = 20000
local PLACES <const> = { table = true, vector3 = true, vector4 = true }

---The place that is saved for a player who is somewhere else for a while, such as staff who watch somebody.
---It ends by itself after ms. A player who is leaving keeps it, for their last save.
---@param playerId number
---@param coords? vector3|vector4|table { x, y, z, heading }, nil ends it
---@param ms? number how long, call it again before that
---@param bucket? number their own dimension, then commands take them for standing there too
---@return boolean taken
function Core.KeepPosition(playerId, coords, ms, bucket)
    local xPlayer = ESX.Players[tonumber(playerId)]

    if not xPlayer or xPlayer.dropping then
        return false
    end

    if coords == nil then
        kept[xPlayer] = nil
        return true
    end

    local kind <const> = type(coords)

    if not PLACES[kind] or not isNumber(ms) or ms <= 0 or not isNumber(coords.x) or not isNumber(coords.y) or not isNumber(coords.z) then
        return false
    end

    local heading = 0.0

    if kind == "table" then
        heading = coords.heading or coords.w
    elseif kind == "vector4" then
        heading = coords.w
    end

    local place = { x = coords.x, y = coords.y, z = coords.z, heading = isNumber(heading) and heading or 0.0 }

    kept[xPlayer] = {
        position = json.encode(place),
        place = place,
        bucket = isNumber(bucket) and bucket or nil,
        ends = GetGameTimer() + ms,
        stands = GetGameTimer() + math.min(ms, STANDS_MS),
    }

    return true
end

---Where a player stands for a command. The body of staff who watch somebody is under that player.
---@param xPlayer table
---@return { x: number, y: number, z: number, heading: number } place
---@return number bucket
---@return boolean away the body is somewhere else
function Core.PlaceOf(xPlayer)
    local entry = kept[xPlayer]

    if entry and entry.bucket and GetGameTimer() < entry.stands then
        local place = entry.place

        return { x = place.x, y = place.y, z = place.z, heading = place.heading }, entry.bucket, true
    end

    return xPlayer.getCoords(false, true), GetPlayerRoutingBucket(xPlayer.source), false
end

local function keptPosition(xPlayer)
    local entry = kept[xPlayer]

    if entry and GetGameTimer() >= entry.ends then
        kept[xPlayer] = nil
        return nil
    end

    -- the last save may be tried again for a while
    if entry and xPlayer.dropping then
        entry.ends = math.huge
    end

    return entry and entry.position
end

local function buildParameters(xPlayer)
    local metadata = xPlayer.metadata
    local ped = isCurrent(xPlayer) and xPlayer.spawned and GetPlayerPed(xPlayer.source) or 0
    local position = keptPosition(xPlayer)

    if ped ~= 0 and DoesEntityExist(ped) then
        metadata.health = GetEntityHealth(ped)
        metadata.armor = GetPedArmour(ped)
        position = position or json.encode(xPlayer.getCoords(false, true))
        xPlayer.lastPosition = position
    else
        position = position or xPlayer.lastPosition
    end

    if not position then
        return nil
    end

    local playtime = metadata.lastPlaytime
    metadata.lastPlaytime = nil
    metadata.lastSeen = nil

    local status = metadata.status

    if type(status) == "table" and ESX.Status and ESX.Status.Enabled then
        local coarse = {}

        for name, value in pairs(status) do
            coarse[name] = math.floor(ESX.Status.Percent(name, value) / 5)
        end

        metadata.status = coarse
    end

    local encodedMetadata = json.encode(metadata)
    metadata.status = status
    metadata.lastPlaytime = playtime
    metadata.lastSeen = os.time()

    local loadout = xPlayer.getLoadout(true)

    if xPlayer.unknownLoadout then
        for name, weapon in pairs(xPlayer.unknownLoadout) do
            if loadout[name] == nil then
                loadout[name] = weapon
            end
        end
    end

    local inventory = xPlayer.getInventory(true)

    if xPlayer.unknownItems then
        for name, count in pairs(xPlayer.unknownItems) do
            inventory[name] = (inventory[name] or 0) + count
        end
    end

    local parameters = {
        json.encode(xPlayer.getAccounts(true)),
        xPlayer.job.name,
        xPlayer.job.grade,
        xPlayer.group,
        position,
        json.encode(inventory),
        json.encode(loadout),
        encodedMetadata,
        xPlayer.identifier,
    }

    local fingerprint = table.concat(parameters, "\31", 1, 8)

    if isCurrent(xPlayer) then
        metadata.lastPlaytime = xPlayer.getPlayTime()
    end

    return parameters, fingerprint
end

---Something went from one player to the other: whoever is saved first takes the other one along.
---Both writes are sent at the same time. They are two writes, one of them can still fail and is tried again.
---@param playerId number
---@param otherId number
function Core.SaveTogether(playerId, otherId)
    local one, other = ESX.Players[tonumber(playerId)], ESX.Players[tonumber(otherId)]

    if not one or not other or one == other then
        return
    end

    linked[one] = linked[one] or {}
    linked[other] = linked[other] or {}
    linked[one][other], linked[other][one] = true, true
end

---@return table[] group the player, and who has to be saved with them
local function takeGroup(xPlayer)
    local group, inside = { xPlayer }, { [xPlayer] = true }
    local i = 1

    while group[i] do
        for other in pairs(linked[group[i]] or {}) do
            if not inside[other] and #group < TOGETHER and isCurrent(other) and dirty[other.source] then
                group[#group + 1], inside[other] = other, true
            end
        end

        i = i + 1
    end

    for _, member in ipairs(group) do
        local others = linked[member] or {}

        for other in pairs(others) do
            if inside[other] or not isCurrent(other) or not dirty[other.source] then
                others[other] = nil

                if linked[other] then
                    linked[other][member] = nil
                end
            end
        end

        if not next(others) then
            linked[member] = nil
        end
    end

    return group
end

local function savePlayer(xPlayer, cb, force)
    if saving[xPlayer] then
        local waiting = saving[xPlayer]

        if not cb and not force then
            if waiting.plain then
                return
            end

            waiting.plain = true
        end

        waiting[#waiting + 1] = { cb = cb, force = force }
        return
    end

    if isCurrent(xPlayer) then
        dirty[xPlayer.source] = nil
    end

    local parameters, fingerprint = buildParameters(xPlayer)

    if not parameters then
        return cb and cb(true)
    end

    if not force and lastSaved[xPlayer] == fingerprint then
        return cb and cb(true)
    end

    parameters[8] = json.encode(xPlayer.metadata)
    saving[xPlayer] = {}

    CreateThread(function()
        local startTime <const> = GetGameTimer()
        local ok, affectedRows = pcall(MySQL.prepare.await, SAVE_QUERY, parameters)
        local success = ok and type(affectedRows) == "number"
        local took <const> = GetGameTimer() - startTime

        if success then
            lastSaved[xPlayer] = fingerprint

            if Console.isSlow(took, "save") then
                Console.warning("character", "saving %s (id %s) took %s, the database is slow", xPlayer.name, xPlayer.source, Console.time(took, "save"))
            else
                Console.info("character", "%s (id %s) saved in %s", xPlayer.name, xPlayer.source, Console.time(took, "save"))
            end

            if firePlayerSaved then
                TriggerEvent("esx:playerSaved", xPlayer.playerId, xPlayer)
            end
        else
            Console.error("character", "could not save %s (id %s, %s), it is tried again: %s", xPlayer.name, xPlayer.source, xPlayer.identifier, ok and "the database gave no answer" or tostring(affectedRows))

            if isCurrent(xPlayer) then
                Core.MarkPlayerDirty(xPlayer.source)
            end
        end

        local waiting = saving[xPlayer]
        saving[xPlayer] = nil

        if cb then
            cb(success)
        end

        for i = 1, #waiting do
            Core.SavePlayer(xPlayer, waiting[i].cb, waiting[i].force)
        end
    end)
end

---@param xPlayer table
---@param cb? fun(success: boolean)
---@param force? boolean write even when nothing changed since the last save
---@return number players how many were saved with this call
function Core.SavePlayer(xPlayer, cb, force)
    if not xPlayer then
        if cb then
            cb(true)
        end

        return 0
    end

    if saving[xPlayer] or not linked[xPlayer] then
        savePlayer(xPlayer, cb, force)
        return 1
    end

    local group <const> = takeGroup(xPlayer)

    savePlayer(xPlayer, cb, force)

    for i = 2, #group do
        local ok, err = pcall(savePlayer, group[i])

        if not ok then
            Console.each("error", "character", "could not save %s: %s", group[i].identifier, tostring(err))
        end
    end

    return #group
end

---@return table[] players everybody, those who have to be saved together next to each other
local function everybody()
    local players, listed = {}, {}
    local i = 1

    local function add(xPlayer)
        if not listed[xPlayer] and isCurrent(xPlayer) then
            players[#players + 1], listed[xPlayer] = xPlayer, true
        end
    end

    for _, xPlayer in pairs(ESX.Players) do
        add(xPlayer)

        while players[i] do
            for other in pairs(linked[players[i]] or {}) do
                add(other)
            end

            linked[players[i]] = nil
            i = i + 1
        end
    end

    return players
end

---@param cb? fun(success: boolean)
---@param force? boolean
function Core.SavePlayers(cb, force)
    if savingAll then
        return cb and cb(false)
    end

    local players <const> = everybody()
    local total <const> = #players
    if total == 0 then
        return cb and cb(true)
    end

    savingAll = true

    local startTime <const> = GetGameTimer()
    local pending = total
    local failed = 0

    local function onSaved(success)
        if not success then
            failed = failed + 1
        end

        pending = pending - 1
        if pending > 0 then
            return
        end

        savingAll = false

        local took <const> = Console.time(GetGameTimer() - startTime, "saveall")

        if failed > 0 then
            Console.error("saveall", "%d of %d players could not be saved, the rest took %s", failed, total, took)
        else
            Console.save("saveall", "%d %s saved in %s", total, total > 1 and "players" or "player", took)
        end

        if cb then
            cb(failed == 0)
        end
    end

    local function saveBatch(first)
        local last <const> = math.min(first + BATCH_SIZE - 1, total)

        for i = first, last do
            local ok, err = pcall(Core.SavePlayer, players[i], onSaved, force)
            if not ok then
                Console.each("error", "character", "could not save %s: %s", players[i].identifier, tostring(err))
                onSaved(false)
            end
        end

        if last < total then
            SetTimeout(force and 0 or BATCH_INTERVAL, function()
                saveBatch(last + 1)
            end)
        end
    end

    saveBatch(1)
end

AddEventHandler("playerDropped", function()
    local playerId = source

    SetTimeout(60000, function()
        if not ESX.Players[playerId] then
            dirty[playerId] = nil
        end
    end)
end)

if quickEnabled then
    local function compact()
        local count = 0

        for i = head, tail do
            count = count + 1
            queue[count], times[count] = queue[i], times[i]
        end

        for i = count + 1, tail do
            queue[i], times[i] = nil, nil
        end

        head, tail = 1, count
    end

    CreateThread(function()
        local budget <const> = math.max(1, math.ceil(quickRate / 4))

        while true do
            Wait(250)

            local now = GetGameTimer()
            local written = 0

            while head <= tail and written < budget do
                local playerId, markedAt = queue[head], times[head]

                if dirty[playerId] ~= markedAt then
                    head = head + 1
                elseif now - markedAt < quickDelay then
                    break
                else
                    head = head + 1

                    local xPlayer = ESX.Players[playerId]

                    if xPlayer and not xPlayer.dropping then
                        local ok, saved = pcall(Core.SavePlayer, xPlayer)

                        if not ok then
                            Console.each("error", "character", "could not save %s: %s", xPlayer.identifier, tostring(saved))
                        end

                        written = written + (ok and saved or 1)
                    else
                        dirty[playerId] = nil
                    end
                end
            end

            if head > 1024 and head > tail / 2 then
                compact()
            end
        end
    end)
end

exports("SavePlayer", function(playerId, cb)
    Core.SavePlayer(ESX.Players[tonumber(playerId)], cb, true)
end)

exports("SavePlayers", Core.SavePlayers)
exports("SaveTogether", Core.SaveTogether)
exports("keepPosition", Core.KeepPosition)

local function saveBeforeShutdown()
    while savingAll do
        Wait(50)
    end

    local p = promise.new()

    Core.SavePlayers(function()
        p:resolve()
    end, true)

    Citizen.Await(p)
end

AddEventHandler("txAdmin:events:scheduledRestart", function(eventData)
    if eventData.secondsRemaining == 60 then
        CreateThread(function()
            Wait(50000)
            saveBeforeShutdown()
        end)
    end
end)

AddEventHandler("txAdmin:events:serverShuttingDown", saveBeforeShutdown)

--@ Everyone is sent at once: after the first answer nothing of a stopped resource runs anymore, no later batch would go out
AddEventHandler("onResourceStop", function(resourceName)
    if resourceName ~= GetCurrentResourceName() then
        return
    end

    local sent = 0

    for _, xPlayer in pairs(ESX.Players) do
        local ok, parameters = pcall(buildParameters, xPlayer)

        if not ok then
            Console.each("error", "character", "could not save %s: %s", xPlayer.identifier, tostring(parameters))
        elseif parameters then
            parameters[8] = json.encode(xPlayer.metadata)
            sent = sent + 1

            Citizen.CreateThreadNow(function()
                pcall(MySQL.prepare.await, SAVE_QUERY, parameters)
            end)
        end
    end

    if sent > 0 then
        Console.save("saveall", "%d %s sent to the database before the stop", sent, sent > 1 and "players" or "player")
    end
end)
