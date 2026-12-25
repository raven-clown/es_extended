PhonePeople = {}

--@ Who has which phone. Only what is needed to find somebody stays in memory, the rest is read when the phone is opened

local People, Number = PhonePeople, PhoneNumber

--@ { [player id] = { source, identifier, uid, number, open, items } }
local here = {}
local byNumber, byUid = {}, {}
local waiting = {}
local running = false

People.ready = false

--@ Set by server/main.lua: characters who came and have a phone since before
function People.arrived()
end

local function keep(person, uid, number)
    if here[person.source] ~= person then
        return
    end
    person.uid, person.number = uid, number
    byNumber[number], byUid[uid] = person, person
end

--@ The rows of everybody who came in the last half second, in one query
local function look()
    while #waiting > 0 do
        local batch, names = {}, {}
        for i = #waiting, math.max(1, #waiting - 99), -1 do
            batch[waiting[i].identifier] = waiting[i]
            names[#names + 1] = waiting[i].identifier
            waiting[i] = nil
        end
        local ok, rows = pcall(Config.DatabasePeople, names)
        if ok then
            for _, row in ipairs(rows or {}) do
                keep(batch[row.identifier], row.uid, row.number)
            end
            local known = {}
            for _, person in pairs(batch) do
                if person.uid and here[person.source] == person then
                    known[#known + 1] = person
                end
            end
            if #known > 0 then
                People.arrived(known)
            end
        else
            Console.error("people", "%d phones could not be read: %s", #names, tostring(rows))
        end
    end
end

function People.add(playerId)
    local identifier = Config.FrameworkIdentifier(playerId)
    if not identifier then
        return
    end
    People.remove(playerId)
    local person = { source = playerId, identifier = identifier }
    here[playerId] = person
    waiting[#waiting + 1] = person
    if running or not People.ready then
        return
    end
    running = true
    SetTimeout(500, function()
        look()
        running = false
    end)
end

function People.remove(playerId)
    local person = here[playerId]
    if not person then
        return
    end
    here[playerId] = nil
    if person.number and byNumber[person.number] == person then
        byNumber[person.number] = nil
    end
    if person.uid and byUid[person.uid] == person then
        byUid[person.uid] = nil
    end
    return person
end

local function draw()
    for _ = 1, 20 do
        local number = Number.draw(Config.Number.pattern, math.random)
        local free = true
        for _, reserved in ipairs(Config.Number.reserved or {}) do
            free = free and reserved ~= number
        end
        if free then
            return number
        end
    end
end

--@ The person with a phone of their own. The first time they get a number. Waits for the database
---@return table|nil person
function People.get(playerId)
    local person = here[playerId]
    if not person or not People.ready then
        return nil
    end
    --@ Two questions at once must not draw two numbers
    while person.busy do
        Wait(20)
    end
    if person.uid then
        return person
    end
    person.busy = true
    local ok, err = pcall(function()
        for _ = 1, 12 do
            local row = (Config.DatabasePeople({ person.identifier }) or {})[1]
            if row then
                return keep(person, row.uid, row.number)
            end
            local number = draw()
            local uid = number and Config.DatabaseAddPerson(person.identifier, number)
            if uid then
                person.unread, person.missed = 0, 0
                return keep(person, uid, number)
            end
        end
        error("no free number was found, make Config.Number.pattern longer")
    end)
    person.busy = nil
    if not ok then
        Console.error("people", "%s got no phone: %s", person.identifier, tostring(err))
    end
    return person.uid and here[playerId] == person and person or nil
end

--@ The same without asking the database, nil while it is not known
function People.known(playerId)
    return here[playerId]
end

function People.ofUid(uid)
    return byUid[uid]
end

---@param run fun(person: table)
function People.each(run)
    for _, person in pairs(byUid) do
        run(person)
    end
end

function People.ofNumber(number)
    return byNumber[number]
end

---@return boolean changed, string|nil why "bad" or "taken"
function People.setNumber(target, value)
    local number = Number.clean(value)
    if not number then
        return false, "bad"
    end
    local person = type(target) == "number" and People.get(target) or nil
    local identifier = person and person.identifier or type(target) == "string" and target or nil
    if not identifier then
        return false, "bad"
    end
    if not Config.DatabaseSetNumber(identifier, number) then
        return false, "taken"
    end
    local playerId = person and person.source or Config.FrameworkPlayerOf(identifier)
    person = playerId and here[playerId]
    local before = person and person.number
    if person then
        if before and byNumber[before] == person then
            byNumber[before] = nil
        end
        person.number = number
        byNumber[number] = person
        People.renumbered(person)
        TriggerClientEvent("raven_phone:push", person.source, "number", number)
    end
    Config.FrameworkLog("Number changed", ("%s to %s"):format(before or "?", number), identifier, nil, { before = before, after = number })
    return true
end

--@ Set by server/main.lua
function People.renumbered()
end

function People.start()
    People.ready = true
    if #waiting > 0 then
        CreateThread(look)
    end
end

return People
