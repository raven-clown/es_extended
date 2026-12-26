GangState = { ready = false, waits = {}, gone = {}, faces = {} }

--@ What the server knows: the types, every gang and member, who is here, who waits, and the line all changes go through

local State = GangState
local Kinds, Rules, Text = GangKinds, GangRules, GangText

local wrong = GangLimits.fix(Config)
local kinds, problems = Kinds.build(Config)
table.move(wrong, 1, #wrong, #problems + 1, problems)
State.kinds, State.problems = kinds, problems
State.book = GangBook.new(Text.same)
State.ledger = GangStory.ledger()

local book = State.book
--@ { [player id] = { source, identifier, name, sex, watch } }
local here, byIdentifier = {}, {}
State.here = here

function State.runs(resource)
    return Config.FrameworkRuns(resource)
end

function State.kind(gang)
    return kinds.of[gang.type]
end

function State.on(feature, gang)
    if not gang then
        return kinds.features[feature] == true
    end
    local kind = State.kind(gang)
    return Kinds.on(kinds, feature, kind, Kinds.tier(kind, gang.tier))
end

--@ Who may change which field of this gang, from GangFields.rules
function State.fields(gang)
    return Kinds.tier(State.kind(gang), gang.tier).fields
end

function State.can(gang, member, right)
    return Rules.can(kinds, gang, member, right, State.runs)
end

--@ A line where one waits for the other
---@return fun(run: function, ...): ...
function State.line()
    local ticket, serving = 0, 1
    return function(run, ...)
        ticket = ticket + 1
        local mine = ticket
        while serving ~= mine do
            Wait(5)
        end
        local out = table.pack(pcall(run, ...))
        serving = serving + 1
        if not out[1] then
            Console.error("gangs", "a change failed: %s", tostring(out[2]))
            return nil, "failed"
        end
        return table.unpack(out, 2, out.n)
    end
end

--@ One change after the other, so two at once can not both take the last place, the same name or the same player
State.inTurn = State.line()

---@param check fun(): string|nil Why not, asked before the hook and again when it is their turn
---@param will nil|fun(): boolean, any
function State.change(check, will, run)
    local why = check()
    if why then
        return nil, why
    end
    if will then
        local allowed, reason = will()
        if not allowed then
            return nil, reason or "cannot"
        end
    end
    return State.inTurn(function()
        why = check()
        if why then
            return nil, why
        end
        return run()
    end)
end

--@ Name and badge of a gang, also of one that is gone. Its stories stay with the gangs it fought
function State.known(id)
    return book.gangs[id] or State.gone[id] or State.faces[id] or { id = id, type = "", name = "-", tag = "-", color = "8a92a0", shape = "shield" }
end

--@ Its type left the config for now
function State.hidden(id)
    return State.faces[id] ~= nil and kinds.of[State.faces[id].type] == nil
end

function State.person(playerId)
    return here[playerId]
end

function State.personOf(identifier)
    return byIdentifier[identifier]
end

--@ How a script, an answer or another file names a player: a server id or an identifier
---@return string|nil identifier, table|nil person
function State.find(player)
    if type(player) == "number" or type(player) == "string" and tonumber(player) then
        local person = here[tonumber(player)]
        return person and person.identifier, person
    end
    if type(player) == "string" then
        return player, byIdentifier[player]
    end
end

function State.arrive(playerId)
    local identifier = Config.FrameworkIdentifier(playerId)
    if not identifier then
        return nil
    end
    State.leave(playerId)
    local person = { source = playerId, identifier = identifier, name = Config.FrameworkName(playerId) or ("ID %d"):format(playerId), sex = Config.FrameworkSex(playerId) }
    here[playerId], byIdentifier[identifier] = person, person
    return person
end

function State.leave(playerId)
    local person = here[playerId]
    if person then
        here[playerId] = nil
        if byIdentifier[person.identifier] == person then
            byIdentifier[person.identifier] = nil
        end
    end
    return person
end

---@return table|nil wait { till, gang, at, why, name, key }
function State.wait(identifier)
    local wait = State.waits[identifier]
    if wait and wait.till <= os.time() then
        State.waits[identifier] = nil
        return nil
    end
    return State.on("wait") and wait or nil
end

--@ Numbers for the window, so no identifier ever goes to a player
local lastKey = 0
function State.setWait(identifier, wait)
    local before = State.waits[identifier]
    --@ The longest one counts, as it does after a restart
    if wait and wait.till and not (before and before.till > wait.till) then
        lastKey = lastKey + 1
        wait.key, wait.identifier = lastKey, identifier
        State.waits[identifier] = wait
    end
end

function State.slot(gang)
    return Config.OnePerType and gang.type or ""
end

local function decode(text)
    local ok, value = pcall(json.decode, text or "")
    return ok and type(value) == "table" and value or nil
end
State.decode = decode

--@ Rights are saved as names, so a changed order in the config changes nothing
function State.packRanks(ranks)
    if not ranks then
        return nil
    end
    local out = {}
    for name, entry in pairs(ranks) do
        local rights = {}
        for right in pairs(entry.rights) do
            rights[#rights + 1] = right
        end
        table.sort(rights)
        out[name] = { label = entry.label, rights = rights }
    end
    return json.encode(out)
end

local function readRanks(kind, saved)
    local list = decode(saved)
    if not list then
        return nil
    end
    local top, out = kind.ranks[1], {}
    for name, entry in pairs(list) do
        if (kind.rankOf[name] or name == "reserve") and type(entry) == "table" then
            local rights = {}
            for _, right in ipairs(type(entry.rights) == "table" and entry.rights or {}) do
                rights[right] = top.rights[right]
            end
            out[name] = { label = type(entry.label) == "string" and entry.label or nil, rights = kind.rankOf[name] == 1 and top.rights or rights }
        end
    end
    return next(out) and out or nil
end

function State.readGang(row)
    local kind = kinds.of[row.type]
    local marks = {}
    for _, name in ipairs(decode(row.marks) or {}) do
        marks[name] = true
    end
    return {
        id = row.id, type = row.type, name = row.name, tag = row.tag, tier = row.tier, most = row.most, color = row.color, shape = row.shape, logo = row.logo,
        notice = row.notice and { text = row.notice, by = row.notice_by, at = row.notice_at } or nil,
        marks = marks, protect = row.protect, ranks = kind and readRanks(kind, row.ranks), created = row.created, edited = row.edited, gone = row.gone, roster = row.roster,
    }
end

function State.readMember(row, gang)
    local kind = State.kind(gang)
    return {
        id = row.id, identifier = row.identifier, gang = gang.id, type = gang.type, name = row.name, sex = row.sex, rank = kind.rankOf[row.rank] or #kind.ranks,
        --@ Without the feature everybody is a full member. The database keeps it for when it is on again
        reserve = tonumber(row.reserve) == 1 and State.on("reserve", gang), joined = row.joined, by = row.by_name, seen = row.seen,
    }
end

--@ A gang always has a leader, also after the config or the database was changed by hand
function State.crown(gang)
    local first = book:sorted(gang)[1]
    if gang.leader or not first then
        return
    end
    Console.warning("gangs", "%s (%s) has no leader, %s is it now", gang.name, gang.tag, first.name)
    if Config.DatabaseSetLeader(nil, nil, first.id, State.kind(gang).ranks[1].name) then
        if first.reserve then
            book:setReserve(first, false)
        end
        book:setRank(first, 1)
    end
end

function State.load()
    local now = os.time()
    local data = Config.DatabaseLoad(now)
    local unknown = {}
    for _, row in ipairs(data.gangs) do
        if not kinds.of[row.type] then
            unknown[row.type] = (unknown[row.type] or 0) + 1
            --@ Nobody takes its name and tag while it is hidden
            book:hold(row)
            State.faces[row.id] = { id = row.id, type = row.type, name = row.name, tag = row.tag, color = row.color, shape = row.shape }
        elseif row.gone then
            State.gone[row.id] = State.readGang(row)
            book:hold(State.gone[row.id])
        else
            book:addGang(State.readGang(row))
        end
    end
    for name, count in pairs(unknown) do
        Console.warning("config", "%d gangs have the type %s, which is not in config/types. They are hidden until it is back", count, name)
    end
    local lost = 0
    for _, row in ipairs(data.members) do
        local gang = book.gangs[row.gang]
        if gang then
            local member = State.readMember(row, gang)
            if member.rank == 1 and gang.leader then
                member.rank = 2
            end
            book:addMember(member)
        else
            lost = lost + 1
        end
    end
    if lost > 0 and not next(unknown) then
        Console.warning("gangs", "%d members belong to a gang that is not there", lost)
    end
    for _, row in ipairs(data.waits) do
        State.setWait(row.identifier, { till = row.wait, gang = row.gang, at = row.left_at, why = row.why, name = row.name })
    end
    local count = 0
    for _, gang in pairs(book.gangs) do
        count = count + 1
        State.crown(gang)
    end
    Console.loaded(count, "gangs")
end

--@ What hooks, events and exports get. Never the table of the server itself
function State.info(gang)
    local marks = {}
    for name in pairs(State.on("marks", gang) and gang.marks or {}) do
        marks[#marks + 1] = name
    end
    table.sort(marks)
    return {
        id = gang.id, type = gang.type, name = gang.name, tag = gang.tag, tier = gang.tier, color = gang.color, shape = gang.shape,
        logo = GangLogos.address(GangViews.logo(gang)),
        members = gang.main or 0, reserves = gang.spare or 0, leader = gang.leader and gang.leader.identifier or nil, created = gang.created,
        protected = State.on("protect", gang) and gang.protect and gang.protect > os.time() and gang.protect or nil, marks = marks,
    }
end

function State.actor(actor)
    return { source = actor.source, identifier = actor.identifier, name = actor.name, council = actor.council == true, script = actor.script }
end

--@ For other resources: AddEventHandler("raven_gangsystem:joined", function(gang, identifier, ...)). A client can not send these
function State.tell(name, ...)
    TriggerEvent("raven_gangsystem:" .. name, ...)
end

--@ Letters the history keeps of a note. The log of the points has all of it
local NOTE <const> = 80

---@param entry table { player = identifier of who it happened to, for the logs, target, thing, note, before, after, title, log, reason, second } second is the other gang of the same deed. thing
--- from GangGoods.pack or a note stand where the name of a player is otherwise
function State.write(what, gang, actor, entry)
    entry = entry or {}
    Config.DatabaseWrite({
        gang = gang.id, at = os.time(), what = GangDeeds.id(what), council = not actor.council and 0 or entry.second and 2 or 1, actor = actor.identifier, actorName = actor.name,
        target = entry.target or entry.thing or GangText.cut(entry.note, NOTE), before = entry.before, after = entry.after,
    })
    if entry.second then
        return
    end
    local fields = { { name = "Gang", value = ("%s (%s, %d)"):format(gang.name, gang.tag, gang.id) } }
    if entry.target then
        fields[#fields + 1] = { name = "Player", value = entry.target }
    end
    local thing = entry.thing and GangGoods.unpack(entry.thing)
    if thing then
        fields[#fields + 1] = { name = "What", value = thing.plate and ("%s, %s"):format(thing.name, thing.plate) or ("%d %s"):format(thing.count or 1, thing.name) }
    elseif entry.note then
        fields[#fields + 1] = { name = "Note", value = entry.note }
    end
    if entry.before or entry.after then
        fields[#fields + 1] = { name = "Change", value = ("%s > %s"):format(entry.before or "", entry.after or "") }
    end
    if entry.reason and entry.reason ~= "" then
        fields[#fields + 1] = { name = "Reason", value = entry.reason }
    end
    Config.FrameworkLog(entry.log or "changed", entry.title or what, ("%s: %s"):format(actor.name or actor.script or "Server", what), actor.identifier, fields,
        { gang = gang.id, tag = gang.tag, what = what, council = actor.council == true, player = entry.player })
end

return State
