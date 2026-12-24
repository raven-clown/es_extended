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
    function D.DatabaseRemoveGang(which) db.gangs[which].removed = true return true end
    function D.DatabaseClearWait(identifier) for _, p in ipairs(db.past) do if p.identifier == identifier then p.wait = 0 end end return true end
    function D.DatabaseWrite(e) db.history[#db.history + 1] = copy(e) end
    function D.DatabaseHistory(gang, whats, before, limit)
        local want, out = {}, {}
        for _, w in ipairs(whats) do want[w] = true end
        for i = #db.history, 1, -1 do
            local e = db.history[i]
            if #out < limit and want[e.what] and (not before or i < before) and (gang and e.gang == gang or not gang and e.council) then
                out[#out + 1] = { id = i, at = e.at, what = e.what, council = e.council and 1 or 0, actor_name = e.actorName, target = e.target, before = e.before, after = e.after, tag = "TAG", gang_name = "Name" }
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
                out[#out + 1] = { joined = p.joined, left_at = p.left_at, why = p.why, by_name = p.by_name, reason = p.reason, type = g.type, name = g.name, tag = g.tag, color = g.color, shape = g.shape }
            end
        end
        return out
    end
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

local NOW <const> = 1800000000
local real_time = os.time

local function person(name, more)
    local p = { name = name, sex = "m", job = "unemployed", grade = 0, x = 0.0, items = {}, bank = 0 }
    for k, v in pairs(more or {}) do p[k] = v end
    return p
end

---@param players table { [player id] = person }, the identifier is "char" and the id
local function boot(players, change, db)
    world = { players = players, db = db or {}, events = {}, exported = {}, sent = {}, timers = {}, threads = {}, clock = NOW, ms = 100000, cheats = {}, said = {}, logs = {}, told = {}, names = {} }
    os.time = function() return world.clock end
    source = nil
    Citizen, Config = nil, nil
    GetCurrentResourceName = function() return "raven_gangsystem" end
    GetInvokingResource = function() return "other" end
    GetResourceState = function(name) return name == "raven_logs" and "started" or "missing" end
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
    local saved = {}
    json = {
        encode = function(value) saved[#saved + 1] = copy(value) return "json" .. #saved end,
        decode = function(text) return copy((world.json or saved)[tonumber(text:match("%d+") or 0)]) end,
    }
    Console = {
        warning = function(_, text, ...) world.said[#world.said + 1] = text:format(...) end,
        error = function(_, text, ...) world.said[#world.said + 1] = "ERROR " .. text:format(...) end,
        cheat = function(_, text, ...) world.cheats[#world.cheats + 1] = text:format(...) end,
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
                get = function(key) return p[key] end,
                getAccount = function() return { money = p.bank } end,
                removeAccountMoney = function(_, amount) p.bank = p.bank - amount end,
                addAccountMoney = function(_, amount) p.bank = p.bank + amount end,
                addInventoryItem = function(item, count) p.items[item] = (p.items[item] or 0) + count end,
                removeInventoryItem = function(item, count) p.items[item] = p.items[item] - count end,
                setJob = function(name, grade) p.job, p.grade = name, grade end,
            }
        end,
        GetExtendedPlayers = function() local out = {} for id in pairs(world.players) do out[#out + 1] = id end return out end,
        GetJobs = function() return { council = { label = "Council", grades = { ["0"] = { label = "Clerk" }, ["3"] = { label = "Chair" } } } } end,
        DoesJobExist = function() return true end,
    }
    exports = setmetatable({}, {
        __call = function(_, name, fn) world.exported[name] = fn end,
        __index = function(_, name)
            if name == "raven_logs" then return { log = function(_, entry) world.logs[#world.logs + 1] = entry end } end
            return {
                getSharedObject = function() return ESX end,
                secureEvent = function(_, event, given, run) world.events[event] = { run } world.limits = world.limits or {} world.limits[event:match(":(.+)$")] = given.payload return true end,
                getIdentifier = function(_, id) return world.players[id] and "char" .. (world.players[id].char or id) end,
                getName = function(_, id) return world.players[id].name end,
                getJob = function(_, id) return { name = world.players[id].job, grade = world.players[id].grade } end,
                isAdmin = function(_, id) return world.players[id].admin == true end,
                getItemCount = function(_, id, item) return world.players[id].items[item] or 0 end,
                meetsRequirement = function(_, id, need) return need.job == world.players[id].job end,
            }
        end,
    })
    for _, path in ipairs({
        "raven_lib/shared/domain/notice.lua", "raven_lib/adapters/hooks.lua", "raven_gangsystem/config/config.general.lua", "raven_gangsystem/config/config.members.lua",
        "raven_gangsystem/config/config.council.lua", "raven_gangsystem/config/config.types.lua", "raven_gangsystem/config/types/family.lua", "raven_gangsystem/config/types/gang.lua",
        "raven_gangsystem/config/types/lady.lua", "raven_gangsystem/config/types/mc.lua", "raven_gangsystem/config/config.locale.lua", "raven_gangsystem/config/config.events.lua",
        "raven_gangsystem/shared/domain/limits.lua", "raven_gangsystem/shared/domain/text.lua", "raven_gangsystem/shared/domain/kinds.lua", "raven_gangsystem/shared/domain/deeds.lua", "raven_gangsystem/shared/domain/council.lua",
        "raven_gangsystem/shared/domain/window.lua", "raven_gangsystem/config/functions/config.framework.server.lua", "raven_gangsystem/config/functions/config.functions.server.lua",
        "raven_gangsystem/shared/domain/book.lua", "raven_gangsystem/shared/domain/rules.lua",
    }) do
        load_module(path)
    end
    for name, fn in pairs(database(world.db)) do Config[name] = fn end
    if change then change(Config) end
    for _, name in ipairs({ "state", "views", "cards", "gangs", "council", "clock", "main", "exports" }) do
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
    eq({ world.limits.act.entries, world.limits.act.string }, { 120, 1024 })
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
    boot(PEOPLE())
    local id = found(1)
    eq({ act(1, "edit", id, { tier = "S", most = 900, marks = {}, name = "Eagles" }) }, { true })
    local gang = GangState.book.gangs[id]
    eq({ gang.name, gang.tier, gang.most }, { "Eagles", "A", nil })
    eq({ act(1, "edit", id, { name = "Hawks" }) }, { nil, "edited_lately" })
    eq({ act(1, "edit", id, { name = "Eagles" }) }, { nil, "same" })
    eq({ act(1, "edit", id, { color = "#123456" }) }, { nil, "bad_look" })
    eq({ act(1, "edit", id, "x") }, { nil, "failed" })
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
        config.Rights[#config.Rights + 1] = { group = "bank", name = "bank_see", resource = "raven_banking", label = "See" }
    end)
    local function names(runs)
        local out = {}
        for _, right in ipairs(GangWindow.build(Config, GangState.kinds, function() return runs end).rights) do out[right.name] = true end
        return out.bank_see
    end
    eq({ names(false), names(true), GangWindow.theme("rainbow") }, { nil, true, "#0aaffb", false })
    local id = found(1)
    eq(world.exported.hasRightIn(1, id, "bank_see"), false)
    GetResourceState = function() return "started" end
    eq(world.exported.hasRightIn(1, id, "bank_see"), true)
end)

test("every_text_the_server_names_is_in_the_locale", function()
    boot(PEOPLE())
    local missing = {}
    for _, path in ipairs({ "server/gangs.lua", "server/main.lua", "server/council.lua", "shared/domain/rules.lua", "shared/domain/book.lua", "shared/domain/text.lua" }) do
        local code = __read("raven_gangsystem/" .. path)
        for key in code:gmatch('return nil, "([%w_]+)"') do if not Config.Locale[key] then missing[#missing + 1] = key end end
        for key in code:gmatch('FrameworkNotify%([^"\n]-"([%w_]+)"') do if not Config.Locale[key] and key ~= "info" then missing[#missing + 1] = key end end
        for key in code:gmatch('return "([%w_]+)"') do if not Config.Locale[key] then missing[#missing + 1] = key end end
    end
    for _, right in ipairs(Config.Rights) do if not Config.Locale["right_" .. right.name] then missing[#missing + 1] = right.name end end
    for _, right in ipairs(GangCouncil.RIGHTS) do if not Config.Locale["council_" .. right] then missing[#missing + 1] = right end end
    for _, why in ipairs(GangDeeds.WHY) do if not Config.Locale["why_" .. why] then missing[#missing + 1] = why end end
    for i = 1, 22 do if not Config.Locale["deed_" .. GangDeeds.name(i)] then missing[#missing + 1] = GangDeeds.name(i) end end
    eq(missing, {})
end)

--@ The real queries: as many values as question marks, and no hole in the list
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
    MySQL = { ready = function() end, query = method({}), insert = method(1), update = method(1), single = method(nil), transaction = { await = function(list)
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
    Config.DatabaseCleanHistory(true, 1, 10)
    Config.DatabaseCards("a")
    Config.DatabaseSetCard("a", "b", 1)
    Config.DatabaseSetCard("a", "b", 0)
    eq({ wrong, asked > 30 }, { {}, true })
    os.time = real_time
end)
