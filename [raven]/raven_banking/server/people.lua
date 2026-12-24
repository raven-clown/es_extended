BankPeople = {}

--@ Everybody who ever had an account has a number here, so a row of the history does not carry an identifier

local People = BankPeople
local byIdentifier, byUid = {}, {}

--@ ask and envelope are who they want to hear from, see server/privacy.lua
local function keep(row, identifier)
    return { uid = math.tointeger(row.uid), identifier = identifier, name = row.name, ask = math.tointeger(row.ask) or 0, envelope = math.tointeger(row.envelope) or 0 }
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

--@ Somebody who may not be here. nil when there is no such character. A gang has a row for its name, but it is nobody
function People.find(identifier)
    if byIdentifier[identifier] then
        return byIdentifier[identifier]
    end
    if BankRights.isGroup(identifier) then
        return nil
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
    return row and keep({ uid = uid, name = row.name, ask = row.ask, envelope = row.envelope }, row.identifier) or nil
end

return People
