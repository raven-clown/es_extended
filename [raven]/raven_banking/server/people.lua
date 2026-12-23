BankPeople = {}

--@ Everybody who ever had an account has a number here, so a row of the history does not carry an identifier

local People = BankPeople
local byIdentifier, byUid = {}, {}

local function keep(row, identifier)
    local person = { uid = math.tointeger(row.uid), identifier = identifier, name = row.name }
    return person
end

--@ Players on the server stay in memory
function People.join(identifier, name)
    local row = Config.DatabasePerson(identifier)
    if not row then
        row = Config.DatabaseAddPerson(identifier, name)
    elseif row.name ~= name then
        Config.DatabaseNamePerson(row.uid, name)
        row.name = name
    end
    local person = keep(row, identifier)
    byIdentifier[identifier], byUid[person.uid] = person, person
    return person
end

function People.leave(identifier)
    local person = byIdentifier[identifier]
    if person then
        byIdentifier[identifier], byUid[person.uid] = nil, nil
    end
end

--@ Somebody who may not be here. nil when there is no such character
function People.find(identifier)
    if byIdentifier[identifier] then
        return byIdentifier[identifier]
    end
    local row = Config.DatabasePerson(identifier)
    if not row and Config.DatabaseKnows(identifier) then
        row = Config.DatabaseAddPerson(identifier, "")
    end
    return row and keep(row, identifier) or nil
end

function People.of(uid)
    if byUid[uid] then
        return byUid[uid]
    end
    local row = Config.DatabasePersonOf(uid)
    return row and keep({ uid = uid, name = row.name }, row.identifier) or nil
end

return People
