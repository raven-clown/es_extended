BillPeople = {}

--@ Everybody who ever got or wrote a bill has a number here. Nobody else has a row

local People = BillPeople
--@ Players who are here. Whoever leaves goes
local byIdentifier, byUid, byPlayer = {}, {}, {}

--@ Shared by everything that changes the bills of a player, by their number
People.locks = RavenLocks.new()

local function keep(person, playerId)
    byIdentifier[person.identifier], byUid[person.uid], byPlayer[playerId] = person, person, person
    return person
end

--@ The row of a player who is here, read together with something else
function People.known(playerId, uid, identifier, name)
    return byIdentifier[identifier] or keep({ uid = uid, identifier = identifier, name = name }, playerId)
end

--@ Somebody who is here, with the name they have now
---@param player table of Config.FrameworkPlayer
function People.here(player)
    local person, name = byIdentifier[player.identifier], player.name()
    if person and person.name == name then
        return person
    end
    local row = Config.DatabaseAddPerson(player.identifier, name)
    if person then
        person.name = name
        return person
    end
    return People.known(player.source, row.uid, player.identifier, name)
end

--@ Somebody who may not be here. nil when there is no such character
function People.find(identifier)
    if byIdentifier[identifier] then
        return byIdentifier[identifier]
    end
    local player = Config.FrameworkPlayerOf(identifier)
    if player then
        return People.here(player)
    end
    local row = Config.DatabasePerson(identifier)
    if not row and Config.DatabaseKnows(identifier) then
        row = Config.DatabaseAddPerson(identifier, "")
    end
    return row and { uid = row.uid, identifier = identifier, name = row.name } or nil
end

function People.of(uid)
    if byUid[uid] then
        return byUid[uid]
    end
    local row = Config.DatabasePersonOf(uid)
    return row and { uid = uid, identifier = row.identifier, name = row.name } or nil
end

---@return table|nil person
function People.leave(playerId)
    local person = byPlayer[playerId]
    if person then
        byIdentifier[person.identifier], byUid[person.uid], byPlayer[playerId] = nil, nil, nil
    end
    return person
end

--@ What everything that touches the bills of somebody runs in, one after the other
function People.alone(uid, run, ...)
    return People.locks.run({ "uid:" .. uid }, run, ...)
end

return People
