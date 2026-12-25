GangViews = {}

--@ What players get to see, and who hears about a change. Only people with the window open are told, and only what changed

local Views = GangViews
local State, Kinds, Rules, Story = GangState, GangKinds, GangRules, GangStory
local book, kinds = State.book, State.kinds
local FLUSH_MS <const>, RANKS_MS <const> = 200, 4000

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

--@ nil until there is a result
local function record(gang)
    if not State.on("winrate", gang) then
        return nil
    end
    local out = State.ledger:record(gang.id, Config.Story.rate, os.time())
    return (out.won + out.lost + out.draw > 0 or out.last ~= "") and { won = out.won, lost = out.lost, draw = out.draw, last = out.last } or nil
end

--@ What waits for the council: { [field] = { to, by, at } }. Only the gang and the council see it
local function asks(gang)
    local out
    for _, field in ipairs(GangFields.LIST) do
        local entry = GangWishes.asked(gang, field)
        local value = entry and entry.wanted
        if value and field == "logo" then
            value = Views.logo(gang, value)
        end
        if value then
            out = out or {}
            out[field] = { to = value, by = entry.name, at = entry.asked }
        end
    end
    return out
end

--@ One line of the board. Everybody may see this, but asks goes to the council alone
function Views.line(gang, council)
    local most, spares = Rules.room(kinds, gang)
    return {
        asks = council and asks(gang) or nil,
        id = gang.id, type = gang.type, tier = Kinds.tier(State.kind(gang), gang.tier).name, name = gang.name, tag = gang.tag, color = gang.color, shape = gang.shape,
        logo = Views.logo(gang), count = gang.main + gang.spare, most = most, spares = spares, marks = known(gang.marks, council), protect = protected(gang), created = gang.created,
        record = record(gang),
    }
end

local function face(id)
    local gang = State.known(id)
    return {
        id = id, name = gang.name, tag = gang.tag, color = gang.color, shape = gang.shape, logo = kinds.of[gang.type] and Views.logo(gang) or nil,
        gone = not book.gangs[id] or nil,
    }
end

--@ One line of the stories. Everybody may see this
function Views.card(story)
    return {
        id = story.id, state = story.state, a = face(story.a), b = face(story.b), sa = story.sa, sb = story.sb, name = story.name, fights = story.fights, need = story.need,
        from = story.from, till = Story.till(story, os.time()), at = story.at,
    }
end

--@ The contract, and who set the points
function Views.contract(story)
    local out = Views.card(story)
    out.count, out.place, out.by, out.created = story.count, story.place, story.by, story.created
    out.stake = State.on("stake") and story.stake > 0 and story.stake or nil
    out.points = {}
    for i, row in ipairs(Config.DatabasePoints(story.id, 30)) do
        out.points[i] = { at = row.at, a = row.sa, b = row.sb, by = row.by_name, council = tonumber(row.council) == 1 or nil }
    end
    return out
end

--@ A logo stops to show when its switch or its host is taken away
---@param logo string|nil Another one than the gang has now
function Views.logo(gang, logo)
    logo = logo or gang.logo
    if not logo or not State.on("logo", gang) then
        return nil
    end
    if GangLogo.name(logo) then
        return State.on("logoUpload", gang) and logo or nil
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
    out.asks, out.tills = asks(gang), not council and GangWishes.tills(gang) or nil
    out.notice = State.on("notice", gang) and gang.notice or nil
    out.ranks = State.on("ranks", gang) and ranks(gang) or nil
    --@ How many vehicles fit. Without it the page has no tab for them
    out.cars = GangCars.on(gang) and GangCars.room(gang) or nil
    out.vault = GangVaults.on(gang) or nil
    out.tickets = State.on("tickets", gang) and GangStores.tickets(gang) or nil
    out.welfare = GangWelfares.on(gang) or nil
    out.radio = not council and GangTogethers.channel(gang) or nil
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
        id = gang.id, type = gang.type, name = gang.name, tag = gang.tag, color = gang.color, tier = gang.tier, shape = gang.shape, logo = Views.logo(gang),
        rank = member.rank, rankName = kind.ranks[member.rank].name, reserve = member.reserve,
    }
end

function Views.mine(person)
    local out = {}
    for i, member in ipairs(book:of(person.identifier)) do
        out[i] = Views.brief(member)
    end
    TriggerClientEvent("raven_gangsystem:mine", person.source, out)
    --@ Whatever changes the gangs of a player ends up here
    GangTogethers.settle(person)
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
--@ { [story id] = { story, banner } }
local stories = {}
--@ { [gang id] = true }, something happened to a vehicle, in a vault or with the welfare
local cars, vaults, welfares = {}, {}, {}

local function shows(id)
    return book.gangs[id] ~= nil and State.on("banner", book.gangs[id])
end

--@ Whether the members of this gang get the bar of the story
function Views.bar(story, gang)
    return shows(gang.id) or Config.Story.banner.who == "all" and (shows(story.a) or shows(story.b))
end

--@ The bar on the screen, for both gangs or everybody
local function banner(story, card, what)
    if Config.Story.banner.who == "all" then
        if shows(story.a) or shows(story.b) then
            TriggerClientEvent("raven_gangsystem:banner", -1, card, what)
        end
        return
    end
    local to = {}
    for _, id in ipairs({ story.a, story.b }) do
        local gang = book.gangs[id]
        if shows(id) then
            for _, member in pairs(gang.members) do
                if member.source then
                    to[member.source] = true
                end
            end
        end
    end
    for playerId in pairs(to) do
        TriggerClientEvent("raven_gangsystem:banner", playerId, card, what)
    end
end

local function flushStories()
    local now = stories
    stories = {}
    for _, entry in pairs(now) do
        local card = Views.card(entry.story)
        if entry.banner then
            banner(entry.story, card, entry.banner)
        end
        for playerId, person in pairs(State.here) do
            if person.watch and person.watch.story then
                TriggerClientEvent("raven_gangsystem:story", playerId, card)
            end
        end
    end
end

local function flush()
    waiting = false
    flushStories()
    local now, moved, stored, signed = dirty, cars, vaults, welfares
    dirty, cars, vaults, welfares = {}, {}, {}, {}
    local cache = {}
    local function patch(id, change, seen, council)
        local key = ("%d%s%s"):format(id, seen, council)
        if cache[key] then
            return cache[key]
        end
        local gang = book.gangs[id]
        local out = { id = id, gone = change.gone, head = (change.head or change.own) and gang and head(gang, council) or nil, over = gang == nil or nil }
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
            --@ Only a word that there is something new, the page asks for it with the rights it has then
            if watch.cars and moved[watch.cars] then
                TriggerClientEvent("raven_gangsystem:cars", playerId, watch.cars)
            end
            if watch.vault and stored[watch.vault] then
                TriggerClientEvent("raven_gangsystem:vault", playerId, watch.vault)
            end
            if watch.welfare and signed[watch.welfare] then
                TriggerClientEvent("raven_gangsystem:welfare", playerId, watch.welfare)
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

local function soon()
    if not waiting then
        waiting = true
        SetTimeout(FLUSH_MS, flush)
    end
end

local function mark(gang)
    local change = dirty[gang.id]
    if not change then
        change = { rows = {}, gone = {} }
        dirty[gang.id] = change
    end
    soon()
    return change
end

---@param what string|nil "start", "score" or "end" also shows on the screen
function Views.story(story, what)
    local entry = stories[story.id] or {}
    entry.story = story
    --@ A start and points right after it are one bar, the last one
    entry.banner = what or entry.banner
    stories[story.id] = entry
    soon()
end

function Views.cars(gangId)
    cars[gangId] = true
    soon()
end

function Views.vault(gangId)
    vaults[gangId] = true
    soon()
end

function Views.welfare(gangId)
    welfares[gangId] = true
    soon()
end

--@ { [type] = true }, points or prizes of a board changed. It is told less often than the rest, scripts can give points all the time
local ranks, ranksWait = {}, false

local function flushRanks()
    local now = ranks
    ranks, ranksWait = {}, false
    for playerId, person in pairs(State.here) do
        if person.watch and now[person.watch.rank] then
            TriggerClientEvent("raven_gangsystem:rank", playerId, person.watch.rank)
        end
    end
end

--@ { [type] = { [key] = { at, value, busy } } }, the first pages of the logs. Everybody who looks at a board gets the same one
local firsts = {}
local FIRST_MS <const> = 30000

---@param make fun(): table|nil Asks the database
function Views.first(type, key, make)
    local pages = firsts[type] or {}
    firsts[type] = pages
    local page = pages[key]
    if page and page.busy then
        while page.busy do
            Wait(5)
        end
        return page.value, not page.value and "failed" or nil
    end
    if page and page.value and GetGameTimer() - page.at < FIRST_MS then
        return page.value
    end
    --@ A change while the database answers starts a new list, and this page is not in it
    page = { busy = true }
    pages[key] = page
    local ok, value, why = pcall(make)
    page.at, page.value, page.busy = GetGameTimer(), ok and value or nil, nil
    if not ok then
        Console.error("ranking", "a page could not be read: %s", tostring(value))
        return nil, "failed"
    end
    return value, why
end

function Views.rank(type)
    firsts[type] = nil
    ranks[type] = true
    if not ranksWait then
        ranksWait = true
        SetTimeout(RANKS_MS, flushRanks)
    end
end

--@ Another resource does a part of the window from now on, or stopped to
function Views.away()
    local parts = GangMarket.parts()
    for playerId, person in pairs(State.here) do
        if person.watch then
            TriggerClientEvent("raven_gangsystem:away", playerId, parts)
        end
    end
end

--@ For the page of the gang alone, the board has nothing new
function Views.touch(gang)
    mark(gang).own = true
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
