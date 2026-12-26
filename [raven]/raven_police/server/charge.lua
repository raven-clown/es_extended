PoliceCharge = {}

--@ Charging somebody who is close: a fine, or a fine and jail. The page only says whom and with what, the sums are made here

local Charge, Officers, People, Jail, Wanted, Fees, Charges = PoliceCharge, PoliceOfficers, PolicePeople, PoliceJail, PoliceWanted, PoliceFees, PoliceCharges
local Numbers, Rules, Cases, Wire, Writer = PoliceNumbers, PoliceRules, PoliceCases, PoliceWire, PoliceWriter

local features <const>, settings <const> = Officers.book.features, Officers.book.settings
local rule <const> = settings.charge
--@ People a page can ask about at once
local LOOKS <const> = 10

--@ { [identifier] = { [code] = os.time } } what somebody was charged with a moment ago
local lately = {}

--@ Both of them, read right now
---@return table|nil suspect a side of People.look, string|nil why, number|nil gap
local function look(officerId, targetId)
    local me, other = People.look(officerId), targetId ~= officerId and People.look(targetId) or nil
    if not me or not other then
        return nil, "nobody"
    end
    local gap = #(me.at - other.at)
    local why = Rules.charge(me, other, gap, rule.distance, rule.cuffed) or PoliceBans.why(officerId, targetId)
    return not why and other or nil, why, gap
end

--@ Who stands close to the officer, for the list on the left
---@param text any player ids from the page, "3,14"
---@return table[] rows
function Charge.suspects(officerId, text)
    local found, list, rows = {}, {}, {}
    local me = People.look(officerId)
    for _, id in ipairs(me and Charges.numbers(text, LOOKS) or {}) do
        local other = id ~= officerId and People.look(id) or nil
        local player = other and Config.FrameworkPlayer(id)
        if player and other.bucket == me.bucket and #(me.at - other.at) <= rule.distance + Rules.SLACK then
            found[#found + 1] = { id = id, player = player, cuffed = other.cuffed }
            list[#list + 1] = player.identifier
        end
    end
    local totals = Config.DatabaseTotals(list)
    for i, entry in ipairs(found) do
        local wanted, sums = Wanted.of(entry.player.identifier), totals[entry.player.identifier]
        rows[i] = Wire.suspect.pack({
            id = entry.id, name = PoliceBook.line(entry.player.name(), 60), cuffed = entry.cuffed or nil, wanted = wanted and wanted.kind or nil, times = sums and sums.times or nil,
            owed = sums and sums.owed > 0 and sums.owed or nil,
        })
    end
    return rows
end

--@ Whether one of the charges was written down for them a moment ago, by whoever it was. Remembers them when not
local function early(identifier, codes, now)
    local before = lately[identifier] or {}
    for _, code in ipairs(codes) do
        if rule.again > 0 and before[code] and now - before[code] < rule.again then
            return true
        end
    end
    for _, code in ipairs(codes) do
        before[code] = now
    end
    lately[identifier] = before
    return false
end

function Charge.sweep()
    local now = os.time()
    for identifier, codes in pairs(lately) do
        for code, at in pairs(codes) do
            if now - at >= rule.again then
                codes[code] = nil
            end
        end
        if not next(codes) then
            lately[identifier] = nil
        end
    end
end

--@ What other scripts get of a charge
---@param record table
function Charge.public(record)
    return {
        id = record.id, kind = Wire.RECORDS[record.kind], identifier = record.who, name = record.name, at = record.at, by = record.by ~= "" and record.by or nil, byName = record.byName ~= "" and record.byName or nil,
        charges = record.charges, fine = record.fine, minutes = record.minutes, place = record.place ~= "" and record.place or nil, note = record.note ~= "" and record.note or nil,
        case = (record.case or 0) > 0 and record.case or nil, bill = (record.bill or 0) > 0 and record.bill or nil, paid = record.paid, owed = record.owed,
    }
end

--@ One line in the records, a bill for it and time in jail. Nothing in here waits, so nobody gets half of it
---@param person table { identifier, name, id }
---@param sentence table { codes, fine, minutes, place = settings.places entry or nil, case, note }
---@param officer table|nil { identifier, name, source }
---@return table record
function Charge.write(person, sentence, officer)
    local step = Fees.first(sentence.fine)
    local record = {
        id = Numbers.next(), kind = Wire.RECORD.charge, who = person.identifier, name = PoliceBook.line(person.name, 60), at = os.time(), by = officer and officer.identifier or "",
        byName = officer and PoliceBook.line(officer.name, 60) or "", charges = sentence.codes, fine = sentence.fine, minutes = 0, place = "", note = PoliceBook.line(sentence.note, 100),
        case = sentence.case or 0, step = step, owed = step ~= Fees.DONE and sentence.fine or 0, paid = 0,
    }
    local function written()
        Fees.add(record)
        local public = Charge.public(record)
        TriggerEvent("raven_police:charged", public, person.id)
        RavenHooks.run("Charged", officer and officer.source or nil, person.id, public)
    end
    if sentence.minutes > 0 then
        Jail.put(person, sentence.minutes, sentence.place, record, written)
        Wanted.jailed(person.identifier, officer)
        RavenHooks.run("Jailed", person.identifier, person.id, record.minutes, officer and officer.source or nil)
        TriggerEvent("raven_police:jailed", person.identifier, person.id, record.minutes, officer and officer.source or nil)
        if features.jail.announce then
            Config.FrameworkNotify(-1, "jail_city", "info", record.name, record.minutes)
        end
    else
        Writer.push(function()
            Config.DatabaseRecord(record, {})
        end, written)
    end
    if person.id then
        if sentence.minutes > 0 then
            Config.FrameworkNotify(person.id, "you_jailed", "info", record.minutes)
        end
        if sentence.fine > 0 then
            Config.FrameworkNotify(person.id, "you_fined", "info", sentence.fine)
        end
    end
    Config.FrameworkLog("Charge", ("%s charged %s: %s"):format(record.byName ~= "" and record.byName or "A script", record.name, table.concat(record.charges, ", ")), officer and officer.source or person.id,
        { { name = "Fine", value = record.fine }, { name = "Minutes", value = record.minutes } }, { record = record.id, target = record.who, fine = record.fine, minutes = record.minutes })
    return record
end

--@ What the page sent, as a sentence
---@param officerId integer
---@param ask table { charges, fine, minutes, jail, place }
---@return table|nil sentence, string|nil why
local function read(officerId, ask)
    local numbers = Charges.pick(settings.charges, Charges.numbers(ask.charges, #settings.charges))
    if not numbers then
        return nil, "no_charges"
    end
    local jail = ask.jail == true
    if jail and not Jail.open() then
        return nil, "not_now"
    end
    local may = features.charge.change and Officers.may(officerId, "change") ~= nil
    local judged, why = Charges.judge(settings.charges, rule, settings.jail, numbers, { fine = ask.fine, minutes = jail and ask.minutes or nil }, may)
    if not judged then
        return nil, why
    end
    local codes = {}
    for i, index in ipairs(numbers) do
        codes[i] = settings.charges[index].code
    end
    local minutes = jail and Charges.term(settings.jail, judged.minutes) or 0
    if jail and minutes == 0 then
        return nil, "no_minutes"
    end
    local place = settings.places[math.tointeger(ask.place) or 0]
    return { codes = codes, fine = judged.fine, minutes = minutes, want = place and place.id or nil }
end

--@ The own case of the officer ends with it
---@return integer case its number, 0 without one
local function caseOf(officerId, ask)
    local case = features.charge.case and ask.case ~= nil and Cases.at(officerId) or nil
    return case and case.id == math.tointeger(ask.case) and case.id or 0
end

local function finish(officerId, id, jailed)
    for _, name in ipairs(jailed and { "caught", "fined", "nobody" } or { "fined", "caught", "nobody" }) do
        if settings.board.results[Wire.END[name]] ~= nil then
            Cases.finish(officerId, id, Wire.END[name])
            return
        end
    end
end

--@ Charges everybody who was chosen with the same
---@param ask table { targets, charges, fine, minutes, jail, place, case }
---@return table|nil answer { done, missed = { id, key, ... } }, string|nil why
function Charge.run(officerId, ask)
    local targets, seen, list = Charges.numbers(ask.targets, LOOKS), {}, {}
    for _, id in ipairs(targets or {}) do
        if not seen[id] then
            seen[id], list[#list + 1] = true, id
        end
    end
    if #list == 0 then
        return nil, "nobody"
    elseif #list > rule.most then
        return nil, "too_many"
    end
    local sentence, why = read(officerId, ask)
    if not sentence then
        return nil, why
    end
    local refused, people = {}, {}
    for _, id in ipairs(list) do
        local side, no, gap = look(officerId, id)
        local ok = side ~= nil
        if ok then
            ok, no = RavenHooks.allow("WillCharge", officerId, id, { charges = sentence.codes, fine = sentence.fine, minutes = sentence.minutes, place = sentence.want })
            no = no or "not_now"
        elseif gap then
            People.far(officerId, gap, "a charge")
        end
        if ok and sentence.minutes > 0 then
            ok, no = RavenHooks.allow("WillJail", id, sentence.minutes, officerId)
            no = no or "not_now"
        end
        refused[id] = not ok and no or nil
        people[#people + 1] = id
    end
    --@ The hooks may have waited. From here on nothing does
    local officer = Officers.may(officerId, "charge")
    if not officer or Jail.is(officerId) then
        return nil, "no_right"
    end
    officer = { identifier = officer.identifier, name = officer.name(), source = officerId }
    local now, case = os.time(), caseOf(officerId, ask)
    local done, missed, first = 0, {}, nil
    for _, id in ipairs(people) do
        local no = refused[id] or select(2, look(officerId, id))
        local player = not no and Config.FrameworkPlayer(id) or nil
        local place = player and sentence.minutes > 0 and Jail.placeFor(player.identifier, sentence.minutes, sentence.want) or nil
        if not no and not player then
            no = "nobody"
        elseif not no and sentence.minutes > 0 and not place then
            no = "no_place"
        elseif not no and early(player.identifier, sentence.codes, now) then
            no = "charged_already"
        end
        if no then
            missed[#missed + 1], missed[#missed + 2] = id, no
            first = first or no
        else
            done = done + 1
            Charge.write({ identifier = player.identifier, name = player.name(), id = id }, {
                codes = table.move(sentence.codes, 1, #sentence.codes, 1, {}), fine = sentence.fine, minutes = sentence.minutes, place = place, case = case,
            }, officer)
        end
    end
    if done == 0 then
        return nil, first
    end
    if case > 0 then
        finish(officerId, case, sentence.minutes > 0)
    end
    Config.FrameworkNotify(officerId, "charged", "success", done)
    if first then
        Config.FrameworkNotify(officerId, first, "error")
    end
    return { done = done, missed = missed }
end

return Charge
