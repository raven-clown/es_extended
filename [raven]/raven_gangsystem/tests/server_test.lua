local world

local function copy(value)
    if type(value) ~= "table" then
        return value
    end
    local out = {}
    for k, v in pairs(value) do out[k] = copy(v) end
    return out
end

--@ The database as tables, with the same promises: numbers that go up and one character for each slot
local function database(db)
    db.gangs, db.members, db.past, db.history, db.cards, db.next = db.gangs or {}, db.members or {}, db.past or {}, db.history or {}, db.cards or {}, db.next or 100
    local function id()
        db.next = db.next + 1
        return db.next
    end
    local function pause()
        if world.slow then Wait(1) end
    end
    local D = {}
    function D.DatabaseReady(run) run() end
    function D.DatabaseCreate() end
    function D.DatabaseSlots() end
    function D.DatabaseLoad(now)
        local out = { gangs = {}, members = {}, waits = {} }
        for _, g in pairs(db.gangs) do if not g.removed then out.gangs[#out.gangs + 1] = copy(g) end end
        for _, m in pairs(db.members) do out.members[#out.members + 1] = copy(m) end
        for _, p in ipairs(db.past) do if p.wait > now then out.waits[#out.waits + 1] = copy(p) end end
        table.sort(out.members, function(a, b) return a.id < b.id end)
        return out
    end
    function D.DatabaseAddGang(g)
        pause()
        local new = id()
        db.gangs[new] = { id = new, type = g.type, name = g.name, tag = g.tag, tier = g.tier, most = g.most, color = g.color, shape = g.shape, logo = g.logo, created = g.created }
        return new
    end
    function D.DatabaseUndoGang(which) db.gangs[which] = nil end
    function D.DatabaseSetGang(which, changes)
        pause()
        if world.onSet then world.onSet(which) end
        for _, c in ipairs(changes) do db.gangs[which][c[1]] = c[2] end
        return not world.broken
    end
    local function slotTaken(identifier, slot)
        for _, m in pairs(db.members) do if m.identifier == identifier and m.slot == slot then return true end end
    end
    function D.DatabaseAddMember(m, slot)
        pause()
        if slotTaken(m.identifier, slot) then return nil end
        local new = id()
        db.members[new] = { id = new, identifier = m.identifier, slot = slot, gang = m.gang, name = m.name, sex = m.sex, rank = m.rankName, reserve = m.reserve and 1 or 0, joined = m.joined, by_name = m.by, seen = m.seen }
        return new
    end
    function D.DatabaseSetMember(which, rank, reserve)
        pause()
        db.members[which].rank, db.members[which].reserve = rank, reserve and 1 or 0
        return true
    end
    function D.DatabaseSetLeader(old, oldRank, new, newRank)
        if old then db.members[old].rank = oldRank end
        db.members[new].rank, db.members[new].reserve = newRank, 0
        return true
    end
    function D.DatabaseMemberName(which, name) db.members[which].name = name end
    function D.DatabaseSeen(ids, now) for _, which in ipairs(ids) do db.members[which].seen = now end world.seen = #ids end
    function D.DatabaseTakeMember(m, p)
        pause()
        db.members[m.id] = nil
        db.past[#db.past + 1] = { identifier = m.identifier, gang = m.gang, name = m.name, joined = m.joined, left_at = p.at, why = p.why, by_name = p.by, reason = p.reason, wait = p.wait or 0 }
        return true
    end
    function D.DatabaseDisband(which, now, roster, why, by, wait)
        db.gangs[which].gone, db.gangs[which].roster = now, roster
        for key, m in pairs(copy(db.members)) do
            if m.gang == which then
                db.members[key] = nil
                db.past[#db.past + 1] = { identifier = m.identifier, gang = which, name = m.name, joined = m.joined, left_at = now, why = why, by_name = by, wait = wait or 0 }
            end
        end
        return true
    end
    function D.DatabaseRestore(which, gone, back)
        db.gangs[which].gone, db.gangs[which].roster = nil, nil
        local rows = {}
        for _, entry in ipairs(back) do
            local m = entry[1]
            local new = D.DatabaseAddMember({ identifier = m.identifier, gang = which, name = m.name, rankName = m.rankName, reserve = m.reserve, joined = m.joined, by = m.by, seen = m.seen }, entry[2])
            if new then rows[#rows + 1] = copy(db.members[new]) end
            for i = #db.past, 1, -1 do
                if db.past[i].identifier == m.identifier and db.past[i].gang == which and db.past[i].left_at == gone then table.remove(db.past, i) end
            end
        end
        return rows
    end
    function D.DatabaseRemoveGang(which)
        local gang = db.gangs[which]
        gang.removed, gang.logo = true, gang.logo and gang.logo:sub(1, 1) ~= "/" and gang.logo or nil
        db.fields[which] = nil
        for ref, due in pairs(db.dues) do if due.gang == which then db.dues[ref] = nil end end
        return true
    end
    db.fields, db.dues, db.files, db.stored = db.fields or {}, db.dues or {}, db.files or {}, db.stored or {}
    function D.DatabaseLoadFields()
        local out = {}
        for _, rows in pairs(db.fields) do for _, row in pairs(rows) do out[#out + 1] = copy(row) end end
        return out
    end
    --@ All of it or nothing, as the real one does in a transaction
    function D.DatabaseSetFields(which, changes, states, due, over)
        pause()
        if world.fieldJam or world.broken then return false end
        if world.onSet then world.onSet(which) end
        for _, c in ipairs(changes) do db.gangs[which][c[1]] = c[2] end
        db.fields[which] = db.fields[which] or {}
        for field, entry in pairs(states) do
            db.fields[which][field] = { gang = which, field = field, changed = entry.changed, wanted = entry.wanted, asked = entry.asked, asked_by = entry.by, asked_name = entry.name, price = entry.price, pay_from = entry.from }
        end
        if due then db.dues[due.ref] = copy(due) end
        if over then db.dues[over] = nil end
        return true
    end
    function D.DatabaseLoadDues() local out = {} for _, due in pairs(db.dues) do out[#out + 1] = copy(due) end return out end
    function D.DatabaseDropDue(ref) db.dues[ref] = nil end
    function D.DatabaseAddLogoFile(name, gang, now) pause() db.files[name] = { gang = gang, at = now } return true end
    function D.DatabaseLooseLogos(limit)
        local out = {}
        for name, file in pairs(db.files) do
            local gang, row = db.gangs[file.gang], (db.fields[file.gang] or {}).logo
            if (not gang or gang.logo ~= "/" .. name) and (not row or row.wanted ~= "/" .. name) and #out < limit then out[#out + 1] = name end
        end
        return out
    end
    function D.DatabaseDropLogoFile(name) db.files[name] = nil end
    function D.DatabaseClearWait(identifier) for _, p in ipairs(db.past) do if p.identifier == identifier then p.wait = 0 end end return true end
    local function fits(text, most) assert(not text or utf8.len(text) <= most, "Data too long") end
    function D.DatabaseWrite(e) fits(e.target, 80) db.history[#db.history + 1] = copy(e) end
    function D.DatabaseHistory(gang, whats, before, limit)
        local want, out = {}, {}
        for _, w in ipairs(whats) do want[w] = true end
        for i = #db.history, 1, -1 do
            local e = db.history[i]
            if #out < limit and want[e.what] and (not before or i < before) and (gang and e.gang == gang or not gang and e.council == 1) then
                out[#out + 1] = { id = i, at = e.at, what = e.what, council = e.council, actor_name = e.actorName, target = e.target, before = e.before, after = e.after, tag = "TAG", gang_name = "Name" }
            end
        end
        return out
    end
    function D.DatabasePast(identifier)
        local out = {}
        for i = #db.past, 1, -1 do
            local p = db.past[i]
            if p.identifier == identifier then
                local g = db.gangs[p.gang]
                out[#out + 1] = { gang = p.gang, joined = p.joined, left_at = p.left_at, why = p.why, by_name = p.by_name, reason = p.reason, type = g.type, name = g.name, tag = g.tag, color = g.color, shape = g.shape }
            end
        end
        return out
    end
    db.stories, db.points = db.stories or {}, db.points or {}
    function D.DatabaseLoadStories()
        local out = { open = {}, over = {}, gone = {} }
        for _, s in pairs(db.stories) do local list = s.state < 4 and out.open or out.over list[#list + 1] = copy(s) end
        table.sort(out.over, function(a, b) return a.at < b.at or a.at == b.at and a.id < b.id end)
        for _, g in pairs(db.gangs) do if g.removed then out.gone[#out.gone + 1] = copy(g) end end
        return out
    end
    function D.DatabaseStories(ids)
        pause()
        local out = {}
        for _, which in ipairs(ids) do out[#out + 1] = copy(db.stories[which]) end
        return out
    end
    function D.DatabaseAddStory(s)
        pause()
        local new = copy(s)
        new.id, new.sa, new.sb, new.by_name, new.by = id(), 0, 0, s.by, nil
        db.stories[new.id] = new
        return new.id
    end
    function D.DatabaseSetStory(which, changes)
        pause()
        if world.broken then return false end
        for key, value in pairs(changes) do db.stories[which][key] = value or nil end
        return true
    end
    function D.DatabaseScored(which, ref) return db.points[which .. ":" .. ref] ~= nil end
    function D.DatabaseScore(which, entry, changes)
        pause()
        if world.broken then return false end
        db.points[#db.points + 1] = { story = which, at = entry.at, sa = entry.sa, sb = entry.sb, council = entry.council and 1 or 0, by_name = entry.by }
        if entry.ref then db.points[which .. ":" .. entry.ref] = true end
        return D.DatabaseSetStory(which, changes)
    end
    function D.DatabasePoints(which)
        local out = {}
        for i = #db.points, 1, -1 do if db.points[i].story == which then out[#out + 1] = copy(db.points[i]) end end
        return out
    end
    db.cars, db.rides = db.cars or {}, db.rides or {}
    function D.DatabaseLoadCars() local out = {} for _, c in pairs(db.cars) do out[#out + 1] = copy(c) end return out end
    function D.DatabaseAddCar(c) db.cars[c.plate] = { plate = c.plate, gang = c.gang, given = c.given and 1 or 0, by_name = c.by, locked = 0 } end
    function D.DatabaseSetCar(plate, least, people, locked)
        pause()
        if world.broken then return false end
        local c = db.cars[plate]
        if c then c.least, c.people, c.locked = least, people, locked and 1 or 0 end
        return true
    end
    function D.DatabaseDropCar(plate, gang) if db.cars[plate] and db.cars[plate].gang == gang then db.cars[plate] = nil end end
    function D.DatabaseDropCars(gang) for plate, c in pairs(copy(db.cars)) do if c.gang == gang then db.cars[plate] = nil end end end
    function D.DatabaseRide(r) r = copy(r) r.id, r.by_name = #db.rides + 1, r.by db.rides[r.id] = r end
    function D.DatabaseRides(gang, plate, before, limit)
        local out = {}
        for i = #db.rides, 1, -1 do
            local r = db.rides[i]
            if #out < limit and r.gang == gang and r.plate == plate and (not before or i < before) then out[#out + 1] = copy(r) end
        end
        return out
    end
    function D.DatabaseCleanRides() return 0 end
    db.took = db.took or {}
    function D.DatabaseLoadTook(day)
        local out = {}
        for _, t in pairs(db.took) do if t.day == day then out[#out + 1] = copy(t) end end
        return out
    end
    function D.DatabaseTook(gang, identifier, day, entry)
        db.took[gang .. identifier .. day] = { gang = gang, identifier = identifier, day = day, items = entry.items, weapons = entry.weapons, accounts = entry.accounts }
    end
    function D.DatabaseDropTook(gang) for key, t in pairs(copy(db.took)) do if t.gang == gang then db.took[key] = nil end end end
    function D.DatabaseCleanTook() end
    db.store, db.claims = db.store or {}, db.claims or {}
    function D.DatabaseLoadStore() local out = {} for _, l in pairs(db.store) do out[#out + 1] = copy(l) end return out end
    function D.DatabaseLoadClaims(now)
        local out = {}
        for _, c in ipairs(db.claims) do if c.till == 0 or c.till > now then out[#out + 1] = copy(c) end end
        return out
    end
    db.people, db.ranks, db.ranklog, db.months, db.prizes, db.rewards, db.paid = db.people or {}, db.ranks or {}, db.ranklog or {}, db.months or {}, db.prizes or {}, db.rewards or {}, db.paid or {}
    local function rankKey(month, type, holder, group) return ("%d|%s|%d|%s"):format(month, type, holder, group) end
    local function winnerOf(type, holder)
        local g = type ~= "*" and db.gangs[holder] or {}
        for _, p in ipairs(type == "*" and db.people or {}) do if p.id == holder then g = p end end
        return g
    end
    local function log(e) e = copy(e) e.id, e.by_name, e.by = #db.ranklog + 1, e.by, nil db.ranklog[e.id] = e end
    function D.DatabasePaid(ref) return copy(db.paid[ref]) end
    function D.DatabaseCleanPaid() end
    function D.DatabaseLoadPeople() return copy(db.people) end
    function D.DatabaseAddPerson(identifier, name) pause() db.people[#db.people + 1] = { id = id(), identifier = identifier, name = name } return db.people[#db.people].id end
    function D.DatabasePersonName(which, name) winnerOf("*", which).name = name end
    function D.DatabaseLoadRanks(month)
        local out = {}
        for _, r in pairs(db.ranks) do if (r.month == 0 or r.month == month) and r.points > 0 then out[#out + 1] = copy(r) end end
        return out
    end
    function D.DatabaseOpenMonths(month)
        local seen, out = {}, {}
        for _, r in pairs(db.ranks) do
            if r.month > 0 and r.month < month and not db.months[r.month] and not seen[r.month] then seen[r.month] = true out[#out + 1] = r.month end
        end
        table.sort(out)
        return out
    end
    function D.DatabaseMonths() local out = {} for month in pairs(db.months) do out[#out + 1] = month end table.sort(out, function(a, b) return a > b end) return out end
    function D.DatabaseRankSums(month)
        local out = {}
        for _, r in pairs(db.ranks) do if r.month == month and r.group == "" and r.points > 0 then out[#out + 1] = copy(r) end end
        return out
    end
    function D.DatabaseRankMonth(type, month)
        local out = {}
        for _, r in pairs(db.ranks) do
            local sum = db.ranks[rankKey(r.month, r.type, r.holder, "")]
            if r.month == month and r.type == type and r.points > 0 and sum.place then
                local row, g = copy(r), winnerOf(type, r.holder)
                row.place, row.name, row.tag, row.color, row.shape = sum.place, g.name, g.tag, g.color, g.shape
                out[#out + 1] = row
            end
        end
        return out
    end
    function D.DatabaseRanked(type, holder, ref)
        for _, e in ipairs(db.ranklog) do if e.type == type and e.holder == holder and e.ref == ref then return true end end
        return false
    end
    function D.DatabaseRank(e, lines)
        pause()
        if world.broken then return false end
        log(e)
        for _, l in ipairs(lines) do
            local key = rankKey(l[1], e.type, e.holder, l[2])
            db.ranks[key] = { month = l[1], type = e.type, holder = e.holder, group = l[2], points = l[3], at = e.at, place = db.ranks[key] and db.ranks[key].place }
        end
        return true
    end
    function D.DatabaseRankReset(e)
        pause()
        if world.broken then return false end
        log(e)
        for _, r in pairs(db.ranks) do
            if r.month == e.month and r.type == e.type and (e.holder == 0 or r.holder == e.holder) and (not e.group or r.group == e.group) then
                if e.group then local sum = db.ranks[rankKey(r.month, r.type, r.holder, "")] sum.points = math.max(0, sum.points - r.points) end
                r.points = 0
            end
        end
        return true
    end
    function D.DatabaseRankLog(type, before, limit)
        local out = {}
        for i = #db.ranklog, 1, -1 do
            local e = db.ranklog[i]
            if #out < limit and e.type == type and (not before or i < before) then
                local row, g = copy(e), winnerOf(type, e.holder)
                row.name, row.tag, row.color, row.shape = g.name, g.tag, g.color, g.shape
                out[#out + 1] = row
            end
        end
        return out
    end
    function D.DatabaseCleanRankLog() return 0 end
    function D.DatabaseSetPrizes(e, list) pause() if world.broken then return false end log(e) db.prizes[e.type] = list return true end
    function D.DatabaseLoadPrizes() local out = {} for type, list in pairs(db.prizes) do out[#out + 1] = { type = type, list = list } end return out end
    function D.DatabaseAddRewards(list)
        pause()
        if world.broken then return false end
        for _, r in ipairs(list) do fits(r.label, 80) end
        for _, r in ipairs(list) do r = copy(r) r.id, r.month, r.by_name, r.by = #db.rewards + 1, r.month or 0, r.by, nil db.rewards[r.id] = r end
        return true
    end
    function D.DatabaseCloseMonth(month, now, places, rewards)
        pause()
        if world.broken or db.jammed or db.months[month] then return false end
        db.months[month] = now
        for _, p in ipairs(places) do db.ranks[rankKey(month, p[1], p[2], "")].place = p[3] end
        return D.DatabaseAddRewards(rewards)
    end
    function D.DatabaseLoadRewards(now)
        local out = {}
        for _, r in ipairs(db.rewards) do if not r.taken and (r.till == 0 or r.till > now) then out[#out + 1] = copy(r) end end
        return out
    end
    function D.DatabaseRewards(type, before, limit)
        local out = {}
        for i = #db.rewards, 1, -1 do
            local r = db.rewards[i]
            if #out < limit and r.type == type and (not before or i < before) then out[#out + 1] = copy(r) out[#out].winner = winnerOf(type, r.holder).name end
        end
        return out
    end
    function D.DatabaseGiven(type, holder, since)
        local out = {}
        for _, r in ipairs(db.rewards) do if r.type == type and r.holder == holder and r.month == 0 and r.who == 1 and r.at >= since then out[#out + 1] = { kind = r.kind, count = tostring(r.count) } end end
        return out
    end
    function D.DatabaseTakeReward(which, now, identifier, name, again)
        pause()
        if world.broken then return false end
        local r = db.rewards[which]
        if r.taken and not again then return false end
        r.taken, r.taken_by, r.taken_name = now, identifier, name
        return true
    end
    function D.DatabaseLeaveReward(which) local r = db.rewards[which] r.taken, r.taken_by, r.taken_name = nil, nil, nil return true end
    function D.DatabaseStore(gang, lines, claim, paid)
        pause()
        if world.broken then
            if world.broken == "loud" then error("no database") end
            return false
        end
        for _, c in ipairs(claim and db.claims or {}) do
            if c.round == claim.round and c.slot == claim.slot and c.identifier == claim.identifier then return false end
        end
        if claim then db.claims[#db.claims + 1] = copy(claim) end
        if paid and paid.back then
            db.paid[paid.ref].back = paid.back
        elseif paid then
            db.paid[paid.ref] = { gang = gang, tickets = paid.tickets, at = paid.at }
        end
        for _, l in ipairs(lines) do
            db.store[gang .. ":" .. l[1] .. ":" .. l[2]] = l[3] and { gang = gang, kind = l[1], name = l[2], count = l[3] } or nil
        end
        return true
    end
    function D.DatabaseDropStore(gang) for key, l in pairs(copy(db.store)) do if l.gang == gang then db.store[key] = nil end end end
    function D.DatabaseCleanClaims(now) for i = #db.claims, 1, -1 do if db.claims[i].till > 0 and db.claims[i].till <= now then table.remove(db.claims, i) end end end
    function D.DatabaseWorkers() return { { identifier = "char9", firstname = "Nina", lastname = "Vale", job = "council", job_grade = 3 } } end
    function D.DatabaseLastDone() return {} end
    function D.DatabaseName(identifier) return world.names[identifier] end
    function D.DatabaseCleanHistory() return 0 end
    function D.DatabaseCards(identifier) pause() return copy(db.cards[identifier] or {}) end
    function D.DatabaseSetCard(identifier, item, count)
        db.cards[identifier] = db.cards[identifier] or {}
        db.cards[identifier][item] = count > 0 and count or nil
    end
    return D
end

--@ raven_garage as far as the gangs know it. It does what its own tests say it does
local function garage()
    local G = {}
    local cars = world.garage.cars
    local function tell(what, plate, car, group, info)
        info.plate, info.group, info.name, info.engine = plate, group, car.name, 90
        for _, fn in ipairs(world.events["raven_garage:group"] or {}) do fn(what, info) end
    end
    local function row(plate, car)
        return { plate = plate, model = 1, name = car.name, type = "car", garageLabel = "Legion", state = car.state or "garage", owner = car.owner, given = car.owner == car.group, by = car.by, holder = car.holder, holderName = car.holder, engine = 90 }
    end
    function G.groupsReady() return world.garage.ready end
    function G.groupVehicles(_, group)
        local out = {}
        for plate, car in pairs(cars) do if car.group == group then out[#out + 1] = row(plate, car) end end
        table.sort(out, function(a, b) return a.plate < b.plate end)
        return out
    end
    function G.groupCount(_, group) return #G.groupVehicles(nil, group) end
    function G.groupChoices(_, identifier)
        local out = {}
        for plate, car in pairs(cars) do if car.owner == identifier and not car.group then out[#out + 1] = row(plate, car) out[#out].lend, out[#out].give = true, "Rented" end end
        return out
    end
    function G.groupPut(_, plate, group, identifier, opts)
        local car = cars[plate]
        if not car or car.owner ~= identifier or car.group then return false, "Not yours" end
        car.group, car.by, car.owner = group, opts.name, opts.give and group or identifier
        tell("put", plate, car, group, { identifier = identifier, by = opts.name, given = opts.give })
        return true
    end
    function G.groupBack(_, plate, group, to, opts)
        local car = cars[plate]
        if not car or car.group ~= group then return false, "Not here" end
        local given = car.owner == group
        if given and car.state and not opts.force then return false, "Not stored" end
        car.group, car.holder, car.owner = nil, nil, given and to or car.owner
        tell("back", plate, car, group, { identifier = car.owner, by = opts.name, given = given, reason = opts.reason })
        return true
    end
    function G.newPlate() world.garage.made = (world.garage.made or 0) + 1 return "NEW " .. world.garage.made end
    function G.addVehicle(_, owner, plate, model, kind, place)
        if world.garage.jam or cars[plate] then return false end
        cars[plate] = { owner = owner, name = model, type = kind, place = place }
        return true
    end
    function G.getVehicle(_, plate) return copy(cars[plate]) end
    function G.removeVehicle(_, plate) local car = cars[plate] cars[plate] = nil tell("gone", plate, car, car.group, {}) return true end
    function G.out(plate, identifier)
        local car = cars[plate]
        car.state, car.holder = "out", identifier
        tell("out", plate, car, car.group, { identifier = identifier, by = identifier, place = "Legion" })
    end
    return G
end

--@ raven_vault, raven_squad, raven_radiolist and raven_playersname as far as the gangs know them
local function vaults()
    --@ The game stops a script that asks for an export which is not there
    local V = setmetatable({}, { __index = function(_, name) error("No such export " .. name .. " in resource raven_vault") end })
    if world.vault.old then return V end
    function V.groupKinds() return world.vault.kinds end
    function V.groupVaults(_, group)
        if world.vault.mute then return nil end
        local out = {}
        for key in pairs(world.vault.kinds) do
            local used = world.vault.used[group .. key] or 0
            out[#out + 1] = { key = key, id = key .. ":" .. group, empty = used == 0, used = used, capacity = 100, slotsUsed = used, slots = 10 }
        end
        table.sort(out, function(a, b) return a.key < b.key end)
        return out
    end
    function V.dropGroup(_, group)
        if world.vault.mute then return false end
        world.vault.dropped = group
        return true
    end
    function V.getHistory(_, id, before)
        world.vault.asked = { id, before }
        world.vault.reads = (world.vault.reads or 0) + 1
        local out, page = {}, world.vault.page or 30
        for n = (before > 0 and before or #world.vault.lines + 1) - 1, 1, -1 do
            local line = world.vault.lines[n]
            if #out < page then out[#out + 1] = { n = n, at = n, identifier = line[1], name = line[2], act = line[3], kind = 1, item = "bread", amount = 1 } end
        end
        return out, page
    end
    function V.openVault(_, player, key, id) world.vault.opened = { player, key, id } return true end
    return V
end

local function squads()
    local S = {}
    local list = world.squad.list
    function S.createSquad(_, name, options)
        if list[name] or world.squad.mute then return false end
        list[name] = { label = options.label, color = options.color, like = options.like, members = {} }
        return true
    end
    function S.removeSquad(_, name) local was = list[name] list[name] = nil return was ~= nil end
    function S.addMember(_, name, player) if not list[name] then return false end list[name].members[player] = true return true end
    function S.removeMember(_, name, player) if not list[name] then return false end list[name].members[player] = nil return true end
    return S
end

local function radios()
    local R = {}
    local radio = world.radio
    function R.allowChannel(_, player, channel, value) radio.may[player .. ":" .. channel] = value ~= false or nil return true end
    function R.getChannel(_, player) return radio.on[player] or 0 end
    function R.setChannel(_, player, channel)
        if channel > 0 and not radio.may[player .. ":" .. channel] then return false end
        radio.on[player] = channel > 0 and channel or nil
        return true
    end
    return R
end

local function tags()
    return { set = function(_, player, options) world.tags[player] = options.tag and options.tag .. (options.color or "") or nil return true end }
end

local function bank()
    local account = world.account
    return {
        getBalance = function(_, name) return account.money[name] end,
        remove = function(_, name, amount, options)
            account.asked = (account.asked or 0) + 1
            while account.stuck do Wait(0) end
            if account.jam then return false, account.jam end
            if account.refs[options.ref] then return true, account.refs[options.ref] end
            if (account.money[name] or 0) < amount then return false, "no_money" end
            account.money[name] = account.money[name] - amount
            account.refs[options.ref] = amount
            account.note = options.note
            return true, 1
        end,
    }
end

local function mapOf(id)
    local squad, out = world.squad.list["gang:" .. id], {}
    for player in pairs(squad and squad.members or {}) do out[#out + 1] = player end
    table.sort(out)
    return squad and squad.label .. table.concat(out, " ") or nil
end

local NOW <const> = 1800000000
local real_time = os.time

local function person(name, more)
    local p = { name = name, sex = "m", job = "unemployed", grade = 0, x = 0.0, items = {}, weapons = {}, bank = 0 }
    for k, v in pairs(more or {}) do p[k] = v end
    return p
end

---@param players table { [player id] = person }, the identifier is "char" and the id
local function boot(players, change, db)
    world = { players = players, db = db or {}, events = {}, exported = {}, sent = {}, timers = {}, threads = {}, clock = NOW, ms = 100000, cheats = {}, said = {}, logs = {}, told = {}, names = {} }
    os.time = function(day) return day and real_time(day) or world.clock end
    source = nil
    Citizen, Config = nil, nil
    GetCurrentResourceName = function() return "raven_gangsystem" end
    GetInvokingResource = function() return "other" end
    world.convars = { web_baseUrl = "gangs-abc123.users.cfx.re" }
    GetConvar = function(name, fallback) return world.convars[name] or fallback end
    world.account = { state = "started", money = {}, refs = {} }
    SetHttpHandler = function(fn) world.http = fn end
    GetResourcePath = function() return "/res" end
    SaveResourceFile = function(_, path, data) if world.full then return false end world.db.stored[path] = data return 1 end
    LoadResourceFile = function(_, path) return world.db.stored[path] end
    os.remove = function(path) path = path:gsub("^/res/", "") local was = world.db.stored[path] world.db.stored[path] = nil return was ~= nil or nil end
    world.garage = { state = "started", ready = true, cars = db and db.cars_there or {} }
    world.vault = { state = db and db.vault_state or "started", kinds = { gang = { label = "Gang vault", icon = "users", levels = 4 }, gang_boss = { label = "Leaders' vault", levels = 4 } }, used = {}, lines = {} }
    world.squad, world.radio, world.tags = { state = "started", list = {} }, { state = "started", may = {}, on = {} }, {}
    local states = { raven_garage = world.garage, raven_vault = world.vault, raven_squad = world.squad, raven_radiolist = world.radio, raven_banking = world.account }
    GetResourceState = function(name) return states[name] and states[name].state or (name == "raven_logs" or name == "raven_playersname") and "started" or "missing" end
    AddEventHandler = function(name, fn)
        world.events[name] = world.events[name] or {}
        table.insert(world.events[name], fn)
    end
    RegisterNetEvent = AddEventHandler
    TriggerEvent = function(name, ...) world.told[#world.told + 1] = { name:match(":(.+)$"), ... } end
    TriggerClientEvent = function(event, playerId, ...) world.sent[#world.sent + 1] = { event:match(":(.+)$"), playerId, ... } end
    TriggerLatentClientEvent = function(event, playerId, _, ...) TriggerClientEvent(event, playerId, ...) end
    GetGameTimer = function() return world.ms end
    GetPlayerPed = function(id) return world.players[id] and id + 100 or 0 end
    GetEntityCoords = function(ped)
        return setmetatable({ x = world.players[ped - 100].x }, { __sub = function(a, b) return setmetatable({}, { __len = function() return math.abs(a.x - b.x) end }) end })
    end
    GetEntityHealth = function() return 200 end
    GetPlayerRoutingBucket = function(id) return world.players[id].bucket or 0 end
    Player = function() return { state = {} } end
    local saved = world.db.json or {}
    world.db.json = saved
    json = {
        encode = function(value) saved[#saved + 1] = copy(value) return "json" .. #saved end,
        decode = function(text) return copy((world.json or saved)[tonumber(text:match("%d+") or 0)]) end,
    }
    Console = {
        warning = function(_, text, ...) world.said[#world.said + 1] = text:format(...) end,
        error = function(_, text, ...) world.said[#world.said + 1] = "ERROR " .. text:format(...) end,
        cheat = function(_, text, ...) world.cheats[#world.cheats + 1] = text:format(...) end,
        info = function() end,
        loaded = function(count, what) world.loaded = { count, what } end,
    }
    CreateThread = function(fn)
        local thread = coroutine.create(fn)
        assert(coroutine.resume(thread))
        if coroutine.status(thread) ~= "dead" then world.threads[#world.threads + 1] = thread end
    end
    Wait = function() coroutine.yield() end
    SetTimeout = function(_, fn) world.timers[#world.timers + 1] = fn end
    local ESX = {
        GetPlayerFromId = function(id)
            local p = world.players[id]
            return p and {
                dropping = p.dropping,
                get = function(key) return p[key] end,
                getAccount = function() return { money = p.bank } end,
                removeAccountMoney = function(_, amount) p.bank = p.bank - amount end,
                addAccountMoney = function(_, amount) if p.jam then return false end p.bank = p.bank + amount return true end,
                addInventoryItem = function(item, count) p.items[item] = (p.items[item] or 0) + (p.jam and math.min(p.jam, count) or count) end,
                canCarryItem = function(_, count) return count <= (p.room or 1000) end,
                hasWeapon = function(name) return p.weapons[name] ~= nil end,
                addWeapon = function(name, ammo) if not p.jam then p.weapons[name] = ammo end end,
                removeInventoryItem = function(item, count) p.items[item] = p.items[item] - count end,
                setJob = function(name, grade) p.job, p.grade = name, grade end,
            }
        end,
        GetExtendedPlayers = function() local out = {} for id in pairs(world.players) do out[#out + 1] = id end return out end,
        GetJobs = function() return { council = { label = "Council", grades = { ["0"] = { label = "Clerk" }, ["3"] = { label = "Chair" } } } } end,
        DoesJobExist = function() return true end,
        GetItems = function() return { bread = {}, scrap = {}, token = {} } end,
        GetConfig = function() return { { name = "money" }, { name = "bank" }, { name = "black_money" } } end,
        GetWeaponFromHash = function(name) return name:find("^WEAPON_") and { name = name } or nil end,
    }
    exports = setmetatable({}, {
        __call = function(_, name, fn) world.exported[name] = fn end,
        __index = function(_, name)
            local others = { raven_garage = garage, raven_vault = vaults, raven_squad = squads, raven_radiolist = radios, raven_playersname = tags, raven_banking = bank }
            if others[name] then return others[name]() end
            if name == "raven_logs" then return { log = function(_, entry) world.logs[#world.logs + 1] = entry end } end
            return {
                getSharedObject = function() return ESX end,
                secureEvent = function(_, event, given, run) world.events[event] = { run } world.limits = world.limits or {} world.limits[event:match(":(.+)$")] = given.payload return true end,
                getIdentifier = function(_, id) return world.players[id] and "char" .. (world.players[id].char or id) end,
                getName = function(_, id) return world.players[id].name end,
                getJob = function(_, id) return { name = world.players[id].job, grade = world.players[id].grade } end,
                isAdmin = function(_, id) return world.players[id].admin == true end,
                getItemCount = function(_, id, item) return world.players[id].items[item] or 0 end,
                getItemCounts = function(_, id, items)
                    local out = {}
                    for _, item in ipairs(items) do out[item] = world.players[id].items[item] or 0 end
                    return out
                end,
                report = function(_, ...)
                    if not world.reports then error("No such export report in resource raven_core") end
                    if world.held then return false end
                    world.reports[#world.reports + 1] = { ... }
                    return true
                end,
                isReady = function() return not world.early end,
                meetsRequirement = function(_, id, need) return need.job == world.players[id].job end,
            }
        end,
    })
    for _, path in ipairs({
        "raven_lib/shared/domain/notice.lua", "raven_lib/adapters/hooks.lua", "raven_gangsystem/config/config.general.lua", "raven_gangsystem/config/config.fields.lua", "raven_gangsystem/config/config.logo.lua", "raven_gangsystem/config/config.members.lua",
        "raven_gangsystem/config/config.council.lua", "raven_gangsystem/config/config.story.lua", "raven_gangsystem/config/config.garage.lua", "raven_gangsystem/config/config.vault.lua", "raven_gangsystem/config/config.together.lua",
        "raven_gangsystem/config/config.shop.lua", "raven_gangsystem/config/config.welfare.lua", "raven_gangsystem/config/config.ranking.lua", "raven_gangsystem/config/config.types.lua", "raven_gangsystem/config/types/family.lua", "raven_gangsystem/config/types/gang.lua",
        "raven_gangsystem/config/types/lady.lua", "raven_gangsystem/config/types/mc.lua", "raven_gangsystem/config/config.locale.lua", "raven_gangsystem/config/config.events.lua",
        "raven_gangsystem/shared/domain/limits.lua", "raven_gangsystem/shared/domain/text.lua", "raven_gangsystem/shared/domain/goods.lua", "raven_gangsystem/shared/domain/welfare.lua", "raven_gangsystem/shared/domain/ranking.lua", "raven_gangsystem/shared/domain/fields.lua", "raven_gangsystem/shared/domain/kinds.lua", "raven_gangsystem/shared/domain/deeds.lua", "raven_gangsystem/shared/domain/council.lua", "raven_gangsystem/shared/domain/story.lua", "raven_gangsystem/shared/domain/cars.lua",
        "raven_gangsystem/shared/domain/logo.lua", "raven_gangsystem/shared/domain/window.lua", "raven_gangsystem/config/functions/config.framework.server.lua", "raven_gangsystem/config/functions/config.functions.server.lua", "raven_gangsystem/config/functions/config.garage.server.lua",
        "raven_gangsystem/config/functions/config.vault.server.lua", "raven_gangsystem/config/functions/config.together.server.lua",
        "raven_gangsystem/config/functions/config.bank.server.lua", "raven_gangsystem/shared/domain/sign.lua", "raven_gangsystem/config/functions/config.logos.server.lua",
        "raven_gangsystem/shared/domain/book.lua", "raven_gangsystem/shared/domain/rules.lua", "raven_gangsystem/shared/domain/vault.lua", "raven_gangsystem/shared/domain/together.lua",
    }) do
        load_module(path)
    end
    for name, fn in pairs(database(world.db)) do Config[name] = fn end
    if change then change(Config) end
    for _, name in ipairs({ "state", "wishes", "logos", "views", "cards", "stories", "cars", "vault", "together", "goods", "shop", "welfare", "ranking", "rewards", "market", "gangs", "council", "clock", "main", "exports" }) do
        load_module("raven_gangsystem/server/" .. name .. ".lua")
    end
    world.sent = {}
end

local notice

--@ What a player gets back: the value, or nil and the key of the text
local function call(event, player, what, ...)
    notice = RavenNotice.new(Config.Locale)
    world.asked = (world.asked or 0) + 1
    local id = world.asked
    local args = table.pack(...)
    CreateThread(function()
        world.events["raven_gangsystem:" .. event][1](player, id, what, table.unpack(args, 1, args.n))
    end)
    for _, s in ipairs(world.sent) do
        if s[1] == "answer" and s[2] == player and s[3] == id then
            return s[4] or nil, type(s[5]) == "number" and notice.key(s[5]) or s[5]
        end
    end
end

local function act(...) return call("act", ...) end
local function look(...) return call("look", ...) end

local function run(times)
    for _ = 1, times or 20 do
        local list = world.threads
        world.threads = {}
        for _, thread in ipairs(list) do
            assert(coroutine.resume(thread))
            if coroutine.status(thread) ~= "dead" then world.threads[#world.threads + 1] = thread end
        end
    end
end

local function timers()
    local list = world.timers
    world.timers = {}
    for _, fn in ipairs(list) do CreateThread(fn) end
end

local function sent(event, player)
    local out = {}
    for _, s in ipairs(world.sent) do
        if s[1] == event and (not player or s[2] == player) then out[#out + 1] = { table.unpack(s, 3) } end
    end
    return out
end

local function found(leader, fields)
    local id, why = world.exported.create({ type = "gang", tier = "A", name = "The Hawks", tag = "HWK", table.unpack(fields or {}) }, leader)
    assert(id, why)
    return id
end

local function memberNo(gang, name)
    for id, member in pairs(GangState.book.gangs[gang].members) do
        if member.name == name then return id end
    end
end

local function join(gang, inviter, player)
    local ok, why = act(inviter, "invite", gang, player)
    if not ok then return nil, why end
    return act(player, "answer", true)
end

local PEOPLE <const> = function()
    return { person("Ann"), person("Bob"), person("Cat", { sex = "f" }), person("Dan"), [9] = person("Nina", { job = "council", grade = 3, x = 500.0 }), [10] = person("Root", { admin = true }) }
end

test("the_default_config_has_no_mistakes", function()
    boot(PEOPLE())
    eq({ world.loaded, world.said, GangState.problems }, { { 0, "gangs" }, {}, {} })
end)

test("a_gang_is_founded_and_saved_with_its_leader", function()
    boot(PEOPLE())
    local id = found(1)
    local info = world.exported.getGang(1)
    eq({ info.id, info.tag, info.rankName, info.isLeader, info.members }, { id, "HWK", "leader", true, 1 })
    eq(world.exported.getGang("char1").id, id)
    local row = world.db.members[memberNo(id, "Ann")]
    eq({ row.rank, row.slot, world.db.gangs[id].name }, { "leader", "", "The Hawks" })
    eq({ world.exported.create({ type = "gang", name = "the  hawks", tag = "AAA" }, 2) }, { false, "name_taken" })
    eq({ world.exported.create({ type = "gang", name = "Other", tag = "hwk" }, 2) }, { false, "tag_taken" })
    eq({ world.exported.create({ type = "gang", name = "Other", tag = "OTH" }, 1) }, { false, "in_other" })
end)

test("the_gangs_of_somebody_now_and_before_are_there_for_other_scripts", function()
    boot(PEOPLE())
    local id = found(1)
    act(1, "invite", id, 2)
    act(2, "answer", true)
    local now = world.exported.getPast("char2")
    eq({ #now.now, now.now[1].id, now.now[1].tag, now.now[1].rankName, now.now[1].joined ~= nil, now.past }, { 1, id, "HWK", "member", true, {} })
    eq((world.exported.removeMember(id, "char2", "too loud", nil, "Rules")), true)
    local after = world.exported.getPast("char2")
    local old = after.past[1]
    eq({ #after.now, #after.past, old.id, old.name, old.why, old.reason, old.left ~= nil }, { 0, 1, id, "The Hawks", "kicked", "too loud", true })
    eq({ world.exported.getPast(nil), world.exported.getPast("nobody") }, { nil, { now = {}, past = {} } })
    GangState.ready = false
    eq(world.exported.getPast("char2"), nil)
end)

test("an_invitation_needs_a_yes_and_is_checked_again", function()
    boot(PEOPLE())
    local id = found(1)
    eq({ act(1, "invite", id, 2) }, { true })
    eq({ sent("invited", 2)[1][2], world.exported.getGang(2) }, { "Ann", nil })
    eq({ act(1, "invite", id, 2) }, { nil, "asked_already" })
    eq({ act(2, "answer", true) }, { true })
    eq({ world.exported.getGang(2).rankName, world.exported.areTogether(1, 2) }, { "member", true })
    eq({ act(2, "answer", true) }, { nil, "invite_over" })
    eq({ act(1, "invite", id, 3) }, { true })
    world.ms = world.ms + 60000
    eq({ act(3, "answer", true) }, { nil, "invite_over" })
    act(1, "invite", id, 3)
    eq({ act(3, "answer", false) }, { true })
    eq({ act(1, "invite", id, 3) }, { nil, "said_no" })
    eq({ act(1, "invite", id, 9) }, { nil, "too_far" })
    eq({ act(1, "invite", id, 1) }, { nil, "yourself" })
    eq({ act(4, "invite", id, 3) }, { nil, "no_gang" })
end)

test("a_no_is_forgotten_once_it_does_not_count_any_more", function()
    boot(PEOPLE())
    local id = found(1)
    act(1, "invite", id, 3)
    act(3, "answer", false)
    world.ms = world.ms + 60000
    eq({ act(1, "invite", id, 2) }, { true })
    act(2, "answer", false)
    local kept, seen = nil, {}
    local function dig(value)
        if seen[value] then return end
        seen[value] = true
        if type(value) == "table" then
            for _, inner in pairs(value) do
                if type(inner) == "function" or type(inner) == "table" then dig(inner) end
            end
            return
        end
        for i = 1, debug.getinfo(value, "u").nups do
            local name, inner = debug.getupvalue(value, i)
            if name == "refused" then
                kept = inner
            elseif type(inner) == "function" or type(inner) == "table" and name == "ACT" or name == "list" then
                dig(inner)
            end
        end
    end
    dig(world.events["raven_gangsystem:act"])
    local count = 0
    for _ in pairs(kept) do count = count + 1 end
    eq(count, 1)
end)

test("an_invitation_dies_with_the_right_of_who_sent_it", function()
    boot(PEOPLE())
    local id = found(1)
    join(id, 1, 2)
    eq({ act(2, "invite", id, 3) }, { true })
    eq({ act(1, "kick", id, memberNo(id, "Bob")) }, { true })
    eq({ act(3, "answer", true) }, { nil, "no_member" })
    eq(world.exported.getGang(3), nil)
end)

test("two_at_once_can_not_take_the_last_place", function()
    boot(PEOPLE(), function(config) config.Features.reserve = false end)
    local id = world.exported.create({ type = "gang", tier = "A", name = "Small", tag = "SML", most = 2 }, 1)
    act(1, "invite", id, 2)
    act(1, "invite", id, 3)
    world.slow = true
    act(2, "answer", true)
    act(3, "answer", true)
    run()
    eq({ GangState.book.gangs[id].main, #world.exported.getMembers(id) }, { 2, 2 })
    eq({ world.exported.getGang(2) ~= nil, world.exported.getGang(3) }, { true, nil })
end)

test("two_gangs_at_once_can_not_take_the_same_player", function()
    boot(PEOPLE())
    local a = found(1)
    local b = world.exported.create({ type = "gang", name = "Second", tag = "SEC" }, 2)
    world.slow = true
    CreateThread(function() world.exported.addMember(a, 3) end)
    CreateThread(function() world.exported.addMember(b, 3) end)
    run()
    eq({ #GangState.book:of("char3"), world.exported.getGang(3).id }, { 1, a })
end)

test("members_only_manage_who_is_below_them", function()
    boot(PEOPLE())
    local id = found(1)
    join(id, 1, 2)
    join(id, 1, 3)
    local ann, bob, cat = memberNo(id, "Ann"), memberNo(id, "Bob"), memberNo(id, "Cat")
    eq({ act(2, "kick", id, cat) }, { nil, "no_right" })
    eq({ act(1, "rank", id, bob, 2) }, { true })
    eq({ act(2, "rank", id, cat, 2) }, { nil, "too_high" })
    eq({ act(2, "rank", id, cat, 1) }, { nil, "bad_rank" })
    eq({ act(2, "rank", id, bob, 3) }, { nil, "too_high" })
    eq({ act(2, "kick", id, ann) }, { nil, "too_high" })
    eq({ act(2, "lead", id, cat) }, { nil, "only_leader" })
    eq({ act(2, "ranks", id, {}) }, { nil, "only_leader" })
    eq({ act(2, "disband", id, "HWK") }, { nil, "only_leader" })
    eq({ act(2, "kick", id, cat, "Talks too much") }, { true })
    eq({ world.db.past[1].reason, world.db.past[1].wait }, { "Talks too much", NOW + 7 * 86400 })
end)

test("who_left_waits_and_the_council_ends_it", function()
    boot(PEOPLE())
    local id = found(1)
    join(id, 1, 2)
    eq({ act(1, "leave", id) }, { nil, "leader_stays" })
    eq({ act(2, "leave", id) }, { true })
    eq({ world.exported.getWait(2), world.exported.getGang(2) }, { NOW + 14 * 86400, nil })
    eq({ act(1, "invite", id, 2) }, { nil, "must_wait" })
    local waits = look(9, "waits")
    eq({ #waits, waits[1].name, waits[1].identifier }, { 1, "Bob", nil })
    eq({ act(2, "o_wait", waits[1].key) }, { nil, "no_council" })
    eq(#world.cheats, 1)
    eq({ act(9, "o_wait", waits[1].key) }, { true })
    eq({ join(id, 1, 2) }, { true })
end)

test("the_core_hears_of_somebody_outside_the_council_and_the_console_when_it_does_not", function()
    boot(PEOPLE())
    world.reports = {}
    act(2, "o_wait", "x")
    eq({ world.reports, #world.cheats }, { { { 2, "gangsystem", "asked the council for o_wait without being in it" } }, 0 })
    world.held = true
    act(2, "o_wait", "x")
    eq({ #world.reports, #world.cheats }, { 1, 0 })
    world.clock = world.clock + 60
    act(2, "o_wait", "x")
    act(2, "o_wait", "x")
    eq({ #world.reports, #world.cheats }, { 1, 1 })
    act(3, "o_wait", "x")
    eq(#world.cheats, 2)
    Config.FrameworkFlag = nil
    world.clock = world.clock + 60
    act(2, "o_wait", "x")
    eq({ #world.reports, #world.cheats }, { 1, 3 })
end)

test("the_lead_moves_and_there_is_always_one", function()
    boot(PEOPLE())
    local id = found(1)
    join(id, 1, 2)
    eq({ act(1, "lead", id, memberNo(id, "Bob")) }, { true })
    eq({ world.exported.getGang(2).isLeader, world.exported.getGang(1).rankName, GangState.book.gangs[id].leader.name }, { true, "deputy", "Bob" })
    eq({ act(1, "lead", id, memberNo(id, "Ann")) }, { nil, "only_leader" })
end)

test("reserves_have_places_and_rights_of_their_own", function()
    boot(PEOPLE())
    local id = found(1)
    join(id, 1, 2)
    local bob = memberNo(id, "Bob")
    act(1, "rank", id, bob, 2)
    eq({ act(1, "reserve", id, bob, true) }, { true })
    eq({ world.exported.getGang(2).rankName, world.exported.hasRight(2, "invite"), GangState.book.gangs[id].spare }, { "member", false, 1 })
    eq({ act(1, "rank", id, bob, 2) }, { nil, "is_reserve" })
    eq({ act(2, "invite", id, 3) }, { nil, "no_right" })
    eq({ act(1, "reserve", id, bob, false) }, { true })
    eq({ act(1, "reserve", id, memberNo(id, "Ann"), true) }, { nil, "is_leader" })
end)

test("marks_for_the_council_are_not_in_the_history_of_the_gang", function()
    boot(PEOPLE(), function(config)
        config.Marks.watched = { label = "Watched", color = "plain", who = "council" }
        config.History.page = 1
    end)
    local id = found(1)
    act(9, "o_edit", id, { marks = { "blacklist" } })
    act(9, "o_edit", id, { marks = { "blacklist", "watched" } })
    local page = look(1, "history", id)
    eq(page.rows, {})
    page = look(1, "history", id, nil, page.more)
    eq({ #page.rows, page.rows[1].before, page.rows[1].after }, { 1, nil, "blacklist" })
    eq({ look(9, "history", id).rows[1].after, look(9, "log").rows[1].after }, { "blacklist, watched", "blacklist, watched" })
end)

test("being_here_is_saved_on_the_way_in_and_when_the_server_stops", function()
    boot(PEOPLE())
    local id = found(1)
    join(id, 1, 2)
    local ann, bob = memberNo(id, "Ann"), memberNo(id, "Bob")
    local db = world.db
    db.members[ann].seen, db.members[bob].seen = 5, 5
    boot(PEOPLE(), nil, db)
    timers()
    eq({ db.members[ann].seen, db.members[bob].seen }, { NOW, NOW })
    world.clock = NOW + 7200
    world.events["esx:playerDropped"][1](2)
    world.clock = NOW + 7230
    for _, fn in ipairs(world.events["onResourceStop"]) do fn("other") end
    eq(db.members[ann].seen, NOW)
    for _, fn in ipairs(world.events["onResourceStop"]) do fn("raven_gangsystem") end
    eq({ db.members[ann].seen, db.members[bob].seen }, { NOW + 7230, NOW + 7230 })
end)

test("the_limits_of_an_event_grow_with_the_config", function()
    boot(PEOPLE())
    eq({ world.limits.act.entries, world.limits.act.string }, { 184, 1024 })
    boot(PEOPLE(), function(config)
        for i = 1, 40 do config.Rights[#config.Rights + 1] = { group = "x", name = "right" .. i } end
        config.NoticeLength = 500
    end)
    eq({ world.limits.act.entries >= 6 * 50, world.limits.act.string >= 2000 }, { true, true })
end)

test("wrong_numbers_and_places_give_nobody_more", function()
    boot(PEOPLE(), function(config)
        config.Council.at = { coords = { x = 0.0 }, radius = 30.0 }
        config.Wait.kick = "seven"
        config.Tag.most = 40
        config.Defaults.most = "1"
    end)
    eq({ #GangState.problems > 3, Config.Wait.kick, Config.Tag.most }, { true, 14, 4 })
    eq({ look(9, "waits") }, { nil, "council_place" })
    eq({ world.exported.create({ type = "gang", name = "Any", tag = "ANY" }, 1) }, { false, "type_full" })
    eq({ GangLimits.places(nil), GangLimits.places({}) }, { nil, nil })
    eq(#GangLimits.places({ { coords = { x = 1.0 } }, { radius = 3.0 } }), 1)
    eq(#GangLimits.places("everywhere"), 0)
end)

test("wrong_numbers_for_logos_never_make_them_free_or_larger", function()
    boot(PEOPLE(), function(config)
        config.Logo = { side = 256, least = 400, size = 99999, price = -5, from = "bnak", days = "week", hourly = 0 }
    end)
    local L = Config.Logo
    eq({ L.side, L.least, L.size, L.price, L.from, L.days, L.hourly }, { 256, 256, 512, 25000, "gang", 7, 10 })
    eq(#GangState.problems >= 6, true)
end)

test("items_never_go_to_another_character_of_the_player", function()
    boot(PEOPLE(), function(config)
        config.Features.cards = true
        config.Defaults.cards = { gang_card = 1 }
    end)
    world.slow = true
    CreateThread(function() world.exported.create({ type = "gang", tier = "A", name = "The Hawks", tag = "HWK" }, 1) end)
    for _ = 1, 40 do
        if next(world.db.members) then break end
        run(1)
    end
    world.players[1].char = 77
    for _, fn in ipairs(world.events["esx:playerLoaded"]) do CreateThread(function() fn(1) end) end
    run(60)
    eq({ world.players[1].items.gang_card or 0, world.db.cards.char1 }, { 0, nil })
end)

test("only_the_character_who_asked_pays_for_a_gang", function()
    boot(PEOPLE(), function(config)
        config.Features.create = true
        config.Create.price = 500
    end)
    world.players[1].bank = 900
    world.slow = true
    CreateThread(function() world.exported.create({ type = "gang", tier = "A", name = "First", tag = "ONE" }, 2) end)
    CreateThread(function() world.events["raven_gangsystem:act"][1](1, 900, "create", { type = "gang", name = "Second", tag = "TWO" }) end)
    world.players[1].char = 77
    for _, fn in ipairs(world.events["esx:playerLoaded"]) do CreateThread(function() fn(1) end) end
    run(60)
    eq({ world.players[1].bank, world.exported.getGang(1), world.exported.findGang("TWO"), world.exported.findGang("ONE") ~= nil }, { 900, nil, nil, true })
end)

test("the_longest_wait_counts_before_and_after_a_restart", function()
    boot(PEOPLE())
    local id = found(1)
    join(id, 1, 2)
    act(2, "leave", id)
    act(9, "o_add", id, 2)
    act(1, "kick", id, memberNo(id, "Bob"))
    eq(world.exported.getWait(2), NOW + 14 * 86400)
    boot(PEOPLE(), nil, world.db)
    eq(world.exported.getWait(2), NOW + 14 * 86400)
end)

test("bringing_a_gang_back_keeps_to_the_most_of_its_type", function()
    boot(PEOPLE(), function(config) config.Defaults.most = 1 end)
    local id = found(1)
    eq({ world.exported.disband(id) }, { true })
    assert(world.exported.create({ type = "gang", name = "Other", tag = "OTH" }, 2))
    eq({ world.exported.restore(id) }, { false, "type_full" })
end)

test("new_protection_is_not_ended_with_the_old_one", function()
    boot(PEOPLE())
    local a, b = found(1), nil
    b = assert(world.exported.create({ type = "gang", name = "Other", tag = "OTH" }, 2))
    world.exported.protect(a, NOW + 60)
    world.exported.protect(b, NOW + 60)
    world.clock = NOW + 100
    local other
    world.onSet = function(which)
        world.onSet = nil
        other = which == a and b or a
        GangState.book.gangs[other].protect = NOW + 9000
    end
    run(2)
    eq({ other ~= nil, GangState.book.gangs[other].protect, world.exported.isProtected(other) }, { true, NOW + 9000, true })
end)

test("a_filter_that_does_not_exist_reads_nothing", function()
    boot(PEOPLE())
    local id = found(1)
    Config.DatabaseHistory = function() error("asked") end
    eq({ look(1, "history", id, "x") }, { { rows = {}, more = false } })
end)

test("protection_and_marks_that_are_off_are_not_in_the_exports", function()
    boot(PEOPLE(), function(config) config.Features.protect, config.Features.marks = false, false end)
    local id = found(1)
    GangState.book.gangs[id].marks, GangState.book.gangs[id].protect = { blacklist = true }, NOW + 500
    local info = world.exported.getInfo(id)
    eq({ info.protected, info.marks }, { nil, {} })
    eq({ world.exported.protect(id, NOW + 900) }, { false, "cannot" })
end)

test("without_the_feature_nobody_is_a_reserve", function()
    boot(PEOPLE())
    local id = found(1)
    join(id, 1, 2)
    act(1, "reserve", id, memberNo(id, "Bob"), true)
    boot(PEOPLE(), function(config) config.Features.reserve = false end, world.db)
    local gang = GangState.book.gangs[id]
    eq({ gang.main, gang.spare, world.exported.getGang(2).reserve, world.exported.hasRight(2, "invite") }, { 2, 0, false, true })
    boot(PEOPLE(), nil, world.db)
    eq({ GangState.book.gangs[id].spare, world.exported.getGang(2).reserve }, { 1, true })
end)

test("a_tier_without_reserves_makes_them_full_members", function()
    boot(PEOPLE(), function(config) config.Defaults.tiers[5].features = { reserve = false } end)
    local id = found(1)
    join(id, 1, 2)
    act(1, "reserve", id, memberNo(id, "Bob"), true)
    eq({ world.exported.setTier(id, "F") }, { true })
    local gang = GangState.book.gangs[id]
    eq({ gang.main, gang.spare, world.db.members[memberNo(id, "Bob")].reserve }, { 2, 0, 0 })
end)

test("a_disbanded_gang_comes_back_with_who_is_free", function()
    boot(PEOPLE())
    local id = found(1)
    join(id, 1, 2)
    join(id, 1, 3)
    eq({ act(1, "disband", id, "XXX") }, { nil, "bad_confirm" })
    eq({ act(1, "disband", id, "HWK") }, { true })
    eq({ world.exported.getInfo(id), world.exported.getGang(2), #world.db.past }, { nil, nil, 3 })
    eq({ world.exported.create({ type = "gang", name = "Hawks", tag = "HWK" }, 4) }, { false, "tag_taken" })
    local other = world.exported.create({ type = "gang", name = "New", tag = "NEW" }, 1)
    assert(other)
    eq({ act(9, "o_restore", id) }, { true })
    local info = world.exported.getInfo(id)
    eq({ info.members, info.leader, #world.db.past }, { 2, "char2", 1 })
    eq(world.db.gangs[id].gone, nil)
end)

test("after_the_days_name_and_tag_are_free", function()
    boot(PEOPLE())
    local id = found(1)
    act(1, "disband", id, "HWK")
    world.clock = NOW + 8 * 86400
    run(1)
    eq({ world.db.gangs[id].removed, GangState.gone[id] }, { true, nil })
    eq({ act(9, "o_restore", id) }, { nil, "no_gang" })
    assert(world.exported.create({ type = "gang", name = "The Hawks", tag = "HWK" }, 1))
end)

test("protection_ends_by_itself", function()
    boot(PEOPLE())
    local id = found(1)
    eq({ act(9, "o_protect", id, NOW - 5) }, { nil, "bad_date" })
    eq({ act(9, "o_protect", id, NOW + 86400) }, { true })
    eq(world.exported.isProtected(id), true)
    world.clock = NOW + 86401
    run(1)
    eq({ world.exported.isProtected(id), world.db.gangs[id].protect }, { false, nil })
end)

test("the_council_has_only_the_rights_of_its_grade", function()
    boot(PEOPLE())
    local id = found(1)
    world.players[9].grade = 0
    eq({ act(9, "o_disband", id, "HWK") }, { nil, "no_right" })
    eq({ act(9, "o_edit", id, { tier = "S" }) }, { nil, "no_right" })
    eq(look(9, "office", id).gang.tag, "HWK")
    world.players[9].grade = 2
    eq({ act(9, "o_edit", id, { tier = "S", most = 30, marks = { "blacklist", "nothing" } }) }, { true })
    eq({ world.exported.getInfo(id).tier, world.exported.hasMark(id, "blacklist"), GangState.book.gangs[id].most }, { "S", true, 30 })
    eq({ act(9, "o_disband", id, "HWK") }, { nil, "no_right" })
    local log = look(9, "log")
    eq({ #log.rows, log.rows[1].council, log.rows[1].by }, { 3, true, "Nina" })
    eq({ look(1, "log") }, { nil, "no_council" })
end)

test("the_council_takes_nobody_in_for_itself", function()
    boot(PEOPLE())
    local id = found(1)
    eq({ act(9, "o_add", id, 9) }, { nil, "own_gang" })
    eq({ act(9, "o_create", { type = "gang", name = "Mine", tag = "MIN" }, 9) }, { nil, "own_gang" })
    eq(act(9, "o_add", id, 2) ~= nil, true)
    eq({ act(9, "o_add", 9999, 3) }, { nil, "no_gang" })
    eq(act(10, "o_add", id, 10) ~= nil, true)
    boot(PEOPLE(), function(config) config.Council.ownGang = true end)
    eq(act(9, "o_add", found(1), 9) ~= nil, true)
end)

test("the_council_does_not_change_its_own_gang", function()
    boot(PEOPLE())
    local id = found(1)
    world.exported.addMember(id, 9)
    eq({ act(9, "o_edit", id, { tier = "S" }) }, { nil, "own_gang" })
    eq({ act(10, "o_edit", id, { tier = "S" }) }, { true })
    act(10, "o_disband", id, "HWK")
    eq({ act(9, "o_restore", id) }, { nil, "own_gang" })
end)

test("a_leader_never_reaches_what_belongs_to_the_council", function()
    boot(PEOPLE(), function(config) config.Fields = { name = "gang", color = "gang" } end)
    local id = found(1)
    eq({ act(1, "edit", id, { tier = "S", most = 900, marks = {}, name = "Eagles" }) }, { nil, "field_council" })
    local gang = GangState.book.gangs[id]
    eq({ gang.name, gang.tier, gang.most }, { "The Hawks", "A", nil })
    eq({ act(1, "edit", id, { name = "Eagles" }), gang.name }, { true, "Eagles" })
    eq({ act(1, "edit", id, { name = "Hawks" }) }, { nil, "edited_lately" })
    eq({ act(1, "edit", id, { name = "Eagles" }) }, { nil, "same" })
    eq({ act(1, "edit", id, "x") }, { nil, "failed" })
end)

test("any_colour_as_a_code_or_only_those_of_the_list", function()
    local function gangOf(id) return GangState.book.gangs[id] end
    local function open(set)
        boot(PEOPLE(), function(config)
            config.Fields = { color = "gang" }
            config.EditHours = 0
            if set then set(config) end
        end)
        return found(1)
    end
    local id = open()
    eq({ act(1, "edit", id, { color = "#12AbEf" }), gangOf(id).color }, { true, "12abef" })
    for _, wrong in ipairs({ "#12345", "1234567", "red", "", "zzzzzz", "12abef;", 1193046, { "123456" }, true }) do
        eq({ act(1, "edit", id, { color = wrong }) }, { nil, "bad_look" })
    end
    eq({ act(9, "o_edit", id, { color = "ffffff" }), world.exported.edit(id, { color = "#000000" }), gangOf(id).color }, { true, true, "000000" })
    id = open(function(config) config.Features.colorOwn = false end)
    eq({ act(1, "edit", id, { color = "#123456" }) }, { nil, "bad_look" })
    eq({ act(9, "o_edit", id, { color = "#123456" }) }, { nil, "bad_look" })
    eq({ act(1, "edit", id, { color = "3f78c8" }), gangOf(id).color }, { true, "3f78c8" })
    id = open(function(config) config.Defaults.tiers[5].features = { colorOwn = false } end)
    eq({ act(1, "edit", id, { color = "123456" }) }, { true })
    eq({ world.exported.setTier(id, "F"), act(1, "edit", id, { color = "654321" }) }, { true, nil, "bad_look" })
end)

test("conditions_of_a_type_count_for_everybody", function()
    boot(PEOPLE())
    local id = world.exported.create({ type = "lady", name = "Roses", tag = "ROS" }, 3)
    eq({ act(3, "invite", id, 2) }, { nil, "not_fit" })
    eq({ act(9, "o_add", id, 2) }, { nil, "not_fit" })
    eq({ world.exported.addMember(id, 2) ~= false }, { true })
end)

test("ranks_and_rights_are_set_in_the_game_and_survive_a_restart", function()
    boot(PEOPLE())
    local id = found(1)
    join(id, 1, 2)
    eq({ act(1, "ranks", id, { member = { label = "Crew", rights = { "kick", "everything" } }, leader = { label = "Boss", rights = {} } }) }, { true })
    eq({ world.exported.hasRight(2, "kick"), world.exported.hasRight(2, "invite"), world.exported.hasRight(1, "invite"), world.exported.getGang(2).rankLabel }, { true, false, true, "Crew" })
    local kept = {}
    for name, entry in pairs(json.decode(world.db.gangs[id].ranks)) do kept[name] = entry end
    local db, old = world.db, json.decode
    local ranks = old(db.gangs[id].ranks)
    boot(PEOPLE(), function() json.decode = function(text) return text == "ranks" and copy(ranks) or nil end db.gangs[id].ranks = "ranks" end, db)
    eq({ world.exported.hasRight(2, "kick"), world.exported.getGang(1).rankLabel, world.loaded[1] }, { true, "Boss", 1 })
end)

test("only_people_with_the_window_open_are_told", function()
    boot(PEOPLE())
    local id = found(1)
    join(id, 1, 2)
    timers()
    world.sent = {}
    local first = look(1, "open", "mine")
    eq({ #first.own.members, first.own.members[1].identifier, first.council }, { 2, nil, 0 })
    look(4, "open", "board")
    local board = look(4, "board")
    eq({ board.whole, #board.rows }, { true, 1 })
    act(1, "rank", id, memberNo(id, "Bob"), 2)
    act(1, "notice", id, "Tonight at nine")
    world.sent = {}
    timers()
    eq({ #sent("changed", 1), #sent("changed", 2), #sent("changed", 4), #sent("board", 4), #sent("board", 1) }, { 1, 0, 0, 1, 0 })
    local change = sent("changed", 1)[1][1]
    eq({ change.head.notice.text, #change.rows, change.rows[1].rank }, { "Tonight at nine", 1, 2 })
    eq(sent("board", 4)[1][2].notice, nil)
    local again = look(4, "board", board.epoch, sent("board", 4)[1][3])
    eq({ again.whole, #again.rows }, { nil, 0 })
    fire = world.events["raven_gangsystem:close"][1]
    source = 1
    fire()
    act(1, "notice", id, "")
    world.sent = {}
    timers()
    eq(#sent("changed", 1), 0)
end)

test("who_is_out_hears_nothing_more", function()
    boot(PEOPLE())
    local id = found(1)
    join(id, 1, 2)
    look(2, "open", "mine")
    look(9, "office", id)
    act(1, "kick", id, memberNo(id, "Bob"))
    world.sent = {}
    timers()
    eq(sent("changed", 2), { { { id = id, over = true } } })
    eq(#sent("office", 9), 1)
    act(1, "notice", id, "Secret")
    world.players[9].job = "unemployed"
    world.sent = {}
    timers()
    eq({ #sent("changed", 2), #sent("office", 9) }, { 0, 0 })
    --@ The job back does not turn a view on that ended
    world.players[9].job = "council"
    act(1, "notice", id, "Another")
    world.sent = {}
    timers()
    eq(#sent("office", 9), 0)
end)

test("when_members_were_here_needs_the_right", function()
    boot(PEOPLE())
    local id = found(1)
    join(id, 1, 2)
    act(1, "ranks", id, { member = { rights = {} } })
    for _, fn in ipairs(world.events["playerDropped"]) do source = 1 fn() end
    world.players[1] = nil
    local seen = look(2, "open", "mine").own.members[1]
    eq({ seen.name, seen.on, seen.seen }, { "Ann", nil, nil })
    timers()
    eq(world.seen, 1)
    eq(look(9, "office", id).members[1].seen, NOW)
end)

test("nobody_reads_the_past_or_history_of_others", function()
    boot(PEOPLE())
    local id = found(1)
    join(id, 1, 2)
    act(2, "leave", id)
    eq({ look(4, "history", id) }, { nil, "no_right" })
    eq(#look(1, "history", id, "people").rows, 2)
    eq(#look(1, "history", id).rows, 3)
    eq({ look(1, "past", "player", 2) }, { nil, "no_right" })
    local own = look(2, "past", "me")
    eq({ #own.rows, own.rows[1].tag, own.wait.till }, { 1, "HWK", NOW + 14 * 86400 })
    eq(#look(9, "past", "player", 2).rows, 1)
    eq({ look(1, "office", id) }, { nil, "no_council" })
end)

test("the_board_hides_marks_of_the_council", function()
    boot(PEOPLE(), function(config) config.Marks.watched = { label = "Watched", who = "council" } end)
    local id = found(1)
    act(9, "o_edit", id, { marks = { "blacklist", "watched" } })
    eq(look(4, "board").rows[1].marks, { "blacklist" })
    eq(look(9, "board").rows[1].marks, { "blacklist", "watched" })
end)

test("cards_come_once_and_go_when_somebody_leaves", function()
    boot(PEOPLE(), function(config)
        config.Features.cards = true
        config.Defaults.cards = { gang_card = 1 }
    end)
    local id = found(1)
    join(id, 1, 2)
    eq({ world.players[1].items.gang_card, world.players[2].items.gang_card }, { 1, 1 })
    world.players[2].items.gang_card = 0
    GangCards.settle("char2")
    eq(world.players[2].items.gang_card, 0)
    act(2, "leave", id)
    eq(world.db.cards.char2.gang_card, 1)
    world.players[2].items.gang_card = 1
    world.exported.clearWait(2)
    GangCards.settle("char2")
    eq({ world.players[2].items.gang_card, world.db.cards.char2.gang_card }, { 0, nil })
end)

test("somebody_offline_gives_the_card_back_later", function()
    boot(PEOPLE(), function(config)
        config.Features.cards = true
        config.Defaults.cards = { gang_card = 1 }
    end)
    local id = found(1)
    join(id, 1, 2)
    local bob = world.players[2]
    for _, fn in ipairs(world.events["esx:playerDropped"]) do fn(2) end
    world.players[2] = nil
    eq({ act(1, "kick", id, memberNo(id, "Bob")) }, { true })
    eq(bob.items.gang_card, 1)
    world.players[2] = bob
    for _, fn in ipairs(world.events["esx:playerLoaded"]) do fn(2) end
    eq({ bob.items.gang_card, #sent("mine", 2) > 0 }, { 0, true })
end)

test("a_job_comes_with_the_gang", function()
    boot(PEOPLE(), function(config)
        config.Features.job = true
        config.Defaults.job = { name = "hawks", grade = 1 }
    end)
    local id = found(1)
    join(id, 1, 2)
    eq({ world.players[2].job, world.players[2].grade }, { "hawks", 1 })
    act(2, "leave", id)
    eq(world.players[2].job, "unemployed")
end)

test("founding_yourself_costs_money_only_when_it_works", function()
    local function change(config)
        config.Features.create = true
        config.Create.price = 500
    end
    boot(PEOPLE(), change)
    local given = { type = "gang", name = "Mine", tag = "MIN", tier = "S", most = 900 }
    eq({ act(1, "create", given) }, { nil, "no_money" })
    world.players[1].bank = 700
    eq({ act(1, "create", { type = "mc", name = "Mine", tag = "MIN" }) }, { nil, "cannot" })
    local id = act(1, "create", given)
    eq({ world.players[1].bank, GangState.book.gangs[id].tier, GangState.book.gangs[id].most }, { 200, "F", nil })
    boot(PEOPLE(), change)
    world.players[2].bank = 700
    Config.DatabaseAddMember = function() return nil end
    eq({ act(2, "create", given) }, { nil, "failed" })
    eq({ world.players[2].bank, next(world.db.gangs) }, { 700, nil })
end)

test("one_of_each_type_when_the_config_says_so", function()
    boot(PEOPLE(), function(config) config.OnePerType = true end)
    local gang = found(1)
    local family = world.exported.create({ type = "family", name = "Smith", tag = "SMI" }, 1)
    eq({ world.exported.getGang(1).id, world.exported.getGang(1, "family").id, #look(1, "open", "mine").gangs }, { gang, family, 2 })
    eq({ world.exported.create({ type = "gang", name = "Third", tag = "THR" }, 1) }, { false, "in_other" })
end)

test("a_hook_can_stop_things_and_says_why", function()
    boot(PEOPLE(), function(config)
        config.Hooks.WillJoin = function(_, _, playerId) if playerId == 2 then return false, "full" end end
        config.Hooks.WillDisband = function() error("broken") end
    end)
    local id = found(1)
    eq({ join(id, 1, 2) }, { nil, "full" })
    eq({ act(1, "disband", id, "HWK") }, { nil, "cannot" })
    eq(world.exported.getInfo(id).members, 1)
end)

test("a_type_that_left_the_config_hides_its_gangs_and_keeps_them", function()
    boot(PEOPLE())
    local id = found(1)
    local db = world.db
    db.gangs[id].type = "cartel"
    boot(PEOPLE(), nil, db)
    eq({ world.exported.getInfo(id), #world.said, db.gangs[id].name }, { nil, 1, "The Hawks" })
    eq({ world.exported.create({ type = "gang", name = "The Hawks", tag = "NEW" }, 2) }, { false, "name_taken" })
end)

test("nothing_can_change_before_the_gangs_are_read", function()
    boot(PEOPLE(), function(config) config.DatabaseLoad = function() error("no database") end end)
    eq({ look(1, "open", "mine") }, { nil, "failed" })
    eq({ world.exported.create({ type = "gang", name = "A name", tag = "AAA" }, 1) }, { false, "offline" })
    eq(world.exported.isReady(), false)
end)

test("odd_values_from_a_client_change_nothing", function()
    boot(PEOPLE())
    local id = found(1)
    join(id, 1, 2)
    local odd = { false, "x", -1, 1.5, 1e300, {}, { {} }, true }
    for _, what in ipairs({ "create", "invite", "answer", "leave", "kick", "rank", "reserve", "lead", "notice", "edit", "ranks", "disband", "o_create", "o_edit", "o_notice", "o_add", "o_kick", "o_rank", "o_reserve", "o_lead", "o_protect", "o_disband", "o_restore", "o_wait" }) do
        for _, value in ipairs(odd) do
            act(4, what, value, value, value)
            act(4, what, id, value, value)
            act(9, what, value, value, value)
        end
    end
    for _, what in ipairs({ "open", "own", "board", "history", "near", "past", "staff", "office", "waits", "gone", "log", "nothing" }) do
        for _, value in ipairs(odd) do look(4, what, value, value, value) look(9, what, value, value) end
    end
    eq({ world.exported.getInfo(id).members, world.exported.getInfo(id).name, world.said }, { 2, "The Hawks", {} })
end)

--@ Every switch: the server refuses, and the page does not get it
local OFF <const> = {
    { "disband", function(id) return act(1, "disband", id, "HWK") end },
    { "invite", function(id) return act(1, "invite", id, 3) end },
    { "kick", function(id) return act(1, "kick", id, memberNo(id, "Bob")) end },
    { "leave", function(id) return act(2, "leave", id) end },
    { "promote", function(id) return act(1, "rank", id, memberNo(id, "Bob"), 2) end },
    { "promote", function(id) return act(1, "lead", id, memberNo(id, "Bob")) end },
    { "ranks", function(id) return act(1, "ranks", id, { member = { rights = { "kick" } } }) end },
    { "reserve", function(id) return act(1, "reserve", id, memberNo(id, "Bob"), true) end },
    { "notice", function(id) return act(1, "notice", id, "Hello") end },
    { "history", function(id) return look(1, "history", id) end },
    { "profile", function() return look(1, "past", "me") end },
    { "board", function() return look(1, "board") end },
    { "council", function() return look(9, "waits") end },
    { "council", function(id) return act(10, "o_disband", id, "HWK") end },
    { "protect", function(id) return act(9, "o_protect", id, NOW + 86400) end },
    { "create", function() return act(4, "create", { type = "gang", name = "Fresh", tag = "FRE" }) end },
    { "window", function() return look(1, "open", "mine") end },
    { "window", function(id) return act(1, "invite", id, 3) end },
}

test("every_switch_refuses_when_off_and_works_when_on", function()
    for i, case in ipairs(OFF) do
        for _, state in ipairs({ true, false }) do
            boot(PEOPLE(), function(config) config.Features[case[1]] = state end)
            local id = found(1)
            world.exported.addMember(id, 2)
            local value, why = case[2](id)
            eq({ value ~= nil, why ~= nil }, { state, not state }, ("%d %s"):format(i, case[1]))
            local shown = GangWindow.build(Config, GangState.kinds, function() return false end)
            eq(shown.features[case[1]], state, case[1])
        end
    end
end)

test("a_switch_of_a_type_counts_like_the_one_of_everything", function()
    boot(PEOPLE(), function(config)
        for _, entry in ipairs(config.Types) do
            if entry.name == "gang" then entry.def.features = { invite = false, notice = false } end
        end
    end)
    local id = found(1)
    eq({ act(1, "invite", id, 2) }, { nil, "no_right" })
    eq({ act(1, "notice", id, "Hello") }, { nil, "no_right" })
    local mc = world.exported.create({ type = "mc", name = "Riders", tag = "RID" }, 2)
    eq({ act(2, "invite", mc, 3) }, { true })
end)

test("what_is_off_leaves_the_views_too", function()
    boot(PEOPLE())
    local id = found(1)
    act(1, "notice", id, "Hello")
    act(9, "o_edit", id, { marks = { "blacklist" } })
    act(9, "o_protect", id, NOW + 86400)
    local db = world.db
    db.gangs[id].marks = "marks"
    boot(PEOPLE(), function(config)
        json.decode = function() return { "blacklist" } end
        for _, name in ipairs({ "notice", "marks", "protect", "seen", "wait", "reserve" }) do config.Features[name] = false end
    end, db)
    local gang = look(1, "open", "mine").own
    eq({ gang.gang.notice, gang.gang.marks, gang.gang.protect, gang.gang.spares, gang.members[1].on }, { nil, nil, nil, 0, nil })
    eq({ world.exported.isProtected(id), world.exported.hasMark(id, "blacklist") }, { false, false })
end)

test("a_wrong_theme_and_rights_of_others_stay_out_of_the_page", function()
    boot(PEOPLE(), function(config)
        config.Theme = "rainbow"
        config.Rights[#config.Rights + 1] = { group = "shop", name = "till", resource = "my_shop", label = "See" }
    end)
    local function names(runs)
        local out = {}
        for _, right in ipairs(GangWindow.build(Config, GangState.kinds, function() return runs end).rights) do out[right.name] = true end
        return out.till
    end
    eq({ names(false), names(true), GangWindow.theme("rainbow") }, { nil, true, "#0aaffb", false })
    local id = found(1)
    eq(world.exported.hasRightIn(1, id, "till"), false)
    GetResourceState = function() return "started" end
    eq(world.exported.hasRightIn(1, id, "till"), true)
end)

test("the_rights_for_the_account_come_and_go_with_the_bank_and_stay_as_the_leader_set_them", function()
    boot(PEOPLE())
    local id = found(1)
    world.exported.addMember(id, 2)
    local function has(player)
        local out = {}
        for _, name in ipairs({ "bank_see", "bank_in", "bank_out", "bank_manage" }) do
            out[#out + 1] = world.exported.hasRightIn(player, id, name) and name:sub(6) or nil
        end
        return table.concat(out, " ")
    end
    local state = "missing"
    GetResourceState = function(name) return name == "raven_banking" and state or "missing" end
    eq({ has(1), has(2) }, { "", "" })
    local function shown()
        local out = {}
        for _, right in ipairs(GangWindow.build(Config, GangState.kinds, function(name) return GetResourceState(name) == "started" end).rights) do
            if right.group == "bank" then out[#out + 1] = right.name end
        end
        return #out
    end
    eq(shown(), 0)
    state = "started"
    eq({ has(1), has(2), shown() }, { "see in out manage", "see in", 4 })
    eq({ act(2, "ranks", id, { member = { rights = { "bank_out" } } }) }, { nil, "only_leader" })
    eq({ act(1, "ranks", id, { member = { rights = { "bank_see", "bank_out" } } }) }, { true })
    eq(has(2), "see out")
    state = "stopped"
    eq({ act(1, "ranks", id, { member = { rights = { "seen" } } }) }, { true })
    eq({ has(2), world.exported.hasRight(2, "seen"), world.exported.hasRight(2, "invite") }, { "", true, false })
    state = "started"
    eq({ has(2), world.exported.hasRight(2, "bank_out"), world.exported.hasRight(2, "bank_in") }, { "see out", true, false })
    eq({ act(1, "reserve", id, memberNo(id, "Bob"), true) }, { true })
    eq(has(2), "")
end)

test("who_may_pay_bills_does_not_take_money_out_with_it", function()
    boot(PEOPLE())
    local id = found(1)
    world.exported.addMember(id, 2)
    local on = { raven_banking = true, raven_billing = true }
    GetResourceState = function(name) return on[name] and "started" or "missing" end
    local function shown()
        for _, right in ipairs(GangWindow.build(Config, GangState.kinds, function(name) return on[name] == true end).rights) do
            if right.name == "bank_bill" then return true end
        end
        return false
    end
    local function pays(player) return world.exported.hasRightIn(player, id, "bank_bill") end
    eq({ pays(1), pays(2), pays(3), shown() }, { true, false, false, true })
    eq({ act(1, "ranks", id, { member = { rights = { "bank_bill" } } }) }, { true })
    eq({ pays(2), world.exported.hasRight(2, "bank_out"), world.exported.hasRight(2, "bank_see") }, { true, false, false })
    on.raven_billing = false
    eq({ pays(1), pays(2), shown(), world.exported.hasRight(1, "bank_out") }, { false, false, false, true })
    on.raven_billing, on.raven_banking = true, false
    eq({ pays(1), pays(2), shown() }, { false, false, false })
    on.raven_banking = true
    eq({ pays(1), pays(2) }, { true, true })
end)

test("ranks_from_before_the_account_give_no_right_for_it", function()
    boot(PEOPLE())
    local id = found(1)
    world.exported.addMember(id, 2)
    GetResourceState = function() return "started" end
    local db, old = world.db, json.decode
    db.gangs[id].ranks = "ranks"
    boot(PEOPLE(), function() json.decode = function(text) return text == "ranks" and { member = { rights = { "seen" } } } or old(text) end end, db)
    GetResourceState = function() return "started" end
    eq({ world.exported.hasRight(2, "seen"), world.exported.hasRight(2, "bank_see"), world.exported.hasRight(1, "bank_manage") }, { true, false, true })
end)

test("without_the_switch_for_ranks_only_the_config_counts", function()
    boot(PEOPLE())
    local id = found(1)
    world.exported.addMember(id, 2)
    eq({ act(1, "ranks", id, { member = { label = "Crew", rights = { "kick" } } }) }, { true })
    eq({ world.exported.hasRight(2, "kick"), world.exported.hasRight(2, "invite"), world.exported.getGang(2).rankLabel }, { true, false, "Crew" })
    GangState.kinds.features.ranks = false
    eq({ world.exported.hasRight(2, "kick"), world.exported.hasRight(2, "invite"), world.exported.getGang(2).rankLabel }, { false, true, "Member" })
    GangState.kinds.features.ranks = true
    eq({ world.exported.hasRight(2, "kick"), world.exported.getGang(2).rankLabel }, { true, "Crew" })
end)

test("every_text_the_server_names_is_in_the_locale", function()
    boot(PEOPLE())
    local missing = {}
    for _, path in ipairs({ "server/gangs.lua", "server/main.lua", "server/ranking.lua", "server/rewards.lua", "server/market.lua", "server/exports.lua", "server/council.lua", "server/wishes.lua", "server/logos.lua", "server/stories.lua", "server/cars.lua", "server/vault.lua", "server/together.lua", "shared/domain/cars.lua", "shared/domain/story.lua", "shared/domain/rules.lua", "shared/domain/book.lua", "shared/domain/text.lua" }) do
        local code = __read("raven_gangsystem/" .. path)
        for key in code:gmatch('return nil, "([%w_]+)"') do if not Config.Locale[key] then missing[#missing + 1] = key end end
        for key in code:gmatch('FrameworkNotify%([^"\n]-"([%w_]+)"') do if not Config.Locale[key] and key ~= "info" then missing[#missing + 1] = key end end
        for key in code:gmatch('or "([%w]+_[%w_]+)"') do if not Config.Locale[key] and not Config.Locale["deed_" .. key] then missing[#missing + 1] = key end end
        for key in code:gmatch('return "([%w_]+)"') do if not Config.Locale[key] and not Config.Locale["result_" .. key] then missing[#missing + 1] = key end end
    end
    for _, right in ipairs(Config.Rights) do if not Config.Locale["right_" .. right.name] then missing[#missing + 1] = right.name end end
    for _, right in ipairs(GangCouncil.RIGHTS) do if not Config.Locale["council_" .. right] then missing[#missing + 1] = right end end
    for _, why in ipairs(GangDeeds.WHY) do if not Config.Locale["why_" .. why] then missing[#missing + 1] = why end end
    for i = 1, 100 do
        local name = GangDeeds.name(i)
        if name and not Config.Locale["deed_" .. name] then missing[#missing + 1] = name end
    end
    for _, name in ipairs(GangCar.LIST) do if not Config.Locale["ride_" .. name] then missing[#missing + 1] = "ride_" .. name end end
    eq(missing, {})
end)

local C <const>, ROOT <const> = 9, 10

--@ Two gangs, Ann leads one and Bob the other. Nina is in the council, Root is an admin
local function fight(change, db)
    boot(PEOPLE(), change, db)
    world.players[C].x = 0.0
    local a = found(1)
    local b = assert(world.exported.create({ type = "gang", tier = "A", name = "Exiles", tag = "VX" }, 2))
    world.sent = {}
    return a, b
end

local function drawn(a, b, given)
    given = given or {}
    given.name = given.name or "Old debts"
    local id, why = act(C, "s_new", a, b, given)
    run()
    assert(id, why)
    return id
end

local function stateOf(id)
    return world.exported.getStory(id).state
end

local function heard(name)
    local out = {}
    for _, t in ipairs(world.told) do if t[1] == name then out[#out + 1] = t end end
    return out
end

local function deeds(gang)
    local out = {}
    for _, h in ipairs(world.db.history) do
        if h.gang == gang and h.what >= GangDeeds.id("story_new") then out[#out + 1] = { GangDeeds.name(h.what), h.target, h.before, h.after, h.council } end
    end
    return out
end

test("a_story_runs_from_the_contract_to_the_winner", function()
    local a, b = fight()
    local id = drawn(a, b, { need = 2, place = "Harbour", stake = 5000 })
    local story = world.exported.getStory(id)
    eq({ story.state, story.a.tag, story.b.name, story.need, story.place, story.stake, story.by }, { "running", "HWK", "Exiles", 2, "Harbour", 5000, "Nina" })
    eq({ #heard("storyStarted"), #world.exported.getStories(a), #world.exported.getStories() }, { 1, 1, 1 })
    eq({ act(C, "s_score", id, { 1, 0 }, { 0, 0 }) }, { true })
    eq({ act(C, "s_score", id, { 1, 1 }, { 0, 0 }) }, { nil, "score_changed" })
    eq({ act(C, "s_score", id, { 2, 0 }, { 1, 0 }) }, { true })
    eq({ stateOf(id), world.exported.getStory(id).winner, #heard("scoreChanged"), #heard("storyEnded") }, { "ended", a, 2, 1 })
    eq({ world.exported.getRecord(a), world.exported.getRecord(b).rate }, { { won = 1, lost = 0, draw = 0, cancelled = 0, rate = 1.0, last = "w" }, 0.0 })
    eq(deeds(b), {
        { "story_new", "The Hawks", nil, "Old debts", 2 }, { "story_start", "The Hawks", nil, nil, 0 }, { "score", "The Hawks", "0 : 0", "0 : 1", 2 },
        { "score", "The Hawks", "0 : 1", "0 : 2", 2 }, { "story_end", "The Hawks", nil, "0 : 2", 2 },
    })
    eq(#look(C, "log").rows, 4)
end)

test("a_story_starts_and_ends_at_its_time", function()
    local a, b = fight()
    local id = drawn(a, b, { from = NOW + 100, till = NOW + 400 })
    eq(stateOf(id), "waiting")
    eq({ act(C, "s_score", id, { 1, 0 }, { 0, 0 }) }, { nil, "story_waits" })
    world.clock = NOW + 100
    run()
    eq(stateOf(id), "running")
    world.exported.setScores(id, { [b] = 3 })
    world.clock = NOW + 400
    run()
    eq({ stateOf(id), world.exported.getStory(id).winner, world.exported.getStory(id).ended }, { "ended", b, NOW + 400 })
end)

test("as_many_points_at_the_end_are_a_draw", function()
    local a, b = fight()
    local id = drawn(a, b)
    world.clock = NOW + 5 * 86400
    run()
    eq({ stateOf(id), world.exported.getStory(id).winner, world.exported.getRecord(a).rate, world.exported.getRecord(a).last }, { "ended", nil, nil, "d" })
end)

test("a_pause_stops_the_time", function()
    local a, b = fight()
    local id = drawn(a, b, { till = NOW + 400 })
    eq({ act(C, "s_move", id, "pause") }, { true })
    eq({ world.exported.addScore(id, { [a] = 1 }) }, { false, "story_state" })
    world.clock = NOW + 1000
    run()
    eq(stateOf(id), "paused")
    eq({ act(C, "s_move", id, "start") }, { true })
    eq({ stateOf(id), world.exported.getStory(id).till }, { "running", NOW + 1400 })
end)

test("only_the_council_with_the_right_touches_a_story", function()
    local a, b = fight(function(c) c.Council.admin = false end)
    eq({ act(1, "s_new", a, b, { name = "Mine" }) }, { nil, "no_council" })
    world.players[C].grade = 1
    eq({ act(C, "s_new", a, b, { name = "Mine" }) }, { nil, "no_right" })
    world.players[C].grade = 3
    local id = drawn(a, b)
    for _, request in ipairs({ { "s_edit", id, { need = 1 } }, { "s_move", id, "cancel" }, { "s_score", id, { 1, 0 }, { 0, 0 } } }) do
        eq({ act(1, table.unpack(request)) }, { nil, "no_council" }, request[1])
    end
    world.players[C].grade = 1
    eq({ act(C, "s_move", id, "cancel") }, { nil, "no_right" })
    eq({ act(C, "s_score", id, { 1, 0 }, { 0, 0 }) }, { true })
    eq(stateOf(id), "running")
end)

test("the_council_judges_no_story_of_its_own_gang", function()
    local a, b = fight()
    local id = drawn(a, b)
    world.exported.addMember(b, C)
    eq({ act(C, "s_score", id, { 1, 0 }, { 0, 0 }) }, { nil, "own_gang" })
    eq({ act(C, "s_move", id, "cancel") }, { nil, "own_gang" })
    world.exported.addMember(a, ROOT)
    eq({ act(ROOT, "s_score", id, { 1, 0 }, { 0, 0 }) }, { true })
    eq({ act(ROOT, "s_move", id, "cancel") }, { true })
    eq({ act(C, "s_new", a, b, { name = "Again" }) }, { nil, "own_gang" })
end)

test("who_can_not_be_drawn_into_a_story", function()
    local a, b = fight(function(c) for _, t in ipairs(c.Types) do if t.name == "mc" then t.def.features = { story = false } end end end)
    eq({ act(C, "s_new", a, a, { name = "Alone" }) }, { nil, "same_gang" })
    eq({ act(C, "s_new", a, 99, { name = "Nobody" }) }, { nil, "no_gang" })
    world.exported.protect(b, NOW + 500)
    eq({ act(C, "s_new", a, b, { name = "Peace" }) }, { nil, "story_protected" })
    world.exported.protect(b, nil)
    drawn(a, b)
    eq({ act(C, "s_new", a, b, { name = "Twice" }) }, { nil, "story_busy" })
    local calm = assert(world.exported.create({ type = "mc", name = "Calm", tag = "CLM" }, 3))
    eq({ act(C, "s_new", calm, a, { name = "No" }) }, { nil, "no_story" })
end)

test("two_contracts_at_once_make_one", function()
    local a, b = fight()
    world.slow = true
    act(C, "s_new", a, b, { name = "First" })
    act(ROOT, "s_new", a, b, { name = "Second" })
    run()
    eq(#world.exported.getStories(a), 1)
end)

test("points_of_a_script_count_once_for_each_number", function()
    local a, b = fight()
    local id = drawn(a, b)
    eq({ world.exported.addScore(id, { [a] = 1 }, "kill:1") }, { true })
    eq({ world.exported.addScore(id, { [a] = 1 }, "kill:1") }, { true, "counted" })
    eq({ world.exported.addScore(id, { [a] = 1, [b] = 2 }, "kill:2", "Judge") }, { true })
    eq({ world.exported.getStory(id).scoreA, world.exported.getStory(id).scoreB }, { 2, 2 })
    eq({ world.exported.addScore(id, { [77] = 1 }) }, { false, "bad_score" })
    eq({ world.exported.addScore(id, {}) }, { false, "bad_score" })
    eq({ world.exported.addScore(id, { [a] = 0.5 }) }, { false, "bad_score" })
    --@ The one that ended it is right the second time as well
    eq({ world.exported.addScore(id, { [a] = 9 }, "kill:3") }, { true })
    eq({ stateOf(id), world.exported.getStory(id).scoreA }, { "ended", 5 })
    eq({ world.exported.addScore(id, { [a] = 9 }, "kill:3") }, { true, "counted" })
    eq({ world.exported.addScore(id, { [b] = 1 }, "kill:4") }, { false, "story_state" })
end)

test("a_correction_after_the_end_changes_who_won", function()
    local a, b = fight()
    local id = drawn(a, b)
    act(C, "s_score", id, { 5, 0 }, { 0, 0 })
    eq(world.exported.getRecord(a).last, "w")
    eq({ act(C, "s_move", id, "start") }, { nil, "story_decided" })
    eq({ act(C, "s_score", id, { 3, 4 }, { 5, 0 }) }, { true })
    eq({ world.exported.getRecord(a).last, world.exported.getRecord(b).last, stateOf(id) }, { "l", "w", "ended" })
    eq({ act(C, "s_move", id, "start") }, { true })
    eq({ stateOf(id), world.exported.getRecord(a).last, world.exported.getStory(id).name }, { "running", "", "Old debts" })
end)

test("nobody_disbands_out_of_a_story", function()
    local a, b = fight()
    local id = drawn(a, b)
    eq({ act(1, "disband", a, "HWK") }, { nil, "story_open" })
    eq({ act(C, "o_disband", a, "HWK") }, { true })
    eq({ stateOf(id), world.exported.getRecord(b).last, #world.exported.getStories() }, { "cancelled", "c", 0 })
    eq({ look(2, "stories", true).rows[1].a.name, look(2, "stories", true).rows[1].a.gone }, { "The Hawks", true })
end)

test("the_council_does_not_disband_the_other_side_of_its_own_story", function()
    local a, b = fight()
    local id = drawn(a, b)
    world.exported.addMember(a, C)
    eq({ act(C, "o_disband", b, "VX") }, { nil, "own_gang" })
    eq(stateOf(id), "running")
    eq({ act(ROOT, "o_disband", b, "VX") }, { true })
    eq(stateOf(id), "cancelled")
end)

test("a_story_that_can_not_be_cancelled_does_not_stop_a_disband", function()
    local a, b = fight()
    local id = drawn(a, b)
    local real = Config.DatabaseSetStory
    Config.DatabaseSetStory = function() error("lost connection") end
    eq({ act(C, "o_disband", a, "HWK") }, { true })
    eq({ world.exported.getInfo(a), stateOf(id), world.db.gangs[a].gone }, { nil, "running", NOW })
    Config.DatabaseSetStory = real
    world.clock = NOW + 60
    run()
    eq({ stateOf(id), world.exported.getRecord(b).last }, { "cancelled", "c" })
end)

test("the_time_of_a_pause_is_there_after_a_correction", function()
    local a, b = fight()
    local id = drawn(a, b, { till = NOW + 4 * 86400 })
    world.clock = NOW + 86400
    act(C, "s_move", id, "pause")
    world.clock = NOW + 5 * 86400
    act(C, "s_score", id, { 5, 0 }, { 0, 0 })
    eq({ act(C, "s_score", id, { 1, 0 }, { 5, 0 }) }, { true })
    eq({ act(C, "s_move", id, "start") }, { true })
    eq({ stateOf(id), world.exported.getStory(id).till }, { "running", NOW + 8 * 86400 })
end)

test("who_gets_no_bar_gets_a_message", function()
    local a, b = fight(function(c) for _, t in ipairs(c.Types) do if t.name == "gang" then t.def.features = { banner = false } end end end)
    drawn(a, b)
    timers()
    eq({ #sent("banner"), #sent("notify", 1) > 0, #sent("notify", 2) > 0 }, { 0, true, true })
    a, b = fight()
    world.sent = {}
    local id = drawn(a, b)
    local before = #sent("notify", 1)
    act(C, "s_move", id, "finish")
    timers()
    eq({ #sent("notify", 1) - before, #sent("banner", 1) }, { 0, 1 })
end)

test("a_new_name_is_on_the_page_of_stories_at_once", function()
    local a, b = fight()
    drawn(a, b)
    look(3, "open", "story")
    look(3, "stories")
    timers()
    world.sent = {}
    act(C, "o_edit", a, { name = "Falcons" })
    timers()
    eq(sent("story", 3)[1][1].a.name, "Falcons")
end)

test("scripts_wait_until_the_stories_are_read", function()
    local a, b = fight()
    drawn(a, b)
    local early
    boot(PEOPLE(), function(c)
        local real = c.DatabaseLoadStories
        c.DatabaseLoadStories = function() early = GangState.ready return real() end
    end, world.db)
    eq({ early, world.exported.isReady() }, { false, true })
end)

test("old_results_wake_nobody_without_the_win_rate", function()
    for _, on in ipairs({ true, false }) do
        local a, b = fight(function(c) c.Features.winrate, c.Features.ranking = on, false c.Story.rate.days = 30 end)
        act(C, "s_score", drawn(a, b), { 5, 0 }, { 0, 0 })
        world.threads = {}
        GangClock.plan()
        eq(#world.threads, on and 1 or 0)
    end
end)

test("the_locks_hold_members_but_not_the_council", function()
    local a, b = fight(function(c) c.Story.lock = { join = true, leave = true } end)
    join(a, 1, 3)
    local id = drawn(a, b, { from = NOW + 100 })
    eq({ act(3, "leave", a) }, { true })
    world.exported.clearWait(3)
    join(a, 1, 3)
    world.clock = NOW + 100
    run()
    eq({ stateOf(id), act(3, "leave", a) }, { "running", nil, "story_lock" })
    eq({ act(1, "kick", a, memberNo(a, "Cat")) }, { nil, "story_lock" })
    eq({ act(1, "invite", a, 4) }, { nil, "story_lock" })
    eq(act(C, "o_add", a, 4) ~= nil, true)
    eq({ act(C, "o_kick", a, memberNo(a, "Cat")) }, { true })
end)

test("a_contract_is_changed_and_the_history_says_from_what", function()
    local a, b = fight()
    local id = drawn(a, b)
    eq({ act(C, "s_edit", id, { need = 5 }) }, { nil, "same" })
    eq({ act(C, "s_edit", id, { need = 7, place = "Pier" }) }, { true })
    local list = deeds(a)
    eq({ list[3], list[4] }, { { "story_edit", "Exiles", "need:5", "need:7", 1 }, { "story_edit", "Exiles", "place:", "place:Pier", 1 } })
    act(C, "s_move", id, "cancel")
    eq({ act(C, "s_edit", id, { need = 8 }) }, { nil, "story_state" })
    eq({ act(C, "s_edit", 5555, { need = 8 }) }, { nil, "no_story_here" })
end)

test("stories_are_there_after_a_restart", function()
    local a, b = fight()
    local over = drawn(a, b)
    act(C, "s_score", over, { 5, 1 }, { 0, 0 })
    local id = drawn(a, b, { till = NOW + 900 })
    act(C, "s_score", id, { 1, 0 }, { 0, 0 })
    world.db.gangs[a].notice = nil
    boot(PEOPLE(), nil, world.db)
    eq({ stateOf(id), world.exported.getRecord(a).last, stateOf(over) }, { "running", "w", "ended" })
    --@ The end came while the server was off
    os.time = function() return NOW + 2000 end
    world.clock = NOW + 2000
    run()
    eq({ stateOf(id), world.exported.getRecord(a).last }, { "ended", "ww" })
end)

test("the_bar_goes_to_the_two_gangs_or_to_everybody", function()
    local a, b = fight()
    local id = drawn(a, b)
    timers()
    eq({ #sent("banner", 1), #sent("banner", 2), #sent("banner", 3), sent("banner", 1)[1][2] }, { 1, 1, 0, "start" })
    world.sent = {}
    world.exported.addScore(id, { [a] = 1 })
    world.exported.addScore(id, { [a] = 1 })
    timers()
    eq({ #sent("banner", 1), sent("banner", 1)[1][1].sa, sent("banner", 1)[1][2] }, { 1, 2, "score" })
    a, b = fight(function(c) c.Story.banner.who = "all" end)
    drawn(a, b)
    timers()
    eq({ #sent("banner", -1), #sent("banner", 1) }, { 1, 0 })
    a, b = fight(function(c) c.Features.banner = false end)
    drawn(a, b)
    timers()
    eq(#sent("banner"), 0)
end)

test("who_looks_at_the_stories_sees_new_points", function()
    local a, b = fight()
    local id = drawn(a, b, { place = "Pier" })
    eq({ look(3, "open", "story") ~= nil, #look(3, "stories").rows, look(3, "story", id).place }, { true, 1, "Pier" })
    world.exported.addScore(id, { [b] = 1 }, nil, "Judge")
    timers()
    eq({ sent("story", 3)[1][1].sb, #sent("story", 4) }, { 1, 0 })
    local points = look(3, "story", id).points
    eq({ points[1].b, points[1].by }, { 1, "Judge" })
    eq(world.cheats, {})
end)

test("stories_that_are_off_are_nowhere", function()
    local a, b = fight(function(c) c.Features.story = false end)
    eq({ GangState.kinds.features.winrate, GangState.kinds.features.banner, GangState.kinds.features.stake }, { false, false, false })
    eq({ act(C, "s_new", a, b, { name = "Off" }) }, { nil, "cannot" })
    eq({ look(1, "stories") }, { nil, "cannot" })
    eq({ look(1, "story", 1) }, { nil, "no_story_here" })
    eq({ world.exported.getRecord(a), world.exported.getStories() }, { nil, {} })
    local page = GangWindow.build(Config, GangState.kinds, function() return true end)
    eq({ page.story, page.features.story, table.concat(page.groups, " "), table.concat(page.council.off, " ") ~= "" }, { nil, false, "people ranks gang points cars", true })
end)

test("the_stake_is_gone_with_its_switch", function()
    local a, b = fight(function(c) c.Features.stake = false end)
    local id = drawn(a, b, { stake = 5000 })
    eq({ world.exported.getStory(id).stake, look(1, "story", id).stake }, { 0, nil })
end)

test("a_result_that_gets_too_old_leaves_the_board", function()
    local a, b = fight(function(c) c.Story.rate.days = 30 end)
    local id = drawn(a, b)
    act(C, "s_score", id, { 5, 0 }, { 0, 0 })
    look(3, "open", "board")
    look(3, "board")
    timers()
    world.sent = {}
    GangClock.plan()
    world.clock = NOW + 30 * 86400 + 5
    run()
    timers()
    eq({ sent("board", 3)[1][2].record.won, world.exported.getRecord(a).rate }, { 0, nil })
end)

test("a_database_that_says_no_changes_no_story", function()
    local a, b = fight()
    local id = drawn(a, b)
    world.broken = true
    eq({ act(C, "s_score", id, { 5, 0 }, { 0, 0 }) }, { nil, "failed" })
    eq({ act(C, "s_move", id, "cancel") }, { nil, "failed" })
    eq({ stateOf(id), world.exported.getStory(id).scoreA }, { "running", 0 })
end)

test("wrong_values_for_stories_are_told", function()
    boot(PEOPLE(), function(c) c.Story.most = 0 c.Story.banner.who = "nobody" c.Story.need = 2.5 end)
    eq({ Config.Story.most, Config.Story.banner.who, Config.Story.need, #world.said }, { 1, "gangs", 5, 3 })
    boot(PEOPLE(), function(c) c.Story.lock = { join = "yes", leave = true } end)
    eq({ Config.Story.lock, #world.said }, { { join = false, leave = true }, 1 })
end)

--@ The real queries: as many values as question marks, and no hole in the list
--@ A gang with a leader, a deputy and a member, and vehicles of all three
local function motor(change, db)
    boot(PEOPLE(), change, db)
    local id = db and next(GangState.book.gangs) or found(1)
    if not db then
        join(id, 1, 2)
        join(id, 1, 3)
        world.exported.setRank(id, 2, 2)
        world.garage.cars["ANN 1"], world.garage.cars["BOB 1"], world.garage.cars["CAT 1"] = { owner = "char1", name = "Van" }, { owner = "char2" }, { owner = "char3" }
    end
    return id, "gang:" .. id
end

local function carOf(player, id, plate)
    for _, car in ipairs((look(player, "cars", id) or { rows = {} }).rows) do
        if car.plate == plate then return car end
    end
end

local function takes(id, player, plate)
    return (world.exported.mayTakeCar(id, "char" .. player, plate))
end

test("a_member_lends_a_vehicle_and_takes_it_back", function()
    local id, group = motor()
    eq({ act(3, "car_put", id, "CAT 1", false) }, { true })
    eq({ world.garage.cars["CAT 1"].owner, world.garage.cars["CAT 1"].group }, { "char3", group })
    local mine, theirs = carOf(3, id, "CAT 1"), carOf(1, id, "CAT 1")
    eq({ mine.mine, mine.given, mine.by, theirs.mine, theirs.owner, theirs.holder }, { true, nil, "Cat", nil, nil, nil })
    eq(world.db.cars["CAT 1"].gang, id)
    eq({ act(2, "car_back", id, "CAT 1") }, { nil, "no_right" })
    garage().out("CAT 1", "char2")
    eq({ act(3, "car_back", id, "CAT 1") }, { true })
    eq({ world.garage.cars["CAT 1"].group, world.db.cars["CAT 1"] }, { nil, nil })
    eq({ act(1, "car_put", id, "BOB 1", false) }, { nil, "Not yours" })
end)

test("a_given_vehicle_goes_to_who_takes_it_out_of_the_gang", function()
    local id, group = motor()
    eq({ act(2, "car_put", id, "BOB 1", true) }, { true })
    eq(world.garage.cars["BOB 1"].owner, group)
    eq({ act(2, "car_back", id, "BOB 1") }, { nil, "no_right" })
    garage().out("BOB 1", "char3")
    eq({ act(1, "car_back", id, "BOB 1") }, { nil, "Not stored" })
    world.garage.cars["BOB 1"].state = nil
    eq({ act(1, "car_back", id, "BOB 1") }, { true })
    eq(world.garage.cars["BOB 1"].owner, "char1")
end)

test("the_history_of_a_vehicle_has_everything_in_order", function()
    local id = motor(function(config) config.Garage.page = 2 end)
    act(1, "car_put", id, "ANN 1", true)
    garage().out("ANN 1", "char3")
    act(1, "car_rules", id, "ANN 1", { least = 2 })
    local page = look(3, "rides", id, "ANN 1")
    eq({ GangCar.LIST[page.rows[1].what], GangCar.LIST[page.rows[2].what], page.rows[2].by, page.rows[2].engine, page.more }, { "rules", "out", "char3", 90, 2 })
    page = look(3, "rides", id, "ANN 1", page.more)
    eq({ GangCar.LIST[page.rows[1].what], page.rows[1].by, page.more }, { "given", "Ann", false })
    eq({ look(4, "rides", id, "ANN 1") }, { nil, "no_right" })
    local whole = look(1, "history", id, "cars").rows
    eq({ #whole, whole[2].who, whole[2].after }, { 2, "Ann", "Van (ANN 1)" })
end)

test("the_tier_says_how_many_vehicles_fit", function()
    local id = motor(function(config) config.Defaults.tiers[2].cars = 1 end)
    eq(look(1, "cars", id).most, 1)
    act(1, "car_put", id, "ANN 1", false)
    eq({ act(2, "car_put", id, "BOB 1", false) }, { nil, "cars_full" })
    act(1, "car_back", id, "ANN 1")
    world.slow = true
    act(1, "car_put", id, "ANN 1", false)
    act(2, "car_put", id, "BOB 1", false)
    run()
    eq(garage().groupCount(nil, "gang:" .. id), 1)
end)

test("who_may_take_a_vehicle_follows_the_rule_and_the_right", function()
    local id = motor()
    act(1, "car_put", id, "ANN 1", true)
    eq({ takes(id, 1, "ANN 1"), takes(id, 2, "ANN 1"), takes(id, 3, "ANN 1"), takes(id, 4, "ANN 1") }, { true, true, true, false })
    eq({ act(3, "car_rules", id, "ANN 1", {}) }, { nil, "no_right" })
    eq({ act(2, "car_rules", id, "ANN 1", { least = 2 }) }, { true })
    eq({ takes(id, 1, "ANN 1"), takes(id, 2, "ANN 1"), takes(id, 3, "ANN 1") }, { true, true, false })
    eq({ world.exported.mayTakeCar(id, "char3", "ANN 1") }, { false, Config.Locale.car_not_you })
    eq({ act(2, "car_rules", id, "ANN 1", { least = 1, people = { memberNo(id, "Cat"), 999999 } }) }, { true })
    eq({ takes(id, 1, "ANN 1"), takes(id, 2, "ANN 1"), takes(id, 3, "ANN 1") }, { true, false, true })
    local car = carOf(3, id, "ANN 1")
    eq({ car.least, car.people }, { 1, { memberNo(id, "Cat") } })
    eq({ act(2, "car_rules", id, "ANN 1", { least = 9 }) }, { nil, "bad_rank" })
    eq({ act(2, "car_rules", id, "ANN 1", "all") }, { nil, "failed" })
    act(1, "ranks", id, { member = { rights = { "seen" } } })
    eq(takes(id, 3, "ANN 1"), false)
end)

test("a_chosen_member_who_left_is_not_chosen_when_they_come_back", function()
    local id = motor(function(config) config.Features.wait = false end)
    act(1, "car_put", id, "ANN 1", true)
    act(1, "car_rules", id, "ANN 1", { least = 1, people = { memberNo(id, "Cat"), memberNo(id, "Bob") } })
    act(3, "leave", id)
    world.exported.addMember(id, 3)
    eq({ takes(id, 2, "ANN 1"), takes(id, 3, "ANN 1") }, { true, false })
end)

test("only_an_admin_unlocks_a_vehicle_of_the_gang", function()
    local id = motor()
    act(1, "car_put", id, "ANN 1", true)
    act(3, "car_put", id, "CAT 1", false)
    eq({ act(1, "car_lock", id, "CAT 1") }, { nil, "car_lent" })
    eq({ act(2, "car_lock", id, "ANN 1") }, { nil, "no_right" })
    eq({ act(1, "car_lock", id, "ANN 1") }, { true })
    eq({ carOf(3, id, "ANN 1").locked, world.db.cars["ANN 1"].locked }, { true, 1 })
    eq({ act(1, "car_back", id, "ANN 1") }, { nil, "car_locked" })
    eq({ act(1, "car_unlock", id, "ANN 1") }, { nil, "only_admin" })
    eq({ act(9, "car_unlock", id, "ANN 1") }, { nil, "only_admin" })
    eq({ act(10, "car_unlock", id, "ANN 1") }, { true })
    eq({ act(1, "car_back", id, "ANN 1") }, { true })
end)

test("nobody_disbands_while_a_vehicle_is_outside", function()
    local id = motor()
    act(1, "car_put", id, "ANN 1", true)
    garage().out("ANN 1", "char2")
    eq({ act(1, "disband", id, "HWK") }, { nil, "car_outside" })
    world.garage.cars["ANN 1"].state = nil
    eq({ act(1, "disband", id, "HWK") }, { true })
end)

test("the_last_leader_gets_what_was_given_once_the_gang_is_gone_for_good", function()
    local id, group = motor()
    act(2, "car_put", id, "BOB 1", true)
    act(1, "car_put", id, "ANN 1", true)
    act(1, "car_lock", id, "ANN 1")
    act(1, "disband", id, "HWK")
    eq({ world.garage.cars["BOB 1"].owner, look(9, "gone")[1].cars }, { group, 1 })
    world.clock = world.clock + 8 * 86400
    run()
    eq({ world.garage.cars["BOB 1"].owner, world.garage.cars["ANN 1"].owner, GangState.gone[id] ~= nil }, { "char1", group, true })
    eq({ look(9, "cars", id) }, { nil, "no_gang" })
    eq(#look(10, "cars", id).rows, 1)
    eq({ act(10, "car_unlock", id, "ANN 1") }, { true })
    run()
    eq({ world.garage.cars["ANN 1"].owner, world.garage.cars["ANN 1"].group, GangState.gone[id], next(world.db.cars) }, { "char1", nil, nil, nil })
end)

test("a_gang_that_is_gone_can_take_its_vehicles_with_it", function()
    local id = motor(function(config) config.Garage.gone = "delete" end)
    act(2, "car_put", id, "BOB 1", true)
    act(3, "car_put", id, "CAT 1", false)
    act(1, "disband", id, "HWK")
    world.clock = world.clock + 8 * 86400
    run()
    eq({ world.garage.cars["BOB 1"], world.garage.cars["CAT 1"].owner, world.garage.cars["CAT 1"].group, GangState.gone[id] }, { nil, "char3", nil, nil })
end)

test("a_gang_waits_for_a_garage_that_does_not_answer", function()
    local id = motor()
    act(1, "car_put", id, "ANN 1", true)
    act(1, "disband", id, "HWK")
    world.garage.ready = false
    world.clock = world.clock + 8 * 86400
    run()
    eq(GangState.gone[id] ~= nil, true)
    world.garage.ready = true
    world.clock = world.clock + 3600
    run()
    eq({ GangState.gone[id], world.garage.cars["ANN 1"].owner }, { nil, "char1" })
end)

test("nobody_brings_a_gang_back_while_its_vehicles_go", function()
    local id = motor()
    act(1, "car_put", id, "ANN 1", true)
    act(1, "disband", id, "HWK")
    GangState.gone[id].closing = true
    eq({ act(9, "o_restore", id) }, { nil, "no_gang" })
end)

test("a_gang_that_comes_back_at_the_last_moment_keeps_its_vehicles", function()
    local id, group = motor()
    act(1, "car_put", id, "ANN 1", true)
    act(1, "disband", id, "HWK")
    local restore = Config.DatabaseRestore
    Config.DatabaseRestore = function(...)
        Wait(0)
        Wait(0)
        return restore(...)
    end
    act(9, "o_restore", id)
    world.clock = world.clock + 8 * 86400
    run()
    eq({ GangState.book.gangs[id] ~= nil, GangState.gone[id], GangState.book.gangs[id].closing }, { true, nil, nil })
    eq({ world.garage.cars["ANN 1"].owner, world.garage.cars["ANN 1"].group }, { group, group })
    eq({ act(1, "disband", id, "HWK") }, { true })
    eq({ act(9, "o_restore", id) }, { nil, nil })
    run()
    eq(GangState.book.gangs[id] ~= nil, true)
end)

test("vehicles_and_their_rules_are_there_after_a_restart", function()
    local id = motor()
    act(1, "car_put", id, "ANN 1", true)
    act(1, "car_rules", id, "ANN 1", { least = 2, people = { memberNo(id, "Cat") } })
    act(1, "car_lock", id, "ANN 1")
    local db = world.db
    db.cars_there = world.garage.cars
    world.garage.cars["CAT 1"].group = "gang:" .. id
    motor(nil, db)
    local car = carOf(1, id, "ANN 1")
    eq({ car.locked, car.least, #car.people, takes(id, 3, "ANN 1") }, { true, 2, 1, true })
    eq({ carOf(1, id, "CAT 1") ~= nil, world.db.cars["CAT 1"].gang }, { true, id })
end)

test("the_garage_learns_nothing_before_every_gang_was_read", function()
    local id = motor()
    local list = world.exported.getCarGangs("char1")
    eq({ #list, list[1].id, list[1].tag }, { 1, id, "HWK" })
    eq(world.exported.getCarGangs("char4"), {})
    GangState.ready = false
    eq({ world.exported.getCarGangs("char1"), world.exported.mayTakeCar(id, "char1", "ANN 1") }, { nil, false, Config.Locale.no_gang })
end)

test("vehicles_that_are_off_are_nowhere", function()
    local id = motor(function(config) config.Features.cars = false end)
    eq({ look(1, "cars", id) }, { nil, "no_garage" })
    eq({ act(1, "car_put", id, "ANN 1", false) }, { nil, "no_right" })
    eq({ world.exported.getCarGangs("char1"), takes(id, 1, "ANN 1"), GangViews.office(GangState.book.gangs[id]).gang.cars }, { {}, false, nil })
    id = motor(function(config) config.Features.carGive, config.Features.carLock, config.Features.carRules, config.Features.carHistory = false, false, false, false end)
    eq({ act(1, "car_put", id, "ANN 1", true) }, { nil, "cannot" })
    eq({ act(1, "car_put", id, "ANN 1", false) }, { true })
    eq({ act(1, "car_rules", id, "ANN 1", { least = 1 }), act(1, "car_lock", id, "ANN 1") }, { nil, nil, "no_right" })
    eq({ look(1, "rides", id, "ANN 1") }, { nil, "cannot" })
    eq(#world.db.rides, 0)
end)

test("without_the_garage_there_is_no_tab_and_no_right", function()
    local id = motor()
    eq(look(1, "own", id).own.gang.cars, 8)
    world.garage.state = "missing"
    eq({ look(1, "own", id).own.gang.cars, look(1, "cars", id) }, { nil, nil, "no_garage" })
    local page = GangWindow.build(Config, GangState.kinds, function() return false end)
    eq({ page.cars, page.features.cars, page.features.carLend, page.features.cards, table.concat(page.groups, " ") }, { nil, false, false, false, "people ranks gang stories points" })
    eq({ GangState.kinds.features.cars, #page.rights }, { true, 8 })
    eq({ act(1, "car_put", id, "ANN 1", false) }, { nil, "no_right" })
end)

test("a_type_without_vehicles_sends_the_lent_ones_home", function()
    local id = motor(function(config) config.Defaults.tiers[5].features = { cars = false } end)
    act(3, "car_put", id, "CAT 1", false)
    act(1, "car_put", id, "ANN 1", true)
    eq(world.exported.setTier(id, "F"), true)
    run()
    eq({ world.garage.cars["CAT 1"].group, world.garage.cars["ANN 1"].group }, { nil, "gang:" .. id })
end)

test("who_looks_at_the_vehicles_hears_that_something_happened", function()
    local id = motor()
    look(3, "open", "mine")
    look(3, "cars", id)
    look(2, "open", "mine")
    timers()
    world.sent = {}
    act(1, "car_put", id, "ANN 1", false)
    timers()
    eq({ sent("cars", 3), #sent("cars", 2) }, { { { id } }, 0 })
end)

test("only_who_may_put_one_in_reads_their_own_vehicles", function()
    local id = motor(function(config) config.Defaults.ranks[3].rights = { "seen" } end)
    eq({ look(3, "choices", id) }, { nil, "no_right" })
    local rows = look(2, "choices", id).rows
    eq({ #rows, rows[1].plate, rows[1].lend, rows[1].give }, { 1, "BOB 1", true, "Rented" })
end)

local api = function(name, ...) return world.exported[name](...) end

--@ Ann leads, Bob is the deputy, Cat is a member
local function safe(change, db)
    local id = motor(change, db)
    world.vault.lines = { { "char1", "Ann", 1 }, { "char2", "Bob", 2 }, { "@staff", "", 2 } }
    return id
end

test("the_vaults_ask_the_gang_who_may_do_what", function()
    local id = safe()
    eq(api("getVaultGangs", "char2"), { { id = id, name = "The Hawks", vaults = { "gang", "gang_boss" } } })
    eq(api("getVaultGangs", "char3")[1].vaults, { "gang" })
    eq({ api("getVaultGangs", "char4"), api("getVaultGangs", nil) }, { {}, nil })
    eq(api("vaultRights", id, "char2", "gang_boss"), { "put", "take", "craft", "history" })
    eq(api("vaultRights", id, "char3", "gang"), { "put", "history" })
    eq({ api("vaultRights", id, "char3", "gang_boss"), api("vaultRights", id, "char4", "gang"), api("vaultRights", id, "char1", "other"), api("vaultRights", 999, "char1", "gang"), api("vaultRights", nil, "char1", "gang") }, {})
    eq({ api("vaultLevel", id, "gang"), api("vaultLevel", 999, "gang") }, { 3, 0 })
    act(1, "ranks", id, { member = { label = "Crew", rights = { "seen" } } })
    eq({ api("vaultRights", id, "char3", "gang"), api("getVaultGangs", "char3") }, { nil, {} })
    act(2, "leave", id)
    eq({ api("vaultRights", id, "char2", "gang") }, {})
end)

test("without_the_switch_or_before_the_gangs_were_read_no_vault_opens", function()
    local id = safe(function(config) config.Features.vault = false end)
    eq({ api("getVaultGangs", "char1"), api("vaultRights", id, "char1", "gang"), api("vaultLeft", id, "char1", "gang", "items", "bread") }, { {}, nil, 0 })
    eq({ look(1, "vaults", id) }, { nil, "no_right" })
    id = safe(function(config) config.Defaults.tiers[2].features = { vault = false } end)
    eq({ #api("getVaultGangs", "char1"), look(1, "own", id).own.gang.vault }, { 0, nil })
    GangState.ready = false
    eq({ api("getVaultGangs", "char1"), api("vaultRights", id, "char1", "gang") }, {})
end)

test("the_window_shows_the_vaults_a_member_may_open", function()
    local id = safe()
    world.vault.used["gang:" .. id .. "gang"] = 12
    eq(look(1, "own", id).own.gang.vault, true)
    local page = look(2, "vaults", id)
    eq({ #page.rows, page.rows[1].key, page.rows[1].label, page.rows[1].used, page.rows[1].capacity, page.rows[2].least, page.day }, { 2, "gang", "Gang vault", 12, 100, 2, nil })
    eq({ #look(3, "vaults", id).rows, look(4, "vaults", id) }, { 1, nil, "no_right" })
    eq(#look(9, "vaults", id).rows, 2)
    world.vault.mute = true
    eq({ look(1, "vaults", id) }, { nil, "no_vault" })
    world.vault.mute, world.vault.state = nil, "stopped"
    eq({ look(1, "own", id).own.gang.vault, look(1, "vaults", id) }, { nil, nil, "no_right" })
end)

test("the_history_of_a_vault_names_nobody_by_identifier", function()
    local id = safe(function(config) config.Vault.rows = 2 end)
    local page = look(3, "stored", id, "gang")
    eq({ page.rows[1].staff, page.rows[1].by, page.rows[2].by, page.rows[2].act, page.more }, { true, nil, "Bob", 2, 2 })
    for _, row in ipairs(page.rows) do eq(row.identifier, nil) end
    page = look(3, "stored", id, "gang", page.more)
    eq({ #page.rows, page.rows[1].by, page.more, world.vault.asked[1] }, { 1, "Ann", false, "gang:gang:" .. id })
    eq({ look(3, "stored", id, "gang_boss") }, { nil, "no_right" })
    eq({ look(3, "stored", id, "personal") }, { nil, "no_right" })
    eq({ look(4, "stored", id, "gang") }, { nil, "no_right" })
    eq(#look(9, "stored", id, "gang_boss").rows, 2)
end)

test("history_of_the_vault_has_a_switch", function()
    local id = safe(function(config) config.Features.vaultHistory = false end)
    eq({ api("vaultRights", id, "char3", "gang"), look(3, "stored", id, "gang") }, { { "put" }, nil, "no_right" })
end)

local function limited(config)
    config.Features.vaultLimit = true
    config.Vault.perDay = { deputy = { items = 5, weapons = 1 }, member = { items = 0 } }
end

test("a_member_takes_out_as_much_as_the_day_allows", function()
    local id = safe(limited)
    eq({ api("vaultLeft", id, "char2", "gang", "items", "bread"), api("vaultLeft", id, "char2", "gang", "accounts", "money"), api("vaultLeft", id, "char1", "gang", "items", "bread") }, { 5, false, false })
    api("tookFromVault", id, "char2", "gang", "items", "bread", 3)
    api("tookFromVault", id, "char2", "gang_boss", "items", "water", 1)
    api("tookFromVault", id, "char2", "gang", "weapon", "WEAPON_BAT", 1)
    eq({ api("vaultLeft", id, "char2", "gang", "items", "water"), api("vaultLeft", id, "char2", "gang", "weapon", "WEAPON_BAT") }, { 1, 0 })
    eq(look(2, "vaults", id).day, { { what = "items", most = 5, left = 1 }, { what = "weapons", most = 1, left = 0 } })
    eq({ api("vaultLeft", id, "char4", "gang", "items", "bread"), api("vaultLeft", id, "char2", "gang", "else", "bread") }, { 0, 0 })
    local db = world.db
    boot(PEOPLE(), limited, db)
    eq(api("vaultLeft", id, "char2", "gang", "items", "bread"), 1)
    world.clock = world.clock + 86400
    eq(api("vaultLeft", id, "char2", "gang", "items", "bread"), 5)
end)

test("who_leaves_and_comes_back_does_not_get_a_new_day", function()
    local id = safe(limited)
    api("tookFromVault", id, "char2", "gang", "items", "bread", 5)
    api("removeMember", id, 2, nil, 0)
    api("addMember", id, 2)
    api("setRank", id, 2, 2)
    eq(api("vaultLeft", id, "char2", "gang", "items", "bread"), 0)
end)

test("wrong_limits_let_nothing_out_and_are_told", function()
    local id = safe(function(config)
        config.Features.vaultLimit = true
        config.Vault.perDay = { deputy = { items = "many", food = 1 }, boss = { items = 1 }, member = 5 }
    end)
    eq({ api("vaultLeft", id, "char2", "gang", "items", "bread"), api("vaultLeft", id, "char3", "gang", "accounts", "money") }, { 0, 0 })
    eq(#world.said, 4)
    id = safe(function(config) config.Features.vaultLimit, config.Vault.perDay = true, 5 end)
    eq({ api("vaultLeft", id, "char1", "gang", "items", "bread"), #world.said }, { 0, 1 })
end)

test("a_vault_opens_from_the_window_only_with_the_switch_and_not_in_a_closed_place", function()
    local id = safe()
    eq({ act(1, "vault_open", id, "gang") }, { nil, "no_right" })
    id = safe(function(config)
        config.Features.vaultAnywhere = true
        config.Vault.blocked = { { coords = { x = 100.0 }, radius = 10.0 } }
    end)
    eq({ act(3, "vault_open", id, "gang"), act(3, "vault_open", id, "gang_boss") }, { true, nil, "no_right" })
    eq(world.vault.opened, { 3, "gang", "gang:gang:" .. id })
    world.players[3].x = 95.0
    eq({ act(3, "vault_open", id, "gang") }, { nil, "vault_not_here" })
    eq({ act(4, "vault_open", id, "gang") }, { nil, "no_gang" })
    id = safe(function(config) config.Features.vaultAnywhere, config.Vault.blocked = true, { coords = { x = 1.0 } } end)
    eq({ act(3, "vault_open", id, "gang"), #world.said }, { nil, 1 })
end)

test("a_gang_with_something_in_its_vaults_is_not_disbanded_by_its_leader", function()
    local id = safe()
    world.vault.used["gang:" .. id .. "gang_boss"] = 1
    eq({ act(1, "disband", id, "HWK") }, { nil, "vault_full" })
    world.vault.mute = true
    eq({ act(1, "disband", id, "HWK") }, { nil, "no_vault" })
    world.vault.mute, world.vault.used = nil, {}
    eq(act(1, "disband", id, "HWK"), true)
    eq({ api("vaultRights", id, "char1", "gang") }, {})
end)

test("the_vaults_of_a_gang_go_when_it_is_gone_for_good", function()
    local id = safe(limited)
    api("tookFromVault", id, "char2", "gang", "items", "bread", 5)
    api("disband", id)
    world.clock = world.clock + 8 * 86400
    world.vault.mute = true
    eq({ Gangs.remove(id) }, { nil, "failed" })
    eq({ world.vault.dropped, GangState.gone[id] ~= nil }, { nil, true })
    world.vault.mute = nil
    eq({ Gangs.remove(id), world.vault.dropped, next(world.db.took) }, { true, "gang:" .. id, nil })
end)

test("a_server_without_vaults_does_not_wait_for_them", function()
    local id = safe()
    world.vault.state = "missing"
    api("disband", id)
    eq(Gangs.remove(id), true)
end)

test("an_older_raven_vault_has_no_vaults_and_keeps_no_gang", function()
    for _, on in ipairs({ true, false }) do
        local id = safe(function(config)
            config.Features.vault = on
            world.vault.old = true
        end)
        eq({ #world.said, look(1, "own", id).own.gang.vault, look(1, "vaults", id) }, { on and 1 or 0, nil, nil, on and "no_vault" or "no_right" })
        eq(act(1, "disband", id, "HWK"), true)
        eq({ Gangs.remove(id), #world.said }, { true, on and 1 or 0 })
    end
    local id = safe(function() world.vault.old = true end)
    world.vault.old = nil
    for _, fn in ipairs(world.events.onServerResourceStart) do fn("raven_vault") end
    eq(#look(1, "vaults", id).rows, 2)
end)

test("the_leader_waits_while_the_vaults_are_stopped", function()
    local id = safe()
    world.vault.state = "stopped"
    world.ms = world.ms + 3600000
    eq({ act(1, "disband", id, "HWK") }, { nil, "no_vault" })
    api("disband", id)
    eq({ Gangs.remove(id) }, { nil, "failed" })
end)

test("vaults_nobody_ever_started_hold_no_gang_back", function()
    local id = safe()
    local db = world.db
    db.vault_state = "stopped"
    boot(PEOPLE(), nil, db)
    api("disband", id)
    eq({ Gangs.remove(id) }, { nil, "failed" })
    world.ms = world.ms + 700000
    eq(Gangs.remove(id), true)
end)

test("a_short_page_of_raven_vault_does_not_end_the_history", function()
    local id = safe(function() world.vault.page = 2 end)
    local page = look(1, "stored", id, "gang")
    eq({ #page.rows, page.more }, { 2, 2 })
    page = look(1, "stored", id, "gang", page.more)
    eq({ #page.rows, page.more }, { 1, false })
end)

test("everybody_who_looks_shares_one_read_of_the_history", function()
    local id = safe()
    for _, who in ipairs({ 1, 2, 3, 9 }) do eq(#look(who, "stored", id, "gang").rows, 3) end
    eq(world.vault.reads, 1)
    world.vault.lines[4] = { "char1", "Ann", 1 }
    world.events["raven_vault:group"][1]("gang:" .. id, "gang")
    local pages = {}
    for _, who in ipairs({ 1, 2 }) do
        CreateThread(function() pages[who] = GangVaults.history(GangState.book.gangs[id], "gang") end)
    end
    eq({ #pages, world.vault.reads }, { 0, 1 })
    world.ms = world.ms + 2000
    run(3)
    eq({ #pages, #pages[1].rows, #pages[2].rows, world.vault.reads }, { 2, 4, 4, 2 })
end)

test("somebody_who_looks_at_the_vaults_hears_of_a_change", function()
    local id = safe()
    look(1, "vaults", id)
    look(2, "own", id)
    world.sent = {}
    world.events["raven_vault:group"][1]("gang:" .. id, "gang")
    world.events["raven_vault:group"][1]("family:1", "gang")
    timers()
    eq({ #sent("vault", 1), #sent("vault", 2), #sent("vault", 3) }, { 1, 0, 0 })
end)

test("a_vault_the_config_names_wrong_is_told_and_not_shown", function()
    local id = safe(function(config) config.Defaults.vaults = { { name = "gang" }, { name = "cellar" }, { name = "gang" }, 5 } end)
    eq({ #look(1, "vaults", id).rows, #world.said }, { 1, 9 })
end)

test("members_who_are_here_share_the_map", function()
    local id = motor()
    eq({ mapOf(id), world.squad.list["gang:" .. id].color, world.squad.list["gang:" .. id].like }, { "[HWK]1 2 3", 0xce702eff, "gang" })
    act(2, "leave", id)
    eq(mapOf(id), "[HWK]1 3")
    api("edit", id, { tag = "NEW", color = "2c968c" })
    eq({ mapOf(id), world.squad.list["gang:" .. id].color }, { "[NEW]1 3", 0x2c968cff })
    source = 3
    world.events.playerDropped[1]()
    source = nil
    eq(mapOf(id), "[NEW]1")
    api("disband", id)
    eq(world.squad.list["gang:" .. id], nil)
    api("restore", id)
    eq(mapOf(id), "[NEW]1")
end)

test("the_map_comes_back_with_its_resource", function()
    local id = motor()
    world.squad.state, world.squad.list = "stopped", {}
    act(2, "leave", id)
    world.squad.state = "started"
    for _, fn in ipairs(world.events.onServerResourceStart) do fn("raven_squad") end
    eq(mapOf(id), "[HWK]1 3")
end)

test("a_tier_without_the_map_or_the_radio_ends_them", function()
    local id = motor(function(config) config.Defaults.tiers[5].features = { map = false, radio = false } end)
    eq({ mapOf(id), next(world.radio.may) ~= nil }, { "[HWK]1 2 3", true })
    api("setTier", id, "F")
    eq({ mapOf(id), next(world.radio.may), api("getRadio", id) }, {})
end)

test("every_gang_has_a_channel_of_its_own", function()
    local id = motor(function(config) config.Radio.last = 901 end)
    local channel = api("getRadio", id)
    eq({ channel, look(1, "own", id).own.gang.radio, look(9, "office", id).gang.radio }, { 900 + (id - 1) % 2, channel, nil })
    eq({ act(2, "radio", id), world.radio.on[2] }, { true, channel })
    eq({ act(4, "radio", id) }, { nil, "no_gang" })
    act(2, "leave", id)
    eq({ world.radio.on[2], world.radio.may["2:" .. channel], world.radio.may["1:" .. channel] }, { nil, nil, true })
    local other = api("create", { type = "gang", name = "Owls", tag = "OWL" }, 4)
    local third = api("create", { type = "mc", name = "Bears", tag = "BRS" }, 9)
    eq({ api("getRadio", other) == channel, api("getRadio", third), #world.said }, { false, nil, 1 })
end)

test("the_tag_shows_only_with_its_switch", function()
    motor()
    eq(world.tags, {})
    local id = motor(function(config) config.Features.names = true end)
    eq(world.tags, { "HWK#ce702e", "HWK#ce702e", "HWK#ce702e" })
    act(3, "leave", id)
    eq(world.tags[3], nil)
end)

test("a_mistake_in_the_label_of_the_map_changes_nothing_else", function()
    boot(PEOPLE(), function(config) config.Map.label = "100% [%s]" end)
    local id = found(1)
    eq(mapOf(id), "100% [HWK]1")
    boot(PEOPLE(), function(config) config.MapCreate = function() error("mine") end end)
    id = found(1)
    eq({ api("getGang", 1).id, #world.said }, { id, 1 })
end)

test("a_config_without_the_new_files_shares_nothing", function()
    boot(PEOPLE(), function(config)
        config.Features.map, config.Features.radio, config.Features.names, config.TogetherOn = nil, nil, nil, nil
    end)
    eq(api("getGang", 1), nil)
    eq(api("getGang", (found(1) and 1)).name, "The Hawks")
end)

test("nothing_is_shared_without_the_other_resources", function()
    boot(PEOPLE())
    world.squad.state, world.radio.state = "missing", "missing"
    local id = found(1)
    eq({ next(world.squad.list), look(1, "own", id).own.gang.radio, #world.said }, { nil, nil, 0 })
    eq({ act(1, "radio", id) }, { nil, "no_radio" })
end)

--@ A gang with a leader, a deputy and a member, where a tier A has everything and welfare needs one, two and three signatures
local function store(change, db)
    boot(PEOPLE(), function(config)
        config.Features.tickets, config.Features.shop, config.Features.welfare = true, true, true
        config.Tickets.start, config.Tickets.most = 100, 1000
        config.Tickets.trade = { { item = "token", count = 2, tickets = 5 } }
        config.Shop.goods = {
            { item = "bread", count = 10, price = 5 },
            { account = "bank", count = 500, price = 10 },
            { weapon = "WEAPON_BAT", ammo = 7, price = 20 },
            { vehicle = "sultan", price = 30, to = "both" },
            { vehicle = "bus", price = 40, to = "gang" },
            { item = "bread", count = 1, price = 1, level = 9 },
        }
        config.Welfare = { round = "week", days = 0, levels = {
            { signs = 1, goods = { { account = "bank", count = 100 } } },
            { signs = 2, goods = { { account = "bank", count = 100 }, { weapon = "WEAPON_BAT", count = 2, ammo = 9 } } },
            { signs = 3, goods = { { item = "bread", count = 20 } } },
        } }
        if change then change(config) end
    end, db)
    local id = db and next(GangState.book.gangs) or found(1)
    if not db then
        join(id, 1, 2)
        join(id, 1, 3)
        world.exported.setRank(id, 2, 2)
    end
    return id
end

local function has(id) return world.exported.getTickets(id) end
local function inStore(id)
    local out = {}
    for _, row in ipairs(look(1, "welfare", id).store) do out[row.name] = row.count end
    return out
end

test("the_shop_and_the_welfare_are_off_until_somebody_wants_them", function()
    boot(PEOPLE())
    local id = found(1)
    local gang = look(1, "own", id).own.gang
    eq({ gang.tickets, gang.welfare, has(id) }, { nil, nil, nil })
    eq({ look(1, "shop", id) }, { nil, "cannot" })
    eq({ look(1, "welfare", id) }, { nil, "cannot" })
    eq({ look(1, "taken", id) }, { nil, "cannot" })
    eq({ act(1, "shop_buy", id, 1, 1) }, { nil, "no_right" })
    eq({ act(1, "ticket_trade", id, 1, 1) }, { nil, "no_goods" })
    eq({ act(1, "welfare_sign", id) }, { nil, "no_right" })
    eq({ act(1, "welfare_take", id, 1, "bread", 1) }, { nil, "no_right" })
    eq({ world.exported.addTickets(id, 5) }, { false, "cannot" })
    eq({ next(world.db.store), #world.said }, { nil, 0 })
end)

test("things_are_bought_with_the_tickets_of_the_gang", function()
    local id = store()
    eq({ look(1, "own", id).own.gang.tickets, has(id) }, { 100, 100 })
    eq({ act(2, "shop_buy", id, 1, 3) }, { {} })
    eq({ world.players[2].items.bread, has(id), world.db.store[id .. ":0:"].count }, { 30, 85, 85 })
    eq({ act(2, "shop_buy", id, 2, 1) }, { {} })
    eq({ act(2, "shop_buy", id, 3, 1) }, { {} })
    eq({ world.players[2].bank, world.players[2].weapons, has(id) }, { 500, { WEAPON_BAT = 7 }, 55 })
    eq({ act(2, "shop_buy", id, 3, 1) }, { nil, "have_weapon" })
    eq({ act(1, "shop_buy", id, 3, 2) }, { nil, "bad_count" })
    eq({ act(1, "shop_buy", id, 6, 1) }, { nil, "shop_tier" })
    eq({ act(1, "shop_buy", id, 1, 12) }, { nil, "few_tickets" })
    eq({ act(3, "shop_buy", id, 1, 1) }, { nil, "no_right" })
    eq({ act(4, "shop_buy", id, 1, 1) }, { nil, "no_gang" })
    for _, bad in ipairs({ 0, -1, 1.5, 101, "1", 0 / 0 }) do
        eq({ act(1, "shop_buy", id, 1, bad) }, { nil, "bad_count" })
    end
    for _, bad in ipairs({ 0, 7, 1.5, "1", { 1 } }) do
        eq({ act(1, "shop_buy", id, bad, 1) }, { nil, "no_goods" })
    end
    local rows = look(1, "history", id, "goods").rows
    eq({ #rows, rows[1].who, rows[1].after, rows[3].who }, { 3, "3:WEAPON_BAT:1", "20", "1:bread:30" })
end)

test("tickets_come_back_when_the_thing_can_not_be_handed_over", function()
    local id = store()
    world.players[2].room = 5
    eq({ act(2, "shop_buy", id, 1, 1) }, { nil, "no_space" })
    world.players[2].room, world.players[2].jam = nil, 4
    eq({ act(2, "shop_buy", id, 1, 1) }, { nil, "not_handed" })
    eq({ world.players[2].items.bread, has(id), world.db.store[id .. ":0:"].count }, { 0, 100, 100 })
    eq({ act(2, "shop_buy", id, 2, 1) }, { nil, "not_handed" })
    eq({ act(2, "shop_buy", id, 3, 1) }, { nil, "not_handed" })
    world.garage.jam = true
    eq({ act(2, "shop_buy", id, 4, 1, "buyer") }, { nil, "not_handed" })
    eq({ has(id), #look(1, "history", id, "goods").rows }, { 100, 0 })
    world.players[2].jam = nil
    for _, how in ipairs({ true, "loud" }) do
        world.broken = how
        eq({ act(2, "shop_buy", id, 1, 1) }, { nil, "failed" })
        eq({ world.players[2].items.bread, has(id) }, { 0, 100 })
    end
end)

test("a_vehicle_goes_to_the_buyer_or_to_the_gang", function()
    local id = store()
    eq({ act(2, "shop_buy", id, 4, 1) }, { nil, "no_garage" })
    eq({ act(2, "shop_buy", id, 4, 1, "moon") }, { nil, "no_garage" })
    eq({ act(2, "shop_buy", id, 5, 1, "buyer") }, { nil, "no_garage" })
    eq({ act(2, "shop_buy", id, 4, 1, "buyer") }, { { plate = "NEW 1", to = "buyer" } })
    eq({ world.garage.cars["NEW 1"].owner, world.garage.cars["NEW 1"].group, world.garage.cars["NEW 1"].name }, { "char2", nil, "sultan" })
    eq({ act(2, "shop_buy", id, 4, 1, "gang") }, { { plate = "NEW 2", to = "gang" } })
    eq({ world.garage.cars["NEW 2"].owner, world.garage.cars["NEW 2"].group, has(id) }, { "gang:" .. id, "gang:" .. id, 40 })
    eq(look(1, "history", id, "goods").rows[1].who, "4:sultan:NEW 2")
    world.garage.state = "stopped"
    eq({ act(2, "shop_buy", id, 5, 1) }, { nil, "no_garage" })
    local kinds = {}
    for _, row in ipairs(look(2, "shop", id).rows) do kinds[#kinds + 1] = row.kind end
    eq({ kinds, has(id) }, { { 1, 2, 3, 1 }, 40 })
end)

test("two_buyers_at_once_can_not_spend_the_same_tickets", function()
    local id = store(function(config) config.Tickets.start = 5 end)
    world.slow = true
    local first = act(1, "shop_buy", id, 1, 1)
    local second = act(2, "shop_buy", id, 1, 1)
    run()
    eq({ first, second }, { nil, nil })
    eq({ (world.players[1].items.bread or 0) + (world.players[2].items.bread or 0), has(id) }, { 10, 0 })
end)

test("members_hand_in_items_for_tickets", function()
    local id = store()
    world.players[3].items.token = 5
    eq(look(3, "shop", id).trades, { { n = 1, name = "token", count = 2, tickets = 5, have = 5 } })
    eq({ act(3, "ticket_trade", id, 1, 3) }, { nil, "few_items" })
    eq({ act(3, "ticket_trade", id, 1, 2) }, { 10 })
    eq({ world.players[3].items.token, has(id) }, { 1, 110 })
    world.players[3].items.token = 2
    for _, how in ipairs({ true, "loud" }) do
        world.broken = how
        eq({ act(3, "ticket_trade", id, 1, 1) }, { nil, "failed" })
        eq({ world.players[3].items.token, has(id) }, { 2, 110 })
    end
    world.broken = nil
    eq({ world.exported.addTickets(id, 5000, "Zone held") }, { 1000 })
    eq({ act(3, "ticket_trade", id, 1, 1) }, { nil, "tickets_full" })
    eq({ world.exported.addTickets(id, 1) }, { false, "tickets_full" })
    eq({ world.exported.removeTickets(id, 1001) }, { false, "few_tickets" })
    eq({ world.exported.removeTickets(id, 1000) }, { 0 })
    for _, bad in ipairs({ 0, -5, 1.5, "x" }) do
        eq({ world.exported.addTickets(id, bad) }, { false, "bad_count" })
    end
    local rows = look(1, "history", id, "goods").rows
    eq({ rows[2].who, rows[2].after, rows[3].who }, { "Zone held", "890", "1:token:4" })
end)

test("signatures_open_the_levels_and_each_counts_once", function()
    local id = store()
    eq({ act(3, "welfare_sign", id) }, { 1 })
    eq({ act(3, "welfare_sign", id) }, { nil, "signed_already" })
    eq({ act(2, "welfare_sign", id) }, { 2 })
    eq(inStore(id), { bank = 200, WEAPON_BAT = 2 })
    local page = look(3, "welfare", id)
    eq({ page.signs, page.mine, page.why, #page.names, page.levels[2].open, page.levels[3].open }, { 2, true, "signed_already", 2, true, nil })
    eq({ act(1, "welfare_sign", id) }, { 3 })
    eq(inStore(id), { bank = 200, WEAPON_BAT = 2, bread = 20 })
    join(id, 1, 4)
    eq({ act(4, "welfare_sign", id) }, { nil, "welfare_done" })
    world.clock = world.clock + 8 * 86400
    eq({ act(3, "welfare_sign", id) }, { 1 })
    eq({ inStore(id).bank, world.db.store[id .. ":9:" .. world.db.claims[1].round] }, { 300, nil })
end)

test("who_changes_the_gang_can_not_sign_again_in_the_same_round", function()
    local id = store(function(config) config.Wait.leave = 0 end)
    act(3, "welfare_sign", id)
    local other = world.exported.create({ type = "gang", tier = "A", name = "The Owls", tag = "OWL" }, 4)
    eq({ act(3, "leave", id) }, { true })
    join(other, 4, 3)
    eq({ act(3, "welfare_sign", other) }, { nil, "signed_already" })
    eq({ act(4, "welfare_sign", other) }, { 1 })
    local db = world.db
    boot(PEOPLE(), function(config) config.Features.welfare = true config.Welfare.levels = { { signs = 1, goods = { { account = "bank", count = 1 } } }, { signs = 2, goods = { { account = "bank", count = 1 } } } } end, db)
    eq({ act(3, "welfare_sign", other) }, { nil, "signed_already" })
end)

test("a_signature_the_database_refuses_gives_nothing", function()
    local id = store()
    world.broken = true
    eq({ act(3, "welfare_sign", id) }, { nil, "failed" })
    world.broken = nil
    eq({ look(3, "welfare", id).signs, inStore(id) }, { 0, {} })
    world.slow = true
    act(3, "welfare_sign", id)
    act(3, "welfare_sign", id)
    run()
    world.slow = nil
    eq({ look(3, "welfare", id).signs, inStore(id), #world.db.claims }, { 1, { bank = 100 }, 1 })
end)

test("the_tier_and_the_days_in_the_gang_decide_who_signs_for_what", function()
    local id = store(function(config) config.Welfare.days = 2 end)
    eq({ act(3, "welfare_sign", id) }, { nil, "welfare_days" })
    world.clock = world.clock + 2 * 86400
    world.exported.setTier(id, "C")
    eq({ act(3, "welfare_sign", id) }, { 1 })
    eq({ act(2, "welfare_sign", id) }, { nil, "welfare_done" })
    eq({ look(2, "welfare", id).levels[2].low, look(2, "welfare", id).levels[2].tier }, { true, "B" })
    world.exported.setTier(id, "B")
    eq({ act(2, "welfare_sign", id) }, { 2 })
    eq({ act(1, "welfare_sign", id) }, { nil, "welfare_done" })
end)

test("the_welfare_is_handed_out_by_who_has_the_right", function()
    local id = store()
    for player = 1, 3 do act(player, "welfare_sign", id) end
    eq({ act(3, "welfare_take", id, 1, "bread", 5) }, { nil, "no_right" })
    eq({ act(2, "welfare_take", id, 1, "bread", 5) }, { true })
    eq({ world.players[2].items.bread, inStore(id).bread }, { 5, 15 })
    eq({ act(2, "welfare_take", id, 1, "bread", 16) }, { nil, "store_few" })
    eq({ act(2, "welfare_take", id, 3, "WEAPON_BAT", 2) }, { nil, "bad_count" })
    eq({ act(2, "welfare_take", id, 3, "WEAPON_BAT", 1) }, { true })
    eq({ act(2, "welfare_take", id, 3, "WEAPON_BAT", 1) }, { nil, "have_weapon" })
    eq({ world.players[2].weapons.WEAPON_BAT, inStore(id).WEAPON_BAT }, { 9, 1 })
    for _, bad in ipairs({ 0, 9, 1.0, "1" }) do
        eq({ act(2, "welfare_take", id, bad, "", 1) }, { nil, "no_goods" })
    end
    for _, bad in ipairs({ 0, -1, 1.5, "1" }) do
        eq({ act(2, "welfare_take", id, 1, "bread", bad) }, { nil, "bad_count" })
    end
    world.players[2].jam = 3
    eq({ act(2, "welfare_take", id, 1, "bread", 10) }, { nil, "not_handed" })
    eq({ world.players[2].items.bread, inStore(id).bread, world.db.store[id .. ":1:bread"].count }, { 5, 15, 15 })
    world.players[2].room = 1
    eq({ act(2, "welfare_take", id, 1, "bread", 10) }, { nil, "no_space" })
    world.players[2].jam, world.players[2].room, world.broken = nil, nil, true
    eq({ act(2, "welfare_take", id, 1, "bread", 10) }, { nil, "failed" })
    world.broken = nil
    eq({ act(2, "welfare_take", id, 1, "bread", 15) }, { true })
    eq({ inStore(id).bread, world.db.store[id .. ":1:bread"] }, { nil, nil })
    local rows = look(3, "taken", id).rows
    eq({ rows[1].by, rows[1].who, rows[3].who }, { "Bob", "1:bread:15", "1:bread:5" })
end)

test("a_leader_empties_the_welfare_store_before_disbanding", function()
    local id = store(function(config) config.Wait.disband = 0 end)
    act(1, "welfare_sign", id)
    eq({ act(1, "disband", id, "HWK") }, { nil, "welfare_full" })
    eq({ world.exported.disband(id) }, { true })
    eq({ has(id), (look(1, "welfare", id)) }, {})
    eq({ act(10, "o_restore", id) }, { true })
    eq({ has(id), inStore(id) }, { 100, { bank = 100 } })
    eq({ act(1, "welfare_take", id, 2, "bank", 100) }, { true })
    eq({ act(1, "disband", id, "HWK") }, { true })
    eq({ (Gangs.remove(id)), next(world.db.store) }, { true, nil })
end)

test("the_store_is_the_same_after_a_restart", function()
    local id = store()
    act(1, "shop_buy", id, 1, 1)
    act(3, "welfare_sign", id)
    store(nil, world.db)
    eq({ has(id), inStore(id), look(3, "welfare", id).mine }, { 95, { bank = 100 }, true })
    eq({ act(3, "welfare_sign", id) }, { nil, "signed_already" })
end)

test("what_the_server_does_not_know_is_left_out_and_told_once", function()
    local id = store(function(config)
        config.Shop.goods[1].item = "nothing"
        config.Tickets.trade[2] = { item = "nobody", count = 1, tickets = 1 }
        config.Welfare.levels[1].goods[2] = { weapon = "BAT", count = 1 }
    end)
    eq(world.said, { "the shop, the welfare and the prizes leave out what the server does not know: BAT, nobody, nothing" })
    eq({ look(1, "shop", id).rows[1].n, #look(1, "shop", id).trades, #look(1, "welfare", id).levels[1].goods }, { 2, 1, 1 })
    eq({ act(1, "shop_buy", id, 1, 1) }, { nil, "no_goods" })
    eq({ act(1, "ticket_trade", id, 2, 1) }, { nil, "no_goods" })
    eq({ act(1, "welfare_sign", id) }, { 1 })
    eq(inStore(id), { bank = 100 })
    for _, fn in ipairs(world.events["esx:itemsRefreshed"]) do fn() end
    eq(#world.said, 1)
end)

test("the_page_hears_about_tickets_and_signatures", function()
    local id = store()
    look(1, "own", id)
    look(1, "welfare", id)
    look(4, "welfare", id)
    timers()
    world.sent = {}
    act(3, "welfare_sign", id)
    world.exported.addTickets(id, 7)
    timers()
    eq({ sent("welfare", 1), sent("welfare", 4), sent("changed", 1)[1][1].head.tickets }, { { { id } }, {}, 107 })
end)

local function gone(player)
    world.players[player].dropping = true
    for _, fn in ipairs(world.events["esx:playerDropped"]) do fn(player) end
end

test("who_leaves_while_it_is_saved_gets_nothing_and_nothing_is_used_up", function()
    local id = store()
    for player = 1, 3 do act(player, "welfare_sign", id) end
    world.slow = true
    act(2, "shop_buy", id, 2, 1)
    gone(2)
    run()
    act(1, "welfare_take", id, 2, "bank", 200)
    gone(1)
    run()
    world.slow = nil
    eq({ has(id), GangStores.count({ id = id }, 2, "bank") }, { 100, 200 })
    eq({ world.players[1].bank, world.players[2].bank }, { PEOPLE()[1].bank, PEOPLE()[2].bank })
end)

test("another_character_does_not_get_what_the_one_before_bought", function()
    local id = store()
    world.slow = true
    act(2, "shop_buy", id, 2, 1)
    gone(2)
    world.players[2].char, world.players[2].dropping = 77, nil
    for _, fn in ipairs(world.events["esx:playerLoaded"]) do fn(2) end
    run()
    world.slow = nil
    eq({ has(id), world.players[2].bank }, { 100, PEOPLE()[2].bank })
end)

test("a_vehicle_still_comes_when_the_buyer_left", function()
    local id = store()
    world.slow = true
    act(2, "shop_buy", id, 4, 1, "buyer")
    gone(2)
    run()
    world.slow = nil
    eq({ has(id), world.garage.cars["NEW 1"].owner }, { 70, "char2" })
end)

test("nothing_goes_to_a_player_the_core_already_saves", function()
    store()
    world.players[2].dropping = true
    local item, money, bat = { kind = 1, name = "bread" }, { kind = 2, name = "bank" }, { kind = 3, name = "WEAPON_BAT" }
    for _, thing in ipairs({ item, money, bat }) do
        eq({ Config.FrameworkHolds(2, thing, 1), Config.FrameworkHand(2, thing, 1, "x") }, { "offline", false })
    end
    world.players[2].items.bread = 5
    eq({ Config.FrameworkGive(2, "bread", 1), Config.FrameworkTake(2, "bread", 1) }, { 0, 0 })
end)

test("a_trade_that_fails_while_the_player_leaves_is_in_the_console", function()
    local id = store()
    world.players[3].items.token = 2
    world.slow, world.broken = true, true
    act(3, "ticket_trade", id, 1, 1)
    gone(3)
    run()
    eq(world.said[#world.said], "ERROR Cat did not get 2 token back")
end)

test("levels_of_a_single_time_do_not_open_again_after_weekly_rounds", function()
    local function how(round) return function(config) config.Welfare.round = round end end
    local id = store(how("once"))
    act(1, "welfare_sign", id)
    act(2, "welfare_sign", id)
    store(how("week"), world.db)
    act(1, "welfare_sign", id)
    eq(inStore(id).bank, 300)
    store(how("once"), world.db)
    eq({ act(3, "welfare_sign", id) }, { 3 })
    eq(inStore(id).bank, 300)
end)

test("a_hook_can_stop_a_purchase_and_a_signature", function()
    local asked
    local id = store(function(config)
        config.Hooks.WillBuy = function(_, thing) asked = thing return thing.kind ~= "item", "cannot" end
        config.Hooks.WillSign = function(_, identifier) return identifier ~= "char3" end
    end)
    eq({ act(1, "shop_buy", id, 1, 2) }, { nil, "cannot" })
    eq({ asked, has(id) }, { { kind = "item", name = "bread", count = 20, price = 10 }, 100 })
    eq({ act(3, "welfare_sign", id) }, { nil, "cannot" })
    eq({ act(1, "welfare_sign", id) }, { 1 })
end)

local function E(name, ...) return world.exported[name](...) end
local JANUARY <const>, FEBRUARY <const> = 202701, 202702

--@ Two gangs, Ann and Bob lead them. Cat and Dan are citizens. With db it is the same server after a restart
local function ladder(change, db)
    local function config(c)
        c.Features.prizes = true
        c.Prizes.places = { { place = 1, goods = { { item = "bread", count = 5 }, { vehicle = "sultan" } } }, { place = { 2, 3 }, goods = { { account = "bank", count = 1000 } } } }
        c.Prizes.people = { { place = 1, goods = { { weapon = "WEAPON_BAT", ammo = 9 } } } }
        if change then change(c) end
    end
    if db then return boot(PEOPLE(), config, db) end
    return fight(config)
end

local function nextMonth()
    world.clock = NOW + 30 * 86400
    GangRankings.look()
end

--@ "1 Exiles 20, 2 The Hawks 10", and the whole page
local function board(player, kind, span, group)
    local page, why = look(player, "ranking", kind, span or false, group or false)
    if not page then return nil, why end
    local out = {}
    for i, row in ipairs(page.rows) do out[i] = ("%d %s %d"):format(row.place, row.name, row.points) end
    return table.concat(out, ", "), page
end

test("points_count_for_the_month_and_for_ever", function()
    local a = ladder()
    eq({ E("addPoints", a, 10, "zone", "Zone held") }, { 10 })
    eq({ E("addPoints", a, 5, "event") }, { 5 })
    eq({ E("removePoints", a, 20, "event", "Late") }, { -5 })
    eq({ E("removePoints", a, 1, "event") }, { false, "no_points" })
    world.ms = world.ms + 60000
    eq({ E("getPoints", a) }, { 10, 1 })
    eq({ (E("getPoints", a, "zone")), (E("getPoints", a, "zone", true)), (E("getPoints", a, "story")), (E("getPoints", 77)) }, { 10, 10, 0, 0 })
    for _, bad in ipairs({ 0, -1, 1.5, "x", 100001 }) do eq({ E("addPoints", a, bad, "zone") }, { false, "bad_points" }) end
    eq({ E("addPoints", a, 1, "moon") }, { false, "no_group" })
    eq({ E("addPoints", 77, 1, "zone") }, { false, "no_gang" })
    eq({ E("addPoints", a, 1, "zone", nil, ("x"):rep(81)) }, { false, "bad_ref" })
    eq({ world.db.ranks[JANUARY .. "|gang|" .. a .. "|"].points, world.db.ranks["0|gang|" .. a .. "|zone"].points }, { 10, 10 })
    world.broken = true
    eq({ E("addPoints", a, 1, "zone") }, { false, "failed" })
    world.ms = world.ms + 60000
    eq((E("getPoints", a)), 10)
end)

test("the_same_number_of_a_script_counts_once", function()
    local a, b = ladder()
    eq({ E("addPoints", a, 10, "zone", "Zone held", "zone-1") }, { 10 })
    eq({ E("addPoints", a, 10, "zone", "Zone held", "zone-1") }, { true, "counted" })
    eq({ E("addPoints", b, 10, "zone", "Zone held", "zone-1") }, { 10 })
    eq({ (E("getPoints", a)), (E("getPoints", b)) }, { 10, 10 })
end)

test("every_type_has_a_board_and_citizens_have_their_own", function()
    local a, b = ladder()
    E("addPoints", a, 10, "zone")
    E("addPoints", b, 20, "event")
    E("addCitizenPoints", 3, 7, "event", "Race won")
    E("addCitizenPoints", 4, 9, "event")
    local text, page = board(1, "gang")
    eq({ text, page.own.place, page.span, page.months, page.count }, { "1 Exiles 20, 2 The Hawks 10", 2, JANUARY, {}, 2 })
    eq((board(1, "gang", false, "zone")), "1 The Hawks 10")
    text, page = board(3, "*")
    eq({ text, page.own.name, page.own.identifier }, { "1 Dan 9, 2 Cat 7", "Cat", nil })
    eq((board(1, "family")), "")
    eq({ look(1, "ranking", "nothing") }, { nil, "cannot" })
    eq({ look(1, "ranking", "gang", 202612) }, { nil, "no_month" })
    eq(#E("getRanking", "gang"), 2)
end)

test("whoever_is_in_a_gang_is_not_on_the_board_of_the_citizens", function()
    local a = ladder(function(config) config.Wait.leave = 0 end)
    eq({ E("addCitizenPoints", 1, 5, "event") }, { false, "in_gang" })
    eq({ E("addCitizenPoints", "nobody", 5, "event") }, { false, "offline" })
    eq({ E("addCitizenPoints", 3, 5, "event") }, { 5 })
    eq((board(4, "*")), "1 Cat 5")
    E("addMember", a, 3)
    world.ms = world.ms + 60000
    eq((board(4, "*")), "")
    eq({ E("addCitizenPoints", 3, 5, "event") }, { false, "in_gang" })
    act(3, "leave", a)
    world.ms = world.ms + 60000
    eq((board(4, "*")), "1 Cat 5")
end)

test("the_places_and_prizes_are_fixed_when_the_month_ends", function()
    local a, b = ladder()
    E("addPoints", a, 10, "zone")
    E("addPoints", b, 20, "event")
    E("addCitizenPoints", 3, 7, "event")
    nextMonth()
    eq({ (board(1, "gang")), (board(1, "gang", 0)), (board(1, "gang", JANUARY)), (board(1, "gang", JANUARY, "zone")), (board(3, "*", JANUARY)) },
        { "", "1 Exiles 20, 2 The Hawks 10", "1 Exiles 20, 2 The Hawks 10", "1 The Hawks 10", "1 Cat 7" })
    eq({ #world.db.rewards, world.db.rewards[1].month }, { 4, JANUARY })
    local won = look(2, "won").rows
    eq({ #won, won[1].thing.name, won[1].place, won[1].month, won[1].gang, won[1].may, won[2].thing.name }, { 2, "bread", 1, JANUARY, b, true, "sultan" })
    eq(look(1, "won").rows[1].thing.name, "bank")
    eq({ look(3, "won").rows[1].thing.name, look(3, "won").rows[1].gang, #look(4, "won").rows }, { "WEAPON_BAT", nil, 0 })
    eq(world.told[#world.told][1], "month")
    GangRankings.look()
    eq(#world.db.rewards, 4)
    eq({ E("addPoints", a, 3, "zone") }, { 3 })
    world.ms = world.ms + 60000
    eq((board(1, "gang")), "1 The Hawks 3")
end)

test("a_month_that_ended_while_the_server_was_off_is_closed_once", function()
    local a = ladder()
    E("addPoints", a, 10, "zone")
    local db = world.db
    for _ = 1, 2 do
        ladder(function() world.clock = NOW + 30 * 86400 end, db)
        eq({ #world.db.rewards, #look(1, "ranking", "gang").months }, { 2, 1 })
    end
    eq({ (board(1, "gang", FEBRUARY)), (board(1, "gang", JANUARY)), (E("getPoints", a, nil, true)), #look(1, "won").rows }, { "", "1 The Hawks 10", 10, 2 })
end)

test("the_council_changes_points_with_a_reason_but_not_its_own", function()
    local a, b = ladder()
    local function to(id, more)
        local out = { id = id, points = 5, group = "event", reason = "Won the race" }
        for k, v in pairs(more or {}) do out[k] = v end
        return out
    end
    eq({ act(1, "o_points", "gang", to(b)) }, { nil, "no_council" })
    eq({ act(C, "o_points", "gang", to(b)) }, { 5 })
    eq({ act(C, "o_points", "gang", to(b, { reason = " " })) }, { nil, "need_reason" })
    eq({ act(C, "o_points", "gang", to(b, { points = 1.5 })) }, { nil, "bad_points" })
    eq({ act(C, "o_points", "gang", to("1")) }, { nil, "no_gang" })
    eq({ act(C, "o_points", "gang", "text") }, { nil, "failed" })
    eq({ act(C, "o_points", "family", to(b)) }, { nil, "no_gang" })
    eq({ act(C, "o_points", "gang", to(b, { points = -2 })) }, { -2 })
    local row = look(3, "rank_log", "gang").rows[1]
    eq({ row.points, row.group, row.who, row.by, row.reason, row.holder.name }, { -2, "event", 1, nil, "Won the race", "Exiles" })
    eq(look(C, "rank_log", "gang").rows[1].by, "Nina")
    eq({ look(2, "history", b, "points").rows[1].by, look(C, "history", b, "points").rows[1].by }, { nil, "Nina" })
    E("addMember", a, C)
    eq({ act(C, "o_points", "gang", to(a)) }, { nil, "own_gang" })
    eq({ act(C, "o_points", "gang", to(b)) }, { 5 })
    eq({ act(C, "o_reset", "gang", { reason = "New start" }) }, { nil, "own_gang" })
    eq({ act(ROOT, "o_points", "gang", to(a)) }, { 5 })
    eq(look(3, "rank_log", "gang").rows[1].who, 2)
end)

test("the_council_gives_citizens_points_but_not_itself", function()
    ladder()
    local function to(key, id) return { [key] = id, points = 5, group = "event", reason = "Won the race" } end
    eq({ act(C, "o_points", "*", to("player", 3)) }, { 5 })
    eq({ act(C, "o_points", "*", to("player", 1)) }, { nil, "in_gang" })
    eq({ act(C, "o_points", "*", to("player", 55)) }, { nil, "offline" })
    eq({ act(C, "o_points", "*", to("player", C)) }, { nil, "own_gang" })
    eq({ act(C, "o_points", "*", to("id", look(3, "ranking", "*").own.id)) }, { 5 })
    E("addCitizenPoints", C, 1, "event")
    world.ms = world.ms + 60000
    eq({ act(C, "o_points", "*", to("id", look(C, "ranking", "*").own.id)) }, { nil, "own_gang" })
    eq({ act(C, "o_reset", "*", { reason = "New start" }) }, { nil, "own_gang" })
    eq({ act(ROOT, "o_reset", "*", { reason = "New start" }) }, { true })
end)

test("a_reset_takes_one_gang_one_group_or_the_whole_board", function()
    local a, b = ladder()
    local function all()
        world.ms = world.ms + 60000
        return ("%d %d, %d %d"):format((E("getPoints", a)), (E("getPoints", b)), (E("getPoints", a, nil, true)), (E("getPoints", b, nil, true)))
    end
    for _, id in ipairs({ a, b }) do E("addPoints", id, 10, "zone") E("addPoints", id, 1, "event") end
    eq({ act(C, "o_reset", "gang", { id = a, reason = "x" }) }, { true })
    eq(all(), "0 11, 11 11")
    eq({ act(C, "o_reset", "gang", { group = "zone", reason = "x" }) }, { true })
    eq(all(), "0 1, 11 11")
    eq({ act(C, "o_reset", "gang", { ever = true, reason = "x" }) }, { true })
    eq(all(), "0 1, 0 0")
    eq({ act(C, "o_reset", "gang", { ever = true, reason = "x" }) }, { nil, "no_points" })
    for _, bad in ipairs({ 0, -1, 1.5, "1" }) do eq({ act(C, "o_reset", "gang", { id = bad, reason = "x" }) }, { nil, "failed" }) end
    eq({ act(C, "o_reset", "gang", { group = "moon", reason = "x" }) }, { nil, "no_group" })
    eq({ act(C, "o_reset", "gang", {}) }, { nil, "need_reason" })
    eq({ #look(3, "rank_log", "gang").rows, look(3, "rank_log", "gang").rows[1].what }, { 7, 2 })
    world.players[C].grade = 2
    eq({ act(C, "o_reset", "gang", { reason = "x" }) }, { nil, "no_right" })
    ladder(nil, world.db)
    eq(all(), "0 1, 0 0")
end)

test("prizes_are_for_admins_until_the_config_gives_the_council_a_limit", function()
    local a, b = ladder()
    local function first(...) return { { from = 1, to = 1, goods = { ... } } } end
    local bread, car = { kind = 1, name = "bread", count = 9 }, { kind = 4, name = "sultan", count = 1 }
    eq({ act(C, "o_prizes", "gang", first(bread)) }, { nil, "no_right" })
    eq({ act(ROOT, "o_prizes", "gang", first(bread, car)) }, { true })
    local page = look(3, "prizes", "gang")
    eq({ page.prizes[1].goods[1].count, page.prizes[1].goods[2].garage, page.set, look(ROOT, "prizes", "gang").prizes[1].goods[2].garage }, { 9, nil, true, "main" })
    eq({ act(ROOT, "o_prizes", "gang", first({ kind = 1, name = "gold", count = 1 })) }, { nil, "unknown_thing" })
    eq({ act(ROOT, "o_prizes", "gang", { { from = 2, to = 1, goods = { bread } } }) }, { nil, "bad_prizes" })
    eq({ act(ROOT, "o_prizes", "gang", { { from = 1, to = 3, goods = { bread } }, { from = 2, to = 4, goods = { bread } } }) }, { nil, "bad_prizes" })
    eq({ act(ROOT, "o_prizes", "gang", "text") }, { nil, "failed" })
    ladder(function(config) config.Prizes.council = { item = 10, account = 500 } end, world.db)
    eq(look(3, "prizes", "gang").prizes[1].goods[1].count, 9)
    eq({ act(C, "o_prizes", "gang", first(bread)) }, { true })
    eq({ act(C, "o_prizes", "gang", first(bread, car)) }, { nil, "over_limit" })
    eq({ act(C, "o_prizes", "gang", first(bread, { kind = 1, name = "scrap", count = 2 })) }, { nil, "over_limit" })
    eq({ act(C, "o_prizes", "gang", false) }, { true })
    page = look(3, "prizes", "gang")
    eq({ page.set, #page.prizes }, { nil, 2 })
    local extra = { id = b, reason = "Best show", goods = { { kind = 1, name = "bread", count = 6 } } }
    eq({ act(C, "o_reward", "gang", extra) }, { true })
    eq({ act(C, "o_reward", "gang", extra) }, { nil, "over_limit" })
    eq({ act(ROOT, "o_reward", "gang", extra) }, { true })
    eq({ act(ROOT, "o_reward", "gang", { id = b, goods = extra.goods }) }, { nil, "need_reason" })
    eq({ act(ROOT, "o_reward", "gang", { id = b, reason = "x", goods = {} }) }, { nil, "bad_prizes" })
    E("addMember", a, C)
    eq({ act(C, "o_prizes", "gang", first(bread)) }, { nil, "own_gang" })
end)

test("a_reward_is_taken_once_by_who_has_the_right", function()
    local a, b = ladder()
    E("addMember", b, 3)
    E("addPoints", b, 20, "event")
    nextMonth()
    local rows = look(2, "won").rows
    eq({ look(3, "won").rows[1].may, act(3, "reward_take", b, rows[1].id) }, { false, nil, "no_right" })
    eq({ act(1, "reward_take", a, rows[1].id) }, { nil, "reward_gone" })
    eq({ act(4, "reward_take", false, rows[1].id) }, { nil, "reward_gone" })
    world.players[2].room = 1
    eq({ act(2, "reward_take", b, rows[1].id) }, { nil, "no_space" })
    world.players[2].room, world.players[2].jam = nil, 0
    eq({ act(2, "reward_take", b, rows[1].id) }, { nil, "not_handed" })
    eq({ world.db.rewards[rows[1].id].taken, #look(2, "won").rows }, { nil, 2 })
    world.players[2].jam = nil
    eq({ act(2, "reward_take", b, rows[1].id) }, { {} })
    eq({ act(2, "reward_take", b, rows[1].id) }, { nil, "reward_gone" })
    eq(world.players[2].items.bread, 5)
    eq({ act(2, "reward_take", b, rows[2].id) }, { { plate = "NEW 1" } })
    eq(world.garage.cars["NEW 1"].group, "gang:" .. b)
    local log = look(1, "rewards", "gang").rows
    eq({ #log, log[1].taker, log[1].holder.name, log[1].place }, { 2, "Bob", "Exiles", 1 })
end)

test("two_members_can_not_take_the_same_reward", function()
    local _, b = ladder()
    E("addMember", b, 3)
    E("setRank", b, 3, 2)
    E("addPoints", b, 20, "event")
    nextMonth()
    local id = look(2, "won").rows[1].id
    world.slow = true
    act(2, "reward_take", b, id)
    act(3, "reward_take", b, id)
    run()
    eq((world.players[2].items.bread or 0) + (world.players[3].items.bread or 0), 5)
end)

test("a_citizen_takes_what_they_won_and_time_runs_out", function()
    ladder(function(config) config.Prizes.days = 3 end)
    E("addCitizenPoints", 3, 7, "event")
    nextMonth()
    local id = look(3, "won").rows[1].id
    world.clock = world.clock + 4 * 86400
    eq({ act(3, "reward_take", false, id) }, { nil, "reward_gone" })
    eq({ #look(3, "won").rows, look(1, "rewards", "*").rows[1].over }, { 0, true })
    eq({ act(ROOT, "o_reward", "*", { player = 3, reason = "Sorry", goods = { { kind = 4, name = "sultan", count = 1 } } }) }, { true })
    eq({ act(3, "reward_take", false, look(3, "won").rows[1].id) }, { { plate = "NEW 1" } })
    eq({ world.garage.cars["NEW 1"].owner, world.garage.cars["NEW 1"].group }, { "char3", nil })
end)

test("a_market_takes_parts_over_and_gives_them_back", function()
    local id = store(function(config) config.Features.prizes = true end)
    eq(look(1, "open", "mine").away, nil)
    world.sent = {}
    eq({ E("takeOver", "shop"), E("takeOver", "welfare"), E("takeOver", "rewards"), E("takeOver", "moon") }, { true, true, true, false })
    eq(sent("away", 1)[1], { { shop = true } })
    eq(look(1, "open", "mine").away, { shop = true, welfare = true, rewards = true })
    eq({ act(1, "shop_buy", id, 1, 1) }, { nil, "taken_over" })
    eq({ act(1, "welfare_sign", id) }, { nil, "taken_over" })
    eq({ act(1, "reward_take", id, 1) }, { nil, "taken_over" })
    eq({ look(1, "welfare", id) }, { nil, "cannot" })
    eq({ #look(1, "shop", id).rows, #look(1, "shop", id).trades }, { 0, 1 })
    eq({ E("signWelfare", 1, id) }, { 1 })
    eq(#E("getWelfare", 1, id).levels, 3)
    E("giveBack", "welfare")
    eq({ act(2, "welfare_sign", id) }, { 2 })
    for _, fn in ipairs(world.events["onResourceStop"]) do fn("other") end
    eq(look(1, "open", "mine").away, nil)
    eq({ act(1, "shop_buy", id, 1, 1) }, { {} })
end)

test("tickets_are_paid_once_and_come_back_once", function()
    local id = store()
    local thing = { kind = 1, name = "bread", count = 3 }
    eq({ E("payTickets", 1, id, 30, thing, "m-1") }, { true })
    eq({ E("payTickets", 1, id, 30, thing, "m-1") }, { true, "counted" })
    eq(has(id), 70)
    eq({ E("payTickets", 1, id, 71, thing, "m-2") }, { false, "few_tickets" })
    eq({ E("payTickets", 3, id, 1, thing, "m-3") }, { false, "no_right" })
    eq({ E("payTickets", 4, id, 1, thing, "m-4") }, { false, "no_gang" })
    eq({ E("payTickets", 1, id, 1, thing) }, { false, "bad_ref" })
    for _, bad in ipairs({ 0, -5, 1.5, "x" }) do eq({ E("payTickets", 1, id, bad, thing, "m-5") }, { false, "bad_count" }) end
    eq({ E("returnTickets", "m-1") }, { true })
    eq({ E("returnTickets", "m-1") }, { true, "counted" })
    eq({ E("returnTickets", "m-9") }, { false, "no_ref" })
    eq({ E("payTickets", 1, id, 30, thing, "m-1") }, { false, "returned" })
    eq(has(id), 100)
    local read = Config.DatabasePaid
    eq({ E("payTickets", 1, id, 10, thing, "m-6") }, { true })
    Config.DatabasePaid = function() error("gone away") end
    eq({ E("returnTickets", "m-6") }, { false, "failed" })
    eq({ E("payTickets", 1, id, 10, thing, "m-7") }, { false, "failed" })
    Config.DatabasePaid = read
    eq(has(id), 90)
    eq({ E("returnTickets", "m-6") }, { true })
    eq(has(id), 100)
end)

test("a_vehicle_from_another_shop_comes_with_the_plate_that_was_written_down", function()
    local id = store()
    eq({ E("giveGangVehicle", 1, id, "sultan", { plate = "MKT 1" }) }, { "MKT 1" })
    eq({ world.garage.cars["MKT 1"].group, world.garage.cars["MKT 1"].place }, { "gang:" .. id, "main" })
    eq({ E("giveGangVehicle", 1, id, "sultan") }, { "NEW 1" })
    for _, bad in ipairs({ "", " A", "A ", "TOO LONG 1", "A'B", "mkt 1", 5 }) do eq({ E("giveGangVehicle", 1, id, "sultan", { plate = bad }) }, { false, "bad_plate" }) end
    world.garage.jam = true
    eq({ E("giveGangVehicle", 1, id, "sultan", { plate = "MKT 2" }) }, { false, "not_handed" })
    world.garage.state = "stopped"
    eq({ E("giveGangVehicle", 1, id, "sultan", { plate = "MKT 2" }) }, { false, "no_garage" })
end)

test("only_who_looks_at_a_board_hears_about_it", function()
    local a = ladder()
    for player = 1, 3 do look(player, "open", "rank") end
    look(1, "ranking", "gang")
    look(2, "ranking", "*")
    timers()
    world.sent = {}
    E("addPoints", a, 1, "zone")
    E("addPoints", a, 1, "zone")
    timers()
    eq({ #sent("rank", 1), #sent("rank", 2), #sent("rank", 3) }, { 1, 0, 0 })
end)

test("a_ranking_that_is_off_is_nowhere", function()
    local a = ladder(function(config) config.Features.ranking = false end)
    local on = GangState.kinds.features
    eq({ on.prizes, on.rankLog, on.rankPeople }, { false, false, false })
    eq({ E("addPoints", a, 1, "zone") }, { false, "cannot" })
    for _, what in ipairs({ "ranking", "rank_log", "prizes", "rewards", "won" }) do eq({ look(1, what, "gang") }, { nil, "cannot" }) end
    eq({ act(ROOT, "o_points", "gang", { id = a, points = 1, group = "zone", reason = "x" }) }, { nil, "cannot" })
    eq(GangWindow.build(Config, GangState.kinds, function() return true end).ranking, nil)
    a = ladder(function(config) config.Features.rankLog, config.Features.rankPeople = false, false end)
    eq({ E("addPoints", a, 1, "zone") }, { 1 })
    eq({ look(1, "rank_log", "gang") }, { nil, "cannot" })
    eq(#look(C, "rank_log", "gang").rows, 1)
    eq({ E("addCitizenPoints", 3, 1, "zone") }, { false, "cannot" })
    eq({ look(1, "ranking", "*") }, { nil, "cannot" })
end)

--@ Runs fn right after the database did what this name says, before the answer is there
local function after(name, fn)
    local real = Config[name]
    Config[name] = function(...)
        local out = table.pack(real(...))
        Config[name] = real
        fn()
        return table.unpack(out, 1, out.n)
    end
end

--@ The next call of this name does not get an answer
local function lost(name, times)
    local real, left = Config[name], times or 1
    Config[name] = function(...)
        if left == 0 then return real(...) end
        left = left - 1
        error("no database")
    end
end

local function gift(id, more)
    local out = { id = id, reason = "Best show", goods = { { kind = 1, name = "bread", count = 6 } } }
    for key, value in pairs(more or {}) do out[key] = value end
    return out
end

test("a_gang_that_is_disbanded_while_points_are_saved_harms_nobody", function()
    local a = ladder()
    E("addCitizenPoints", 3, 1, "event")
    GangRankings.citizen("char3").id = a
    world.told = {}
    after("DatabaseRank", function() eq({ E("disband", a) }, { true }) end)
    eq({ E("addPoints", a, 5, "zone") }, { 5 })
    local told = {}
    for _, entry in ipairs(world.told) do told[entry[1]] = (told[entry[1]] or 0) + 1 end
    eq({ told.points, told.citizenPoints }, { 1, nil })
    local b = E("getGang", 2).id
    after("DatabaseAddRewards", function() E("disband", b) end)
    eq({ act(ROOT, "o_reward", "gang", gift(b)) }, { true })
end)

--@ The player is faster than the clock
local function still() GangClock.plan = function() end end

test("rewards_stay_while_others_are_read_and_when_that_fails", function()
    local a, b = ladder()
    still()
    eq({ act(ROOT, "o_reward", "gang", gift(b)) }, { true })
    local seen
    local real = Config.DatabaseLoadRewards
    Config.DatabaseLoadRewards = function(...) seen = #look(2, "won").rows return real(...) end
    eq({ act(ROOT, "o_reward", "gang", gift(a)) }, { true })
    Config.DatabaseLoadRewards = real
    eq({ seen, #look(2, "won").rows, #look(1, "won").rows }, { 1, 1, 1 })
    lost("DatabaseLoadRewards")
    eq({ act(ROOT, "o_reward", "gang", gift(a)) }, { true })
    eq({ #world.db.rewards, #look(2, "won").rows, #look(1, "won").rows }, { 3, 1, 1 })
    world.ms = world.ms + 6000
    eq({ #look(2, "won").rows, #look(1, "won").rows }, { 1, 2 })
end)

test("a_reward_taken_while_others_are_read_does_not_come_back", function()
    local _, b = ladder()
    act(ROOT, "o_reward", "gang", gift(b))
    local id = look(2, "won").rows[1].id
    after("DatabaseLoadRewards", function() eq({ act(2, "reward_take", b, id) }, { {} }) end)
    act(ROOT, "o_reward", "gang", gift(b))
    eq({ #look(2, "won").rows, look(2, "won").rows[1].id ~= id }, { 1, true })
end)

test("a_reward_that_could_not_be_handed_over_or_put_back_is_not_lost", function()
    local _, b = ladder()
    still()
    act(ROOT, "o_reward", "gang", gift(b))
    local id = look(2, "won").rows[1].id
    world.players[2].jam = 0
    lost("DatabaseLeaveReward")
    eq({ act(2, "reward_take", b, id) }, { nil, "not_handed" })
    world.players[2].jam = nil
    eq({ act(2, "reward_take", b, id) }, { {} })
    eq({ act(2, "reward_take", b, id) }, { nil, "reward_gone" })
    eq(world.players[2].items.bread, 6)
end)

--@ The next call is saved, but its answer never comes
local function unheard(name)
    local real = Config[name]
    Config[name] = function(...)
        Config[name] = real
        real(...)
        error("connection lost")
    end
end

local function told(name)
    local count = 0
    for _, entry in ipairs(world.told) do count = count + (entry[1] == name and 1 or 0) end
    return count
end

test("a_reward_whose_way_back_was_not_answered_goes_out_once", function()
    local _, b = ladder()
    still()
    E("addMember", b, 3)
    E("setRank", b, 3, 2)
    act(ROOT, "o_reward", "gang", gift(b))
    local id = look(2, "won").rows[1].id
    world.players[2].jam = 0
    unheard("DatabaseLeaveReward")
    eq({ act(2, "reward_take", b, id) }, { nil, "not_handed" })
    world.players[2].jam = nil
    lost("DatabaseTakeReward")
    eq({ act(3, "reward_take", b, id) }, { nil, "failed" })
    eq({ act(3, "reward_take", b, id) }, { {} })
    eq({ world.players[3].items.bread, world.db.rewards[id].taken_name }, { 6, "Cat" })
    ladder(nil, world.db)
    eq(#look(2, "won").rows, 0)
end)

test("a_reward_that_was_marked_without_an_answer_is_not_lost", function()
    local _, b = ladder()
    still()
    act(ROOT, "o_reward", "gang", gift(b))
    local id = look(2, "won").rows[1].id
    unheard("DatabaseTakeReward")
    eq({ act(2, "reward_take", b, id) }, { nil, "failed" })
    eq({ act(2, "reward_take", b, id) }, { {} })
    eq({ world.players[2].items.bread, act(2, "reward_take", b, id) }, { 6, nil, "reward_gone" })
end)

test("a_reward_that_waits_is_free_in_the_database_as_soon_as_it_answers", function()
    local _, b = ladder()
    still()
    act(ROOT, "o_reward", "gang", gift(b))
    local id = look(2, "won").rows[1].id
    world.players[2].jam = 0
    lost("DatabaseLeaveReward", 2)
    eq({ act(2, "reward_take", b, id) }, { nil, "not_handed" })
    eq(GangRewards.look() ~= nil, true)
    eq({ GangRewards.look(), world.db.rewards[id].taken }, { nil, nil })
    ladder(nil, world.db)
    eq(#look(2, "won").rows, 1)
end)

test("the_clock_frees_a_reward_at_once_when_an_answer_got_lost", function()
    for _, name in ipairs({ "DatabaseTakeReward", "DatabaseLeaveReward" }) do
        local _, b = ladder()
        act(ROOT, "o_reward", "gang", gift(b))
        local id = look(2, "won").rows[1].id
        world.players[2].jam = 0
        local planned, plan = 0, GangClock.plan
        GangClock.plan = function() planned = planned + 1 plan() end
        if name == "DatabaseTakeReward" then unheard(name) else lost(name) end
        act(2, "reward_take", b, id)
        run()
        eq({ name, planned, world.db.rewards[id].taken }, { name, 1, nil })
        ladder(nil, world.db)
        eq(#look(2, "won").rows, 1)
    end
end)

test("rewards_that_could_not_be_read_show_up_by_themselves", function()
    local _, b = ladder()
    local planned = 0
    GangClock.plan = function() planned = planned + 1 end
    lost("DatabaseLoadRewards", 2)
    eq({ act(ROOT, "o_reward", "gang", gift(b)) }, { true })
    eq({ planned, #E("getRewards", 2, b).rows }, { 1, 0 })
    local told_of, real = {}, GangViews.rank
    GangViews.rank = function(type) told_of[type] = true real(type) end
    eq({ GangRewards.look() ~= nil, next(told_of) }, { true, nil })
    eq({ GangRewards.look(), told_of.gang, told_of["*"] }, { nil, true, true })
    eq(#E("getRewards", 2, b).rows, 1)
end)

test("the_clock_is_woken_once_for_a_reward_that_is_tried_again_and_again", function()
    local _, b = ladder()
    act(ROOT, "o_reward", "gang", gift(b))
    local id = look(2, "won").rows[1].id
    local planned = 0
    GangClock.plan = function() planned = planned + 1 end
    lost("DatabaseTakeReward", 3)
    for _ = 1, 3 do eq({ act(2, "reward_take", b, id) }, { nil, "failed" }) end
    world.players[2].jam = 0
    lost("DatabaseLeaveReward")
    eq({ act(2, "reward_take", b, id) }, { nil, "not_handed" })
    eq(planned, 1)
end)

test("an_old_answer_does_not_hide_that_a_later_reading_failed", function()
    local _, b = ladder()
    still()
    local real = Config.DatabaseLoadRewards
    Config.DatabaseLoadRewards = function(...)
        local rows = real(...)
        Config.DatabaseLoadRewards = real
        lost("DatabaseLoadRewards")
        eq({ act(ROOT, "o_reward", "gang", gift(b)) }, { true })
        return rows
    end
    GangRewards.read()
    eq(#E("getRewards", 2, b).rows, 0)
    eq({ GangRewards.look(), #E("getRewards", 2, b).rows }, { nil, 1 })
end)

test("a_shop_hears_when_rewards_are_there_after_a_failed_reading", function()
    local _, b = ladder()
    still()
    lost("DatabaseLoadRewards")
    act(ROOT, "o_reward", "gang", gift(b))
    lost("DatabaseLoadRewards")
    act(ROOT, "o_reward", "*", gift(nil, { player = 3 }))
    world.told = {}
    eq(GangRewards.look(), nil)
    local heard = {}
    for _, entry in ipairs(world.told) do
        if entry[1] == "market" then heard[#heard + 1] = ("%s %s %s"):format(entry[2], entry[3], entry[4]) end
    end
    table.sort(heard)
    eq(heard, { b .. " rewards nil", "false rewards 3" })
end)

test("a_gang_that_is_disbanded_before_points_are_saved_harms_nobody", function()
    local a = ladder()
    E("addCitizenPoints", 3, 1, "event")
    GangRankings.citizen("char3").id = a
    world.told = {}
    after("DatabaseRanked", function() eq({ E("disband", a) }, { true }) end)
    eq({ E("addPoints", a, 5, "zone", "x", "kill:1") }, { false, "no_gang" })
    eq({ told("points"), told("citizenPoints"), #world.db.ranklog }, { 0, 0, 1 })
end)

test("a_month_that_was_closed_without_an_answer_is_told", function()
    local _, b = ladder()
    E("addPoints", b, 20, "event")
    world.told = {}
    unheard("DatabaseCloseMonth")
    nextMonth()
    GangRankings.look()
    eq({ told("month"), #look(2, "won").rows, (board(1, "gang", JANUARY)) }, { 1, 2, "1 Exiles 20" })
end)

test("a_month_that_never_closes_holds_up_no_other", function()
    for _, stuck in ipairs({ 202611, 202612 }) do
        local _, b = ladder()
        for _, month in ipairs({ 202611, 202612 }) do
            for _, group in ipairs({ "", "event" }) do
                world.db.ranks[("%d|gang|%d|%s"):format(month, b, group)] = { month = month, type = "gang", holder = b, group = group, points = 20, at = NOW - 86400 * 40 }
            end
        end
        local real = Config.DatabaseCloseMonth
        Config.DatabaseCloseMonth = function(month, ...) return month ~= stuck and real(month, ...) end
        world.told = {}
        nextMonth()
        GangRankings.look()
        eq({ told("month"), #look(2, "won").rows, board(1, "gang", 202611 + 202612 - stuck) ~= nil }, { 1, 2, true })
        Config.DatabaseCloseMonth = real
        GangRankings.look()
        eq({ told("month"), #look(2, "won").rows }, { 2, 4 })
    end
end)

test("a_database_that_is_down_is_not_asked_by_every_look", function()
    local a = ladder()
    still()
    local asked = 0
    Config.DatabaseLoadRewards = function() asked = asked + 1 error("no database") end
    act(ROOT, "o_reward", "gang", gift(a))
    for _ = 1, 5 do look(1, "won") end
    eq(asked, 1)
    world.ms = world.ms + 6000
    for _ = 1, 5 do look(1, "won") end
    eq(asked, 2)
end)

test("a_month_that_can_not_close_is_closed_later_and_holds_up_nobody", function()
    local a, b = ladder()
    E("addPoints", b, 20, "event")
    lost("DatabaseCloseMonth")
    nextMonth()
    eq({ E("addPoints", a, 3, "event") }, { 3 })
    lost("DatabaseCloseMonth")
    eq({ act(ROOT, "o_prizes", "gang", false) }, { nil, "month_open" })
    eq({ #world.db.rewards, #look(2, "won").rows }, { 0, 0 })
    world.told = {}
    GangRankings.look()
    GangRankings.look()
    eq({ #world.db.rewards, #look(2, "won").rows }, { 2, 2 })
    local months = 0
    for _, entry in ipairs(world.told) do months = months + (entry[1] == "month" and 1 or 0) end
    eq(months, 1)
    eq({ act(ROOT, "o_prizes", "gang", false) }, { true })
end)

test("a_month_is_told_once_also_when_reading_fails_after_it_was_closed", function()
    for _, name in ipairs({ "DatabaseMonths", "DatabaseLoadRewards" }) do
        local _, b = ladder()
        E("addPoints", b, 20, "event")
        world.told = {}
        lost(name)
        nextMonth()
        GangRankings.look()
        GangRankings.look()
        local months = 0
        for _, entry in ipairs(world.told) do months = months + (entry[1] == "month" and 1 or 0) end
        eq({ name, months, #look(2, "won").rows }, { name, 1, 2 })
    end
end)

test("the_gangs_start_without_a_month_that_can_not_close", function()
    local _, b = ladder()
    for _, group in ipairs({ "", "event" }) do
        world.db.ranks[("202612|gang|%d|%s"):format(b, group)] = { month = 202612, type = "gang", holder = b, group = group, points = 20, at = NOW - 86400 * 20 }
    end
    world.db.jammed = true
    ladder(nil, world.db)
    eq({ GangState.ready, E("addPoints", b, 2, "event") }, { true, 2 })
    world.db.jammed = nil
    GangRankings.look()
    eq(#look(2, "won").rows, 2)
end)

test("a_clock_that_goes_back_changes_no_month_that_is_over", function()
    local a = ladder()
    E("addPoints", a, 10, "zone")
    nextMonth()
    E("addPoints", a, 7, "zone")
    world.clock = NOW
    E("addPoints", a, 1, "zone")
    GangRankings.look()
    world.clock = NOW + 30 * 86400
    world.ms = world.ms + 60000
    eq({ E("getPoints", a) }, { 8, 1 })
    eq((board(1, "gang", JANUARY)), "1 The Hawks 10")
end)

test("long_texts_fit_and_stop_nothing", function()
    local a, b = ladder(function(config) config.Prizes.places[1].goods[1].label = ("\u{e01}"):rep(81) end)
    eq(#GangState.problems, 1)
    local reason = ("\u{e01}"):rep(120)
    eq({ act(ROOT, "o_points", "gang", { id = b, points = 5, group = "event", reason = reason }) }, { 5 })
    eq({ look(1, "rank_log", "gang").rows[1].reason, look(2, "history", b, "points").rows[1].thing ~= nil }, { reason, look(2, "history", b, "points").rows[1].thing ~= nil })
    eq(utf8.len(world.db.history[#world.db.history].target), 80)
    eq({ act(ROOT, "o_reset", "gang", { id = b, reason = reason }) }, { true })
    E("addPoints", a, 5, "event")
    nextMonth()
    eq(#look(1, "won").rows, 2)
end)

test("a_name_that_changed_is_new_in_the_months_before_too", function()
    local a = ladder()
    E("addPoints", a, 10, "zone")
    nextMonth()
    eq((board(1, "gang", JANUARY)), "1 The Hawks 10")
    eq({ E("edit", a, { name = "The Owls" }) }, { true })
    eq((board(1, "gang", JANUARY)), "1 The Owls 10")
end)

test("everybody_who_looks_at_a_board_shares_one_answer", function()
    local a = ladder()
    E("addPoints", a, 1, "zone")
    local asked, real = 0, Config.DatabaseRankLog
    Config.DatabaseRankLog = function(...) asked = asked + 1 return real(...) end
    for _ = 1, 3 do eq(#look(3, "rank_log", "gang").rows, 1) end
    eq({ asked, look(3, "rank_log", "gang").rows[1].by }, { 1, nil })
    eq({ #look(C, "rank_log", "gang").rows, asked }, { 1, 2 })
    E("addPoints", a, 1, "zone")
    eq({ #look(3, "rank_log", "gang").rows, asked }, { 2, 3 })
    look(3, "rank_log", "gang", 2)
    look(3, "rank_log", "gang", 2)
    eq(asked, 5)
    Config.DatabaseRankLog = function() error("no database") end
    E("addPoints", a, 1, "zone")
    eq({ look(3, "rank_log", "gang") }, { nil, "failed" })
    Config.DatabaseRankLog = real
    eq(#look(3, "rank_log", "gang").rows, 3)
end)

test("tickets_come_back_only_where_the_balance_is_known", function()
    local id = store()
    eq({ E("payTickets", 1, id, 30, { kind = 1, name = "bread" }, "m-1") }, { true })
    store(function(config)
        config.Features.tickets, config.Features.shop, config.Features.welfare, config.Tickets.start = false, false, false, 0
    end, world.db)
    eq({ E("returnTickets", "m-1") }, { false, "failed" })
    store(nil, world.db)
    eq({ has(id), E("returnTickets", "m-1") }, { 70, true })
    eq(has(id), 100)
end)

test("a_plate_that_is_there_says_so_and_own_types_are_fine", function()
    local id = store()
    eq({ E("giveGangVehicle", 1, id, "sultan", { plate = "MKT 1" }) }, { "MKT 1" })
    eq({ E("giveGangVehicle", 1, id, "sultan", { plate = "MKT 1" }) }, { false, "plate_taken" })
    eq(world.garage.cars["MKT 1"].group, "gang:" .. id)
    eq({ E("giveGangVehicle", 1, id, "trflat", { type = "trailer", garage = "yard" }) }, { "NEW 1" })
    eq({ E("giveGangVehicle", 1, id, "trflat", { type = "trailer" }) }, { false, "no_goods" })
end)

test("a_type_of_the_server_can_be_a_prize", function()
    ladder()
    local prize = { { from = 1, to = 1, goods = { { kind = 4, name = "trflat", count = 1, type = "trailer", garage = "yard" } } } }
    eq({ act(ROOT, "o_prizes", "gang", prize) }, { true })
end)

--@ A PNG with the right parts. Whether they unpack is for the page, the server reads only what they say
local function png(side, more)
    local function part(name, data) return string.pack(">I4", #data) .. name .. data .. "\0\0\0\0" end
    return "\x89PNG\r\n\x1a\n" .. part("IHDR", string.pack(">I4I4BBBBB", side, side, 8, 6, 0, 0, 0)) .. part("IDAT", "\x78\x9c" .. (more or "x"):rep(40)) .. part("IEND", "")
end

local BIG <const>, SMALL <const> = png(512), png(160)

local function logos(list, change)
    return function(config)
        --@ As a config from before 1.9.0 says it, and names for members, so both can be in one save
        config.LogoBy = "leader"
        config.Fields = { name = "gang", tag = "gang" }
        config.Features.logo = true
        for _, name in ipairs(list) do config.Features[name] = true end
        if change then change(config) end
    end
end

---@return integer status, string|nil logo, string|nil why, table answer
local function request(method, path, body, headers)
    local answer = {}
    world.http({
        method = method, path = path, headers = headers or { ["Content-Length"] = body and tostring(#body) or nil },
        setDataHandler = function(fn) answer.read = true fn(body) end,
    }, { writeHead = function(status, head) answer.status, answer.head = status, head end, send = function(text) answer.body = text end })
    local value = answer.body and answer.body:find("^json") and json.decode(answer.body) or {}
    return answer.status, value.logo, value.why, answer
end

local function upload(player, gang, big, small, office)
    big, small = big or BIG, small or SMALL
    local key, why = act(player, office and "o_logo_ticket" or "logo_ticket", gang, #big, #small)
    if not key then return nil, why end
    local _, logo, no = request("POST", "/up/" .. key, big .. small)
    return logo, no
end

local function stored()
    local out = 0
    for _ in pairs(world.db.stored) do out = out + 1 end
    return out
end

local function gangOf(id) return GangState.book.gangs[id] end

--@ Old files go in the line of the gangs behind the change that made them old, so that has to be over before the next one
local once = act
local function act(...)
    local value, why = once(...)
    run(3)
    return value, why
end

local function later()
    world.ms = world.ms + 700000
    GangLogos.sweep()
    run(3)
end

test("a_logo_is_uploaded_saved_and_read_by_everybody", function()
    boot(PEOPLE(), logos({ "logoUpload" }))
    local id = found(1)
    local logo = upload(1, id)
    eq({ GangLogo.name(logo) ~= nil, stored(), gangOf(id).logo }, { true, 2 })
    eq({ act(1, "edit", id, { logo = logo }) }, { true })
    eq({ gangOf(id).logo, world.db.gangs[id].logo }, { logo, logo })
    local address = "https://gangs-abc123.users.cfx.re/raven_gangsystem/logo" .. logo .. ".png"
    eq({ world.exported.getGang(1).logo, world.exported.getInfo(id).logo }, { address, address })
    local status, _, _, answer = request("GET", "/logo" .. logo .. ".png")
    eq({ status, answer.body == BIG, answer.head["Content-Type"] }, { 200, true, "image/png" })
    eq({ select(4, request("GET", "/logo" .. logo .. "_s.png")).body == SMALL }, { true })
    for _, path in ipairs({ "/logo/aaaaaaaaaaaa.png", "/logo/../config/config.general.lua", "/", "/up/abc" }) do eq({ path, (request("GET", path)) }, { path, 404 }) end
    boot(PEOPLE(), logos({ "logoUpload" }), world.db)
    eq(gangOf(id).logo, logo)
end)

test("a_fake_or_wrong_file_is_refused_by_the_server", function()
    boot(PEOPLE(), logos({ "logoUpload" }))
    local id = found(1)
    for _, case in ipairs({
        { ("a"):rep(200), SMALL, "logo_type" }, { "\xff\xd8\xff\xe0" .. ("x"):rep(200), SMALL, "logo_type" }, { png(256), SMALL, "logo_small" },
        { png(1024), SMALL, "logo_shape" }, { BIG, ("a"):rep(200), "logo_type" }, { BIG, png(512), "logo_shape" },
    }) do
        eq({ case[3], upload(1, id, case[1], case[2]) }, { case[3], nil, case[3] })
    end
    eq({ stored(), next(world.db.files) }, { 0 })
end)

test("a_file_that_is_too_large_is_never_read", function()
    boot(PEOPLE(), logos({ "logoUpload" }))
    local id = found(1)
    eq({ act(1, "logo_ticket", id, 512 * 1024 + 1, 100) }, { nil, "logo_big" })
    eq({ act(1, "logo_ticket", id, 1000, 97 * 1024) }, { nil, "logo_big" })
    for _, bad in ipairs({ -5, 0, 1.5, "100", true }) do eq({ act(1, "logo_ticket", id, bad, 100) }, { nil, "logo_big" }) end
    for _, case in ipairs({ { ["Content-Length"] = "99999999" }, { ["content-length"] = "1" }, {}, { ["Transfer-Encoding"] = "chunked", ["Content-Length"] = tostring(#BIG + #SMALL) } }) do
        local key = act(1, "logo_ticket", id, #BIG, #SMALL)
        local status, _, _, answer = request("POST", "/up/" .. key, BIG .. SMALL, case)
        eq({ status == 413 or status == 411, answer.read, (request("POST", "/up/" .. key, BIG .. SMALL)) }, { true, nil, 404 })
    end
    local key = act(1, "logo_ticket", id, #BIG, #SMALL)
    local status, logo, why = request("POST", "/up/" .. key, BIG, { ["Content-Length"] = tostring(#BIG + #SMALL) })
    eq({ status, why, logo }, { 400, "logo_type" })
end)

test("a_ticket_works_once_for_a_short_time_and_for_one_gang", function()
    boot(PEOPLE(), logos({ "logoUpload" }))
    local id = found(1)
    local other = world.exported.create({ type = "gang", tier = "A", name = "Second", tag = "SEC" }, 2)
    local key = act(1, "logo_ticket", id, #BIG, #SMALL)
    world.ms = world.ms + 30001
    eq((request("POST", "/up/" .. key, BIG .. SMALL)), 404)
    local first = act(1, "logo_ticket", id, #BIG, #SMALL)
    local second = act(1, "logo_ticket", id, #BIG, #SMALL)
    eq({ (request("POST", "/up/" .. first, BIG .. SMALL)), (request("POST", "/up/" .. second, BIG .. SMALL)), (request("POST", "/up/" .. second, BIG .. SMALL)) }, { 404, 200, 404 })
    local logo = upload(1, id)
    eq({ act(2, "edit", other, { logo = logo }) }, { nil, "logo_again" })
    eq({ act(2, "logo_ticket", id, #BIG, #SMALL) }, { nil, "no_gang" })
    join(id, 1, 3)
    eq(act(3, "logo_ticket", id, #BIG, #SMALL), nil)
    eq({ act(1, "edit", id, { logo = "/aaaaaaaaaaaa" }) }, { nil, "logo_again" })
    world.ms = world.ms + 600001
    eq({ act(1, "edit", id, { logo = logo }) }, { nil, "logo_again" })
end)

test("uploads_have_a_limit_for_each_player", function()
    boot(PEOPLE(), logos({ "logoUpload" }, function(config) config.Logo.hourly = 3 end))
    local id = found(1)
    for _ = 1, 2 do eq(upload(1, id) ~= nil, true) end
    eq({ upload(1, id, ("a"):rep(200)) }, { nil, "logo_type" })
    eq({ upload(1, id) }, { nil, "logo_hourly" })
    world.ms = world.ms + 3600001
    eq(upload(1, id) ~= nil, true)
end)

test("files_nobody_uses_go_and_the_one_in_use_stays", function()
    boot(PEOPLE(), logos({ "logoUpload" }, function(config) config.EditHours = 0 end))
    local id = found(1)
    local first = upload(1, id)
    act(1, "edit", id, { logo = first })
    local second = upload(1, id)
    act(1, "edit", id, { logo = second })
    upload(1, id)
    eq(stored(), 6)
    later()
    eq({ stored(), gangOf(id).logo, world.db.stored["uploads" .. second .. ".png"] ~= nil }, { 2, second, true })
    eq({ act(1, "edit", id, { logo = "" }) }, { true })
    eq({ stored(), next(world.db.files), world.exported.getInfo(id).logo }, { 0 })
end)

test("a_gang_that_can_come_back_keeps_its_logo_until_it_is_gone_for_good", function()
    boot(PEOPLE(), logos({ "logoUpload" }))
    local id = found(1)
    act(1, "edit", id, { logo = upload(1, id) })
    eq({ world.exported.disband(id) }, { true })
    later()
    eq(stored(), 2)
    eq(Gangs.remove(id), true)
    later()
    eq({ stored(), world.db.gangs[id].logo }, { 0 })
end)

test("a_disk_that_is_full_saves_no_logo_and_costs_nothing", function()
    boot(PEOPLE(), logos({ "logoUpload", "logoFee" }))
    local id = found(1)
    world.account.money["gang:" .. id] = 50000
    world.full = true
    eq({ upload(1, id) }, { nil, "failed" })
    eq({ world.account.money["gang:" .. id], next(world.db.files), #world.said }, { 50000, nil, 1 })
end)

test("a_new_logo_is_paid_from_the_account_of_the_gang", function()
    boot(PEOPLE(), logos({ "logoUpload", "logoFee" }, function(config) config.EditHours = 0 end))
    local id = found(1)
    eq({ upload(1, id) }, { nil, "no_bank" })
    world.account.money["gang:" .. id] = 24999
    eq({ upload(1, id) }, { nil, "no_money_gang" })
    world.account.money["gang:" .. id] = 60000
    local logo = upload(1, id)
    eq(world.account.money["gang:" .. id], 60000)
    eq({ act(1, "edit", id, { logo = logo }), world.account.money["gang:" .. id], world.account.note }, { true, 35000, "New logo" })
    eq({ act(1, "edit", id, { logo = logo }) }, { nil, "same" })
    eq({ act(1, "edit", id, { name = "Other Hawks" }), act(1, "edit", id, { logo = "" }) }, { true, true })
    eq(world.account.money["gang:" .. id], 35000)
end)

test("a_logo_that_could_not_be_saved_or_paid_is_as_before", function()
    boot(PEOPLE(), logos({ "logoUpload", "logoFee", "logoWait" }))
    local id = found(1)
    local account = "gang:" .. id
    world.account.money[account] = 60000
    local logo = upload(1, id)
    world.fieldJam = true
    eq({ act(1, "edit", id, { logo = logo }) }, { nil, "failed" })
    eq({ world.account.money[account], gangOf(id).logo }, { 60000 })
    world.fieldJam = nil
    world.account.jam = "no_money"
    eq({ act(1, "edit", id, { logo = logo, name = "New Hawks" }) }, { nil, "no_money_gang" })
    eq({ gangOf(id).logo, gangOf(id).name, world.db.gangs[id].logo, world.db.gangs[id].name, GangWishes.till(gangOf(id), "logo") }, { nil, "The Hawks", nil, "The Hawks" })
    world.account.jam, world.account.state = nil, "stopped"
    eq({ act(1, "edit", id, { logo = logo }) }, { nil, "no_bank" })
    world.account.state = "started"
    eq({ act(1, "edit", id, { logo = logo }), world.account.money[account] }, { true, 35000 })
end)

test("a_member_pays_with_their_own_money_when_the_config_says_so", function()
    boot(PEOPLE(), logos({ "logoUpload", "logoFee" }, function(config) config.Logo.from = "bank" end))
    local id = found(1)
    eq({ upload(1, id) }, { nil, "no_money" })
    world.players[1].bank = 30000
    eq({ act(1, "edit", id, { logo = upload(1, id) }), world.players[1].bank, world.account.asked }, { true, 5000 })
end)

test("the_next_logo_waits_and_the_council_does_not", function()
    boot(PEOPLE(), logos({ "logoUpload", "logoWait" }, function(config) config.EditHours = 0 end))
    local id = found(1)
    eq({ act(1, "edit", id, { logo = upload(1, id) }) }, { true })
    eq({ upload(1, id) }, { nil, "field_wait" })
    eq({ act(1, "edit", id, { name = "Late Hawks" }) }, { true })
    eq(look(1, "own", id).own.gang.tills.logo, NOW + 7 * 86400)
    boot(PEOPLE(), logos({ "logoUpload", "logoWait" }, function(config) config.EditHours = 0 end), world.db)
    eq({ upload(1, id) }, { nil, "field_wait" })
    local logo = upload(9, id, nil, nil, true)
    eq({ act(9, "o_edit", id, { logo = logo }), gangOf(id).logo }, { true, logo })
    world.clock = NOW + 7 * 86400
    eq(upload(1, id) ~= nil, true)
    os.time = real_time
end)

test("a_logo_waits_for_the_council_and_is_paid_with_the_yes", function()
    boot(PEOPLE(), logos({ "logoUpload", "logoFee", "logoWait", "logoAsk" }))
    local id = found(1)
    local account = "gang:" .. id
    world.account.money[account] = 30000
    local logo = upload(1, id)
    eq({ act(1, "edit", id, { logo = logo }) }, { true })
    eq({ gangOf(id).logo, world.account.money[account], world.db.fields[id].logo.wanted }, { nil, 30000, logo })
    eq({ world.exported.getInfo(id).logo, look(1, "own", id).own.gang.asks.logo.to, look(9, "office", id).gang.asks.logo.by }, { nil, logo, "Ann" })
    for _, row in ipairs(look(2, "board").rows) do eq(row.asks, nil) end
    eq({ act(1, "edit", id, { logo = logo }) }, { nil, "same" })
    eq({ act(9, "o_answer", id, "logo", true, "/aaaaaaaaaaaa") }, { nil, "ask_other" })
    eq({ act(1, "o_answer", id, "logo", true, logo) }, { nil, "no_council" })
    world.account.money[account] = 10
    eq({ act(9, "o_answer", id, "logo", true, logo) }, { nil, "no_money_gang" })
    world.account.money[account] = 30000
    boot(PEOPLE(), logos({ "logoUpload", "logoFee", "logoWait", "logoAsk" }), world.db)
    world.account.money[account] = 30000
    eq({ act(9, "o_answer", id, "logo", true, logo) }, { true })
    eq({ gangOf(id).logo, world.account.money[account], world.db.fields[id].logo.wanted, stored() }, { logo, 5000, nil, 2 })
    eq({ act(9, "o_answer", id, "logo", true, logo) }, { nil, "ask_other" })
    eq({ upload(1, id) }, { nil, "field_wait" })
    os.time = real_time
end)

test("a_no_of_the_council_or_a_change_of_mind_costs_nothing", function()
    boot(PEOPLE(), logos({ "logoUpload", "logoFee", "logoAsk" }))
    local id = found(1)
    local account = "gang:" .. id
    world.account.money[account] = 30000
    act(1, "edit", id, { logo = upload(1, id) })
    eq({ act(9, "o_answer", id, "logo", false, GangWishes.wanted(gangOf(id), "logo")) }, { true })
    later()
    eq({ gangOf(id).logo, world.account.money[account], stored(), GangWishes.wanted(gangOf(id), "logo") }, { nil, 30000, 0 })
    act(1, "edit", id, { logo = upload(1, id) })
    local first = GangWishes.wanted(gangOf(id), "logo")
    act(1, "edit", id, { logo = upload(1, id) })
    later()
    eq({ GangWishes.wanted(gangOf(id), "logo") ~= first, stored() }, { true, 2 })
    eq({ act(9, "o_answer", id, "logo", true, first) }, { nil, "ask_other" })
    eq({ act(1, "ask_back", id, "logo"), stored(), world.account.money[account] }, { true, 0, 30000 })
    eq({ act(1, "ask_back", id, "logo") }, { nil, "same" })
end)

test("somebody_who_left_the_gang_does_not_pay_for_its_logo", function()
    boot(PEOPLE(), logos({ "logoUpload", "logoFee", "logoAsk" }, function(config) config.Logo.from = "bank" end))
    local id = found(1)
    join(id, 1, 2)
    world.players[1].bank, world.players[2].bank = 30000, 30000
    local logo = upload(1, id)
    eq({ act(1, "edit", id, { logo = logo }) }, { true })
    eq({ world.exported.setLeader(id, 2) }, { true })
    eq({ world.exported.removeMember(id, 1, "") }, { true })
    eq({ act(9, "o_answer", id, "logo", true, logo) }, { nil, "field_payer" })
    eq({ world.players[1].bank, gangOf(id).logo }, { 30000 })
    eq({ act(9, "o_answer", id, "logo", false, logo) }, { true })
end)

test("a_logo_the_council_put_on_does_not_wait_again_later", function()
    boot(PEOPLE(), logos({ "logoFee", "logoAsk" }, function(config) config.Logos = { "wolf.png", "bear.png" } config.EditHours = 0 end))
    local id = found(1)
    world.account.money["gang:" .. id] = 60000
    eq({ act(1, "edit", id, { logo = "wolf.png" }) }, { true })
    eq({ act(9, "o_edit", id, { logo = "wolf.png" }) }, { true })
    eq({ act(1, "edit", id, { logo = "" }) }, { true })
    eq({ GangWishes.wanted(gangOf(id), "logo"), world.db.fields[id].logo.wanted, act(9, "o_answer", id, "logo", true, "wolf.png") }, { nil, nil, nil, "ask_other" })
    act(1, "edit", id, { logo = "wolf.png" })
    eq({ act(9, "o_edit", id, { logo = "bear.png" }), GangWishes.wanted(gangOf(id), "logo") }, { true, "wolf.png" })
end)

test("an_old_database_file_starts_while_logos_are_off", function()
    local lost = function(config) config.DatabaseLoadFields = nil config.DatabaseLoadDues = nil config.DatabaseLooseLogos = nil end
    boot(PEOPLE(), lost)
    eq({ GangState.ready, world.said }, { true, {} })
end)

test("a_file_a_gang_still_has_here_is_never_removed", function()
    boot(PEOPLE(), logos({ "logoUpload", "logoFee" }, function(config) config.EditHours = 0 end))
    local id = found(1)
    world.account.money["gang:" .. id] = 90000
    local first = upload(1, id)
    eq({ act(1, "edit", id, { logo = first }) }, { true })
    local second = upload(1, id)
    local save, times = Config.DatabaseSetFields, 0
    Config.DatabaseSetFields = function(...) times = times + 1 if times > 1 then return false end return save(...) end
    world.account.jam = "no_money"
    eq({ act(1, "edit", id, { logo = second }) }, { nil, "no_money_gang" })
    eq({ gangOf(id).logo, world.db.gangs[id].logo }, { first, second })
    later()
    eq({ world.db.stored["uploads" .. first .. ".png"] ~= nil, (request("GET", "/logo" .. first .. ".png")) }, { true, 200 })
end)

test("a_logo_that_went_while_a_hook_waited_is_not_put_on", function()
    boot(PEOPLE(), logos({ "logoUpload" }, function(config) config.EditHours = 0 end))
    local id = found(1)
    local first = upload(1, id)
    act(1, "edit", id, { logo = first })
    later()
    local second = upload(1, id)
    local open = false
    Config.Hooks.WillName = function() while not open do Wait(0) end return true end
    local got
    CreateThread(function() got = { Gangs.edit({ script = true, name = "x", may = function() end }, gangOf(id), { logo = first, name = "Other Hawks" }) } end)
    eq({ act(1, "edit", id, { logo = second }) }, { true })
    later()
    open = true
    run(5)
    eq({ got[2], gangOf(id).logo, gangOf(id).name }, { "logo_again", second, "The Hawks" })
    Config.Hooks.WillName = nil
end)

test("a_bank_without_an_answer_is_asked_again_and_never_takes_twice", function()
    boot(PEOPLE(), logos({ "logoFee" }, function(config) config.Logos = { "wolf.png" } end))
    local id = found(1)
    local account = "gang:" .. id
    world.account.money[account] = 30000
    world.account.jam = "database"
    act(1, "edit", id, { logo = "wolf.png" })
    run(4)
    eq({ gangOf(id).logo, world.account.money[account], world.said }, { "wolf.png", 30000, {} })
    world.account.jam = nil
    run(4)
    eq({ world.account.money[account], world.said }, { 5000, {} })
    local asked = world.account.asked
    run(20)
    eq({ world.account.money[account], world.account.asked }, { 5000, asked })
end)

test("a_bank_that_never_answers_does_not_hold_up_the_others", function()
    boot(PEOPLE(), logos({ "logoFee" }, function(config) config.Logos = { "wolf.png" } end))
    local id = found(1)
    world.account.money["gang:" .. id] = 30000
    world.account.stuck = true
    act(1, "edit", id, { logo = "wolf.png" })
    eq(gangOf(id).logo, nil)
    world.ms = world.ms + 5001
    run(3)
    eq(gangOf(id).logo, "wolf.png")
    eq(type(world.exported.create({ type = "gang", tier = "A", name = "Second", tag = "SEC" }, 2)), "number")
    for _ = 1, 8 do world.ms = world.ms + 5001 run(3) end
    eq(#world.said, 1)
end)

test("a_gang_founded_with_a_logo_waits_for_the_next_one", function()
    boot(PEOPLE(), logos({ "logoWait" }, function(config) config.Logos = { "wolf.png", "bear.png" } config.EditHours = 0 config.Features.create = true config.Create.price = 0 end))
    local id = act(1, "create", { type = "gang", name = "Mine", tag = "MIN", logo = "wolf.png" })
    eq({ gangOf(id).logo, act(1, "edit", id, { logo = "bear.png" }) }, { "wolf.png", nil, "field_wait" })
    eq({ act(9, "o_edit", id, { logo = "bear.png" }) }, { true })
end)

test("a_logo_does_not_wait_when_what_came_with_it_was_not_saved", function()
    boot(PEOPLE(), logos({ "logoAsk" }, function(config) config.Logos = { "wolf.png", "bear.png" } config.EditHours = 0 end))
    local id = found(1)
    act(1, "edit", id, { logo = "wolf.png" })
    world.fieldJam = true
    eq({ act(1, "edit", id, { logo = "bear.png", name = "Other Hawks" }) }, { nil, "failed" })
    world.fieldJam = nil
    eq({ GangWishes.wanted(gangOf(id), "logo"), world.db.fields[id].logo.wanted, look(1, "own", id).own.gang.asks.logo.by }, { "wolf.png", "wolf.png", "Ann" })
    eq({ act(1, "edit", id, { logo = "bear.png", name = "Other Hawks" }), GangWishes.wanted(gangOf(id), "logo"), gangOf(id).name }, { true, "bear.png", "Other Hawks" })
end)

test("many_readers_wait_for_a_slow_store_and_unknown_names_never_reach_it", function()
    boot(PEOPLE(), logos({ "logoUpload" }))
    local id = found(1)
    local logo = upload(1, id)
    act(1, "edit", id, { logo = logo })
    local open, asked = false, 0
    Config.LogoRead = function() asked = asked + 1 while not open do Wait(0) end return "data" end
    local answers = {}
    for i = 1, 40 do
        world.http({ method = "GET", path = "/logo" .. logo .. ".png", headers = {} }, { writeHead = function(status) answers[i] = status end, send = function() end })
    end
    eq({ asked, next(answers) }, { 32 })
    eq({ (request("GET", "/logo/aaaaaaaaaaaa.png")), asked }, { 404, 32 })
    open = true
    run(5)
    for i = 1, 40 do eq({ i, answers[i] }, { i, 200 }) end
end)

test("each_switch_of_the_logos_takes_away_only_its_own", function()
    boot(PEOPLE(), logos({}))
    local id = found(1)
    eq({ world.http, act(1, "logo_ticket", id, #BIG, #SMALL) }, { nil, nil, "cannot" })
    eq({ act(9, "o_logo_ticket", id, #BIG, #SMALL) }, { nil, "cannot" })
    eq({ act(1, "ask_back", id, "logo") }, { nil, "same" })
    eq(act(9, "o_answer", id, "logo", true, "/aaaaaaaaaaaa"), nil)
    boot(PEOPLE(), logos({ "logoUpload" }))
    id = found(1)
    local logo = upload(1, id)
    act(1, "edit", id, { logo = logo })
    eq(GangWishes.till(gangOf(id), "logo"), nil)
    boot(PEOPLE(), logos({}), world.db)
    eq({ look(1, "own", id).own.gang.logo, world.exported.getInfo(id).logo, stored() }, { nil, nil, 2 })
    boot(PEOPLE(), nil, world.db)
    eq({ world.said, world.exported.getInfo(id).logo }, { {} })
end)

test("the_logo_of_others_only_follows_a_known_address", function()
    boot(PEOPLE(), logos({ "logoUpload" }))
    local id = found(1)
    local logo = upload(1, id)
    act(1, "edit", id, { logo = logo })
    world.convars.web_baseUrl = ""
    eq({ world.exported.getInfo(id).logo, #world.said }, { nil, 0 })
    world.ms = world.ms + 200000
    eq({ world.exported.getInfo(id).logo, world.exported.getInfo(id).logo, #world.said }, { nil, nil, 1 })
    Config.Logo.url = "https://gangs.example.com/raven_gangsystem"
    eq(world.exported.getInfo(id).logo, "https://gangs.example.com/raven_gangsystem/logo" .. logo .. ".png")
end)

local PAID <const> = { by = "gang", price = 100, from = "gang", days = 5, ask = true }
--@ A new value for each field, all of them allowed by the config as it is
local NEW <const> = { name = "Night Hawks", tag = "NHK", color = "3f78c8", shape = "hex", logo = "wolf.png" }

--@ Logos from the folder of the config, and the rules of the fields
local function fielded(fields, change)
    return function(config)
        config.Features.logo = true
        config.Logos = { "wolf.png", "bear.png" }
        config.Fields = fields
        if change then change(config) end
    end
end

local function each(rule)
    local out = {}
    for _, name in ipairs(GangFields.LIST) do out[name] = rule end
    return out
end

local function has(id)
    local gang, out = gangOf(id), {}
    for _, name in ipairs(GangFields.LIST) do out[name] = gang[name] end
    return out
end

test("out_of_the_box_a_leader_changes_badge_and_logo_and_nothing_else", function()
    boot(PEOPLE(), fielded(nil))
    local id = found(1)
    local before = has(id)
    for _, name in ipairs({ "name", "tag", "color" }) do
        eq({ name, act(1, "edit", id, { [name] = NEW[name] }) }, { name, nil, "field_council" })
    end
    eq(has(id), before)
    eq({ act(1, "edit", id, { shape = "hex", logo = "wolf.png" }), gangOf(id).shape, gangOf(id).logo }, { true, "hex", "wolf.png" })
end)

test("the_council_never_pays_waits_or_asks_for_any_field", function()
    for _, field in ipairs({ "name", "tag", "color", "shape", "logo" }) do
        boot(PEOPLE(), fielded(each(PAID)))
        local id = found(1)
        world.account.money["gang:" .. id] = 500
        eq({ field, act(9, "o_edit", id, { [field] = NEW[field] }) }, { field, true })
        eq({ field, gangOf(id)[field], world.account.money["gang:" .. id], world.account.asked, GangWishes.till(gangOf(id), field), GangWishes.wanted(gangOf(id), field) }, { field, NEW[field], 500 })
        local again = { name = "Third Hawks", tag = "TRD", color = "5ca854", shape = "disc", logo = "bear.png" }
        eq({ field, act(9, "o_edit", id, { [field] = again[field] }), gangOf(id)[field], next(world.db.dues) }, { field, true, again[field] })
    end
    boot(PEOPLE(), fielded(each(PAID)))
    local id = found(1)
    eq({ act(9, "o_edit", id, NEW), has(id), world.account.asked }, { true, NEW })
end)

test("one_forbidden_field_refuses_all_of_a_save_and_nothing_is_paid", function()
    boot(PEOPLE(), fielded({ name = "council", tag = { by = "gang", price = 100 }, shape = { by = "gang", price = 50, from = "bank" }, color = "nobody" }))
    local id = found(1)
    local account = "gang:" .. id
    world.account.money[account], world.players[1].bank = 1000, 1000
    local before = has(id)
    eq({ act(1, "edit", id, { tag = "NHK", shape = "hex", name = "Night Hawks" }) }, { nil, "field_council" })
    eq({ act(1, "edit", id, { tag = "NHK", shape = "hex", color = "3f78c8" }) }, { nil, "field_nobody" })
    eq({ act(1, "edit", id, { tag = "NHK", name = gangOf(id).name }) }, { nil, "field_council" })
    eq({ act(1, "edit", id, { tag = "NHK", tier = "S" }) }, { nil, "field_council" })
    eq({ has(id), world.account.money[account], world.players[1].bank, world.account.asked, next(world.db.dues) }, { before, 1000, 1000 })
    eq({ act(1, "edit", id, { tag = "NHK", shape = "hex" }), world.account.money[account], world.players[1].bank }, { true, 900, 950 })
end)

test("a_field_for_nobody_is_locked_for_the_council_too_and_open_for_scripts", function()
    boot(PEOPLE(), fielded(each("nobody")))
    local id = found(1)
    for _, name in ipairs(GangFields.LIST) do
        eq({ name, act(1, "edit", id, { [name] = NEW[name] }) }, { name, nil, "field_nobody" })
        eq({ name, act(9, "o_edit", id, { [name] = NEW[name] }) }, { name, nil, "field_nobody" })
        eq({ name, act(10, "o_edit", id, { [name] = NEW[name], tier = "S" }) }, { name, nil, "field_nobody" })
    end
    eq({ act(9, "o_edit", id, { tier = "S" }), gangOf(id).tier }, { true, "S" })
    eq({ world.exported.edit(id, NEW), has(id) }, { true, NEW })
end)

test("several_paid_fields_are_one_payment_with_one_reference", function()
    boot(PEOPLE(), fielded({ name = { by = "gang", price = 100 }, tag = { by = "gang", price = 20 }, logo = { by = "gang", price = 3 } }))
    local id = found(1)
    local account = "gang:" .. id
    world.account.money[account] = 122
    eq({ act(1, "edit", id, { name = "Night Hawks", tag = "NHK", logo = "wolf.png" }) }, { nil, "no_money_gang" })
    world.account.money[account] = 1000
    eq({ act(1, "edit", id, { name = "Night Hawks", tag = "NHK", logo = "wolf.png" }) }, { true })
    local refs = 0
    for ref, amount in pairs(world.account.refs) do refs = refs + 1 eq({ ref:match("^fields:%d+:"), amount }, { ("fields:%d:"):format(id), 123 }) end
    eq({ refs, world.account.asked, world.account.money[account], world.account.note }, { 1, 1, 877, "Changed: Name, Tag, Logo" })
    eq(next(world.db.dues), nil)
end)

test("a_payment_the_server_did_not_get_to_is_taken_once_after_the_start", function()
    local rules = fielded({ name = { by = "gang", price = 100 }, tag = { by = "gang", price = 20 } })
    boot(PEOPLE(), rules)
    local id = found(1)
    local account = "gang:" .. id
    world.account.money[account] = 1000
    world.account.stuck = true
    act(1, "edit", id, { name = "Night Hawks", tag = "NHK" })
    local ref, due = next(world.db.dues)
    eq({ world.db.gangs[id].name, due.amount, due.fields, world.account.money[account] }, { "Night Hawks", 120, "name,tag", 1000 })

    boot(PEOPLE(), rules, world.db)
    world.account.money[account] = 1000
    run(5)
    eq({ gangOf(id).name, world.account.money[account], world.account.refs[ref], next(world.db.dues) }, { "Night Hawks", 880, 120 })
    local asked = world.account.asked
    run(20)
    eq({ world.account.money[account], world.account.asked }, { 880, asked })

    --@ The bank took it and the server stopped before it was written down as over
    local refs = world.account.refs
    world.db.dues[ref] = due
    boot(PEOPLE(), rules, world.db)
    world.account.money[account], world.account.refs = 880, refs
    run(5)
    eq({ world.account.money[account], next(world.db.dues) }, { 880 })
end)

test("a_payment_older_than_the_memory_of_the_bank_is_not_asked_for_again", function()
    boot(PEOPLE(), fielded({ name = { by = "gang", price = 100 } }))
    local id = found(1)
    world.db.dues.old = { ref = "old", gang = id, amount = 100, fields = "name", at = NOW - 21 * 86400 }
    boot(PEOPLE(), fielded({ name = { by = "gang", price = 100 } }), world.db)
    world.account.money["gang:" .. id] = 1000
    run(5)
    eq({ world.account.money["gang:" .. id], next(world.db.dues), #world.said }, { 1000, nil, 1 })
end)

test("a_change_that_is_not_paid_is_taken_back_with_its_states_and_the_money_of_the_player", function()
    boot(PEOPLE(), fielded({ name = { by = "gang", price = 100, days = 5 }, shape = { by = "gang", price = 40, from = "bank", days = 5 } }))
    local id = found(1)
    local account = "gang:" .. id
    world.account.money[account], world.players[1].bank = 1000, 1000
    local before = has(id)
    world.account.jam = "no_money"
    eq({ act(1, "edit", id, { name = "Night Hawks", shape = "hex" }) }, { nil, "no_money_gang" })
    eq({ has(id), world.db.gangs[id].name, world.db.gangs[id].shape, world.players[1].bank, next(world.db.dues) }, { before, before.name, before.shape, 1000 })
    eq({ GangWishes.tills(gangOf(id)), world.db.fields[id].name.changed }, {})
    world.account.jam, world.fieldJam = nil, true
    eq({ act(1, "edit", id, { name = "Night Hawks", shape = "hex" }) }, { nil, "failed" })
    eq({ has(id), world.players[1].bank, world.account.money[account] }, { before, 1000, 1000 })
    world.fieldJam = nil
    eq({ act(1, "edit", id, { name = "Night Hawks", shape = "hex" }), world.players[1].bank, world.account.money[account] }, { true, 960, 900 })
end)

test("a_change_that_could_not_be_taken_back_is_paid_once_in_the_end", function()
    local rules = fielded({ name = { by = "gang", price = 100 } }, function(config) config.EditHours = 0 end)
    boot(PEOPLE(), rules)
    local id = found(1)
    local account = "gang:" .. id
    world.account.money[account], world.account.jam = 1000, "no_money"
    local save, times, broken = Config.DatabaseSetFields, 0, true
    Config.DatabaseSetFields = function(...) times = times + 1 if broken and times > 1 then return false end return save(...) end
    eq({ act(1, "edit", id, { name = "Night Hawks" }) }, { nil, "no_money_gang" })
    eq({ gangOf(id).name, world.db.gangs[id].name, next(world.db.dues) ~= nil }, { "The Hawks", "Night Hawks", true })
    world.account.jam = nil
    eq({ act(1, "edit", id, { name = "Third Hawks" }), world.account.money[account] }, { nil, 1000 })
    broken = false
    eq({ act(1, "edit", id, { name = "Third Hawks" }), world.account.money[account], next(world.db.dues) }, { true, 900 })
    local money, refs = world.account.money, world.account.refs
    boot(PEOPLE(), rules, world.db)
    world.account.money, world.account.refs = money, refs
    run(10)
    eq({ gangOf(id).name, world.account.money[account] }, { "Third Hawks", 900 })
end)

test("a_change_that_could_not_be_taken_back_is_tried_again_by_itself", function()
    boot(PEOPLE(), fielded({ name = { by = "gang", price = 100 } }))
    local id = found(1)
    world.account.money["gang:" .. id], world.account.jam = 1000, "no_money"
    local save, times = Config.DatabaseSetFields, 0
    Config.DatabaseSetFields = function(...) times = times + 1 if times == 2 then return false end return save(...) end
    eq({ act(1, "edit", id, { name = "Night Hawks" }) }, { nil, "no_money_gang" })
    world.ms = world.ms + 11000
    run(5)
    eq({ times, world.db.gangs[id].name, next(world.db.dues) }, { 3, "The Hawks" })
end)

test("a_yes_costs_what_was_said_when_it_was_asked_for", function()
    local rules = fielded({ name = { by = "gang", price = 100, ask = true }, tag = { by = "gang", ask = true } }, function(config)
        config.EditHours = 0
        config.Defaults.tiers[1].fields = { name = { price = 900, from = "bank" }, tag = { price = 50 } }
    end)
    boot(PEOPLE(), rules)
    local id = found(1)
    local account, dear = "gang:" .. id, Config.Defaults.tiers[1].name
    eq(gangOf(id).tier == dear, false)
    world.account.money[account] = 1000
    eq({ act(1, "edit", id, { name = "Night Hawks", tag = "NHK" }), act(9, "o_edit", id, { tier = dear }) }, { true, true })
    local db = world.db
    boot(PEOPLE(), rules, db)
    world.account.money[account], world.players[1].bank = 1000, 5000
    eq({ act(9, "o_answer", id, "name", true, "Night Hawks"), act(9, "o_answer", id, "tag", true, "NHK") }, { true, true })
    eq({ gangOf(id).name, gangOf(id).tag, world.account.money[account], world.players[1].bank }, { "Night Hawks", "NHK", 900, 5000 })
end)

test("who_lost_the_right_does_not_pay_for_what_they_asked", function()
    boot(PEOPLE(), fielded({ name = { by = "gang", price = 100, from = "bank", ask = true } }))
    local id = found(1)
    world.players[1].bank = 1000
    eq({ act(1, "edit", id, { name = "Night Hawks" }) }, { true })
    local can = GangState.can
    GangState.can = function(gang, member, right) return right ~= "edit" and can(gang, member, right) end
    eq({ act(9, "o_answer", id, "name", true, "Night Hawks") }, { nil, "field_payer" })
    eq({ gangOf(id).name, world.players[1].bank }, { "The Hawks", 1000 })
    GangState.can = can
    eq({ act(9, "o_answer", id, "name", true, "Night Hawks"), world.players[1].bank }, { true, 900 })
end)

test("a_locale_without_the_new_texts_still_pays", function()
    boot(PEOPLE(), fielded({ name = { by = "gang", price = 100 }, shape = { by = "gang", price = 40, from = "bank" } }, function(config) config.Locale.field_note = nil end))
    local id = found(1)
    local account = "gang:" .. id
    world.account.money[account], world.players[1].bank = 1000, 1000
    eq({ act(1, "edit", id, { name = "Night Hawks", shape = "hex" }) }, { true })
    eq({ gangOf(id).name, world.account.money[account], world.players[1].bank, next(world.db.dues) }, { "Night Hawks", 900, 960 })
end)

test("who_left_before_the_money_came_back_gets_it_when_they_return", function()
    boot(PEOPLE(), fielded({ name = { by = "gang", price = 100 }, shape = { by = "gang", price = 40, from = "bank" } }))
    local id = found(1)
    world.account.money["gang:" .. id], world.players[1].bank = 1000, 1000
    local ask = Config.BankTake
    Config.BankTake = function() gone(1) return false, "no_money" end
    act(1, "edit", id, { name = "Night Hawks", shape = "hex" })
    Config.BankTake = ask
    eq({ gangOf(id).name, world.players[1].bank }, { "The Hawks", 960 })
    world.players[1].dropping = nil
    for _ = 1, 2 do
        for _, fn in ipairs(world.events["esx:playerLoaded"]) do CreateThread(function() fn(1) end) end
        run(3)
        eq(world.players[1].bank, 1000)
    end
end)

test("each_field_waits_its_own_days_and_the_hours_count_for_the_others", function()
    boot(PEOPLE(), fielded({ name = { by = "gang", days = 5 }, tag = { by = "gang", days = 1 }, color = "gang" }))
    local id = found(1)
    eq({ act(1, "edit", id, { name = "Night Hawks" }), act(1, "edit", id, { tag = "NHK" }), act(1, "edit", id, { color = "3f78c8" }) }, { true, true, true })
    eq(look(1, "own", id).own.gang.tills, { name = NOW + 5 * 86400, tag = NOW + 86400 })
    eq({ act(1, "edit", id, { shape = "hex" }) }, { nil, "edited_lately" })
    world.clock = NOW + 86400
    eq({ act(1, "edit", id, { tag = "HWK", name = "Hawks" }) }, { nil, "field_wait" })
    eq({ gangOf(id).tag, act(1, "edit", id, { tag = "HWK" }) }, { "NHK", true })
    os.time = real_time
end)

test("a_name_waits_for_the_council_and_others_see_it_with_the_yes", function()
    boot(PEOPLE(), fielded({ name = { by = "gang", price = 100, ask = true }, tag = "gang" }))
    local id = found(1)
    local account = "gang:" .. id
    world.account.money[account] = 1000
    eq({ act(1, "edit", id, { name = "Night Hawks", tag = "NHK" }) }, { true })
    eq({ gangOf(id).name, gangOf(id).tag, world.account.money[account] }, { "The Hawks", "NHK", 1000 })
    eq(look(9, "office", id).gang.asks, { name = { to = "Night Hawks", by = "Ann", at = NOW } })
    eq({ act(1, "edit", id, { name = "Night Hawks" }) }, { nil, "same" })
    eq({ act(9, "o_answer", id, "name", true, "Other") }, { nil, "ask_other" })
    eq({ act(2, "o_answer", id, "name", true, "Night Hawks") }, { nil, "no_council" })
    eq({ act(9, "o_answer", id, "tier", true, "S") }, { nil, "failed" })
    eq({ act(9, "o_answer", id, "name", true, "Night Hawks"), gangOf(id).name, world.account.money[account] }, { true, "Night Hawks", 900 })
    eq({ world.exported.findGang("NHK").name, act(9, "o_answer", id, "name", true, "Night Hawks") }, { "Night Hawks", nil, "ask_other" })
    act(1, "edit", id, { name = "Third Hawks" })
    eq({ act(9, "o_answer", id, "name", false, "Third Hawks"), gangOf(id).name, world.account.money[account] }, { true, "Night Hawks", 900 })
    act(1, "edit", id, { name = "Third Hawks" })
    eq({ act(1, "ask_back", id, "name"), look(9, "office", id).gang.asks }, { true })
    os.time = real_time
end)

test("a_name_somebody_else_took_meanwhile_is_not_allowed", function()
    boot(PEOPLE(), fielded({ name = { by = "gang", ask = true } }))
    local id = found(1)
    act(1, "edit", id, { name = "Night Hawks" })
    eq(type(world.exported.create({ type = "gang", tier = "A", name = "Night Hawks", tag = "OTH" }, 2)), "number")
    eq({ act(9, "o_answer", id, "name", true, "Night Hawks") }, { nil, "name_taken" })
    eq({ act(9, "o_answer", id, "name", false, "Night Hawks") }, { true })
end)

test("the_council_is_not_asked_without_end", function()
    boot(PEOPLE(), fielded({ name = { by = "gang", ask = true } }, function(config) config.Logo.hourly = 2 end))
    local id = found(1)
    eq({ act(1, "edit", id, { name = "Hawks A" }), act(1, "edit", id, { name = "Hawks B" }) }, { true, true })
    eq({ act(1, "edit", id, { name = "Hawks C" }) }, { nil, "ask_often" })
    world.ms = world.ms + 3600001
    eq({ act(1, "edit", id, { name = "Hawks C" }) }, { true })
end)

test("a_type_and_a_tier_have_their_own_fields", function()
    boot(PEOPLE(), fielded({ name = "council" }, function(config)
        for _, entry in ipairs(config.Types) do
            if entry.name == "family" then entry.def.fields = { name = "gang" } end
        end
        config.Defaults.tiers[5].fields = { shape = "nobody" }
    end))
    local id = found(1)
    local other = world.exported.create({ type = "family", name = "Rossi", tag = "ROS" }, 2)
    eq({ act(1, "edit", id, { name = "Night Hawks" }) }, { nil, "field_council" })
    eq({ act(2, "edit", other, { name = "Bianchi" }) }, { true })
    eq({ world.exported.setTier(id, "F"), act(1, "edit", id, { shape = "hex" }) }, { true, nil, "field_nobody" })
end)

test("a_gang_is_founded_with_what_its_leader_may_choose", function()
    local function open(fields)
        boot(PEOPLE(), fielded(fields, function(config) config.Features.create = true config.Create.price = 0 end))
    end
    open({ name = "nobody", tag = "council", color = "council", shape = { by = "gang", price = 5 } })
    local plan = { type = "gang", name = "Mine", tag = "MIN" }
    local function with(more) local out = copy(plan) for k, v in pairs(more) do out[k] = v end return out end
    eq({ act(1, "create", with({ color = "3f78c8" })) }, { nil, "field_council" })
    eq({ act(1, "create", with({ shape = "hex" })) }, { nil, "field_later" })
    local id = act(1, "create", plan)
    eq({ gangOf(id).name, gangOf(id).tag, "#" .. gangOf(id).color == Config.Colors[1]:lower() or gangOf(id).color == GangText.color(Config.Colors[1]), gangOf(id).shape }, { "Mine", "MIN", true, Config.Shapes[1] })
    open({ color = "gang" })
    id = act(1, "create", with({ color = "3f78c8", shape = "hex", logo = "wolf.png" }))
    eq({ gangOf(id).color, gangOf(id).shape, gangOf(id).logo }, { "3f78c8", "hex", "wolf.png" })
    open({ color = "nobody" })
    eq({ act(9, "o_create", with({ color = "3f78c8" }), 2) }, { nil, "field_nobody" })
    eq(type(world.exported.create(with({ color = "3f78c8" }), 2)), "number")
end)

test("a_ticket_for_a_logo_follows_the_field", function()
    local function open(rule, more)
        boot(PEOPLE(), function(config)
            config.Features.logo, config.Features.logoUpload = true, true
            config.Fields = { logo = rule }
            if more then more(config) end
        end)
        return found(1)
    end
    local id = open("council")
    eq({ { upload(1, id) }, upload(9, id, nil, nil, true) ~= nil }, { { nil, "field_council" }, true })
    id = open("nobody")
    eq({ { upload(1, id) }, { upload(9, id, nil, nil, true) } }, { { nil, "field_nobody" }, { nil, "field_nobody" } })
    id = open({ by = "gang", price = 100 })
    eq({ { upload(1, id) }, upload(9, id, nil, nil, true) ~= nil }, { { nil, "no_bank" }, true })
    id = open("gang", function(config) config.Council.jobs = { council = { [3] = { "see", "edit_color" } } } end)
    eq({ upload(9, id, nil, nil, true) }, { nil, "no_right" })
end)

test("a_grade_of_the_council_with_single_fields_changes_only_those", function()
    boot(PEOPLE(), fielded(nil, function(config) config.Council.jobs = { council = { [3] = { "see", "edit_color", "edit_logo" } } } end))
    local id = found(1)
    eq({ act(9, "o_edit", id, { color = "3f78c8", logo = "wolf.png" }), gangOf(id).color, gangOf(id).logo }, { true, "3f78c8", "wolf.png" })
    for _, given in ipairs({ { name = "Night Hawks" }, { color = "5ca854", tag = "NHK" }, { color = "5ca854", tier = "S" }, { most = 5 }, { marks = {} }, { color = "5ca854", odd = 1 } }) do
        eq({ act(9, "o_edit", id, given) }, { nil, "no_right" })
    end
    eq({ gangOf(id).color, gangOf(id).tier, act(9, "o_answer", id, "name", true, "x") }, { "3f78c8", "A", nil, "no_right" })
end)

test("the_right_logo_still_answers_logos_and_ask_answers_all", function()
    local function open(rights)
        boot(PEOPLE(), fielded({ name = { by = "gang", ask = true }, logo = { by = "gang", ask = true } }, function(config) config.Council.jobs = { council = { [3] = rights } } end))
        local id = found(1)
        act(1, "edit", id, { name = "Night Hawks", logo = "wolf.png" })
        return id
    end
    local id = open({ "see", "logo" })
    eq({ act(9, "o_answer", id, "name", true, "Night Hawks") }, { nil, "no_right" })
    eq({ act(9, "o_answer", id, "logo", true, "wolf.png"), gangOf(id).logo }, { true, "wolf.png" })
    id = open({ "see", "ask" })
    eq({ act(9, "o_answer", id, "name", true, "Night Hawks"), act(9, "o_answer", id, "logo", true, "wolf.png") }, { true, true })
end)

test("a_switch_of_the_config_that_went_off_lets_what_waited_rest", function()
    boot(PEOPLE(), fielded({ name = { by = "gang", ask = true } }))
    local id = found(1)
    act(1, "edit", id, { name = "Night Hawks" })
    boot(PEOPLE(), fielded({ name = "council" }), world.db)
    eq({ look(9, "office", id).gang.asks, act(9, "o_answer", id, "name", true, "Night Hawks") }, { nil, nil, "ask_other" })
    eq({ world.said, gangOf(id).name }, { {}, "The Hawks" })
end)

test("every_query_gets_as_many_values_as_it_asks_for", function()
    local wrong, asked = {}, 0
    local function check(query, values)
        asked = asked + 1
        local _, marks = query:gsub("%?", "")
        local count = 0
        for _ in pairs(values or {}) do count = count + 1 end
        if marks ~= count or marks ~= #(values or {}) or query:find("%$") then wrong[#wrong + 1] = query:sub(1, 60) end
        return 1
    end
    local function method(answer)
        local call = function(query, values) check(query, values) return answer end
        return setmetatable({ await = call }, { __call = function(_, ...) return call(...) end })
    end
    MySQL = { ready = function() end, query = method({}), insert = method(1), update = method(1), single = method(nil), scalar = method(1), transaction = { await = function(list)
        for _, q in ipairs(list) do check(q.query, q.values) end
        return true
    end } }
    Config = {}
    load_module("raven_gangsystem/config/config.database.lua")
    local m = { id = 1, identifier = "a", gang = 1, name = "Ann", rankName = "member", joined = 1, seen = 1 }
    Config.DatabaseCreate()
    Config.DatabaseSlots(true)
    Config.DatabaseLoad(1)
    Config.DatabaseAddGang({ type = "a", name = "b", tag = "c", tier = "d", color = "e", shape = "f", created = 1 })
    Config.DatabaseUndoGang(1)
    Config.DatabaseSetGang(1, { { "notice", nil }, { "name", "x" }, { "marks", nil } })
    Config.DatabaseAddMember(m, "")
    Config.DatabaseSetMember(1, "member", false)
    Config.DatabaseSetLeader(1, "deputy", 2, "leader")
    Config.DatabaseSetLeader(nil, nil, 2, "leader")
    Config.DatabaseMemberName(1, "Ann")
    Config.DatabaseSeen({ 1, 2 }, 1)
    Config.DatabaseTakeMember(m, { at = 1, why = 1 })
    Config.DatabaseDisband(1, 1, "[]", 3)
    Config.DatabaseRestore(1, 1, { { m, "" } })
    Config.DatabaseRemoveGang(1)
    Config.DatabaseClearWait("a", 1)
    Config.DatabaseWrite({ gang = 1, at = 1, what = 1 })
    Config.DatabaseHistory(1, { 1 }, 5, 20)
    Config.DatabaseHistory(nil, { 1 }, nil, 20)
    Config.DatabasePast("a", 20)
    Config.DatabaseWorkers({ "council" }, 10)
    Config.DatabaseLastDone({ "a" })
    Config.DatabaseName("a")
    Config.DatabaseLoadTook(20261225)
    Config.DatabaseTook(1, "a", 20261225, { items = 1, weapons = 0, accounts = 0 })
    Config.DatabaseDropTook(1)
    Config.DatabaseCleanTook(20261225)
    Config.DatabaseLoadStore()
    Config.DatabaseLoadClaims(1)
    Config.DatabaseStore(1, { { 0, "", 5 }, { 1, "bread", false } }, { round = 1, slot = "", identifier = "a", gang = 1, type = "gang", name = "Ann", at = 1, till = 0 })
    Config.DatabaseStore(1, {}, nil, { ref = "a", tickets = 5, at = 1 })
    Config.DatabaseStore(1, {}, nil, { ref = "a", back = 1 })
    Config.DatabasePaid("a")
    Config.DatabaseCleanPaid(1)
    Config.DatabaseLoadPeople()
    Config.DatabaseAddPerson("a", "Ann")
    Config.DatabasePersonName(1, "Ann")
    Config.DatabaseLoadRanks(JANUARY)
    Config.DatabaseOpenMonths(JANUARY)
    Config.DatabaseMonths(24)
    Config.DatabaseRankSums(JANUARY)
    Config.DatabaseRankMonth("gang", JANUARY)
    local line = { type = "gang", holder = 1, at = 1, month = JANUARY, what = 1, points = 5, who = 0 }
    Config.DatabaseRank(line, { { JANUARY, "zone", 5 }, { 0, "", 5 } })
    for _, holder in ipairs({ 0, 1 }) do
        line.holder, line.group = holder, nil
        Config.DatabaseRankReset(line)
        line.group = "zone"
        Config.DatabaseRankReset(line)
    end
    Config.DatabaseRanked("gang", 1, "a")
    Config.DatabaseRankLog("gang", nil, 20)
    Config.DatabaseCleanRankLog(1, 10)
    Config.DatabaseSetPrizes(line, "[]")
    Config.DatabaseSetPrizes(line, nil)
    Config.DatabaseLoadPrizes()
    Config.DatabaseCloseMonth(JANUARY, 1, { { "gang", 1, 1 } }, { { type = "gang", holder = 1, kind = 1, name = "bread", count = 1, at = 1 } })
    Config.DatabaseLoadRewards(1)
    Config.DatabaseRewards("gang", 5, 20)
    Config.DatabaseGiven("gang", 1, 1)
    Config.DatabaseTakeReward(1, 1, "a", "Ann")
    Config.DatabaseLeaveReward(1)
    Config.DatabaseDropStore(1)
    Config.DatabaseCleanClaims(1)
    Config.DatabaseCleanHistory(true, 1, 10)
    Config.DatabaseLoadStories()
    Config.DatabaseStories({ 1, 2 })
    Config.DatabaseAddStory({ a = 1, b = 2, state = 1, name = "n", fights = 9, count = "", place = "", stake = 0, from = 1, till = 2, created = 1 })
    Config.DatabaseSetStory(1, { need = false, state = 4, at = 1, paused = false })
    Config.DatabaseScore(1, { at = 1, sa = 1, sb = 0 }, { sa = 1, sb = 0 })
    Config.DatabaseScored(1, "x")
    Config.DatabasePoints(1, 30)
    Config.DatabaseLoadCars()
    Config.DatabaseAddCar({ plate = "A", gang = 1, given = true })
    Config.DatabaseSetCar("A", nil, nil, true)
    Config.DatabaseDropCar("A", 1)
    Config.DatabaseDropCars(1)
    Config.DatabaseRide({ gang = 1, plate = "A", at = 1, what = 1 })
    Config.DatabaseRides(1, "A", nil, 20)
    Config.DatabaseCleanRides(1, 10)
    Config.DatabaseLoadFields()
    Config.DatabaseSetFields(1, {}, { logo = { changed = 1 } })
    Config.DatabaseSetFields(1, { { "name", "x" }, { "logo", nil } }, { name = { wanted = "Hawks", asked = 1, by = "a", name = "Ann" }, logo = {} }, { ref = "a", gang = 1, amount = 5, fields = "name", at = 1 }, "b")
    Config.DatabaseLoadDues()
    Config.DatabaseDropDue("a")
    Config.DatabaseAddLogoFile("k3f0x9a2m7qd", 1, 1)
    Config.DatabaseLooseLogos(500)
    Config.DatabaseDropLogoFile("k3f0x9a2m7qd")
    Config.DatabaseRemoveGang(1)
    Config.DatabaseCards("a")
    Config.DatabaseSetCard("a", "b", 1)
    Config.DatabaseSetCard("a", "b", 0)
    eq({ wrong, asked > 30 }, { {}, true })
    os.time = real_time
end)
