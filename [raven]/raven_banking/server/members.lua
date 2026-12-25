BankMembers = {}

--@ Which accounts a player gets at and what they may do there. It is read from the table for every request, nothing is kept

local Members, Accounts, Rights, Wire, M, History, People = BankMembers, BankAccounts, BankRights, BankWire, BankMove, BankHistory, BankPeople
local book <const> = Accounts.book

local HOUR <const> = 3600

--@ A name for other players to read
---@param full boolean|nil Staff reads the whole name
function Members.named(name, full)
    return (full or Config.Recipients.fullName) and name or Wire.short(name)
end

---@param player table of FrameworkPlayer
function Members.who(person, player)
    return {
        identifier = person.identifier, uid = person.uid, job = player.job, jobOwner = player.job and Rights.jobOwner(player.job) or "", grade = player.grade or 0,
        duty = player.duty ~= false,
    }
end

--@ What somebody has right now, also while they are not here. Duty does not count
---@param player table|nil Of the framework, when they are here
---@return table|nil who
function Members.lately(person, player)
    if player then
        local who = Members.who(person, player)
        who.duty = true
        return who
    end
    local job = Config.DatabaseJobOf(person.identifier)
    return job and Members.who(person, { job = job.job, grade = job.grade, duty = true }) or nil
end

--@ What a gang lets one of its members do, nil for everybody else and while the gangs are not known yet
local function mayOf(identifier, owner)
    local id = Rights.gangOf(owner)
    return id and RavenHooks.ask("GangsReady", false) and RavenHooks.ask("GangMay", nil, identifier, id) or nil
end

--@ Whether somebody only has no right in the account of a gang because of how things are with the gang right now
---@param right string
---@param features table Of the channel it is about
---@return string|nil doubt "unsure" while it can not be asked, "resting" while it is disbanded, nil when they really may not
function Members.doubt(person, account, right, features)
    local id, kind = Rights.gangOf(account.owner), book.kind(account.kind)
    if not id or not kind or not kind.gangs or not features.gang then
        return nil
    end
    if not RavenHooks.ask("GangsReady", false) then
        return "unsure"
    end
    local may = RavenHooks.ask("GangMay", nil, person.identifier, id)
    if may == nil then
        return "unsure"
    end
    if may then
        --@ It answered a moment too late
        local access = Rights.gang(kind.gangs, may)
        return access and Rights.has(access.rights, right) and "unsure" or nil
    end
    local gang = RavenHooks.ask("Gang", nil, id)
    if gang == nil then
        return "unsure"
    end
    return not gang and "resting" or nil
end

---@param mays table<string, table>|nil What was asked for a moment ago, by owner
local function judge(row, who, features, mays)
    local kind = row and book.kind(row.kind)
    if not kind then
        return nil
    end
    if kind.gangs and features.gang then
        row.gang = mays and mays[row.owner] or mayOf(who.identifier, row.owner)
    end
    Accounts.tidy(row).access = Rights.access(kind, row, who, features, os.time())
    return row.access and row or nil
end

--@ The accounts of gangs a player gets at, the owners of them and what they may do
local function gangsOf(who, features)
    local owners, mays, kind = {}, {}, features.gang and book.gangs
    for _, id in ipairs(kind and RavenHooks.ask("GangsReady", false) and RavenHooks.ask("GangsOf", {}, who.identifier) or {}) do
        local owner = Rights.gangOwner(id)
        local may = mayOf(who.identifier, owner)
        if may and Rights.gang(kind.gangs, may) then
            owners[#owners + 1], mays[owner] = owner, may
        end
    end
    return owners, mays
end

--@ The first member who looks makes the account of their gang
local function reachOf(who, gangs)
    local rows, there = Config.DatabaseReach(who, gangs), {}
    for _, row in ipairs(rows) do
        there[row.owner] = true
    end
    local made = false
    for _, owner in ipairs(gangs) do
        made = not there[owner] and Accounts.ofGang(Rights.gangOf(owner)) ~= nil or made
    end
    return made and Config.DatabaseReach(who, gangs) or rows
end

--@ Every account the player can use with their access, the main one first and their own before the ones of others
function Members.reach(who, features)
    local main, own, others = {}, {}, {}
    local gangs, mays = gangsOf(who, features)
    for _, row in ipairs(reachOf(who, gangs)) do
        if judge(row, who, features, mays) then
            local list = row.kind == "main" and main or row.access.role == "owner" and own or others
            list[#list + 1] = row
        end
    end
    for _, list in ipairs({ own, others }) do
        table.move(list, 1, #list, #main + 1, main)
    end
    return main
end

--@ One account with the access of the player, nil when they have none
function Members.find(number, who, features)
    return judge(Config.DatabaseAccess(number, who), who, features)
end

function Members.frozen(account, features)
    return features.freeze and (account.frozen or 0) > 0
end

--@ Whose account it is, for others to read: the name of a person or a gang, or the label of a job
function Members.whose(kind, owner, person, name, full)
    local job = Rights.jobOf(owner)
    if not job and not Rights.gangOf(owner) then
        return Members.named(person, full)
    end
    local label = person and person ~= "" and person or owner
    if job then
        kind = kind and book.kind(kind) or book.kindOfJob(job)
        local entry = kind and kind.jobs and kind.jobs[job]
        label = entry and entry.label or job
    end
    return name and name ~= "" and ("%s, %s"):format(label, name) or label
end

--@ Invitations from before this are over
function Members.oldest()
    return os.time() - math.floor((tonumber(Config.InviteHours) or 48) * HOUR)
end

--@ Members and open invitations, without the ones nobody answered in time
function Members.rows(account)
    local out, oldest = {}, Members.oldest()
    for _, row in ipairs(Config.DatabaseMembers(account.id)) do
        if row.state == Rights.MEMBER or row.since > oldest then
            out[#out + 1] = row
        end
    end
    return out
end

--@ Whether somebody can be in one more account of the kind
function Members.hasRoom(kind, person)
    local most = kind.share.perPlayer
    return most == 0 or kind.jobs ~= nil or Config.DatabaseCountJoined(person.identifier, person.uid, kind.name) < most
end

--@ The other one of an account of two
---@return table|nil person { uid, identifier, person }
function Members.partner(account, uid)
    if account.uid and account.uid ~= uid then
        return { uid = account.uid, identifier = account.owner, person = account.person }
    end
    for _, row in ipairs(Config.DatabaseMembers(account.id)) do
        if row.state == Rights.MEMBER then
            return row
        end
    end
    return nil
end

--@ The ids of the players who look after an account and are here
---@return integer[]
function Members.bosses(account)
    local kind, job, out = book.kind(account.kind), Rights.jobOf(account.owner), {}
    if job then
        local entry = kind.jobs and kind.jobs[job]
        for _, playerId in ipairs(entry and Config.FrameworkAtJob(job) or {}) do
            local player = Config.FrameworkPlayer(playerId)
            if player and entry.manages(player.grade or 0) then
                out[#out + 1] = playerId
            end
        end
        return out
    end
    if kind.gangs then
        return Members.watchers(account, "settings")
    end
    local owner = Config.FrameworkPlayerOf(account.owner)
    out[1] = owner and owner.source or nil
    for _, row in ipairs(kind.share and Config.DatabaseMembers(account.id) or {}) do
        local player = row.state == Rights.MEMBER and (kind.share.equal or Rights.has(row.rights, "people")) and Config.FrameworkPlayerOf(row.identifier)
        if player then
            out[#out + 1] = player.source
        end
    end
    return out
end

--@ The ids of the players who are here and see what is in an account, or have another right on it
---@param account table { id, kind, owner }
---@param right string|nil
---@return integer[]
function Members.watchers(account, right)
    local kind, job, features = book.kind(account.kind), Rights.jobOf(account.owner), book.features
    local entry = job and kind and kind.jobs and kind.jobs[job]
    if not kind or job and not (entry and features.agency) then
        return {}
    end
    local rows, byUid, changed, seen, out = kind.share and features.share and Config.DatabaseMembers(account.id) or {}, {}, {}, {}, {}
    for _, row in ipairs(rows) do
        byUid[row.uid] = row
    end
    local function look(player)
        if not player or seen[player.source] then
            return
        end
        seen[player.source] = true
        local person = People.find(player.identifier)
        local row = { owner = account.owner, member = person and byUid[person.uid], grade = changed[player.grade or 0], gang = kind.gangs and mayOf(player.identifier, account.owner) }
        local access = person and Rights.access(kind, row, Members.who(person, player), features, os.time())
        if access and Rights.has(access.rights, right or "see") then
            out[#out + 1] = player.source
        end
    end
    if job then
        for _, row in ipairs(entry.change and Config.DatabaseGrades(account.id) or {}) do
            changed[row.grade] = row
        end
        for _, playerId in ipairs(Config.FrameworkAtJob(job)) do
            look(Config.FrameworkPlayer(playerId))
        end
    elseif kind.gangs then
        for _, playerId in ipairs(features.gang and RavenHooks.ask("GangOnline", {}, Rights.gangOf(account.owner)) or {}) do
            look(Config.FrameworkPlayer(playerId))
        end
    else
        look(Config.FrameworkPlayerOf(account.owner))
    end
    for _, row in ipairs(rows) do
        look(Config.FrameworkPlayerOf(row.identifier))
    end
    return out
end

--@ Writes down what happened to an account besides money. It happened already, so a problem here is only told
---@param uid integer|nil Who did it, nil is a script or the console
---@param about integer|nil Who it was done to
function Members.log(account, deed, uid, about, rights, text)
    local ok, problem = pcall(Config.DatabaseAddLog, account.id, {
        id = History.stamp(), kind = M.DEED[deed], uid = uid, person = about, rights = rights, text = text,
    })
    if not ok then
        Console.error("history", "account %s: %s could not be written down: %s", tostring(account.number), deed, tostring(problem))
    end
end

return Members
