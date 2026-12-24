GangCars = {}

--@ Vehicles members use together. The garage keeps them and says what happens to them, here is who may take which one, which one is
--@ locked to the gang, and their history. Changes return a value, or nil and the key of a text or the text of the garage

local Cars = GangCars
local State, Views, Kinds, Car = GangState, GangViews, GangKinds, GangCar
local book = State.book
local TEXT <const> = 80

--@ { [gang id] = { [plate] = { gang, plate, given, by, least, people = { [identifier] = true }, locked } } }
local known = {}

local function may(actor)
    return actor.may and actor.may() or nil
end

local function alive(gang)
    return book.gangs[gang.id] ~= gang and "no_gang" or nil
end

--@ The switch, for a gang that can be disbanded by now
local function on(feature, gang)
    return State.on("cars", gang) and State.on(feature, gang)
end

--@ The switch is on and the garage answers
function Cars.on(gang)
    return State.on("cars", gang) and Config.GarageOn()
end

function Cars.room(gang)
    return Car.room(Kinds.tier(State.kind(gang), gang.tier), Config.Garage.most)
end

local function ruleOf(gang, plate)
    return known[gang.id] and known[gang.id][plate]
end

--@ With the switch off nothing is locked. It is again when the switch is back
local function locked(gang, plate)
    local entry = ruleOf(gang, plate)
    return entry ~= nil and entry.locked and on("carLock", gang)
end

local function clip(text)
    if type(text) ~= "string" or text == "" then
        return nil
    end
    local cut = utf8.len(text) and utf8.offset(text, TEXT + 1)
    return cut and text:sub(1, cut - 1) or utf8.len(text) and text or nil
end

--@ How the history of the gang names a vehicle
local function label(plate, name)
    return clip(name) and ("%s (%s)"):format(clip(name), plate) or plate
end

local function ride(gang, plate, what, info)
    if on("carHistory", gang) then
        Config.DatabaseRide({
            gang = gang.id, plate = plate, at = os.time(), what = Car.id(what), by = clip(info.by), who = clip(info.who), place = clip(info.place),
            fuel = info.fuel, engine = info.engine, body = info.body,
        })
    end
end

---@return table[]|nil list nil when the garage does not run or does not know every vehicle yet
local function listOf(gang)
    local list = Config.GarageOn() and Config.GarageList(gang.id) or nil
    for _, car in ipairs(list or {}) do
        --@ Put in while this resource did not run
        if not ruleOf(gang, car.plate) then
            local entry = { gang = gang.id, plate = car.plate, given = car.given == true, by = clip(car.by), locked = false }
            known[gang.id] = known[gang.id] or {}
            known[gang.id][car.plate] = entry
            Config.DatabaseAddCar(entry)
        end
    end
    return list
end

function Cars.load()
    for _, row in ipairs(Config.DatabaseLoadCars()) do
        local people = {}
        for _, identifier in ipairs(State.decode(row.people) or {}) do
            people[identifier] = true
        end
        known[row.gang] = known[row.gang] or {}
        known[row.gang][row.plate] = {
            gang = row.gang, plate = row.plate, given = tonumber(row.given) == 1, by = row.by_name, least = row.least, people = next(people) and people or nil,
            locked = tonumber(row.locked) == 1,
        }
    end
end

---@param change table Fields of the entry, false empties one
local function save(entry, change)
    local after = {}
    for key, value in pairs(entry) do
        after[key] = value
    end
    for key, value in pairs(change) do
        after[key] = value or nil
    end
    local people = {}
    for identifier in pairs(after.people or {}) do
        people[#people + 1] = identifier
    end
    table.sort(people)
    if not Config.DatabaseSetCar(entry.plate, after.least, #people > 0 and json.encode(people) or nil, after.locked == true) then
        return false
    end
    entry.least, entry.people, entry.locked = after.least, after.people, after.locked
    return true
end

--@ What the garage tells. It runs in the middle of its own work, so nothing here waits for a turn
local function heard(what, gangId, info)
    local gang = book.gangs[gangId] or State.gone[gangId]
    local plate = info.plate
    if type(plate) ~= "string" then
        return
    end
    local entry = known[gangId] and known[gangId][plate]
    if what == "put" then
        entry = { gang = gangId, plate = plate, given = info.given == true, by = clip(info.by), locked = false }
        known[gangId] = known[gangId] or {}
        known[gangId][plate] = entry
        Config.DatabaseAddCar(entry)
    elseif what == "back" or what == "gone" then
        if known[gangId] then
            known[gangId][plate] = nil
        end
        Config.DatabaseDropCar(plate, gangId)
    end
    if not gang then
        return
    end
    local actor = { identifier = info.identifier, name = info.by }
    local name = label(plate, info.name)
    local ridden = { by = info.by, place = info.place or info.reason, fuel = info.fuel, engine = info.engine, body = info.body }
    if what == "put" then
        ride(gang, plate, info.given and "given" or "lent", ridden)
        State.write(info.given and "car_given" or "car_lent", gang, actor, { target = info.by, after = name, title = "Gang vehicle", log = "car" })
    elseif what == "back" then
        --@ A lent one is with who lent it again, a given one with who took it
        ridden.who = not info.given and entry and entry.by or info.by
        ride(gang, plate, "back", ridden)
        actor.identifier = nil
        State.write("car_back", gang, actor, { target = ridden.who, after = name, title = "Gang vehicle", log = "car" })
    elseif what == "gone" then
        State.write("car_gone", gang, {}, { after = name, title = "Gang vehicle", log = "car" })
    elseif Car.id(what) then
        ride(gang, plate, what, ridden)
    end
    Views.cars(gangId)
end

function Cars.start()
    Config.GarageWatch(function(...)
        if State.ready then
            heard(...)
        end
    end)
end

--@ Gangs of a character that have vehicles, for the garage
---@return table[]|nil gangs nil until every gang was read, so nobody loses a vehicle to a slow start
function Cars.gangsOf(identifier)
    if not State.ready then
        return nil
    end
    local out = {}
    for _, member in ipairs(book:of(identifier)) do
        local gang = book.gangs[member.gang]
        if State.on("cars", gang) then
            out[#out + 1] = { id = gang.id, name = gang.name, tag = gang.tag, type = gang.type }
        end
    end
    return out
end

---@return string|nil why
function Cars.barred(gangId, identifier, plate)
    local gang = State.ready and book.gangs[gangId or 0]
    local member = gang and book:memberIn(identifier, gangId)
    if not member or not State.on("cars", gang) then
        return "no_gang"
    end
    if not State.can(gang, member, "car_take") then
        return "no_right"
    end
    if on("carRules", gang) and not Car.may(State.kind(gang), ruleOf(gang, plate), member) then
        return "car_not_you"
    end
end

--@ What the window shows. No identifier goes to a player
---@param viewer string identifier
---@return table[]|nil rows, string|nil why
function Cars.rows(gang, viewer)
    local list = listOf(gang)
    if not list then
        return nil, "no_garage"
    end
    local kind, out = State.kind(gang), {}
    local rules = on("carRules", gang)
    for i, car in ipairs(list) do
        local rule = ruleOf(gang, car.plate) or {}
        local people
        if rules and rule.least then
            people = {}
            for identifier in pairs(rule.people or {}) do
                local member = book:memberIn(identifier, gang.id)
                people[#people + 1] = member and member.id or nil
            end
            table.sort(people)
        end
        out[i] = {
            plate = car.plate, model = car.model, name = car.name, type = car.type, state = car.state, place = car.garageLabel, fuel = car.fuel, engine = car.engine,
            body = car.body, expires = car.expires, given = car.given or nil, by = car.by, with = car.holderName, since = car.holderAt, last = car.holderLast,
            mine = car.owner == viewer or nil, locked = locked(gang, car.plate) or nil,
            least = rules and rule.least and (kind.rankOf[rule.least] or 1) or nil, people = people,
        }
    end
    return out
end

--@ How many locked ones hold up a gang that is gone
function Cars.waiting(gang)
    local count = 0
    for plate in pairs(known[gang.id] or {}) do
        count = count + (locked(gang, plate) and 1 or 0)
    end
    return count
end

local function find(gang, plate)
    for _, car in ipairs(listOf(gang) or {}) do
        if car.plate == plate then
            return car
        end
    end
end

---@param give boolean It belongs to the gang then
function Cars.put(actor, gang, plate, give)
    return State.change(function()
        local no = alive(gang) or may(actor)
        if no then
            return no
        end
        if not on(give and "carGive" or "carLend", gang) then
            return "cannot"
        end
        local count = Config.GarageCount(gang.id)
        return not count and "no_garage" or count >= Cars.room(gang) and "cars_full" or nil
    end, function()
        return RavenHooks.allow("WillPutCar", State.info(gang), plate, give, State.actor(actor))
    end, function()
        local done, why = Config.GaragePut(plate, gang.id, actor.identifier, give, actor.name)
        return done or nil, why or "failed"
    end)
end

--@ A lent one goes to its owner, a given one to who takes it out
function Cars.back(actor, gang, plate)
    return State.change(function()
        local no = alive(gang) or may(actor)
        if no then
            return no
        end
        local car = find(gang, plate)
        if not car then
            return "no_car"
        end
        --@ Who lent it needs no right. The vehicle is still theirs
        local member = book:memberIn(actor.identifier, gang.id)
        if car.owner ~= actor.identifier and not (member and State.can(gang, member, "car_remove")) then
            return "no_right"
        end
        return locked(gang, plate) and "car_locked" or nil
    end, nil, function()
        local done, why = Config.GarageBack(plate, gang.id, actor.identifier, { name = actor.name, reason = "taken" })
        return done or nil, why or "failed"
    end)
end

--@ Who may take it: everybody with the right, or from a rank up and some members beside them
function Cars.rules(actor, gang, plate, given)
    local rule
    return State.change(function()
        local no = alive(gang) or may(actor)
        if no then
            return no
        end
        if not on("carRules", gang) then
            return "cannot"
        end
        if type(plate) ~= "string" or not ruleOf(gang, plate) then
            return "no_car"
        end
        rule, no = Car.read(State.kind(gang), given, gang.members)
        return no
    end, nil, function()
        if not save(ruleOf(gang, plate), { least = rule.least or false, people = rule.people or false }) then
            return nil, "failed"
        end
        ride(gang, plate, "rules", { by = actor.name })
        State.write("car_rules", gang, actor, { after = plate, title = "Gang vehicle", log = "car" })
        Views.cars(gang.id)
        return true
    end)
end

--@ A locked one stays in the gang, whoever leads it. Only an admin or a script unlocks it, also for a gang that is gone
---@param to boolean
function Cars.lock(actor, gang, plate, to)
    return State.change(function()
        local no = book.gangs[gang.id] ~= gang and State.gone[gang.id] ~= gang and "no_gang" or may(actor)
        if no then
            return no
        end
        local entry = type(plate) == "string" and ruleOf(gang, plate)
        if not entry then
            return "no_car"
        end
        if not on("carLock", gang) then
            return "cannot"
        end
        --@ Otherwise a leader could keep the vehicle of somebody else
        if to and not entry.given then
            return "car_lent"
        end
        return entry.locked == to and "same" or nil
    end, nil, function()
        if not save(ruleOf(gang, plate), { locked = to }) then
            return nil, "failed"
        end
        ride(gang, plate, to and "lock" or "unlock", { by = actor.name })
        State.write(to and "car_lock" or "car_unlock", gang, actor, { after = plate, title = "Gang vehicle", log = "car" })
        Views.cars(gang.id)
        if State.gone[gang.id] == gang then
            GangClock.plan()
        end
        return true
    end)
end

--@ One page of the history of a vehicle
---@return table page more is the id to go on from, or false
function Cars.history(gang, plate, before)
    local size = Config.Garage.page
    local rows, out = Config.DatabaseRides(gang.id, plate, before, size + 1), {}
    for i = 1, math.min(size, #rows) do
        local row = rows[i]
        out[i] = { id = row.id, at = row.at, what = row.what, by = row.by_name, who = row.who, place = row.place, fuel = row.fuel, engine = row.engine, body = row.body }
    end
    return { rows = out, more = #rows > size and rows[size].id }
end

--@ Why the leader can not disband now
function Cars.outside(gang)
    if not known[gang.id] or not next(known[gang.id]) or not Cars.on(gang) then
        return nil
    end
    for _, car in ipairs(Config.GarageList(gang.id) or {}) do
        if car.state == "out" then
            return "car_outside"
        end
    end
end

--@ Somebody who comes back later is not chosen any more
function Cars.left(gang, identifier)
    --@ Collected first: while the database answers, other vehicles can come and go
    local chosen = {}
    for _, entry in pairs(known[gang.id] or {}) do
        if entry.people and entry.people[identifier] then
            chosen[#chosen + 1] = entry
        end
    end
    for _, entry in ipairs(chosen) do
        local people = {}
        for one in pairs(entry.people) do
            people[one] = one ~= identifier or nil
        end
        save(entry, { people = next(people) and people or false })
    end
end

--@ The new tier has no vehicles: lent ones go home, given ones wait until it has again
function Cars.settle(gang)
    if State.on("cars", gang) or not known[gang.id] then
        return
    end
    CreateThread(function()
        for _, car in ipairs(Config.GarageList(gang.id) or {}) do
            if not car.given then
                Config.GarageBack(car.plate, gang.id, nil, { reason = "off", patient = true })
            end
        end
    end)
end

--@ The gang can not be brought back any more: its vehicles go where Config.Garage.gone says
---@return boolean done false when something is left, such as a locked one
function Cars.clear(gang)
    local cars = listOf(gang)
    if not cars then
        return next(known[gang.id] or {}) == nil or Config.GarageMissing()
    end
    local heir = (State.decode(gang.roster) or {})[1]
    local done = true
    for _, car in ipairs(cars) do
        local opts = { reason = "disbanded", patient = true, force = true }
        if locked(gang, car.plate) then
            done = false
        elseif not car.given then
            done = Config.GarageBack(car.plate, gang.id, nil, opts) == true and done
        elseif Config.Garage.gone == "delete" then
            done = Config.GarageDelete(car.plate) and done
        elseif heir then
            opts.name = heir.name
            done = Config.GarageBack(car.plate, gang.id, heir.identifier, opts) == true and done
        else
            Console.warning("cars", "%s (%s) is gone and nobody is known who gets %s", gang.name, gang.tag, car.plate)
            done = false
        end
    end
    return done
end

--@ After the gang is gone for good
function Cars.drop(gang)
    if known[gang.id] then
        known[gang.id] = nil
        Config.DatabaseDropCars(gang.id)
    end
end

return Cars
