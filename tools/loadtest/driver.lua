local options = json.decode(__options)
local rand, floor = math.random, math.floor
local players, entities = World.players, World.entities

math.randomseed(options.seed)

local MALE <const>, FEMALE <const> = joaat("mp_m_freemode_01"), joaat("mp_f_freemode_01")
local UNARMED <const> = joaat("WEAPON_UNARMED")
local CAR_MODELS <const> = { joaat("blista"), joaat("sultan"), joaat("faggio"), joaat("bison"), joaat("kuruma") }
local HOSPITAL <const> = { x = 295.8, y = -1446.9, z = 29.9 }
local CHEATS <const> = {
    "teleport", "speed", "fly", "god", "invisible", "superjump", "noclip", "modifier", "armour", "health", "weapon", "pedmodel",
    "damage", "explosion", "entities", "pedclone", "statebag", "skinsubmit", "money", "spam", "deathwarp",
}
local EXPECTED <const> = {
    teleport = { "teleport" }, speed = { "speed" }, fly = { "fly" }, god = { "godmode" }, invisible = { "invisible" },
    superjump = { "superjump" }, noclip = { "noclip" }, modifier = { "damageModifier" }, armour = { "armour" }, health = { "health" },
    weapon = { "weapon" }, pedmodel = { "pedmodel" }, damage = { "damage" }, explosion = { "explosion", "explosiveMelee" },
    entities = { "entitySpam", "entityLimit" }, pedclone = { "pedClone" }, statebag = { "statebag" }, skinsubmit = { "skinSubmit" },
    deathwarp = { "teleport", "speed" },
}

Sim = { slots = {}, byId = {}, running = true, report = "" }

local stats = {
    connects = 0, refused = 0, loaded = 0, loadTimeouts = 0, sessions = 0, leaves = 0, kicks = 0, newAccounts = 0,
    loadMs = {}, relogChecks = 0, relogMismatches = 0, relogSamples = {},
    activity = {}, flags = { cheaters = {}, legit = {}, legitSamples = {} },
    cheats = {}, peakOnline = 0, onlineSamples = 0, onlineSum = 0,
}

local function bump(group, name, amount)
    group[name] = (group[name] or 0) + (amount or 1)
end

local function act(name, amount)
    bump(stats.activity, name, amount)
end

local function cheat(kind, outcome)
    stats.cheats[kind] = stats.cheats[kind] or {}
    bump(stats.cheats[kind], outcome)
end

local nextId = 0
local itemNames = {}

local function pedOf(id)
    local player = players[id]

    return player and entities[player.ped]
end

local function alive(slot, id)
    return Sim.running and slot.id == id and players[id] ~= nil
end

local function free(slot, id)
    return alive(slot, id) and not slot.dead and not slot.controlled
end

local function pause(slot, id, ms)
    Wait(ms)

    return free(slot, id)
end

local function move(entity, speed, seconds)
    local angle = math.rad(entity.h)

    entity.x = entity.x + math.cos(angle) * speed * seconds
    entity.y = entity.y + math.sin(angle) * speed * seconds
end

local function accountsOf(xPlayer)
    local result = {}

    for i = 1, #xPlayer.accounts do
        result[xPlayer.accounts[i].name] = xPlayer.accounts[i].money
    end

    return result
end

local function inventoryOf(xPlayer)
    local result = {}

    for name, item in pairs(xPlayer.inventory) do
        result[name] = item.count
    end

    return result
end

local function snapshot(slot)
    local xPlayer = ESX.Players[slot.id]

    if not xPlayer or not xPlayer.spawned then
        slot.snapshot = nil
        return
    end

    slot.snapshot = { identifier = xPlayer.identifier, accounts = accountsOf(xPlayer), inventory = inventoryOf(xPlayer), job = xPlayer.job.name, grade = xPlayer.job.grade, at = __now }
end

local function compareSnapshot(slot, data)
    local saved = slot.snapshot
    slot.snapshot = nil

    if not saved then
        return
    end

    stats.relogChecks = stats.relogChecks + 1

    local problems = {}

    for i = 1, #data.accounts do
        local account = data.accounts[i]

        if saved.accounts[account.name] ~= account.money then
            problems[#problems + 1] = ("%s %s -> %s"):format(account.name, tostring(saved.accounts[account.name]), tostring(account.money))
        end
    end

    local loaded = {}

    for i = 1, #data.inventory do
        loaded[data.inventory[i].name] = data.inventory[i].count
    end

    for name, count in pairs(saved.inventory) do
        if loaded[name] ~= count then
            problems[#problems + 1] = ("item %s %s -> %s"):format(name, tostring(count), tostring(loaded[name]))
        end
    end

    for name, count in pairs(loaded) do
        if saved.inventory[name] == nil then
            problems[#problems + 1] = ("item %s appeared with %s"):format(name, tostring(count))
        end
    end

    if data.job.name ~= saved.job or data.job.grade ~= saved.grade then
        problems[#problems + 1] = ("job %s/%s -> %s/%s"):format(saved.job, saved.grade, data.job.name, data.job.grade)
    end

    if #problems > 0 then
        stats.relogMismatches = stats.relogMismatches + 1

        if #stats.relogSamples < 12 then
            stats.relogSamples[#stats.relogSamples + 1] = table.concat(problems, "; ", 1, math.min(#problems, 4))
        end
    end
end

Host.client["esx:skin:session"] = function(target, open)
    local slot = Sim.byId[target]

    if slot then
        slot.skinSession = open == true
    end
end

Host.client["esx:playerLoad"] = function(target, data, isNew, skin)
    local slot = Sim.byId[target]

    if slot then
        data.inventory = ESX.ExpandInventory(data.inventory, ESX.CompactCatalog(ESX.Items))
        slot.loaded = { data = data, isNew = isNew, skin = skin }
    end
end

World.hooks.dropped = function(id)
    local slot = Sim.byId[id]

    Sim.byId[id] = nil

    if slot and slot.id == id then
        if not slot.leaving then
            stats.kicks = stats.kicks + 1
            slot.snapshot = nil
        end

        slot.id = nil
    end
end

AddEventHandler("esx:playerFlagged", function(playerId, reason, detail)
    local slot = Sim.byId[playerId]

    if not slot then
        return
    end

    slot.flagged[reason] = (slot.flagged[reason] or 0) + 1

    if slot.cheat then
        bump(stats.flags.cheaters, reason)
    else
        bump(stats.flags.legit, reason)

        if #stats.flags.legitSamples < 25 then
            stats.flags.legitSamples[#stats.flags.legitSamples + 1] = ("%s (%s) during %s, previous %s"):format(reason, tostring(detail or ""), tostring(slot.activity), tostring(slot.previous))
        end
    end
end)

local function randomSkin(sex)
    local skin = { sex = sex, face_md_weight = rand(0, 100), skin_md_weight = rand(0, 100), hair_1 = rand(0, 60), hair_2 = rand(0, 4), hair_color_1 = rand(0, 40) }

    for _, slotName in ipairs({ "tshirt", "torso", "pants", "shoes", "arms", "mask", "chain", "bags" }) do
        skin[slotName .. "_1"] = rand(0, 200)
        skin[slotName .. "_2"] = rand(0, 8)
    end

    return skin
end

local function connect(slot)
    nextId = nextId + 1

    local id = nextId
    local name = ("Player%d"):format(slot.index)

    World.addPlayer(id, name, slot.account, 0.0, 0.0, 70.0, MALE)
    slot.id, slot.loaded, slot.dead, slot.controlled, slot.leaving, slot.skinSession = id, nil, false, false, false, false
    slot.activity, slot.previous = "connecting", nil
    Sim.byId[id] = slot
    stats.connects = stats.connects + 1

    local answered, refusal = false, nil
    local deferrals = {
        defer = function() end,
        update = function() end,
        presentCard = function() end,
        done = function(reason)
            answered, refusal = true, reason
        end,
    }

    Host.engine("playerConnecting", id, name, function() end, deferrals)

    local waited = 0

    while not answered and waited < 10000 do
        Wait(50)
        waited = waited + 50
    end

    if not answered or refusal then
        stats.refused = stats.refused + 1
        bump(stats.activity, "refused: " .. tostring(refusal or "no answer"):sub(1, 60))
        slot.leaving = true
        World.disconnect(id, "refused")
        return nil
    end

    Host.engine("playerJoining", id, tostring(id + 65535))
    Wait(rand(200, 1500))

    if not players[id] then
        return nil
    end

    local joinedAt = __now

    Host.net(id, "esx:onPlayerJoined")

    while not slot.loaded and players[id] and __now - joinedAt < 30000 do
        Wait(20)
    end

    if not slot.loaded then
        if players[id] then
            stats.loadTimeouts = stats.loadTimeouts + 1
            slot.leaving = true
            World.disconnect(id, "load timeout")
        end

        return nil
    end

    stats.loaded = stats.loaded + 1
    stats.loadMs[#stats.loadMs + 1] = __now - joinedAt

    local loaded = slot.loaded

    if loaded.isNew then
        stats.newAccounts = stats.newAccounts + 1
    end

    compareSnapshot(slot, loaded.data)
    Wait(rand(300, 2000))

    local ped = pedOf(id)

    if not ped then
        return nil
    end

    ped.x, ped.y, ped.z = loaded.data.coords.x + 0.0, loaded.data.coords.y + 0.0, loaded.data.coords.z + 0.0
    ped.h = rand(0, 359) + 0.0
    ped.model = type(loaded.skin) == "table" and loaded.skin.sex == 1 and FEMALE or MALE
    ped.health = 200
    slot.sex = ped.model == FEMALE and 1 or 0
    Host.net(id, "esx:onPlayerSpawn")

    if loaded.isNew then
        local waited = 0

        while players[id] and not slot.skinSession and waited < 10000 do
            Wait(100)
            waited = waited + 100
        end

        Wait(rand(1500, 6000))

        if players[id] and slot.skinSession then
            Host.net(id, "esx:skin:submit", randomSkin(slot.sex))
            Host.net(id, "esx:skin:close")
            act("newCharacterSkin")
        end
    end

    return id
end

local activities = {}

function activities.idle(slot, id)
    local stop = __now + rand(4000, 18000)

    while __now < stop do
        if not pause(slot, id, rand(900, 2200)) then
            return
        end

        if rand() < 0.08 then
            local xPlayer = ESX.Players[id]
            local item = rand() < 0.5 and "bread" or "water"

            if xPlayer and xPlayer.inventory[item] then
                Host.net(id, "esx:useItem", item)
                act("useItem")
            end
        end
    end
end

function activities.walk(slot, id)
    local ped = pedOf(id)
    local stop = __now + rand(8000, 35000)
    local speed = rand() < 0.3 and (5.0 + rand() * 2.3) or (1.2 + rand() * 2.0)
    local last = __now

    ped.h = rand(0, 359) + 0.0

    while __now < stop do
        if not pause(slot, id, rand(800, 1300)) then
            return
        end

        move(ped, speed, (__now - last) / 1000)
        last = __now

        if rand() < 0.15 then
            ped.h = (ped.h + rand(-60, 60)) % 360
        end
    end
end

function activities.drive(slot, id)
    local ped = pedOf(id)
    local player = players[id]
    local vehicleId, vehicle = World.clientCreate(id, 2, CAR_MODELS[rand(#CAR_MODELS)], ped.x + 2.0, ped.y, ped.z)

    if not vehicleId then
        act("vehicleBlocked")
        return pause(slot, id, 1000)
    end

    act("vehicleSpawn")
    player.vehicles[vehicleId] = true
    vehicle.seats = { [-1] = player.ped }
    vehicle.h = rand(0, 359) + 0.0

    if not pause(slot, id, rand(1500, 3000)) then
        return
    end

    ped.vehicle, ped.lastVehicle = vehicleId, vehicleId

    local stop = __now + rand(15000, 80000)
    local speed = 8.0 + rand() * 37.0
    local last = __now

    while __now < stop and entities[vehicleId] do
        if not pause(slot, id, rand(700, 1200)) then
            break
        end

        move(vehicle, speed, (__now - last) / 1000)
        last = __now
        ped.x, ped.y, ped.z = vehicle.x, vehicle.y, vehicle.z

        if rand() < 0.12 then
            vehicle.h = (vehicle.h + rand(-45, 45)) % 360
            speed = 8.0 + rand() * 37.0
        end
    end

    ped = pedOf(id)

    if ped then
        ped.vehicle = 0
    end

    if entities[vehicleId] and (rand() < 0.6 or not ped) then
        if players[id] then
            players[id].vehicles[vehicleId] = nil
        end

        World.removeEntity(vehicleId)
        act("vehicleStore")
    end
end

function activities.farm(slot, id)
    local stop = __now + rand(15000, 50000)

    if #itemNames == 0 then
        return pause(slot, id, 2000)
    end

    while __now < stop do
        if not pause(slot, id, rand(1500, 4000)) then
            return
        end

        local xPlayer = ESX.Players[id]

        if not xPlayer then
            return
        end

        local name = itemNames[rand(#itemNames)]
        local count = rand(1, 3)

        if xPlayer.canCarryItem(name, count) then
            if xPlayer.addInventoryItem(name, count) then
                act("itemAdd")
            end
        else
            local sold = 0

            for itemName, item in pairs(inventoryOf(xPlayer)) do
                if sold >= 6 then
                    break
                end

                if xPlayer.removeInventoryItem(itemName, item) then
                    xPlayer.addMoney(item * rand(5, 40), "sell")
                    sold = sold + 1
                    act("itemSell")
                end
            end
        end
    end
end

function activities.shop(slot, id)
    if not pause(slot, id, rand(1000, 4000)) then
        return
    end

    local xPlayer = ESX.Players[id]

    if not xPlayer then
        return
    end

    local item = rand() < 0.5 and "bread" or "water"
    local count = rand(1, 4)

    if ESX.Items[item] and xPlayer.canCarryItem(item, count) then
        xPlayer.removeMoney(count * 15, "shop")
        xPlayer.addInventoryItem(item, count)
        act("shopBuy")
    end
end

function activities.bank(slot, id)
    if not pause(slot, id, rand(1000, 3000)) then
        return
    end

    local xPlayer = ESX.Players[id]

    if not xPlayer then
        return
    end

    local roll = rand()

    if roll < 0.35 then
        xPlayer.removeAccountMoney("bank", rand(500, 60000), "fine")
        act("bankFine")
    elseif roll < 0.7 then
        local amount = rand(100, 5000)

        if xPlayer.getMoney() >= amount then
            xPlayer.removeMoney(amount, "deposit")
            xPlayer.addAccountMoney("bank", amount, "deposit")
            act("bankDeposit")
        end
    else
        xPlayer.addAccountMoney("bank", rand(200, 3000), "salary")
        act("bankSalary")
    end
end

function activities.skin(slot, id)
    if not Core.OpenSkinSession or not Core.OpenSkinSession(id, { keys = "clothes" }) then
        return pause(slot, id, 1000)
    end

    if not pause(slot, id, rand(3000, 12000)) then
        if players[id] then
            Host.net(id, "esx:skin:close")
        end

        return
    end

    local skin = randomSkin(slot.sex or 0)

    skin.sex = nil
    Host.net(id, "esx:skin:submit", skin)
    Host.net(id, "esx:skin:close")
    act("skinSave")
end

function activities.outfit(slot, id)
    if not pause(slot, id, rand(500, 2000)) then
        return
    end

    Host.net(id, "esx:skin:outfit", { torso_1 = rand(0, 200), torso_2 = rand(0, 5), pants_1 = rand(0, 100), mask_1 = rand(0, 50) })
    act("outfitChange")
end

function activities.callback(slot, id)
    if not pause(slot, id, rand(500, 2500)) then
        return
    end

    slot.request = (slot.request or 0) + 1
    Host.net(id, "esx:triggerServerCallback", rand() < 0.5 and "esx:getPlayerData" or "esx:skin:get", slot.request, "raven_core")
    act("serverCallback")
end

local function pickPartner(slot)
    for _ = 1, 8 do
        local other = Sim.slots[rand(#Sim.slots)]

        if other ~= slot and other.id and not other.cheat and not other.dead and not other.controlled and other.activity ~= "connecting" then
            local ped = pedOf(other.id)
            local xPlayer = ESX.Players[other.id]

            if ped and ped.vehicle == 0 and xPlayer and xPlayer.spawned then
                return other
            end
        end
    end
end

local function total(xPlayer, name)
    local account = xPlayer.getAccount(name)

    return account and account.money or 0
end

function activities.duel(slot, id)
    local other = pickPartner(slot)
    local mine = pedOf(id)

    if not other or mine.vehicle ~= 0 then
        return pause(slot, id, 1500)
    end

    local otherId = other.id
    other.controlled = true

    local function release()
        other.controlled = false
    end

    local spot = { x = 2000.0 + rand(0, 40) * 60.0, y = 3000.0 + rand(0, 40) * 60.0, z = 40.0 }
    local xa, xb = ESX.Players[id], ESX.Players[otherId]

    if not xa or not xb then
        return release()
    end

    xa.setCoords({ x = spot.x, y = spot.y, z = spot.z, heading = 0.0 })
    xb.setCoords({ x = spot.x + 1.5, y = spot.y, z = spot.z, heading = 180.0 })
    act("duelStart")

    Wait(rand(1500, 3000))

    if not alive(slot, id) or not alive(other, otherId) then
        return release()
    end

    if rand() < 0.6 then
        local amount = rand(50, 2000)
        local before = total(xa, "money") + total(xb, "money")

        Host.net(id, "esx:giveInventoryItem", otherId, "item_account", "money", amount)
        act("giveMoney")

        if total(xa, "money") + total(xb, "money") ~= before then
            act("giveMoneyNotConserved")
        end

        for name, count in pairs(inventoryOf(xa)) do
            local had = (xb.inventory[name] and xb.inventory[name].count or 0) + count

            Host.net(id, "esx:giveInventoryItem", otherId, "item_standard", name, 1)
            act("giveItem")

            if (xb.inventory[name] and xb.inventory[name].count or 0) + (xa.inventory[name] and xa.inventory[name].count or 0) ~= had then
                act("giveItemNotConserved")
            end

            break
        end
    end

    local pedA, pedB = pedOf(id), pedOf(otherId)
    local hits = rand(6, 18)

    for i = 1, hits do
        Wait(rand(350, 900))

        if not alive(slot, id) or not alive(other, otherId) then
            return release()
        end

        local attacker, victimPed, victimSlot = id, pedB, other

        if i % 2 == 0 then
            attacker, victimPed, victimSlot = otherId, pedA, slot
        end

        local damage = rand(8, 45)
        local blocked = Host.engine("weaponDamageEvent", "", attacker, {
            damageType = 2, weaponType = UNARMED & 0xFFFFFFFF, overrideDefaultDamage = rand() < 0.5, weaponDamage = damage,
            hitGlobalId = victimPed.id, willKill = victimPed.health <= damage, hitComponent = 0,
        })

        act("hit")

        if not blocked then
            victimPed.health = math.max(0, victimPed.health - damage)

            if victimPed.health <= 100 then
                victimPed.health = 0
                victimSlot.dead = true
                Host.net(victimSlot.id, "esx:onPlayerDeath", { killedByPlayer = true, killerServerId = attacker, deathCause = UNARMED })
                act("death")
                break
            end
        else
            act("hitBlocked")
        end
    end

    release()
end

local function handleDeath(slot, id)
    slot.activity = "dead"
    Wait(rand() < 0.25 and rand(800, 2500) or rand(5000, 14000))

    local ped = pedOf(id)

    if not ped or slot.id ~= id then
        return
    end

    ped.x, ped.y, ped.z = HOSPITAL.x + rand(-4, 4), HOSPITAL.y + rand(-4, 4), HOSPITAL.z
    ped.health = 200
    slot.dead = false
    Host.net(id, "esx:onPlayerSpawn")
    act("respawn")
end

local cheats = {}

function cheats.teleport(slot, id)
    local ped = pedOf(id)

    ped.x, ped.y = ped.x + rand(1500, 4000), ped.y - rand(1500, 4000)
    pause(slot, id, rand(6000, 12000))
end

function cheats.deathwarp(slot, id)
    local ped = pedOf(id)

    ped.health = 0
    Host.net(id, "esx:onPlayerDeath", { killedByPlayer = false, deathCause = 0 })

    if not pause(slot, id, rand(3500, 5000)) then
        return
    end

    ped.health = 200
    ped.x, ped.y = ped.x + rand(1500, 4000), ped.y - rand(1500, 4000)
    Host.net(id, "esx:onPlayerSpawn")

    for _ = 1, 10 do
        if not pause(slot, id, 1000) then
            return
        end

        ped.x, ped.y = ped.x + rand(30, 60), ped.y + rand(30, 60)
    end
end

function cheats.speed(slot, id)
    local ped = pedOf(id)
    local last = __now

    for _ = 1, 20 do
        if not pause(slot, id, 1000) then
            return
        end

        move(ped, 38.0, (__now - last) / 1000)
        last = __now
    end
end

function cheats.fly(slot, id)
    local ped = pedOf(id)
    local last = __now

    for _ = 1, 20 do
        if not pause(slot, id, 1000) then
            return
        end

        ped.z = ped.z + 14.0 * (__now - last) / 1000
        last = __now
    end

    ped.z = 40.0
end

function cheats.god(slot, id)
    players[id].invincible = true
    pause(slot, id, 20000)
end

function cheats.invisible(slot, id)
    pedOf(id).visible = false
    pause(slot, id, 20000)
end

function cheats.superjump(slot, id)
    players[id].superJump = true
    pause(slot, id, 20000)
end

function cheats.noclip(slot, id)
    pedOf(id).noCollision = true
    pause(slot, id, 20000)
end

function cheats.modifier(slot, id)
    players[id].weaponMod = 4.0
    pause(slot, id, 20000)
end

function cheats.armour(slot, id)
    pedOf(id).armour = 200
    pause(slot, id, 10000)
end

function cheats.health(slot, id)
    pedOf(id).health = 600
    pause(slot, id, 10000)
end

function cheats.weapon(slot, id)
    pedOf(id).weapon = joaat("WEAPON_RPG")
    pause(slot, id, 20000)
end

function cheats.pedmodel(slot, id)
    pedOf(id).model = joaat("a_c_chimp")
    pause(slot, id, 20000)
end

function cheats.damage(slot, id)
    local blocked = Host.engine("weaponDamageEvent", "", id, { damageType = 3, weaponType = joaat("WEAPON_PISTOL") & 0xFFFFFFFF, overrideDefaultDamage = true, weaponDamage = 99999, hitGlobalId = 0 })

    cheat("damage", blocked and "blocked" or "passed")
    pause(slot, id, rand(4000, 9000))
end

function cheats.explosion(slot, id)
    local ped = pedOf(id)

    for _ = 1, 25 do
        local blocked = Host.engine("explosionEvent", "", id, { explosionType = 2, damageScale = 1.0, isInvisible = false, ownerNetId = 0, posX = ped.x + 3.0, posY = ped.y, posZ = ped.z })

        cheat("explosion", blocked and "blocked" or "passed")
    end

    pause(slot, id, rand(5000, 10000))
end

function cheats.entities(slot, id)
    local ped = pedOf(id)

    for _ = 1, 80 do
        local created = World.clientCreate(id, 3, joaat("prop_barrier_work05"), ped.x + rand(-5, 5), ped.y + rand(-5, 5), ped.z)

        cheat("entities", created and "created" or "blocked")

        if created then
            players[id].vehicles[created] = true
        end
    end

    pause(slot, id, rand(8000, 15000))
end

function cheats.pedclone(slot, id)
    local ped = pedOf(id)
    local created = World.clientCreate(id, 1, MALE, ped.x + 1.0, ped.y, ped.z)

    cheat("pedclone", created and "created" or "blocked")

    if created then
        players[id].vehicles[created] = true
    end

    pause(slot, id, rand(6000, 12000))
end

function cheats.statebag(slot, id)
    World.clientState(id, "skn", { 1, 2, 3, 4, 5 })
    cheat("statebag", "forged")
    pause(slot, id, rand(6000, 12000))

    if players[id] then
        local value = players[id].stateData.skn

        cheat("statebag", type(value) == "table" and #value == 5 and value[1] == 1 and value[5] == 5 and "stillForged" or "restored")
    end
end

function cheats.skinsubmit(slot, id)
    Host.net(id, "esx:skin:submit", { sex = 1, torso_1 = 999, face_md_weight = 5000, model = "a_c_chimp" })
    cheat("skinsubmit", "sent")
    pause(slot, id, rand(6000, 12000))
end

function cheats.money(slot, id)
    local other = pickPartner(slot)
    local xa = ESX.Players[id]

    if not other or not xa then
        return pause(slot, id, 2000)
    end

    local xb = ESX.Players[other.id]
    local pedA, pedB = pedOf(id), pedOf(other.id)

    pedA.x, pedA.y, pedA.z = pedB.x + 1.0, pedB.y, pedB.z

    local attempts = {
        { "item_account", "money", 10 ^ 12 }, { "item_account", "money", -5000 }, { "item_account", "money", 0 / 0 }, { "item_account", "money", math.huge },
        { "item_account", "money", "1e9" }, { "item_account", "bank", 1000 }, { "item_account", "BANK", 1000 }, { "item_account", "money", 0.0001 },
        { "item_standard", "bread", -5 }, { "item_standard", "bread", 10 ^ 9 }, { "item_standard", "nope_item", 1 }, { "item_weapon", "WEAPON_RPG", 1 },
    }

    for i = 1, #attempts do
        local attempt = attempts[i]
        local before = total(xa, "money") + total(xb, "money") + total(xa, "bank") + total(xb, "bank")
        local mine = total(xa, "money") + total(xa, "bank")

        Host.net(id, "esx:giveInventoryItem", other.id, attempt[1], attempt[2], attempt[3])
        Host.net(id, "esx:removeInventoryItem", attempt[1], attempt[2], attempt[3])

        local after = total(xa, "money") + total(xb, "money") + total(xa, "bank") + total(xb, "bank")

        if after > before or total(xa, "money") + total(xa, "bank") > mine then
            cheat("money", "CREATED " .. attempt[1] .. " " .. tostring(attempt[3]))
        elseif after ~= before then
            cheat("money", "changed")
        else
            cheat("money", "refused")
        end

        Wait(400)

        if not alive(slot, id) or not alive(other, other.id) then
            return
        end
    end

    pause(slot, id, rand(5000, 10000))
end

function cheats.spam(slot, id)
    for _ = 1, 150 do
        Host.net(id, "esx:useItem", "bread")
        Host.net(id, "esx:triggerServerCallback", "nope:callback", 1, "raven_core")
        Host.net(id, "esx:updateWeaponAmmo", "WEAPON_PISTOL", 999999)
    end

    Host.net(id, "esx:onPlayerJoined")
    Host.net(id, "esx:playerLoaded", id, {}, true)
    Host.net(id, "esx:onPlayerDropped", id, "fake")
    Host.net(id, "esx_multicharacter:setupCharacter", { action = "create", firstname = "x", lastname = "y" })
    Host.net(id, "esx:status:legacy", "set", "hunger", 1000000)
    cheat("spam", "burst")
    pause(slot, id, rand(5000, 10000))
end

local BOXES <const> = { box_pain = "med_pain", box_armor = "gear_armor", box_aed = "med_aed" }
local FIGHT <const> = { med_pain = true, gear_armor = true, med_aed = true }

RegisterNetEvent("useitems:removeInventory", function(items, amount)
    local player = ESX.GetPlayerFromId(source)

    if player then
        player.removeInventoryItem(items, amount)
    end
end)

RegisterNetEvent("useitems:addInventory", function(items)
    local xPlayer = ESX.GetPlayerFromId(source)

    if BOXES[items] and xPlayer then
        xPlayer.addInventoryItem(BOXES[items], 20)
    end
end)

local function countOf(xPlayer, name)
    local item = xPlayer.inventory[name]

    return item and item.count or 0
end

local function restock(slot, id, xPlayer, name)
    local box = name == "med_pain" and "box_pain" or "box_armor"

    if countOf(xPlayer, box) < 1 then
        xPlayer.addInventoryItem(box, 10)
        act("fightBuyBoxes")
    end

    Host.net(id, "useitems:removeInventory", box, 1)
    Host.net(id, "useitems:addInventory", box)
    act("fightOpenBox")
end

function activities.fight(slot, id)
    local xPlayer = ESX.Players[id]
    local ped = pedOf(id)

    if not xPlayer or not ped or ped.vehicle ~= 0 then
        return pause(slot, id, 1000)
    end

    local pair = (slot.index + 1) // 2
    local spot = { x = -3000.0 + (pair % 60) * 45.0, y = -3000.0 + (pair // 60) * 45.0, z = 30.0 }
    local partnerSlot = Sim.slots[slot.index % 2 == 1 and slot.index + 1 or slot.index - 1]

    xPlayer.setCoords({ x = spot.x + (slot.index % 2) * 1.5, y = spot.y, z = spot.z, heading = 0.0 })
    slot.fighting = true

    local stop = __now + rand(40000, 120000)
    local nextGift = __now + rand(6000, 12000)
    local nextFood = __now + rand(8000, 20000)

    while __now < stop do
        if not pause(slot, id, 500) then
            break
        end

        xPlayer = ESX.Players[id]
        ped = pedOf(id)

        if not xPlayer or not ped then
            break
        end

        for _ = 1, rand(3, 4) do
            local name = rand() < 0.6 and "med_pain" or "gear_armor"

            if countOf(xPlayer, name) < 1 then
                restock(slot, id, xPlayer, name)
            end

            Host.net(id, "useitems:removeInventory", name, 1)
            act("fightItemUse")

            if name == "med_pain" then
                ped.health = math.min(200, ped.health + 20)
            else
                ped.armour = 100
            end
        end

        local partnerId = partnerSlot and partnerSlot.id
        local partnerPed = partnerId and partnerSlot.fighting and not partnerSlot.dead and pedOf(partnerId)

        if partnerPed then
            local damage = rand(10, 35)
            local blocked = Host.engine("weaponDamageEvent", "", id, {
                damageType = 3, weaponType = joaat("WEAPON_PISTOL") & 0xFFFFFFFF, overrideDefaultDamage = false, weaponDamage = damage,
                hitGlobalId = partnerPed.id, willKill = partnerPed.health - damage <= 100, hitComponent = 0,
            })

            act(blocked and "hitBlocked" or "hit")

            if not blocked then
                if partnerPed.armour > 0 then
                    partnerPed.armour = math.max(0, partnerPed.armour - damage)
                else
                    partnerPed.health = math.max(0, partnerPed.health - damage)
                end

                if partnerPed.health <= 100 then
                    partnerPed.health = 0
                    partnerSlot.dead = true
                    Host.net(partnerId, "esx:onPlayerDeath", { killedByPlayer = true, killerServerId = id, deathCause = joaat("WEAPON_PISTOL") })
                    act("death")
                end
            end

            if __now >= nextGift then
                nextGift = __now + rand(6000, 12000)
                Host.net(id, "esx:giveInventoryItem", partnerId, "item_standard", "med_pain", rand(2, 6))
                act("giveItem")
            end
        end

        if __now >= nextFood then
            nextFood = __now + rand(8000, 20000)

            local food = rand() < 0.5 and "bread" or "water"

            if countOf(xPlayer, food) > 0 then
                Host.net(id, "esx:useItem", food)
                act("useItem")
            end
        end
    end

    slot.fighting = false
end

function activities.stash(slot, id)
    local xPlayer = ESX.Players[id]

    if not xPlayer or not pause(slot, id, rand(1500, 4000)) then
        return
    end

    local stored = {}

    for name, count in pairs(inventoryOf(xPlayer)) do
        if #stored >= 3 then
            break
        end

        local amount = rand(1, count)

        if xPlayer.removeInventoryItem(name, amount) then
            stored[#stored + 1] = { name, amount }
            act("stashDeposit")
        end
    end

    if not pause(slot, id, rand(5000, 20000)) then
        return
    end

    xPlayer = ESX.Players[id]

    for i = 1, #stored do
        if xPlayer and xPlayer.canCarryItem(stored[i][1], stored[i][2]) and xPlayer.addInventoryItem(stored[i][1], stored[i][2]) then
            act("stashWithdraw")
        end
    end
end

local weighted = {}

for name, weight in pairs({ idle = 20, walk = 14, drive = 18, farm = 18, shop = 6, bank = 5, skin = 4, duel = 6, callback = 3, outfit = 2, stash = 6 }) do
    for _ = 1, weight do
        weighted[#weighted + 1] = name
    end
end

local function session(slot, id)
    local stop = __now + floor(options.session * 1000 * (0.3 + rand() * 1.4))

    stats.sessions = stats.sessions + 1

    while alive(slot, id) and __now < stop do
        if slot.dead then
            handleDeath(slot, id)
        elseif slot.controlled then
            slot.activity = "controlled"
            Wait(400)
        else
            local xPlayer = ESX.Players[id]

            if not xPlayer then
                break
            end

            local name

            if slot.cheat and rand() < 0.6 then
                name = "cheat:" .. slot.cheat
                slot.previous, slot.activity = slot.activity, name
                cheats[slot.cheat](slot, id)
            elseif slot.fighter and rand() < 0.85 then
                name = "fight"
                slot.previous, slot.activity = slot.activity, name
                activities.fight(slot, id)
            else
                name = weighted[rand(#weighted)]
                slot.previous, slot.activity = slot.activity, name
                activities[name](slot, id)
            end

            act(name)
        end
    end
end

local function life(slot)
    Wait(floor(rand() * options.ramp * 1000))

    while Sim.running do
        local id = connect(slot)

        if id then
            session(slot, id)

            if players[id] and Sim.running then
                snapshot(slot)
                slot.leaving = true
                stats.leaves = stats.leaves + 1
                World.disconnect(id, "Exiting")
            end
        end

        if not Sim.running then
            break
        end

        Wait(rand(4000, 15000))
    end
end

local function percentile(list, p)
    if #list == 0 then
        return 0
    end

    table.sort(list)

    return list[math.min(#list, floor(#list * p / 100) + 1)]
end

local function sortedPairs(source, limit, format)
    local list = {}

    for key, value in pairs(source) do
        list[#list + 1] = format(key, value)
    end

    table.sort(list, function(a, b)
        return a.sort > b.sort
    end)

    for i = #list, (limit or #list) + 1, -1 do
        list[i] = nil
    end

    for i = 1, #list do
        list[i].sort = nil
    end

    return list
end

local function verifyDatabase()
    local checked, mismatched, samples = 0, 0, {}
    local batch, lookup = {}, {}

    local function flush()
        if #batch == 0 then
            return
        end

        local rows = MySQL.query.await("SELECT identifier, accounts, inventory, job, job_grade FROM users WHERE identifier IN (?)", { batch })

        for i = 1, #rows do
            local row = rows[i]
            local xPlayer = lookup[row.identifier]
            local accounts = json.decode(row.accounts or "{}")
            local inventory = json.decode(row.inventory or "{}")
            local problem

            for name, money in pairs(accountsOf(xPlayer)) do
                if accounts[name] ~= money then
                    problem = ("%s db %s memory %s"):format(name, tostring(accounts[name]), tostring(money))
                end
            end

            local memory = inventoryOf(xPlayer)

            for name, count in pairs(memory) do
                if inventory[name] ~= count then
                    problem = ("item %s db %s memory %s"):format(name, tostring(inventory[name]), tostring(count))
                end
            end

            for name, count in pairs(inventory) do
                if memory[name] == nil then
                    problem = ("item %s only in db (%s)"):format(name, tostring(count))
                end
            end

            if row.job ~= xPlayer.job.name or row.job_grade ~= xPlayer.job.grade then
                problem = ("job db %s/%s memory %s/%s"):format(row.job, row.job_grade, xPlayer.job.name, xPlayer.job.grade)
            end

            checked = checked + 1

            if problem then
                mismatched = mismatched + 1

                if #samples < 10 then
                    samples[#samples + 1] = problem
                end
            end
        end

        batch, lookup = {}, {}
    end

    local wanted = 0

    for _, xPlayer in pairs(ESX.Players) do
        if xPlayer.spawned and not xPlayer.dropping and wanted < 600 then
            wanted = wanted + 1
            batch[#batch + 1] = xPlayer.identifier
            lookup[xPlayer.identifier] = xPlayer

            if #batch >= 100 then
                flush()
            end
        end
    end

    flush()

    return { rowsChecked = checked, rowsDifferent = mismatched, samples = samples }
end

local function buildReport(finalSaveMs, integrity)
    local detection = {}

    for i = 1, #Sim.slots do
        local slot = Sim.slots[i]

        if slot.cheat then
            local entry = detection[slot.cheat] or { cheaters = 0, flagged = 0, expects = EXPECTED[slot.cheat] and table.concat(EXPECTED[slot.cheat], "/") or "no flag by design" }
            detection[slot.cheat] = entry
            entry.cheaters = entry.cheaters + 1

            for _, reason in ipairs(EXPECTED[slot.cheat] or {}) do
                if slot.everFlagged[reason] then
                    entry.flagged = entry.flagged + 1
                    break
                end
            end
        end
    end

    local totalBytes, totalMessages = 0, 0
    local outgoing = sortedPairs(Host.out.bytes, 40, function(name, bytes)
        totalBytes = totalBytes + bytes
        totalMessages = totalMessages + (Host.out.messages[name] or 0)

        return { sort = bytes, event = name, calls = Host.out.count[name], messages = Host.out.messages[name], kb = floor(bytes / 102.4) / 10, avg_bytes = floor(bytes / math.max(1, Host.out.messages[name])) }
    end)

    local seconds = __now / 1000
    local average = stats.onlineSamples > 0 and stats.onlineSum / stats.onlineSamples or 0

    integrity.finalSaveMs = finalSaveMs
    integrity.relogChecks = stats.relogChecks
    integrity.relogMismatches = stats.relogMismatches
    integrity.relogSamples = stats.relogSamples

    return {
        population = {
            slots = #Sim.slots, peakOnline = stats.peakOnline, averageOnline = floor(average), connects = stats.connects, refused = stats.refused,
            loaded = stats.loaded, loadTimeouts = stats.loadTimeouts, leaves = stats.leaves, kickedByServer = stats.kicks, newAccounts = stats.newAccounts,
            load_p50_ms = percentile(stats.loadMs, 50), load_p95_ms = percentile(stats.loadMs, 95), load_p99_ms = percentile(stats.loadMs, 99), load_max_ms = percentile(stats.loadMs, 100),
        },
        activity = stats.activity,
        outgoing = outgoing,
        network = {
            totalMb = floor(totalBytes / 104857.6) / 10, messages = totalMessages,
            bytesPerPlayerPerSecond = average > 0 and floor(totalBytes / average / seconds) or 0,
            messagesPerPlayerPerMinute = average > 0 and floor(totalMessages / average / seconds * 600) / 10 or 0,
        },
        stateBags = Host.state,
        flags = { cheaters = stats.flags.cheaters, legit = stats.flags.legit, legitSamples = stats.flags.legitSamples },
        cheats = { detection = detection, outcomes = stats.cheats },
        integrity = integrity,
        counters = Host.counters,
        profile = Host.profile(),
        samples = Host.samples(),
        prints = sortedPairs(Host.prints, 40, function(_, entry)
            return { sort = entry.count, count = entry.count, line = entry.sample:sub(1, 150) }
        end),
        errorTotal = Host.errorTotal,
        errors = sortedPairs(Host.errors, 30, function(_, entry)
            return { sort = entry.count, count = entry.count, message = entry.sample:sub(1, 300), trace = entry.trace:sub(1, 700) }
        end),
    }
end

function __sim_poll()
    return Sim.report
end

function __sim_memory()
    return collectgarbage("count")
end

CreateThread(function()
    while not Core.DatabaseConnected do
        Wait(100)
    end

    local count = 0

    for _ in pairs(ESX.Items) do
        count = count + 1
    end

    if count < 5 then
        local rows = { { "bread", "Bread", 1 }, { "water", "Water", 1 } }

        for i = 1, 40 do
            rows[#rows + 1] = { ("farm_%02d"):format(i), ("Farm item %d"):format(i), 1 + i % 3 }
        end

        for i = 1, #rows do
            MySQL.insert.await("INSERT IGNORE INTO items (name, label, weight) VALUES (?, ?, ?)", rows[i])
        end

        ESX.RefreshItems()
        ESX.CreateJob("police", "Police", { { grade = 0, name = "recruit", label = "Recruit", salary = 300 }, { grade = 1, name = "officer", label = "Officer", salary = 500 } })
    end

    if (options.fighters or 0) > 0 and not (ESX.Items.box_pain and ESX.Items.med_pain) then
        for _, row in ipairs({ { "med_pain", "Painkiller" }, { "gear_armor", "Armor Plate" }, { "med_aed", "AED" }, { "box_pain", "Painkiller Box" }, { "box_armor", "Armor Box" }, { "box_aed", "AED Box" } }) do
            MySQL.insert.await("INSERT IGNORE INTO items (name, label, weight) VALUES (?, ?, 0)", row)
        end

        ESX.RefreshItems()
    end

    for name in pairs(ESX.Items) do
        if not FIGHT[name] and not name:find("^box_") then
            itemNames[#itemNames + 1] = name
        end
    end

    table.sort(itemNames)
    __stdout(("core ready at %d ms: %d items, %d jobs"):format(__now, #itemNames, (function()
        local jobs = 0

        for _ in pairs(ESX.Jobs) do
            jobs = jobs + 1
        end

        return jobs
    end)()))

    local cheaterCount = floor(options.players * options.cheaters / 100)
    local freshCount = floor(options.players * options.fresh / 100)

    for i = 1, options.players do
        local slot = { index = i, flagged = {}, everFlagged = {} }

        if i <= cheaterCount then
            slot.cheat = CHEATS[(i - 1) % #CHEATS + 1]
        end

        local fighterStart = cheaterCount + 1 + (cheaterCount % 2)

        if i >= fighterStart and i < fighterStart + floor(options.players * (options.fighters or 0) / 100) then
            slot.fighter = true
        end

        if i > options.players - freshCount then
            slot.account = __license(10000000 + options.seed * 100000 + i + os.time() % 100000 * 1000)
        else
            slot.account = __license((i * 7 + options.seed * 1009) % options.accounts)
        end

        setmetatable(slot.flagged, { __newindex = function(self, key, value)
            rawset(self, key, value)
            slot.everFlagged[key] = true
        end })

        Sim.slots[i] = slot
        CreateThread(function()
            life(slot)
        end)
    end

    local started = __now
    local nextLog = 0
    local runFor = (options.crash or 0) > 0 and options.crash or options.duration

    while __now - started < runFor * 1000 do
        Wait(1000)

        local online = 0

        for _, xPlayer in pairs(ESX.Players) do
            if xPlayer.spawned then
                online = online + 1
            end
        end

        stats.peakOnline = math.max(stats.peakOnline, online)

        if __now - started > options.ramp * 1000 + 15000 then
            stats.onlineSamples = stats.onlineSamples + 1
            stats.onlineSum = stats.onlineSum + online
        end

        if __now >= nextLog then
            nextLog = __now + 15000
            __stdout(("t=%3ds online=%d connected=%d loads=%d leaves=%d kicks=%d errors=%d lua=%.0f MB timers=%d"):format(
                (__now - started) // 1000, online, World.playerCount, stats.loaded, stats.leaves, stats.kicks, Host.errorTotal, collectgarbage("count") / 1024, Host.pending()))
        end
    end

    if (options.crash or 0) > 0 then
        Sim.running = false

        local cutAt = __now
        local list, online = {}, {}

        for _, xPlayer in pairs(ESX.Players) do
            local id = xPlayer.identifier

            online[id] = true
            list[#list + 1] = {
                identifier = id, accounts = accountsOf(xPlayer), inventory = inventoryOf(xPlayer),
                job = xPlayer.job.name, grade = xPlayer.job.grade, dirtySince = Core.GetUnsavedSince(xPlayer.source), online = true,
            }
        end

        for i = 1, #Sim.slots do
            local saved = Sim.slots[i].snapshot

            if saved and saved.identifier and not online[saved.identifier] and cutAt - saved.at < 60000 then
                online[saved.identifier] = true
                list[#list + 1] = {
                    identifier = saved.identifier, accounts = saved.accounts, inventory = saved.inventory,
                    job = saved.job, grade = saved.grade, dirtySince = saved.at, online = false,
                }
            end
        end

        __sql_cut()
        __sql_verify(json.encode(list), cutAt)

        while __sql_verify_result() == "" do
            Wait(100)
        end

        local report = buildReport(0, { pendingQuickSaves = Core.GetPendingSaves and Core.GetPendingSaves() or 0 })

        report.powerCut = json.decode(__sql_verify_result())
        report.powerCut.cutAtSecond = (cutAt - started) // 1000
        report.powerCut.quickSave = Config.Database and Config.Database.QuickSave and Config.Database.QuickSave.Enabled or false
        report.powerCut.saveIntervalMinutes = Config.SaveInterval
        Sim.report = json.encode(report)

        return
    end

    Sim.running = false
    Wait(3000)

    local waitStarted = __now
    local saveStarted = __now
    local saved = false

    while not saved and __now - waitStarted < 180000 do
        local answered, result = false, false

        saveStarted = __now
        Core.SavePlayers(function(success)
            answered, result = true, success
        end, true)

        while not answered and __now - waitStarted < 180000 do
            Wait(50)
        end

        if result then
            saved = true
        else
            Wait(250)
        end
    end

    local finalSaveMs = __now - saveStarted
    local integrity = verifyDatabase()

    integrity.waitedForRunningSaveMs = saveStarted - waitStarted
    collectgarbage("collect")
    collectgarbage("collect")
    integrity.retainedLuaMb = math.floor(collectgarbage("count") / 102.4) / 10
    integrity.playersInMemory = World.playerCount

    integrity.finalSaveCompleted = saved
    Sim.report = json.encode(buildReport(finalSaveMs, integrity))
end)
