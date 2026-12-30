SetMapName("San Andreas")
SetGameType("ESX Legacy")

local oneSyncState <const> = GetConvar("onesync", "off")
local LOAD_QUERY <const> = "SELECT * FROM users WHERE identifier = ?"
local playersByOwner = {}
local playerCount = 0
local knownWeapons = {}
local warnedWeapons = {}

for i = 1, #Config.Weapons do
    knownWeapons[Config.Weapons[i].name] = Config.Weapons[i]
end

local function allowsUser(group)
    if type(group) ~= "table" then
        return group == "user"
    end

    for i = 1, #group do
        if group[i] == "user" then
            return true
        end
    end

    return false
end

---@param group string
---@return table suggestions of the commands that group can run
function Core.GetCommandSuggestions(group)
    if group ~= "user" then
        return Core.CommandSuggestions
    end

    if not Core.UserSuggestions then
        local suggestions = {}

        for name, entry in pairs(Core.CommandSuggestions) do
            local command = Core.RegisteredCommands[name]

            if command and allowsUser(command.group) then
                suggestions[name] = entry
            end
        end

        Core.UserSuggestions = suggestions
    end

    return Core.UserSuggestions
end

local function setPlayerCount(count)
    playerCount = math.max(count, 0)
    GlobalState.playerCount = playerCount
end

---@return number minutes since the character was loaded
local function playedMinutes(xPlayer)
    return (os.time() - (xPlayer.metadata.lastLogin or os.time())) // 60
end

---@param playerId number
---@param reason string
---@param cb function?
local function onPlayerDropped(playerId, reason, cb)
    Core.loadingPlayers[playerId] = nil

    local xPlayer = ESX.Players[playerId]
    if not xPlayer or xPlayer.dropping then
        return cb and cb()
    end

    xPlayer.dropping = true

    local p = not cb and promise.new()
    local attempts = 0
    local startTime <const> = GetGameTimer()

    TriggerEvent("esx:playerDropped", playerId, reason)
    Core.RemovePlayerFromJob(xPlayer.job.name, xPlayer)
    ExecuteCommand(("remove_principal identifier.%s group.%s"):format(xPlayer.license, xPlayer.group))

    local function finish(success)
        if not success and attempts < 5 then
            attempts += 1
            return SetTimeout(3000, function()
                Core.SavePlayer(xPlayer, finish, true)
            end)
        end

        if ESX.Players[playerId] == xPlayer then
            ESX.Players[playerId] = nil
            setPlayerCount(playerCount - 1)
        end

        if success then
            Console.join("leave", "%s (id %s) left, saved in %s, played %s min, %s online: %s", xPlayer.name, playerId, Console.time(GetGameTimer() - startTime, "save"), playedMinutes(xPlayer), playerCount, reason or "no reason given")
        else
            Console.each("error", "character", "%s (id %s, %s) left and could not be saved in %d tries, what changed since the last save is lost", xPlayer.name, playerId, xPlayer.identifier, attempts + 1)
        end

        if Core.playersByIdentifier[xPlayer.identifier] == xPlayer then
            Core.playersByIdentifier[xPlayer.identifier] = nil
        end

        if xPlayer.discord and Core.playersByDiscord[xPlayer.discord] == xPlayer then
            Core.playersByDiscord[xPlayer.discord] = nil
        end

        if playersByOwner[xPlayer.owner] == xPlayer then
            playersByOwner[xPlayer.owner] = nil
        end

        if cb then
            cb()
        elseif p then
            p:resolve()
        end
    end

    Core.SavePlayer(xPlayer, finish, true)

    if p then
        return Citizen.Await(p)
    end
end

AddEventHandler("esx:onPlayerDropped", onPlayerDropped)

---@param reason string
AddEventHandler("playerDropped", function(reason)
    onPlayerDropped(source --[[@as number]], reason)
end)

AddEventHandler("esx:playerLogout", function(playerId, cb)
    onPlayerDropped(playerId, "esx_player_logout", cb)
    TriggerClientEvent("esx:onPlayerLogout", playerId)
end)

local function isLoadActive(playerId, token)
    return Core.loadingPlayers[playerId] == token and GetPlayerName(playerId) ~= nil
end

local function decodeTable(value)
    if type(value) ~= "string" or value == "" then
        return nil
    end

    local ok, decoded = pcall(json.decode, value)

    return ok and type(decoded) == "table" and decoded or nil
end

local function getSpawnCoords(position)
    local coords = decodeTable(position)

    local saved = true

    if not coords or type(coords.x) ~= "number" or type(coords.y) ~= "number" or type(coords.z) ~= "number" then
        coords = Config.DefaultSpawns[math.random(1, #Config.DefaultSpawns)]
        saved = false
    end

    return { x = coords.x, y = coords.y, z = coords.z, heading = coords.heading or coords.w or 0.0 }, saved
end

local function readRow(token, identifier)
    local startTime <const> = GetGameTimer()
    local row = MySQL.prepare.await(LOAD_QUERY, { identifier })

    token.database = (token.database or 0) + GetGameTimer() - startTime
    return row
end

local function loadCharacter(identifier, owner, playerId, isNew, token, row)
    local result = row or readRow(token, identifier)

    if not isLoadActive(playerId, token) then
        return
    end

    if not result then
        Console.error("load", "%s (id %s) has no row in users for %s, the player was dropped", GetPlayerName(playerId), playerId, identifier)
        return DropPlayer(playerId, "There was an error loading your character!\nError code: data-load-failed")
    end

    if Core.playersByIdentifier[identifier] or playersByOwner[owner] then
        Console.warning("load", "%s (id %s) was dropped, %s is already played by someone online", GetPlayerName(playerId), playerId, identifier)
        return DropPlayer(playerId, "There is already an active session for this character.")
    end

    local savedAccounts = decodeTable(result.accounts) or {}
    local accounts = {}

    for i = 1, #Config.Accounts do
        local account = Config.Accounts[i]

        accounts[i] = {
            name = account.name,
            money = savedAccounts[account.name] or Config.StartingAccountMoney[account.name] or 0,
            label = account.label,
            round = account.round,
            index = i,
        }
    end

    local job, grade = result.job, tostring(result.job_grade)
    if not ESX.DoesJobExist(job, grade) then
        Console.warning("load", "%s has the job %s grade %s, which does not exist, and is unemployed now", identifier, job, grade)
        job, grade = "unemployed", "0"
    end

    local jobObject, gradeObject = ESX.Jobs[job], ESX.Jobs[job].grades[grade]
    local metadata = decodeTable(result.metadata) or {}
    local onDuty = true

    if Core.HasDuty(job) then
        if Config.Duty.Persist then
            onDuty = metadata.onDuty == true
        else
            onDuty = Config.Duty.StartOnDuty == true
        end
    end
    local inventory, weight, unknownItems = Core.BuildInventory(decodeTable(result.inventory))
    local loadout = {}

    local unknownLoadout

    for name, weapon in pairs(decodeTable(result.loadout) or {}) do
        local weaponConfig = knownWeapons[name]

        if not weaponConfig then
            unknownLoadout = unknownLoadout or {}
            unknownLoadout[name] = weapon

            if not warnedWeapons[name] then
                warnedWeapons[name] = true
                Console.warning("load", "saved weapon %s is not in config/weapons.lua, it stays in the database but is not given to players", tostring(name))
            end
        else
            loadout[#loadout + 1] = {
                name = name,
                ammo = weapon.ammo or 0,
                label = weaponConfig.label,
                components = weapon.components or {},
                tintIndex = weapon.tintIndex or 0,
            }
        end
    end

    local coords, hasSavedPosition = getSpawnCoords(result.position)
    local spawnBucket = 0

    if Core.ResolveSpawn then
        coords, spawnBucket = Core.ResolveSpawn(playerId, coords, isNew or not hasSavedPosition)
    end

    local now = os.time()

    metadata.previousLogin = metadata.lastLogin
    metadata.lastLogin = now
    metadata.firstLogin = metadata.firstLogin or now
    metadata.logins = (metadata.logins or 0) + 1

    local name = GetPlayerName(playerId)
    local hasIdentity = result.firstname and result.firstname ~= ""

    if hasIdentity then
        name = ("%s %s"):format(result.firstname, result.lastname)
    end

    local xPlayer = CreateExtendedPlayer({
        playerId = playerId,
        identifier = identifier,
        license = ("%s:%s"):format(Config.Identifier, owner),
        discord = ESX.GetIdentifier(playerId, "discord"),
        group = result.group or "user",
        name = name,
        job = {
            id = jobObject.id,
            name = jobObject.name,
            label = jobObject.label,
            grade = tonumber(grade),
            grade_name = gradeObject.name,
            grade_label = gradeObject.label,
            grade_salary = gradeObject.salary,
            onDuty = onDuty,
        },
        accounts = accounts,
        inventory = inventory,
        loadout = loadout,
        weight = weight,
        metadata = metadata,
    })

    xPlayer.owner = owner
    xPlayer.unknownLoadout = unknownLoadout
    xPlayer.unknownItems = unknownItems
    xPlayer.lastPosition = json.encode(coords)

    if hasIdentity then
        xPlayer.variables.firstName = result.firstname
        xPlayer.variables.lastName = result.lastname
        xPlayer.variables.dateofbirth = result.dateofbirth
        xPlayer.variables.sex = result.sex
        xPlayer.variables.height = result.height
    end

    ESX.Players[playerId] = xPlayer
    Core.playersByIdentifier[identifier] = xPlayer
    playersByOwner[owner] = xPlayer
    if xPlayer.discord then
        Core.playersByDiscord[xPlayer.discord] = xPlayer
    end
    Core.AddPlayerToJob(xPlayer.job.name, xPlayer)
    setPlayerCount(playerCount + 1)

    if isNew then
        Player(playerId).state:set("isNew", true, false)
    end

    if Core.PlacePlayerInDimension then
        Core.PlacePlayerInDimension(playerId, spawnBucket)
    end

    if Core.InitPlayerStatus then
        Core.InitPlayerStatus(xPlayer)
    end

    local skin = decodeTable(result.skin) or { sex = result.sex == "f" and 1 or 0 }

    if Core.InitPlayerSkin then
        skin = Core.InitPlayerSkin(xPlayer, skin)
    end

    Core.AnnouncePlayerLoaded(xPlayer)
    TriggerEvent("esx:playerLoaded", playerId, xPlayer, isNew)

    xPlayer.triggerEvent("esx:playerLoad", {
        identifier = identifier,
        name = xPlayer.name,
        group = xPlayer.group,
        job = xPlayer.job,
        accounts = xPlayer.accounts,
        money = xPlayer.getMoney(),
        inventory = xPlayer.getInventory(true),
        loadout = xPlayer.loadout,
        weight = xPlayer.weight,
        maxWeight = xPlayer.maxWeight,
        coords = coords,
        metadata = xPlayer.metadata,
        variables = xPlayer.variables,
        firstName = result.firstname,
        lastName = result.lastname,
        dateofbirth = result.dateofbirth,
        sex = result.sex,
        height = result.height,
        dead = false,
    }, isNew, skin)
    TriggerLatentClientEvent("esx:registerSuggestions", playerId, 50000, Core.GetCommandSuggestions(xPlayer.group))

    Console.join("load", isNew and "%s (id %s) is new here, ready in %s, %d ms of it the database, %s online" or "%s (id %s) is in, ready in %s, %d ms of it the database, %s online",
        xPlayer.name, playerId, Console.time(GetGameTimer() - token.began, "join"), token.database or 0, playerCount)
end

---@param identifier string character identifier, with the "charN:" prefix when multicharacter is on
---@param owner string identifier of the connected player without any prefix
---@param playerId number
---@param isNew boolean
---@param token table
---@param row? table the users row when the caller already read it
local function loadESXPlayer(identifier, owner, playerId, isNew, token, row)
    Core.BeginCharacterLoad(identifier)
    local ok, err = pcall(loadCharacter, identifier, owner, playerId, isNew, token, row)
    Core.EndCharacterLoad(identifier)
    if not ok then
        error(err, 0)
    end
end

---@param playerId number
---@param action fun(owner: string, token: table)
local function withPlayerLoad(playerId, action)
    if ESX.Players[playerId] or Core.loadingPlayers[playerId] then
        return
    end

    local owner = ESX.GetIdentifier(playerId)
    if not owner then
        return DropPlayer(playerId, "There was an error loading your character!\nError code: identifier-missing-ingame")
    end

    local token = { began = GetGameTimer() }
    Core.loadingPlayers[playerId] = token

    local ok, err = pcall(function()
        while not Core.JobsLoaded do
            Wait(50)
        end

        if isLoadActive(playerId, token) then
            action(owner, token)
        end
    end)

    if Core.loadingPlayers[playerId] == token then
        Core.loadingPlayers[playerId] = nil
    end

    if not ok then
        Console.error("load", "%s (id %s) could not be loaded and was dropped: %s", GetPlayerName(playerId), playerId, tostring(err))
        DropPlayer(playerId, "There was an error loading your character!\nError code: load-failed")
    end
end

local function getCharLimit(owner)
    local limit = MySQL.scalar.await("SELECT char_limit FROM user_characters WHERE license = ?", { owner })

    if not limit then
        limit = Config.DefaultCharLimit
        MySQL.insert.await("INSERT IGNORE INTO user_characters (license, char_limit) VALUES (?, ?)", { owner, limit })
    end

    return limit
end

local function getCharacterSlots(owner, limit)
    local slots = {}
    for i = 1, limit do
        slots[i] = ("char%s:%s"):format(i, owner)
    end

    return slots
end

local function getCharacters(owner)
    local limit = getCharLimit(owner)
    local slots = getCharacterSlots(owner, limit)

    if #slots == 0 then
        return {}, limit, slots
    end

    local characters = MySQL.query.await("SELECT identifier, firstname, lastname, sex, dateofbirth, job, job_grade FROM users WHERE identifier IN (?)", { slots })

    return characters or {}, limit, slots
end

RegisterNetEvent("esx:onPlayerJoined", function()
    local playerId = source

    if Config.Multicharacter then
        if not ESX.Players[playerId] and not Core.loadingPlayers[playerId] then
            TriggerClientEvent("esx_multicharacter:openMenu", playerId)
        end
        return
    end

    withPlayerLoad(playerId, function(owner, token)
        Core.BeginCharacterLoad(owner)
        local ok, row = pcall(readRow, token, owner)
        if not ok then
            Core.EndCharacterLoad(owner)
            error(row, 0)
        end
        local isNew = type(row) ~= "table"

        if isNew then
            local inserted, err = pcall(MySQL.insert.await, "INSERT IGNORE INTO users (identifier) VALUES (?)", { owner })
            if not inserted then
                Core.EndCharacterLoad(owner)
                error(err, 0)
            end
            row = nil
        end

        loadESXPlayer(owner, owner, playerId, isNew, token, row)
    end)
end)

local newCharacter <const> = Config.NewCharacter or {}

local function cleanName(value)
    if type(value) ~= "string" or #value > 128 then
        return nil
    end

    value = value:gsub("^%s+", ""):gsub("%s+$", "")

    local letters = utf8.len(value)

    if not letters or letters < 1 or letters > math.min(newCharacter.NameLength or 32, 32) or value:find("[%c<>]") then
        return nil
    end

    return value
end

RegisterNetEvent("esx_multicharacter:setupCharacter", function(data)
    local playerId = source

    if not Config.Multicharacter or type(data) ~= "table" then
        return
    end

    withPlayerLoad(playerId, function(owner, token)
        local characters, _, slots = getCharacters(owner)

        if data.action == "select" then
            for i = 1, #characters do
                if characters[i].identifier == data.identifier then
                    return loadESXPlayer(data.identifier, owner, playerId, false, token)
                end
            end
            return
        end

        if data.action ~= "create" then
            return
        end

        local used = {}
        for i = 1, #characters do
            used[characters[i].identifier] = true
        end

        local newIdentifier
        for i = 1, #slots do
            if not used[slots[i]] then
                newIdentifier = slots[i]
                break
            end
        end

        local firstname, lastname = cleanName(data.firstname), cleanName(data.lastname)
        if not newIdentifier or not firstname or not lastname then
            return TriggerClientEvent("esx_multicharacter:openMenu", playerId)
        end

        local height = math.floor(tonumber(data.height) or 180)

        MySQL.insert.await("INSERT INTO users (identifier, firstname, lastname, dateofbirth, sex, height) VALUES (?, ?, ?, ?, ?, ?)", {
            newIdentifier,
            firstname,
            lastname,
            type(data.dateofbirth) == "string" and data.dateofbirth:match("^%d%d/%d%d/%d%d%d%d$") or "01/01/1990",
            data.sex == "f" and "f" or "m",
            math.min(math.max(height, newCharacter.MinHeight or 120), newCharacter.MaxHeight or 220),
        })

        loadESXPlayer(newIdentifier, owner, playerId, true, token)
    end)
end)

AddEventHandler("playerConnecting", function(_, _, deferrals)
    local playerId = source
    deferrals.defer()
    Wait(0)

    if not SetEntityOrphanMode then
        return deferrals.done("[ESX] raven_core requires a minimum artifact version of 10188, please update your server.")
    end

    if oneSyncState == "off" or oneSyncState == "legacy" then
        return deferrals.done(("[ESX] raven_core requires OneSync Infinity to work. This server currently has Onesync set to: %s"):format(oneSyncState))
    end

    if not Core.DatabaseConnected then
        return deferrals.done("[ESX] OxMySQL Was Unable To Connect to your database. Please make sure it is turned on and correctly configured in your server.cfg")
    end

    local owner = ESX.GetIdentifier(playerId)
    if not owner then
        return deferrals.done(("[ESX] Your %s identifier could not be found. Make sure it is running and linked, then reconnect.\nError code: identifier-missing"):format(Config.Identifier))
    end

    local xPlayer = playersByOwner[owner]
    if not xPlayer then
        return deferrals.done()
    end

    if GetPlayerPing(xPlayer.source --[[@as string]]) > 0 then
        return deferrals.done(("[ESX] There was an error loading your character!\nError code: identifier-active\n\nThis error is caused by a player on this server who has the same identifier as you have. Make sure you are not playing on the same account.\n\nYour identifier: %s"):format(owner))
    end

    deferrals.update("[ESX] Cleaning stale player entry...")
    onPlayerDropped(xPlayer.source, "esx_stale_player_obj")
    deferrals.done()
end)

local function getPlayerData(xPlayer)
    return {
        identifier = xPlayer.identifier,
        accounts = xPlayer.getAccounts(),
        inventory = xPlayer.getInventory(),
        job = xPlayer.getJob(),
        loadout = xPlayer.getLoadout(),
        money = xPlayer.getMoney(),
        position = xPlayer.getCoords(true),
        metadata = xPlayer.getMeta(),
    }
end

ESX.RegisterServerCallback("esx:getPlayerData", function(source, cb)
    local xPlayer = ESX.Players[source]

    cb(xPlayer and getPlayerData(xPlayer) or nil)
end)

ESX.RegisterServerCallback("esx:getOtherPlayerData", function(source, cb, target)
    local xPlayer = Core.IsPlayerAdmin(source) and ESX.Players[tonumber(target)]

    cb(xPlayer and getPlayerData(xPlayer) or nil)
end)

ESX.RegisterServerCallback("esx:isUserAdmin", function(source, cb)
    cb(Core.IsPlayerAdmin(source))
end)

ESX.RegisterServerCallback("esx_multicharacter:getCharacters", function(source, cb)
    local owner = ESX.GetIdentifier(source)

    cb(owner and Config.Multicharacter and (getCharacters(owner)) or {})
end)

ESX.RegisterServerCallback("esx_multicharacter:getCharLimit", function(source, cb)
    local owner = ESX.GetIdentifier(source)

    cb(owner and getCharLimit(owner) or 0)
end)

local DoNotUse <const> = {
    ["essentialmode"] = true,
    ["es_admin2"] = true,
    ["basic-gamemode"] = true,
    ["mapmanager"] = true,
    ["fivem-map-skater"] = true,
    ["fivem-map-hipster"] = true,
    ["qb-core"] = true,
    ["default_spawnpoint"] = true,
}

AddEventHandler("onResourceStart", function(key)
    if DoNotUse[string.lower(key)] then
        while GetResourceState(key) ~= "started" do
            Wait(0)
        end

        StopResource(key)
        Console.error("resources", "%s was stopped, it does not work together with raven_core. Remove it from server.cfg", key)
    end
end)

for key in pairs(DoNotUse) do
    if GetResourceState(key) == "started" or GetResourceState(key) == "starting" then
        StopResource(key)
        Console.error("resources", "%s was stopped, it does not work together with raven_core. Remove it from server.cfg", key)
    end
end
