MedicTreat = {}

--@ What medics do. Everything is checked when it starts and again when its time is over, and the item is taken in the same moment in
--@ which the patient is helped. The time runs here, the client only shows it and can only end it early

local Treat, Down, Medics, Modes, Cases, Fees = MedicTreat, MedicDown, MedicMedics, MedicModes, MedicCases, MedicFees
local Wire = MedicWire

local features <const>, settings <const> = Medics.book.features, Medics.book.settings
--@ ms the server waits longer than the client shows, and meters nobody can be away by accident
local LAG <const>, FAR <const> = 250, 25
local EXEMPT_MS <const> = 6000

--@ { [medicId] = work } and { [patientId] = medicId }
local works, patients = {}, {}
--@ { [medicId] = os.time } until bodies can be gathered again, and { ["medic patient"] = os.time } of the last revive
local gathered, helped = {}, {}

--@ What each thing needs: from raise = the patient is down, true or false, nil for both
local NEEDS <const> = { revive = true, group = true, heal = false }

local function near(medicId, targetId, meters)
    local distance = Down.gap(medicId, targetId)
    return distance ~= nil and distance <= meters + settings.slack, distance
end

--@ An event can keep the medics away from its players
local function may(targetId)
    local entry = Modes.of(targetId)
    return not entry or entry.mode.treat
end

---@return table|nil player, string|nil why
local function medic(medicId)
    local player = Config.FrameworkPlayer(medicId)
    if not player then
        return nil, "not_now"
    elseif not Medics.is(medicId) then
        if not settings.jobs[player.job or ""] then
            Config.FrameworkFlag(medicId, "asked for something only medics do")
        end
        return nil, "not_medic"
    elseif Down.of(medicId) then
        return nil, "not_now"
    end
    return player
end

--@ Whether a treatment is possible right now
---@return boolean ok, string|nil why
local function possible(player, targetId, rule)
    local medicId, name = player.source, rule.name
    if targetId == medicId then
        return false, "not_self"
    end
    local target = Config.FrameworkPlayer(targetId)
    if not target then
        return false, "nobody"
    end
    local ok, distance = near(medicId, targetId, rule.distance)
    if not ok then
        if distance and distance > rule.distance + settings.slack + FAR then
            Config.FrameworkFlag(medicId, ("tried to treat somebody %d m away"):format(math.floor(distance)))
        end
        return false, "too_far"
    end
    local down = Down.of(targetId)
    if NEEDS[name] == true and not down then
        return false, "not_down"
    elseif NEEDS[name] == false and down then
        return false, "is_down"
    elseif not may(targetId) then
        return false, "in_event"
    elseif patients[targetId] and patients[targetId] ~= medicId then
        return false, "busy"
    elseif name == "heal" then
        local ped = GetPlayerPed(targetId)
        if GetEntityHealth(ped) >= GetEntityMaxHealth(ped) then
            return false, "not_hurt"
        end
    elseif name == "saline" and not Config.FrameworkBelow(targetId, rule.status) then
        return false, "not_needed"
    end
    if rule.item and player.count(rule.item) < rule.count then
        return false, "no_item"
    end
    return true
end

--@ Everybody a group revive reaches, the nearest first, as many as there are items for
local function group(player)
    local rule, list = settings.treatments.group, {}
    for targetId in pairs(Down.all()) do
        if targetId ~= player.source and may(targetId) and (not patients[targetId] or patients[targetId] == player.source) then
            local ok, distance = near(player.source, targetId, rule.distance)
            if ok then
                list[#list + 1] = { id = targetId, distance = distance }
            end
        end
    end
    table.sort(list, function(a, b)
        return a.distance < b.distance
    end)
    local most = math.min(rule.most, #list)
    if rule.item then
        most = math.min(most, player.count(rule.item) // rule.count)
    end
    local out = {}
    for i = 1, most do
        out[i] = list[i].id
    end
    return out, #list
end

local function use(player, rule)
    if rule.item and not player.use(rule.item, rule.count, "treatment") then
        return false, "no_item"
    end
    return true
end

--@ The same patient treated by the same medic shortly after is written down, but not counted for the medic
local function counts(player, patient)
    local key, now = player.identifier .. " " .. patient.identifier, os.time()
    if helped[key] and now - helped[key] < settings.again then
        return false
    end
    if next(helped) and now % 60 == 0 then
        for other, at in pairs(helped) do
            if now - at >= settings.again then
                helped[other] = nil
            end
        end
    end
    helped[key] = now
    return true
end

---@return boolean ok, string|nil why
local function bringBack(player, targetId, rule, how, price)
    local down = Down.of(targetId)
    if not down then
        return false, "not_down"
    end
    local options = { by = player.source, health = rule.health, fee = price.price, price = price.label, least = rule.status, counts = false }
    options.check = function()
        local still, reason = medic(player.source)
        if still then
            still, reason = possible(player, targetId, rule)
        end
        if not still then
            return false, reason
        end
        local taken, missing = use(player, rule)
        if not taken then
            return false, missing
        end
        options.counts = counts(player, down)
        return true
    end
    local ok, why = Down.raise(targetId, how, options)
    if ok then
        Config.FrameworkNotify(targetId, "helped", "success", player.name())
    end
    return ok, why
end

--@ Health or a drip for somebody. The case is written like every other one
local function care(player, targetId, rule)
    local taken, missing = use(player, rule)
    if not taken then
        return false, missing
    end
    local patient, at, now = Config.FrameworkPlayer(targetId), Down.coords(targetId), os.time()
    if rule.name == "heal" then
        TriggerClientEvent("raven_ambulance:heal", targetId, rule.health)
    else
        Config.FrameworkLeast(targetId, rule.status)
    end
    Cases.close(patient.identifier, nil, {
        id = Cases.number(), how = Wire.END[rule.name], patient = patient.identifier, patientName = patient.name(), medic = player.identifier, medicName = player.name(), since = now, ended = now,
        x = at.x, y = at.y, z = at.z, fee = rule.price, step = Fees.first(rule.price), counts = counts(player, patient),
    })
    TriggerEvent("raven_ambulance:treated", player.source, targetId, rule.name)
    RavenHooks.run("Treated", player.source, targetId, rule.name)
    Config.FrameworkLog("Treated", ("%s treated %s"):format(player.name(), patient.name()), player.source, { { name = "Treatment", value = rule.name } }, { patient = patient.identifier })
    Config.FrameworkNotify(targetId, "helped", "success", player.name())
    return true
end

local function finish(work)
    for _, targetId in ipairs(work.targets) do
        if patients[targetId] == work.medicId then
            patients[targetId] = nil
        end
    end
    if works[work.medicId] == work then
        works[work.medicId] = nil
    end
end

function Treat.stop(medicId)
    local work = works[medicId]
    if work then
        finish(work)
        TriggerClientEvent("raven_ambulance:work", medicId, false)
    end
end

local function complete(work)
    local rule, medicId = work.rule, work.medicId
    local player, why = medic(medicId)
    local done, last = 0, why
    if player then
        for _, targetId in ipairs(work.targets) do
            local ok, reason = nil, nil
            if rule.name == "revive" or rule.name == "group" then
                ok, reason = bringBack(player, targetId, rule, rule.name == "group" and "group" or "medic", work.price)
            else
                ok, reason = possible(player, targetId, rule)
                if ok then
                    ok, reason = care(player, targetId, rule)
                end
            end
            done, last = done + (ok and 1 or 0), reason or last
        end
    end
    finish(work)
    if done == 0 then
        Config.FrameworkNotify(medicId, last or "not_now", "error", rule.item)
    elseif rule.name == "group" then
        Config.FrameworkNotify(medicId, "done_group", "success", done)
    else
        Config.FrameworkNotify(medicId, "done_" .. rule.name, "success")
    end
end

--@ Starts a treatment
---@param extra integer|nil the price of a revive, its place in Config.Prices
---@return boolean ok, string|nil why, any value
local function treat(player, name, targetId, extra)
    local medicId, rule = player.source, settings.treatments[name]
    if works[medicId] then
        return false, "busy"
    end
    local price, targets = nil, { targetId }
    if name == "revive" then
        price = settings.prices[math.tointeger(extra) or 0]
        if features.zones and extra == 0 then
            local at = targetId and Down.coords(targetId)
            local zone = at and MedicZones.at(settings.zones, at.x, at.y)
            price = zone and settings.zones[zone] or settings.prices[1]
        elseif not price or features.zones and not price.always then
            Config.FrameworkFlag(medicId, "sent a price that does not exist")
            return false, "not_now"
        end
    elseif name == "group" then
        price = { label = "", price = rule.price }
        local found
        targets, found = group(player)
        if #targets == 0 then
            return false, found > 0 and "no_item" or "nobody", rule.item
        end
    elseif not targetId then
        return false, "nobody"
    end
    if name ~= "group" then
        local ok, why = targetId ~= nil, "nobody"
        if ok then
            ok, why = possible(player, targetId, rule)
        end
        if not ok then
            return false, why, rule.item
        end
    end
    if name == "heal" or name == "saline" then
        local ok, why = RavenHooks.allow("WillTreat", medicId, targetId, name)
        if not ok then
            return false, why or "not_now"
        elseif works[medicId] or patients[targetId] then
            return false, "busy"
        end
    end
    local work = { medicId = medicId, rule = rule, targets = targets, price = price }
    works[medicId] = work
    for _, id in ipairs(targets) do
        patients[id] = medicId
    end
    local ms = math.floor(rule.seconds * 1000)
    TriggerClientEvent("raven_ambulance:work", medicId, Wire.DOES[name], ms, targets[1])
    SetTimeout(ms + LAG, function()
        if works[medicId] == work then
            complete(work)
        end
    end)
    return true
end

local function card(player, targetId)
    if not targetId or not near(player.source, targetId, settings.reach.card) then
        return false, "too_far"
    end
    local target = Config.FrameworkPlayer(targetId)
    if not target or targetId == player.source then
        return false, "nobody"
    end
    local ok, why = RavenHooks.allow("WillTreat", player.source, targetId, "card")
    if not ok then
        return false, why or "not_now"
    end
    TriggerClientEvent("raven_ambulance:card", player.source, Wire.card.pack(target.card()))
    return true
end

local function carry(player, targetId)
    if not Config.Carry.here() then
        return false, "not_now"
    elseif not targetId or targetId == player.source or not Config.FrameworkPlayer(targetId) then
        return false, "nobody"
    elseif not near(player.source, targetId, settings.reach.carry) then
        return false, "too_far"
    elseif not Down.of(targetId) then
        return false, "not_down"
    elseif not may(targetId) then
        return false, "in_event"
    end
    local ok, why = RavenHooks.allow("WillTreat", player.source, targetId, "carry")
    if not ok then
        return false, why or "not_now"
    end
    if not Config.Carry.pick(player.source, targetId, Config.CarryPose) then
        return false, "not_now"
    end
    return true
end

--@ Lays the bodies in rows in front of the medic
local function gather(player, index)
    local rule, medicId, now = settings.gather, player.source, os.time()
    local meters = rule.distances[math.tointeger(index) or 0]
    if not meters then
        Config.FrameworkFlag(medicId, "sent a distance that does not exist")
        return false, "not_now"
    elseif (gathered[medicId] or 0) > now then
        return false, "gather_wait"
    end
    local ok, why = RavenHooks.allow("WillTreat", medicId, nil, "gather")
    if not ok then
        return false, why or "not_now"
    end
    local list = {}
    for targetId in pairs(Down.all()) do
        local reached, distance = near(medicId, targetId, meters)
        if reached and targetId ~= medicId and not Modes.of(targetId) then
            list[#list + 1] = { id = targetId, distance = distance }
        end
    end
    table.sort(list, function(a, b)
        return a.distance < b.distance
    end)
    if #list == 0 then
        return false, "nobody"
    end
    gathered[medicId] = now + rule.cooldown
    local ped = GetPlayerPed(medicId)
    local at, heading = GetEntityCoords(ped), math.rad(GetEntityHeading(ped))
    local fx, fy = -math.sin(heading), math.cos(heading)
    local laid = 0
    for _, entry in ipairs(list) do
        if laid >= rule.most then
            break
        end
        if Down.of(entry.id) and not Config.Carry.carried(entry.id) then
            local side, row = (laid % 5 - 2) * 1.1, 1.8 + laid // 5 * 2.2
            Config.FrameworkExempt(entry.id, EXEMPT_MS)
            TriggerClientEvent("raven_ambulance:lay", entry.id, at.x + fx * row + fy * side, at.y + fy * row - fx * side, at.z)
            laid = laid + 1
        end
    end
    Config.FrameworkNotify(medicId, "done_gather", "success", laid)
    Config.FrameworkLog("Bodies gathered", ("%s laid %d bodies together"):format(player.name(), laid), medicId, nil, { count = laid })
    return true
end

--@ Everything the menu of the medics asks for
---@return boolean ok, string|nil why, any value
function Treat.run(medicId, code, target, extra)
    local name = Wire.DO[math.tointeger(code) or 0]
    if not name then
        Config.FrameworkFlag(medicId, "asked for a treatment that does not exist")
        return false, "not_now"
    end
    local player, why = medic(medicId)
    if not player then
        return false, why
    elseif name ~= "drop" and not features[name] then
        return false, "not_now"
    end
    local targetId = math.tointeger(tonumber(target))
    if settings.treatments[name] then
        return treat(player, name, targetId, extra)
    elseif name == "card" then
        return card(player, targetId)
    elseif name == "carry" then
        return carry(player, targetId)
    elseif name == "drop" then
        return Config.Carry.drop(medicId), "not_now"
    end
    return gather(player, extra)
end

function Treat.leave(playerId)
    if works[playerId] then
        finish(works[playerId])
    end
    gathered[playerId], patients[playerId] = nil, nil
end

--@ A medic who goes down stops working
Down.on("down", function(playerId)
    Treat.stop(playerId)
end)

return Treat
