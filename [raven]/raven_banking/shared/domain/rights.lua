BankRights = {}

--@ Who may do what in an account. The owner may do everything, a member has rights and limits of their own, and for the account of a job
--@ they come from the grade. They are worked out again for every request, so whoever is fired or removed is out at once

local Rights, Things = BankRights, RavenThings

--@ Saved as one number, only add new ones at the end
Rights.LIST = { "see", "history", "deposit", "withdraw", "transfer", "people", "settings" }
Rights.BIT, Rights.ALL = {}, 0
for i, name in ipairs(Rights.LIST) do
    Rights.BIT[name] = 1 << (i - 1)
    Rights.ALL = Rights.ALL | Rights.BIT[name]
end
--@ What takes money out
Rights.OUT = Rights.BIT.withdraw | Rights.BIT.transfer

--@ States of a member
Rights.MEMBER, Rights.INVITED = 1, 2

--@ The owner of an account that belongs to a job: "job:police"
local JOB <const> = "job:"
--@ And one that belongs to a gang: "gang:12"
local GANG <const> = "gang:"

local HARD <const> = 1000000000000
local DAYS_MOST <const> = 365

function Rights.has(mask, name)
    return mask & Rights.BIT[name] ~= 0
end

---@param names string[]
---@return integer|nil mask nil when one of them is no right
function Rights.of(names)
    local mask = 0
    for _, name in ipairs(names) do
        if not Rights.BIT[name] then
            return nil
        end
        mask = mask | Rights.BIT[name]
    end
    return mask
end

function Rights.names(mask)
    local out = {}
    for _, name in ipairs(Rights.LIST) do
        if Rights.has(mask, name) then
            out[#out + 1] = name
        end
    end
    return out
end

function Rights.jobOwner(job)
    return JOB .. job
end

---@return string|nil job
function Rights.jobOf(owner)
    return owner:sub(1, #JOB) == JOB and owner:sub(#JOB + 1) or nil
end

function Rights.gangOwner(id)
    return GANG .. id
end

---@return integer|nil id
function Rights.gangOf(owner)
    return owner:sub(1, #GANG) == GANG and math.tointeger(tonumber(owner:sub(#GANG + 1))) or nil
end

--@ Whether it belongs to a job or a gang and not to a person
function Rights.isGroup(owner)
    return Rights.jobOf(owner) ~= nil or Rights.gangOf(owner) ~= nil
end

--@ Whether bills can be paid from it. In a gang that is a right of its own, everywhere else whoever may transfer may do that too
function Rights.pays(access)
    if access.role == "gang" then
        return access.bill == true
    end
    return Rights.has(access.rights, "transfer")
end

--@ Config.RightSets as a list of { name, label, rights = number }
function Rights.sets(raw, say)
    local list, byName = {}, {}
    for i, entry in ipairs(type(raw) == "table" and raw or {}) do
        local mask = type(entry) == "table" and type(entry.rights) == "table" and Rights.of(entry.rights)
        if type(entry) ~= "table" or type(entry.name) ~= "string" or byName[entry.name] then
            say("set %d needs a name of its own", i)
        elseif not mask then
            say("%s has a right that does not exist, the set is left out", entry.name)
        else
            local set = { name = entry.name, label = entry.label or entry.name, rights = mask }
            list[#list + 1], byName[entry.name] = set, set
        end
    end
    return list, byName
end

--@ { [0] = a, [3] = b } as steps from the highest grade down
local function steps(raw, read)
    local out = {}
    for grade, value in pairs(type(raw) == "table" and raw or {}) do
        grade = Things.whole(grade, 0, 100000)
        if grade then
            out[#out + 1] = { from = grade, value = read(grade, value) }
        end
    end
    table.sort(out, function(a, b)
        return a.from > b.from
    end)
    return out
end

local function at(list, grade)
    for _, step in ipairs(list) do
        if grade >= step.from then
            return step.value
        end
    end
    return nil
end

--@ { [3] = { once, day } } as steps
local function limitsOf(raw, what, say)
    return steps(raw, function(grade, value)
        local out = {}
        for _, field in ipairs({ "once", "day" }) do
            local given = type(value) == "table" and value[field]
            if given then
                out[field] = Things.whole(given, 0, HARD)
                if not out[field] then
                    say("%s %d: %s has to be a whole number, nothing can be taken out until that is right", what, grade, field)
                    out[field] = 0
                end
            end
        end
        return out
    end)
end

local FIELDS <const> = { label = true, most = true, grades = true, limits = true, duty = true, change = true, give = true }

--@ The entry of one job in the jobs of a kind. What can not be read gives no rights, never more than was meant
---@param sets table<string, table>
function Rights.job(name, raw, sets, say)
    if type(raw) ~= "table" then
        return say("jobs.%s has to be a table", name)
    end
    for field in pairs(raw) do
        if not FIELDS[field] then
            say("jobs.%s does not know %s", name, tostring(field))
        end
    end
    local function setOf(what, value)
        if not sets[value] then
            say("jobs.%s: %s is the set %s, which is not in Config.RightSets", name, what, tostring(value))
            return 0
        end
        return sets[value].rights
    end
    local grades = steps(raw.grades, function(grade, value)
        return setOf(("grade %d"):format(grade), value)
    end)
    local limits = limitsOf(raw.limits, ("jobs.%s: limits of grade"):format(name), say)
    local give = Rights.ALL
    if raw.give ~= nil then
        give = setOf("give", raw.give)
    end
    local entry = {
        name = name, label = raw.label or name, most = Things.whole(raw.most or 1, 1, 100) or 1, duty = raw.duty == true, change = raw.change ~= false,
        give = give & ~Rights.BIT.people,
    }

    --@ What the config gives a grade
    function entry.at(grade)
        local limit = at(limits, grade) or {}
        return { rights = at(grades, grade) or 0, once = limit.once, day = limit.day }
    end

    --@ Whether a grade manages the account. That only comes from the config
    function entry.manages(grade)
        return Rights.has(entry.at(grade).rights, "people")
    end

    return entry
end

local GANGS <const> = { limits = true, types = true, rest = true, days = true }
local AWAY_DAYS <const> = 30

--@ The gangs of a kind. What a member may do is up to the gang, only limits and what happens to the money of a gang that is gone are here
function Rights.gangs(raw, say)
    raw = type(raw) == "table" and raw or {}
    for field in pairs(raw) do
        if not GANGS[field] then
            say("gangs does not know %s", tostring(field))
        end
    end
    local out = { days = Things.whole(raw.days or AWAY_DAYS, 1, 365), rest = raw.rest }
    if not out.days then
        say("gangs.days has to be a whole number from 1 to 365, %d is used", AWAY_DAYS)
        out.days = AWAY_DAYS
    end
    if out.rest == nil then
        out.rest = "leader"
    elseif out.rest ~= false and type(out.rest) ~= "string" then
        say("gangs.rest has to be \"leader\", an account as a text or false, the money stays where it is")
        out.rest = false
    end
    if raw.types then
        out.types = {}
        for _, name in ipairs(Things.listOf(raw.types)) do
            out.types[name] = true
        end
    end
    local limits = limitsOf(raw.limits, "gangs.limits: rank", say)

    --@ 1 is the leader, 2 the rank below. A rank without limits of its own has the ones of the closest rank above it
    function out.at(rank)
        return at(limits, rank) or {}
    end

    return out
end

--@ What the gang lets one of its members do, as an access of the bank
---@param gangs table Of the kind
---@param may table { see, put, out, manage, bill, rank, type }
---@return table|nil access
function Rights.gang(gangs, may)
    if gangs.types and not gangs.types[may.type] then
        return nil
    end
    local bit, rights = Rights.BIT, 0
    if may.see then
        rights = rights | bit.see | bit.history
    end
    if may.put then
        rights = rights | bit.deposit
    end
    if may.out then
        rights = rights | bit.withdraw | bit.transfer
    end
    if may.manage then
        rights = rights | bit.settings
    end
    if rights == 0 and not may.bill then
        return nil
    end
    local limit = gangs.at(may.rank or math.maxinteger)
    return { role = "gang", rights = rights, bill = may.bill == true or nil, once = limit.once, day = limit.day }
end

local function limit(value)
    return value and value > 0 and value or nil
end

--@ Somebody whose time is over is still in the table, but may not do anything
local function live(member, now)
    return member and member.state == Rights.MEMBER and (member.till == 0 or member.till > now)
end

---@param kind table of the book
---@param account table { owner, member = { rights, once, day, till, bound, state } | nil, grade = { rights, once, day } | nil,
---@   gang = what the gang lets them do | nil }
---@param who table { identifier, job, grade, duty }
---@param features table
---@return table|nil access { role, rights, once, day, till, why, bill }. role is "owner", "partner", "member", "job" or "gang"
function Rights.access(kind, account, who, features, now)
    if account.owner == who.identifier then
        return { role = "owner", rights = Rights.ALL }
    end
    if kind.gangs then
        return features.gang and account.gang and Rights.gang(kind.gangs, account.gang) or nil
    end
    local member, out = features.share and kind.share and live(account.member, now) and account.member or nil, nil
    if kind.jobs then
        local job = Rights.jobOf(account.owner)
        local entry = job and kind.jobs[job]
        if not entry or not features.agency then
            return nil
        end
        if who.job == job then
            local base = entry.at(who.grade or 0)
            if Rights.has(base.rights, "people") then
                out = base
            elseif member then
                out = { rights = member.rights & ~Rights.BIT.people, once = limit(member.once), day = limit(member.day), till = member.till }
            elseif account.grade and entry.change then
                out = { rights = account.grade.rights & entry.give, once = limit(account.grade.once), day = limit(account.grade.day) }
            else
                out = base
            end
            out.role = "job"
            if entry.duty and not who.duty and out.rights & Rights.OUT ~= 0 then
                out.rights, out.why = out.rights & ~Rights.OUT, "off_duty"
            end
            return (out.rights ~= 0 or out.why) and out or nil
        end
        --@ Somebody who was added while they had the job loses it together with the job
        if not member or member.bound then
            return nil
        end
        return member.rights ~= 0 and
            { role = "member", rights = member.rights & ~Rights.BIT.people, once = limit(member.once), day = limit(member.day), till = member.till } or nil
    end
    if not member then
        return nil
    end
    if kind.share.equal then
        return { role = "partner", rights = Rights.ALL }
    end
    if member.rights == 0 then
        return nil
    end
    return { role = "member", rights = member.rights, once = limit(member.once), day = limit(member.day), till = member.till }
end

--@ Reads what the window or a script wants to give. Nobody can give more than they have themselves, and only the owner can give people
---@param access table What the one who gives has
---@param wanted table { rights, once, day, days }. days is how long it lasts, 0 is no end and nil leaves it as it is
---@param most integer|nil Rights that can be given at all
---@param before integer|nil When it ends so far
---@return table|nil grant { rights, once, day, till }, string|nil why
function Rights.grant(access, wanted, most, before, now)
    local rights, once, day, days = wanted.rights, wanted.once or 0, wanted.day or 0, wanted.days
    if math.type(rights) ~= "integer" or rights < 1 or rights & ~Rights.ALL ~= 0 then
        return nil, "refused"
    end
    for _, value in ipairs({ once, day }) do
        if math.type(value) ~= "integer" or value < 0 or value > HARD then
            return nil, "refused"
        end
    end
    if days ~= nil and (math.type(days) ~= "integer" or days < 0 or days > DAYS_MOST) then
        return nil, "refused"
    end
    local can = access.rights & (most or Rights.ALL)
    if access.role ~= "owner" then
        can = can & ~Rights.BIT.people
    end
    if rights & ~can ~= 0 then
        return nil, "too_much"
    end
    --@ 0 is no limit, and that is more than any
    if access.once and rights & Rights.OUT ~= 0 and (once == 0 or once > access.once) or access.day and rights & Rights.OUT ~= 0 and (day == 0 or day > access.day) then
        return nil, "too_much_money"
    end
    local till = before or 0
    if days then
        till = days > 0 and now + days * 86400 or 0
    end
    if access.till and access.till > 0 and (till == 0 or till > access.till) then
        till = access.till
    end
    return { rights = rights, once = once, day = day, till = till }
end

--@ Whether somebody can change or remove a member. Whoever has people is only touched by the owner
function Rights.touches(access, member)
    if access.role == "owner" then
        return true
    end
    return Rights.has(access.rights, "people") and not (member.state == Rights.MEMBER and Rights.has(member.rights, "people"))
end

--@ The limits of one person in an account they share
---@param used integer What they took out today already
---@return string|nil why, integer|nil number
function Rights.problem(access, amount, used)
    if access.once and amount > access.once then
        return "most", access.once
    end
    if access.day and amount + used > access.day then
        local left = math.max(0, access.day - used)
        if left == 0 then
            return "day_over", access.day
        end
        return "day", left
    end
    return nil
end

return Rights
