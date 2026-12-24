GangStory = {}

--@ Fights two gangs agree on: what a contract may say, how it goes on, who won, and the book of all of them.
--@ story = { id, a, b, state, sa, sb, name, fights, need, count, place, stake, from, till, paused, by, created, at }
--@ a and b are the numbers of the gangs, sa and sb their points, at is when it was over

local Story = GangStory

local WAITING <const>, RUNNING <const>, PAUSED <const>, ENDED <const>, CANCELLED <const> = 1, 2, 3, 4, 5
Story.WAITING, Story.RUNNING, Story.PAUSED, Story.ENDED, Story.CANCELLED = WAITING, RUNNING, PAUSED, ENDED, CANCELLED
--@ The number is saved and sent
Story.STATES = { "waiting", "running", "paused", "ended", "cancelled" }

local YEAR <const> = 366 * 86400
local LATE <const> = 300
local MOST_POINTS <const> = 999
local MOST_FIGHTS <const> = 99

local NEXT <const> = {
    { [RUNNING] = true, [CANCELLED] = true },
    { [PAUSED] = true, [ENDED] = true, [CANCELLED] = true },
    { [RUNNING] = true, [ENDED] = true, [CANCELLED] = true },
    --@ A wrong point ended it: correct the points, then go on
    { [RUNNING] = true },
    {},
}

function Story.isOpen(story)
    return story.state <= PAUSED
end

function Story.decided(story)
    return story.need ~= nil and (story.sa >= story.need or story.sb >= story.need)
end

---@return string|nil why
function Story.move(story, to)
    if story.state == to then
        return "same"
    end
    if not NEXT[story.state][to] then
        return "story_state"
    end
    if story.state == ENDED and Story.decided(story) then
        return "story_decided"
    end
end

--@ A pause stops the time, so the end comes later by as much
function Story.till(story, now)
    return story.state == PAUSED and story.till + math.max(0, now - (story.paused or now)) or story.till
end

---@return table changes, string|nil why
function Story.moved(story, to, now)
    local out = { state = to }
    if to == RUNNING then
        if story.state == WAITING then
            out.from = math.min(story.from, now)
        elseif story.state == ENDED and story.till <= now then
            return out, "story_late"
        end
    end
    --@ Also when it ends: a correction may let it go on
    if story.state == PAUSED then
        out.till = Story.till(story, now)
    end
    out.paused = to == PAUSED and now or false
    out.at = to >= ENDED and now or false
    return out
end

--@ When it goes on by itself, and how
---@return integer|nil at, integer|nil state
function Story.next(story)
    if story.state == WAITING then
        return story.from, RUNNING
    elseif story.state == RUNNING then
        return story.till, ENDED
    end
end

---@return string|nil why
function Story.score(story, a, b)
    if story.state == WAITING then
        return "story_waits"
    elseif story.state == CANCELLED then
        return "story_state"
    end
    local most = story.need or MOST_POINTS
    if math.type(a) ~= "integer" or math.type(b) ~= "integer" or a < 0 or b < 0 or a > most or b > most or story.need and a == most and b == most then
        return "bad_score"
    end
    return story.sa == a and story.sb == b and "same" or nil
end

---@return string|nil result "won", "lost", "draw" or "cancelled", nil while it is open
function Story.result(story, gangId)
    if story.state == CANCELLED then
        return "cancelled"
    elseif story.state ~= ENDED then
        return nil
    elseif story.sa == story.sb then
        return "draw"
    end
    return (story.sa > story.sb) == (story.a == gangId) and "won" or "lost"
end

---@return integer|nil gangId
function Story.winner(story)
    if story.state ~= ENDED or story.sa == story.sb then
        return nil
    end
    return story.sa > story.sb and story.a or story.b
end

local function whole(value, least, most)
    value = type(value) == "number" and math.tointeger(value)
    return value and value >= least and value <= most and value or nil
end

--@ Reads a contract. What is not given comes from the story, or from the config for a new one
---@param story table|nil
---@param rules table Config.Story
---@param clean fun(value: any, least: integer, most: integer): string|nil
---@return table|nil fields, string|nil why
function Story.read(given, story, rules, now, clean)
    if type(given) ~= "table" then
        return nil, "failed"
    end
    local base = story or { name = "", fights = rules.fights, need = rules.need, count = "", place = "", stake = 0, from = now, till = now + rules.days * 86400 }
    local function take(key)
        if given[key] ~= nil then
            return given[key]
        end
        return base[key]
    end
    local out = {}
    out.name = clean(take("name"), 2, 40)
    if not out.name then
        return nil, "bad_story_name"
    end
    out.fights = whole(take("fights"), 1, MOST_FIGHTS)
    if not out.fights then
        return nil, "bad_fights"
    end
    local need = take("need")
    out.need = need and need ~= 0 and whole(need, 1, MOST_POINTS) or nil
    if need and need ~= 0 and not out.need or out.need and story and out.need <= math.max(story.sa, story.sb) and out.need ~= story.need then
        return nil, "bad_need"
    end
    for _, key in ipairs({ "count", "place" }) do
        local text = take(key)
        --@ What was agreed on stays, also when the config allows less now
        out[key] = (text == "" or story and text == story[key]) and text or clean(text, 1, rules.text)
        if not out[key] then
            return nil, "bad_story_text"
        end
    end
    out.stake = whole(take("stake"), 0, math.max(rules.stake, story and story.stake or 0))
    if not out.stake then
        return nil, "bad_stake"
    end
    if story and story.state ~= WAITING then
        out.from = story.from
    else
        local from = given.from == false and now or whole(take("from"), now - LATE, now + YEAR)
        if not from then
            return nil, "bad_from"
        end
        out.from = math.max(from, now)
    end
    local till = story and Story.till(story, now)
    out.till = given.till == nil and story and story.state ~= WAITING and till or whole(given.till or base.till, math.max(now, out.from) + 60, out.from + YEAR)
    if not out.till then
        return nil, "bad_till"
    end
    return out
end

--@ The book. Open stories are in it whole, the ones that are over as { id, a, b, sa, sb, state, at, need }
local Ledger = {}
Ledger.__index = Ledger

function Story.ledger()
    return setmetatable({ open = {}, over = {}, list = {}, gangs = {}, records = {} }, Ledger)
end

local function before(x, y)
    if x.at ~= y.at then
        return x.at < y.at
    end
    return x.id < y.id
end

--@ Lists are sorted by when a story was over, a new one nearly always belongs to the end
local function insert(list, entry)
    local i = #list
    while i > 0 and before(entry, list[i]) do
        i = i - 1
    end
    table.insert(list, i + 1, entry)
end

local function take(list, entry)
    for i = #list, 1, -1 do
        if list[i] == entry then
            return table.remove(list, i)
        end
    end
end

function Ledger:of(gangId)
    local mine = self.gangs[gangId]
    if not mine then
        mine = { open = {}, over = {} }
        self.gangs[gangId] = mine
    end
    return mine
end

function Ledger:drop(id)
    local story, entry = self.open[id], self.over[id]
    for _, gangId in ipairs({ (story or entry or {}).a, (story or entry or {}).b }) do
        local mine = self:of(gangId)
        if story then
            mine.open[id] = nil
        else
            take(mine.over, entry)
        end
        self.records[gangId] = nil
    end
    if entry then
        take(self.list, entry)
    end
    self.open[id], self.over[id] = nil, nil
end

--@ Again after every change of a story
function Ledger:put(story)
    self:drop(story.id)
    local entry = story
    if Story.isOpen(story) then
        self.open[story.id] = story
    else
        entry = { id = story.id, a = story.a, b = story.b, sa = story.sa, sb = story.sb, state = story.state, at = story.at or 0, need = story.need }
        self.over[story.id] = entry
        insert(self.list, entry)
    end
    for _, gangId in ipairs({ story.a, story.b }) do
        local mine = self:of(gangId)
        if entry == story then
            mine.open[story.id] = story
        else
            insert(mine.over, entry)
        end
        self.records[gangId] = nil
    end
end

--@ Gangs with a result that stopped to count since this was asked the last time
---@return integer[] gangIds
function Ledger:aged(rules, now)
    local out = {}
    if rules.days > 0 then
        local late = now - rules.days * 86400
        for i = #self.list, 1, -1 do
            local entry = self.list[i]
            if entry.at <= (self.old or 0) then
                break
            end
            if entry.at <= late then
                out[#out + 1], out[#out + 2] = entry.a, entry.b
            end
        end
        self.old = late
    end
    return out
end

---@return integer|nil at When the next result stops to count
function Ledger:ages(rules, now)
    local next
    if rules.days > 0 then
        for i = #self.list, 1, -1 do
            local at = self.list[i].at + rules.days * 86400
            if at <= now then
                break
            end
            next = at
        end
    end
    return next
end

function Ledger:find(id)
    return self.open[id] or self.over[id]
end

function Ledger:busy(gangId)
    local mine, count = self.gangs[gangId], 0
    for _ in pairs(mine and mine.open or {}) do
        count = count + 1
    end
    return count
end

local LETTERS <const> = { won = "w", lost = "l", draw = "d", cancelled = "c" }

--@ Won and lost make the rate, draws and cancelled ones are only in the row of the last results
---@param rules table { days, last }
---@return table record { won, lost, draw, cancelled, rate, last = "wlwc", till }, till is when one of them stops to count
function Ledger:record(gangId, rules, now)
    local out = self.records[gangId]
    if out and not (out.till and out.till <= now) then
        return out
    end
    out = { won = 0, lost = 0, draw = 0, cancelled = 0, last = "" }
    local list = self.gangs[gangId] and self.gangs[gangId].over or {}
    local since = rules.days > 0 and now - rules.days * 86400 or nil
    for i = 1, #list do
        local entry = list[i]
        if not since or entry.at > since then
            local result = Story.result(entry, gangId)
            out[result] = out[result] + 1
            out.till = out.till or since and entry.at + rules.days * 86400 or nil
        end
        if i > #list - rules.last then
            out.last = out.last .. LETTERS[Story.result(entry, gangId)]
        end
    end
    local counted = out.won + out.lost
    out.rate = counted > 0 and out.won / counted or nil
    self.records[gangId] = out
    return out
end

--@ One page of the ones that are over, the newest first
---@param wanted table<integer, boolean>|nil Only stories with one of these gangs
---@param last table|nil What the page before gave as more
---@return integer[] ids, table|boolean more { at, id } of the last one, false at the end
function Ledger:page(wanted, last, size)
    local out, till = {}, nil
    for i = #self.list, 1, -1 do
        local entry = self.list[i]
        if (not last or before(entry, last)) and (not wanted or wanted[entry.a] or wanted[entry.b]) then
            if #out == size then
                return out, { at = till.at, id = till.id }
            end
            out[#out + 1], till = entry.id, entry
        end
    end
    return out, false
end

return Story
