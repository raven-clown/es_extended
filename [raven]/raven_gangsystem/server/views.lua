GangViews = {}

--@ What players get to see, and who hears about a change. Only people with the window open are told, and only what changed

local Views = GangViews
local State, Kinds, Rules = GangState, GangKinds, GangRules
local book, kinds = State.book, State.kinds
local FLUSH_MS <const> = 200

local function known(marks, council)
    local out = {}
    if not State.on("marks") then
        return nil
    end
    for name in pairs(marks) do
        local mark = Config.Marks[name]
        if mark and (council or mark.who ~= "council") then
            out[#out + 1] = name
        end
    end
    table.sort(out)
    return #out > 0 and out or nil
end

local function protected(gang)
    return State.on("protect", gang) and gang.protect and gang.protect > os.time() and gang.protect or nil
end

--@ One line of the board. Everybody may see this
function Views.line(gang, council)
    local most, spares = Rules.room(kinds, gang)
    return {
        id = gang.id, type = gang.type, tier = Kinds.tier(State.kind(gang), gang.tier).name, name = gang.name, tag = gang.tag, color = gang.color, shape = gang.shape,
        logo = Views.logo(gang), count = gang.main + gang.spare, most = most, spares = spares, marks = known(gang.marks, council), protect = protected(gang), created = gang.created,
    }
end

--@ A logo stops to show when its switch or its host is taken away
function Views.logo(gang)
    local logo = gang.logo
    if not logo or not State.on("logo", gang) then
        return nil
    end
    if logo:find("://", 1, true) then
        return State.on("logoLink", gang) and GangText.link(logo, Config.LogoHosts) or nil
    end
    for _, file in ipairs(Config.Logos) do
        if file == logo then
            return logo
        end
    end
end

function Views.row(member, seen)
    return {
        n = member.id, name = member.name, rank = member.rank, reserve = member.reserve or nil, joined = member.joined, by = member.by,
        sex = Config.Columns.sex and member.sex or nil,
        on = seen and member.source ~= nil or nil, seen = seen and not member.source and member.seen or nil,
    }
end

--@ The rank names and rights of a gang that differ from the config, for the page of the ranks
local function ranks(gang)
    if not gang.ranks then
        return nil
    end
    local out = {}
    for name, entry in pairs(gang.ranks) do
        local rights = {}
        for right in pairs(entry.rights) do
            rights[#rights + 1] = right
        end
        out[name] = { label = entry.label, rights = rights }
    end
    return out
end

local function head(gang, council)
    local out = Views.line(gang, council)
    out.main, out.spare = gang.main, gang.spare
    out.notice = State.on("notice", gang) and gang.notice or nil
    out.ranks = State.on("ranks", gang) and ranks(gang) or nil
    out.own = council and gang.most or nil
    out.tierSet = council and gang.tier or nil
    return out
end

local function rows(gang, seen)
    local out = {}
    for i, member in ipairs(book:sorted(gang)) do
        out[i] = Views.row(member, seen)
    end
    return out
end

--@ The gang of a member with everything they may see
function Views.own(gang, member)
    local seen = State.can(gang, member, "seen")
    return { gang = head(gang), me = Views.me(gang, member), members = rows(gang, seen) }
end

function Views.me(gang, member)
    return { n = member.id, rank = member.rank, reserve = member.reserve or nil, mask = Rules.mask(kinds, gang, member, State.runs) }
end

function Views.office(gang)
    return { gang = head(gang, true), members = rows(gang, true) }
end

--@ What scripts on the client get from exports.raven_gangsystem:getGang()
function Views.brief(member)
    local gang = book.gangs[member.gang]
    local kind = State.kind(gang)
    return {
        id = gang.id, type = gang.type, name = gang.name, tag = gang.tag, color = gang.color, tier = gang.tier,
        rank = member.rank, rankName = kind.ranks[member.rank].name, reserve = member.reserve,
    }
end

function Views.mine(person)
    local out = {}
    for i, member in ipairs(book:of(person.identifier)) do
        out[i] = Views.brief(member)
    end
    TriggerClientEvent("raven_gangsystem:mine", person.source, out)
end

--@ The board: every change gets the next number. Who comes back with the number they had only gets what is newer
local epoch <const> = os.time()
local rev = 0
local revs, gone = {}, {}

local function newer(since, council)
    local out, left = {}, {}
    for id, at in pairs(revs) do
        if at > since then
            out[#out + 1] = Views.line(book.gangs[id], council)
        end
    end
    for id, at in pairs(gone) do
        if at > since then
            left[#left + 1] = id
        end
    end
    return out, left
end

function Views.start()
    for id in pairs(book.gangs) do
        rev = rev + 1
        revs[id] = rev
    end
end

---@param council boolean Sees marks only the council sees. It always gets the whole list
function Views.board(theirs, since, council)
    if theirs ~= epoch or math.type(since) ~= "integer" or since > rev or council then
        local out = newer(0, council)
        return { epoch = epoch, rev = rev, whole = true, rows = out }
    end
    local out, left = newer(since)
    return { epoch = epoch, rev = rev, rows = out, gone = left }
end

--@ { [gang id] = { head, rows = { [member id] = true }, gone = { member id, ... }, over } }
local dirty, waiting = {}, false

local function flush()
    waiting = false
    local now = dirty
    dirty = {}
    local cache = {}
    local function patch(id, change, seen, council)
        local key = ("%d%s%s"):format(id, seen, council)
        if cache[key] then
            return cache[key]
        end
        local gang = book.gangs[id]
        local out = { id = id, gone = change.gone, head = change.head and gang and head(gang, council) or nil, over = gang == nil or nil }
        if gang then
            out.rows = {}
            for memberId in pairs(change.rows) do
                local member = gang.members[memberId]
                if member then
                    out.rows[#out.rows + 1] = Views.row(member, seen)
                end
            end
        end
        cache[key] = out
        return out
    end
    for playerId, person in pairs(State.here) do
        local watch = person.watch
        if watch then
            --@ Somebody can lose the job while the window is open
            local council = watch.council and GangOffice.rights(playerId) ~= nil or false
            if watch.office and GangOffice.barred(playerId, "see") then
                watch.office = nil
            end
            for id, change in pairs(now) do
                local gang = book.gangs[id]
                if watch.own == id then
                    local member = gang and book:memberIn(person.identifier, id)
                    if member then
                        TriggerClientEvent("raven_gangsystem:changed", playerId, patch(id, change, State.can(gang, member, "seen"), false), Views.me(gang, member))
                    else
                        --@ Not in it any more: from here on this player hears nothing about it
                        watch.own = nil
                        TriggerClientEvent("raven_gangsystem:changed", playerId, { id = id, over = true })
                    end
                end
                if watch.office == id then
                    TriggerClientEvent("raven_gangsystem:office", playerId, patch(id, change, true, true))
                end
                if watch.board and change.head then
                    TriggerClientEvent("raven_gangsystem:board", playerId, id, gang and Views.line(gang, council) or nil, rev)
                end
            end
        end
    end
end

local function mark(gang)
    local change = dirty[gang.id]
    if not change then
        change = { rows = {}, gone = {} }
        dirty[gang.id] = change
    end
    if not waiting then
        waiting = true
        SetTimeout(FLUSH_MS, flush)
    end
    return change
end

--@ Something everybody can see changed: name, badge, tier, how many members
function Views.head(gang)
    rev = rev + 1
    if book.gangs[gang.id] then
        revs[gang.id], gone[gang.id] = rev, nil
    else
        revs[gang.id], gone[gang.id] = nil, rev
    end
    mark(gang).head = true
end

function Views.member(gang, member)
    local change = mark(gang)
    if gang.members[member.id] then
        change.rows[member.id] = true
    else
        change.rows[member.id] = nil
        change.gone[#change.gone + 1] = member.id
    end
end

return Views
