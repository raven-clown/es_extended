Gangs = {}

--@ Every change of a gang, the same for members, the council and scripts. Each returns a value, or nil and the key of a text.
--@ actor = { source, identifier, name, council, script, may }. may() says why somebody may not do this, it is asked again when it is
--@ their turn, because rights can change while they wait

local State, Views, Cards, Stories, Cars, Vaults, Logos, Wishes = GangState, GangViews, GangCards, GangStories, GangCars, GangVaults, GangLogos, GangWishes
local Kinds, Rules, Text, Deeds = GangKinds, GangRules, GangText, GangDeeds
local book, kinds, change = State.book, State.kinds, State.change

local function may(actor)
    return actor.may and actor.may() or nil
end

local function alive(gang)
    return book.gangs[gang.id] ~= gang and "no_gang" or nil
end

--@ A player who left or changed the character while a question was open
local function elsewhere(who)
    return who.source and (State.person(who.source) or {}).identifier ~= who.identifier and "offline" or nil
end

local function present(member)
    return book.members[member.id] ~= member and "no_member" or nil
end

local function tellMembers(gang, kind, key, except, ...)
    if not Config.Tell[kind] then
        return
    end
    for _, member in pairs(gang.members) do
        if member.source and member.source ~= except then
            Config.FrameworkNotify(member.source, key, "info", ...)
        end
    end
end

local function brief(member)
    local person = State.personOf(member.identifier)
    if person then
        Views.mine(person)
    end
end

local function everyBrief(gang)
    for _, member in pairs(gang.members) do
        brief(member)
    end
end

--@ Each reads one field a window, a script or the council sent. nil and why when it is not allowed as it is
local READ <const> = {}

function READ.name(value)
    return Text.clean(value, Config.Name.least, Config.Name.most), "bad_name"
end

function READ.tag(value)
    return Text.tag(value, Config.Tag.least, Config.Tag.most), "bad_tag"
end

function READ.color(value, gang)
    local color = Text.color(value)
    if State.on("colorOwn", gang) then
        return color, "bad_look"
    end
    for _, allowed in ipairs(Config.Colors) do
        if color and Text.color(allowed) == color then
            return color
        end
    end
    return nil, "bad_look"
end

function READ.shape(value)
    for _, allowed in ipairs(Config.Shapes) do
        if value == allowed then
            return allowed
        end
    end
    return nil, "bad_look"
end

--@ An empty one takes it away
function READ.logo(value, gang)
    if value == "" then
        return false
    elseif GangLogo.name(value) then
        return State.on("logoUpload", gang) and gang.id and Logos.own(value, gang) and value or nil, "logo_again"
    elseif type(value) == "string" and value:find("://", 1, true) then
        if not State.on("logoLink", gang) then
            return nil, "bad_link"
        end
        return Text.link(value, Config.LogoHosts)
    end
    for _, file in ipairs(Config.Logos) do
        if value == file then
            return file
        end
    end
    return nil, "bad_look"
end

--@ Why somebody may not change this field, whatever they want it to be. Scripts change every one
---@param gang table One without an id is being founded
local function locked(actor, gang, field)
    if actor.script then
        return nil
    end
    local rule = State.fields(gang)[field]
    if not gang.id and (field == "name" or field == "tag") then
        return nil
    elseif rule.by == "nobody" then
        return "field_nobody"
    elseif actor.council then
        return nil
    elseif rule.by ~= "gang" then
        return "field_council"
    end
    --@ There is no account to pay from yet, and nobody to say yes for
    return not gang.id and (rule.price or rule.ask) and "field_later" or nil
end

--@ Reads name, tag, badge and logo. Only what is there is read, and one that is not allowed refuses all of it
---@return table|nil fields, string|nil why
local function readFields(given, gang, actor)
    if type(given) ~= "table" then
        return nil, "failed"
    end
    local out = {}
    for _, field in ipairs(GangFields.LIST) do
        if given[field] ~= nil and (field ~= "logo" or State.on("logo", gang)) then
            local why = locked(actor, gang, field)
            if why then
                return nil, why
            end
            local value, wrong = READ[field](given[field], gang)
            if value == nil then
                return nil, wrong
            end
            out[field] = value
        end
    end
    return out
end

local function readMost(value)
    if value == nil or value == false then
        return nil
    end
    return math.type(value) == "integer" and value >= 1 and value <= 1000 and value or nil, not (math.type(value) == "integer" and value >= 1 and value <= 1000)
end

---@param leader table { identifier, name, source, sex }
---@param pay table|nil { account, price } taken from the leader
---@return integer|nil id
function Gangs.create(actor, given, leader, pay)
    if type(given) ~= "table" then
        return nil, "failed"
    end
    local kind = kinds.of[given.type]
    if not kind then
        return nil, "bad_type"
    end
    local tier = given.tier or kind.tiers[#kind.tiers].name
    if not kind.tierOf[tier] then
        return nil, "bad_tier"
    end
    local plan = { type = kind.name, tier = tier, marks = {} }
    local fields, why = readFields({
        name = given.name or "", tag = given.tag or "", color = given.color, shape = given.shape, logo = given.logo ~= "" and given.logo or nil,
    }, plan, actor)
    if not fields then
        return nil, why
    end
    --@ The rest is as the config has it first, until whoever may change it does
    fields.color = fields.color or READ.color(Config.Colors[1], plan)
    fields.shape = fields.shape or Config.Shapes[1]
    local most, wrong = readMost(given.most)
    if wrong then
        return nil, "bad_most"
    end
    for name, value in pairs(fields) do
        plan[name] = value or nil
    end
    plan.most = most

    local function check()
        local no = may(actor)
        if no then
            return no
        end
        if kind.most and (book.kinds[kind.name] or 0) >= kind.most then
            return "type_full"
        end
        return book:taken(plan.name, plan.tag)
            or Rules.join({ type = kind.name }, book:of(leader.identifier), State.wait(leader.identifier), Config.OnePerType, os.time(), (actor.council and Config.Council.skipWait) or actor.script ~= nil)
            or Gangs.unfit(kind, leader.source, actor)
            or elsewhere(leader)
    end
    return change(check, function()
        local ok, reason = RavenHooks.allow("WillName", State.actor(actor), plan.name, plan.tag)
        if not ok then
            return false, reason
        end
        return RavenHooks.allow("WillCreate", State.actor(actor), plan)
    end, function()
        local now = os.time()
        if pay and pay.price > 0 and not (leader.source and Config.FrameworkPay(leader.source, pay.account, pay.price, "gang founded")) then
            return nil, "no_money"
        end
        plan.created = now
        local gangId, memberId
        local member = { identifier = leader.identifier, name = leader.name, sex = leader.sex, rankName = kind.ranks[1].name, reserve = false, joined = now, seen = now }
        local ok, err = pcall(function()
            gangId = Config.DatabaseAddGang(plan)
            member.gang = gangId
            memberId = gangId and Config.DatabaseAddMember(member, State.slot(plan))
        end)
        if not memberId then
            if gangId then
                pcall(Config.DatabaseUndoGang, gangId)
            end
            if pay and pay.price > 0 then
                Config.FrameworkRefund(leader.source, pay.account, pay.price, "gang not founded")
            end
            Console.error("gangs", "%s could not be founded: %s", plan.name, ok and "the leader is in a gang already" or tostring(err))
            return nil, "failed"
        end
        plan.id = gangId
        local gang = book:addGang(plan)
        member.id, member.rank, member.type, member.rankName = memberId, 1, kind.name, nil
        --@ Somebody can leave the server while the database answers
        member.source = (State.personOf(leader.identifier) or {}).source
        book:addMember(member)
        if not actor.council and not actor.script then
            Wishes.founded(gang)
        end
        State.write("created", gang, actor, { target = leader.name, player = leader.identifier, after = gang.tier, title = "Gang created", log = "created" })
        Views.head(gang)
        brief(member)
        Cards.settle(leader.identifier)
        if leader.source and leader.source ~= actor.source then
            Config.FrameworkNotify(leader.source, "you_lead", "success", gang.name)
        end
        local info = State.info(gang)
        State.tell("created", info)
        State.tell("joined", info, leader.identifier, leader.source)
        RavenHooks.run("Created", info, State.actor(actor))
        return gang.id
    end)
end

--@ The conditions of a type. Somebody who is not here can not be looked at, only a script takes them in
function Gangs.unfit(kind, playerId, actor)
    if actor.script or actor.council and Config.Council.skipRequire then
        return nil
    end
    if kind.closed then
        return "not_fit"
    end
    if not kind.require then
        return nil
    end
    if not playerId then
        return "offline"
    end
    local rest = {}
    for key, value in pairs(kind.require) do
        if key ~= "sex" then
            rest[key] = value
        end
    end
    if kind.require.sex and Config.FrameworkSex(playerId) ~= kind.require.sex or next(rest) and not Config.FrameworkFits(playerId, rest) then
        return "not_fit"
    end
end

---@param who table { identifier, name, source, sex }
function Gangs.join(actor, gang, who)
    local kind = State.kind(gang)
    local skip = actor.script ~= nil or actor.council and Config.Council.skipWait
    local reserve
    local function check()
        local no = alive(gang) or may(actor) or Rules.join(gang, book:of(who.identifier), State.wait(who.identifier), Config.OnePerType, os.time(), skip) or Gangs.unfit(kind, who.source, actor)
        if no then
            return no
        end
        no = elsewhere(who) or Stories.locked(actor, gang, "join")
        if no then
            return no
        end
        no, reserve = Rules.full(kinds, gang)
        return no
    end
    return change(check, function()
        return RavenHooks.allow("WillJoin", State.info(gang), who.identifier, who.source, State.actor(actor))
    end, function()
        local now = os.time()
        local member = {
            identifier = who.identifier, gang = gang.id, type = gang.type, name = who.name, sex = who.sex, rank = #kind.ranks, rankName = kind.ranks[#kind.ranks].name,
            reserve = reserve, joined = now, by = actor.name, seen = now,
        }
        member.id = Config.DatabaseAddMember(member, State.slot(gang))
        if not member.id then
            return nil, "in_other"
        end
        member.rankName, member.source = nil, (State.personOf(who.identifier) or {}).source
        book:addMember(member)
        State.write(actor.council and "added" or "joined", gang, actor, { target = who.name, player = who.identifier, title = "Joined a gang", log = "joined" })
        Views.head(gang)
        Views.member(gang, member)
        brief(member)
        Cards.settle(who.identifier)
        tellMembers(gang, "joined", "has_joined", who.source, who.name, gang.name)
        if who.source then
            Config.FrameworkNotify(who.source, "you_joined", "success", gang.name)
        end
        local info = State.info(gang)
        State.tell("joined", info, who.identifier, who.source)
        RavenHooks.run("Joined", info, who.identifier, who.source, State.actor(actor))
        return member.id
    end)
end

--@ why is "left" or "kicked"
function Gangs.take(actor, member, why, reason, days)
    local gang = book.gangs[member.gang]
    if not gang then
        return nil, "no_gang"
    end
    reason = reason ~= nil and reason ~= "" and Text.clean(reason, 1, Config.ReasonLength) or nil
    return change(function()
        return alive(gang) or present(member) or may(actor) or (member.rank == 1 and (why == "left" and "leader_stays" or "is_leader") or nil) or Stories.locked(actor, gang, "leave")
    end, function()
        return RavenHooks.allow("WillLeave", State.info(gang), member.identifier, why, State.actor(actor))
    end, function()
        local now = os.time()
        local till = State.on("wait", gang) and Rules.waitTill(days, now) or nil
        if not Config.DatabaseTakeMember(member, { at = now, why = Deeds.why(why), by = actor.name, reason = reason, wait = till }) then
            return nil, "failed"
        end
        book:dropMember(member)
        Cars.left(gang, member.identifier)
        State.setWait(member.identifier, { till = till, gang = gang.id, at = now, why = Deeds.why(why), name = member.name })
        State.write(why, gang, actor, { target = member.name, player = member.identifier, after = reason, reason = reason, title = why == "left" and "Left a gang" or "Taken out of a gang", log = "left" })
        Views.head(gang)
        Views.member(gang, member)
        brief(member)
        Cards.settle(member.identifier)
        tellMembers(gang, "left", why == "left" and "has_left" or "was_kicked", nil, member.name, gang.name)
        if member.source and why ~= "left" then
            Config.FrameworkNotify(member.source, reason and "you_out_why" or "you_out", "info", gang.name, reason)
        end
        local info = State.info(gang)
        State.tell("left", info, member.identifier, member.source, why)
        RavenHooks.run("Left", info, member.identifier, member.source, why, State.actor(actor))
        return true
    end)
end

---@param me table|nil The member who does it, nil for the council and scripts
function Gangs.rank(actor, me, member, to)
    local gang = book.gangs[member.gang]
    if not gang then
        return nil, "no_gang"
    end
    local kind = State.kind(gang)
    return change(function()
        return alive(gang) or present(member) or may(actor) or Rules.rank(kind, me, member, to)
    end, nil, function()
        local before = member.rank
        if not Config.DatabaseSetMember(member.id, kind.ranks[to].name, member.reserve) then
            return nil, "failed"
        end
        book:setRank(member, to)
        Gangs.moved(actor, gang, member, "rank", Gangs.label(gang, before), Gangs.label(gang, to))
        return true
    end)
end

--@ The name players read, also for one the leader changed
function Gangs.label(gang, rank)
    local entry = State.kind(gang).ranks[rank]
    local own = Rules.own(kinds, gang, entry.name)
    return own and own.label or entry.label
end

function Gangs.moved(actor, gang, member, what, before, after)
    State.write(what, gang, actor, { target = member.name, player = member.identifier, before = before, after = after, title = "Rank changed", log = "rank" })
    Views.member(gang, member)
    brief(member)
    if Config.Tell.rank and member.source and member.source ~= actor.source then
        Config.FrameworkNotify(member.source, member.reserve and "you_reserve" or "your_rank", "info", gang.name, Gangs.label(gang, member.rank))
    end
    local info = State.info(gang)
    State.tell("rankChanged", info, member.identifier, member.source, member.rank, member.reserve)
    RavenHooks.run("RankChanged", info, member.identifier, member.source, member.rank, member.reserve, State.actor(actor))
end

function Gangs.reserve(actor, me, member, on)
    local gang = book.gangs[member.gang]
    if not gang then
        return nil, "no_gang"
    end
    local kind = State.kind(gang)
    return change(function()
        local no = alive(gang) or present(member) or may(actor)
        if no then
            return no
        end
        if member.rank == 1 then
            return "is_leader"
        end
        if member.reserve == on then
            return "same"
        end
        if me and not Rules.above(kind, me, member) then
            return "too_high"
        end
        local members, spare = Rules.room(kinds, gang)
        if on and gang.spare >= spare or not on and gang.main >= members then
            return "full"
        end
    end, nil, function()
        local last = #kind.ranks
        if not Config.DatabaseSetMember(member.id, kind.ranks[last].name, on) then
            return nil, "failed"
        end
        book:setRank(member, last)
        book:setReserve(member, on)
        Gangs.moved(actor, gang, member, on and "reserve" or "main")
        Views.head(gang)
        return true
    end)
end

--@ The old leader takes the rank below
function Gangs.lead(actor, member)
    local gang = book.gangs[member.gang]
    if not gang then
        return nil, "no_gang"
    end
    local kind = State.kind(gang)
    return change(function()
        local no = alive(gang) or present(member) or may(actor)
        if no then
            return no
        end
        if member.rank == 1 then
            return "same"
        end
        local members = Rules.room(kinds, gang)
        return member.reserve and gang.main >= members and "full" or nil
    end, nil, function()
        local old = gang.leader
        if not Config.DatabaseSetLeader(old and old.id, kind.ranks[2].name, member.id, kind.ranks[1].name) then
            return nil, "failed"
        end
        if old then
            book:setRank(old, 2)
        end
        if member.reserve then
            book:setReserve(member, false)
        end
        book:setRank(member, 1)
        State.write("leader", gang, actor, { target = member.name, player = member.identifier, before = old and old.name, after = member.name, title = "New leader", log = "leader" })
        Views.head(gang)
        for _, one in ipairs({ member, old }) do
            Views.member(gang, one)
            brief(one)
            local info = State.info(gang)
            State.tell("rankChanged", info, one.identifier, one.source, one.rank, false)
            RavenHooks.run("RankChanged", info, one.identifier, one.source, one.rank, false, State.actor(actor))
        end
        if member.source and member.source ~= actor.source then
            Config.FrameworkNotify(member.source, "you_lead", "success", gang.name)
        end
        return true
    end)
end

function Gangs.notice(actor, gang, text)
    local clean = text ~= "" and Text.clean(text, 1, Config.NoticeLength) or nil
    if text ~= "" and not clean then
        return nil, "bad_notice"
    end
    return change(function()
        return alive(gang) or may(actor)
    end, nil, function()
        local now = os.time()
        if not Config.DatabaseSetGang(gang.id, { { "notice", clean }, { "notice_by", clean and actor.name }, { "notice_at", clean and now } }) then
            return nil, "failed"
        end
        gang.notice = clean and { text = clean, by = actor.name, at = now } or nil
        State.write("notice", gang, actor, { after = clean })
        Views.head(gang)
        return true
    end)
end

function Gangs.ranks(actor, gang, given)
    return change(function()
        return alive(gang) or may(actor)
    end, nil, function()
        local kind = State.kind(gang)
        local ranks = Rules.readRanks(kinds, gang, given, function(label)
            return Text.clean(label, 1, 20)
        end, function(right)
            return Kinds.has(kinds, right, kind, Kinds.tier(kind, gang.tier), State.runs)
        end)
        if not Config.DatabaseSetGang(gang.id, { { "ranks", State.packRanks(ranks) } }) then
            return nil, "failed"
        end
        gang.ranks = ranks
        State.write("rights", gang, actor, {})
        Views.head(gang)
        for _, member in pairs(gang.members) do
            Views.member(gang, member)
        end
        State.tell("changed", State.info(gang), { ranks = true })
        return true
    end)
end

--@ What the history keeps of something that waits, or waited. A colour, a badge and a logo have no text
local function wish(field, value, title, target)
    return { target = target, before = field ~= "logo" and field or nil, after = (field == "name" or field == "tag") and value or nil, title = title }
end

--@ Everybody who sees the gang sees it as it is now
local function shown(gang)
    Views.head(gang)
    for _, story in pairs(State.ledger:of(gang.id).open) do
        Views.story(story)
    end
    everyBrief(gang)
end

--@ Name, tag, badge and logo, and for the council tier, how many members fit in, and marks
---@param given table { name, tag, color, shape, logo, tier, most, marks = { name, ... } }
function Gangs.edit(actor, gang, given)
    local high = actor.council or actor.script ~= nil
    local fields, why = readFields(given, gang, actor)
    if not fields then
        return nil, why
    elseif not high and (given.tier ~= nil or given.most ~= nil or given.marks ~= nil) then
        return nil, "field_council"
    end
    local kind = State.kind(gang)
    local wanted = {}
    if high then
        if given.tier ~= nil then
            if not kind.tierOf[given.tier] then
                return nil, "bad_tier"
            end
            wanted.tier = given.tier
        end
        if given.most ~= nil then
            local most, wrong = readMost(given.most)
            if wrong then
                return nil, "bad_most"
            end
            wanted.most = most or false
        end
        if given.marks ~= nil and State.on("marks", gang) then
            local marks = {}
            for _, name in ipairs(type(given.marks) == "table" and given.marks or {}) do
                if type(name) == "string" and Config.Marks[name] then
                    marks[name] = true
                end
            end
            --@ One that left the config stays, it comes back with the config
            for name in pairs(gang.marks) do
                if not Config.Marks[name] then
                    marks[name] = true
                end
            end
            wanted.marks = marks
        end
    end

    local function sorted(marks)
        local out = {}
        for name in pairs(marks) do
            out[#out + 1] = name
        end
        table.sort(out)
        return out
    end

    --@ { { column, new value, what of the history, old text, new text }, ... }
    ---@param asks table<string, any> What goes to the council first is no change yet
    local function differences(asks)
        local out = {}
        local look
        for _, name in ipairs({ "name", "tag" }) do
            if fields[name] and fields[name] ~= gang[name] and not asks[name] then
                out[#out + 1] = { name, fields[name], name, gang[name], fields[name] }
            end
        end
        for _, name in ipairs({ "color", "shape", "logo" }) do
            if fields[name] ~= nil and (fields[name] or nil) ~= gang[name] and not asks[name] then
                out[#out + 1] = { name, fields[name] or nil, not look and "look" or nil }
                look = true
            end
        end
        if wanted.tier and wanted.tier ~= gang.tier then
            out[#out + 1] = { "tier", wanted.tier, "tier", gang.tier, wanted.tier }
        end
        if wanted.most ~= nil and (wanted.most or nil) ~= gang.most then
            out[#out + 1] = { "most", wanted.most or nil, "most", gang.most and tostring(gang.most), wanted.most and tostring(wanted.most) }
        end
        if wanted.marks then
            local before, after = table.concat(sorted(gang.marks), ", "), table.concat(sorted(wanted.marks), ", ")
            if before ~= after then
                out[#out + 1] = { "marks", json.encode(sorted(wanted.marks)), "marks", before, after }
            end
        end
        return out
    end

    --@ buys: what a member changes now, with its price and days. asks: what goes to the council first. A logo that is taken off is in
    --@ neither, that is free. hours: something Config.EditHours counts for
    local list, buys, asks, hours, bill
    return change(function()
        local no = alive(gang) or may(actor)
        if no then
            return no
        end
        --@ The hook can wait, and the file can be gone by then
        if GangLogo.name(fields.logo) and not Logos.own(fields.logo, gang) then
            return "logo_again"
        end
        --@ Looked at again in turn, the council can have given the gang another tier
        local rules, all = State.fields(gang), {}
        buys, asks = {}, {}
        for field, value in pairs(high and {} or fields) do
            no = no or locked(actor, gang, field)
            if value and value ~= gang[field] then
                (rules[field].ask and asks or buys)[field] = value
            end
        end
        if no then
            return no
        end
        list = differences(asks)
        --@ What waits already is not asked for again
        for field, value in pairs(asks) do
            if value == Wishes.wanted(gang, field) then
                asks[field] = nil
            end
        end
        if #list == 0 and not next(asks) then
            return "same"
        end
        for _, field in ipairs(GangFields.LIST) do
            all[field] = asks[field] or buys[field]
            if all[field] and Wishes.till(gang, field) then
                return "field_wait"
            end
        end
        no = Wishes.short(gang, GangFields.bill(rules, all), actor) or next(asks) and Wishes.lately(actor.identifier) >= Config.Logo.hourly and "ask_often" or nil
        if no then
            return no
        end
        bill = GangFields.bill(rules, buys)
        hours = false
        for _, entry in ipairs(high and {} or list) do
            hours = hours or not buys[entry[1]] or not rules[entry[1]].days
        end
        if hours then
            no = Rules.edit(gang, Config.EditHours, os.time())
        end
        return no or book:taken(fields.name or gang.name, fields.tag or gang.tag, gang)
    end, (fields.name or fields.tag) and function()
        return RavenHooks.allow("WillName", State.actor(actor), fields.name or gang.name, fields.tag or gang.tag, State.info(gang))
    end or nil, function()
        local save, states = {}, {}
        for i, entry in ipairs(list) do
            save[i] = { entry[1], entry[2] }
            if fields[entry[1]] ~= nil then
                states[entry[1]] = Wishes.after(gang, entry[1], buys[entry[1]] ~= nil, entry[2])
            end
        end
        if hours then
            save[#save + 1] = { "edited", os.time() }
        end
        for field, value in pairs(asks) do
            states[field] = Wishes.ask(gang, field, value, actor)
        end
        local done, reason = Wishes.store(gang, save, states, bill, actor)
        if not done then
            return nil, reason
        end
        if next(asks) then
            Wishes.lately(actor.identifier, true)
            for _, field in ipairs(GangFields.LIST) do
                if asks[field] then
                    State.write(field == "logo" and "logo_ask" or "field_ask", gang, actor, wish(field, asks[field], "Waits for the council"))
                end
            end
        end
        if states.logo then
            Logos.sweep()
        end
        if #list == 0 then
            Views.head(gang)
            return true
        end
        local changed, tier = {}, false
        for _, entry in ipairs(list) do
            changed[entry[1]] = { entry[4], entry[5] }
            if entry[1] == "marks" then
                gang.marks = wanted.marks
            elseif entry[1] ~= "name" and entry[1] ~= "tag" then
                gang[entry[1]] = entry[2]
            end
            tier = tier or entry[1] == "tier"
            if entry[3] then
                State.write(entry[3], gang, actor, { before = entry[4], after = entry[5], title = "Gang changed" })
            end
        end
        book:rename(gang, changed.name and fields.name or gang.name, changed.tag and fields.tag or gang.tag)
        if hours then
            gang.edited = os.time()
        end
        shown(gang)
        if changed.logo then
            Logos.sweep()
        end
        if tier then
            local reserves = State.on("reserve", gang)
            for _, member in pairs(gang.members) do
                if member.reserve and not reserves and Config.DatabaseSetMember(member.id, State.kind(gang).ranks[member.rank].name, false) then
                    book:setReserve(member, false)
                end
                Views.member(gang, member)
                Cards.settle(member.identifier)
            end
            Cars.settle(gang)
            Views.welfare(gang.id)
        end
        local info = State.info(gang)
        State.tell("changed", info, changed)
        RavenHooks.run("Changed", info, changed, State.actor(actor))
        return true
    end)
end

--@ The council says yes or no to a field that waits. It is paid with the yes
---@param field string
---@param value string What the council looked at, something else could have come in between
function Gangs.answer(actor, gang, field, yes, value)
    if not READ[field] then
        return nil, "failed"
    end
    local text = field == "name" or field == "tag"
    local name, tag = field == "name" and value or nil, field == "tag" and value or nil
    local entry, bill
    --@ Somebody who left the gang or lost the right does not pay for it any more
    local function payer()
        local member = book:memberIn(entry.by, gang.id)
        local person = member and State.can(gang, member, "edit") and State.personOf(entry.by) or {}
        return { source = person.source, identifier = entry.by }
    end
    return change(function()
        local no = alive(gang) or may(actor)
        if no then
            return no
        end
        entry = Wishes.asked(gang, field)
        if not entry or entry.wanted ~= value then
            return "ask_other"
        elseif not yes then
            return nil
        end
        --@ The config can have changed since then
        local fine, wrong
        if field == "logo" then
            fine, wrong = Views.logo(gang, value), "bad_look"
        else
            fine, wrong = READ[field](value, gang)
        end
        if fine ~= value then
            return wrong
        end
        bill = Wishes.bill(gang, field, entry)
        return book:taken(name or gang.name, tag or gang.tag, gang) or Wishes.short(gang, bill, payer())
    end, yes and text and function()
        return RavenHooks.allow("WillName", State.actor(actor), name or gang.name, tag or gang.tag, State.info(gang))
    end or nil, function()
        local by, asker, before = entry.by, entry.name, gang[field]
        local states = { [field] = yes and { changed = os.time() } or Wishes.none(gang, field) }
        local done, why = Wishes.store(gang, yes and { { field, value } } or {}, states, yes and bill or nil, payer())
        if not done then
            return nil, why
        end
        if yes and text then
            book:rename(gang, name or gang.name, tag or gang.tag)
        elseif yes then
            gang[field] = value
        end
        if field == "logo" then
            Logos.sweep()
        end
        State.write(("%s_%s"):format(field == "logo" and "logo" or "field", yes and "yes" or "no"), gang, actor, wish(field, value, yes and "Change allowed" or "Change refused", asker))
        if yes and text then
            State.write(field, gang, actor, { before = before, after = value, title = "Gang changed" })
        end
        local person = State.personOf(by)
        if person then
            Config.FrameworkNotify(person.source, yes and "ask_yes" or "ask_no", yes and "success" or "info", gang.name, Config.Locale["field_" .. field])
        end
        if not yes then
            Views.head(gang)
            return true
        end
        shown(gang)
        local info, changed = State.info(gang), { [field] = text and { before, value } or {} }
        State.tell("changed", info, changed)
        RavenHooks.run("Changed", info, changed, State.actor(actor))
        return true
    end)
end

--@ The gang takes back what waits
function Gangs.askBack(actor, gang, field)
    if not READ[field] then
        return nil, "failed"
    end
    return change(function()
        return alive(gang) or may(actor) or not Wishes.wanted(gang, field) and "same" or nil
    end, nil, function()
        if not Wishes.store(gang, {}, { [field] = Wishes.none(gang, field) }) then
            return nil, "failed"
        end
        if field == "logo" then
            Logos.sweep()
        end
        Views.head(gang)
        return true
    end)
end

--@ Protected until a time, nil ends it
function Gangs.protect(actor, gang, till)
    if till ~= nil and (math.type(till) ~= "integer" or till <= os.time() or till > os.time() + 3650 * 86400) then
        return nil, "bad_date"
    end
    if till and not State.on("protect", gang) then
        return nil, "cannot"
    end
    return change(function()
        return alive(gang) or may(actor) or gang.protect == till and "same" or nil
    end, nil, function()
        if not Config.DatabaseSetGang(gang.id, { { "protect", till } }) then
            return nil, "failed"
        end
        gang.protect = till
        State.write(till and "protected" or "unprotected", gang, actor, { after = till and tostring(till) })
        Views.head(gang)
        State.tell("changed", State.info(gang), { protect = { nil, till } })
        GangClock.plan()
        return true
    end)
end

function Gangs.disband(actor, gang)
    return change(function()
        local no = alive(gang) or may(actor)
        --@ Nobody runs away from a story. The council still can, it is cancelled then
        if no or actor.council or actor.script then
            return no
        end
        return State.ledger:busy(gang.id) > 0 and "story_open" or Cars.outside(gang) or Vaults.holds(gang) or GangWelfares.holds(gang)
    end, function()
        return RavenHooks.allow("WillDisband", State.info(gang), State.actor(actor))
    end, function()
        local now = os.time()
        local kind = State.kind(gang)
        local list = book:sorted(gang)
        local roster = {}
        for i, m in ipairs(list) do
            roster[i] = { identifier = m.identifier, name = m.name, rank = kind.ranks[m.rank].name, reserve = m.reserve or nil, joined = m.joined, by = m.by, seen = m.source and now or m.seen }
        end
        local till = State.on("wait", gang) and Rules.waitTill(Config.Wait.disband, now) or nil
        local saved = json.encode(roster)
        if not Config.DatabaseDisband(gang.id, now, saved, Deeds.why("disbanded"), actor.name, till) then
            return nil, "failed"
        end
        local info = State.info(gang)
        for _, member in ipairs(list) do
            book:dropMember(member)
            State.setWait(member.identifier, { till = till, gang = gang.id, at = now, why = Deeds.why("disbanded"), name = member.name })
        end
        book:dropGang(gang, true)
        gang.gone, gang.roster = now, saved
        State.gone[gang.id] = gang
        State.write("disbanded", gang, actor, { after = tostring(#list), title = "Gang disbanded", log = "disbanded" })
        Views.head(gang)
        for _, member in ipairs(list) do
            brief(member)
            Cards.settle(member.identifier)
            if member.source and member.source ~= actor.source then
                Config.FrameworkNotify(member.source, "gang_gone", "info", gang.name)
            end
            State.tell("left", info, member.identifier, member.source, "disbanded")
            RavenHooks.run("Left", info, member.identifier, member.source, "disbanded", State.actor(actor))
        end
        State.tell("disbanded", info)
        RavenHooks.run("Disbanded", info, State.actor(actor))
        Stories.cancelAll(actor, gang)
        GangClock.plan()
        return true
    end)
end

--@ Brings a gang back with everybody who is in no other gang now
function Gangs.restore(actor, id)
    local gang = State.gone[id]
    if not gang then
        return nil, "no_gang"
    end
    local kind = State.kind(gang)
    local back
    return change(function()
        local no = (State.gone[id] ~= gang or gang.closing) and "no_gang" or may(actor) or kind.most and (book.kinds[kind.name] or 0) >= kind.most and "type_full"
        if no then
            return no
        end
        back = {}
        for _, m in ipairs(State.decode(gang.roster) or {}) do
            if not Rules.join(gang, book:of(m.identifier), nil, Config.OnePerType, os.time(), true) then
                back[#back + 1] = {
                    { identifier = m.identifier, name = m.name, rankName = m.rank, reserve = m.reserve == true, joined = m.joined, by = m.by, seen = m.seen },
                    State.slot(gang),
                }
            end
        end
        if #back == 0 then
            return "nobody_back"
        end
        --@ The roster is sorted, so the next one in line leads when the leader is somewhere else
        back[1][1].rankName, back[1][1].reserve = kind.ranks[1].name, false
    end, nil, function()
        local rows = Config.DatabaseRestore(gang.id, gang.gone, back)
        if not rows then
            return nil, "failed"
        end
        State.gone[id] = nil
        gang.gone, gang.roster = nil, nil
        book:addGang(gang)
        for _, row in ipairs(rows) do
            local member = State.readMember(row, gang)
            local person = State.personOf(member.identifier)
            member.source = person and person.source
            book:addMember(member)
            local wait = State.waits[member.identifier]
            if wait and wait.gang == gang.id then
                State.waits[member.identifier] = nil
            end
        end
        State.crown(gang)
        State.write("restored", gang, actor, { after = tostring(#rows), title = "Gang restored", log = "restored" })
        Views.head(gang)
        local info = State.info(gang)
        for _, member in ipairs(book:sorted(gang)) do
            Views.member(gang, member)
            brief(member)
            Cards.settle(member.identifier)
            if member.source then
                Config.FrameworkNotify(member.source, "gang_back", "success", gang.name)
            end
            State.tell("joined", info, member.identifier, member.source)
        end
        State.tell("restored", info)
        RavenHooks.run("Restored", info, State.actor(actor))
        return true
    end)
end

--@ The days to bring it back are over
function Gangs.remove(id)
    --@ Nobody brings it back while its vehicles go to somebody else. In turn, because it may be coming back right now
    local leaving = State.inTurn(function()
        local gang = State.gone[id]
        if gang and not gang.closing then
            gang.closing = true
            return gang
        end
    end)
    if not leaving then
        return nil, "no_gang"
    end
    local ok, done = pcall(function()
        return Vaults.answers(leaving) and Cars.clear(leaving) and Vaults.clear(leaving)
    end)
    if not ok or not done then
        if not ok then
            Console.error("gangs", "%s", tostring(done))
        end
        leaving.closing = nil
        return nil, "failed"
    end
    return State.inTurn(function()
        local gang = State.gone[id]
        if not gang then
            return nil, "no_gang"
        end
        if not Config.DatabaseRemoveGang(id) then
            gang.closing = nil
            return nil, "failed"
        end
        State.gone[id] = nil
        Cars.drop(gang)
        Vaults.drop(gang)
        GangStores.drop(gang)
        GangWelfares.drop(gang)
        GangTogethers.drop(id)
        State.faces[id] = { id = id, type = gang.type, name = gang.name, tag = gang.tag, color = gang.color, shape = gang.shape, logo = not GangLogo.name(gang.logo) and gang.logo or nil, tier = gang.tier }
        Wishes.drop(id)
        Logos.sweep()
        book:free(gang)
        local info = State.info(gang)
        Config.FrameworkLog("removed", "Gang removed", ("%s (%s, %d) is gone for good"):format(gang.name, gang.tag, gang.id), nil, nil, { gang = gang.id, tag = gang.tag })
        State.tell("removed", info)
        RavenHooks.run("Removed", info)
        return true
    end)
end

function Gangs.clearWait(actor, identifier)
    local wait
    return change(function()
        wait = State.wait(identifier)
        return may(actor) or not wait and "no_wait" or nil
    end, nil, function()
        if not Config.DatabaseClearWait(identifier, os.time()) then
            return nil, "failed"
        end
        State.waits[identifier] = nil
        local gang = book.gangs[wait.gang] or State.gone[wait.gang] or { id = wait.gang, name = "", tag = "" }
        State.write("wait_cleared", gang, actor, { target = wait.name })
        local person = State.personOf(identifier)
        if person then
            Config.FrameworkNotify(person.source, "wait_over", "success")
        end
        return true
    end)
end

return Gangs
