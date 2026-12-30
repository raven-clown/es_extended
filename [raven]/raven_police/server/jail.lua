PoliceJail = {}

--@ Who is in jail and for how long. Only the server counts: the game of a prisoner is told how much is left and shows it

local Jail, Officers, People, Cuffs, Term, Numbers, Wire, Writer = PoliceJail, PoliceOfficers, PolicePeople, PoliceCuffs, PoliceTerm, PoliceNumbers, PoliceWire, PoliceWriter

local features <const>, settings <const> = Officers.book.features, Officers.book.settings
local rule <const>, places <const> = settings.jail, settings.places
--@ Between two looks at the prisoners, and how long nobody is moved again after they were moved: the server hears of it a little later
local LOOK_MS <const>, MOVED_MS <const> = 1000, 3000
--@ Whoever is let out while they come into the game can still be put where they were by the game itself
local SETTLE_MS <const> = 30000

--@ { [identifier] = row } of everybody with a sentence, and of who was let out while they were away and still has to be brought outside.
--@ row = { identifier, name, place, charges, left, total, seen, since, byName, here, id = player id }
local rows = {}
--@ { [playerId] = row } of who is in the game
local inside = {}
--@ { [playerId] = { place, till, moved } } who was just let out
local leaving = {}
local watching = false
local listeners = {}

---@param run fun()
function Jail.on(run)
    listeners[#listeners + 1] = run
end

local function tell()
    for _, run in ipairs(listeners) do
        run()
    end
end

---@return boolean
function Jail.open()
    return features.jail ~= false and #places > 0
end

--@ A place that is not in the config any more: they are kept in the first one
local function placeOf(row)
    return places[settings.placeOf[row.place]] or places[1]
end

---@return integer seconds, 0 for who is free
function Jail.left(identifier)
    local row = rows[identifier]
    return row and Term.left(row, os.time(), rule.offline) or 0
end

---@return boolean
function Jail.is(playerId)
    return inside[playerId] ~= nil
end

--@ As it is written down. on is false when nobody has to look at it any more
local function sentence(row, on)
    return {
        identifier = row.identifier, inside = on ~= false, name = row.name, place = row.place, charges = table.move(row.charges, 1, #row.charges, 1, {}), left = row.left, total = row.total, seen = row.seen,
        since = row.since, byName = row.byName, rev = Numbers.next(),
    }
end

---@param record table|nil a line for the records that belongs to it
---@param after fun()|nil
local function save(list, record, after)
    Writer.push(function()
        Config.DatabaseRecord(record, list)
    end, after)
end

local function show(playerId)
    local row = inside[playerId]
    TriggerClientEvent("raven_police:jail", playerId, row and Wire.jail.pack({
        place = settings.placeOf[row.place] or row.place, left = Term.left(row, os.time(), rule.offline), total = row.total, charges = PoliceCharges.wire(settings.chargeOf, row.charges),
    }) or false)
end

--@ In the area of their place, and with the others
---@return boolean
local function there(playerId, ped, row)
    return GetPlayerRoutingBucket(playerId) == rule.bucket and Term.inside(placeOf(row), GetEntityCoords(ped))
end

---@param at table { x, y, z, w }
---@param bucket integer
local function move(playerId, at, bucket)
    if GetPlayerRoutingBucket(playerId) ~= bucket then
        --@ A config from before 1.5.1 does not have it
        local change = Config.FrameworkDimension or SetPlayerRoutingBucket
        change(playerId, bucket)
    end
    Config.FrameworkMove(playerId, at)
    TriggerClientEvent("raven_police:moved", playerId, at.x, at.y, at.z, at.w)
end

local function undress(playerId)
    local player = features.jail and features.jail.clothes and Config.FrameworkPlayer(playerId)
    if player then
        pcall(player.dress, nil)
    end
end

--@ Their skin may still be on its way when they come into the game
local function dress(playerId, row)
    if row.dressed or not features.jail.clothes then
        return
    end
    local player = Config.FrameworkPlayer(playerId)
    local clothes = player and rule.clothes[player.card().sex == "f" and "f" or "m"]
    if not clothes then
        row.dressed = player ~= nil
        return
    end
    local ok, done = pcall(player.dress, clothes)
    row.dressed = ok and done == true
end

--@ Writes it down as well, before anybody hears of it: a script may put them into jail again right away
---@param record table|nil a line for the records that belongs to it
local function release(row, how, officer, record)
    local now = os.time()
    Term.mark(row, now, rule.offline)
    row.left = 0
    local playerId = row.id
    if playerId then
        rows[row.identifier], inside[playerId] = nil, nil
        show(playerId)
        undress(playerId)
        local place, ms, ped = placeOf(row), GetGameTimer(), People.ped(playerId)
        leaving[playerId] = { place = place, till = ms + SETTLE_MS, moved = 0 }
        CreateThread(function()
            Config.Escorting.forbid(playerId, false)
        end)
        --@ Somebody who comes back may never have been in there
        if row.here or ped and Term.inside(place, GetEntityCoords(ped)) then
            leaving[playerId].moved = ms
            move(playerId, place.out, 0)
        end
        Config.FrameworkNotify(playerId, "jail_over", "success")
    end
    save({ sentence(row, not playerId) }, record)
    tell()
    --@ Who was let out while they were away only has to be brought outside now
    if not row.told then
        row.told = true
        TriggerEvent("raven_police:released", row.identifier, playerId, how, officer and officer.source or nil)
        RavenHooks.run("Released", row.identifier, playerId, how, officer and officer.source or nil)
    end
end

local function examine(playerId, row, ms)
    if Term.left(row, os.time(), rule.offline) <= 0 then
        release(row, "time")
        return
    end
    local ped = People.ped(playerId)
    if not ped then
        return
    end
    dress(playerId, row)
    if RavenHooks.blocks("IsDead", playerId) then
        row.dead = row.dead or ms
        if features.jail.revive and rule.revive and Config.Medics.here() and ms - row.dead >= rule.revive * 1000 then
            row.dead, row.moved = ms, ms
            CreateThread(function()
                Config.Medics.revive(playerId, placeOf(row).inside)
            end)
        end
        return
    end
    row.dead = nil
    if ms - (row.moved or 0) >= MOVED_MS and not there(playerId, ped, row) then
        row.moved = ms
        move(playerId, placeOf(row).inside, rule.bucket)
    end
end

local function out(playerId, entry, ms)
    if ms >= entry.till then
        leaving[playerId] = nil
        return
    end
    local ped = People.ped(playerId)
    if ped and ms - entry.moved >= MOVED_MS and Term.inside(entry.place, GetEntityCoords(ped)) then
        entry.moved = ms
        move(playerId, entry.place.out, 0)
    end
end

--@ Only while somebody is in jail or was just let out
local function watch()
    if watching then
        return
    end
    watching = true
    CreateThread(function()
        local due = GetGameTimer() + rule.save * 1000
        while next(inside) or next(leaving) do
            Wait(LOOK_MS)
            local ms, list = GetGameTimer(), {}
            for playerId, row in pairs(inside) do
                list[#list + 1] = { playerId, row }
            end
            for _, entry in ipairs(list) do
                if inside[entry[1]] == entry[2] then
                    examine(entry[1], entry[2], ms)
                end
            end
            for playerId, entry in pairs(leaving) do
                out(playerId, entry, ms)
            end
            if ms >= due then
                due = ms + rule.save * 1000
                local all = {}
                for _, row in pairs(inside) do
                    all[#all + 1] = sentence(Term.mark(row, os.time(), rule.offline))
                end
                if #all > 0 then
                    save(all)
                end
            end
        end
        watching = false
    end)
end

--@ They are here and have to stay
---@param back boolean|nil they come back to the game, or only this resource does
local function enter(playerId, row, back)
    row.id, row.here, row.seen, row.moved, row.dead, row.dressed = playerId, true, os.time(), GetGameTimer(), nil, nil
    inside[playerId], leaving[playerId] = row, nil
    Cuffs.free(playerId, nil, "jail")
    CreateThread(function()
        if Config.Escorting.led(playerId) then
            Config.Escorting.stop(playerId)
        end
        if inside[playerId] == row then
            Config.Escorting.forbid(playerId, true)
        end
    end)
    dress(playerId, row)
    local ped = back and People.ped(playerId)
    if not ped or not there(playerId, ped, row) then
        move(playerId, placeOf(row).inside, rule.bucket)
    end
    show(playerId)
    watch()
end

--@ The place for somebody who gets so many minutes: the one that was chosen, the one they are in, or the first one that fits
---@param id string|nil
---@return table|nil
function Jail.placeFor(identifier, minutes, id)
    local left = Jail.left(identifier)
    local row = left > 0 and rows[identifier] or nil
    local total = math.min(rule.most, minutes + math.ceil(left / 60))
    return id and Term.place(places, id, total) or row and Term.place(places, row.place, total) or Term.place(places, nil, total)
end

--@ Puts somebody into jail, or gives them more time when they are there. Does not wait: from here on it counts, and it is written down together
--@ with its record
---@param person table { identifier, name, id = player id or nil }
---@param minutes integer
---@param place table of settings.places
---@param record table gets the minutes that were really added, and the place
---@param after fun()|nil once it is written
---@return integer minutes that were added
function Jail.put(person, minutes, place, record, after)
    local now, row, seconds = os.time(), rows[person.identifier], minutes * 60
    local added = seconds
    if row and Term.left(row, now, rule.offline) > 0 then
        Term.mark(row, now, rule.offline)
        added = Term.add(row, seconds, rule.most * 60)
        PoliceCharges.add(row.charges, record.charges)
        row.byName = record.byName
    else
        row = {
            identifier = person.identifier, name = PoliceBook.line(person.name, 60), charges = PoliceCharges.add({}, record.charges), left = seconds, total = seconds, seen = now, since = now, byName = record.byName,
        }
        rows[person.identifier] = row
    end
    local same = row.place == place.id
    row.place = place.id
    record.minutes, record.place = math.ceil(added / 60), place.id
    if not person.id then
        row.here = false
    elseif inside[person.id] == row and same then
        show(person.id)
    else
        enter(person.id, row)
    end
    save({ sentence(row) }, record, after)
    tell()
    return record.minutes
end

--@ Less time, or none at all. Who is away is brought outside when they come back
---@param seconds integer|nil nil lets them out
---@param record table|nil a line for the records, its minutes are filled in here
---@param officer table|nil { source, name, identifier }
---@return boolean done false when they are not in jail
function Jail.cut(identifier, seconds, record, how, officer)
    local row, now = rows[identifier], os.time()
    if not row or Term.left(row, now, rule.offline) <= 0 then
        return false
    end
    Term.mark(row, now, rule.offline)
    local taken = seconds and Term.cut(row, seconds) or row.left
    local over = not seconds or row.left <= 0
    if record then
        record.minutes, record.place = math.ceil(taken / 60), row.place
        record.kind = over and Wire.RECORD.free or Wire.RECORD.shorter
    end
    if over then
        release(row, how, officer, record)
        return true
    elseif row.id then
        show(row.id)
        Config.FrameworkNotify(row.id, "jail_less", "success", record and record.minutes or math.ceil(taken / 60))
    end
    save({ sentence(row) }, record)
    tell()
    return true
end

---@return table[] everybody who still has time left
function Jail.list()
    local out, now = {}, os.time()
    for _, row in pairs(rows) do
        local left = Term.left(row, now, rule.offline)
        if left > 0 then
            out[#out + 1] = { identifier = row.identifier, id = row.id, name = row.name, place = row.place, charges = row.charges, left = left, total = row.total, since = row.since, byName = row.byName }
        end
    end
    table.sort(out, function(a, b)
        return a.since > b.since or a.since == b.since and a.identifier < b.identifier
    end)
    return out
end

function Jail.join(playerId, player)
    local row = rows[player.identifier]
    if not row or inside[playerId] then
        return
    end
    Term.mark(row, os.time(), rule.offline)
    if row.left > 0 then
        enter(playerId, row, true)
        return
    end
    row.id = playerId
    release(row, "time")
    watch()
end

function Jail.leave(playerId)
    leaving[playerId] = nil
    local row = inside[playerId]
    if not row then
        return
    end
    inside[playerId] = nil
    --@ The next character on the same connection is free
    CreateThread(function()
        if not inside[playerId] then
            Config.Escorting.forbid(playerId, false)
        end
    end)
    Term.mark(row, os.time(), rule.offline)
    row.here, row.id = false, nil
    save({ sentence(row) })
    tell()
end

--@ The client asks again what it should show, the character before may have been in jail
function Jail.hello(playerId)
    if features.jail then
        show(playerId)
    end
end

--@ raven_hold forgets it when it starts again
AddEventHandler("onResourceStart", function(name)
    if name == "raven_hold" then
        CreateThread(function()
            Wait(1000)
            for playerId in pairs(inside) do
                Config.Escorting.forbid(playerId, true)
            end
        end)
    end
end)

function Jail.start()
    if not Jail.open() then
        return
    end
    for _, row in ipairs(Config.DatabaseJailed()) do
        row.here, row.told = false, row.left == 0
        rows[row.identifier] = rows[row.identifier] or row
    end
end

--@ Nobody takes the clothes off after this resource is gone. It puts them on again when it starts
function Jail.stop()
    for playerId in pairs(inside) do
        undress(playerId)
    end
end

return Jail
