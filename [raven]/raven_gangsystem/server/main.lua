local State, Views, Office, Clock, Cards, Stories = GangState, GangViews, GangOffice, GangClock, GangCards, GangStories
local Cars, Vaults, Together = GangCars, GangVaults, GangTogethers
local Stores, Shops, Welfares, Logos, Wishes = GangStores, GangShops, GangWelfares, GangLogos, GangWishes
local Ranking, Rankings, Rewards, Market = GangRanking, GangRankings, GangRewards, GangMarket
local Rules, Council, Story, Goods = GangRules, GangCouncil, GangStory, GangGoods
local book = State.book
local notice = RavenNotice.new(Config.Locale)
local AGAIN_MS <const> = 60000
local MOST_NEAR <const> = 24
local BOARD_BPS <const> = 200000

--@ { [player id of who is asked] = { gang, by, till } }
local invites = {}
--@ { ["player id:gang"] = when they said no }
local refused = {}

--@ The membership a request is about. The player names the gang, the server looks whether they are in it
local function mine(person, gangId)
    local gang = book.gangs[gangId or 0]
    local member = gang and book:memberIn(person.identifier, gang.id)
    if not member then
        return nil
    end
    return gang, member
end

---@param right string|nil
---@param feature string|nil
local function asMember(person, gangId, right, feature)
    local gang, me = mine(person, gangId)
    if not gang then
        return nil
    end
    local actor = { source = person.source, identifier = person.identifier, name = person.name }
    function actor.may()
        if book.members[me.id] ~= me then
            return "no_member"
        end
        if feature and not State.on(feature, gang) or right and not State.can(gang, me, right) then
            return "no_right"
        end
    end
    return gang, me, actor
end

local function asCouncil(person, gangId, right)
    local gang = gangId and book.gangs[gangId] or nil
    local actor = { source = person.source, identifier = person.identifier, name = person.name, council = true }
    function actor.may()
        return Office.barred(person.source, right, gang)
    end
    return gang, actor
end

--@ The council asks with a number of a member, which has to be one of this gang
local function memberOf(gang, n)
    return gang and math.type(n) == "integer" and gang.members[n] or nil
end

local function near(playerId, otherId, most)
    local a, b = GetPlayerPed(playerId), GetPlayerPed(otherId)
    if a == 0 or b == 0 or GetPlayerRoutingBucket(playerId) ~= GetPlayerRoutingBucket(otherId) then
        return false
    end
    return most <= 0 or #(GetEntityCoords(a) - GetEntityCoords(b)) <= most
end

local function waitOf(person)
    local wait = State.wait(person.identifier)
    return wait and { till = wait.till, why = wait.why } or nil
end

local function canCreate(person)
    if not State.on("create") then
        return nil
    end
    local list = book:of(person.identifier)
    return (#list == 0 or Config.OnePerType) and true or nil
end

--@ What the window shows first: the gangs of this player, one of them in full, and the rights of the council
local function first(person, gangId)
    local list = book:of(person.identifier)
    local gang, member = mine(person, gangId)
    if not gang and list[1] then
        gang, member = book.gangs[list[1].gang], list[1]
    end
    person.watch = person.watch or {}
    person.watch.own = gang and gang.id
    local ids = {}
    for i, m in ipairs(list) do
        ids[i] = { id = m.gang, name = book.gangs[m.gang].name }
    end
    return {
        own = gang and Views.own(gang, member) or nil, gangs = #ids > 1 and ids or nil, wait = waitOf(person), create = canCreate(person),
        council = Council.mask(Office.rights(person.source)), now = os.time(), admin = State.on("carLock") and Config.FrameworkIsAdmin(person.source) or nil,
        away = Market.parts(),
    }
end

local LOOK <const> = {}
local PAGES <const> = { board = true, council = true, story = true, rank = true }

function LOOK.open(person, page, gangId)
    if not Config.WhileDead and RavenHooks.blocks("IsDead", person.source) then
        return nil, "dead"
    end
    local allowed, why = RavenHooks.allow("CanOpen", person.source, PAGES[page] and page or "mine")
    if not allowed then
        return nil, why or "cannot"
    end
    person.watch = {}
    return first(person, gangId)
end

function LOOK.own(person, gangId)
    return first(person, gangId)
end

function LOOK.board(person, epoch, rev)
    if not State.on("board") and not Office.rights(person.source) then
        return nil, "cannot"
    end
    local council = Office.rights(person.source) ~= nil
    person.watch = person.watch or {}
    person.watch.board, person.watch.council = true, council
    return Views.board(epoch, rev, council)
end

function LOOK.history(person, gangId, group, before)
    local gang = book.gangs[gangId or 0]
    if not gang then
        return nil, "no_gang"
    end
    local _, me = mine(person, gangId)
    if not (me and State.can(gang, me, "history")) and Office.barred(person.source, "see") then
        return nil, "no_right"
    end
    if not State.on("history", gang) then
        return nil, "no_right"
    end
    return Office.page(gang.id, type(group) == "string" and group or nil, math.type(before) == "integer" and before or nil, not Office.barred(person.source, "see"))
end

--@ The client says who is around, the server looks whether they are and who can be asked
function LOOK.near(person, ids)
    local out = {}
    for i = 1, math.min(MOST_NEAR, type(ids) == "table" and #ids or 0) do
        local other = State.person(ids[i])
        if other and other ~= person and near(person.source, other.source, math.max(Config.Invite.distance, 1.0)) then
            out[#out + 1] = { id = other.source, name = other.name }
        end
    end
    return out
end

--@ Whose past somebody may read: their own, and the council that of everybody. what is "me", "member", "player" or "wait"
function LOOK.past(person, what, id)
    if not State.on("profile") then
        return nil, "cannot"
    end
    local identifier, name = person.identifier, person.name
    if what ~= "me" then
        local other
        if what == "member" then
            other = math.type(id) == "integer" and book.members[id]
        elseif what == "player" then
            other = State.person(id)
        elseif what == "wait" then
            identifier = Office.waitOf(id)
            other = identifier and { identifier = identifier, name = State.waits[identifier].name }
        end
        if not other then
            return nil, "no_member"
        end
        if other.identifier ~= person.identifier and Office.barred(person.source, "see") then
            local leads = false
            for _, member in ipairs(book:of(person.identifier)) do
                leads = leads or member.rank == 1
            end
            --@ A leader looks at somebody who stands there, not at everybody on the server
            if not (Config.LeaderSeesPast and leads and what == "player" and near(person.source, id, math.max(Config.Invite.distance, 1.0))) then
                return nil, "no_right"
            end
        end
        identifier, name = other.identifier, other.name
    end
    local out = {}
    for i, row in ipairs(Config.DatabasePast(identifier, 20)) do
        out[i] = {
            type = row.type, name = row.name, tag = row.tag, color = row.color, shape = row.shape, logo = State.kinds.of[row.type] and Views.logo(row) or nil,
            joined = row.joined, left = row.left_at, why = row.why, by = row.by_name, reason = row.reason ~= "" and row.reason or nil,
        }
    end
    local wait = State.wait(identifier)
    local now = {}
    for i, member in ipairs(book:of(identifier)) do
        local gang = book.gangs[member.gang]
        now[i] = { name = gang.name, tag = gang.tag, color = gang.color, shape = gang.shape, logo = Views.logo(gang), joined = member.joined, rank = Gangs.label(gang, member.rank) }
    end
    return { name = name, rows = out, now = now, wait = wait and { till = wait.till, why = wait.why, key = wait.key } or nil }
end

function LOOK.staff(person)
    local council = Office.rights(person.source) ~= nil
    if not council and not (Config.Council.public and State.on("council")) then
        return nil, "cannot"
    end
    return Office.staff(council)
end

function LOOK.office(person, gangId)
    local why = Office.barred(person.source, "see")
    if why then
        return nil, why
    end
    local gang = book.gangs[gangId or 0]
    person.watch = person.watch or {}
    person.watch.office = gang and gang.id
    if not gang then
        return nil, "no_gang"
    end
    return Views.office(gang)
end

local function listed(right, read)
    return function(person, ...)
        local why = Office.barred(person.source, right)
        if why then
            return nil, why
        end
        return read(...)
    end
end

--@ Everybody may look at stories. Open ones come at once, the others in pages
---@param gangId integer|nil Only the results of one gang
function LOOK.stories(person, over, last, gangId)
    if not State.on("story") then
        return nil, "cannot"
    end
    local out = { rows = {} }
    if over == true then
        local list
        list, out.more = Stories.over(math.type(gangId) == "integer" and { [gangId] = true } or nil, type(last) == "table" and math.type(last.at) == "integer" and math.type(last.id) == "integer" and last or nil)
        for i, story in ipairs(list) do
            out.rows[i] = Views.card(story)
        end
        return out
    end
    person.watch = person.watch or {}
    person.watch.story = true
    for _, story in pairs(State.ledger.open) do
        out.rows[#out.rows + 1] = Views.card(story)
    end
    return out
end

function LOOK.story(_, id)
    local story = State.on("story") and Stories.whole(id or 0)
    if not story then
        return nil, "no_story_here"
    end
    return Views.contract(story)
end

--@ The vehicles of a gang are for its members and the council. Admins see those of a gang that is gone too, to unlock them
---@return table|nil gang, string|nil why
local function garageOf(person, gangId)
    local gang = book.gangs[gangId or 0] or Config.FrameworkIsAdmin(person.source) and State.gone[gangId or 0]
    if not gang then
        return nil, "no_gang"
    end
    if not book:memberIn(person.identifier, gang.id) and not Config.FrameworkIsAdmin(person.source) and Office.barred(person.source, "see") then
        return nil, "no_right"
    end
    if not Cars.on(gang) then
        return nil, "no_garage"
    end
    return gang
end

function LOOK.cars(person, gangId)
    person.watch = person.watch or {}
    person.watch.cars = nil
    local gang, why = garageOf(person, gangId)
    if not gang then
        return nil, why
    end
    person.watch.cars = gang.id
    local rows, no = Cars.rows(gang, person.identifier)
    return rows and { rows = rows, most = Cars.room(gang) }, no
end

function LOOK.rides(person, gangId, plate, before)
    local gang, why = garageOf(person, gangId)
    if not gang or not State.on("carHistory", gang) or type(plate) ~= "string" then
        return nil, why or "cannot"
    end
    return Cars.history(gang, plate, math.type(before) == "integer" and before or nil)
end

--@ What this member could put in
function LOOK.choices(person, gangId)
    local gang, _, actor = asMember(person, gangId, "car_put", "cars")
    local why = not gang and "no_gang" or actor.may() or not Cars.on(gang) and "no_garage"
    if why then
        return nil, why
    end
    local lend, give, out = State.on("carLend", gang), State.on("carGive", gang), {}
    for i, car in ipairs(Config.GarageChoices(person.identifier)) do
        out[i] = {
            plate = car.plate, model = car.model, name = car.name, type = car.type, place = car.garageLabel, expires = car.expires,
            lend = lend and car.lend or nil, give = give and car.give or nil,
        }
    end
    return { rows = out }
end

--@ The vaults of a gang are for its members with the right, and the council looks at them
---@return table|nil gang, table|nil member nil for the council, string|nil why
local function vaultOf(person, gangId)
    local gang, member = mine(person, gangId)
    if member and not State.can(gang, member, "vault_open") then
        member = nil
    end
    if not member then
        gang = book.gangs[gangId or 0]
        if not gang then
            return nil, nil, "no_gang"
        end
        if Office.barred(person.source, "see") then
            return nil, nil, "no_right"
        end
    end
    if not Vaults.on(gang) then
        return nil, nil, "no_vault"
    end
    return gang, member
end

function LOOK.vaults(person, gangId)
    person.watch = person.watch or {}
    person.watch.vault = nil
    local gang, member, why = vaultOf(person, gangId)
    if not gang then
        return nil, why
    end
    person.watch.vault = gang.id
    return Vaults.rows(gang, member)
end

function LOOK.stored(person, gangId, key, before)
    local gang, member, why = vaultOf(person, gangId)
    if not gang then
        return nil, why
    end
    if not State.on("vaultHistory", gang) or not Vaults.shows(gang, member, key) then
        return nil, "no_right"
    end
    return Vaults.history(gang, key, math.type(before) == "integer" and before or nil)
end

--@ The shop and the welfare are for members, whatever their rights are
function LOOK.shop(person, gangId)
    local gang, member = mine(person, gangId)
    if not gang or not State.on("tickets", gang) then
        return nil, gang and "cannot" or "no_gang"
    end
    return Shops.page(gang, member)
end

function LOOK.welfare(person, gangId)
    person.watch = person.watch or {}
    person.watch.welfare = nil
    local gang, member = mine(person, gangId)
    if not gang or not State.on("welfare", gang) or Market.away("welfare") then
        return nil, gang and "cannot" or "no_gang"
    end
    person.watch.welfare = gang.id
    return Welfares.page(gang, member)
end

--@ Who took what out of the welfare store
function LOOK.taken(person, gangId, before)
    local gang = mine(person, gangId)
    if not gang or not State.on("welfare", gang) or not State.on("history", gang) then
        return nil, gang and "cannot" or "no_gang"
    end
    return Office.page(gang.id, "welfare", math.type(before) == "integer" and before or nil, false)
end

local function boardName(type)
    return (type == Ranking.PEOPLE or State.kinds.of[type or ""]) and type or nil
end

local function reads(person)
    return not Office.barred(person.source, "see")
end

---@param span integer|nil 0 for all months together, nothing for the one the board starts with
function LOOK.ranking(person, type, span, group)
    person.watch = person.watch or {}
    person.watch.rank = boardName(type)
    if not person.watch.rank then
        return nil, "cannot"
    end
    return Rankings.page(person.identifier, type, math.type(span) == "integer" and span or nil, group or nil)
end

function LOOK.rank_log(person, type, before)
    if not boardName(type) or not State.on("rankLog") and not reads(person) then
        return nil, "cannot"
    end
    return Rankings.log(type, math.type(before) == "integer" and before or nil, reads(person))
end

--@ What the places win, for everybody. Who can set them also gets the garage of a vehicle and how much is allowed
function LOOK.prizes(person, type)
    if not boardName(type) then
        return nil, "cannot"
    end
    local _, _, admin = Office.rights(person.source)
    return Rewards.prizes(type, not Office.barred(person.source, "prize") and { admin = admin } or nil)
end

function LOOK.rewards(person, type, before)
    if not boardName(type) then
        return nil, "cannot"
    end
    return Rewards.page(type, math.type(before) == "integer" and before or nil, reads(person))
end

--@ What waits for the gangs of this player, and for themselves
function LOOK.won(person)
    if not State.on("prizes") or Market.away("rewards") then
        return nil, "cannot"
    end
    local out = { rows = {} }
    local function add(rows, gang, may)
        for _, row in ipairs(rows) do
            row.gang, row.tag, row.may = gang and gang.id or nil, gang and gang.tag or nil, may
            out.rows[#out.rows + 1] = row
        end
    end
    for _, member in ipairs(book:of(person.identifier)) do
        local gang = book.gangs[member.gang]
        if State.on("prizes", gang) then
            add(Rewards.waiting(gang.type, gang.id), gang, State.can(gang, member, "reward_take"))
        end
    end
    add(Rewards.waiting(Rewards.holder(person.identifier)), nil, true)
    return out
end

LOOK.waits = listed("see", Office.waits)
LOOK.gone = listed("see", Office.gone)
LOOK.log = listed("log", function(before)
    return Office.page(nil, nil, math.type(before) == "integer" and before or nil, true)
end)

local ACT <const> = {}

function ACT.create(person, given)
    local make = Config.Create
    local free = false
    for _, name in ipairs(make.types or {}) do
        free = free or type(given) == "table" and given.type == name and State.kinds.of[name] ~= nil
    end
    if not State.on("create") or not free or not State.on("create", { type = given.type }) then
        return nil, "cannot"
    end
    local actor = { source = person.source, identifier = person.identifier, name = person.name }
    local kind = State.kinds.of[given.type]
    local fields = { type = given.type, name = given.name, tag = given.tag, color = given.color, shape = given.shape, logo = given.logo, tier = kind.tierOf[make.tier or ""] and make.tier or nil }
    return Gangs.create(actor, fields, person, { account = make.account, price = math.max(0, math.floor(tonumber(make.price) or 0)) })
end

function ACT.invite(person, gangId, otherId)
    local gang, me, actor = asMember(person, gangId, "invite", "invite")
    if not gang then
        return nil, "no_gang"
    end
    local other = State.person(otherId)
    local why = actor.may() or other == person and "yourself" or not other and "offline" or nil
    if why then
        return nil, why
    end
    if not near(person.source, other.source, Config.Invite.distance) then
        return nil, "too_far"
    end
    local now = GetGameTimer()
    local open = invites[other.source]
    if open and open.till > now then
        return nil, "asked_already"
    end
    local no = refused[other.identifier .. ":" .. gang.id]
    if no and now - no < AGAIN_MS then
        return nil, "said_no"
    end
    why = Stories.locked(actor, gang, "join") or Rules.join(gang, book:of(other.identifier), State.wait(other.identifier), Config.OnePerType, os.time()) or Gangs.unfit(State.kind(gang), other.source, actor) or (Rules.full(State.kinds, gang))
    if why then
        return nil, why
    end
    invites[other.source] = { gang = gang, by = me, actor = actor, till = now + Config.Invite.seconds * 1000 + 1000, identifier = other.identifier }
    TriggerClientEvent("raven_gangsystem:invited", other.source, Views.line(gang), person.name, Config.Invite.seconds)
    return true
end

function ACT.answer(person, yes)
    local open = invites[person.source]
    invites[person.source] = nil
    if not open or open.till < GetGameTimer() or open.identifier ~= person.identifier then
        return nil, "invite_over"
    end
    local from = open.actor.source
    local there = from and State.person(from) and State.person(from).identifier == open.actor.identifier
    if yes ~= true then
        local now = GetGameTimer()
        for key, at in pairs(refused) do
            if now - at >= AGAIN_MS then
                refused[key] = nil
            end
        end
        refused[person.identifier .. ":" .. open.gang.id] = now
        if there then
            Config.FrameworkNotify(from, "invite_no", "info", person.name)
        end
        return true
    end
    local id, why = Gangs.join(open.actor, open.gang, person)
    if not id and there then
        Config.FrameworkNotify(from, "invite_failed", "error", person.name)
    end
    return id and true or nil, why
end

function ACT.leave(person, gangId)
    local gang, me, actor = asMember(person, gangId, nil, "leave")
    if not gang then
        return nil, "no_gang"
    end
    return Gangs.take(actor, me, "left", nil, Config.Wait.leave)
end

local function onMember(right, feature, run)
    return function(person, gangId, n, ...)
        local gang, me, actor = asMember(person, gangId, right, feature)
        local member = memberOf(gang, n)
        if not member then
            return nil, gang and "no_member" or "no_gang"
        end
        return run(actor, me, member, ...)
    end
end

ACT.kick = onMember("kick", "kick", function(actor, me, member, reason)
    local may = actor.may
    function actor.may()
        return may() or not Rules.above(State.kind(member), me, member) and "too_high" or nil
    end
    return Gangs.take(actor, member, "kicked", reason, Config.Wait.kick)
end)
ACT.rank = onMember("rank", "promote", Gangs.rank)
ACT.reserve = onMember("reserve", "reserve", function(actor, me, member, on)
    return Gangs.reserve(actor, me, member, on == true)
end)

--@ Only the leader does these, no right gives them to somebody else
local function onlyLeader(actor, me)
    local may = actor.may
    function actor.may()
        return may() or me.rank ~= 1 and "only_leader" or nil
    end
    return actor
end

ACT.lead = onMember(nil, "promote", function(actor, me, member)
    return Gangs.lead(onlyLeader(actor, me), member)
end)

function ACT.notice(person, gangId, text)
    local gang, _, actor = asMember(person, gangId, "notice", "notice")
    if not gang then
        return nil, "no_gang"
    end
    return Gangs.notice(actor, gang, text)
end

function ACT.edit(person, gangId, given)
    local gang, _, actor = asMember(person, gangId, "edit")
    if not gang then
        return nil, "no_gang"
    end
    return Gangs.edit(actor, gang, given)
end

--@ The bytes of a logo do not go through an event, this answers with the ticket for its upload
function ACT.logo_ticket(person, gangId, big, small)
    local gang, _, actor = asMember(person, gangId, "edit", "logoUpload")
    if not gang then
        return nil, "no_gang"
    end
    return Logos.ticket(actor, gang, big, small)
end

function ACT.ask_back(person, gangId, field)
    local gang, _, actor = asMember(person, gangId, "edit")
    if not gang then
        return nil, "no_gang"
    end
    return Gangs.askBack(actor, gang, field)
end

function ACT.ranks(person, gangId, given)
    local gang, me, actor = asMember(person, gangId, nil, "ranks")
    if not gang then
        return nil, "no_gang"
    end
    return Gangs.ranks(onlyLeader(actor, me), gang, given)
end

function ACT.disband(person, gangId, tag)
    local gang, me, actor = asMember(person, gangId, nil, "disband")
    if not gang then
        return nil, "no_gang"
    end
    if tag ~= gang.tag then
        return nil, "bad_confirm"
    end
    return Gangs.disband(onlyLeader(actor, me), gang)
end

function ACT.car_put(person, gangId, plate, give)
    local gang, _, actor = asMember(person, gangId, "car_put", "cars")
    if not gang or type(plate) ~= "string" then
        return nil, "no_gang"
    end
    return Cars.put(actor, gang, plate, give == true)
end

function ACT.car_back(person, gangId, plate)
    local gang, _, actor = asMember(person, gangId, nil, "cars")
    if not gang then
        return nil, "no_gang"
    end
    return Cars.back(actor, gang, plate)
end

function ACT.car_rules(person, gangId, plate, given)
    local gang, _, actor = asMember(person, gangId, "car_rules", "cars")
    if not gang then
        return nil, "no_gang"
    end
    return Cars.rules(actor, gang, plate, given)
end

function ACT.car_lock(person, gangId, plate)
    local gang, _, actor = asMember(person, gangId, "car_lock", "cars")
    if not gang then
        return nil, "no_gang"
    end
    return Cars.lock(actor, gang, plate, true)
end

--@ No right of a rank or of the council does this
function ACT.car_unlock(person, gangId, plate)
    local gang = book.gangs[gangId or 0] or State.gone[gangId or 0]
    local actor = { source = person.source, identifier = person.identifier, name = person.name, council = true }
    function actor.may()
        return not Config.FrameworkIsAdmin(person.source) and "only_admin" or nil
    end
    if not gang then
        return nil, actor.may() or "no_gang"
    end
    return Cars.lock(actor, gang, plate, false)
end

function ACT.vault_open(person, gangId, key)
    local gang, me, actor = asMember(person, gangId, "vault_open", "vaultAnywhere")
    local why = not gang and "no_gang" or actor.may()
    if why then
        return nil, why
    end
    return Vaults.open(gang, me, key)
end

function ACT.ticket_trade(person, gangId, n, times)
    local gang, _, actor = asMember(person, gangId, "ticket_trade", "tickets")
    if not gang or Market.away("trade") then
        return nil, gang and "taken_over" or "no_gang"
    end
    return Shops.trade(actor, gang, n, times)
end

function ACT.shop_buy(person, gangId, n, times, to)
    local gang, _, actor = asMember(person, gangId, "shop_buy", "shop")
    if not gang or Market.away("shop") then
        return nil, gang and "taken_over" or "no_gang"
    end
    return Shops.buy(actor, gang, n, times, to or nil)
end

function ACT.welfare_sign(person, gangId)
    local gang, me, actor = asMember(person, gangId, nil, "welfare")
    if not gang or Market.away("welfare") then
        return nil, gang and "taken_over" or "no_gang"
    end
    return Welfares.sign(actor, gang, me)
end

function ACT.welfare_take(person, gangId, kind, name, count)
    local gang, me, actor = asMember(person, gangId, "welfare_take", "welfare")
    if not gang or Market.away("welfare") then
        return nil, gang and "taken_over" or "no_gang"
    end
    return Welfares.take(actor, gang, me, kind, name, count)
end

---@param gangId integer|false false for what the player won as a citizen
function ACT.reward_take(person, gangId, id)
    if Market.away("rewards") then
        return nil, "taken_over"
    end
    if not gangId then
        return Rewards.take({ source = person.source, identifier = person.identifier, name = person.name }, nil, id or 0)
    end
    local gang, _, actor = asMember(person, gangId, "reward_take", "prizes")
    if not gang then
        return nil, "no_gang"
    end
    return Rewards.take(actor, gang, id or 0)
end

function ACT.radio(person, gangId)
    local gang, _, actor = asMember(person, gangId, nil, "radio")
    local why = not gang and "no_gang" or actor.may()
    if why then
        return nil, why
    end
    return Together.join(person, gang)
end

--@ The council does not use its rights for itself: no gang, no place in one and no end of a wait. Admins may
local function notForSelf(person, actor, identifier)
    local may = actor.may
    function actor.may()
        local why = may()
        local _, _, admin = Office.rights(person.source)
        return why or identifier == person.identifier and not admin and not Config.Council.ownGang and "own_gang" or nil
    end
    return actor
end

--@ The council
function ACT.o_create(person, given, leaderId)
    local _, actor = asCouncil(person, nil, "create")
    local leader = State.person(leaderId)
    notForSelf(person, actor, leader and leader.identifier)
    local why = actor.may() or not leader and "offline" or nil
    if why then
        return nil, why
    end
    return Gangs.create(actor, given, leader)
end

local function onGang(right, run)
    return function(person, gangId, ...)
        local gang, actor = asCouncil(person, gangId, right)
        if not gang then
            return nil, actor.may() or "no_gang"
        end
        return run(actor, gang, ...)
    end
end

local function onTheirs(right, run)
    return onGang(right, function(actor, gang, n, ...)
        local member = memberOf(gang, n)
        if not member then
            return nil, actor.may() or "no_member"
        end
        return run(actor, member, ...)
    end)
end

--@ A grade can have single fields. Every one that is sent needs its right, and edit is the right for all of them and the rest
function ACT.o_edit(person, gangId, given)
    local gang, actor = asCouncil(person, gangId, Council.fields())
    if not gang then
        return nil, actor.may() or "no_gang"
    end
    local may = actor.may
    function actor.may()
        local why = may()
        for key in pairs(type(given) == "table" and given or {}) do
            why = why or Office.barred(person.source, { "edit", Council.field(key) }, gang)
        end
        return why
    end
    local why = actor.may()
    if why then
        return nil, why
    end
    return Gangs.edit(actor, gang, given)
end
ACT.o_logo_ticket = onGang({ "edit", "edit_logo" }, Logos.ticket)

---@param value string What the council saw, for the answer to be about that
function ACT.o_answer(person, gangId, field, yes, value)
    local gang, actor = asCouncil(person, gangId, field == "logo" and { "ask", "logo" } or "ask")
    if not gang then
        return nil, actor.may() or "no_gang"
    end
    return Gangs.answer(actor, gang, field, yes == true, value)
end
ACT.o_notice = onGang("edit", function(actor, gang)
    return Gangs.notice(actor, gang, "")
end)
function ACT.o_add(person, gangId, playerId)
    local gang, actor = asCouncil(person, gangId, "add")
    local other = State.person(playerId)
    if not gang or not other then
        return nil, actor.may() or gang and "offline" or "no_gang"
    end
    return Gangs.join(notForSelf(person, actor, other.identifier), gang, other)
end
ACT.o_kick = onTheirs("kick", function(actor, member, reason)
    return Gangs.take(actor, member, "kicked", reason, Config.Wait.kick)
end)
ACT.o_rank = onTheirs("rank", function(actor, member, to)
    return Gangs.rank(actor, nil, member, to)
end)
ACT.o_reserve = onTheirs("rank", function(actor, member, on)
    return Gangs.reserve(actor, nil, member, on == true)
end)
ACT.o_lead = onTheirs("rank", Gangs.lead)
ACT.o_protect = onGang("protect", function(actor, gang, till)
    if not State.on("protect", gang) then
        return nil, "cannot"
    end
    return Gangs.protect(actor, gang, till ~= false and till or nil)
end)
ACT.o_disband = onGang("disband", function(actor, gang, tag)
    if tag ~= gang.tag then
        return nil, "bad_confirm"
    end
    --@ Nor out of a story their own gang is in
    local may = actor.may
    function actor.may()
        local why = may()
        for _, story in pairs(State.ledger:of(gang.id).open) do
            why = why or Office.barred(actor.source, "disband", State.known(story.a == gang.id and story.b or story.a))
        end
        return why
    end
    return Gangs.disband(actor, gang)
end)

function ACT.o_restore(person, gangId)
    local _, actor = asCouncil(person, nil, "restore")
    local gang = State.gone[gangId or 0]
    if not gang then
        return nil, actor.may() or "no_gang"
    end
    --@ Somebody who was in it does not bring back their own gang either
    local may = actor.may
    function actor.may()
        local why = may()
        local _, _, admin = Office.rights(person.source)
        if why or admin or Config.Council.ownGang then
            return why
        end
        for _, m in ipairs(State.decode(gang.roster) or {}) do
            if m.identifier == person.identifier then
                return "own_gang"
            end
        end
    end
    return Gangs.restore(actor, gang.id)
end

function ACT.o_wait(person, key)
    local _, actor = asCouncil(person, nil, "wait")
    local identifier = Office.waitOf(key)
    if not identifier then
        return nil, actor.may() or "no_wait"
    end
    return Gangs.clearWait(notForSelf(person, actor, identifier), identifier)
end

--@ The council and one board. What touches all of it is not for somebody who stands on it themselves
---@param holder integer|nil Only this gang or citizen
local function asKeeper(person, right, type, holder)
    local actor = { source = person.source, identifier = person.identifier, name = person.name, council = true }
    local _, _, admin = Office.rights(person.source)
    actor.admin = admin
    function actor.may()
        local why = Office.barred(person.source, right, holder and type ~= Ranking.PEOPLE and book.gangs[holder] or nil)
        if why or actor.admin or Config.Council.ownGang then
            return why
        end
        local own = Rankings.mine(person.identifier, type)
        return own and (not holder or holder == own) and "own_gang" or nil
    end
    return actor
end

--@ Who it is for: a line of the board, or for a citizen also the id of a player who is here
---@return fun(): integer|nil, string|nil
local function finder(type, given)
    return function()
        if type ~= Ranking.PEOPLE or not given.player then
            return math.type(given.id) == "integer" and given.id or nil
        end
        local other = State.person(given.player)
        if not other then
            return nil, "offline"
        end
        if #book:of(other.identifier) > 0 then
            return nil, "in_gang"
        end
        local someone = Rankings.settle(other.identifier, other.name)
        return someone and someone.id, not someone and "failed" or nil
    end
end

--@ A player id can be the council member, who is on no board before the first points
local function forOne(person, right, type, given)
    local actor = asKeeper(person, right, type, math.type(given.id) == "integer" and given.id or 0)
    if type == Ranking.PEOPLE and given.player == person.source then
        return notForSelf(person, actor, person.identifier)
    end
    return actor
end

---@param given table { id or player, points, group, reason }
function ACT.o_points(person, board, given)
    if not boardName(board) or type(given) ~= "table" then
        return nil, "failed"
    end
    return Rankings.add(forOne(person, "points", board, given), board, finder(board, given), given.points, given.group, given.reason)
end

---@param given table { id, group, ever, reason } Without id it is the whole board
function ACT.o_reset(person, board, given)
    if not boardName(board) or type(given) ~= "table" or given.id ~= nil and not Goods.whole(given.id, 1) then
        return nil, "failed"
    end
    return Rankings.reset(asKeeper(person, "reset", board, given.id), board, given.id or 0, given.group or nil, given.ever == true, given.reason)
end

---@param given table[]|false false goes back to the config
function ACT.o_prizes(person, board, given)
    if not boardName(board) or given ~= false and type(given) ~= "table" then
        return nil, "failed"
    end
    local actor = asKeeper(person, "prize", board)
    local why = actor.may()
    if why then
        return nil, why
    end
    return Rewards.set(actor, board, given)
end

---@param given table { id or player, goods, reason }
function ACT.o_reward(person, board, given)
    if not boardName(board) or type(given) ~= "table" or type(given.goods) ~= "table" then
        return nil, "failed"
    end
    local actor = forOne(person, "prize", board, given)
    local why = actor.may()
    if why then
        return nil, why
    end
    return Rewards.give(actor, board, finder(board, given), given.goods, given.reason)
end

--@ The council of a story, which is in neither of the two gangs
local function asJudge(person, right, a, b)
    local actor = { source = person.source, identifier = person.identifier, name = person.name, council = true }
    function actor.may()
        if not State.on("story") then
            return "cannot"
        end
        return Office.barred(person.source, right, a and State.known(a)) or Office.barred(person.source, right, b and State.known(b))
    end
    return actor
end

function ACT.s_new(person, a, b, given)
    return Stories.create(asJudge(person, "story", a, b), book.gangs[a or 0], book.gangs[b or 0], given)
end

local function onStory(right, run)
    return function(person, id, ...)
        local story = math.type(id) == "integer" and State.ledger:find(id)
        local actor = asJudge(person, right, story and story.a, story and story.b)
        if not story then
            return nil, actor.may() or "no_story_here"
        end
        return run(actor, id, ...)
    end
end

ACT.s_edit = onStory("story", Stories.edit)

local MOVES <const> = { start = Story.RUNNING, pause = Story.PAUSED, finish = Story.ENDED, cancel = Story.CANCELLED }
ACT.s_move = onStory("story", function(actor, id, to)
    if not MOVES[to] then
        return nil, "failed"
    end
    return Stories.move(actor, id, MOVES[to])
end)

--@ seen are the points they looked at, so two of the council at once do not count the same fight twice
ACT.s_score = onStory("score", function(actor, id, points, seen)
    if type(points) ~= "table" or type(seen) ~= "table" then
        return nil, "bad_score"
    end
    return Stories.score(actor, id, function(story)
        if seen[1] ~= story.sa or seen[2] ~= story.sb then
            return nil, nil, "score_changed"
        end
        return points[1], points[2]
    end)
end)

--@ Each request has a number of the client, the answer goes back with it: a value, or false and why
local function serve(name, list, payload)
    Config.FrameworkEvent("raven_gangsystem:" .. name, Config.Rates[name], payload, function(playerId, id, what, ...)
        local run = type(what) == "string" and list[what]
        local person = State.person(playerId)
        if math.type(id) ~= "integer" or not run then
            return
        end
        if not State.ready or not person then
            return TriggerClientEvent("raven_gangsystem:answer", playerId, id, false, notice.id("failed"))
        end
        if not State.on("window") then
            return TriggerClientEvent("raven_gangsystem:answer", playerId, id, false, notice.id("cannot"))
        end
        local ok, value, why = pcall(run, person, ...)
        if not ok then
            Console.error("events", "%s of %s failed: %s", what, person.name, tostring(value))
            value, why = nil, "failed"
        end
        if why == "no_council" and not value then
            Office.report(person, what)
        end
        --@ The first board of a big server is some 50 kB, which goes out in pieces beside everything else
        if value and (what == "board" or what == "stories" or what == "ranking") and #value.rows > 60 then
            return TriggerLatentClientEvent("raven_gangsystem:answer", playerId, BOARD_BPS, id, value)
        end
        TriggerClientEvent("raven_gangsystem:answer", playerId, id, value or false, not value and (notice.id(why) or why) or nil)
    end)
end

serve("look", LOOK, { args = 6, string = 64, depth = 2, entries = 40 })
--@ The page of the ranks sends every right of every rank, the notice is the longest text
local widest = 0
for _, kind in ipairs(State.kinds.list) do
    widest = math.max(widest, #kind.ranks)
end
serve("act", ACT, {
    args = 6, string = math.max(1024, Config.NoticeLength * 4 + 64), depth = 4,
    --@ A list of prizes is the other long one
    entries = math.max(State.on("prizes") and 600 or 120, (widest + 1) * (#State.kinds.rights + 3) + 10),
})

RegisterNetEvent("raven_gangsystem:close", function()
    local person = State.person(source)
    if person then
        person.watch = nil
    end
end)

local function arrive(playerId)
    local person = State.arrive(playerId)
    if not person or not State.ready then
        return
    end
    for _, member in ipairs(book:of(person.identifier)) do
        member.source = playerId
        if member.name ~= person.name or member.sex ~= person.sex then
            member.name, member.sex = person.name, person.sex
            Config.DatabaseMemberName(member.id, person.name, person.sex)
        end
        Clock.seen(member)
        Views.member(book.gangs[member.gang], member)
    end
    Views.mine(person)
    Rankings.arrive(person)
    Wishes.arrive(person)
    Cards.settle(person.identifier)
end

local function gone(playerId)
    local person = State.leave(playerId)
    invites[playerId] = nil
    Together.left(playerId)
    if not person then
        return
    end
    for _, member in ipairs(book:of(person.identifier)) do
        if member.source == playerId then
            member.source, member.seen = nil, os.time()
            Clock.seen(member)
            Views.member(book.gangs[member.gang], member)
        end
    end
end

AddEventHandler(Config.EventRoute.playerLoaded, function(playerId)
    arrive(tonumber(playerId))
end)

AddEventHandler(Config.EventRoute.playerDropped, function(playerId)
    gone(tonumber(playerId))
end)

AddEventHandler("playerDropped", function()
    gone(source)
end)

AddEventHandler("txAdmin:events:serverShuttingDown", Clock.stop)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() then
        Clock.stop()
    end
end)

Config.DatabaseReady(function()
    for _, text in ipairs(State.problems) do
        Console.warning("config", "%s", text)
    end
    local ok, err = pcall(function()
        Config.DatabaseCreate()
        Config.DatabaseSlots(Config.OnePerType == true)
        State.load()
        Wishes.load()
        Stories.load()
        Cars.load()
        Cars.start()
        Vaults.load()
        Rewards.load()
        Stores.load()
        Welfares.load()
        Rankings.load()
        Rewards.read()
        State.ready = true
    end)
    if not ok then
        State.ready = false
        return Console.error("start", "the gangs could not be read, nobody can change one: %s", tostring(err))
    end
    Views.start()
    Vaults.start()
    Together.start()
    for _, playerId in ipairs(Config.FrameworkPlayers()) do
        arrive(playerId)
    end
    Clock.plan()
    Clock.clean()
    State.tell("ready")
end)
