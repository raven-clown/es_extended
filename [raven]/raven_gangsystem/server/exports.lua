--@ For other resources. player is a server id or an identifier, gangId the number of a gang. What changes something returns true or a
--@ number, or false and the key of a text that says why. They do not ask for rights, but the rules of the config still count

local State = GangState
local book = State.book

local function script(name)
    return { script = GetInvokingResource() or GetCurrentResourceName(), name = type(name) == "string" and name or nil }
end

local function answer(value, why)
    return value or false, why
end

---@param kind string|nil Only a gang of this type
local function membership(player, kind)
    local identifier = State.find(player)
    for _, member in ipairs(identifier and book:of(identifier) or {}) do
        if not kind or member.type == kind then
            return member, book.gangs[member.gang]
        end
    end
end

local function describe(member, gang)
    local info = State.info(gang)
    info.rank, info.rankName, info.rankLabel = member.rank, State.kind(gang).ranks[member.rank].name, Gangs.label(gang, member.rank)
    info.reserve, info.joined, info.isLeader = member.reserve, member.joined, member.rank == 1
    return info
end

local function row(member, gang)
    return {
        identifier = member.identifier, name = member.name, source = member.source, rank = member.rank, rankName = State.kind(gang).ranks[member.rank].name,
        rankLabel = Gangs.label(gang, member.rank), reserve = member.reserve, joined = member.joined, seen = member.seen,
    }
end

local function gangOf(gangId)
    return book.gangs[tonumber(gangId) or 0]
end

--@ True once every gang was read. The event raven_gangsystem:ready says the same
exports("isReady", function()
    return State.ready
end)

exports("getGang", function(player, kind)
    local member, gang = membership(player, kind)
    return member and describe(member, gang) or nil
end)

exports("hasRight", function(player, right)
    local identifier = State.find(player)
    for _, member in ipairs(identifier and book:of(identifier) or {}) do
        if State.can(book.gangs[member.gang], member, right) then
            return true
        end
    end
    return false
end)

exports("hasRightIn", function(player, gangId, right)
    local gang, identifier = gangOf(gangId), State.find(player)
    local member = gang and identifier and book:memberIn(identifier, gang.id)
    return member ~= nil and member ~= false and State.can(gang, member, right)
end)

exports("getInfo", function(gangId)
    local gang = gangOf(gangId)
    return gang and State.info(gang) or nil
end)

---@param tag string "HWK"
exports("findGang", function(tag)
    local gang = type(tag) == "string" and book.tags[tag:upper()]
    return gang and book.gangs[gang.id] and State.info(gang) or nil
end)

exports("getGangs", function(kind)
    local out = {}
    for _, gang in pairs(book.gangs) do
        if not kind or gang.type == kind then
            out[#out + 1] = State.info(gang)
        end
    end
    table.sort(out, function(a, b)
        return a.id < b.id
    end)
    return out
end)

exports("getMembers", function(gangId)
    local gang, out = gangOf(gangId), {}
    for i, member in ipairs(gang and book:sorted(gang) or {}) do
        out[i] = row(member, gang)
    end
    return out
end)

--@ Server ids of the members who are here
exports("getOnline", function(gangId)
    local gang, out = gangOf(gangId), {}
    for _, member in pairs(gang and gang.members or {}) do
        if member.source then
            out[#out + 1] = member.source
        end
    end
    return out
end)

exports("areTogether", function(a, b)
    local first, second = State.find(a), State.find(b)
    for _, member in ipairs(first and second and book:of(first) or {}) do
        if book:memberIn(second, member.gang) then
            return true
        end
    end
    return false
end)

exports("isProtected", function(gangId)
    local gang = gangOf(gangId)
    return gang ~= nil and State.on("protect", gang) and gang.protect ~= nil and gang.protect > os.time()
end)

exports("hasMark", function(gangId, mark)
    local gang = gangOf(gangId)
    return gang ~= nil and State.on("marks", gang) and gang.marks[mark] == true
end)

--@ until when somebody can not join, nil when they can
exports("getWait", function(player)
    local identifier = State.find(player)
    local wait = identifier and State.wait(identifier)
    return wait and wait.till or nil
end)

---@param name string|nil Who does it, for the history
exports("clearWait", function(player, name)
    local identifier = State.find(player)
    return answer(Gangs.clearWait(script(name), identifier or ""))
end)

local function somebody(player)
    local identifier, person = State.find(player)
    if person then
        return person
    end
    local name, sex = nil, nil
    if identifier then
        name, sex = Config.DatabaseName(identifier)
    end
    return name and { identifier = identifier, name = name, sex = sex } or nil
end

---@param fields table { type, tier, name, tag, color, shape, logo, most }
---@param leader number|string Somebody who is away has to have a character
exports("create", function(fields, leader, name)
    local who = State.ready and somebody(leader)
    if not who then
        return false, "offline"
    end
    return answer(Gangs.create(script(name), fields, who))
end)

exports("addMember", function(gangId, player, name)
    local gang, who = gangOf(gangId), somebody(player)
    if not gang or not who then
        return false, gang and "offline" or "no_gang"
    end
    return answer(Gangs.join(script(name), gang, who))
end)

local function change(run)
    return function(gangId, player, ...)
        local gang, identifier = gangOf(gangId), State.find(player)
        local member = gang and identifier and book:memberIn(identifier, gang.id)
        if not member then
            return false, gang and "no_member" or "no_gang"
        end
        return answer(run(member, ...))
    end
end

---@param days number|nil Before they can join again, the one of the config when it is left out
exports("removeMember", change(function(member, reason, days, name)
    return Gangs.take(script(name), member, "kicked", reason, tonumber(days) or Config.Wait.kick)
end))

---@param rank integer|string 2 is the one below the leader, or the name of config/types
exports("setRank", change(function(member, rank, name)
    return Gangs.rank(script(name), nil, member, type(rank) == "string" and State.kinds.of[member.type].rankOf[rank] or rank)
end))

exports("setLeader", change(function(member, name)
    return Gangs.lead(script(name), member)
end))

exports("setReserve", change(function(member, on, name)
    return Gangs.reserve(script(name), nil, member, on == true)
end))

--@ { name, tag, color, shape, logo, tier, most, marks }
exports("edit", function(gangId, fields, name)
    local gang = gangOf(gangId)
    if not gang then
        return false, "no_gang"
    end
    return answer(Gangs.edit(script(name), gang, fields))
end)

exports("setTier", function(gangId, tier, name)
    local gang = gangOf(gangId)
    if not gang then
        return false, "no_gang"
    end
    return answer(Gangs.edit(script(name), gang, { tier = tier }))
end)

---@param till integer|nil unix time, nil ends it
exports("protect", function(gangId, till, name)
    local gang = gangOf(gangId)
    if not gang then
        return false, "no_gang"
    end
    return answer(Gangs.protect(script(name), gang, till))
end)

exports("disband", function(gangId, name)
    local gang = gangOf(gangId)
    if not gang then
        return false, "no_gang"
    end
    return answer(Gangs.disband(script(name), gang))
end)

exports("restore", function(gangId, name)
    return answer(Gangs.restore(script(name), tonumber(gangId) or 0))
end)

--@ Everything a script needs to show a gang the way this window does
exports("getTypes", function()
    local out = {}
    for i, kind in ipairs(State.kinds.list) do
        local tiers, ranks = {}, {}
        for n, tier in ipairs(kind.tiers) do
            tiers[n] = tier.name
        end
        for n, rank in ipairs(kind.ranks) do
            ranks[n] = { name = rank.name, label = rank.label }
        end
        out[i] = { name = kind.name, label = kind.label, tiers = tiers, ranks = ranks }
    end
    return out
end)
