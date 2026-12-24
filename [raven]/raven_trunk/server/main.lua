local Rules = TrunkRules
local Access = Config.Access
local Cap = Config.Capacity

local store = RavenStorage.new({
    table = "raven_trunk",
    key = "plate",
    keySize = 12,
    event = "raven_trunk:update",
    flushInterval = Config.FlushInterval,
    idle = Config.IdleUnload,
    adapter = {
        db = {
            ready = Config.DatabaseReady,
            prepare = Config.DatabaseCreate,
            fetch = function(_, _, id)
                return Config.DatabaseLoad(id)
            end,
            fetchMany = function(_, _, ids)
                return Config.DatabaseLoadMany(ids)
            end,
            save = function(_, _, rows)
                return Config.DatabaseSave(rows)
            end,
            delete = function(_, _, ids)
                return Config.DatabaseDelete(ids)
            end,
            find = function(_, _, column, name, after, limit)
                return Config.DatabaseFind(column, name, after, limit)
            end,
            rename = function(_, _, old, new)
                return Config.DatabaseRename(old, new)
            end,
        },
    },
    dropEmpty = true,
})

local baseRules = RavenStorage.rules(Config.Rules)
local sessions = {}
local users = {}
local links = {}
local owners = {}

local caps = Rules.caps(Cap, joaat)
local slotCaps = Rules.slotCaps(Cap.slots, joaat)
local normalize = Rules.plate
--@ Only with texts for them, a locale file from before 1.11.0 has none
local exact = Config.Locale.storage_slots ~= nil and Config.Locale.player_limit ~= nil

local function capacityOf(plate, model, vtype)
    return Rules.capacityOf(caps, plate, model, vtype)
end

local specials = Rules.specials(Config.SpecialRules, joaat)
local specialRules = {}
for i in ipairs(specials) do
    specialRules[i] = RavenStorage.rules(Config.SpecialRules[i].rules)
end

--@ special is the place in Config.SpecialRules the client needs to show the same rules
local function rulesWith(capacity, plate, model, vtype)
    local special = Rules.specialOf(specials, plate, model, vtype)
    --@ 0 is no limit for the storage library
    return setmetatable({ capacity = capacity ~= Rules.ENDLESS and capacity or 0, mode = Cap.mode, slots = Rules.slotsOf(slotCaps, plate, model, vtype), exact = exact, special = special }, { __index = special and specialRules[special] or baseRules })
end

local function stateOf(entity)
    return {
        engine = function()
            return GetVehicleEngineHealth(entity)
        end,
        occupied = function()
            for seat = -1, 14 do
                if GetPedInVehicleSeat(entity, seat) ~= 0 then
                    return true
                end
            end
            return false
        end,
        speed = function()
            return GetEntitySpeed(entity)
        end,
    }
end

local function ownerOf(plate)
    local now = GetGameTimer()
    local hit = owners[plate]
    if hit and now - hit.at < Config.OwnerCache then
        return hit.owner or nil
    end
    local ok, owner = pcall(Config.Hooks.GetOwner, plate)
    owner = ok and owner or nil
    owners[plate] = { owner = owner or false, at = now }
    return owner
end

local function notify(playerId, key, ...)
    Config.FrameworkNotify(playerId, key, "error", ...)
end

---@param actor number|nil who did it
---@param target string|nil the owner of the car when it is someone else's
local function log(title, message, actor, plate, target)
    if not Config.Logs or Config.Logs[title] ~= false then
        RavenStorage.log(Config.LogName, title, message, actor, { refs = plate and { "raven_trunk:" .. plate } or nil, target = target })
    end
end

local function hostOf(player, owner)
    return owner and owner ~= player.identifier and owner or nil
end

local function locked(entity)
    return GetVehicleDoorLockStatus(entity) >= 2
end

local function accessVia(player, entity, plate)
    local owner = ownerOf(plate)
    local via = Rules.via(Access, player, owner, function()
        return locked(entity)
    end)
    return via, owner
end

local function stillAllowed(player, s)
    return Rules.still(Access, player, s.via, function()
        return locked(s.entity)
    end)
end

local function nearEnough(playerId, s)
    local ped = GetPlayerPed(playerId)
    if ped == 0 then
        return false, "too_far"
    end
    if s.entity then
        if not DoesEntityExist(s.entity) then
            return false, "gone"
        end
        return #(GetEntityCoords(ped) - GetEntityCoords(s.entity)) <= Config.ServerDistance, "too_far"
    end
    if s.coords then
        return #(GetEntityCoords(ped) - s.coords) <= s.radius, "too_far"
    end
    return true
end

local function countText(s)
    return store:capacityText(s.plate, s.rules)
end

local function refresh(plate)
    for _, s in pairs(sessions) do
        if s.plate == plate then
            return store:broadcast(plate, countText(s))
        end
    end
end

local function release(playerId, s)
    sessions[playerId] = nil
    if users[s.plate] == playerId then
        users[s.plate] = nil
    end
    store:unwatch(s.plate, playerId)
    RavenHooks.run("OnClosed", playerId, s.plate, s.owner, s.via)
end

local function close(playerId, reason)
    local s = sessions[playerId]
    if not s then
        return
    end
    release(playerId, s)
    TriggerClientEvent("raven_trunk:closed", playerId, reason and Config.FrameworkMessage(reason, "error") or nil)
end

local function begin(playerId, player, s)
    if Config.OneUser and users[s.plate] and users[s.plate] ~= playerId then
        notify(playerId, "busy")
        return false
    end
    local allowed, why = RavenHooks.allow("CanOpen", playerId, s.plate, s.owner, s.via)
    if not allowed then
        notify(playerId, why or "no_access")
        return false
    end
    if not store:load(s.plate) then
        notify(playerId, "unavailable")
        return false
    end
    if s.via ~= "remote" and ownerOf(s.plate) ~= s.owner then
        notify(playerId, "no_access")
        return false
    end
    --@ The hook or the database may have taken a while
    if sessions[playerId] then
        return false
    end
    if Config.OneUser and users[s.plate] and users[s.plate] ~= playerId then
        notify(playerId, "busy")
        return false
    end

    sessions[playerId] = s
    users[s.plate] = playerId
    store:watch(s.plate, playerId)

    TriggerClientEvent("raven_trunk:opened", playerId, s.plate, store:compact(s.plate), countText(s), s.netId, s.rules.special, s.rules.slots)
    RavenHooks.run("OnOpened", playerId, s.plate, s.owner, s.via)
    log("Trunk open", ("%s [%d] opened trunk %s (%s)"):format(player.name(), playerId, s.plate, s.via), playerId, s.plate, hostOf(player, s.owner))
    return true
end

RegisterNetEvent("raven_trunk:open", function(netId)
    local playerId = source
    if RavenStorage.limited(playerId, "open", 3, 1000) or math.type(netId) ~= "integer" then
        return
    end

    local player = Config.FrameworkPlayer(playerId)
    if not player then
        return
    end

    close(playerId)

    if not Config.UseWhileDead and Config.FrameworkDead and Config.FrameworkDead(playerId) then
        return
    end

    local entity = NetworkGetEntityFromNetworkId(netId)
    if entity == 0 or not DoesEntityExist(entity) or GetEntityType(entity) ~= 2 then
        return notify(playerId, "no_vehicle")
    end

    local ped = GetPlayerPed(playerId)
    if GetVehiclePedIsIn(ped, false) ~= 0 or GetEntityRoutingBucket(entity) ~= GetPlayerRoutingBucket(playerId) then
        return notify(playerId, "no_vehicle")
    end
    if #(GetEntityCoords(ped) - GetEntityCoords(entity)) > Config.ServerDistance then
        return notify(playerId, "too_far")
    end

    local plate = normalize(GetVehicleNumberPlateText(entity))
    if not plate then
        return notify(playerId, "no_trunk")
    end

    local wrong = Rules.unusable(Config.Vehicle, stateOf(entity))
    if wrong then
        return notify(playerId, wrong)
    end

    local model, vtype = GetEntityModel(entity), GetVehicleType(entity)
    local capacity = capacityOf(plate, model, vtype)
    if not capacity or capacity <= 0 then
        return notify(playerId, "no_trunk")
    end

    local via, owner = accessVia(player, entity, plate)
    if not via then
        return notify(playerId, "no_access")
    end
    if via ~= "owner" and owner and not RavenHooks.allow("IsReal", entity, plate) then
        log("Trunk copy", ("%s [%d] tried to open trunk %s through a vehicle the garage did not spawn"):format(player.name(), playerId, plate), playerId, plate, hostOf(player, owner))
        return notify(playerId, "no_access")
    end

    begin(playerId, player, {
        plate = plate,
        entity = entity,
        netId = netId,
        via = via,
        owner = owner,
        rules = rulesWith(capacity, plate, model, vtype),
    })
end)

RegisterNetEvent("raven_trunk:close", function()
    close(source)
end)

RegisterNetEvent("raven_trunk:action", function(act, kind, name, amount)
    local playerId = source
    local s = sessions[playerId]
    if not s or RavenStorage.limited(playerId, "action", 6, 150) then
        return
    end

    local player = Config.FrameworkPlayer(playerId, RavenStorage.MOVE_FIELDS)
    if not player then
        return close(playerId)
    end

    local near, why = nearEnough(playerId, s)
    if not near then
        return close(playerId, why)
    end
    if not stillAllowed(player, s) then
        return close(playerId, "no_access")
    end

    local allowed, refusal = RavenHooks.allow("WillMove", playerId, s.plate, act, kind, name, amount, s.owner)
    if not allowed then
        if refusal then
            notify(playerId, refusal)
        end
        return
    end
    --@ The hook may have waited, and the trunk may have closed meanwhile
    if sessions[playerId] ~= s then
        return
    end
    local ok, err, moved = store:move(player.raw, s.plate, act, kind, name, amount, s.rules, "Trunk " .. s.plate)
    if not ok then
        if err then
            notify(playerId, err, name)
        end
        return
    end

    RavenHooks.run("OnMove", playerId, s.plate, act, kind, name, moved, s.owner)
    store:broadcast(s.plate, countText(s))
    TriggerEvent("raven_trunk:moved", playerId, s.plate, act, kind, name, moved)

    log("Trunk " .. act, ("%s [%d] %s %s x%s %s trunk %s"):format(
        player.name(), playerId, act == "put" and "put" or "took", name, tostring(moved),
        act == "put" and "into" or "from", s.plate), playerId, s.plate, hostOf(player, s.owner))
end)

AddEventHandler("playerDropped", function()
    local playerId = source
    local s = sessions[playerId]
    if s then
        release(playerId, s)
    end
    links[playerId] = nil
end)

RegisterNetEvent(Config.EventRoute.playerDeath, function()
    if not Config.UseWhileDead then
        close(source)
    end
end)

AddEventHandler(Config.EventRoute.playerLogout, function(playerId)
    playerId = tonumber(playerId)
    if playerId then
        close(playerId)
        links[playerId] = nil
    end
end)

local CHECK_FIELDS <const> = { "job", "isAdmin" }

local function recheck(playerId)
    local s = sessions[playerId]
    if not s then
        return
    end
    local player = Config.FrameworkPlayer(playerId, CHECK_FIELDS)
    if not player then
        return close(playerId)
    end
    local near, why = nearEnough(playerId, s)
    if not near then
        return close(playerId, why)
    end
    if not stillAllowed(player, s) then
        return close(playerId, "no_access")
    end
    if not RavenHooks.allow("CanOpen", playerId, s.plate, s.owner, s.via) then
        close(playerId, "no_access")
    end
end

AddEventHandler(Config.EventRoute.setJob, recheck)
AddEventHandler(Config.EventRoute.setGroup, recheck)

CreateThread(function()
    while true do
        Wait(1000)
        local ids = {}
        for playerId in pairs(sessions) do
            ids[#ids + 1] = playerId
        end
        for i = 1, #ids do
            recheck(ids[i])
        end
        local now = GetGameTimer()
        for plate, hit in pairs(owners) do
            if now - hit.at > Config.OwnerCache then
                owners[plate] = nil
            end
        end
    end
end)

local function storeLinked(playerId, name, count)
    local player = Config.FrameworkPlayer(playerId)
    count = RavenStorage.toAmount(count)
    if not player or not count or not RavenStorage.validName(name) or not RavenStorage.item(name) then
        return 0, 0
    end

    local toTrunk = 0
    local link = links[playerId]
    if link and (link.identifier ~= player.identifier or ownerOf(link.plate) ~= player.identifier) then
        links[playerId], link = nil, nil
    end
    if link and RavenStorage.allowed(link.rules, "items", name) and RavenHooks.allow("CanStore", player.raw, link.plate, name, count) then
        local data = store:load(link.plate)
        if data then
            local free = link.rules.capacity > 0 and link.rules.capacity - store:used(data, Cap.mode) or math.huge
            local per = 1
            if Cap.mode == "weight" then
                per = RavenStorage.item(name).weight or 0
            end
            toTrunk = Rules.room(count, free, per)
            if toTrunk > 0 and not store:fits(link.plate, name, toTrunk, link.rules) then
                toTrunk = toTrunk - 1
                if toTrunk > 0 and not store:fits(link.plate, name, toTrunk, link.rules) then
                    toTrunk = 0
                end
            end
            if toTrunk > 0 then
                store:add(link.plate, "items", name, toTrunk)
                store:broadcast(link.plate, countText(link))
            end
        end
    end

    local given = Rules.fits(count - toTrunk, RavenStorage.item(name), player.freeWeight, function()
        return player.count(name)
    end)
    if given > 0 and not player.give(name, given) then
        given = 0
    end

    if count - toTrunk - given > 0 then
        TriggerEvent("raven_trunk:overflow", playerId, name, count - toTrunk - given)
    end

    return toTrunk, given
end

local function link(playerId, plate, model, vtype)
    playerId, plate = tonumber(playerId), normalize(plate)
    if not playerId or not plate then
        return false
    end
    local player = Config.FrameworkPlayer(playerId)
    local capacity = capacityOf(plate, model, vtype)
    if not player or not capacity or capacity <= 0 then
        return false
    end
    links[playerId] = { plate = plate, identifier = player.identifier, rules = rulesWith(capacity, plate, model, vtype) }
    return true
end

exports("link", link)

exports("unlink", function(playerId)
    links[tonumber(playerId)] = nil
end)

exports("getLink", function(playerId)
    local l = links[tonumber(playerId)]
    return l and l.plate or nil
end)

exports("store", function(playerId, name, count)
    return storeLinked(tonumber(playerId), name, count)
end)

exports("openRemote", function(playerId, plate, opts)
    playerId, plate, opts = tonumber(playerId), normalize(plate), opts or {}
    local player = playerId and Config.FrameworkPlayer(playerId)
    if not player or not plate then
        return false
    end
    close(playerId)
    local capacity = capacityOf(plate, opts.model, opts.type)
    if not capacity or capacity <= 0 then
        notify(playerId, "no_trunk")
        return false
    end
    local rules = rulesWith(capacity, plate, opts.model, opts.type)
    if opts.takeOnly then
        rules = setmetatable({ canPut = false }, { __index = rules })
    end
    return begin(playerId, player, {
        plate = plate,
        via = "remote",
        coords = opts.coords,
        radius = opts.radius or 5.0,
        rules = rules,
        takeOnly = opts.takeOnly == true,
    })
end)

exports("usage", function(list)
    local out, plates, caps, slots = {}, {}, {}, {}
    if type(list) ~= "table" then
        return out
    end
    for _, v in ipairs(list) do
        local plate = type(v) == "table" and normalize(v.plate)
        if plate then
            local capacity = capacityOf(plate, v.model, v.type) or 0
            caps[plate], slots[plate] = capacity, Rules.slotsOf(slotCaps, plate, v.model, v.type)
            if capacity > 0 then
                plates[#plates + 1] = plate
            end
        end
    end
    local loaded = store:loadMany(plates)
    for plate, capacity in pairs(caps) do
        local data = loaded[plate]
        out[plate] = {
            capacity = capacity,
            unlimited = capacity == Rules.ENDLESS or nil,
            used = data and store:used(data, Cap.mode) or 0,
            mode = Cap.mode,
            --@ slots is nil without a limit
            slots = slots[plate],
            slotsUsed = data and store:slotsUsed(data) or 0,
        }
    end
    return out
end)

exports("close", function(playerId)
    close(tonumber(playerId))
end)

exports("getTrunk", function(plate)
    plate = normalize(plate)
    local data = plate and store:load(plate)
    if not data then
        return nil
    end
    return json.decode(json.encode({ items = data.items, accounts = data.accounts, weapons = data.weapons }))
end)

exports("addItem", function(plate, kind, name, amount, extra)
    plate, amount = normalize(plate), RavenStorage.toAmount(amount)
    if not plate or not amount or not RavenStorage.validName(name) or not store:add(plate, kind, name, amount, extra) then
        return false
    end
    refresh(plate)
    return true
end)

exports("removeItem", function(plate, kind, name, amount)
    plate, amount = normalize(plate), RavenStorage.toAmount(amount)
    if not plate or not amount or not RavenStorage.validName(name) or not store:remove(plate, kind, name, amount) then
        return false
    end
    refresh(plate)
    return true
end)

exports("purge", function(kind, name, dry)
    local res = store:purge(kind, name, dry == true, refresh)
    if res and not dry and res.stores > 0 then
        log("Trunk purge", ("%s x%d taken out of %d trunks by %s"):format(tostring(name), res.total, res.stores, GetInvokingResource() or "?"))
    end
    return res
end)

exports("isEmpty", function(plate)
    plate = normalize(plate)
    local data = plate and store:load(plate)
    if not data then
        return nil
    end
    return next(data.items) == nil and next(data.accounts) == nil and next(data.weapons) == nil
end)

local function detach(plate)
    for playerId, s in pairs(sessions) do
        if s.plate == plate then
            close(playerId)
        end
    end
    for playerId, l in pairs(links) do
        if l.plate == plate then
            links[playerId] = nil
        end
    end
end

exports("takeAll", function(plate)
    plate = normalize(plate)
    local data = plate and store:load(plate)
    if not data then
        return nil
    end
    detach(plate)
    local out = json.decode(json.encode({ items = data.items, accounts = data.accounts, weapons = data.weapons }))
    if store:wipe(plate) == false then
        return nil
    end
    return out
end)

exports("wipe", function(plate)
    plate = normalize(plate)
    if not plate then
        return false
    end
    detach(plate)
    return store:wipe(plate) ~= false
end)

exports("movePlate", function(oldPlate, newPlate)
    oldPlate, newPlate = normalize(oldPlate), normalize(newPlate)
    if not oldPlate or not newPlate then
        return false
    end
    owners[oldPlate], owners[newPlate] = nil, nil
    for playerId, s in pairs(sessions) do
        if s.plate == oldPlate or s.plate == newPlate then
            close(playerId)
        end
    end
    for _, l in pairs(links) do
        if l.plate == oldPlate then
            l.plate = newPlate
        end
    end
    return store:rename(oldPlate, newPlate)
end)

exports("forgetOwner", function(plate)
    plate = normalize(plate)
    if not plate then
        return
    end
    owners[plate] = nil
    for playerId, s in pairs(sessions) do
        if s.plate == plate and s.via ~= "admin" then
            close(playerId, "no_access")
        end
    end
    for playerId, l in pairs(links) do
        if l.plate == plate then
            links[playerId] = nil
        end
    end
end)

local function flush()
    return store:flush()
end

exports("flush", flush)
exports("TrunkFlushAllNow", flush)
