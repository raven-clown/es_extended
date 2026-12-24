GangStories = {}

--@ Every change of a story, the same for the council, scripts and the clock. Each returns a value, or nil and the key of a text.
--@ actor is the one of server/gangs.lua

local Stories = GangStories
local State, Views, Story, Text = GangState, GangViews, GangStory, GangText
local book, ledger = State.book, State.ledger
local FIELDS <const> = { "name", "fights", "need", "count", "place", "stake", "from", "till" }

local function may(actor)
    return actor.may and actor.may() or nil
end

local function read(row)
    return {
        id = row.id, a = row.a, b = row.b, state = row.state, sa = row.sa, sb = row.sb, name = row.name, fights = row.fights, need = row.need, count = row.count, place = row.place,
        stake = row.stake, from = row.from, till = row.till, paused = row.paused, by = row.by_name, created = row.created, at = row.at,
    }
end

--@ Whole, also when it is over and only its result is kept in memory
function Stories.whole(id)
    if ledger.open[id] then
        return ledger.open[id]
    end
    local row = ledger.over[id] and Config.DatabaseStories({ id })[1]
    return row and read(row) or nil
end

---@param wanted table<integer, boolean>|nil Only stories with one of these gangs
---@param last table|nil What the page before gave as more
---@return table[] stories, table|boolean more
function Stories.over(wanted, last)
    local ids, more = ledger:page(wanted, last, Config.History.page)
    local rows, out = {}, {}
    for _, row in ipairs(Config.DatabaseStories(ids)) do
        rows[row.id] = read(row)
    end
    for _, id in ipairs(ids) do
        out[#out + 1] = rows[id]
    end
    return out, more
end

--@ What events and exports get
function Stories.info(story)
    local function brief(id)
        local gang = State.known(id)
        return { id = id, type = gang.type, name = gang.name, tag = gang.tag }
    end
    return {
        id = story.id, name = story.name, state = Story.STATES[story.state], a = brief(story.a), b = brief(story.b), scoreA = story.sa, scoreB = story.sb, winner = Story.winner(story),
        fights = story.fights, need = story.need, count = story.count, place = story.place, stake = story.stake, from = story.from, till = story.till, ended = story.at, by = story.by,
    }
end

local function sides(story)
    return { { story.a, story.b, false }, { story.b, story.a, true } }
end

--@ In the history of both gangs, each with its own points first. The log of the council has it once
local function write(actor, story, what, make)
    for _, side in ipairs(sides(story)) do
        local entry = make and make(side[3]) or {}
        entry.target, entry.second, entry.title, entry.log = State.known(side[2]).name, side[3], entry.title or "Story", "story"
        State.write(what, State.known(side[1]), actor, entry)
    end
end

local function points(story, second)
    return second and ("%d : %d"):format(story.sb, story.sa) or ("%d : %d"):format(story.sa, story.sb)
end

---@param seen boolean|nil The bar on the screen says it already, to those who get it
local function say(story, key, seen)
    if not Config.Tell.story then
        return
    end
    for _, side in ipairs(sides(story)) do
        local gang = book.gangs[side[1]]
        for _, member in pairs(gang and not (seen and Views.bar(story, gang)) and gang.members or {}) do
            if member.source then
                Config.FrameworkNotify(member.source, key, "info", State.known(side[2]).name)
            end
        end
    end
end

--@ The win rate of both is worked out again
local function counted(story)
    for _, side in ipairs(sides(story)) do
        if book.gangs[side[1]] then
            Views.head(book.gangs[side[1]])
        end
    end
end

---@param changes table As the database takes them, false empties one
local function put(story, changes)
    local out = {}
    for key, value in pairs(story) do
        out[key] = value
    end
    for key, value in pairs(changes) do
        out[key] = value or nil
    end
    ledger:put(out)
    return out
end

local WHAT <const> = {
    [Story.RUNNING] = "story_resume", [Story.PAUSED] = "story_pause", [Story.ENDED] = "story_end", [Story.CANCELLED] = "story_cancel",
}
local SAY <const> = { story_start = "story_started", story_resume = "story_resumed", story_pause = "story_paused", story_end = "story_ended", story_cancel = "story_cancelled" }
local BANNER <const> = { story_start = "start", story_end = "end" }

--@ After a move was saved
local function told(actor, before, story)
    local what = before.state == Story.WAITING and story.state == Story.RUNNING and "story_start" or WHAT[story.state]
    write(actor, story, what, function(second)
        return { after = what == "story_end" and points(story, second) or nil }
    end)
    local banner = BANNER[what]
    say(story, SAY[what], banner ~= nil)
    Views.story(story, banner)
    if not (Story.isOpen(before) and Story.isOpen(story)) then
        counted(story)
    end
    if what == "story_start" then
        State.tell("storyStarted", Stories.info(story))
    elseif not Story.isOpen(story) then
        State.tell("storyEnded", Stories.info(story))
    end
end

--@ Only while it is somebody's turn
local function go(actor, story, to)
    local changes, why = Story.moved(story, to, os.time())
    if why then
        return nil, why
    end
    if not Config.DatabaseSetStory(story.id, changes) then
        return nil, "failed"
    end
    told(actor, story, put(story, changes))
    return true
end

--@ Why these gangs can not have one more story
local function unfit(a, b)
    for _, gang in ipairs({ a, b }) do
        if not State.on("story", gang) then
            return "no_story"
        end
        if State.on("protect", gang) and gang.protect and gang.protect > os.time() then
            return "story_protected"
        end
        if ledger:busy(gang.id) >= Config.Story.most then
            return "story_busy"
        end
    end
end

local function readFields(given, story)
    if type(given) == "table" and not State.on("stake") then
        given.stake = nil
    end
    return Story.read(given, story, Config.Story, os.time(), Text.clean)
end

---@param a table|nil Gang, b table|nil Gang
---@return integer|nil id
function Stories.create(actor, a, b, given)
    local fields
    return State.change(function()
        local why = may(actor)
        if why then
            return why
        end
        if not a or not b or book.gangs[a.id] ~= a or book.gangs[b.id] ~= b then
            return "no_gang"
        end
        if a == b then
            return "same_gang"
        end
        why = unfit(a, b)
        if why then
            return why
        end
        fields, why = readFields(given, nil)
        return why
    end, nil, function()
        local story = fields
        story.a, story.b, story.state, story.sa, story.sb, story.by, story.created = a.id, b.id, Story.WAITING, 0, 0, actor.name, os.time()
        story.id = Config.DatabaseAddStory(story)
        if not story.id then
            return nil, "failed"
        end
        ledger:put(story)
        write(actor, story, "story_new", function()
            return { after = story.name }
        end)
        say(story, "story_drawn")
        Views.story(story)
        GangClock.plan()
        return story.id
    end)
end

---@return table|nil story, string|nil why
local function opened(id)
    local story = ledger.open[id]
    if story then
        return story
    end
    return nil, ledger.over[id] and "story_state" or "no_story_here"
end

function Stories.edit(actor, id, given)
    local story, fields, list
    return State.change(function()
        local why = may(actor)
        if why then
            return why
        end
        story, why = opened(id)
        if not story then
            return why
        end
        fields, why = readFields(given, story)
        if not fields then
            return why
        end
        list = {}
        local till = Story.till(story, os.time())
        for _, key in ipairs(FIELDS) do
            local was = story[key]
            if key == "till" then
                was = till
            end
            if fields[key] ~= was then
                list[#list + 1] = { key, was, fields[key] }
            end
        end
        return #list == 0 and "same" or nil
    end, nil, function()
        local changes = {}
        for _, entry in ipairs(list) do
            changes[entry[1]] = entry[3] or false
        end
        --@ The end that is set now moves on from now
        if story.state == Story.PAUSED then
            changes.till, changes.paused = fields.till, os.time()
        end
        if not Config.DatabaseSetStory(id, changes) then
            return nil, "failed"
        end
        local after = put(story, changes)
        for _, entry in ipairs(list) do
            write(actor, after, "story_edit", function()
                return { before = ("%s:%s"):format(entry[1], entry[2] or ""), after = ("%s:%s"):format(entry[1], entry[3] or "") }
            end)
        end
        Views.story(after)
        GangClock.plan()
        return true
    end)
end

---@param to integer One of the states
function Stories.move(actor, id, to)
    local story
    return State.change(function()
        local why = may(actor)
        if why then
            return why
        end
        story = ledger:find(id)
        if not story then
            return "no_story_here"
        end
        why = Story.move(story, to)
        if why then
            return why
        end
        if story.state == Story.ENDED then
            local a, b = book.gangs[story.a], book.gangs[story.b]
            return not (a and b) and "no_gang" or unfit(a, b)
        end
    end, nil, function()
        local whole = Stories.whole(id)
        if not whole then
            return nil, "failed"
        end
        local done, why = go(actor, whole, to)
        GangClock.plan()
        return done, why
    end)
end

---@param make fun(story: table): integer|nil, integer|nil, string|nil The new points of both, or why not
---@param ref string|nil The number a script gave it. The same one again counts once and is right as well
function Stories.score(actor, id, make, ref)
    local no = may(actor)
    if no then
        return nil, no
    end
    return State.inTurn(function()
        local story, why = ledger:find(id), may(actor)
        if why or not story then
            return nil, why or "no_story_here"
        end
        if ref and Config.DatabaseScored(id, ref) then
            return true, "counted"
        end
        local a, b
        a, b, why = make(story)
        why = why or Story.score(story, a, b)
        if why then
            return nil, why
        end
        local now = os.time()
        local changes = { sa = a, sb = b }
        local ends = Story.isOpen(story) and Story.decided({ need = story.need, sa = a, sb = b })
        if ends then
            for key, value in pairs(Story.moved(story, Story.ENDED, now)) do
                changes[key] = value
            end
        end
        if not Config.DatabaseScore(id, { at = now, sa = a, sb = b, council = actor.council, by = actor.name, ref = ref }, changes) then
            return nil, "failed"
        end
        local after = put(story, changes)
        write(actor, after, "score", function(second)
            return { before = points(story, second), after = points(after, second) }
        end)
        local whole = Story.isOpen(story) and after or Stories.whole(id) or after
        State.tell("scoreChanged", Stories.info(whole), { a = story.sa, b = story.sb })
        if ends then
            told(actor, story, after)
        else
            Views.story(whole, after.state == Story.RUNNING and "score" or nil)
            if not Story.isOpen(after) then
                counted(after)
            end
        end
        return true
    end)
end

--@ The gang is disbanded. Only while it is somebody's turn. What can not be saved now is done by the clock
function Stories.cancelAll(actor, gang)
    local list = {}
    for _, story in pairs(ledger:of(gang.id).open) do
        list[#list + 1] = story
    end
    for _, story in ipairs(list) do
        local ok, err = pcall(go, actor, story, Story.CANCELLED)
        if not ok then
            Console.error("stories", "%s", tostring(err))
        end
    end
end

--@ Why a member can not take somebody in or out now. The council and scripts can
---@param what string "join" or "leave"
function Stories.locked(actor, gang, what)
    if actor.council or actor.script or Config.Story.lock[what] ~= true then
        return nil
    end
    for _, story in pairs(ledger:of(gang.id).open) do
        if story.state ~= Story.WAITING then
            return "story_lock"
        end
    end
end

--@ A gang that is gone, not one whose type left the config for now
local function lost(story)
    for _, side in ipairs(sides(story)) do
        if not book.gangs[side[1]] and not State.hidden(side[1]) then
            return true
        end
    end
    return false
end

--@ Starts and ends what is due
---@return integer|nil next When there is something to do again
function Stories.look()
    local now, next, due = os.time(), nil, {}
    local function wait(at)
        next = next and math.min(next, at) or at
    end
    for id, story in pairs(ledger.open) do
        local at = Story.next(story)
        if lost(story) or at and at <= now then
            due[#due + 1] = id
        elseif at then
            wait(at)
        end
    end
    for _, id in ipairs(due) do
        local done = State.inTurn(function()
            local story = ledger.open[id]
            if not story then
                return true
            end
            if lost(story) then
                return go({}, story, Story.CANCELLED)
            end
            local at, to = Story.next(story)
            return not at or at > os.time() or go({}, story, to)
        end)
        local story = ledger.open[id]
        if not done then
            wait(now + 60)
        elseif story and Story.next(story) then
            wait((Story.next(story)))
        end
    end
    if not State.on("winrate") then
        return next
    end
    --@ A result that is too old for the win rate now changes it as well
    for _, gangId in ipairs(ledger:aged(Config.Story.rate, now)) do
        if book.gangs[gangId] then
            Views.head(book.gangs[gangId])
        end
    end
    local old = ledger:ages(Config.Story.rate, now)
    if old then
        wait(old)
    end
    return next
end

function Stories.load()
    if not State.on("story") then
        return
    end
    local data = Config.DatabaseLoadStories()
    for _, row in ipairs(data.gone) do
        State.faces[row.id] = row
    end
    for _, row in ipairs(data.open) do
        ledger:put(read(row))
    end
    for _, row in ipairs(data.over) do
        ledger:put(row)
    end
    --@ Only what gets old from now on is news
    ledger:aged(Config.Story.rate, os.time())
end

return Stories
