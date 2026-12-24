--@ Vehicles a group uses together. Who took one out last holds it: only they lock it and open its trunk, until it is parked again,
--@ somebody else takes it out or they leave the group

Groups = {}

local Rules, busy = GroupRules, Vehicles.busy
local cfg = Config.Groups or {}
local HOLD <const> = { "holder", "holderName", "holderAt", "holderLast" }

--@ [plate] = { group, owner, holder } of every vehicle of a group, also of the ones nobody has loaded
local index = {}
local byGroup = {}
local started = false
--@ [group] = { [identifier] = true }, who looks at it. The last one who leaves the server takes the rows out of memory
local lookers = {}
local onChange

local function log(title, message, actor, plate, target)
    Config.FrameworkLog(title, message, actor, plate, target)
end

--@ After every change of the group, owner or holder of a vehicle
function Groups.mark(row, plate)
    plate = plate or row.plate
    local before = index[plate]
    if before and byGroup[before.group] then
        byGroup[before.group][plate] = nil
        if not next(byGroup[before.group]) then
            byGroup[before.group] = nil
        end
    end
    index[plate] = nil
    if row and row.group then
        index[plate] = { group = row.group, owner = row.owner, holder = row.holder }
        byGroup[row.group] = byGroup[row.group] or {}
        byGroup[row.group][plate] = true
    end
end

function Groups.of(plate)
    return index[plate] and index[plate].group or nil
end

function Groups.count(group)
    local count = 0
    for _ in pairs(byGroup[group] or {}) do
        count = count + 1
    end
    return count
end

---@return table[]|nil groups nil while nobody can say it
function Groups.list(identifier)
    if not Vehicles.groups then
        return {}
    end
    local list = RavenHooks.ask("GroupsOf", nil, identifier)
    return type(list) == "table" and list or nil
end

--@ Whether a player gets into a garage, pound or store point
function Groups.opens(identifier, def)
    return def.groups == nil or Rules.opens(def.groups, Groups.list(identifier) or {})
end

local function memberIn(identifier, group)
    local list = Groups.list(identifier)
    if not list then
        return nil
    end
    for _, one in ipairs(list) do
        if one.id == group then
            return one
        end
    end
    return false
end

function Groups.rows(group, identifier)
    if identifier then
        lookers[group] = lookers[group] or {}
        lookers[group][identifier] = true
    end
    return Vehicles.loadGroup(group)
end

--@ The vehicle a player means, their own or one of a group they are in
---@return table|nil row, string|nil role "owner", "renter" or "group"
---@return string|nil why a key of config.locale.lua
function Groups.find(identifier, plate)
    local entry = index[plate]
    if not entry then
        return Vehicles.mine(identifier, plate)
    end
    local group = memberIn(identifier, entry.group)
    if not group then
        return nil, nil, group == nil and "group_away" or entry.owner == identifier and "in_group" or "not_owner"
    end
    local row = Groups.rows(entry.group, identifier)[plate]
    return row, row and "group" or nil, "not_owner"
end

--@ Who lent it can take it back any time, so they can take it out as well
---@return boolean may, string|nil why
function Groups.may(identifier, row)
    if row.owner == identifier then
        return true
    end
    return RavenHooks.allow("MayTake", identifier, row.group, row.plate)
end

--@ The holder is here and the vehicle stands somewhere: nobody takes it away from them through the pound
function Groups.heldByOther(row, identifier)
    return not cfg.fetchHeld and row.group ~= nil and row.holder ~= nil and row.holder ~= identifier
        and Config.FrameworkPlayerByIdentifier(row.holder) ~= nil and Vehicles.entity(row.plate) ~= nil
end

local function trunkEmpty(plate)
    if GetResourceState("raven_trunk") ~= "started" then
        return true
    end
    local ok, empty = pcall(function()
        return exports.raven_trunk:isEmpty(plate)
    end)
    return ok and empty == true
end

function Groups.trunkBlocks(row)
    return row.group ~= nil and cfg.emptyStore == true and not trunkEmpty(row.plate)
end

local function health(value)
    return GarageRules.percent(value, 1000)
end

--@ Tells other resources, and everybody of the group who has the garage window open
local function told(what, row, group, info)
    info = info or {}
    info.plate, info.vid, info.group, info.model, info.name, info.garage = row.plate, row.vid, group, row.props.model, row.name, row.parking
    info.fuel, info.engine, info.body = GarageRules.percent(row.props.fuelLevel, 100), health(row.props.engineHealth), health(row.props.bodyHealth)
    TriggerEvent("raven_garage:group", what, info)
    if onChange then
        onChange(group)
    end
end

function Groups.watch(fn)
    onChange = fn
end

--@ Sets who holds the vehicle, before it is saved. nil: nobody
---@return string[] fields what has to be saved, fun() undo
function Groups.hold(row, player, fields)
    local before = {}
    for _, key in ipairs(HOLD) do
        before[key] = row[key] or false
        fields[#fields + 1] = key
    end
    if row.holder and not (player and player.identifier == row.holder) then
        row.holderLast = row.holderName
    end
    row.holder, row.holderName, row.holderAt = player and player.identifier or nil, player and player.name() or nil, player and os.time() or nil
    return fields, function()
        for key, value in pairs(before) do
            row[key] = value or nil
        end
    end
end

--@ Somebody who is gone still has something of the group, because the vehicle was busy or the database away
local late = {}
local function again(group, identifier)
    local key = group .. " " .. identifier
    if late[key] then
        return
    end
    late[key] = true
    Console.each("error", "groups", "a vehicle of somebody who left %s could not be taken from them, trying again", group)
    CreateThread(function()
        Wait(30000)
        late[key] = nil
        if memberIn(identifier, group) == false then
            Groups.left(group, identifier)
        end
    end)
end

--@ After it was saved. The trunk closes for everybody who had it open
---@param what string "out", "in" or "pound"
function Groups.held(row, what, info)
    Groups.mark(row)
    Vehicles.forget(row.plate)
    told(what, row, row.group, info)
    --@ They left the group while the vehicle was coming out, so nobody took the right from them yet
    if row.holder and memberIn(row.holder, row.group) == false and not Groups.drop(row) then
        again(row.group, row.holder)
    end
end

--@ Nobody holds it any more, it did not come back into a garage. Only while the vehicle is busy
---@param what string|nil "pound" when that is why
---@return boolean done
function Groups.drop(row, what, info)
    if not row.group then
        return true
    end
    if row.holder then
        local fields, undo = Groups.hold(row, nil, {})
        if not Vehicles.save(row, fields) then
            undo()
            return false
        end
    end
    Groups.held(row, what or "drop", info)
    return true
end

--@ One thing at a time with a vehicle. Waits a moment when somebody else is at it
---@param patient boolean|nil
---@return any result, any why
local function alone(plate, patient, run)
    plate = Vehicles.plate(plate)
    if not plate then
        return false, "not_owner"
    end
    for _ = 1, patient and 100 or 0 do
        if not busy[plate] then
            break
        end
        Wait(100)
    end
    if busy[plate] then
        return false, "group_busy"
    end
    busy[plate] = true
    local ok, result, why = pcall(function()
        local row = Vehicles.find(plate)
        if not row then
            return false, "not_owner"
        end
        return run(row)
    end)
    busy[plate] = nil
    if not ok then
        Console.error("groups", "working on %s failed: %s", plate, tostring(result))
        return false, "group_busy"
    end
    return result, why
end

--@ The owner and group of a vehicle, saved in one go
local function move(row, group, owner, by)
    History.ensure(row)
    local before, was = row.owner, row.group
    if not Config.DatabaseSetGroup(row.dbPlate or row.plate, before, was, owner, group, by) then
        return false
    end
    --@ Its owner may have joined while it was saved, and then holds another copy of the row
    local live = Vehicles.cached(row.plate) or row
    for _, one in ipairs(live ~= row and { row, live } or { row }) do
        if one.group then
            Vehicles.setGroup(one, nil)
        end
        if owner ~= one.owner then
            Vehicles.setOwner(one, owner)
        end
        one.groupBy, one.holder, one.holderName, one.holderAt, one.holderLast = by, nil, nil, nil, nil
        if group then
            Vehicles.setGroup(one, group)
        end
    end
    Groups.mark(live)
    Vehicles.forget(row.plate)
    Vehicles.tell(before, "raven_garage:changed")
    if owner ~= before then
        Vehicles.tell(owner, "raven_garage:changed")
    end
    return true
end

local function listed(row)
    for _, name in ipairs(cfg.blacklist or {}) do
        if Vehicles.sameModel(name, row.props.model) then
            return true
        end
    end
    return false
end

---@param opts table { give = true makes it belong to the group, name = who does it }
---@return boolean done, string|nil why
function Groups.put(plate, group, identifier, opts)
    if not Vehicles.groups or type(group) ~= "string" or group == "" or #group > 60 then
        return false, "group_away"
    end
    return alone(plate, false, function(row)
        local give = opts.give == true
        local why = Rules.canPut(row, identifier, give, listed(row), os.time())
        if not why and cfg.emptyFirst ~= false and not trunkEmpty(row.plate) then
            why = "group_trunk"
        end
        if why then
            return false, why
        end
        if not move(row, group, give and group or identifier, type(opts.name) == "string" and opts.name or nil) then
            return false, "group_busy"
        end
        if give then
            History.add(row, "owner", { other = identifier, reason = "given to a group" })
        end
        log("Group vehicle", ("%s %s %s to %s"):format(identifier, give and "gave" or "lent", row.plate, group), identifier, row.plate)
        told("put", row, group, { identifier = identifier, by = opts.name, given = give, script = opts.script })
        return true
    end)
end

--@ The vehicle does not exist any more
function Groups.gone(row, group)
    Groups.mark(row)
    if group then
        told("gone", row, group)
    end
end

local function release(row, to, opts)
    local group, given = row.group, Rules.isGiven(row)
    local owner = given and to or row.owner
    if type(owner) ~= "string" or owner == group then
        return false, "not_owner"
    end
    if not move(row, nil, owner, nil) then
        return false, "group_busy"
    end
    if given then
        History.add(row, "owner", { other = group, reason = "taken out of a group" })
    end
    log("Group vehicle", ("%s left %s and belongs to %s (%s)"):format(row.plate, group, owner, tostring(opts.reason or "taken out")), opts.actor or owner, row.plate, owner)
    told("back", row, group, { identifier = owner, by = opts.name, given = given, reason = opts.reason, script = opts.script })
    return true
end

--@ Takes a vehicle out of its group. One that was lent goes to its owner, one that was given to the identifier in to
---@param opts table { name, reason, patient, force } force also takes a given one out that is not in a garage
function Groups.back(plate, group, to, opts)
    return alone(plate, opts.patient, function(row)
        local why = Rules.canLeave(row, group, opts.force == true)
        if why then
            return false, why
        end
        return release(row, to, opts)
    end)
end

--@ The end date of a lent vehicle came. Only while it is busy
function Groups.expired(row)
    if row.group and not Rules.isGiven(row) then
        release(row, nil, { reason = "expired" })
    end
end

--@ Somebody is not in the group any more: what they lent goes home, what they hold is free
function Groups.left(group, identifier)
    local list = {}
    for plate in pairs(byGroup[group] or {}) do
        if index[plate].owner == identifier or index[plate].holder == identifier then
            list[#list + 1] = plate
        end
    end
    local missed = false
    for _, plate in ipairs(list) do
        local done, why = alone(plate, true, function(row)
            if row.group ~= group then
                return true
            elseif row.owner == identifier then
                return release(row, nil, { reason = "left" })
            elseif row.holder == identifier and not Groups.drop(row) then
                return false, "group_busy"
            end
            return true
        end)
        missed = missed or not done and why == "group_busy"
    end
    if missed then
        again(group, identifier)
    end
    Groups.places(identifier)
end

--@ After vehicles moved to another owner, who may be in none of their groups
function Groups.check(identifier)
    local list = {}
    for _, entry in pairs(index) do
        if entry.owner == identifier then
            list[entry.group] = true
        end
    end
    for group in pairs(list) do
        if memberIn(identifier, group) == false then
            Groups.left(group, identifier)
        end
    end
end

--@ Members can leave while raven_garage is not running
local function settle()
    local people = {}
    for _, entry in pairs(index) do
        for _, identifier in ipairs({ entry.owner ~= entry.group and entry.owner or false, entry.holder or false }) do
            if identifier then
                people[entry.group] = people[entry.group] or {}
                people[entry.group][identifier] = true
            end
        end
    end
    for group, list in pairs(people) do
        for identifier in pairs(list) do
            if memberIn(identifier, group) == false then
                Groups.left(group, identifier)
            end
        end
    end
end

--@ Garages for some groups only are shown on the client, so it has to know the groups of its player
local limited = false
for _, list in ipairs({ Config.Garages, Config.Pounds, Config.Stores }) do
    for _, def in ipairs(list) do
        limited = limited or def.groups ~= nil
    end
end

function Groups.places(identifier)
    local player = limited and Config.FrameworkPlayerByIdentifier(identifier)
    if player then
        local out = {}
        for i, group in ipairs(Groups.list(identifier) or {}) do
            out[i] = { id = group.id, tag = group.tag, type = group.type }
        end
        TriggerClientEvent("raven_garage:groups", player.source, out)
    end
end

local function everybody()
    for _, playerId in ipairs(limited and Config.FrameworkOnline() or {}) do
        local player = Config.FrameworkPlayer(playerId, "identifier")
        if player then
            Groups.places(player.identifier)
        end
    end
end

---@param rows table[] { plate, owner, group_id, holder, renter }
function Groups.start(rows)
    local hired = {}
    for _, db in ipairs(rows) do
        local plate = Vehicles.plate(db.plate)
        if plate then
            Groups.mark({ group = db.group_id, owner = db.owner, holder = db.holder }, plate)
            hired[#hired + 1] = db.renter and plate or nil
        end
    end
    --@ Until now the owner was the answer, also for a trunk that is open
    for plate in pairs(index) do
        Vehicles.forget(plate)
    end
    started = Vehicles.groups
    RavenHooks.run("WatchGroups", Groups.places, Groups.left, function()
        settle()
        everybody()
    end)
    CreateThread(function()
        --@ Rented out while groups were off
        for _, plate in ipairs(hired) do
            alone(plate, true, function(row)
                return not row.group or release(row, nil, { reason = "rented" })
            end)
        end
        settle()
        everybody()
    end)
end

function Groups.unlook(identifier)
    for group, list in pairs(lookers) do
        if list[identifier] then
            list[identifier] = nil
            if not next(list) then
                lookers[group] = nil
                Vehicles.unloadGroup(group)
            end
        end
    end
end

AddEventHandler(Config.EventRoute.playerLoaded, function(playerId)
    local player = Vehicles.groups and Config.FrameworkPlayer(playerId, "identifier")
    if player then
        Groups.places(player.identifier)
    end
end)

--@ The group a vehicle is in, nil for any other
exports("groupOf", function(plate)
    return Groups.of(Vehicles.plate(plate) or "")
end)

--@ Who may lock a vehicle of a group and open its trunk: an identifier, or the group itself while nobody holds it. nil for a vehicle
--@ without a group, ask ownerOf then
exports("keyHolder", function(plate)
    local entry = index[Vehicles.plate(plate) or ""]
    return entry and (entry.holder or entry.group) or nil
end)

function Groups.keyOf(identifier, plate)
    local entry = index[plate]
    if not entry then
        return false
    end
    if entry.holder ~= identifier then
        return nil
    end
    local timer = Timers[plate]
    return { role = "holder", owner = entry.owner, expires = timer and timer.expires or nil }
end

--@ Whether groups are on and every vehicle of one is known, so an empty list is really empty
exports("groupsReady", function()
    return started
end)

exports("groupCount", function(group)
    return Groups.count(group)
end)

local function brief(row)
    local p = row.props
    return {
        plate = row.plate, model = p.model, name = row.name, type = row.type, garage = row.parking, garageLabel = GarageLabels[row.parking], expires = row.expires,
        state = row.pound and "pound" or row.stored and "garage" or "out",
        fuel = GarageRules.percent(p.fuelLevel, 100), engine = health(p.engineHealth), body = health(p.bodyHealth),
    }
end

--@ Every vehicle of a group, without its properties
exports("groupVehicles", function(group)
    local out = {}
    if not Vehicles.groups or not byGroup[group] then
        return out
    end
    for _, row in pairs(Groups.rows(group)) do
        local entry = brief(row)
        entry.owner, entry.given, entry.by = row.owner, Rules.isGiven(row), row.groupBy
        entry.holder, entry.holderName, entry.holderAt, entry.holderLast = row.holder, row.holderName, row.holderAt, row.holderLast
        out[#out + 1] = entry
    end
    if not lookers[group] then
        Vehicles.unloadGroup(group)
    end
    table.sort(out, function(a, b)
        return a.plate < b.plate
    end)
    return out
end)

--@ The vehicles a player who is here could put into a group. lend and give are true, or the text that says why not
exports("groupChoices", function(identifier)
    local out, now = {}, os.time()
    for _, row in pairs(Vehicles.groups and Vehicles.list(identifier) or {}) do
        if row.owner == identifier and not row.group then
            local entry = brief(row)
            for key, give in pairs({ lend = false, give = true }) do
                local why = Rules.canPut(row, identifier, give, listed(row), now)
                entry[key] = why and Groups.text(why, row) or true
            end
            out[#out + 1] = entry
        end
    end
    table.sort(out, function(a, b)
        return a.plate < b.plate
    end)
    return out
end)

--@ Another resource shows it, so it gets the text and not its key
function Groups.text(why, row)
    local text = Config.Locale[why] or why
    return text:find("%%") and text:format(ExpireDate(row and row.rentUntil or os.time())) or text
end

---@return boolean done, string|nil text why not
exports("groupPut", function(plate, group, identifier, opts)
    opts = type(opts) == "table" and opts or {}
    opts.script = GetInvokingResource()
    local done, why = Groups.put(plate, group, identifier, opts)
    return done == true, why and Groups.text(why) or nil
end)

---@return boolean done, string|nil text why not
exports("groupBack", function(plate, group, to, opts)
    opts = type(opts) == "table" and opts or {}
    opts.script = GetInvokingResource()
    local done, why = Groups.back(plate, group, to, opts)
    return done == true, why and Groups.text(why) or nil
end)
