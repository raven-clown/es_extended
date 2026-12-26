--@ Members of an account: inviting them, what they may do, and what the grades of a job may do. Everything here goes through the same
--@ window and the same checks as moving money, see server/main.lua

local Desk, Accounts, Members, People, Locks = BankDesk, BankAccounts, BankMembers, BankPeople, BankLocks
local M, Rights, Wire, Number = BankMove, BankRights, BankWire, BankNumber
local book <const> = Accounts.book
local reads, does = Desk.reads, Desk.does

local LOG_COUNT <const> = 60
--@ People who used the account without being a member of it, in the list of who paid in and took out
local OTHERS_MOST <const> = 40

local function here(session)
    local rules = Desk.rulesOf(session)
    return rules.members, rules.features
end

--@ The account when the player may look after its members here
---@return table|nil account, table|string kind or why
local function managed(session, member, player, number)
    local on = here(session)
    if not on then
        return nil, "not_here"
    end
    local account, why = Desk.mine(session, member, player, number, "people")
    if not account then
        return nil, why
    end
    local kind = book.kind(account.kind)
    if not kind.share and not kind.jobs then
        return nil, "refused"
    end
    return account, kind
end

local function entryOf(kind, account)
    local job = Rights.jobOf(account.owner)
    return job and kind.jobs and kind.jobs[job] or nil, job
end

--@ One change of an account at a time, so nobody gets in twice or past the most. Money does not move meanwhile, so whoever is out
--@ has nothing on its way any more
local function alone(account, run)
    return Locks.run({ "share:" .. account.id, "account:" .. account.id }, run)
end

--@ The same with the account and the rights of the player as they are when it is their turn
---@param right string|nil
---@param run fun(account: table)
local function changing(playerId, session, member, account, right, run)
    return alone(account, function()
        local player = Config.FrameworkPlayer(playerId)
        if not player then
            return false, "offline"
        end
        local now, why = Desk.mine(session, member, player, account.number, right)
        if not now then
            return false, why
        end
        return run(now)
    end)
end

---@param about table|nil the person it happened to
local function logged(what, playerId, member, account, about, rights)
    Config.FrameworkLog("Members", ("%s, %s: %s"):format(member.person.name, member.person.identifier, what), playerId, {
        { name = "Account", value = Number.show(account.number, Config.NumberFormat) },
        { name = "Player", value = about and about.name or "-" },
        { name = "Rights", value = rights and table.concat(Rights.names(rights), ", ") or "-" },
    }, { account = account.number, player = about and about.identifier })
end

--@ What an account is called for somebody it is new to
local function called(account)
    return account.name ~= "" and account.name or book.kind(account.kind).label
end

local function tell(identifier, key, kind, ...)
    local player = Config.FrameworkPlayerOf(identifier)
    if player then
        Config.FrameworkNotify(player.source, key, kind, ...)
    end
end

--@ Reading

--@ Everybody in the account, what they paid in and took out in the days of the graph, and the grades of a job
---@param reader table { uid, access, full }: uid is whoever reads, without access nothing can be changed, full is for whole names
---@param shares boolean Members are shown
---@return table[] rows, table[] grades, integer|nil give
function Desk.peopleOf(account, kind, reader, shares)
    local days = math.max(1, math.min(90, math.floor(tonumber(Config.History.graph) or 30)))
    local sums, access = Config.DatabaseShares(account.id, Desk.today() - (days - 1) * M.from(86400)), reader.access
    local rows = {}
    local function add(row)
        local sum = sums[row.uid] or {}
        sums[row.uid] = nil
        row.into, row.out, row.me, row.person = sum.into, sum.out, row.uid == reader.uid or nil, Members.named(row.person, reader.full) or ""
        rows[#rows + 1] = Wire.members.pack(row)
    end
    if account.uid and not kind.gangs then
        add({ uid = account.uid, person = account.person, role = "owner", fixed = true })
    end
    for _, row in ipairs(kind.share and shares and Members.rows(account) or {}) do
        local waits = row.state == Rights.INVITED
        add({
            uid = row.uid, person = row.person, role = waits and "invited" or kind.share.equal and "partner" or "member", rights = row.rights, once = row.once > 0 and row.once or nil,
            day = row.day > 0 and row.day or nil, till = row.till > 0 and row.till or nil,
            fixed = not access or not Rights.touches(access, row) or kind.share.equal and not waits or nil,
        })
    end
    local others = {}
    for id, sum in pairs(sums) do
        others[#others + 1] = { uid = id, person = sum.person, all = sum.into + sum.out }
    end
    table.sort(others, function(a, b)
        return a.all > b.all or a.all == b.all and a.uid < b.uid
    end)
    for i = 1, math.min(#others, OTHERS_MOST) do
        add({ uid = others[i].uid, person = others[i].person, fixed = true })
    end

    local entry, job = entryOf(kind, account)
    local grades = {}
    if entry then
        local changed = {}
        for _, row in ipairs(entry.change and Config.DatabaseGrades(account.id) or {}) do
            changed[row.grade] = row
        end
        for i, row in ipairs(Config.FrameworkGrades(job) or {}) do
            local has, manages = entry.at(row.grade), entry.manages(row.grade)
            local own = not manages and changed[row.grade]
            if own then
                has = { rights = own.rights & entry.give, once = own.once > 0 and own.once or nil, day = own.day > 0 and own.day or nil }
            end
            grades[i] = Wire.grades.pack({
                grade = row.grade, name = row.label, rights = has.rights, once = has.once, day = has.day, fixed = (not access or manages or not entry.change) or nil,
            })
        end
    end
    return rows, grades, entry and entry.give or nil
end

function reads.members(_, session, member, player, number)
    local account, kind = managed(session, member, player, number)
    if not account then
        return false, kind
    end
    return true, Desk.peopleOf(account, kind, { uid = member.person.uid, access = account.access }, Desk.rulesOf(session).features.share ~= false)
end

---@param reader table { uid, full }
function Desk.logOf(account, reader)
    local out = {}
    for i, row in ipairs(Config.DatabaseLogs(account.id, LOG_COUNT)) do
        out[i] = Wire.log.pack({
            id = math.tointeger(row.id), kind = math.tointeger(row.kind), who = math.tointeger(row.uid) == reader.uid and 0 or Members.named(row.who, reader.full),
            person = math.tointeger(row.about) == reader.uid and 0 or Members.named(row.person, reader.full), rights = math.tointeger(row.rights),
            text = row.text ~= "" and row.text or nil,
        })
    end
    return out
end

--@ What happened to the account besides money, the newest first
function reads.log(_, session, member, player, number)
    if not here(session) then
        return false, "not_here"
    end
    local account, why = Desk.mine(session, member, player, number, "history")
    if not account then
        return false, why
    end
    return true, Desk.logOf(account, { uid = member.person.uid })
end

--@ Members

---@return table|nil person, string|nil why, any
local function personOf(playerId, session, member, target)
    local other, why, extra = Desk.targetOf(playerId, session, member, target)
    if not other then
        return nil, why, extra
    end
    local person = People.find(other.owner)
    if not person then
        return nil, "bad_number"
    end
    return person
end

---@param target integer|string The number of an account of the one who is invited
---@param days integer|nil How long it lasts, 0 is no end
function does.invite(playerId, session, member, player, number, target, rights, once, day, days)
    local account, kind = managed(session, member, player, number)
    if not account then
        return false, kind
    end
    local _, features = here(session)
    if not kind.share or not features.share then
        return false, "not_here"
    end
    local person, why, extra = personOf(playerId, session, member, target)
    if not person then
        return false, why, extra
    end
    local entry, job = entryOf(kind, account)
    local function granted(access)
        if kind.share.equal then
            return { rights = Rights.ALL, once = 0, day = 0, till = 0 }
        end
        return Rights.grant(access, { rights = rights, once = once, day = day, days = days or 0 }, entry and entry.give, 0, os.time())
    end
    local grant
    grant, why = granted(account.access)
    if not grant then
        return false, why
    end
    if person.identifier == account.owner or person.uid == member.person.uid then
        return false, "member_already"
    end
    local allowed, reason = Desk.allowed("WillInvite", playerId, Desk.shown(account), person.identifier, Rights.names(grant.rights))
    if not allowed then
        return false, reason
    end
    return changing(playerId, session, member, account, "people", function(now)
        grant, why = granted(now.access)
        if not grant then
            return false, why
        end
        local rows = Members.rows(account)
        for _, row in ipairs(rows) do
            if row.uid == person.uid then
                return false, "member_already"
            end
        end
        if #rows + (job and 0 or 1) >= kind.share.most then
            return false, "members_full"
        end
        --@ Somebody who has the job gets at the account already, that needs no question
        local there = Config.FrameworkPlayerOf(person.identifier)
        local works = job ~= nil and there ~= nil and there.job == job
        local direct = works or not kind.share.ask and there ~= nil
        if direct and not Members.hasRoom(kind, person) then
            return false, "their_most"
        end
        Config.DatabaseSetMember(account.id, {
            uid = person.uid, state = direct and Rights.MEMBER or Rights.INVITED, rights = grant.rights, once = grant.once, day = grant.day, till = grant.till,
            bound = works, giver = member.person.uid, since = os.time(),
        })
        Members.log(account, direct and "added" or "invited", member.person.uid, person.uid, grant.rights)
        logged(direct and "added a member" or "invited", playerId, member, account, person, grant.rights)
        tell(person.identifier, direct and "added_to" or "invited_to", "info", Members.named(member.person.name) or "", called(account))
        Desk.refresh(person.identifier)
        Desk.touched(account.id, playerId)
        return true, account.number, not direct
    end)
end

--@ The invited one says yes or no
---@param yes boolean
function does.answer(playerId, session, member, player, number, yes)
    local on, features = here(session)
    if not on or not features.share then
        return false, "not_here"
    end
    local account = math.type(number) == "integer" and Accounts.find(number)
    local kind = account and book.kind(account.kind)
    if not kind or not kind.share or type(yes) ~= "boolean" then
        return false, "invite_gone"
    end
    local joined = nil
    local result = table.pack(alone(account, function()
        local person = member.person
        local row = Config.DatabaseMember(account.id, person.uid)
        if not row or row.state ~= Rights.INVITED or row.since <= Members.oldest() then
            return false, "invite_gone"
        end
        if not yes then
            Config.DatabaseRemoveMember(account.id, person.uid)
            Members.log(account, "declined", person.uid)
        else
            --@ A script may have put somebody else in since they were asked
            local inside = Rights.jobOf(account.owner) and 0 or 1
            for _, other in ipairs(Members.rows(account)) do
                inside = inside + (other.state == Rights.MEMBER and 1 or 0)
            end
            if inside >= kind.share.most then
                return false, "members_full"
            end
            --@ Two invitations to the same kind could be answered at once
            local ok = Locks.run({ "kinds:" .. person.uid }, function()
                if not Members.hasRoom(kind, person) then
                    return false
                end
                row.state, row.since, row.bound = Rights.MEMBER, os.time(), player.job ~= nil and Rights.jobOf(account.owner) == player.job
                Config.DatabaseSetMember(account.id, row)
                return true
            end)
            if not ok then
                return false, "joined_most"
            end
            Members.log(account, "joined", person.uid, nil, row.rights)
            logged("joined", playerId, member, account, nil, row.rights)
            joined = row.rights
        end
        local giver = People.of(row.giver)
        if giver then
            tell(giver.identifier, yes and "joined_yours" or "declined_yours", yes and "success" or "info", Members.named(person.name) or "", called(account))
        end
        Desk.touched(account.id, playerId)
        return true, account.number, yes
    end))
    --@ Afterwards, so it can use the account itself
    if joined then
        RavenHooks.run("Joined", playerId, Desk.shown(account), Rights.names(joined))
    end
    return table.unpack(result, 1, result.n)
end

--@ The row of a member the player may change
local function memberOf(playerId, account, uid)
    if math.type(uid) ~= "integer" then
        Desk.odd(playerId, "member", uid)
        return nil, "refused"
    end
    local row = Config.DatabaseMember(account.id, uid)
    if not row then
        return nil, "member_gone"
    end
    if not Rights.touches(account.access, row) then
        return nil, "no_right"
    end
    return row
end

---@param days integer|nil nil leaves the end as it is
function does.member(playerId, session, member, player, number, uid, rights, once, day, days)
    local account, kind = managed(session, member, player, number)
    if not account then
        return false, kind
    end
    if not kind.share or kind.share.equal then
        return false, "refused"
    end
    return changing(playerId, session, member, account, "people", function(now)
        account = now
        local row, why = memberOf(playerId, account, uid)
        if not row then
            return false, why
        end
        local entry = entryOf(kind, account)
        local grant
        grant, why = Rights.grant(account.access, { rights = rights, once = once, day = day, days = days }, entry and entry.give, row.till, os.time())
        if not grant then
            return false, why
        end
        row.rights, row.once, row.day, row.till = grant.rights, grant.once, grant.day, grant.till
        Config.DatabaseSetMember(account.id, row)
        local person = People.of(uid)
        Members.log(account, "changed", member.person.uid, uid, grant.rights)
        logged("changed the rights", playerId, member, account, person, grant.rights)
        if person then
            Desk.refresh(person.identifier)
        end
        Desk.touched(account.id, playerId)
        return true, account.number
    end)
end

--@ Takes somebody out, or an invitation back. The money stays
function does.remove(playerId, session, member, player, number, uid)
    local account, kind = managed(session, member, player, number)
    if not account then
        return false, kind
    end
    return changing(playerId, session, member, account, "people", function(now)
        account = now
        local row, why = memberOf(playerId, account, uid)
        if not row then
            return false, why
        end
        --@ Or closing it would not need the other one any more
        if kind.share and kind.share.equal and row.state == Rights.MEMBER then
            return false, "partner_stays"
        end
        Config.DatabaseRemoveMember(account.id, uid)
        local person = People.of(uid)
        Members.log(account, "removed", member.person.uid, uid)
        logged("removed", playerId, member, account, person)
        if person then
            if row.state == Rights.MEMBER then
                tell(person.identifier, "removed_from", "info", called(account))
            end
            Desk.refresh(person.identifier)
        end
        Desk.touched(account.id, playerId)
        return true, account.number
    end)
end

function does.leave(playerId, session, member, player, number)
    if not here(session) then
        return false, "not_here"
    end
    local account, why = Desk.mine(session, member, player, number)
    if not account then
        return false, why
    end
    if account.access.role ~= "member" and account.access.role ~= "partner" then
        return false, "refused"
    end
    local kind = book.kind(account.kind)
    return changing(playerId, session, member, account, nil, function(now)
        account = now
        Config.DatabaseRemoveMember(account.id, member.person.uid)
        if kind.share and kind.share.equal then
            --@ Whoever comes next starts anew, also with what is paid out when it closes
            Config.DatabaseAsk(account.id, 0, os.time())
        end
        Members.log(account, "left", member.person.uid)
        logged("left", playerId, member, account)
        tell(account.owner, "left_yours", "info", Members.named(member.person.name) or "", called(account))
        Desk.touched(account.id, playerId)
        return true, account.number
    end)
end

--@ Gives the account to one of its members. The one before stays in it as a member
function does.owner(playerId, session, member, player, number, uid)
    local account, kind = managed(session, member, player, number)
    if not account then
        return false, kind
    end
    if account.access.role ~= "owner" or not kind.share or kind.share.equal then
        return false, "no_right"
    end
    return changing(playerId, session, member, account, "people", function(now)
        if now.access.role ~= "owner" then
            return false, "no_right"
        end
        local row, why = memberOf(playerId, account, uid)
        local person = row and row.state == Rights.MEMBER and People.of(uid)
        if not person then
            return false, why or "member_gone"
        end
        return Locks.run({ "open:" .. person.identifier }, function()
            local most = kind.create and kind.create.most or 0
            if most > 0 and Config.DatabaseCountAccounts(person.identifier, kind.name) >= most then
                return false, "their_most"
            end
            if not Config.DatabaseHandOver(account.id, member.person, person) then
                return false, "database"
            end
            Members.log(account, "owner", member.person.uid, uid)
            logged("gave the account away", playerId, member, account, person)
            tell(person.identifier, "owner_now", "success", called(account))
            Desk.touched(account.id, playerId)
            return true, account.number
        end)
    end)
end

--@ What a grade of the job may do in this account
function does.grade(playerId, session, member, player, number, grade, rights, once, day)
    local account, kind = managed(session, member, player, number)
    if not account then
        return false, kind
    end
    local entry, job = entryOf(kind, account)
    if not entry or not entry.change then
        return false, "no_right"
    end
    local there = nil
    for _, row in ipairs(Config.FrameworkGrades(job) or {}) do
        there = row.grade == grade and row.label or there
    end
    if not there or entry.manages(grade) then
        return false, "no_right"
    end
    return changing(playerId, session, member, account, "people", function(now)
        local grant, why = { rights = 0, once = 0, day = 0 }, nil
        if rights ~= 0 then
            grant, why = Rights.grant(now.access, { rights = rights, once = once, day = day }, entry.give, 0, os.time())
            if not grant then
                return false, why
            end
        end
        Config.DatabaseSetGrade(account.id, grade, grant)
        Members.log(account, "grade", member.person.uid, nil, grant.rights, there)
        logged(("changed grade %d"):format(grade), playerId, member, account, nil, grant.rights)
        Desk.touched(account.id, playerId)
        return true, account.number
    end)
end
