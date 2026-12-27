--@ For other resources. player is a server id or an identifier, gangId the number of a gang. What changes something returns true or a
--@ number, or false and the key of a text that says why. They do not ask for rights, but the rules of the config still count

local State, Stories, Cars = GangState, GangStories, GangCars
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

--@ The gangs somebody is in and those they were in before, the last one first. Also for somebody who is away. Waits for the database
---@param limit integer|nil How many old ones, 50 without it
---@return table|nil nil until every gang was read. { now = { the same as of getGang, ... }, past = { { id, type, name, tag, color, joined, left, why = "left", "kicked", "disbanded" or "removed", by, reason }, ... } }
exports("getPast", function(player, limit)
    local identifier = State.ready and State.find(player)
    if not identifier then
        return nil
    end
    local out = { now = {}, past = {} }
    for i, member in ipairs(book:of(identifier)) do
        out.now[i] = describe(member, book.gangs[member.gang])
    end
    for i, old in ipairs(Config.DatabasePast(identifier, math.max(1, math.min(200, math.tointeger(tonumber(limit)) or 50)))) do
        out.past[i] = {
            id = old.gang, type = old.type, name = old.name, tag = old.tag, color = old.color, joined = old.joined, left = old.left_at, why = GangDeeds.WHY[old.why],
            by = old.by_name ~= "" and old.by_name or nil, reason = old.reason ~= "" and old.reason or nil,
        }
    end
    return out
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

---@return table|nil story { id, name, state, a, b, scoreA, scoreB, winner, fights, need, count, place, stake, from, till, ended, by }
exports("getStory", function(storyId)
    local story = Stories.whole(tonumber(storyId) or 0)
    return story and Stories.info(story) or nil
end)

--@ Stories that wait, run or are paused, of one gang or all
exports("getStories", function(gangId)
    local out = {}
    for _, story in pairs(gangId and State.ledger:of(tonumber(gangId) or 0).open or State.ledger.open) do
        out[#out + 1] = Stories.info(story)
    end
    table.sort(out, function(a, b)
        return a.id < b.id
    end)
    return out
end)

---@return table|nil record { won, lost, draw, cancelled, rate, last }, rate is 0.0 to 1.0 or nil without a result
exports("getRecord", function(gangId)
    local gang = gangOf(gangId)
    if not gang or not State.on("winrate", gang) then
        return nil
    end
    local out = State.ledger:record(gang.id, Config.Story.rate, os.time())
    return { won = out.won, lost = out.lost, draw = out.draw, cancelled = out.cancelled, rate = out.rate, last = out.last }
end)

--@ { [gang id] = points } as points of a and b
local function pointsOf(story, given)
    local a, b
    for key, value in pairs(type(given) == "table" and given or {}) do
        local id = tonumber(key)
        value = tonumber(value) and math.tointeger(tonumber(value))
        if not value then
            return nil
        elseif id == story.a then
            a = value
        elseif id == story.b then
            b = value
        else
            return nil
        end
    end
    return a, b, a ~= nil or b ~= nil
end

local function score(make)
    return function(storyId, given, ref, name)
        ref = ref ~= nil and tostring(ref) or nil
        if ref and (#ref == 0 or #ref > 80 or not utf8.len(ref)) then
            return false, "bad_score"
        end
        return answer(Stories.score(script(name), math.tointeger(tonumber(storyId)) or 0, function(story)
            local a, b, fine = pointsOf(story, given)
            if not fine then
                return nil, nil, "bad_score"
            end
            return make(story, a, b)
        end, ref))
    end
end

--@ More points while the story runs. ref is a number of your own, the same one again does not count
---@param given table { [gang id] = points }, one gang or both
exports("addScore", score(function(story, a, b)
    if story.state ~= GangStory.RUNNING then
        return nil, nil, story.state == GangStory.WAITING and "story_waits" or "story_state"
    end
    local most = story.need or 999
    return math.max(0, math.min(most, story.sa + (a or 0))), math.max(0, math.min(most, story.sb + (b or 0)))
end))

--@ The points as they are now, also to correct a story that is over
exports("setScores", score(function(story, a, b)
    return a or story.sa, b or story.sb
end))

--@ For the garage: the gangs of a character that have vehicles, nil until every gang was read
exports("getCarGangs", function(identifier)
    return Cars.gangsOf(identifier)
end)

--@ For the garage: may this member take the vehicle out now
---@return boolean may, string|nil text why not
exports("mayTakeCar", function(gangId, identifier, plate)
    local why = Cars.barred(tonumber(gangId), identifier, plate)
    return why == nil, why and Config.Locale[why] or nil
end)

--@ { plate, state, place, given, locked, with, since, last, by, ... } of every vehicle, an empty list without the garage
exports("getCars", function(gangId)
    local gang = gangOf(gangId)
    return gang and Cars.on(gang) and Cars.rows(gang, "") or {}
end)

--@ Locks a vehicle that was given to the gang, or unlocks it
exports("lockCar", function(gangId, plate, on, name)
    local gang = gangOf(gangId) or State.gone[tonumber(gangId) or 0]
    if not gang then
        return false, "no_gang"
    end
    return answer(Cars.lock(script(name), gang, plate, on ~= false))
end)

--@ For the vaults: the gangs of a character and the vaults they may open there, nil until every gang was read
---@return table[]|nil gangs { { id, name, vaults = { "gang", ... } } }
exports("getVaultGangs", function(identifier)
    return GangVaults.gangsOf(identifier)
end)

--@ What this member may do in a vault now: a list of "put", "take", "craft" and "history", nil when they may not open it
exports("vaultRights", function(gangId, identifier, vault)
    return GangVaults.rights(tonumber(gangId), identifier, vault)
end)

--@ The size, from the tier
exports("vaultLevel", function(gangId)
    return GangVaults.level(tonumber(gangId))
end)

--@ How much they may still take out by hand today, false for no limit. kind is "items", "accounts" or "weapon"
exports("vaultLeft", function(gangId, identifier, _, kind)
    return GangVaults.left(tonumber(gangId), identifier, kind)
end)

exports("tookFromVault", function(gangId, identifier, _, kind, _, amount)
    GangVaults.took(tonumber(gangId), identifier, kind, amount)
end)

---@return integer|nil channel The radio channel of a gang, nil without one
exports("getRadio", function(gangId)
    local gang = gangOf(gangId)
    return gang and GangTogethers.channel(gang) or nil
end)

---@return integer|nil tickets nil without the switch
exports("getTickets", function(gangId)
    local gang = gangOf(gangId)
    return gang and State.on("tickets", gang) and GangStores.tickets(gang) or nil
end)

local function tickets(sign)
    return function(gangId, amount, reason, name)
        local gang = gangOf(gangId)
        amount = math.tointeger(tonumber(amount))
        if not gang or not amount or amount < 1 then
            return false, gang and "bad_count" or "no_gang"
        end
        return answer(GangShops.add(script(name), gang, sign * amount, reason))
    end
end

--@ exports.raven_gangsystem:addTickets(gangId, 5, "Zone held"). What does not fit any more is left out
---@param reason string|nil For the history
---@return integer|false tickets The gang has now
exports("addTickets", tickets(1))

--@ All of them or none
exports("removeTickets", tickets(-1))

--@ Points of a script: sign, a gang or a citizen, and the same number of yours only once
local function points(sign, target)
    return function(who, amount, group, reason, ref, name)
        amount = math.tointeger(tonumber(amount))
        if type(ref) == "number" then
            ref = tostring(ref)
        end
        if not State.ready or not amount or amount < 1 then
            return false, State.ready and "bad_points" or "failed"
        end
        if ref ~= nil and (type(ref) ~= "string" or ref == "" or #ref > 80) then
            return false, "bad_ref"
        end
        local board, find = target(who)
        if not board then
            return false, find
        end
        return answer(GangRankings.add(script(name), board, find, sign * amount, group, reason, ref))
    end
end

local function onBoard(gangId)
    local gang = gangOf(gangId)
    if not gang then
        return nil, "no_gang"
    end
    return gang.type, function()
        return gang.id
    end
end

local function citizen(player)
    local identifier, person = State.find(player)
    if not identifier then
        return nil, "offline"
    end
    return GangRanking.PEOPLE, function()
        if #book:of(identifier) > 0 then
            return nil, "in_gang"
        end
        local name = person and person.name or not GangRankings.citizen(identifier) and Config.DatabaseName(identifier) or nil
        if not name and not GangRankings.citizen(identifier) then
            return nil, "offline"
        end
        local someone = GangRankings.settle(identifier, name)
        return someone and someone.id, not someone and "failed" or nil
    end
end

--@ exports.raven_gangsystem:addPoints(gangId, 10, "zone", "Zone held", "zone-512")
---@param group string A name of Config.Ranking.groups
---@param reason string|nil Everybody can read it
---@param ref string|integer|nil A number of your own, the same one again for this gang does not count and answers true
---@return integer|true|false points How many counted
exports("addPoints", points(1, onBoard))

--@ Never more than there are, the answer is below 0
exports("removePoints", points(-1, onBoard))

--@ The same for somebody who is in no gang, by server id or identifier. In a gang it answers false, "in_gang"
exports("addCitizenPoints", points(1, citizen))
exports("removeCitizenPoints", points(-1, citizen))

---@param group string|nil Nothing is all of them together
---@param ever boolean|nil All months together instead of what the board shows
---@return integer points, integer|nil place
exports("getPoints", function(gangId, group, ever)
    local gang = gangOf(gangId)
    if not gang then
        return 0
    end
    return GangRankings.points(gang.type, gang.id, group, ever and GangRanking.EVER or nil)
end)

exports("getCitizenPoints", function(player, group, ever)
    local someone = GangRankings.citizen(State.find(player) or "")
    return GangRankings.points(GangRanking.PEOPLE, someone and someone.id, group, ever and GangRanking.EVER or nil)
end)

--@ The board as the window shows it, 100 lines at the most
---@param kind string A type, or "*" for the citizens
---@param group string|nil
---@param month integer|nil 202612, 0 for all months together
---@return table[] rows { id, name, tag, points, place, ... }, id is the gang
exports("getRanking", function(kind, group, month)
    local page = State.ready and GangRankings.page("", kind, month, group)
    return page and page.rows or {}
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
