--@ Where the server finds players, their jobs and groups, and how it moves them. Change this file to use another framework
local ESX = exports.raven_core:getSharedObject()

local function read(xPlayer)
    local self = { source = xPlayer.source, identifier = xPlayer.identifier, job = xPlayer.job and xPlayer.job.name, grade = xPlayer.job and tonumber(xPlayer.job.grade) or 0 }
    self.duty = xPlayer.job ~= nil and xPlayer.job.onDuty ~= false

    ---@return string
    function self.name()
        return xPlayer.getName()
    end

    ---@return string the group of the player, for example "admin"
    function self.group()
        return xPlayer.getGroup()
    end

    return self
end

--@ The player as raven_battleworld reads them, nil without a character and while they leave
---@param playerId integer the server id of the player
---@return table|nil the player, nil without a character
function Config.FrameworkPlayer(playerId)
    local xPlayer = playerId and ESX.GetPlayerFromId(playerId)
    return xPlayer and not xPlayer.dropping and read(xPlayer) or nil
end

local MARKS <const> = "raven_battleworld"
local SAVE_MOST <const> = 15000

--@ Money and bag of somebody, for prizes. hand, unhand and mark change the player in memory, and Config.FrameworkSave writes all of it
--@ in one command. That is how a prize survives a crash. A thing is { kind, name, count }, see shared/domain/prizes.lua
---@param identifier string
---@return table|nil
function Config.FrameworkPlayerOf(identifier)
    local xPlayer = ESX.GetPlayerFromId(Config.FrameworkByIdentifier(identifier))
    if not xPlayer or xPlayer.dropping then
        return nil
    end
    local self, MONEY = { source = xPlayer.source, identifier = identifier }, BattlePrizes.MONEY

    ---@param thing table { kind, name, count }
    ---@return integer
    function self.count(thing)
        if thing.kind == MONEY then
            local account = xPlayer.getAccount(thing.name)
            return account and math.floor(tonumber(account.money) or 0) or 0
        end
        local held = xPlayer.getInventoryItem(thing.name)
        return held and tonumber(held.count) or 0
    end

    --@ Whether all of them fit together
    ---@param things table[] { kind, name, count }
    ---@return string|nil why
    function self.fits(things)
        local weight, most = xPlayer.getWeight(), xPlayer.getMaxWeight()
        for _, thing in ipairs(things) do
            if thing.kind == MONEY then
                if not xPlayer.getAccount(thing.name) then
                    return "failed"
                end
            else
                local item = xPlayer.getInventoryItem(thing.name)
                if not item then
                    return "failed"
                end
                local limit = tonumber(item.limit) or -1
                weight = weight + (tonumber(item.weight) or 0) * thing.count
                if weight > most or limit >= 0 and (tonumber(item.count) or 0) + thing.count > limit then
                    return "no_space"
                end
            end
        end
    end

    ---@param thing table { kind, name, count }
    ---@param count integer how many
    ---@param reason string what the log says
    function self.hand(thing, count, reason)
        if thing.kind == MONEY then
            xPlayer.addAccountMoney(thing.name, count, reason)
        else
            xPlayer.addInventoryItem(thing.name, count, reason)
        end
    end

    ---@param thing table { kind, name, count }
    ---@param count integer how many
    ---@param reason string what the log says
    function self.unhand(thing, count, reason)
        if thing.kind == MONEY then
            xPlayer.removeAccountMoney(thing.name, count, reason)
        else
            xPlayer.removeInventoryItem(thing.name, count, reason)
        end
    end

    --@ Numbers of prizes, saved in the same row as the bag, see shared/domain/marks.lua of raven_lib
    ---@return integer[]
    function self.marks()
        return RavenMarks.read(xPlayer.getMeta()[MARKS])
    end

    ---@param marks integer[]
    function self.mark(marks)
        if #marks > 0 then
            xPlayer.setMeta(MARKS, marks)
        elseif xPlayer.getMeta()[MARKS] ~= nil then
            xPlayer.clearMeta(MARKS)
        end
    end

    return self
end

--@ Saves the player now and waits for it. What it answers is no proof, the marks are read from the database afterwards
---@param playerId integer the server id of the player
function Config.FrameworkSave(playerId)
    local done, over = promise.new(), false
    local function finish()
        if not over then
            over = true
            done:resolve(true)
        end
    end
    exports.raven_core:SavePlayer(playerId, finish)
    SetTimeout(SAVE_MOST, finish)
    Citizen.Await(done)
end

--@ Runs once the items of the server are loaded
---@param run fun() called every time the items are ready or changed
function Config.FrameworkOnItems(run)
    CreateThread(function()
        while not exports.raven_core:isReady() do
            Wait(500)
        end
        run()
    end)
end

--@ Which of these the server does not have
---@param things table[]
---@return table<table, boolean>
function Config.FrameworkUnknown(things)
    local items, accounts, out = ESX.GetItems() or {}, {}, {}
    for _, account in ipairs(ESX.GetConfig("Accounts") or {}) do
        accounts[account.name] = true
    end
    for _, thing in ipairs(things) do
        if not (thing.kind == BattlePrizes.MONEY and accounts or items)[thing.name] then
            out[thing] = true
        end
    end
    return out
end

---@param identifier string the identifier of the character
---@return integer|nil server id of somebody who is here
function Config.FrameworkByIdentifier(identifier)
    local xPlayer = ESX.GetPlayerFromIdentifier(identifier)
    return xPlayer and not xPlayer.dropping and xPlayer.source or nil
end

---@param slowly boolean|nil a few at a time, for a thread that has time
---@return integer[] server ids of everybody with a character
function Config.FrameworkPlayers(slowly)
    local out = {}
    for i, id in ipairs(GetPlayers()) do
        if slowly and i % 100 == 0 then
            Wait(0)
        end
        id = tonumber(id)
        if Config.FrameworkPlayer(id) then
            out[#out + 1] = id
        end
    end
    return out
end

---@param playerId integer the server id of the player
---@return boolean
function Config.FrameworkAdmin(playerId)
    local ok, admin = pcall(function()
        return exports.raven_core:isAdmin(playerId)
    end)
    return ok and admin == true
end

--@ The anti-cheat leaves one thing alone. ms -1 is until 0 is said
---@param playerId integer the server id of the player
---@param ms integer how long, in milliseconds
---@param what string "movement", "godmode", "vitals", "invisible", "camera" or "abilities"
function Config.FrameworkExempt(playerId, ms, what)
    pcall(function()
        exports.raven_core:setAntiCheatExempt(playerId, ms, what)
    end)
end

--@ Moves somebody into another world and to a place. A vehicle stays where it is
---@param playerId integer the server id of the player
---@param world integer routing bucket
---@param at table { x, y, z, h }
---@return boolean moved
function Config.FrameworkMove(playerId, world, at)
    Config.FrameworkExempt(playerId, 8000, "movement")
    local ok, moved = pcall(function()
        return exports.raven_core:setDimension(playerId, world, { force = true, vehicles = "leave", coords = vector4(at.x, at.y, at.z, at.h) })
    end)
    return ok and moved ~= false
end

---@param playerId integer the server id of the player
---@return integer
function Config.FrameworkWorld(playerId)
    return GetPlayerRoutingBucket(playerId)
end

--@ An event of the client that is checked before run(playerId, ...) gets it: not too often, not too big, with a character
---@param name string the name of the event
---@param run fun(playerId: integer, ...: any) called when it passed the checks
---@param more table|nil { args, string, depth, entries } when it carries more than a few numbers
function Config.FrameworkEvent(name, run, more)
    local payload = { args = 4, string = 64, depth = 1, entries = 8 }
    for key, value in pairs(more or {}) do
        payload[key] = value
    end
    local ok, why = exports.raven_core:secureEvent(name, { rate = Config.RateLimit, payload = payload, alive = false, notFrozen = false }, function(playerId, ...)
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

--@ Something the window and the keys can never send. The anti-cheat of the core writes it down, and does more once Actions there names
--@ "battleworld"
---@param playerId integer the server id of the player
---@param detail string what happened, for the log
function Config.FrameworkFlag(playerId, detail)
    local ok = pcall(function()
        return exports.raven_core:report(playerId, "battleworld", detail)
    end)
    local now = GetGameTimer()
    if ok or printed[playerId] and now - printed[playerId] < 10000 then
        return
    end
    printed[playerId] = now
    Console.cheat("battle", "%s (id %s) %s", GetPlayerName(playerId), playerId, detail)
end

local notice = RavenNotice.new(Config.Locale)

--@ Sends the number of a text, the client shows it with Config.Hooks.Notify in config.functions.client.lua.
--@ kind is "success", "error" or "info". The rest fills the %s of the text
---@param playerId integer the server id of the player
---@param key string the name of a text in config.locale.lua
---@param kind string "success", "error" or "info"
---@param ... any the values for the %s of the text
function Config.FrameworkNotify(playerId, key, kind, ...)
    TriggerClientEvent("raven_battleworld:notify", playerId, notice.pack(key, kind, ...))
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
                category = category, event = "battleworld:" .. title:lower():gsub("%s+", "_"), title = title, message = message, actor = actor, fields = fields, data = data,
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

--@ Health and armour of a player as the server sees them, in percent
---@param playerId integer the server id of the player
---@return number health, number armour
function Config.FrameworkVitals(playerId)
    local ped = GetPlayerPed(playerId)
    if ped == 0 then
        return 0, 0
    end
    --@ A character is dead at 100 and healthy at the most it can have
    local most = GetEntityMaxHealth(ped)
    if most <= 100 then
        most = 200
    end
    local health = (GetEntityHealth(ped) - 100) / (most - 100) * 100
    return math.max(0, math.min(100, health)), math.max(0, math.min(100, GetPedArmour(ped)))
end

---@param playerId integer the server id of the player
---@return integer hash of the weapon in the hand
function Config.FrameworkHand(playerId)
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and GetSelectedPedWeapon(ped) or 0
end

--@ The weapons somebody has, with what it takes to give one back
---@param playerId integer the server id of the player
---@return table[] { name, ammo, tint, components }
function Config.FrameworkArms(playerId)
    local xPlayer, out = ESX.GetPlayerFromId(playerId), {}
    for i, weapon in ipairs(xPlayer and xPlayer.getLoadout() or {}) do
        local components = {}
        for k, component in ipairs(weapon.components or {}) do
            components[k] = component
        end
        out[i] = { name = weapon.name, ammo = weapon.ammo, tint = weapon.tintIndex, components = components }
    end
    return out
end

--@ Gives a weapon of that list back
---@param playerId integer the server id of the player
---@param weapon table one entry of Config.FrameworkArms
---@return boolean
function Config.FrameworkArmsGive(playerId, weapon)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if not xPlayer or xPlayer.hasWeapon(weapon.name) then
        return false
    end
    xPlayer.addWeapon(weapon.name, weapon.ammo or 0)
    if weapon.tint and weapon.tint > 0 then
        xPlayer.setWeaponTint(weapon.name, weapon.tint)
    end
    for _, component in ipairs(weapon.components) do
        xPlayer.addWeaponComponent(weapon.name, component)
    end
    return true
end

--@ What somebody had before a kit is kept under this name in their own row, next to their weapons
local KIT <const> = "raven_battleworld_kit"

---@param playerId integer the server id of the player
---@return table|nil
function Config.FrameworkKitNote(playerId)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    return xPlayer and xPlayer.getMeta()[KIT] or nil
end

--@ Whether the framework can give this weapon to a player
---@param name string the name of the weapon
---@return boolean
function Config.FrameworkKnows(name)
    local ok, index = pcall(ESX.GetWeapon, name)
    return ok and index ~= nil
end

--@ Whether a weapon is gone from the bag once it is used up, like something to throw
---@param name string the name of the weapon
---@return boolean
function Config.FrameworkUsedUp(name)
    local ok, _, weapon = pcall(ESX.GetWeapon, name)
    return ok and type(weapon) == "table" and weapon.throwable == true
end

--@ Changes weapons in one go and without waiting. The note goes into the same row, so both are saved together or not at all
---@param playerId integer the server id of the player
---@param change table { take = names, give = names, set = { { name, ammo, tint, components } } }
---@param note table|false|nil false takes the note away, nil leaves it alone
---@param fresh boolean|nil they come to the server just now and get their bullets with everything else
function Config.FrameworkArmsChange(playerId, change, note, fresh)
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if not xPlayer then
        return
    end
    if note then
        xPlayer.setMeta(KIT, note)
    end
    for _, name in ipairs(change.take or {}) do
        xPlayer.removeWeapon(name)
    end
    for _, name in ipairs(change.give or {}) do
        xPlayer.addWeapon(name, 1)
    end
    for _, weapon in ipairs(change.set or {}) do
        local wanted, has, tint = {}, {}, 0
        for _, component in ipairs(weapon.components) do
            wanted[component] = true
        end
        for _, own in ipairs(Config.FrameworkArms(playerId)) do
            tint = own.name == weapon.name and own.tint or tint
            for _, component in ipairs(own.name == weapon.name and own.components or {}) do
                has[component] = true
                if not wanted[component] then
                    xPlayer.removeWeaponComponent(weapon.name, component)
                end
            end
        end
        for _, component in ipairs(weapon.components) do
            if not has[component] then
                xPlayer.addWeaponComponent(weapon.name, component)
            end
        end
        if tint ~= weapon.tint then
            xPlayer.setWeaponTint(weapon.name, weapon.tint)
        end
        xPlayer.updateWeaponAmmo(weapon.name, weapon.ammo)
    end
    --@ Weapons can share their bullets, the first one says how many there are
    local ped, arms = GetPlayerPed(playerId), Config.FrameworkArms(playerId)
    for _, list in ipairs(ped ~= 0 and not fresh and { arms, change.set or {} } or {}) do
        for i = #list, 1, -1 do
            SetPedAmmo(ped, joaat(list[i].name), list[i].ammo or 0)
        end
    end
    if note == false and Config.FrameworkKitNote(playerId) then
        --@ As long as something of the kit is still there the note stays as well
        for _, name in ipairs(change.take or {}) do
            for _, weapon in ipairs(arms) do
                if weapon.name == name then
                    return
                end
            end
        end
        xPlayer.clearMeta(KIT)
    end
end

--@ Bullets for one weapon, below zero takes them
---@param playerId integer the server id of the player
---@param name string the name of the weapon
---@param count integer how many
function Config.FrameworkBullets(playerId, name, count)
    for _, weapon in ipairs(Config.FrameworkArms(playerId)) do
        if weapon.name == name then
            Config.FrameworkArmsChange(playerId, { set = { { name = name, ammo = math.max(0, (weapon.ammo or 0) + count), tint = weapon.tint or 0, components = weapon.components } } })
        end
    end
end

--@ Somebody gave a weapon or bullets away, or threw a weapon away
---@param run fun(playerId: integer, target: integer|nil, name: string, ammo: boolean, count: integer)
function Config.FrameworkMoved(run)
    AddEventHandler("esx:onGiveInventoryItem", function(playerId, target, kind, name, count)
        if kind == "item_weapon" or kind == "item_ammo" then
            run(tonumber(playerId), tonumber(target), name, kind == "item_ammo", tonumber(count) or 0)
        end
    end)
    AddEventHandler("esx:onDiscardInventoryItem", function(playerId, kind, name)
        if kind == "item_weapon" then
            run(tonumber(playerId), nil, name, false, 0)
        end
    end)
end

---@param playerId integer the server id of the player
---@return boolean
function Config.FrameworkSeated(playerId)
    local ped = GetPlayerPed(playerId)
    return ped ~= 0 and GetVehiclePedIsIn(ped, false) ~= 0
end

local props = nil

--@ How somebody looks, for a copy of them on another screen. What is as usual is left out, it is a lot otherwise
---@param playerId integer the server id of the player
---@return table|nil
function Config.FrameworkLook(playerId)
    if not props then
        props = {}
        for _, slot in ipairs(ESX.Skin and ESX.Skin.Slots or {}) do
            props[slot.drawable] = slot.prop and true or nil
        end
    end
    local ok, skin = pcall(function()
        return exports.raven_core:getPlayerAppearance(playerId)
    end)
    if not ok or type(skin) ~= "table" then
        return nil
    end
    local out = {}
    for key, value in pairs(skin) do
        if key == "mom" or key == "dad" or value ~= (props[key] and -1 or 0) then
            out[key] = value
        end
    end
    return out
end

---@param playerId integer the server id of the player
---@return table|nil { x, y, z, h }
function Config.FrameworkPlace(playerId)
    local ped = GetPlayerPed(playerId)
    if ped == 0 then
        return nil
    end
    local at = GetEntityCoords(ped)
    return { x = at.x + 0.0, y = at.y + 0.0, z = at.z + 0.0, h = GetEntityHeading(ped) + 0.0 }
end

--@ Every hit between two players the server is told about, before it does something
---@param run fun(attacker: integer, victim: integer, weapon: integer, head: boolean): boolean false takes the hit away
function Config.FrameworkHits(run)
    AddEventHandler("weaponDamageEvent", function(sender, data)
        sender = tonumber(sender)
        --@ 3 is a player
        if not sender or type(data) ~= "table" or data.damageType ~= 3 or data.canceled then
            return
        end
        local list = type(data.hitGlobalIds) == "table" and #data.hitGlobalIds > 0 and data.hitGlobalIds or { data.hitGlobalId }
        for _, netId in ipairs(list) do
            local ped = netId and netId ~= 0 and NetworkGetEntityFromNetworkId(netId) or 0
            local victim = ped ~= 0 and DoesEntityExist(ped) and IsPedAPlayer(ped) and NetworkGetEntityOwner(ped) or nil
            --@ 20 is the head
            if victim and victim > 0 and victim ~= sender and run(sender, victim, data.weaponType, data.hitComponent == 20) == false then
                data.canceled = true
                CancelEvent()
                return
            end
        end
    end)
end
