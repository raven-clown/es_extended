PoliceCuffs = {}

--@ Who is in handcuffs. Only the server knows it: the state "cuffed" of a player is for reading, whatever a client writes there is put back

local Cuffs, Officers, Rules, Writer, Bans = PoliceCuffs, PoliceOfficers, PoliceRules, PoliceWriter, PoliceBans

local features <const>, rule <const> = Officers.book.features, Officers.book.settings.cuffs
local STATE <const> = "cuffed"
local STUN <const> = joaat("WEAPON_STUNGUN")
--@ Between two looks at everybody in handcuffs, and how long somebody can sit at a wheel until it is no accident
local LOOK_MS <const>, WHEEL_MS <const> = 1000, 5000
--@ Meters somebody without raven_ambulance can get up from where they died and still have them on
local NEAR <const> = 60.0

--@ { [playerId] = { identifier, since, till, away, by, wheel, dead, home = on the way out of a match until they are seen alive } }
local worn = {}
--@ { [playerId] = the same } off until a match or an event is over. The table still has them
local resting = {}
--@ { [identifier] = the same } of who is not here right now
local gone = {}
--@ { [playerId] = GetGameTimer } until when they count as stunned
local stunned = {}
local ready, watching = false, false

---@return boolean
function Cuffs.is(playerId)
    return worn[playerId] ~= nil
end

local function show(playerId)
    local on = worn[playerId] ~= nil
    if GetPlayerPed(playerId) ~= 0 and (Player(playerId).state[STATE] == true) ~= on then
        Player(playerId).state:set(STATE, on, true)
    end
end

AddStateBagChangeHandler(STATE, nil, function(bagName, _, value)
    local playerId = GetPlayerFromStateBagName(bagName)
    if playerId and playerId ~= 0 and (value == true) ~= (worn[playerId] ~= nil) then
        SetTimeout(0, function()
            show(playerId)
        end)
    end
end)

local function save(row)
    local copy = { identifier = row.identifier, since = row.since, till = row.till, away = row.away, by = row.by }
    Writer.push(function()
        Config.DatabaseCuffsOn(copy)
    end)
end

local function forget(identifier)
    Writer.push(function()
        Config.DatabaseCuffsOff(identifier)
    end)
end

local function sees(playerId, on)
    show(playerId)
    TriggerClientEvent("raven_police:cuffs", playerId, on)
end

---@param officerId integer|nil
---@param how string|nil why they came off without an officer: "time", "hospital", "jail" or "script"
local function off(playerId, officerId, how)
    local row = worn[playerId]
    if not row then
        return false
    end
    worn[playerId] = nil
    forget(row.identifier)
    sees(playerId, false)
    Config.FrameworkNotify(playerId, "you_uncuffed", "info")
    TriggerEvent("raven_police:cuffed", playerId, false, officerId)
    RavenHooks.run("Cuffed", playerId, false, officerId)
    local name = GetPlayerName(playerId) or playerId
    Config.FrameworkLog("Handcuffs off", officerId and ("%s took the handcuffs off %s"):format(GetPlayerName(officerId), name) or ("%s lost their handcuffs (%s)"):format(name, how or "script"), officerId or playerId,
        nil, { target = row.identifier })
    return true
end

local function examine(playerId, row, now, ms)
    if row.till > 0 and row.till <= now then
        return off(playerId, nil, "time")
    end
    local ped = GetPlayerPed(playerId)
    if ped == 0 then
        return
    end
    local vehicle = GetVehiclePedIsIn(ped, false)
    if vehicle ~= 0 and GetPedInVehicleSeat(vehicle, -1) == ped then
        --@ A script can put handcuffs on a driver, so the first time they are only asked to get out
        row.wheel = row.wheel or ms
        TaskLeaveVehicle(ped, vehicle, 0)
        if ms - row.wheel >= WHEEL_MS then
            row.wheel = ms
            Config.FrameworkFlag(playerId, "drives a vehicle in handcuffs")
        end
    else
        row.wheel = nil
    end
    if GetResourceState("raven_ambulance") ~= "started" then
        local at = GetEntityCoords(ped)
        if RavenHooks.blocks("IsDead", playerId) then
            row.dead = not row.home and at or nil
        else
            local far = row.dead and #(at - row.dead) > NEAR
            row.dead, row.home = nil, nil
            if far then
                off(playerId, nil, "hospital")
            end
        end
    end
end

local function watch()
    if watching then
        return
    end
    watching = true
    CreateThread(function()
        while next(worn) do
            Wait(LOOK_MS)
            local now, ms, list = os.time(), GetGameTimer(), {}
            for playerId, row in pairs(worn) do
                list[#list + 1] = { playerId, row }
            end
            for _, entry in ipairs(list) do
                if worn[entry[1]] == entry[2] then
                    examine(entry[1], entry[2], now, ms)
                end
            end
        end
        watching = false
    end)
end

local function on(playerId, row, officerId)
    worn[playerId] = row
    save(row)
    sees(playerId, true)
    watch()
    TriggerEvent("raven_police:cuffed", playerId, true, officerId)
    RavenHooks.run("Cuffed", playerId, true, officerId)
end

--@ For officers after the bar, and for scripts
---@param officerId integer|nil
---@param minutes number|nil until they come off by themselves
---@return boolean done, string|nil why
function Cuffs.put(playerId, officerId, minutes)
    local player = Config.FrameworkPlayer(playerId)
    if not player then
        return false, "nobody"
    elseif Bans.has(playerId) then
        return false, "target_in_event"
    elseif worn[playerId] then
        return false, "has_cuffs"
    end
    minutes = minutes or rule.free
    local now, officer = os.time(), officerId and Config.FrameworkPlayer(officerId)
    on(playerId, { identifier = player.identifier, since = now, till = minutes > 0 and now + math.floor(minutes * 60) or 0, away = 0, by = officer and officer.identifier or "" }, officerId)
    Config.FrameworkNotify(playerId, "you_cuffed", "info")
    CreateThread(function()
        Config.Bag.lower(playerId)
    end)
    Config.FrameworkLog("Handcuffs on", officer and ("%s put handcuffs on %s"):format(officer.name(), player.name()) or ("%s got handcuffs from a script"):format(player.name()), officerId or playerId, nil,
        { target = player.identifier })
    return true
end

---@return boolean done, string|nil why
function Cuffs.free(playerId, officerId, how)
    local row = resting[playerId]
    if row then
        resting[playerId] = nil
        forget(row.identifier)
        return true
    elseif not off(playerId, officerId, how) then
        return false, "no_cuffs"
    end
    return true
end

--@ A match or an event begins: they come off, and are not forgotten
---@return boolean rested false without handcuffs
function Cuffs.rest(playerId)
    local row = worn[playerId]
    if not row then
        return false
    end
    worn[playerId], resting[playerId] = nil, row
    row.wheel, row.dead = nil, nil
    sees(playerId, false)
    Config.FrameworkNotify(playerId, "cuffs_rest", "info")
    TriggerEvent("raven_police:cuffed", playerId, false, nil)
    RavenHooks.run("Cuffed", playerId, false, nil)
    return true
end

--@ It is over. Their time went on in the meantime
function Cuffs.wake(playerId)
    local row = resting[playerId]
    if not row then
        return
    end
    resting[playerId] = nil
    if not Rules.still(row, os.time(), rule.rejoin) then
        return forget(row.identifier)
    end
    --@ Who was down in the match gets up far away from there, and that is no hospital
    row.home = true
    on(playerId, row)
    Config.FrameworkNotify(playerId, "you_cuffed", "info")
    CreateThread(function()
        Config.Bag.lower(playerId)
    end)
end

--@ Whether somebody can not run from the handcuffs, see Config.Cuffs.needs
---@return boolean
function Cuffs.helpless(playerId, ped)
    local needs = rule.needs
    return Rules.helpless(needs, {
        hands = needs.hands and RavenHooks.ask("HandsUp", false, playerId) == true, fallen = needs.fallen and (IsPedRagdoll(ped) and IsPedRagdoll(ped) ~= 0), stunned = (stunned[playerId] or 0) > GetGameTimer(),
    })
end

if rule.needs.stunned and features.cuff then
    AddEventHandler("weaponDamageEvent", function(sender, data)
        if type(data) ~= "table" or data.weaponType ~= STUN then
            return
        end
        sender = tonumber(sender)
        local officer = sender and Officers.of(sender)
        local ped = officer and officer.rights.cuff and GetPlayerPed(sender) or 0
        if ped == 0 or GetSelectedPedWeapon(ped) ~= STUN then
            return
        end
        for _, netId in ipairs(type(data.hitGlobalIds) == "table" and data.hitGlobalIds or { data.hitGlobalId }) do
            local entity = NetworkGetEntityFromNetworkId(netId)
            local owner = entity and entity ~= 0 and DoesEntityExist(entity) and IsPedAPlayer(entity) and NetworkGetEntityOwner(entity)
            if owner and owner ~= sender and GetPlayerPed(owner) == entity then
                stunned[owner] = GetGameTimer() + math.floor(rule.stun * 1000)
            end
        end
    end)
end

--@ They come into the game, or were here before this resource
function Cuffs.join(playerId, player)
    if not ready then
        return
    end
    local row = gone[player.identifier]
    gone[player.identifier] = nil
    if not row or worn[playerId] or resting[playerId] then
        show(playerId)
        return
    end
    if features.cuff and (features.cuff.rejoin or row.away == 0) and Rules.still(row, os.time(), rule.rejoin) then
        row.away = 0
        if Bans.has(playerId) then
            resting[playerId] = row
            save(row)
            show(playerId)
        else
            on(playerId, row)
        end
    else
        forget(row.identifier)
        show(playerId)
    end
end

function Cuffs.leave(playerId)
    stunned[playerId] = nil
    local row = worn[playerId] or resting[playerId]
    if not row then
        return
    end
    worn[playerId], resting[playerId] = nil, nil
    if features.cuff and features.cuff.rejoin and rule.rejoin > 0 then
        row.away, row.wheel, row.dead, row.home = os.time(), nil, nil, nil
        gone[row.identifier] = row
        save(row)
    else
        forget(row.identifier)
    end
end

--@ The ways of raven_ambulance to get up somewhere else
local MOVED <const> = { expired = true, giveup = true, respawn = true, leave = true }

--@ Whoever wakes up in the hospital is free. Who gets up where they lay still wears them
function Cuffs.revived(playerId, how)
    if worn[playerId] and MOVED[how] then
        off(playerId, nil, "hospital")
    end
end

--@ The client asks again what it should show, the character before may have worn some
function Cuffs.hello(playerId)
    TriggerClientEvent("raven_police:cuffs", playerId, worn[playerId] ~= nil)
end

--@ Nobody needs a row of somebody who stayed away for too long
function Cuffs.sweep()
    local now = os.time()
    for identifier, row in pairs(gone) do
        if not Rules.still(row, now, rule.rejoin) then
            gone[identifier] = nil
            forget(identifier)
        end
    end
end

---@param rows table[] out of the table
---@param here table<string, boolean> identifiers of who is in the game
function Cuffs.start(rows, here)
    local now = os.time()
    for _, row in ipairs(rows) do
        --@ The server went down while they were here. Their minutes to come back begin now
        if row.away == 0 and not here[row.identifier] then
            row.away = now
            save(row)
        end
        gone[row.identifier] = row
    end
    ready = true
end

--@ The state stays on a player when this resource stops, and nobody would take it away
function Cuffs.stop()
    for playerId in pairs(worn) do
        if GetPlayerPed(playerId) ~= 0 then
            Player(playerId).state:set(STATE, false, true)
        end
    end
end

return Cuffs
