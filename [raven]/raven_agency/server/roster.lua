AgencyRoster = {}

--@ The members of an agency: everybody whose job it is. Who is here comes out of the memory of the framework, everybody else out of its table.
--@ What was read is kept for a moment, so many windows at once ask the database once

local Roster, People, Shifts, Span = AgencyRoster, AgencyPeople, AgencyShifts, AgencySpan

local settings <const>, features <const> = People.book.settings, People.book.features
local FRESH <const> = 10000
--@ How often everything is read when somebody comes or goes in the middle of it
local TRIES <const> = 3
--@ ms a page waits for numbers of the phone, whoever is missing has theirs the next time
local PHONES <const>, PHONE_FRESH <const> = 3000, 600000

--@ { [agency] = { at, rows, week, runs, seen } }
local kept = {}
--@ { [agency] = n } goes up with every change, so what was read before one is not kept
local changes = {}
--@ { [identifier] = { number or false, at } }, and { [agency] = true } while the phone is asked for its members
local phones, asking = {}, {}
local locks <const> = RavenLocks.new()

function Roster.forget(agency)
    kept[agency] = nil
    changes[agency] = (changes[agency] or 0) + 1
end

--@ Everybody who is a member right now. Waits for the database
---@param agency string
---@return table[]|nil { identifier, name, grade, playerId } nil when the database does not answer
function Roster.read(agency)
    local ok, rows = pcall(Config.DatabaseMembers, agency)
    if not ok then
        return nil
    end
    local out, seen = {}, {}
    for _, row in ipairs(rows) do
        local person = People.find(row.identifier)
        seen[row.identifier] = true
        if not person then
            out[#out + 1] = { identifier = row.identifier, name = AgencyBook.line(row.name, 60), grade = row.grade }
        elseif person.agency == agency then
            out[#out + 1] = { identifier = row.identifier, name = person.name, grade = person.grade, playerId = person.playerId }
        end
    end
    --@ Their new job is not saved yet
    for playerId, person in pairs(People.crew(agency)) do
        if not seen[person.identifier] then
            out[#out + 1] = { identifier = person.identifier, name = person.name, grade = person.grade, playerId = playerId }
        end
    end
    return out
end

--@ The number of members, also while somebody of them is just leaving the game
---@return integer|nil
function Roster.count(agency)
    local entry = kept[agency]
    if entry and GetGameTimer() - entry.at < FRESH then
        return #entry.rows
    end
    local rows = Roster.read(agency)
    return rows and #rows
end

local function load(agency)
    local entry = kept[agency]
    if entry and GetGameTimer() - entry.at < FRESH then
        return entry
    end
    for _ = 1, TRIES do
        local change = changes[agency]
        local rows = Roster.read(agency)
        if not rows then
            return nil
        end
        local week, runs, seen = nil, {}, {}
        if features.shifts then
            local now = os.time()
            week, runs = Shifts.closed({ agency = agency }, { { Span.week(now, settings.week), now + 86400 } })
            local ok, answer = pcall(Config.DatabaseSeen, agency)
            if not week or not ok then
                return nil
            end
            seen = answer
        end
        entry = { at = GetGameTimer(), rows = rows, week = week, runs = runs, seen = seen }
        if changes[agency] == change then
            kept[agency] = entry
            break
        end
    end
    return entry
end

--@ Everybody with their hours, for the window
---@return table|nil { rows, week = { [identifier] = { seconds } } or nil, runs, seen = { [identifier] = moment } }
function Roster.page(agency)
    return locks.run({ agency }, load, agency)
end

--@ The numbers of the phone, as far as they are known in time
---@param agency string
---@param list table[] { { identifier }, ... }
---@return table<string, string>
function Roster.phones(agency, list)
    local out, todo = {}, {}
    if not Roster.phone() then
        return out
    end
    for _, row in ipairs(list) do
        local known = phones[row.identifier]
        if not known or GetGameTimer() - known.at > PHONE_FRESH then
            todo[#todo + 1] = row.identifier
        end
    end
    if #todo > 0 and not asking[agency] then
        asking[agency] = true
        CreateThread(function()
            for _, identifier in ipairs(todo) do
                local ok, number = pcall(Config.Phone.number, identifier)
                --@ Without an answer the others would not get one either
                if not ok or number == nil then
                    break
                end
                phones[identifier] = { number = number, at = GetGameTimer() }
            end
            asking[agency] = nil
        end)
    end
    local till = GetGameTimer() + PHONES
    while asking[agency] and GetGameTimer() < till do
        Wait(20)
    end
    for _, row in ipairs(list) do
        local known = phones[row.identifier]
        out[row.identifier] = known and known.number or nil
    end
    return out
end

---@return boolean the window shows numbers
function Roster.phone()
    return features.phone and Config.Phone.here()
end

--@ Joining, leaving and ranks come from server/jobs.lua, which also knows about whoever is away
for _, name in ipairs({ "gone", "here" }) do
    People.on(name, function(person)
        Roster.forget(person.agency)
    end)
end
for _, name in ipairs({ "started", "ended", "paused", "resumed" }) do
    Shifts.on(name, function(shift)
        Roster.forget(shift.agency)
    end)
end

return Roster
